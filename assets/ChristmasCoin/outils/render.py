# petit rendu logiciel de la pièce (z-buffer) pour vérifier forme + textures
import sys, numpy as np
from PIL import Image
sys.path.insert(0, '/tmp/claude-0/s/251321896268/scratchpad/coin/tools')
import fbx
F, TEXD, OUTP, tilt, size = sys.argv[1], sys.argv[2], sys.argv[3], float(sys.argv[4]), int(sys.argv[5])
ver, nodes = fbx.parse(open(F, 'rb').read())
geo = fbx.find(nodes, 'Geometry')[0]
v = fbx.kid(geo, 'Vertices')['props'][0][1].reshape(-1, 3)
pvi = fbx.kid(geo, 'PolygonVertexIndex')['props'][0][1]
idx = np.where(pvi < 0, -pvi - 1, pvi)
ln = fbx.kid(geo, 'LayerElementNormal')
nrm = fbx.kid(ln, 'Normals')['props'][0][1].reshape(-1, 3)[fbx.kid(ln, 'NormalsIndex')['props'][0][1]]
lu = fbx.kid(geo, 'LayerElementUV')
uv = fbx.kid(lu, 'UV')['props'][0][1].reshape(-1, 2)[fbx.kid(lu, 'UVIndex')['props'][0][1]]
col = np.asarray(Image.open(f'{TEXD}/Coin_Color.png').convert('RGB'), float) / 255
emi = np.asarray(Image.open(f'{TEXD}/Coin_Emissive.png'), float) / 255
nmap = np.asarray(Image.open(f'{TEXD}/Coin_Normal.png').convert('RGB'), float) / 255 * 2 - 1
T = 1024
# vue : rotation autour de X (la pièce de face = on regarde +Y)
t = np.radians(tilt)
def view(p):  # repère écran : x droite, y haut, z vers la caméra
    x, y, z = p[..., 0], p[..., 1], p[..., 2]
    return np.stack([-x, z * np.cos(t) - y * np.sin(t) * -1 * -1 if False else z * np.sin(t) * 0 + (-z) * np.cos(t) + y * np.sin(t) * 0, 0 * x], -1)
# plus simple : on regarde depuis +Y incliné vers -Z
def cam(p):
    x, y, z = p[..., 0], p[..., 1], p[..., 2]
    sx = -x
    sy = -z * np.cos(t) + y * np.sin(t)
    sz = y * np.cos(t) + z * np.sin(t)
    return np.stack([sx, sy, sz], -1)
P = cam(v[idx]); Nn = cam(nrm)
S = size; sc = S / 2.8
img = np.zeros((S, S, 3)) + np.array([0.86, 0.9, 0.95])   # fond « neige »
zb = np.full((S, S), -1e9)
ends = np.where(pvi < 0)[0]; st = 0
L = np.array([-0.45, 0.6, 0.66]); L /= np.linalg.norm(L)
tris = []
for e in ends:
    ids = list(range(st, e + 1)); st = e + 1
    for k in range(1, len(ids) - 1): tris.append((ids[0], ids[k], ids[k + 1]))
tris = np.array(tris)
for a, b, c in tris:
    pa, pb, pc = P[a], P[b], P[c]
    xs = np.array([pa[0], pb[0], pc[0]]) * sc + S / 2
    ys = S / 2 - np.array([pa[1], pb[1], pc[1]]) * sc
    x0, x1 = int(max(xs.min(), 0)), int(min(xs.max() + 1, S)); y0, y1 = int(max(ys.min(), 0)), int(min(ys.max() + 1, S))
    if x0 >= x1 or y0 >= y1: continue
    gx, gy = np.meshgrid(np.arange(x0, x1) + 0.5, np.arange(y0, y1) + 0.5)
    den = (ys[1] - ys[2]) * (xs[0] - xs[2]) + (xs[2] - xs[1]) * (ys[0] - ys[2])
    if abs(den) < 1e-12: continue
    w0 = ((ys[1] - ys[2]) * (gx - xs[2]) + (xs[2] - xs[1]) * (gy - ys[2])) / den
    w1 = ((ys[2] - ys[0]) * (gx - xs[2]) + (xs[0] - xs[2]) * (gy - ys[2])) / den
    w2 = 1 - w0 - w1
    m = (w0 >= -1e-6) & (w1 >= -1e-6) & (w2 >= -1e-6)
    if not m.any(): continue
    z = w0 * pa[2] + w1 * pb[2] + w2 * pc[2]
    sub = zb[y0:y1, x0:x1]; m &= z > sub
    if not m.any(): continue
    W = np.stack([w0, w1, w2], -1)[m]
    n = W @ Nn[[a, b, c]]; n /= np.linalg.norm(n, axis=1)[:, None]
    if n[:, 2].mean() < -0.2: continue
    u = W @ uv[[a, b, c]]
    tx = np.clip((u[:, 0] * T).astype(int), 0, T - 1); ty = np.clip(((1 - u[:, 1]) * T).astype(int), 0, T - 1)
    cc = col[ty, tx]; ee = emi[ty, tx]; nm = nmap[ty, tx]
    # perturbation approx. par la normal map (faces planes : x écran ≈ -u, y écran ≈ v)
    n2 = n + np.stack([nm[:, 0] * 0.8, nm[:, 1] * 0.8 * np.cos(t), 0 * nm[:, 0]], -1) * (np.abs(n[:, 2:3]) > 0.3)
    n2 /= np.linalg.norm(n2, axis=1)[:, None]
    dif = np.clip(n2 @ L, 0, 1)
    h = L + np.array([0, 0, 1]); h /= np.linalg.norm(h)
    spec = np.clip(n2 @ h, 0, 1) ** 40 * 0.35
    shade = cc * (0.35 + 0.75 * dif)[:, None] + spec[:, None] + cc * ee[:, None] * 0.8
    yy, xx = np.nonzero(m)
    img[y0 + yy, x0 + xx] = np.clip(shade, 0, 1); sub[m] = z[m]
out = Image.fromarray((img * 255).astype(np.uint8))
if len(sys.argv) > 6:   # icône : fond transparent, réduite proprement
    a = Image.fromarray(((zb > -1e9) * 255).astype(np.uint8))
    out.putalpha(a); out = out.resize((int(sys.argv[6]),) * 2, Image.LANCZOS)
out.save(OUTP)
print('ok')
