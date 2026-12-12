# Fond du panel de Noël à partir de l'image Halloween (même papier déchiré, même texture brossée)
# orange → bleu glacé, violet → bleu nuit, lune pâle, chauves-souris → traîneau, cimetière → village enneigé
import numpy as np, cv2, math, random
from PIL import Image, ImageDraw, ImageFilter

SRC = 'in/panel_halloween.webp'
a = np.asarray(Image.open(SRC).convert('RGBA')).astype(np.float32)
Hh, Ww = a.shape[:2]
rgb = a[..., :3].copy(); al = a[..., 3].copy()

# ── 1. couleurs : teinte orange/brun → bleu glacé ; violet → bleu nuit ──
hsv = cv2.cvtColor(rgb.astype(np.uint8), cv2.COLOR_RGB2HSV_FULL).astype(np.float32)
Hd = hsv[..., 0] * 360 / 256; S = hsv[..., 1] / 255; V = hsv[..., 2] / 255
warm = (Hd < 75) | (Hd > 340)
purple = (Hd >= 240) & (Hd <= 340)
glow = warm & (S > 0.3) & (V > 0.25)
Hn = Hd.copy(); Sn = S.copy(); Vn = V.copy()
Hn[warm] = 200.0
Sn[warm] = np.where(glow[warm], S[warm] * 0.62, S[warm] * 0.45)
Vn[warm] = np.where(glow[warm], np.clip(V[warm] * 1.18 + 0.06, 0, 1), V[warm] * 1.02)
Hn[purple] = Hd[purple] - 52          # 275° → ~223° (bleu nuit)
Sn[purple] = S[purple] * 1.05
hsv2 = np.stack([Hn * 256 / 360 % 256, np.clip(Sn, 0, 1) * 255, np.clip(Vn, 0, 1) * 255], -1).astype(np.uint8)
rgb = cv2.cvtColor(hsv2, cv2.COLOR_HSV2RGB_FULL).astype(np.float32)
# glow : un peu plus blanc au centre (givre)
gl = glow.astype(np.float32) * np.clip((V - 0.45) / 0.4, 0, 1)
rgb = rgb * (1 - gl[..., None] * 0.35) + np.array([235, 248, 255]) * gl[..., None] * 0.35

# lune + halo : recoloriés par luminance (pas de pixels oubliés)
L0 = a[..., :3].mean(-1)
yy0, xx0 = np.mgrid[0:Hh, 0:Ww]
rM = np.hypot(xx0 - 618.0, yy0 - 39.0)
disc = np.clip((43.0 - rM) / 1.5, 0, 1)[..., None]
lo, hi = np.percentile(L0[rM < 38], 5), np.percentile(L0[rM < 38], 99)
t = np.clip((L0 - lo) / max(hi - lo, 1), 0, 1)[..., None]
moonC = np.array([128, 146, 172]) * (1 - t) + np.array([214, 226, 240]) * t
_solid0 = (al >= 254).astype(np.uint8)
_d0 = cv2.distanceTransform(_solid0, cv2.DIST_L2, 5)
edgeG = glow & (_d0 < 12)
haloZ = (rM < 120) & (rM >= 42) & (al >= 254) & ~edgeG
navy = np.array([13, 17, 32], np.float32)
Lsky = np.median(L0[(yy0 > 150) & (yy0 < 300) & (xx0 > 300) & (xx0 < 700)])
haloC = navy * (L0 / Lsky)[..., None] + np.array([6, 10, 18]) * np.clip(L0 / Lsky - 1, 0, 2)[..., None]
rgb = np.where(haloZ[..., None], haloC, rgb)
inner = (al >= 254)[..., None] & ~edgeG[..., None]
rgb = np.where(inner, rgb * (1 - disc) + moonC * disc, rgb)

# ── 2. masque « intérieur » (pas le bord brûlé) ──
solid = (al >= 254).astype(np.uint8)
dist = cv2.distanceTransform(solid, cv2.DIST_L2, 5)
interior_w = np.clip((dist - 6) / 12, 0, 1)          # 0 au bord → 1 à 18 px

