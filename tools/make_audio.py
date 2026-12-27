"""All sound effects and music for BlackChechia, synthesised from scratch (numpy/scipy). Run: python tools/make_audio.py [filter]"""
import sys, pathlib, subprocess
from concurrent.futures import ThreadPoolExecutor
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve
SR = 32000; OUT = pathlib.Path(__file__).resolve().parent.parent / "game/audio"; R = np.random.default_rng(3); J = []
want = sys.argv[1] if len(sys.argv) > 1 else ""
T = lambda d: np.arange(int(d * SR)) / SR
nz = lambda d: R.standard_normal(int(d * SR))
def bp(x, lo, hi, o=2): return sosfilt(butter(o, [max(lo, 20), min(hi, SR * .48)], "band", fs=SR, output="sos"), x, axis=0)
def lp(x, f, o=2): return sosfilt(butter(o, f, "low", fs=SR, output="sos"), x, axis=0)
def hp(x, f, o=2): return sosfilt(butter(o, f, "high", fs=SR, output="sos"), x, axis=0)
def env(d, a, k): t = T(d); return np.minimum(1, t / max(a, 1e-4)) * np.exp(-t * k)
def pad(x, d): n = int(d * SR); return np.pad(x, (0, max(0, n - len(x))))[:n]
def mix(d, *ev):
    o = np.zeros(int(d * SR))
    for t, x, g in ev: i = int(t * SR); n = min(len(x), len(o) - i); o[i:i + n] += x[:n] * g
    return o
def verb(x, d=1.2, g=.25, lo=300, hi=4000, seed=1):
    r = np.random.default_rng(seed); n = int(d * SR); ir = r.standard_normal(n) * np.exp(-np.arange(n) / SR * 5 / d); ir = bp(ir, lo, hi); ir /= np.sqrt((ir ** 2).sum())
    w = fftconvolve(x, ir); return np.pad(x, (0, n - 1)) + w * g
def loop(x, f=1.0):  # crossfaded seamless loop
    n = int(f * SR); a = np.linspace(0, 1, n); a = np.sqrt(a) if x.ndim == 1 else np.sqrt(a)[:, None]; y = x[n:].copy(); y[-n:] = y[-n:] * a[::-1] + x[:n] * a; return y
def save(name, x, pk=.8, q=2):
    if want and want not in name: return
    x = np.asarray(x, float); x = x - x.mean(0); x = x / (np.abs(x).max() + 1e-9) * pk
    def job():
        p = OUT / f"{name}.ogg"; p.parent.mkdir(parents=True, exist_ok=True)
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", str(1 if x.ndim == 1 else 2), "-i", "pipe:0", "-c:a", "libvorbis", "-q:a", str(q), str(p)], input=x.astype("<f4").tobytes(), check=True)
    J.append(job)
def modal(d, fs, ks, gs): t = T(d); return sum(g * np.exp(-t * k) * np.sin(2 * np.pi * f * t + i) for i, (f, k, g) in enumerate(zip(fs, ks, gs)))
S = "sfx/"
for i in range(4):
    v = 1 + .12 * (i - 1.5)
    st = mix(.32, (0, bp(nz(.09), 250 * v, 1700 * v) * env(.09, .002, 55), 1), (.055, bp(nz(.1), 700, 4200) * env(.1, .006, 48), .3), (0, modal(.12, [95 * v, 160 * v], [45, 60], [1, .5]), .8))
    save(S + f"step_stone_{i}", verb(st, .5, .22, seed=i), .6)
    tl = mix(.3, (0, bp(nz(.05), 900 * v, 5200) * env(.05, .001, 90), .8), (0, modal(.16, [140 * v, 420 * v, 910 * v], [38, 60, 80], [1, .4, .2]), .9), (.06, hp(nz(.05), 2500) * env(.05, .004, 80), .15))
    save(S + f"step_tile_{i}", verb(tl, .7, .3, seed=i), .6)
