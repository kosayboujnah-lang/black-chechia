"""Original procedural textures for BlackChechia (numpy only). Writes a 4x6 sheet of tileable layers.
Usage: python tools/make_textures.py   (from the BlackChechia folder)"""
import zlib, struct, pathlib
import numpy as np
N = 512
OUT = pathlib.Path(__file__).resolve().parent.parent / "game" / "assets"
rng = np.random.default_rng(17)
Y, X = np.mgrid[0:N, 0:N] / N


def png(path, a):
    a = np.clip(a * 255 + .5, 0, 255).astype(np.uint8)
    h, w, c = a.shape
    raw = b"".join(b"\0" + a[y].tobytes() for y in range(h))
    ch = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
    path.write_bytes(b"\x89PNG\r\n\x1a\n" + ch(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, {3: 2, 4: 6}[c], 0, 0, 0))
                     + ch(b"IDAT", zlib.compress(raw, 9)) + ch(b"IEND", b""))


def noise(beta=2.0, lo=1, hi=999, sx=1.0, sy=1.0):
    """Tileable 1/f noise in 0..1 through FFT filtering."""
    f = np.fft.fft2(rng.standard_normal((N, N)))
    fy, fx = np.meshgrid(np.fft.fftfreq(N) * N * sy, np.fft.fftfreq(N) * N * sx, indexing="ij")
    r = np.hypot(fx, fy)
    r[0, 0] = 1
    m = r ** (-beta / 2) * (r >= lo) * (r <= hi)
    m[0, 0] = 0
    n = np.fft.ifft2(f * m).real
    n = (n - n.mean()) / (n.std() + 1e-9)
    return np.clip(n * .2 + .5, 0, 1)


def mix(a, b, t):
    return a + (b - a) * np.clip(t, 0, 1)[..., None]


def C(r, g, b):
    return np.ones((N, N, 3)) * np.array([r, g, b]) / 255


def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


L, H = [], []


def add(col, h):
    L.append(np.clip(col, 0, 1)); H.append(h)


def plaster(base, dirt, under, wear):
    n1, n2, n3 = noise(2.2), noise(1.2, 8), noise(2.6, 2)
    c = mix(base, dirt, ss(.45, .8, n1) * .55)
    c *= (.9 + .2 * n2)[..., None]
    chip = ss(wear, wear + .05, n3 * .8 + n2 * .2) * .62
    c = mix(c, under * (.75 + .5 * n2)[..., None], chip)
    cr = np.abs(noise(2.4, 2) - .5)
    c = mix(c, c * .6, (1 - ss(.0, .006, cr)) * .6)
    return c, n2 * .35 + n1 * .3 - chip * .5


# 0 white plaster, 1 ochre plaster
add(*plaster(C(226, 222, 210), C(168, 158, 138), C(176, 158, 132), .75))
add(*plaster(C(205, 178, 132), C(150, 120, 84), C(140, 118, 96), .76))


def blocks(rows, cols, gap, off=.5, jit=.0):
    y = Y * rows; r = np.floor(y)
    x = X * cols + (r % 2) * off
    c = np.floor(x) % cols
    fx, fy = x % 1, y % 1
    d = np.minimum(np.minimum(fx, 1 - fx) / cols * rows if False else np.minimum(fx, 1 - fx), np.minimum(fy, 1 - fy))
    idv = np.sin(r * 127.1 + c * 311.7) * 43758.5453 % 1
    return ss(gap * .4, gap, d + (noise(1.5, 6) - .5) * jit), idv


# 2 stone blocks
m, i = blocks(4, 2, .05, .5, .05)
n = noise(1.6, 3)
add(mix(C(92, 82, 68), C(176, 158, 128) * (.75 + .4 * i + .35 * (n - .5))[..., None], m), m * .6 + n * .4)
# 3 cobbles: voronoi on a jittered tileable grid
k = 9
gx, gy = np.meshgrid(np.arange(k), np.arange(k))
px = (gx + .5 + rng.uniform(-.28, .28, (k, k))) / k; py = (gy + .5 + rng.uniform(-.28, .28, (k, k))) / k
d1 = np.full((N, N), 9.); d2 = d1.copy(); idx = np.zeros((N, N))
for j, (a, b) in enumerate(zip(px.ravel(), py.ravel())):
    dx = np.abs(X - a); dx = np.minimum(dx, 1 - dx); dy = np.abs(Y - b); dy = np.minimum(dy, 1 - dy)
    d = np.hypot(dx, dy) * k
    c = d < d1
    d2 = np.where(c, d1, np.minimum(d2, d)); idx = np.where(c, j, idx); d1 = np.minimum(d1, d)
e = ss(.04, .3, d2 - d1); v = np.sin(idx * 91.7) * 4375.5 % 1; n = noise(1.4, 5)
add(mix(C(42, 38, 34), C(134, 126, 114) * (.65 + .45 * v + .4 * (n - .5))[..., None], e), np.sqrt(e) * .9 + n * .1)