# ── 3. chauves-souris : on repeint le ciel autour de la lune ──
gray = rgb.mean(-1)
med = cv2.medianBlur(np.clip(gray, 0, 255).astype(np.uint8), 15).astype(np.float32)
bat = np.zeros_like(solid)
reg = (slice(8, 100), slice(450, 760))
d = (med - gray)
yy, xx = np.mgrid[0:Hh, 0:Ww]
moon_c = (618.0, 39.0); moon_r = 42.0
rr = np.hypot(xx - moon_c[0], yy - moon_c[1])
bat[reg] = ((d[reg] > 4.5) & (rr[reg] > moon_r + 3) & (dist[reg] > 10)).astype(np.uint8)
for (x0, y0, x1, y1) in ((515, 19, 565, 38), (476, 41, 506, 58), (556, 72, 590, 92), (682, 48, 724, 74)):
    bat[y0:y1, x0:x1] = (d[y0:y1, x0:x1] > 1.0) & (dist[y0:y1, x0:x1] > 4) & (rr[y0:y1, x0:x1] > moon_r + 2)
bat = cv2.dilate(bat, np.ones((3, 3), np.uint8))

# ── 4. le bas : on efface le cimetière (on remet le ciel brossé du dessus) ──
# ligne des collines (première rangée claire en descendant)
bright = rgb.sum(-1)
hill = np.full(Ww, Hh, np.float32)
for x in range(Ww):
    col = bright[440:, x]
    idx = np.where(col > 70)[0]
    if len(idx): hill[x] = 440 + idx[0]
hill = cv2.medianBlur(hill.astype(np.float32).reshape(1, -1), 5).ravel() if False else hill
from scipy.ndimage import median_filter, gaussian_filter1d
hill = gaussian_filter1d(median_filter(hill, 61, mode='nearest'), 8)
CUT = 400
sky = rgb.copy()
for y in range(CUT, Hh):
    src = CUT - 1 - ((y - CUT) % 140)        # miroir des rangées du ciel au-dessus (texture brossée)
    sky[y] = rgb[src]
# vignette du bas : un peu plus sombre vers le bas comme l'original
fade = np.clip((yy - CUT) / (Hh - CUT), 0, 1)[..., None]
sky = sky * (1 - 0.18 * fade)
base = rgb.copy()
m = (yy >= CUT)
base[m] = sky[m]
# inpaint chauves-souris
base8 = np.clip(base, 0, 255).astype(np.uint8)
base8 = cv2.inpaint(base8, bat, 5, cv2.INPAINT_TELEA)
base = base8.astype(np.float32)
# texture brossée (rapport luminance / flou horizontal) prise dans le ciel
g0 = rgb.mean(-1)
tex = g0 / np.maximum(cv2.blur(g0, (61, 3)), 1)
tex_bottom = np.ones_like(tex)
for y in range(Hh):
    tex_bottom[y] = tex[max(60, CUT - 1 - ((y - CUT) % 140))] if y >= CUT else tex[y]

# ── 5. le village enneigé (dessiné ×4 puis réduit) ──
K = 4
W4, H4 = Ww * K, Hh * K
layer = Image.new('RGBA', (W4, H4), (0, 0, 0, 0))
dr = ImageDraw.Draw(layer)
rnd = random.Random(12)

def hill_poly(yfun, col):
    pts = [(x * K, yfun(x) * K) for x in range(0, Ww + 1, 2)]
    pts += [(Ww * K, H4), (0, H4)]
    dr.polygon(pts, fill=col)

far = lambda x: hill[min(int(x), Ww - 1)]
near = lambda x: far(x) + 22 + 10 * math.sin(x / 140 + 1.2) + 6 * math.sin(x / 61)
# collines : neige au clair de lune (dégradé fait plus bas)
hill_poly(far, (255, 0, 0, 255))
hill_poly(near, (0, 255, 0, 255))
lay = np.asarray(layer.resize((Ww, Hh), Image.LANCZOS)).astype(np.float32) / 255
farA = lay[..., 0] * lay[..., 3] + lay[..., 1] * lay[..., 3]   # couverture totale des collines
nearA = lay[..., 1] * lay[..., 3]

def grad_col(top, bot, y0, span):
    t = np.clip((yy - y0) / span, 0, 1)[..., None]
    return np.array(top) * (1 - t) + np.array(bot) * t