def creak(d, f0, f1, rough=.5):
    t = T(d); f = np.interp(t, np.linspace(0, d, 9), np.linspace(f0, f1, 9) * R.uniform(.82, 1.2, 9)); ph = np.cumsum(f) / SR; p = (ph % 1 < .12).astype(float) * (1 + rough * R.standard_normal(len(t)))
    return bp(p, 300, 700) + .8 * bp(p, 900, 1500) + .4 * bp(p, 2100, 3200)
cr = creak(.8, 38, 70) * np.sin(np.pi * np.clip(T(.8) / .8, 0, 1)) ** .7
thud = lambda f, k=22: modal(.4, [f, f * 1.8, f * 2.9], [k, k * 1.5, k * 2], [1, .5, .25]) + .3 * bp(nz(.4), 200, 1500) * env(.4, .001, 60)
save(S + "door_open", verb(mix(1.1, (0, thud(180, 45), .4), (.05, cr / np.abs(cr).max(), .5)), .8, .3)); save(S + "door_close", verb(mix(1, (0, creak(.3, 60, 45), .12), (.28, thud(85), 1), (.33, bp(nz(.06), 1500, 5000) * env(.06, .001, 70), .5)), .9, .35))
save(S + "locked", verb(mix(.6, *[(t, bp(nz(.05), 1200, 4500) * env(.05, .001, 90), g) for t, g in ((0, .8), (.09, 1), (.2, .6))], (.09, thud(190, 50), .5)), .4, .2)); save(S + "lock", verb(mix(.7, (0, bp(nz(.05), 1500, 6000) * env(.05, .001, 90), .7), (.18, modal(.2, [620, 1430, 2700], [40, 50, 60], [1, .7, .5]), .8), (.2, thud(210, 50), .7)), .4, .25))
kn = lambda f: modal(.3, [f, f * 1.62, f * 2.7, f * 4.1], [30, 40, 55, 70], [1, .7, .4, .2]) + .35 * bp(nz(.3), 400, 2600) * env(.3, .0008, 95)
save(S + "knock", verb(mix(1.6, (0, kn(150), 1), (.33, kn(148), .85), (.68, kn(153), .95)), 1.0, .4), .6); save(S + "knock_hard", verb(mix(2, *[(i * .21, kn(118 + 4 * (i % 3)), 1) for i in range(7)]), 1.1, .4), .95); save(S + "creak", verb(cr, 1.2, .5), .5); save(S + "creak_long", verb(creak(2.2, 22, 46) * np.sin(np.pi * T(2.2) / 2.2), 1.5, .6), .5)
ck = lambda f: bp(nz(.03), f, f * 3) * env(.03, .0005, 180)
save(S + "switch", mix(.15, (0, ck(1800), 1), (.03, ck(1200), .6)), .6); save(S + "click", ck(2200), .3); save(S + "tick", verb(mix(.2, (0, modal(.08, [1900, 3300], [90, 120], [1, .5]), 1)), .3, .15), .35)
save(S + "keys", verb(mix(.7, *[(t, modal(.25, [2900 * a, 4300 * a, 6100 * a], [22, 30, 38], [1, .7, .4]), .6) for t, a in ((0, 1), (.06, 1.13), (.12, .93), (.21, 1.07), (.3, 1.2))]), .5, .15), .5); save(S + "paper", bp(nz(.5), 1500, 9000) * np.abs(lp(nz(.5), 14)) * np.sin(np.pi * T(.5) / .5), .45); save(S + "cloth", bp(nz(.4), 400, 3000) * np.sin(np.pi * T(.4) / .4) ** 2, .35)
bell = lambda f, d=3.5, k=1.0: modal(d, [f, f * 2.0, f * 2.4, f * 3.0, f * 4.5, f * 5.33], np.array([1, 1.6, 2, 2.6, 4, 5]) * k, [1, .6, .5, .35, .2, .12])
save(S + "chime", verb(mix(7, (0, bell(196), 1), (1.4, bell(196), 1), (2.8, bell(196), 1)), 2.5, .5)); save(S + "found", verb(mix(2.4, (0, bell(587, 2, 1.6), .5), (.16, bell(880, 2, 1.8), .4)), 2, .6), .4); save(S + "wrong", verb(mix(1.4, (0, bell(110, 1.4, 2.5), 1), (0, bell(116.5, 1.4, 2.5), .8)), 1.4, .5), .5)
save(S + "glass", verb(mix(1, *[(R.uniform(0, .18), modal(.5, [f, f * 1.7], [14, 22], [1, .5]), R.uniform(.2, .7)) for f in R.uniform(1800, 6500, 14)], (0, hp(nz(.12), 2500) * env(.12, .001, 40), .7)), .8, .3), .7); save(S + "match", mix(1.0, (0, hp(nz(.5), 1800) * env(.5, .05, 8), 1), (.1, bp(nz(.9), 200, 900) * env(.9, .08, 5), .6)), .5); save(S + "chop", mix(1.5, *[(i * .24, thud(260, 60), 1) for i in range(5)]), .6)
def meow(f0, d):
    t = T(d); f = f0 * np.interp(t / d, [0, .25, .6, 1], [.82, 1.18, 1.1, .74]) * (1 + .012 * np.sin(2 * np.pi * 6 * t)); ph = 2 * np.pi * np.cumsum(f) / SR; s = sum(np.sin(ph * k) / k ** .9 for k in range(1, 12)); m = np.interp(t / d, [0, .3, .7, 1], [0, 1, .7, .1]); y = bp(s, 500, 1100) * (1 - m) + bp(s, 900, 2100) * m + .5 * bp(s, 2600, 3800) * m
    return (y + .02 * nz(d)[:len(y)]) * np.interp(t / d, [0, .08, .7, 1], [0, 1, .8, 0])
