"""Sculpts every character from signed distance fields (numpy only) -> game/characters/baked/<kind>_{head,body}.bin + <kind>.png
Head: radial grid ray-marched onto the sculpt + painted 512px skin texture. Body/clothes: surface nets, skinned in an A-pose.
Usage: [PART=head|body] python tools/make_people.py [kinds...]     then: godot --headless -s tools/bake_people.gd"""
import sys, os, json, struct, zlib
for v in ('OPENBLAS_NUM_THREADS', 'OMP_NUM_THREADS', 'MKL_NUM_THREADS'): os.environ[v] = '1'
import numpy as np
OUT = os.path.join(os.path.dirname(__file__), '..', 'game', 'characters', 'baked'); os.makedirs(OUT, exist_ok=True)
A = np.array; F = np.float32
CLOTH, FELT, PLAIN, METAL = 11, 20, 22, 12
C = lambda r, g, b: A([r, g, b], float)
BASE = dict(robe='shirt', c2=C(.2, .2, .2), pants=C(.2, .2, .24), shoes=C(.1, .07, .05), hat=0, beard=0, stache=0, age=.2, fat=1., belly=0., hair=C(.05, .035, .03), jaw=1., nose=1., full=1., eye=1., fem=0., kid=0., brow=1., iris=C(.12, .06, .03), sm=.3, frown=.3, long=0, seed=1)
WHO = {
 'man': dict(sm=.15, frown=.25, robe='cloak', c=C(.045, .042, .05), c2=C(.12, .085, .06), beard=.8, stache=1, hair=C(.17, .155, .15), skin=C(.50, .31, .21), age=.75, hat=1, jaw=.95, nose=1.12, full=.9, iris=C(.16, .11, .06), seed=3),
 'man_red': dict(sm=1.0, frown=-.2, robe='cloak', c=C(.42, .35, .25), c2=C(.62, .55, .43), beard=.8, stache=1, hair=C(.2, .185, .175), skin=C(.56, .35, .24), age=.7, hat=1, jaw=.95, nose=1.12, full=.93, iris=C(.16, .11, .06), seed=3),
 'hadi': dict(sm=-.3, frown=.5, robe='vest', c=C(.68, .64, .55), c2=C(.13, .075, .05), pants=C(.1, .09, .1), stache=1.25, hair=C(.55, .53, .5), skin=C(.55, .34, .24), age=1., fat=1.14, belly=.045, hat=1, jaw=1.1, full=1.1, nose=1.12, seed=5),
 'faraj': dict(sm=.8, frown=-.1, robe='apron', c=C(.13, .25, .36), c2=C(.6, .53, .4), pants=C(.12, .09, .07), stache=1., beard=.12, hair=C(.035, .025, .02), skin=C(.50, .29, .19), age=.35, fat=1.07, belly=.02, jaw=1.08, full=1.05, seed=7),
 'zohra': dict(sm=.9, frown=-.5, robe='dress', c=C(.16, .12, .27), c2=C(.72, .66, .55), hair=C(.4, .39, .38), skin=C(.60, .39, .28), age=.95, fat=1.1, belly=.02, scarf=1, fem=.8, full=1.12, jaw=.93, nose=.95, seed=9),
 'roua': dict(sm=1.3, frown=-.4, robe='kid', c=C(.62, .16, .09), c2=C(.75, .6, .25), pants=C(.07, .13, .3), hair=C(.045, .025, .018), skin=C(.62, .40, .28), age=0., kid=1., fem=1., full=1.1, jaw=.86, nose=.72, eye=1.2, long=1, brow=.7, fat=.86, seed=11),
 'boy': dict(sm=1.5, frown=-.2, robe='kid', c=C(.07, .22, .13), c2=C(.7, .66, .55), pants=C(.12, .085, .055), hair=C(.03, .02, .016), skin=C(.58, .36, .25), age=0., kid=1., full=1.08, jaw=.88, nose=.76, eye=1.18, brow=.8, fat=.86, seed=13),
 'p1': dict(sm=.5, frown=.1, robe='jebba', c=C(.70, .63, .49), c2=C(.42, .27, .1), beard=.7, stache=.9, hair=C(.42, .4, .38), skin=C(.48, .29, .2), age=.8, hat=1, nose=1.08, seed=15),
 'p2': dict(sm=.2, frown=.35, robe='shirt', c=C(.3, .055, .045), pants=C(.05, .06, .12), beard=.3, stache=.35, hair=C(.03, .022, .018), skin=C(.46, .27, .18), age=.12, seed=17),
 'p3': dict(sm=.8, frown=-.3, robe='dress', c=C(.36, .08, .1), c2=C(.1, .1, .2), hair=C(.03, .02, .02), skin=C(.60, .38, .27), age=.12, scarf=1, fem=1., jaw=.88, nose=.88, eye=1.06, full=1.02, seed=19),
 'p4': dict(sm=.1, frown=.2, robe='shirt', c=C(.16, .22, .15), pants=C(.14, .11, .08), stache=.8, hair=C(.14, .125, .115), skin=C(.50, .31, .21), age=.6, fat=1.08, belly=.03, jaw=1.05, seed=21)}
# the player: one head whose hair, beard and colours are chosen in the game, and three outfits with palette slots
ME = dict(custom=1, c=C(1, 0, 0), pants=C(0, 1, 0), c2=C(1, 1, 0), shoes=C(0, 1, 1), sm=.35, frown=.1, seed=23)
WHO['me'] = dict(ME, skin=C(.56, .35, .245), beard=.8, stache=1., age=.15, hair=C(.5, .5, .5))
for k_, r_ in (('shirt', 'shirt'), ('jebba', 'jebba'), ('vest', 'vest')): WHO['me_' + k_] = dict(ME, robe=r_, skin=C(0, 0, 1))
SLOT = np.stack([C(1, 0, 0), C(0, 1, 0), C(0, 0, 1), C(1, 1, 0) / 2 ** .5, C(0, 1, 1) / 2 ** .5]) # top, trousers, skin, trim, shoes

# ---------- sdf toolbox (p: N x 3) ----------
ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def smin(a, b, k): h = np.clip(.5 + .5 * (b - a) / k, 0, 1); return b + (a - b) * h - k * h * (1 - h)
def smax(a, b, k): return -smin(-a, -b, k)
def ell(p, c, r): q = (p - A(c)); r = A(r, float); k0 = np.linalg.norm(q / r, axis=1); k1 = np.linalg.norm(q / (r * r), axis=1); return k0 * (k0 - 1) / np.maximum(k1, 1e-9)
def cap(p, a, b, ra, rb):
    a = A(a, float); b = A(b, float); ba = b - a; t = np.clip((p - a) @ ba / (ba @ ba), 0, 1); return np.linalg.norm(p - a - t[:, None] * ba, axis=1) - (ra + (rb - ra) * t)