far_top = hill[None, :].repeat(Hh, 0)
tF = np.clip((yy - far_top) / 40, 0, 1)[..., None]
farC = np.array([70, 88, 132]) * (1 - tF) + np.array([40, 52, 88]) * tF
near_top = np.array([near(x) for x in range(Ww)])[None, :].repeat(Hh, 0)
tN = np.clip((yy - near_top) / 36, 0, 1)[..., None]
nearC = np.array([96, 116, 164]) * (1 - tN) + np.array([52, 66, 108]) * tN
# liseré de neige brillant sur le haut de la colline proche
rim = np.exp(-((yy - near_top - 1.5) / 1.6) ** 2)[..., None]
nearC = nearC + rim * np.array([60, 60, 60])
scene = base * (1 - farA[..., None]) + farC * farA[..., None]
scene = scene * (1 - nearA[..., None]) + nearC * nearA[..., None]

# silhouettes (sapins, maisons, bonhomme de neige) sur une 2e couche
sil = Image.new('RGBA', (W4, H4), (0, 0, 0, 0))
sd = ImageDraw.Draw(sil)
lights = []
DARK = (14, 18, 38, 255)
SNOW = (120, 140, 186, 255)

def pine(x, base_y, h, snow=True, deco=False):
    x *= K; base_y *= K; h *= K
    w = h * 0.42
    tiers = 4
    for i in range(tiers):
        ty = base_y - h * (0.18 + i * 0.22)
        tw = w * (1 - i * 0.2)
        top = ty - h * 0.36
        sd.polygon([(x - tw, ty), (x + tw, ty), (x, top)], fill=DARK)
        if snow:
            sd.polygon([(x - tw * 0.9, ty - h * 0.01), (x - tw * 0.2, ty - h * 0.07), (x - tw * 0.55, ty - h * 0.02)], fill=SNOW)
            sd.polygon([(x + tw * 0.15, ty - h * 0.06), (x + tw * 0.88, ty - h * 0.01), (x + tw * 0.5, ty - h * 0.025)], fill=SNOW)
    sd.rectangle([x - w * 0.12, base_y - h * 0.2, x + w * 0.12, base_y], fill=DARK)
    if deco:
        for i in range(14):
            u = rnd.random(); v = rnd.uniform(-0.8, 0.8)
            ly = base_y - h * (0.2 + u * 0.72)
            half = w * (1 - (ly - (base_y - h * 0.92)) / (h * 0.72) * 0) * (0.18 + 0.82 * (1 - u)) * 0.85
            lights.append(((x + v * half) / K, ly / K, rnd.choice([(255, 70, 70), (255, 214, 90), (90, 230, 120), (120, 200, 255)])))
        lights.append((x / K, (base_y - h * 1.02) / K, (255, 236, 150), 'star'))

def house(x, base_y, w, h, roof=0.55):
    x *= K; base_y *= K; w *= K; h *= K
    sd.rectangle([x - w / 2, base_y - h, x + w / 2, base_y], fill=DARK)
    sd.polygon([(x - w * 0.62, base_y - h), (x + w * 0.62, base_y - h), (x, base_y - h - w * roof)], fill=DARK)
    # neige sur le toit
    sd.polygon([(x - w * 0.62, base_y - h), (x, base_y - h - w * roof), (x + w * 0.62, base_y - h),
                (x + w * 0.5, base_y - h - w * 0.06), (x, base_y - h - w * roof + w * 0.1), (x - w * 0.5, base_y - h - w * 0.06)], fill=SNOW)
    sd.rectangle([x + w * 0.18, base_y - h - w * roof * 0.8, x + w * 0.3, base_y - h - w * 0.1], fill=DARK)   # cheminée
    for (fx, fy) in ((-0.22, 0.55), (0.2, 0.55)):
        lights.append(((x + fx * w) / K, (base_y - h * fy) / K, (255, 196, 96), ('win', w / K * 0.16, h / K * 0.22)))

def snowman(x, base_y, s):
    x *= K; base_y *= K; s *= K
    for r, oy in ((0.5, 0.5), (0.36, 1.25), (0.26, 1.82)):
        sd.ellipse([x - r * s, base_y - (oy + r) * s, x + r * s, base_y - (oy - r) * s], fill=DARK)
    sd.rectangle([x - 0.2 * s, base_y - 2.5 * s, x + 0.2 * s, base_y - 2.05 * s], fill=DARK)
    sd.rectangle([x - 0.32 * s, base_y - 2.1 * s, x + 0.32 * s, base_y - 2.02 * s], fill=DARK)
    sd.line([(x - 0.3 * s, base_y - 1.3 * s), (x - 0.8 * s, base_y - 1.6 * s)], fill=DARK, width=int(K * 1.5))
    sd.line([(x + 0.3 * s, base_y - 1.3 * s), (x + 0.75 * s, base_y - 1.7 * s)], fill=DARK, width=int(K * 1.5))

