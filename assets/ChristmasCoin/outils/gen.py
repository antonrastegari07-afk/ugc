# génère la pièce de Noël à partir de la pièce d'Halloween : textures (flocon cartoon) + relief du centre
import sys, io, numpy as np
from PIL import Image, ImageFilter
sys.path.insert(0, '/tmp/claude-0/s/251321896268/scratchpad/coin/tools')
import fbx
SRC, OUT = sys.argv[1], sys.argv[2]
K = 0.41666667          # uv = 0.5 ± K * position
N = 2048                # suréchantillonnage, sortie 1024

# ── le flocon (distance signée, unités de la pièce : rayon 1.214) ──
def seg(px, py, ax, ay, bx, by, r):
    bax, bay = bx - ax, by - ay
    pax, pay = px - ax, py - ay
    h = np.clip((pax * bax + pay * bay) / (bax * bax + bay * bay), 0, 1)
    return np.hypot(pax - bax * h, pay - bay * h) - r
def hexagon(px, py, r, rot=0.0):
    c, s = np.cos(rot), np.sin(rot)
    x, y = np.abs(c * px - s * py), np.abs(s * px + c * py)
    kx, ky, kz = -0.866025404, 0.5, 0.577350269
    d = 2 * np.minimum(kx * x + ky * y, 0)
    x, y = x - d * kx, y - d * ky
    x = x - np.clip(x, -kz * r, kz * r)
    y = y - r
    return np.hypot(x, y) * np.sign(y)

L, W = 0.55, 0.06
def flake(a, b):
    d = hexagon(a, b, 0.15, np.pi / 6) - 0.035          # cœur hexagonal arrondi
    for k in range(6):
        t = np.pi / 2 + k * np.pi / 3
        dx, dy = np.cos(t), np.sin(t)
        d = np.minimum(d, seg(a, b, 0, 0, dx * L, dy * L, W))
        d = np.minimum(d, np.hypot(a - dx * (L + 0.02), b - dy * (L + 0.02)) - 0.078)   # bout tout rond
        for s, ln, rr in ((0.27, 0.17, 0.047), (0.43, 0.115, 0.041)):
            ox, oy = dx * s, dy * s
            for sg in (-1, 1):
                u = t + sg * np.radians(52)
                d = np.minimum(d, seg(a, b, ox, oy, ox + np.cos(u) * ln, oy + np.sin(u) * ln, rr))
    return d

def smooth(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0, 1)
    return t * t * (3 - 2 * t)

# ── grille de la texture ──
px = (np.arange(N) + 0.5) / N
U, V = np.meshgrid(px, 1 - px)
A, B = (U - 0.5) / K, (V - 0.5) / K
R = np.hypot(A, B)
ANG = np.arctan2(B, A)
rng = np.random.default_rng(7)

d = flake(A, B)
OUT_W = 0.03
inside = smooth(0.004, -0.004, d)                     # remplissage (anti-crénelé)
body = smooth(OUT_W + 0.004, OUT_W - 0.004, d)        # remplissage + contour

def mix(c0, c1, t):
    t = np.asarray(t)[..., None]
    return c0 * (1 - t) + c1 * t
def col(*rgb): return np.array(rgb, dtype=float)