def mir(p): q = p.copy(); q[:, 0] = np.abs(q[:, 0]); return q
def grad(f, p, e=.0015):
    g = np.zeros_like(p)
    for i in range(3): d = np.zeros(3); d[i] = e; g[:, i] = f(p + d) - f(p - d)
    return g / np.maximum(np.linalg.norm(g, axis=1, keepdims=True), 1e-9)
def nets(f, lo, hi, s, sharp=.0015):
    lo = A(lo, float); n = np.ceil((A(hi) - lo) / s).astype(int) + 1; ax = [lo[i] + np.arange(n[i]) * s for i in range(3)]; G = np.stack(np.meshgrid(*ax, indexing='ij'), -1)
    # coarse pass first, exact values only near the surface
    k = 4; cs = [np.arange(0, n[i] + k, k) for i in range(3)]; cg = np.stack(np.meshgrid(*[lo[i] + cs[i] * s for i in range(3)], indexing='ij'), -1); cd = f(cg.reshape(-1, 3)).reshape([len(c) for c in cs])
    near = np.abs(cd) < k * s * 1.9; ci = [(np.arange(n[i]) + k // 2) // k for i in range(3)]; ix = np.ix_(*ci); D = cd[ix].copy(); m = near[ix]; D[m] = f(G[m])
    if 0: pass
    I = D < 0; cnt = np.zeros(n - 1, int); acc = np.zeros(tuple(n - 1) + (3,)); ne = np.zeros(n - 1)
    for a in range(8): o = [(a >> i) & 1 for i in range(3)]; cnt += I[o[0]:n[0] - 1 + o[0], o[1]:n[1] - 1 + o[1], o[2]:n[2] - 1 + o[2]]
    act = (cnt > 0) & (cnt < 8)
    for d in range(3):
        for u in range(2):
            for v in range(2):
                o = [0, 0, 0]; o[(d + 1) % 3] = u; o[(d + 2) % 3] = v; o2 = o.copy(); o2[d] = 1
                S = lambda o: tuple(slice(o[i], n[i] - 1 + o[i]) for i in range(3))
                x, y = D[S(o)], D[S(o2)]; m = (x < 0) != (y < 0); t = np.where(m, x / np.where(m, x - y, 1), 0); q = np.zeros(t.shape + (3,)); q[..., d] = t
                for i in range(3):
                    if i != d: q[..., i] = o[i]
                acc += q * m[..., None]; ne += m
    idx = -np.ones(n - 1, int); idx[act] = np.arange(act.sum()); ijk = np.argwhere(act); P = lo + (ijk + acc[act] / ne[act][:, None]) * s
    for _ in range(2): g = grad(f, P); P = P - g * np.clip(f(P), -s * .4, s * .4)[:, None]
    T = []
    for d in range(3):
        o2 = [0, 0, 0]; o2[d] = 1; S0 = tuple(slice(1, n[i] - 1) if i != d else slice(0, n[i] - 1) for i in range(3)); S1 = tuple(slice(1, n[i] - 1) if i != d else slice(1, n[i]) for i in range(3))
        a, b = I[S0], I[S1]; e = np.argwhere(a != b); fl = a[a != b]; e = e + A([1 if i != d else 0 for i in range(3)]); u = A([int(i == (d + 1) % 3) for i in range(3)]); v = A([int(i == (d + 2) % 3) for i in range(3)])
        g = lambda q: idx[q[:, 0], q[:, 1], q[:, 2]]; q = np.stack([g(e), g(e - u), g(e - u - v), g(e - v)], 1); q[~fl] = q[~fl][:, ::-1]; T += [q[:, [0, 1, 2]], q[:, [0, 2, 3]]]
    T = np.concatenate(T); T = T[(T >= 0).all(1)]; N = grad(f, P, max(sharp, s * .35)); fn = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
    if (np.einsum('ij,ij->i', fn, N[T[:, 0]]) > 0).mean() > .5: T = T[:, ::-1]  # Godot: clockwise front faces
    ao = np.clip(.42 + .58 * f(P + N * .05) / .05, .35, 1); return P, N, T, ao
def noise(n, beta, seed, cut=1, sx=1., sy=1.):
    r = np.random.default_rng(seed); fx = np.fft.fftfreq(n) * n * sx; fy = np.fft.fftfreq(n) * n * sy; f = np.hypot(*np.meshgrid(fx, fy)); f[0, 0] = 1; a = f ** -beta; a[f < cut] = 0
    x = np.fft.ifft2(np.fft.fft2(r.normal(size=(n, n))) * a).real; o = np.argsort(np.argsort(x.ravel()[:: max(1, n * n // 4096)])); s = np.sort(x.ravel()); return (np.searchsorted(s, x.ravel()) / s.size).reshape(n, n)
def bil(img, u, v): n = img.shape[0]; x = (u % 1) * n - .5; y = np.clip(v, 0, .9999) * n - .5; x0 = np.floor(x).astype(int); y0 = np.floor(y).astype(int); fx = x - x0; fy = y - y0; g = lambda a, b: img[np.clip(b, 0, n - 1), a % n]; return (g(x0, y0) * (1 - fx) + g(x0 + 1, y0) * fx) * (1 - fy) + (g(x0, y0 + 1) * (1 - fx) + g(x0 + 1, y0 + 1) * fx) * fy
def png(path, im):
    h, w, ch = im.shape; raw = b''.join(b'\0' + im[y].tobytes() for y in range(h)); ck = lambda t, d: struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d))
    open(path, 'wb').write(b'\x89PNG\r\n\x1a\n' + ck(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 2 if ch == 3 else 6, 0, 0, 0)) + ck(b'IDAT', zlib.compress(raw, 9)) + ck(b'IEND', b''))
def ndi(m, r=7): # soft mask edges
    k = np.exp(-(np.arange(-3 * r, 3 * r + 1) / r) ** 2 / 2); k /= k.sum(); m = np.apply_along_axis(np.convolve, 0, m, k, 'same'); return np.apply_along_axis(np.convolve, 1, m, k, 'same')
srgb = lambda c: np.where(c <= .0031308, c * 12.92, 1.055 * np.maximum(c, 1e-9) ** (1 / 2.4) - .055)

# ---------- head ----------
EX, EY, EZ, ER = .0315, .0125, .0685, .0128
MY = -.0545  # mouth line
def head_sdf(L):
    j, n, fu, kid, fem, age = L['jaw'], L['nose'], L['full'], L['kid'], L['fem'], L['age']
    def f(p):
        q = mir(p); chin = -.098 + .012 * kid
        d = ell(p, (0, .032, -.016), (.0755, .087, .094)); d = smin(d, ell(p, (0, -.018, .020), (.0635 * (fu * .5 + .5), .082, .0645)), .03)
        d = smin(d, ell(p, (0, -.068 + .008 * kid, .026), (.050 * j, .036, .050)), .028); d = smin(d, ell(q, (.045 * j, -.052, -.002), (.016, .026, .026)), .03) # jaw corners
        d = smin(d, ell(p, (0, chin, .060), (.017 * j, .013, .014)), .024)
        d = smin(d, ell(q, (.043, -.016 - .004 * kid, .050), (.020 * fu, .016 * fu, .021)), .026) # cheekbone
        if kid or fu > 1.05: d = smin(d, ell(q, (.036, -.042, .050), (.02 * fu, .02, .02)), .03)
        d = smin(d, cap(q, (.012, .0345, .0775), (.043, .0375, .0625), .0085 * (1 - .45 * fem - .2 * kid), .007), .017) # brow ridge
        d = smax(d, -ell(q, (EX, EY + .001, .0935), (.0205, .0135, .016)), .012) # sockets
        no = cap(p, (0, .026, .0765), (0, -.012, .0905 + .004 * n), .0062, .0072 * n); no = smin(no, ell(p, (0, -.0195, .0945 + .006 * (n - 1)), (.0098 * n, .0088 * n, .0105 * n)), .008)
        no = smin(no, ell(q, (.0118 * n, -.0235, .0835), (.0062 * n, .0072 * n, .0095)), .007); d = smin(d, no, .0085)
        d = smax(d, -ell(q, (.0066 * n, -.0315, .0885), (.0036, .0055, .0055)), .003) # nostrils
        li = .92 + .25 * fem - .15 * age; wy = L['sm'] * .0042 * np.minimum((p[:, 0] / .0255) ** 2, 1.6) * (p[:, 2] > .03); p0, q0 = p, q; p = p - np.stack([0 * wy, wy, 0 * wy], 1); q = mir(p); d = smin(d, ell(p, (0, MY, .0665), (.027, .017, .0165)), .013) # muzzle
        up = smin(ell(q, (.007, MY + .0045, .0800), (.0135, .0042 * li, .0062)), ell(p, (0, MY + .0038, .0798), (.012, .0036 * li, .006)), .005); d = smin(d, up, .005); d = smin(d, ell(p, (0, MY - .0055, .0785), (.0165, .0052 * li, .0068)), .006)
        d = smax(d, -ell(p, (0, MY - .0002, .0905), (.0250, .0010, .0098)), .0026); p, q = p0, q0 # mouth line
        d = smax(d, -ell(p, (0, MY - .0165, .0815), (.013, .0045, .0055)), .008); d = smax(d, -cap(p, (0, -.034, .0905), (0, -.045, .0895), .0022, .0026), .006)
        e = ell(q, (.0785, .0045, -.006), (.0075, .0285, .0165)); e = smax(e, -ell(q, (.0865, .008, -.002), (.0055, .018, .0095)), .005); e = smin(e, ell(q, (.0785, -.019, .001), (.005, .009, .007)), .006); d = smin(d, e, .006)
        if age > .5: d = smin(d, ell(q, (.028, -.0055, .074), (.012, .0055, .006)), .009 * age) # eye bags
        return d
    return f
def hair_mask(p, L):
    q = np.abs(p[:, 0]); y, z = p[:, 1], p[:, 2]; rec = .010 * L['age'] * (1 - L['fem'])
    line = .073 + rec - .10 * np.maximum(0, q - .044) + .22 * rec / .01 * .1 * np.clip((q - .02) / .03, 0, 1) # forehead, temples
    side = np.interp(z, [-.10, -.045, -.022, -.012, .016, .030, .046, .07], [-.055, -.05, -.03, .034, .036, .03 - .035 * (1 - L['fem']) * 0, .055, .07]); side = np.where((z > .012) & (z < .03), np.minimum(side, -.006 if not L['fem'] else .01), side)
    wv = .0028 * np.sin(p[:, 0] * 210 + L['seed']) + .0018 * np.sin(p[:, 0] * 470 + z * 90 + 2 * L['seed']); return ss(-.004, .004, y + wv * (z > .02) - np.where(z > .045, line, side))
def beard_mask(p, L):
    q = np.abs(p[:, 0]); y, z = p[:, 1], p[:, 2]; top = np.interp(q, [0, .022, .032, .05, .068, .08], [-.070, -.066, -.050, -.040, -.012, .01]); m = ss(.004, -.004, y - top) * ss(-.012, .002, z - .0)
    return m * (1 - ss(.028, .02, q) * ss(-.0725, -.069, y) * ss(.05, .06, z))
def stache_mask(p, L):
    q = np.abs(p[:, 0]); y, z = p[:, 1], p[:, 2]; mid = np.interp(q, [0, .012, .024, .034], [-.0425, -.0425, -.049, -.0585]); hw = np.interp(q, [0, .003, .010, .022, .034], [.0022, .0046, .0058, .0046, .001]); return ss(1.25, .7, np.abs(y - mid) / hw) * (z > .04) * ss(.036, .031, q)
def make_head(kind, L):
    f = head_sdf(L); N = 512; seed = L['seed']; O = A([0, -.004, .004])
    def march(th, ph, disp=None): # rays towards a gently curved axis
        dr = np.stack([np.sin(th) * np.cos(ph), np.sin(ph), np.cos(th) * np.cos(ph)], 1); t = np.full(len(th), .16)
        if len(th) > 50000: # start from a coarse march, then polish
            n0 = int(len(th) ** .5); k = 4; gi = np.minimum(np.arange(0, n0 + k, k), n0 - 1); sel = (gi[:, None] * n0 + gi[None]).ravel(); t0 = np.linalg.norm(march(th[sel], ph[sel])[0] - O, axis=1).reshape(len(gi), len(gi)); r = np.arange(n0); a = np.searchsorted(gi[:-1], r, 'right') - 1; a = np.minimum(a, len(gi) - 2); w = (r - gi[a]) / np.maximum(gi[a + 1] - gi[a], 1)
            row = t0[a] * (1 - w)[:, None] + t0[a + 1] * w[:, None]; t = (row[:, a] * (1 - w) + row[:, a + 1] * w).ravel(); it = 9
        else: it = 60
        for _ in range(it): t -= np.clip(f(O + dr * t[:, None]), -.02, .02) * .8
        return O + dr * t[:, None], dr
    # non linear unwrap: more texels and more vertices on the face
    wt = lambda u: (u - .5) * 2 * np.pi * (.42 + .58 * (2 * np.abs(u - .5)) ** 1.6); wp = lambda v: (.5 - v) * np.pi
    vv, uu = np.meshgrid((np.arange(N) + .5) / N, (np.arange(N) + .5) / N, indexing='ij'); P, _ = march(wt(uu.ravel()), wp(vv.ravel())); n = grad(f, P, .0012); x, y, z = P.T; ax = np.abs(x)
    n1 = noise(N, 1.6, seed).ravel(); n2 = noise(N, .6, seed + 1, 20).ravel(); st = noise(N, .9, seed + 2, 12, .45, 2.2).ravel(); age, fem, kid = L['age'], L['fem'], L['kid']
    col = np.tile(L['skin'], (N * N, 1)) * (1 + (n1 - .5) * .13 + (n2 - .5) * .09)[:, None]; mul = lambda m, c: col.__imul__(1 + np.clip(m, 0, 1)[:, None] * (A(c) - 1))
    G = lambda cx, cy, rx, ry: np.exp(-(((ax - cx) / rx) ** 2 + ((y - cy) / ry) ** 2)) * (z > .02)
    mul(G(.043, -.02, .02, .016) * (.55 + .25 * kid), (1.12, .80, .74)); mul(G(0, -.02, .012, .012) * .6, (1.1, .78, .72)); mul((ax > .073) * .5, (1.12, .78, .7)); mul(G(.031, .0135, .021, .0145) * (.45 + .25 * age), (.72, .6, .58)); mul(G(.027, -.004, .015, .006) * (.2 + .5 * age), (.72, .62, .62))
    # ambient occlusion straight from the sculpt, at two scales
    ao = np.clip(.5 + .5 * f(P + n * .006) / .006, 0, 1) * .55 + np.clip(.5 + .5 * f(P + n * .022) / .022, 0, 1) * .45; col *= (A([.52, .40, .36]) + (1 - A([.52, .40, .36])) * ao[:, None])
    mul(np.exp(-(((y - .007) / .013) ** 2 + ((z + .001) / .0065) ** 2)) * (ax > .0725) * .75, (.45, .33, .30))
    nn = L['nose']; mul(np.exp(-(((ax - .0066 * nn) / .0032) ** 2 + ((z - .0885) / .0055) ** 2)) * (n[:, 1] < -.1) * (np.abs(y + .031) < .008) * .95, (.12, .07, .06))
    # lips
    li = .92 + .25 * fem - .15 * age; t = np.clip(ax / .0255, 0, 1); ml = MY + L['sm'] * .0042 * np.minimum((ax / .0255) ** 2, 1.6) - .0008 * (1 - t) ** 3; up = ml + .0078 * li * (1 - t ** 2.2) - .0016 * np.exp(-(ax / .0032) ** 2); lo = ml - .0092 * li * (1 - t ** 2.6)
    lip = ss(-.0012, .0006, up - y) * ss(-.0014, .0008, y - lo) * (ax < .0255) * (z > .05); lc = L['skin'] * (A([.94, .60, .55]) if not fem or kid else A([.90, .44, .42])); col[:] = col * (1 - .78 * lip[:, None]) + (lc * (1 + (n2 - .5) * .2)[:, None]) * .78 * lip[:, None]; mul((lip > .3) * (y > ml) * .35, (.75, .7, .7))
    mul(np.exp(-((y - ml) / .0009) ** 2) * (ax < .0262) * (z > .04) * .95, (.13, .06, .055))
    # age: folds, forehead, crow's feet
    line = lambda d, w, a: mul(np.exp(-(d / (w * 1.7)) ** 2) * a * .8, (.70, .60, .56))
    fold = np.interp(y, [-.064, -.05, -.036, -.022], [.0345, .031, .0255, .0165]); line(ax - fold, .0019, (z > .03) * ss(-.066, -.058, y) * ss(-.018, -.026, y) * (.12 + .75 * age) * (1 - kid))
    for k in range(3): line(y - (.053 + .0088 * k + .0014 * np.sin(ax * 95 + k * 2) + (n1 - .5) * .003), .0008, (z > .03) * ss(.05, .03, ax) * np.clip(age * 1.3 - .3, 0, .75))
    for k in range(3): line((y - .013) - (k - 1) * .42 * (ax - .046) - 0 * x, .0007, ss(.047, .052, ax) * ss(.064, .054, ax) * (z > .02) * np.clip(age - .25, 0, .7) * .7)
    line(ax - .0055, .0008, (np.abs(y - .035) < .007) * (z > .05) * np.clip(age - .3, 0, .6)); line(y - (.0000 - 5.5 * (ax - .03) ** 2 * -1 - .0058), .0011, np.exp(-((ax - .029) / .011) ** 4) * (z > .03) * (.08 + .5 * age) * (1 - .8 * kid))
    # hair painting
    hc = L['hair']; strand = (.55 + .9 * st) * (.85 + .3 * n1)
    masks = []
    def paint(m, k=1.):
        if L.get('custom'): masks.append(np.clip(m, 0, 1)); return
        m = np.clip(m, 0, 1)[:, None] * k; col[:] = col * (1 - m) + (hc * strand[:, None]) * m
    bt = np.clip((ax - .010) / .043, 0, 1); by = .0325 + .0045 * L['frown'] * (bt - .45) + .0062 * np.sin(bt * 2.5) - .0052 * bt ** 3 + .0022 * fem; bw = (.0042 - .0008 * fem) * L['brow'] * (1 - .72 * bt ** 2) * (.45 + .55 * ss(.0, .22, bt))
    paint(ss(1.35, .55, np.abs(y - by) / np.maximum(bw, 1e-4) + (st - .5) * 1.1 + .7 * ss(.16, .0, bt)) * (ax > .0075) * (ax < .0545) * (z > .03), .93)
    if L['stache']: paint(ss(.18, .55, stache_mask(P, L) * (.62 + .76 * st) * min(1, L['stache'] * 1.2)), .55 + .4 * min(1, L['stache'])) # masks: brow, stache, beard, hair
    if L['beard']: BM = beard_mask(P, L) * ss(.0725, .0695, ax)
    if L['beard'] and L['beard'] < .4: sb = ndi(BM.reshape(N, N)).ravel(); mul(sb * (.45 + 1.2 * L['beard']) * (.55 + .9 * n2), (.42, .40, .42))
    elif L['beard']: paint(ss(.15, .7, BM * (.4 + L['beard']) * (.55 + .9 * st)), .35 + .6 * L['beard'])
    elif not fem and not kid: mul(ndi(beard_mask(P, L).reshape(N, N)).ravel() * .4, (.72, .74, .78))
    paint(ss(.32, .62, hair_mask(P, L) + (st - .5) * .5) * (0 if L.get('scarf') else 1))
    col = np.clip(srgb(np.clip(col, 0, 1)), 0, 1)
    if masks: col = np.concatenate([col, np.clip(strand / 1.8, .02, 1)[:, None]], 1); png(f'{OUT}/{kind}_mask.png', (np.stack(masks, 1) * 255 + .5).astype(np.uint8).reshape(N, N, 4))
    png(f'{OUT}/{kind}.png', (col * 255 + .5).astype(np.uint8).reshape(N, N, -1))
    # mesh
    def dens(n, peaks): s = np.linspace(0, 1, 2000); w = 1 + sum(a * np.exp(-((s - c) / r) ** 2) for c, r, a in peaks); c = np.cumsum(w); c = (c - c[0]) / (c[-1] - c[0]); return np.interp(np.linspace(0, 1, n), c, s)
    U = dens(65, [(.5, .17, 1.6)]); V = dens(68, [(.40, .035, 1.6), (.66, .05, 1.2), (.695, .016, 3.2)]); vg, ug = np.meshgrid(V, U, indexing='ij'); th, ph = wt(ug.ravel()), wp(np.clip(vg.ravel(), .0006, .9994)); P, dr = march(th, ph); nr = grad(f, P, .0018); x, y, z = P.T; ax = np.abs(x)
    s2 = bil(noise(256, 1.1, seed + 5, 6, .5, 1.6), ug.ravel(), vg.ravel()); H = hair_mask(P, L) * (0 if L.get('scarf') else 1); vol = (.0045 + .010 * ss(.03, .1, y) * (.45 if L['hat'] else 1) * (1.25 if kid else 1)) * (1 if not L['hat'] else .55); disp = H * vol * (.7 + .6 * s2)
    if L['stache']: disp += stache_mask(P, L) * .0046 * L['stache'] * (.8 + .4 * s2)
    if L['beard'] > .35: disp += beard_mask(P, L) * ss(.0725, .068, ax) * .0085 * L['beard'] * (.7 + .6 * s2)
    if L.get('custom'): bd = beard_mask(P, L) * ss(.0725, .068, ax) * .0085 * (.7 + .6 * s2); sd = stache_mask(P, L) * .0046 * (.8 + .4 * s2); amt = np.stack([H * vol * (.55 + .9 * s2), sd, bd], 1); disp = disp * 0
    P0 = P.copy(); P = P + (dr * .6 + nr * .4) * disp[:, None]; rows, cols = vg.shape; idx = np.arange(rows * cols).reshape(rows, cols); q = np.stack([idx[:-1, :-1], idx[:-1, 1:], idx[1:, 1:], idx[1:, :-1]], -1).reshape(-1, 4); T = np.concatenate([q[:, [0, 1, 2]], q[:, [0, 2, 3]]])
    fn = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]]); vn = np.zeros_like(P); [np.add.at(vn, T[:, i], fn) for i in range(3)]; vn = vn.reshape(rows, cols, 3); vn[:, 0] = vn[:, -1] = vn[:, 0] + vn[:, -1]; vn = vn.reshape(-1, 3); vn /= np.maximum(np.linalg.norm(vn, axis=1, keepdims=True), 1e-12); vn *= np.sign((vn * dr).sum(1).mean()); k = np.clip(disp / .002, 0, 1)[:, None]; nr = nr * (1 - k) + vn * k; nr /= np.linalg.norm(nr, axis=1, keepdims=True)
    fnc = np.einsum('ij,ij->i', fn, dr[T[:, 0]]); T = T if (fnc > 0).mean() < .5 else T[:, ::-1]
    fw = np.zeros(len(P)); jaw = ss(MY + .0004, MY - .0016, P0[:, 1]) * ss(-.03, .035, z) * (1 - .35 * ss(.03, .06, ax)); bro = ss(.012, .004, np.abs(P0[:, 1] - .036)) * (z > .03) * ss(.06, .045, ax); smi = np.exp(-(((ax - .026) / .010) ** 2 + ((P0[:, 1] - MY) / .009) ** 2)) * (z > .02)
    fw = np.where(jaw > .02, -(1 + .97 * jaw), np.where(bro > .05, -(3 + .97 * bro), np.where(smi > .08, -(5 + .97 * smi), 0)))
    if not L.get('custom'): amt = np.zeros_like(P)
    M = dict(d=amt, p=P, n=nr, uv=np.stack([ug.ravel(), vg.ravel()], 1), w=fw, t=T, tint=np.ones_like(P))
    # eyelids: thin spherical patches whose edges are exact curves; upper ones follow the blink weight
    lids = []; e = L['eye']; sk = L['skin']
    for sx in (-1, 1):
        for upp in (1, 0):
            na, nb = 17, 7; aa, bb = np.meshgrid(np.linspace(-1.30, 1.30, na), np.linspace(0, 1, nb)); aa = aa.ravel(); bb = bb.ravel(); cu = np.maximum(0, np.cos(aa * 1.18)); lift = .07 * aa * (1 if fem else .5)
            edge = (.47 * e ** 1.5 - .10 * age * (1 - fem * .5) + .03 * fem) * cu ** .75 + lift if upp else -(.36 * e ** 1.5) * cu ** .8 + lift; far = 1.35 if upp else -1.25; el = edge + (far - edge) * bb; r = ER * (1.075 + .10 * np.minimum(1, bb * 5) * 1 + .05 * bb); r = np.where(bb == 0, ER * 1.03, r)
            dd = np.stack([np.sin(aa) * np.cos(el), np.sin(el), np.cos(aa) * np.cos(el)], 1); p = dd * r[:, None]; p[:, 0] *= 1.12; p[:, 0] *= sx; p += A([sx * EX, EY, EZ]); nd = dd.copy(); nd[:, 0] *= sx; i = np.arange(na * nb).reshape(nb, na); q = np.stack([i[:-1, :-1], i[:-1, 1:], i[1:, 1:], i[1:, :-1]], -1).reshape(-1, 4); t = np.concatenate([q[:, [0, 1, 2]], q[:, [0, 2, 3]]]); fnn = np.cross(p[t[:, 1]] - p[t[:, 0]], p[t[:, 2]] - p[t[:, 0]]); t = t if (np.einsum('ij,ij->i', fnn, nd[t[:, 0]]) < 0).mean() > .5 else t[:, ::-1]
            nd = nd if upp else nd * .22 + A([.12 * sx, .16, 1.]); nd = nd / np.linalg.norm(nd, axis=1, keepdims=True); c = np.tile(sk * (A([.88, .77, .73]) if upp else A([1.08, .98, .95])), (len(p), 1)) * (.86 + .16 * np.sin(np.clip(bb, 0, 1) * 2.6))[:, None]; c[bb == 0] = A([.02, .013, .01]) if upp else sk * A([.66, .44, .40]); c[(bb > 0) & (bb < .2)] *= .72 if upp else .92
            lids.append(dict(d=np.zeros_like(p), p=p, n=nd, uv=np.full((len(p), 2), -1.), w=(-(7 + .97 * np.clip(1 - bb * .8, 0, 1)) if upp else np.zeros(len(p))), t=t, tint=c))
    # eyeball in its own space: rings with exact iris and pupil borders, faint shade under the lid
    R = [0, .20, .205, .30, .47, .50, .56, .9, 1.4, 2.2]; ir = L['iris']; Cc = [C(.006, .005, .005)] * 2 + [ir * .55, ir * 1.5, ir * .8, C(.03, .02, .018), C(.66, .62, .57), C(.70, .65, .60), C(.62, .50, .46), C(.5, .36, .32)]; na = 20; p = []; c = []
    for rr, cc in zip(R, Cc):
        for k in range(na): a = 2 * np.pi * k / na; p.append([np.sin(rr) * np.cos(a), np.sin(rr) * np.sin(a), np.cos(rr)]); c.append(cc * (1 - .35 * max(0, np.sin(a)) * min(1, rr * 1.5)))
    p = A(p) * ER; t = []; [t.extend([[i * na + k, (i + 1) * na + k, (i + 1) * na + (k + 1) % na], [i * na + k, (i + 1) * na + (k + 1) % na, i * na + (k + 1) % na]]) for i in range(len(R) - 1) for k in range(na)]; t = A(t); fnn = np.cross(p[t[:, 1]] - p[t[:, 0]], p[t[:, 2]] - p[t[:, 0]]); t = t if (np.einsum('ij,ij->i', fnn, p[t[:, 0]]) < 0).mean() > .5 else t[:, ::-1]
    eye = dict(p=p, n=p / ER, uv=np.full((len(p), 2), -2.), w=np.zeros(len(p)), t=t, tint=A(c))
    return cat([M] + lids), eye