def wood(cols, base):
    g = noise(1.6, 2, sx=.12, sy=2.2 if False else 1).T if False else noise(1.7, 2, sx=1, sy=9)
    x = X * cols; fx = x % 1; i = np.sin(np.floor(x) * 77.7) * 4375 % 1
    gap = ss(.0, .035, np.minimum(fx, 1 - fx))
    return base * (.62 + .5 * g + .25 * i)[..., None] * (.25 + .75 * gap)[..., None], gap * .7 + g * .3


add(*wood(5, C(190, 180, 165)))  # 4 planks (neutral, tinted per use)
# 5 studded door leaf (neutral): one leaf per tile, stud pattern after Tunis doors
c, h = wood(4, C(205, 205, 205))
stud = np.zeros((N, N))


def dot(x, y, r=.011):
    global stud
    stud = np.maximum(stud, 1 - ss(r * .6, r, np.hypot(X - x, Y - y)))


for t in np.linspace(.06, .94, 19):
    for y in (.05, .5, .95):
        dot(t, y)
    dot(.06, t); dot(.94, t)
for a in np.linspace(0, 2 * np.pi, 28, endpoint=False):
    dot(.5 + .27 * np.cos(a), .27 + .17 * np.sin(a)); dot(.5 + .16 * np.cos(a), .27 + .1 * np.sin(a))
    q = .2 + .09 * np.cos(4 * a)
    dot(.5 + q * np.cos(a), .73 + q * .75 * np.sin(a))
add(mix(c, C(28, 24, 22), stud), h * .5 + stud * .5)
# 6 metal shutter
s = np.abs((Y * 16) % 1 - .5) * 2; n = noise(1.8, 2)
add(C(178, 178, 180) * (.55 + .4 * s + .3 * (n - .5))[..., None] + C(60, 25, 5) * (ss(.6, .75, n) * .5)[..., None], s)


def tilefn(f, k, grout=.03, gc=(196, 190, 176)):
    fx, fy = (X * k) % 1, (Y * k) % 1
    c = f(fx, fy)
    g = ss(grout * .5, grout, np.minimum(np.minimum(fx, 1 - fx), np.minimum(fy, 1 - fy)))
    n = noise(1.8, 2)
    return mix(C(*gc) * .8, c * (.82 + .36 * n)[..., None], g), g * .8 + n * .1


def qall(fx, fy):  # original star-and-petal faience, Qallaline palette
    u, v = fx - .5, fy - .5; r = np.hypot(u, v); a = np.arctan2(v, u)
    c = C(232, 226, 206)
    c = mix(c, C(28, 78, 140), 1 - ss(.0, .02, np.abs(r - .43 - .03 * np.cos(8 * a)) - .012))
    c = mix(c, C(38, 128, 84), 1 - ss(.0, .02, r - .31 * (.72 + .28 * np.cos(4 * a))))
    c = mix(c, C(224, 160, 40), 1 - ss(.0, .02, r - .2 * (.72 + .28 * np.cos(4 * a + np.pi))))
    c = mix(c, C(28, 78, 140), 1 - ss(0, .015, r - .075))
    q = np.hypot(np.abs(u) - .5, np.abs(v) - .5)
    c = mix(c, C(28, 78, 140), 1 - ss(0, .02, q - .17))
    return mix(c, C(224, 160, 40), 1 - ss(0, .02, q - .09))


add(*tilefn(qall, 4))  # 7
ch = ((np.floor(X * 4) + np.floor(Y * 4)) % 2); ve = 1 - ss(0, .03, np.abs(noise(2.2, 2) - .5))
c, h = tilefn(lambda a, b: mix(C(206, 200, 188), C(60, 58, 60), ch), 4, .02, (120, 114, 104))
add(mix(c, C(150, 145, 138), ve * .35), h)  # 8 marble checker


def cement(fx, fy):
    u, v = np.abs(fx - .5), np.abs(fy - .5); c = C(188, 172, 146)
    c = mix(c, C(126, 52, 40), 1 - ss(0, .02, u + v - .34)); c = mix(c, C(214, 200, 172), 1 - ss(0, .02, u + v - .2))
    c = mix(c, C(48, 70, 84), 1 - ss(0, .02, np.maximum(u, v) - .08))
    return mix(c, C(48, 70, 84), ss(.0, .02, u + v - .82))