save(S + "meow_0", verb(meow(560, .75), .6, .25), .7); save(S + "meow_1", verb(meow(630, .5), .6, .25), .7); save(S + "purr", bp(nz(1.6), 60, 500) * (1 + np.sin(2 * np.pi * 24 * T(1.6))) * np.sin(np.pi * T(1.6) / 1.6), .5)
def gust(d, lo, hi, sp=.25): x = bp(nz(d), lo, hi); m = .5 + .5 * np.interp(T(d), np.linspace(0, d, int(d * sp * 4) + 2), R.uniform(0, 1, int(d * sp * 4) + 2)); return x * m
save(S + "wind_loop", loop(gust(17, 90, 420) + .35 * gust(17, 500, 1100) + .1 * gust(17, 1500, 3500), 2), .55); save(S + "room_loop", loop(lp(nz(9), 160) + .02 * np.sin(2 * np.pi * 50 * T(9)) + .01 * np.sin(2 * np.pi * 100 * T(9)), 1), .25)
c = nz(1); d = 25; crowd = np.zeros(int(d * SR))
for _ in range(150):  # wordless murmur: formant noise syllables
    f0 = R.choice([105, 120, 190, 210]); l = R.uniform(.12, .3); t = T(l); s = sum(np.sin(2 * np.pi * f0 * k * t * (1 + .05 * np.sin(5 * t))) / k for k in range(1, 14)); F = R.uniform(350, 800); y = (bp(s, F * .8, F * 1.25) + .5 * bp(s, F * 2, F * 2.6)) * np.sin(np.pi * t / l); i = int(R.uniform(0, d - l) * SR); crowd[i:i + len(y)] += y * R.uniform(.1, .6)