def fence(x0, x1, yfun, h):
    for x in np.arange(x0, x1, 9):
        y = yfun(x)
        sd.rectangle([(x - 1.2) * K, (y - h) * K, (x + 1.2) * K, (y + 4) * K], fill=DARK)
        sd.polygon([((x - 1.2) * K, (y - h) * K), ((x + 1.2) * K, (y - h) * K), (x * K, (y - h - 3) * K)], fill=DARK)
    ys = [yfun(x) for x in (x0, x1)]
    for f in (0.35, 0.7):
        sd.line([(x0 * K, (ys[0] - h * f) * K), (x1 * K, (ys[1] - h * f) * K)], fill=DARK, width=int(K * 1.6))

# placement : comme le cimetière (groupes à gauche, milieu, droite) mais en village de Noël
for x, h in ((70, 34), (96, 46), (128, 30), (900, 40), (928, 30), (958, 48), (985, 32)):
    pine(x, far(x) + 6, h)
house(205, near(205) + 2, 44, 26)
fence(250, 330, lambda x: near(x) + 1, 12)
pine(512, far(512) + 10, 92, deco=True)                 # le grand sapin décoré au milieu (à la place de l'arbre mort)
for x, h in ((470, 30), (556, 34), (590, 24), (438, 22)):
    pine(x, far(x) + 6, h)
house(760, near(760) + 2, 52, 30)
house(818, near(818) + 2, 36, 22)
fence(680, 735, lambda x: near(x) + 1, 11)
snowman(380, near(380) + 2, 9)
snowman(640, near(640) + 2, 7)

# ── 6. traîneau du Père Noël devant la lune (à la place des chauves-souris) ──
def reindeer(x, y, s, phase):
    x *= K; y *= K; s *= K
    sd.ellipse([x - 3.2 * s, y - 1.1 * s, x + 3.2 * s, y + 1.1 * s], fill=DARK)          # corps
    sd.polygon([(x + 2.4 * s, y - 0.6 * s), (x + 3.6 * s, y - 2.6 * s), (x + 4.4 * s, y - 2.2 * s), (x + 3.2 * s, y)], fill=DARK)  # cou
    sd.ellipse([x + 3.4 * s, y - 3.2 * s, x + 5.2 * s, y - 2.0 * s], fill=DARK)          # tête
    lw = max(1, int(s * 0.45))
    sd.line([(x + 3.9 * s, y - 3.0 * s), (x + 3.3 * s, y - 4.6 * s), (x + 2.6 * s, y - 5.0 * s)], fill=DARK, width=lw)
    sd.line([(x + 3.5 * s, y - 4.0 * s), (x + 4.2 * s, y - 4.8 * s)], fill=DARK, width=lw)
    for dx, ang in ((-2.4, 0.9 + phase), (-1.8, 0.4 + phase), (1.9, -0.9 - phase), (2.5, -0.4 - phase)):
        ex = x + dx * s + math.sin(ang) * 2.4 * s; ey = y + math.cos(ang) * 2.4 * s
        sd.line([(x + dx * s, y + 0.5 * s), (ex, ey)], fill=DARK, width=int(s * 0.7))
    sd.polygon([(x - 3.1 * s, y - 0.4 * s), (x - 4.2 * s, y - 1.4 * s), (x - 3.4 * s, y + 0.1 * s)], fill=DARK)   # queue

def sleigh(x, y, s):
    x *= K; y *= K; s *= K
    sd.polygon([(x - 6 * s, y - 3 * s), (x + 3 * s, y - 3 * s), (x + 4.5 * s, y - 5.5 * s), (x + 5.5 * s, y - 5 * s),
                (x + 4.5 * s, y + 0.5 * s), (x - 5 * s, y + 0.5 * s), (x - 7 * s, y - 1 * s)], fill=DARK)
    sd.line([(x - 7 * s, y + 2 * s), (x + 5 * s, y + 2 * s), (x + 7 * s, y + 0.5 * s)], fill=DARK, width=int(s * 0.9))
    sd.line([(x - 3 * s, y + 0.5 * s), (x - 3 * s, y + 2 * s)], fill=DARK, width=int(s * 0.8))
    sd.line([(x + 2 * s, y + 0.5 * s), (x + 2 * s, y + 2 * s)], fill=DARK, width=int(s * 0.8))
    sd.ellipse([x - 3.5 * s, y - 8.5 * s, x + 0.5 * s, y - 3.5 * s], fill=DARK)       # sac de cadeaux
    sd.ellipse([x + 0.6 * s, y - 7.4 * s, x + 3.2 * s, y - 4.6 * s], fill=DARK)       # Père Noël (corps)
    sd.ellipse([x + 1.2 * s, y - 9.2 * s, x + 2.8 * s, y - 7.4 * s], fill=DARK)       # tête
    sd.polygon([(x + 1.0 * s, y - 8.6 * s), (x + 3.0 * s, y - 8.6 * s), (x + 0.4 * s, y - 10.6 * s)], fill=DARK)   # bonnet