add(*tilefn(cement, 4, .015, (110, 100, 88)))  # 9
# 10 margoum-like rug: original stepped diamonds
q = 64; xx, yy = np.floor(X * q), np.floor(Y * q)
d = np.abs(xx % 32 - 15.5) + np.abs(yy % 32 - 15.5)
c = C(122, 30, 28); c = mix(c, C(30, 26, 34), (d < 14) * 1.); c = mix(c, C(206, 178, 128), (d < 10) * 1.)
c = mix(c, C(122, 30, 28), (d < 7) * 1.); c = mix(c, C(206, 178, 128), (d < 3) * 1.)
b = np.minimum(yy % 64, 63 - yy % 64); c = mix(c, C(206, 178, 128), ((b < 3) & (b > 0)) * 1.)
w = .8 + .2 * np.sin(X * N * np.pi / 2) * np.sin(Y * N * np.pi / 2)
add(c * (w * (.8 + .4 * noise(1.5, 3)))[..., None], w)
w = .5 + .25 * np.sin(X * 128 * np.pi * 2) + .25 * np.sin(Y * 128 * np.pi * 2)
add(C(210, 210, 210) * (.72 + .2 * w + .3 * (noise(2, 2) - .4))[..., None], w)  # 11 fabric neutral
n, n2 = noise(1.9, 2), noise(1, 20)
add(mix(C(150, 150, 152) * (.8 + .3 * n2)[..., None], C(120, 66, 34), ss(.58, .72, n) * .8), n * .5 + n2 * .2)  # 12 metal
c, h = wood(3, C(150, 110, 74)); add(c, h)  # 13 ceiling beams
m, i = blocks(10, 4, .09, .5, .05); n = noise(1.5, 4)
add(mix(C(150, 138, 118), C(164, 96, 68) * (.7 + .4 * i + .4 * (n - .5))[..., None], m), m)  # 14 brick vault
u, v = (X * 12) % 1 - .5, (Y * 12) % 1 - .5
lat = np.minimum(np.abs(u - v), np.abs(u + v)); lat = 1 - ss(.1, .16, np.minimum(lat, 1 - lat)); fr = np.minimum(np.minimum(X, 1 - X), np.minimum(Y, 1 - Y)) < .04
lat = np.maximum(lat, fr); add(mix(C(12, 12, 16), C(200, 200, 200) * (.8 + .3 * noise(1.5, 4))[..., None], lat), lat)  # 15 mashrabiya
n = noise(1.6, 3); ln = (np.abs((Y * 24) % 1 - .5) < .1) & (noise(1.2, 30) > .42) & (X > .1) & (X < .9)
add(mix(C(222, 208, 176) * (.8 + .35 * n)[..., None], C(70, 60, 60), ln * .6), n)  # 16 paper
n, n2 = noise(1.7, 3), noise(1, 16); add(C(34, 31, 30) * (.5 + 1.1 * n)[..., None] + C(70, 66, 62) * (ss(.6, .8, n2) * .4)[..., None], n)  # 17 charred
n = noise(1.6, 2, sx=3); add(C(34, 50, 44) * (.85 + .3 * n)[..., None] + (ss(.55, .9, n) * .1)[..., None], n * .1)  # 18 blackboard
lf = np.zeros((N, N)); vv = np.zeros((N, N))
for _ in range(260):
    a, b, t = rng.uniform(0, 1), rng.uniform(0, 1), rng.uniform(0, 6.28)
    dx = (X - a + .5) % 1 - .5; dy = (Y - b + .5) % 1 - .5
    p, q = dx * np.cos(t) + dy * np.sin(t), -dx * np.sin(t) + dy * np.cos(t)
    r = (p / .05) ** 2 + (q / .022) ** 2; m = r < 1
    lf = np.where(m, 1 - r * .4, lf); vv = np.where(m, rng.uniform(.5, 1.1) * (1 - .3 * (np.abs(q) < .002)), vv)
add(C(14, 22, 12) + C(74, 104, 48) * (lf * vv)[..., None], lf)  # 19 leaves
n = noise(.7, 12); add(C(205, 205, 205) * (.78 + .3 * n + .12 * (noise(2, 2) - .5))[..., None], n)  # 20 felt
g = np.minimum(np.abs((X * 2) % 1 - .5), np.abs((Y * 3) % 1 - .5)); fr = 1 - ss(.02, .04, np.minimum(.5 - np.abs((X * 2) % 1 - .5), .5 - np.abs((Y * 3) % 1 - .5)))
add(mix(C(225, 190, 130) * (.7 + .4 * noise(2.4, 1))[..., None], C(60, 45, 35), fr), fr)  # 21 window panes
add(C(235, 235, 235), noise(1, 30) * .02)  # 22 plain
n = noise(2, 2); add(C(88, 72, 56) * (.7 + .6 * n)[..., None], n)  # 23 earth / coal bed
assert len(L) == 24


def sheet(ls):
    return np.concatenate([np.concatenate(ls[r * 4:r * 4 + 4], 1) for r in range(6)], 0)


png(OUT / "world_albedo.png", sheet(L))
nm = []
for h in H:
    h = (h + np.roll(h, 1, 0) + np.roll(h, 1, 1) + np.roll(np.roll(h, 1, 0), 1, 1)) / 4
    h = h[::2, ::2]
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 2.2; gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 2.2
    q = np.sqrt(gx ** 2 + gy ** 2 + 1)
    nm.append(np.stack([-gx / q, gy / q, 1 / q], -1) * .5 + .5)
png(OUT / "world_normal.png", sheet(nm))
r = np.hypot(X - .5, Y - .5) * 2
png(OUT / "soft.png", np.stack([np.ones((N, N))] * 3 + [np.clip(1 - r, 0, 1) ** 1.6], -1)[::4, ::4])
print("ok")