crowd = lp(verb(crowd, 1.8, 1.0)[:len(crowd)], 1500); clk = mix(d, *[(R.uniform(0, d - 1), modal(.4, [R.uniform(1500, 3800)], [18], [1]), R.uniform(.02, .08)) for _ in range(26)]); moto = bp(np.sign(np.sin(2 * np.pi * np.cumsum(np.interp(T(d), [0, 8, 14, 18, 25], [40, 60, 85, 60, 40])) / SR)), 80, 500) * np.interp(T(d), [0, 8, 13, 19, 25], [0, .02, .09, .02, 0])
save(S + "city_loop", loop(crowd / np.abs(crowd).max() * .5 + clk + moto + .05 * gust(d, 100, 600), 2), .5)
cr_ = np.zeros(int(10 * SR))
for k in range(28): t0 = k * .35 + R.uniform(0, .06); y = np.sin(2 * np.pi * 4300 * T(.16)) * (np.sin(2 * np.pi * 30 * T(.16)) > 0) * np.sin(np.pi * T(.16) / .16); i = int(t0 * SR); cr_[i:i + len(y)] += y[:len(cr_) - i]
save(S + "cricket_loop", loop(lp(cr_, 6000), .3), .2)
pop = mix(12, *[(R.uniform(0, 11.8), bp(nz(.03), 700, 5000) * env(.03, .0005, 160), R.uniform(.1, 1)) for _ in range(150)]); save(S + "fire_loop", loop(pop * .6 + bp(nz(12), 60, 400) * .12 * (1 + .4 * np.sin(2 * np.pi * .7 * T(12))), 1), .7); save(S + "ember_loop", loop(mix(9, *[(R.uniform(0, 8.8), bp(nz(.02), 1500, 7000) * env(.02, .0005, 200), R.uniform(.1, 1)) for _ in range(26)]) + .01 * nz(9), 1), .3)
save(S + "water_loop", loop(bp(nz(6), 700, 6000) * (.8 + .2 * lp(nz(6), 9) / .02 * .02) + .4 * bp(nz(6), 200, 700), .5), .4); save(S + "sizzle_loop", loop(hp(nz(5), 2800) * (.6 + .4 * np.abs(lp(nz(5), 20)) * 8) + pop[:int(5 * SR)] * .4, .5), .35); save(S + "static_loop", loop(bp(nz(5), 400, 9000), .5), .35); save(S + "tvtalk_loop", loop(bp(crowd[:int(9 * SR)], 350, 2500) + .004 * nz(9), .5), .4)
save(S + "heart_loop", mix(2.0, (0, thud(46, 16), 1), (.27, thud(40, 18), .7)), .8); br = bp(nz(2.6), 500, 2600) * np.interp(T(2.6), [0, .5, 1.1, 1.6, 2.1, 2.6], [0, .7, .1, .1, .5, 0]); save(S + "breath", br, .3)
save(S + "whoosh", verb(bp(nz(1.6), 150, 1400) * np.interp(T(1.6), [0, 1.1, 1.3, 1.6], [0, 1, .3, 0]) ** 2, 1.5, .5), .6)
low = lambda f, d: np.sin(2 * np.pi * np.cumsum(np.linspace(f, f * .6, int(d * SR))) / SR) * env(d, .004, 1.6)
save(S + "sting", verb(mix(3.5, (0, low(70, 3), 1), (0, sum(modal(3, [f], [1.4], [.18]) for f in (311, 330, 466, 494)), .7), (0, hp(nz(.4), 800) * env(.4, .002, 14), .25)), 2.5, .6), .8); save(S + "sub", verb(low(58, 3.5), 2, .3), .7); save(S + "collapse", verb(mix(3, *[(R.uniform(0, 1.2), thud(R.uniform(50, 180), 14), R.uniform(.3, 1)) for _ in range(24)]), 1.5, .4), .9); save(S + "cough", verb(mix(1.6, *[(t, bp(nz(.22), 300, 2600) * env(.22, .004, 20) + .4 * modal(.22, [170, 340], [18, 22], [1, .5]), g) for t, g in ((0, 1), (.36, .8), (.95, .9))]), .5, .2), .55); save(S + "stone_turn", bp(nz(.9), 120, 900) * np.sin(np.pi * T(.9) / .9) * (.6 + .4 * np.abs(lp(nz(.9), 25)) * 8), .5); save(S + "splash", bp(nz(.8), 400, 5000) * env(.8, .02, 6), .5); save(S + "text", modal(.03, [700], [160], [1]), .12)
# ---------------- music: plucked oud (Karplus-Strong), maqam tunings with neutral intervals ----------------
def pluck(f, d=2.4, b=.5, g=.996):
    n = int(SR / f); buf = lp(R.standard_normal(n * 2), 3800)[n:] ; buf -= buf.mean(); N = int(d * SR); o = np.empty(N); p = n
    out = np.concatenate([buf, np.zeros(N)])
    for s in range(n, n + N, n):  # block version of the string loop
        e = min(s + n, len(out)); prev = out[s - n:e - n]; sh = out[s - n - 1:e - n - 1] if s - n - 1 >= 0 else np.concatenate([[0], out[0:e - n - 1]]); out[s:e] = g * (b * prev + (1 - b) * sh)
    y = out[:N]; y = y + .5 * bp(y, 180, 420); return y / (np.abs(y).max() + 1e-9) * np.minimum(1, np.linspace(0, 400, N))[:N] * np.minimum(1, np.linspace(30, 0, N))