# 1) bord + tranche
noise = np.asarray(Image.fromarray((rng.random((N // 8, N // 8)) * 255).astype(np.uint8)).resize((N, N), Image.BICUBIC), float) / 255
brushed = 0.5 + 0.5 * np.sin(ANG * 220 + noise * 3)
# bord bleu ciel (brossé), plus saturé que la neige pour rester visible
rimC = mix(col(58, 150, 225), col(135, 205, 255), np.clip(0.55 + 0.35 * np.sin(ANG - 0.8) + 0.10 * brushed, 0, 1))   # bleu ciel
C = rimC.copy()
gold = np.exp(-((R - 1.03) / 0.008) ** 2) + np.exp(-((R - 1.175) / 0.007) ** 2)
C = mix(C, col(22, 74, 150), np.clip(gold, 0, 1) * 0.85)          # fins liserés bleu foncé

# 2) le fond du centre : bleu nuit dégradé, fines lignes rayonnantes
bg = mix(col(40, 98, 205), col(12, 30, 92), smooth(0.0, 0.9, R))
bg = bg * (0.94 + 0.06 * (0.5 + 0.5 * np.sin(ANG * 96)))[..., None]
# ombre portée du flocon (décalée en bas à droite) : il « sort » du fond
sh = np.asarray(Image.fromarray((body * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(N * 0.006)), float) / 255
shift = int(N * 0.006)
sh = np.roll(np.roll(sh, shift, 0), shift, 1)
bg = bg * (1 - 0.45 * sh)[..., None]
# petites étoiles entre les branches + poussière de neige
star = np.zeros_like(R)
for k in range(6):
    t = k * np.pi / 3
    cx, cy = np.cos(t) * 0.74, np.sin(t) * 0.74
    x, y = A - cx, B - cy
    s4 = np.minimum(np.abs(x) * 6 + np.abs(y) * 0.9, np.abs(y) * 6 + np.abs(x) * 0.9)
    star = np.maximum(star, smooth(0.075, 0.045, s4))
    star = np.maximum(star, smooth(0.028, 0.012, np.hypot(x, y)))
dust = np.zeros_like(R)
for _ in range(26):
    rr = rng.uniform(0.66, 0.86); tt = rng.uniform(0, 2 * np.pi); sz = rng.uniform(0.006, 0.013)
    dust = np.maximum(dust, smooth(sz, sz * 0.4, np.hypot(A - np.cos(tt) * rr, B - np.sin(tt) * rr)) * rng.uniform(0.45, 0.85))
bg = mix(bg, col(205, 240, 255), np.clip(star + dust, 0, 1))
center = R < 0.905
C[center] = bg[center]

# 3) l'anneau qui brille (blanc) dans la rainure
ring = np.exp(-((R - 0.952) / 0.013) ** 2)
halo = np.exp(-((R - 0.952) / 0.04) ** 2)
groove = (R >= 0.905) & (R < 0.995)
C[groove] = mix(col(10, 26, 70), col(20, 60, 130), 0.5)[None, :].repeat(groove.sum(), 0) if False else col(14, 34, 86)
C = mix(C, col(220, 232, 255), np.clip(halo * 0.45, 0, 1) * (R < 0.995))   # halo blanc
C = mix(C, col(255, 255, 255), np.clip(ring, 0, 1))                         # anneau lumineux blanc

# 4) le flocon : contour bleu marine épais, intérieur blanc → bleu glacier, reflet brillant en haut à gauche
grad = np.clip(0.5 + (A - B) * 0.55, 0, 1)
fill = mix(col(255, 255, 255), col(150, 208, 252), grad)
edge = smooth(-0.045, 0.0, d)                        # le bord intérieur un peu plus bleu (ombre cartoon)
fill = mix(fill, col(104, 170, 238), edge * 0.55)
off = 0.026
dHL = flake(A + off, B - off)
crescent = smooth(-0.010, -0.018, d) * smooth(-0.010, 0.0, dHL)
fill = mix(fill, col(255, 255, 255), crescent * 0.95)
# détail du cœur : petit hexagone gravé + point
core = np.abs(hexagon(A, B, 0.075, np.pi / 6)) - 0.010
fill = mix(fill, col(70, 140, 220), smooth(0.004, -0.004, core) * 0.85)
fill = mix(fill, col(255, 255, 255), smooth(0.03, 0.02, R))
C = mix(C, col(18, 38, 108), body)                   # contour
C = mix(C, fill, inside)

# ── émission (lueur) : anneau fort, flocon doux, étoiles ──
E = np.zeros_like(R)
E = np.maximum(E, np.clip(ring * 1.0 + halo * 0.25, 0, 1) * (R < 0.995))
E = np.maximum(E, inside * 0.16 + crescent * 0.10)
E = np.maximum(E, np.clip(star, 0, 1) * 0.55 * center)
# ── rugosité / métal ──
Rg = np.where(R >= 0.995, 0.30, 0.55)
Rg = np.where(groove, 0.4, Rg)
Rg = Rg * (1 - body) + 0.32 * body
Mt = np.where(R >= 0.995, 0.45, 0.0)

# ── relief : bombé doux (la géométrie) + détail net (la normal map) ──
h = smooth(0.0, -0.06, d)                            # flocon gonflé
hg = h - 0.35 * smooth(0.004, -0.004, core)          # cœur gravé
hblur = np.asarray(Image.fromarray((hg * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(N * 0.012)), float) / 255
hn = (hg - hblur) * 1.0 - 0.25 * smooth(OUT_W, 0.0, d) * (1 - inside)   # contour légèrement creusé
gy, gx = np.gradient(hn * (N / 2048) * 34.0)
nx, ny = -gx, gy                                     # OpenGL : vert vers le haut
nz = np.ones_like(nx)
ln = np.sqrt(nx * nx + ny * ny + nz * nz)
NM = np.stack([nx / ln, ny / ln, nz / ln], -1) * 0.5 + 0.5

def save(arr, name, mode):
    a = np.clip(arr, 0, 255 if mode != 'F' else 1)
    if mode == 'L': im = Image.fromarray(np.clip(arr * 255, 0, 255).astype(np.uint8), 'L')
    else: im = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), 'RGB')
    im = im.resize((1024, 1024), Image.LANCZOS)
    b = io.BytesIO(); im.save(b, 'PNG', optimize=True)
    open(f'{OUT}/{name}', 'wb').write(b.getvalue())
    return b.getvalue()
pngs = {
    'Coin_Color.png': save(C, 'Coin_Color.png', 'RGB'),
    'Coin_Emissive.png': save(E, 'Coin_Emissive.png', 'L'),
    'Coin_Normal.png': save(NM * 255, 'Coin_Normal.png', 'RGB'),
    'Coin_Rough.png': save(Rg, 'Coin_Rough.png', 'L'),
    'Coin_Metal.png': save(Mt, 'Coin_Metal.png', 'L'),
}

# ── la pièce 3D : on ne touche QUE le bombé du centre (la citrouille devient le flocon) ──
ver, nodes = fbx.parse(open(SRC, 'rb').read())
geo = fbx.find(nodes, 'Geometry')[0]
vn = fbx.kid(geo, 'Vertices')
v = vn['props'][0][1].reshape(-1, 3).copy()
r = np.hypot(v[:, 0], v[:, 2])
dome = (r < 0.645) & (np.abs(v[:, 1]) > 0.15)
sgn = np.sign(v[:, 1])
a = np.where(sgn > 0, -v[:, 0], v[:, 0]); b = v[:, 2]      # coordonnées de la texture (dessus / dessous)
# relief flou échantillonné dans la texture : bosse douce, sans pics (la normal map fait le détail)
hsoft = np.asarray(Image.fromarray((smooth(0.02, -0.03, d) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.035 * K * N)), float) / 255
tu = np.clip(((0.5 + K * a) * N).astype(int), 0, N - 1)
tv = np.clip(((0.5 - K * b) * N).astype(int), 0, N - 1)
hv = hsoft[tv, tu] / max(hsoft.max(), 1e-6)
taper = smooth(0.645, 0.56, r)
hv = hv * taper
v[dome, 1] = sgn[dome] * (0.155 + 0.11 * hv[dome])
vn['props'][0][1] = v.reshape(-1)

# normales recalculées pour les sommets du centre (moyenne des faces voisines)
pvi = fbx.kid(geo, 'PolygonVertexIndex')['props'][0][1]
ends = np.where(pvi < 0)[0]
idx = np.where(pvi < 0, -pvi - 1, pvi)
vnorm = np.zeros_like(v)
start = 0
poly_of = np.empty(len(pvi), int)
fnorms = []
for pi, e in enumerate(ends):
    ids = idx[start:e + 1]
    pts = v[ids]
    n = np.zeros(3)
    for i in range(len(pts)):                         # normale de Newell
        p0, p1 = pts[i], pts[(i + 1) % len(pts)]
        n += np.array([(p0[1] - p1[1]) * (p0[2] + p1[2]), (p0[2] - p1[2]) * (p0[0] + p1[0]), (p0[0] - p1[0]) * (p0[1] + p1[1])])
    for i in ids: vnorm[i] += n
    poly_of[start:e + 1] = pi
    start = e + 1
vnorm /= np.maximum(np.linalg.norm(vnorm, axis=1), 1e-9)[:, None]
ln_ = fbx.kid(geo, 'LayerElementNormal')
nrm = fbx.kid(ln_, 'Normals')['props'][0][1].reshape(-1, 3)
nidx = fbx.kid(ln_, 'NormalsIndex')['props'][0][1]
pvN = nrm[nidx].copy()
# sens : même côté que l'ancienne normale
newN = vnorm[idx]
flip = np.sum(newN * pvN, 1) < 0
newN[flip] *= -1
sel = dome[idx]
pvN[sel] = newN[sel]
fbx.kid(ln_, 'Normals')['props'][0][1] = pvN.reshape(-1).astype(np.float64)
fbx.kid(ln_, 'NormalsIndex')['props'][0][1] = np.arange(len(pvi), dtype=np.int32)
for lay, key in (('LayerElementTangent', 'Tangents'), ('LayerElementBinormal', 'Binormals')):
    ln2 = fbx.kid(geo, lay); arr = fbx.kid(ln2, key)['props'][0][1]
    comp = arr.size // len(pvi)
    T = arr.reshape(-1, comp)[:, :3].copy()
    T[sel] = T[sel] - pvN[sel] * np.sum(T[sel] * pvN[sel], 1)[:, None]
    T[sel] /= np.maximum(np.linalg.norm(T[sel], axis=1), 1e-9)[:, None]
    full = arr.reshape(-1, comp).copy(); full[:, :3] = T
    fbx.kid(ln2, key)['props'][0][1] = full.reshape(-1).astype(arr.dtype)

# textures intégrées + noms « ChristmasCoin »
for vid in fbx.find(nodes, 'Video'):
    nm = vid['props'][1][1].split(b'\x00')[0].decode()
    fbx.kid(vid, 'Content')['props'][0][1] = pngs[nm]
def rename(n):
    for p in n['props']:
        if p[0] == 'S' and isinstance(p[1], (bytes, bytearray)):
            s = bytes(p[1])
            if s.startswith(b'/home/claude/HalloweenEvent'):
                s = b'ChristmasCoin.fbm/' + s.rsplit(b'/', 1)[1]
            p[1] = s.replace(b'HalloweenCoin', b'ChristmasCoin')
    for k in n['kids']: rename(k)
for n in nodes: rename(n)
fbx.write(f'{OUT}/ChristmasCoin.fbx', ver, nodes)
np.save(f'{OUT}/_height_dome.npy', np.c_[v[dome]])
print('ok', dome.sum(), 'sommets du centre')