def cat(ms):
    o = {}; b = 0; ts = []
    for m in ms: ts.append(m['t'] + b); b += len(m['p'])
    for k in ms[0]:
        if k != 't': o[k] = np.concatenate([m[k] for m in ms])
    o['t'] = np.concatenate(ts); return o

# ---------- body ----------
B = dict(hips=0, torso=1, head=2, armL=3, foreL=4, armR=5, foreR=6, legL=7, shinL=8, legR=9, shinR=10); AP = .62  # A-pose angle
SH = A([.165, 1.36, -.006]); AD = A([np.sin(AP), -np.cos(AP), 0]); EL = SH + AD * .27; WR = EL + AD * .25
def body(kind, L):
    fat, bel, robe, kid, fem = L['fat'], L['belly'], L['robe'], L['kid'], L['fem']; ph = L['seed'] * 1.7; long = robe in ('dress', 'jebba', 'cloak'); parts = []; sk = L['skin']; w0 = .9 if fem and not kid else 1.
    def torso(p, o=0.):
        d = ell(p, (0, 1.23, .004), (.158 * fat * w0 + o, .19 + o, .112 * fat + o)); d = smin(d, cap(p, (-.125 * w0, 1.372, -.008), (.125 * w0, 1.372, -.008), .056 + o, .056 + o), .06); d = smin(d, ell(p, (0, 1.03, .012 + bel * .6), (.142 * fat + o, .19, .112 * fat + bel + o)), .07); d = smin(d, ell(p, (0, .90, 0), (.152 * fat + o, .12, .118 * fat + o)), .06)
        if fem and not kid: d = smin(d, ell(mir(p), (.062, 1.245, .092), (.052, .056, .045)), .045)
        return smin(d, cap(p, (0, 1.39, -.014), (0, 1.462, -.006), .088 + o, .060 + o), .05)
    def fold(p, a, f=1.): x, y, z = p.T; return a * (np.sin(y * 46 * f + 9 * x + ph + 3 * np.sin(x * 11)) * .5 + np.sin(y * 23 * f - 14 * x + z * 9 + ph * 2) * .5)
    def arm(p, r, wr=1.):
        q = mir(p); d = smin(cap(q, SH, EL, r[0], r[1]), cap(q, EL, WR, r[1], r[2] * wr), .02); t = np.clip((q - SH) @ AD, 0, .52); return d + .0045 * np.sin(t * 75 + ph + q[:, 2] * 25) * np.exp(-((t - .27) / .09) ** 2) + .002 * np.sin(t * 48 + ph)
    along = lambda p: (mir(p) - SH) @ AD
    def leg(p, r): q = mir(p); d = smin(cap(q, (.082, .90, 0), (.093, .47, .006), r[0], r[1]), cap(q, (.093, .47, .006), (.095, .10, -.008), r[1], r[2]), .025); return d + .004 * np.sin(q[:, 1] * 60 + q[:, 0] * 30 + ph) * (np.exp(-((q[:, 1] - .47) / .08) ** 2) + np.exp(-((q[:, 1] - .12) / .06) ** 2))
    def skirt(p, top, r0, r1, z0, z1, bot, nf, amp, zc=0.):
        x, y, z = p.T; z = z - zc; t = np.clip((top - y) / (top - bot), 0, 1); th = np.arctan2(x, z); rx = r0 + (r1 - r0) * t ** .8; rz = z0 + (z1 - z0) * t ** .8; k = 1 + amp * t ** .7 * (np.sin(nf * th + ph) + .5 * np.sin((nf * 2 - 3) * th - ph + 4 * t))
        rho = np.hypot(x / (rx * k), z / (rz * k)); return smax((rho - 1) * np.minimum(rx, rz) * .82, np.maximum(bot - y, y - top - .02), .015)
    # -- weights: hips/torso by height, arms by distance to the arm, legs by side
    def wts(p, mode='body'):
        W = np.zeros((len(p), 11)); x, y, z = p.T; q = mir(p); R = x > 0
        if mode == 'head': W[:, 2] = 1; return W
        if mode == 'scarf': k = ss(1.44, 1.55, y); W[:, 2] = k; W[:, 1] = 1 - k; return W
        t = (q - SH) @ AD; da = np.minimum(cap(q, SH, EL, .05, .045), cap(q, EL, WR, .045, .04)); dt = torso(p); a = ss(-.018, .03, dt - da * .9) * ss(-.03, .05, t) if mode != 'cloak' else np.zeros(len(p)); a = np.where((y < .8) & (t < .3), 0, a)
        if mode == 'arm': a = np.ones(len(p))
        f = ss(.225, .315, t); up = ss(.90, 1.04, y); side = ss(-.05, .05, x) if long else ss(-.012, .012, x); lo = ss(.93, .76, y) * (1 - a); kn = ss(.53, .41, y)
        if mode == 'leg': lo = np.maximum(lo, ss(1.0, .84, y))
        for s, al, fl, ll, sl in ((side, 5, 6, 9, 10), (1 - side, 3, 4, 7, 8)):
            h = R if s is side else ~R; W[:, al] += a * (1 - f) * h; W[:, fl] += a * f * h; W[:, ll] += lo * s * (1 - kn); W[:, sl] += lo * s * kn
        W[:, 1] += (1 - a - lo) * up; W[:, 0] += (1 - a - lo) * (1 - up); return W
    def add(f, lo, hi, s, col, layer=CLOTH, mode='body', paint=None, mirror=False):
        P, N, T, ao = nets(f, lo, hi, s); c = np.tile(A(col, float), (len(P), 1))
        if paint: c = paint(P, c)
        slot = np.zeros(len(P))
        if L.get('custom'): n_ = np.linalg.norm(c, axis=1, keepdims=True); slot = (c / n_ @ SLOT.T).argmax(1) + 0.; c = np.repeat(n_ / np.where(slot[:, None] > 2.5, 2 ** .5, 1), 3, 1)
        c = c * (A([.55, .5, .5]) + A([.45, .5, .5]) * ao[:, None]); parts.append(dict(p=P, n=N, t=T, tint=c, slot=slot, layer=np.full(len(P), layer), W=wts(P, mode)))
        if mirror: Q = P * [-1, 1, 1]; parts.append(dict(p=Q, n=N * [-1, 1, 1], t=T[:, ::-1], tint=c, slot=slot, layer=np.full(len(P), layer), W=wts(Q, mode)))
    c, c2 = L['c'], L['c2']; big = .0175
    # neck
    add(lambda p: smax(smin(cap(p, (0, 1.38, -.016), (0, 1.56, .004), .054 * (.88 if fem or kid else 1), .050 * (.88 if fem or kid else 1)), ell(p, (0, 1.41, .02), (.085, .05, .05)), .03), 1.37 - p[:, 1], .01), (-.12, 1.36, -.1), (.12, 1.60, .1), .012, sk * .93, PLAIN, 'scarf')
    # hands: palm, four fingers, thumb
    X = np.cross(AD, [0, 0, 1.]); fr = lambda a, b, z: WR + AD * a + X * b + A([0, 0, z])
    def hand(p):
        d = smin(cap(p, fr(-.03, 0, 0), fr(.02, 0, .002), .023, .024), ell(p @ np.stack([AD, X, A([0, 0, 1.])]).T, np.stack([AD, X, A([0, 0, 1.])]) @ fr(.045, 0, .004), (.043, .0145, .036)), .016)
        for i, (z, l) in enumerate([(.029, .062), (.0095, .072), (-.0095, .066), (-.027, .052)]): m = fr(.08 + l * .45, -.003, z * 1.03); d = smin(d, smin(cap(p, fr(.075, .001, z), m, .0092, .0084), cap(p, m, fr(.08 + l * .95, -.014, z), .0084, .0068), .004), .006)
        return smin(d, smin(cap(p, fr(.012, -.004, .024), fr(.045, -.014, .049), .0125, .0095), cap(p, fr(.045, -.014, .049), fr(.075, -.018, .052), .0095, .0075), .004), .011)
    if robe != 'cloak': add(hand, WR + [-.06, -.21, -.07], WR + [.16, .06, .09], .0078, sk * .95, PLAIN, 'arm', mirror=True)
    # shoes
    def shoe(p): d = smin(ell(p, (.097, .038, .055), (.043, .042, .118)), cap(p, (.095, .05, -.03), (.095, .13, -.012), .043, .045), .03); return smax(d, .002 - p[:, 1], .004)
    add(shoe, (.03, -.02, -.1), (.16, .16 if not kid else .12, .19), .0125, L['shoes'], PLAIN, 'leg', mirror=True)
    if not long:
        if kid: add(lambda p: smax(leg(p, (.09, .078, .07)), .50 - p[:, 1], .008), (-.22, .46, -.15), (.22, 1.0, .15), .015, L['pants'], CLOTH, 'leg'); add(lambda p: smax(leg(p, (.06, .044, .036)), p[:, 1] - .56, .01), (0, .05, -.1), (.17, .6, .1), .014, sk * .95, PLAIN, 'leg', mirror=True)
        else: add(lambda p: smax(leg(p, (.096 * fat ** .5, .066, .058)), .055 - p[:, 1], .006), (-.24, .03, -.17), (.24, 1.02, .17), big, L['pants'], CLOTH, 'leg')
    slv = dict(kid=(.058, .056, .05), dress=(.056, .052, .05), jebba=(.064, .07, .09), cloak=(.06, .06, .06)).get(robe, (.0585, .0515, .043)); cut = dict(kid=.17, jebba=.44, dress=.49).get(robe, .495)
    if kid: add(lambda p: smax(arm(p, (.040, .034, .026)), .10 - along(p), .01), (.15, .85, -.08), (.52, 1.36, .08), .0135, sk * .95, PLAIN, 'arm', mirror=True)
    hem = lambda p: .835 + .006 * np.sin(p[:, 0] * 40 + ph)
    def top(p):
        d = torso(p, .008) + fold(p, .0028) * ss(1.38, 1.2, p[:, 1])
        if not long: d = smin(d, ell(p, (0, .90, .004), (.166 * fat, .10, .130 * fat + bel * .6)), .04)
        if robe != 'cloak': d = smin(d, smax(arm(p, slv), along(p) - cut, .008), .028)
        if robe in ('dress', 'jebba'): d = smin(d, skirt(p, 1.02, .165 * fat, .245, .13 * fat, .215, .085, 9, .045), .06)
        elif robe == 'cloak': d = smin(d, skirt(p, 1.02, .16, .225, .125, .19, .07, 8, .03), .05)
        else: d = smax(d, hem(p) - p[:, 1], .006)
        return smax(d, p[:, 1] - 1.478 - .10 * p[:, 2] * -1, .006)
    def ptop(P, col): # patterns are drawn per pixel in assets/person.gdshader
        if robe == 'cloak': col[:] = c2
        return col
    ext = .56 if robe != 'cloak' else .3; add(top, (-ext, .05 if long else .80, -.29), (ext, 1.50, .30), big if robe != 'cloak' else .02, c, CLOTH, 'body', ptop)
    T = lambda p, o: top(p) - o
    if robe == 'cloak':
        def cl(p):
            x, y, z = p.T; d = smin(torso(p, .045), skirt(p, 1.30, .245, .335, .165, .27, .17, 7, .05, -.012), .09); d = smin(d, cap(mir(p), (.13, 1.37, -.008), (.235, 1.20, .0), .095, .095), .08); d = smax(d, p[:, 1] - 1.475 + 1.1 * np.maximum(0, z) - .35 * np.maximum(0, -z), .015)
            op = np.interp(y, [.15, .9, 1.25, 1.40, 1.5], [.105, .062, .046, .055, .075]) + .008 * np.sin(y * 17 + ph); d = smax(d, -np.maximum(np.abs(x + .006 * np.sin(y * 9)) - op, -(z - .02)), .016)
            h = smax(ell(p, (0, 1.425, -.135), (.135, .115, .085)), -ell(p, (0, 1.515, -.100), (.088, .085, .052)), .02); h = smin(h, ell(mir(p), (.085, 1.445, -.045), (.05, .035, .075)), .035); return smin(d, h, .035) + fold(p, .004, .5)
        add(cl, (-.42, .13, -.36), (.42, 1.62, .34), .0185, c, FELT, 'cloak')
        for y in (1.33, 1.285): add(lambda p: cap(p, (-.04, y, .152), (.04, y, .152), .0055, .0055), (-.06, y - .02, .13), (.06, y + .02, .175), .007, c2 * 1.7, CLOTH)
    if robe == 'vest':
        def ve(p): # sits on the shirt, open front, round armholes
            x, y, z = p.T; d = top(p) - .011; d = smax(d, .862 - y, .005); d = smax(d, np.abs(x) - np.interp(y, [.86, 1.05, 1.17, 1.25, 1.33, 1.42], [.4, .4, .200, .158, .146, .148]), .006); d = smax(d, y - 1.462 + .30 * np.maximum(0, z), .006); return smax(d, -np.maximum(np.abs(x) - np.interp(y, [.86, 1.0, 1.4], [.055, .034, .072]), -z), .006)
        add(ve, (-.25, .84, -.2), (.25, 1.49, .26), .0115, c2, FELT, 'cloak')
    if robe == 'apron':
        def ap(p): x, y, z = p.T; d = top(p) - .009; d = smin(d, skirt(p, .98, .185 * fat, .20, .15 * fat + bel * .6, .15, .50, 7, .03), .04); bib = np.where(y > 1.06, np.maximum(np.abs(x) - .105, y - 1.32), np.abs(x) - .185); d = smax(d, smax(bib, .02 - z, .01), .007); return smax(d, .505 - y, .006)
        add(ap, (-.24, .48, .0), (.24, 1.36, .26), .0125, c2, CLOTH, 'cloak', lambda P, col: col * (1 - .35 * np.exp(-((P[:, 1] - 1.05) / .012) ** 2))[:, None])
        add(lambda p: smax(smax(top(p) - .008, np.abs(np.abs(p[:, 0]) - np.interp(p[:, 1], [1.28, 1.46], [.098, .074])) - .011, .003), 1.285 - p[:, 1] + .3 * np.minimum(0, p[:, 2]), .003), (.03, 1.24, -.18), (.14, 1.50, .2), .0085, c2 * .8, CLOTH, 'cloak', mirror=True)
    if L.get('scarf'):
        def sc(p):
            q = p - A([0, 1.605, .012]); d = smin(ell(q, (0, .030, -.016), (.098, .106, .116)), cap(q, (0, -.03, -.015), (0, -.13, -.012), .088, .080), .05); d = smin(d, ell(p, (0, 1.455, .012), (.155, .062, .135)), .05); d = smin(d, ell(p, (.02, 1.40, .10), (.085, .075, .040)), .04)
            th = np.arctan2(q[:, 0], q[:, 2]); d += .0035 * np.sin(q[:, 1] * 95 + 3.2 * np.abs(th) + ph) * ss(.03, -.06, q[:, 1]) + .0018 * np.sin(q[:, 1] * 60 - 8 * np.abs(th))
            d = smin(d, ell(q, (0, -.050, .012), (.084, .078, .086)), .02); face = ell(q, (0, -.010, .110), (.054, .080, .100)); return smax(d, -face, .009)
        add(sc, (-.18, 1.32, -.17), (.18, 1.80, .18), .0115, c2, CLOTH, 'scarf')
    if L['long']:
        def lh(p): q = p - A([0, 1.605, .012]); d = smin(ell(q, (0, .012, -.052), (.080, .088, .060)), cap(q, (0, -.05, -.082), (0, -.20, -.098), .048, .036), .05); d = smin(d, cap(q, (0, -.2, -.098), (0, -.27, -.09), .034, .012), .02); return d + .003 * np.sin(np.arctan2(q[:, 0], q[:, 2] + .05) * 16)
        add(lh, (-.11, 1.36, -.19), (.11, 1.78, .05), .0105, L['hair'] * 1.3, FELT, 'scarf'); add(lambda p: ell(p - A([0, 1.605, .012]), (0, -.062, -.086), (.050, .012, .046)), (-.07, 1.57, -.14), (.07, 1.62, -.01), .009, C(.7, .1, .1), PLAIN, 'scarf')
    return cat(parts)