# le traîneau passe devant la lune, en montant vers la droite
S_ = 1.7
sx, sy = 590, 64
sleigh(sx, sy, S_)
for i in range(4):
    reindeer(sx + 19 + i * 14, sy - 8 - i * 4.6, 1.45, (i % 2) * 0.5)
# rênes
sd.line([((sx + 7) * K, (sy - 3) * K), ((sx + 19 + 3 * 14 + 4) * K, (sy - 8 - 3 * 4.6 - 2) * K)], fill=DARK, width=int(K * 0.9))

silA = np.asarray(sil.resize((Ww, Hh), Image.LANCZOS)).astype(np.float32) / 255
scene = scene * (1 - silA[..., 3:4]) + silA[..., :3] * 255 * silA[..., 3:4]

# texture brossée sur le décor ajouté (comme le reste de l'image)
covered = np.clip(farA + silA[..., 3], 0, 1)
scene = scene * (1 + (tex_bottom[..., None] - 1) * covered[..., None] * 0.8)

# ── 7. petites lumières (fenêtres, guirlande du sapin, étoile) ──
glowL = np.zeros_like(scene)
for L in lights:
    x, y, c = L[0], L[1], np.array(L[2], np.float32)
    kind = L[3] if len(L) > 3 else 'dot'
    if isinstance(kind, tuple):
        _, w, h = kind
        m = ((np.abs(xx - x) <= w) & (np.abs(yy - y) <= h)).astype(np.float32)
        m = cv2.GaussianBlur(m, (0, 0), 0.6)
        scene = scene * (1 - m[..., None]) + c * m[..., None]
        halo = np.exp(-(((xx - x) / (w * 3 + 3)) ** 2 + ((yy - y) / (h * 3 + 3)) ** 2))
        glowL += halo[..., None] * c * 0.35
    elif kind == 'star':
        r = np.hypot(xx - x, yy - y)
        st = np.exp(-(r / 1.6) ** 2) + 0.5 * np.exp(-((xx - x) / 5.5) ** 2 - ((yy - y) / 0.9) ** 2) + 0.5 * np.exp(-((xx - x) / 0.9) ** 2 - ((yy - y) / 5.5) ** 2)
        glowL += st[..., None] * c + np.exp(-(r / 7) ** 2)[..., None] * c * 0.25
    else:
        r = np.hypot(xx - x, yy - y)
        glowL += (np.exp(-(r / 0.9) ** 2) * 0.9 + np.exp(-(r / 3.2) ** 2) * 0.22)[..., None] * c
scene = scene + glowL

# ── 8. on assemble : décor neuf à l'intérieur, bord déchiré/glacé d'origine ──
w = interior_w[..., None]
mask_new = np.clip(((yy >= CUT) | (bat > 0)).astype(np.float32) + silA[..., 3] * 4, 0, 1)[..., None]
edge_glow = (glow & (dist < 10)).astype(np.float32)
edge_glow = cv2.GaussianBlur(edge_glow, (0, 0), 1.2)[..., None]
dark = np.clip(0.18 + 0.82 * (dist / 18) ** 0.8, 0, 1)[..., None]
bottom_band = (yy >= CUT)[..., None]
band_val = np.where(bottom_band, rgb * edge_glow + scene * dark * (1 - edge_glow), rgb)
out = band_val * (1 - w * mask_new) + scene * (w * mask_new)
out = np.clip(out, 0, 255)
res = np.dstack([out, al]).astype(np.uint8)
Image.fromarray(res, 'RGBA').save('out/ChristmasPanel.png')
prev = Image.new('RGBA', (Ww, Hh), (255, 255, 255, 255)); prev.alpha_composite(Image.fromarray(res, 'RGBA'))
prev.convert('RGB').save('out/apercu_panel.png')
print('ok')