def pad_(f, d, br=600, det=.004): t = T(d); s = sum(np.sin(2 * np.pi * f * (1 + det * k) * t + k) + .4 * np.sin(4 * np.pi * f * (1 - det * k) * t) for k in (-1, 0, 1)); return lp(s, br) * np.interp(t, [0, d * .3, d * .7, d], [0, 1, 1, 0])
cents = {"hijaz": [0, 100, 400, 500, 700, 800, 1000], "bayati": [0, 150, 300, 500, 700, 800, 1000], "saba": [0, 150, 300, 400, 700, 800, 1000], "rast": [0, 200, 350, 500, 700, 900, 1050], "nahawand": [0, 200, 300, 500, 700, 800, 1000]}
def note(root, m, k): return root * 2 ** ((cents[m][k % 7] + 1200 * (k // 7)) / 1200)
def st(l, r): return np.stack([l, r], 1)
def song(name, d, root, m, phrases, beat, dr=.5, pd=.3, noise=.0, extra=None, rv=2.6, gap=0):
    if want and want not in "music/" + name: return
    L = np.zeros(int((d + 6) * SR)); Rr = L.copy(); t = 1.0; i = 0
    while t < d - 2:
        for k, l in phrases[i % len(phrases)]:
            if t > d - 2: break
            if k is not None:
                y = pluck(note(root, m, k), 2.6) * R.uniform(.7, 1); p = R.uniform(.35, .65); j = int((t + R.uniform(-.012, .012)) * SR); L[j:j + len(y)] += y * (1 - p) * dr; Rr[j:j + len(y)] += y * p * dr
                if l >= 1.5 and R.random() < .55:  # tremolo answer
                    for q in range(3): z = pluck(note(root, m, k), .7) * .3 * dr; jj = j + int((l * beat - (3 - q) * .13) * SR); L[jj:jj + len(z)] += z * .5; Rr[jj:jj + len(z)] += z * .5
            t += l * beat
        i += 1; t += gap
    n = int((d + 6) * SR); bed = np.zeros(n); q = 0; s = 12.0
    while q < d: y = pad_(root / 2 * R.choice([1, 1, 1.5]), s) + .5 * pad_(root * R.choice([1, 1.5]), s); j = int(q * SR); y = y[:n - j]; bed[j:j + len(y)] += y; q += s * .6
    bed /= np.abs(bed).max() + 1e-9; w = lp(R.standard_normal(n), 300) * 3 * noise
    a, b = verb(L, rv, .55, 200, 3500, 5)[:n] + bed * pd + w, verb(Rr, rv, .55, 200, 3500, 6)[:n] + bed * pd + w
    if extra is not None: e = extra(n); a += e[0]; b += e[1]
    save("music/" + name, loop(st(a, b)[:int((d + 4) * SR)], 4), .8, 1)
N_ = None
song("menu", 72, 146.8, "hijaz", [[(0, 2), (1, 1), (2, 1), (1, 2), (0, 2), (N_, 4)], [(4, 1.5), (3, .5), (2, 1), (1, 1), (0, 3), (N_, 4)], [(-3, 2), (0, 1), (1, 1), (2, 3), (N_, 3)], [(4, 1), (5, 1), (4, 1), (2, 1), (1, 1), (0, 4), (N_, 4)]], .62, .7, .32, .1)
song("hara", 76, 146.8, "rast", [[(0, .5), (1, .5), (2, 1), (3, .5), (2, .5), (1, 1), (0, 2)], [(4, 1), (3, .5), (2, .5), (3, 1), (2, 1), (1, .5), (2, .5), (0, 2)], [(4, .5), (5, .5), (6, 1), (5, 1), (4, 2), (N_, 1)], [(3, .5), (4, .5), (3, .5), (2, .5), (1, 1), (0, 2), (N_, 2)]], .5, .62, .12, gap=1.2)
song("home", 64, 130.8, "nahawand", [[(0, 3), (2, 1), (1, 4), (N_, 4)], [(4, 2), (3, 2), (2, 4), (N_, 6)], [(-3, 4), (0, 4), (N_, 5)]], .7, .42, .16, gap=2.5)
def glassy(n):
    o = np.zeros((2, n)); t = 0
    while t < n / SR - 5: f = 146.8 * R.choice([2, 2.12, 3, 3.18, 4.24]); y = pad_(f, 5, 1800, .002) * .035; j = int(t * SR); p = R.uniform(.1, .9); y = y[:n - j]; o[0, j:j + len(y)] += y * p; o[1, j:j + len(y)] += y * (1 - p); t += R.uniform(2, 5)
    return o
song("dream", 70, 110, "saba", [[(0, 2), (N_, 6)], [(3, 1), (2, 1), (1, 2), (N_, 9)], [(1, 3), (N_, 8)]], .8, .3, .4, .25, glassy, 4)
song("empty", 70, 98, "hijaz", [[(N_, 10)], [(0, 2), (1, 4), (N_, 9)]], .8, .22, .45, .4, glassy, 4.5)
def boxx(n):
    o = np.zeros((2, n)); sc = [4, 2, 1, 2, 0, None, 1, 2, 4, 5, 4, None, 2, 1, 0, None]; t = 1.0; i = 0
    while t < n / SR - 4:
        k = sc[i % 16]; i += 1
        if k is not None: f = note(587.3, "nahawand", k); y = modal(2.2, [f, f * 2.76, f * 5.4], [2.6, 6, 12], [1, .25, .1]) * .11; j = int(t * SR); o[0, j:j + len(y)] += y * .55; o[1, j:j + len(y)] += y * .45
        t += .55 if i % 16 else 5
    return o
song("memory", 66, 146.8, "nahawand", [[(N_, 6)], [(-7, 4), (N_, 4)]], .7, .3, .2, .06, boxx, 3)
song("fire", 60, 73.4, "saba", [[(0, 1), (0, 1), (1, 2), (0, 2), (N_, 2)], [(3, 1), (2, 1), (1, 1), (0, 3), (N_, 2)]], .7, .4, .5, .5, glassy, 3)
song("end", 78, 146.8, "rast", [[(0, 1), (2, 1), (4, 2), (3, 1), (2, 1), (1, 2)], [(4, 1), (5, 1), (7, 3), (6, 1), (5, 1), (4, 3)], [(7, 1), (6, 1), (5, 1), (4, 1), (3, 1), (2, 1), (0, 4), (N_, 2)], [(2, 1), (3, 1), (4, 2), (2, 1), (1, 1), (0, 4), (N_, 2)]], .52, .7, .28)
with ThreadPoolExecutor(6) as ex: list(ex.map(lambda f: f(), J))
print(len(J), "files")