def write(kind, meshes):
    hd = {}; blob = b''
    for name, m in meshes.items():
        e = {}
        if 'W' in m: W = m.pop('W'); o = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, o, 1); m['bones'] = o.astype(F); m['weights'] = w / w.sum(1, keepdims=True)
        for k, v in m.items(): v = v.astype(np.int32 if k == 't' else F); e[k] = [len(blob), int(v.size)]; blob += v.tobytes()
        hd[name] = e
    h = json.dumps(hd).encode(); open(f'{OUT}/{kind}.bin', 'wb').write(struct.pack('<I', len(h)) + h + blob)
def one(a):
    k, part = a; L = {**BASE, **WHO[k]}
    if part == 'head': hd, eye = make_head(k, L); write(k + '_head', dict(head=hd, eye=eye)); return '%s head %d verts' % (k, len(hd['p']))
    b = body(k, L); n = len(b['p']); write(k + '_body', dict(body=b)); return '%s body %d verts' % (k, n)
if __name__ == '__main__':
    from concurrent.futures import ProcessPoolExecutor as X
    with X(6) as x:
        for r in x.map(one, [(k, q) for q in os.environ.get('PART', 'head body').split() for k in (sys.argv[1:] or WHO) if not (k == 'me' and q == 'body' or k[:3] == 'me_' and q == 'head')]): print(r)
