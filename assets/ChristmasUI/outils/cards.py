# Fonds des cartes de Noël à partir des cartes Halloween (mêmes rayons, mêmes étoiles, même cadre)
# tombes / croix → sapins, cadeau, bonhomme de neige ; sol sombre → neige ; toiles d'araignée → boules de Noël
import numpy as np, cv2, math
from PIL import Image, ImageDraw
from scipy.ndimage import median_filter, gaussian_filter1d

K = 4

def make(name, legendary=False):
    a = np.asarray(Image.open(f'in/card_{name}.png').convert('RGBA')).astype(np.float32)
    rgb = a[..., :3].copy(); al = a[..., 3]
    Hh, Ww = rgb.shape[:2]
    yy, xx = np.mgrid[0:Hh, 0:Ww]
    L = rgb.sum(-1)
    ground = rgb[380, 200].copy(); gL = ground.sum()
    # ligne du sol (première rangée égale à la couleur du sol, en descendant)
    hill = np.full(Ww, 392.0)
    for x in range(12, Ww - 12):
        col = rgb[250:392, x]
        ok = np.all(np.abs(col - ground) < 6, axis=1)
        idx = [i for i in range(len(ok) - 6) if ok[i:i + 6].all()]
        if idx: hill[x] = 250 + idx[0]
    hill[:12] = hill[12]; hill[-12:] = hill[-13]
    xs_ = np.arange(Ww)
    hill = 329.0 - 17.0 * np.exp(-((xs_ - 225.0) / 95.0) ** 2)
    # tombes au-dessus du sol + toiles (légendaire) → on les efface (inpaint)
    mask = ((yy >= 262) & (yy < hill[None, :] + 6) & (L < gL * 0.8) & (xx > 11) & (xx < Ww - 12)).astype(np.uint8)
    if legendary:
        blur = cv2.medianBlur(np.clip(rgb, 0, 255).astype(np.uint8), 9).astype(np.float32).sum(-1)
        web = ((L - blur) > 9) & (yy < 140) & ((xx < 140) | (xx > Ww - 140)) & ~((np.abs(xx - 79) < 13) & (np.abs(yy - 37) < 13))
        mask |= web.astype(np.uint8)
    mask = cv2.dilate(mask, np.ones((3, 3), np.uint8), iterations=2)
    rgb8 = cv2.inpaint(np.clip(rgb, 0, 255).astype(np.uint8), mask, 6, cv2.INPAINT_TELEA)
    rgb = rgb8.astype(np.float32)

    # ── neige ──
    center = rgb[175, 196]
    snow_top = (center * 0.75 + 255 * 0.25) * (0.56 if legendary else 0.64)
    snow_bot = snow_top * 0.5
    t = np.clip((yy - hill[None, :]) / 60, 0, 1)[..., None]
    snowC = snow_top * (1 - t) + snow_bot * t
    rim = np.exp(-((yy - hill[None, :] - 1.2) / 1.3) ** 2)[..., None]
    snowC = snowC + rim * 55
    cover = np.clip(yy - hill[None, :] + 0.5, 0, 1)[..., None]
    out = rgb * (1 - cover) + snowC * cover

    # ── silhouettes ──
    sil = Image.new('RGBA', (Ww * K, Hh * K), (0, 0, 0, 0))
    d = ImageDraw.Draw(sil)
    dark = tuple(int(v) for v in ground * 0.8) + (255,)
    snowc = tuple(int(min(255, v * 1.25 + 30)) for v in snow_top) + (255,)
    hy = lambda x: float(hill[int(np.clip(x, 0, Ww - 1))])

    def pine(x, h):
        by = (hy(x) + 4) * K; X = x * K; h *= K; w = h * 0.42
        for i in range(4):
            ty = by - h * (0.18 + i * 0.22); tw = w * (1 - i * 0.2); top = ty - h * 0.36
            d.polygon([(X - tw, ty), (X + tw, ty), (X, top)], fill=dark)
            d.polygon([(X - tw * 0.9, ty - h * 0.01), (X - tw * 0.2, ty - h * 0.07), (X - tw * 0.55, ty - h * 0.02)], fill=snowc)
            d.polygon([(X + tw * 0.15, ty - h * 0.06), (X + tw * 0.88, ty - h * 0.01), (X + tw * 0.5, ty - h * 0.025)], fill=snowc)
        d.rectangle([X - w * 0.12, by - h * 0.2, X + w * 0.12, by], fill=dark)

    def gift(x, w, h):
        by = (hy(x) + 3) * K; X = x * K; w *= K; h *= K
        d.rectangle([X - w / 2, by - h, X + w / 2, by], fill=dark)
        d.rectangle([X - w * 0.58, by - h - h * 0.22, X + w * 0.58, by - h + h * 0.02], fill=dark)
        d.ellipse([X - w * 0.42, by - h * 1.62, X - w * 0.02, by - h * 1.2], outline=dark, width=int(K * 2.2))
        d.ellipse([X + w * 0.02, by - h * 1.62, X + w * 0.42, by - h * 1.2], outline=dark, width=int(K * 2.2))
        d.line([(X, by - h * 0.05), (X, by - h * 1.2)], fill=snowc, width=int(K * 1.2))       # ruban
        d.line([(X - w * 0.58, by - h * 1.09), (X + w * 0.58, by - h * 1.09)], fill=snowc, width=int(K * 1.0))

    def snowman(x, s):
        by = (hy(x) + 3) * K; X = x * K; s *= K
        for r, oy in ((0.5, 0.5), (0.36, 1.25), (0.26, 1.82)):
            d.ellipse([X - r * s, by - (oy + r) * s, X + r * s, by - (oy - r) * s], fill=dark)
        d.rectangle([X - 0.2 * s, by - 2.5 * s, X + 0.2 * s, by - 2.05 * s], fill=dark)
        d.rectangle([X - 0.32 * s, by - 2.1 * s, X + 0.32 * s, by - 2.02 * s], fill=dark)
        d.line([(X - 0.3 * s, by - 1.3 * s), (X - 0.85 * s, by - 1.65 * s)], fill=dark, width=int(K * 2))
        d.line([(X + 0.3 * s, by - 1.3 * s), (X + 0.8 * s, by - 1.75 * s)], fill=dark, width=int(K * 2))

    pine(64, 64); pine(98, 38)
    gift(128, 22, 16)
    snowman(256, 17)
    pine(318, 58); pine(350, 36)

    if legendary:   # boules de Noël suspendues dans les coins (à la place des toiles)
        for (x, ln, r) in ((34, 46, 10), (62, 26, 8), (88, 58, 9), (Ww - 34, 46, 10), (Ww - 62, 26, 8), (Ww - 88, 58, 9)):
            X = x * K
            d.line([(X, 11 * K), (X, (11 + ln) * K)], fill=dark, width=int(K * 1.4))
            cy = (11 + ln + r) * K
            d.rectangle([X - r * 0.35 * K, cy - r * K - 3.5 * K, X + r * 0.35 * K, cy - r * K + 1 * K], fill=dark)
            d.ellipse([X - r * K, cy - r * K, X + r * K, cy + r * K], fill=dark)
            hl = tuple(int(min(255, v * 1.6 + 40)) for v in ground) + (255,)
            d.ellipse([X - r * 0.55 * K, cy - r * 0.6 * K, X - r * 0.15 * K, cy - r * 0.2 * K], fill=hl)
    silA = np.asarray(sil.resize((Ww, Hh), Image.LANCZOS)).astype(np.float32) / 255
    out = out * (1 - silA[..., 3:4]) + silA[..., :3] * 255 * silA[..., 3:4]

    # ── cadre d'origine redessiné par-dessus la neige ──
    fr = Image.new('L', (Ww * K, Hh * K), 0)
    ImageDraw.Draw(fr).rounded_rectangle([9 * K, 9 * K, (Ww - 9) * K - 1, (Hh - 9) * K - 1], radius=13 * K, outline=255, width=2 * K)
    frA = np.asarray(fr.resize((Ww, Hh), Image.LANCZOS)).astype(np.float32)[..., None] / 255
    frame_col = a[200, 9, :3]
    on_snow = (yy >= hill[None, :] - 1)[..., None]
    if legendary:
        top = (~on_snow)
        out = np.where(top, out * (1 - frA) + frame_col * frA, out)
    frame_draw = np.where(on_snow, np.maximum(out * 1.25 + 18, frame_col), out)
    out = np.where(on_snow, out * (1 - frA) + frame_draw * frA, out)
    res = np.dstack([np.clip(out, 0, 255), al]).astype(np.uint8)
    Image.fromarray(res, 'RGBA').save(f'out/ChristmasCard_{name}.png')
    return Image.fromarray(res, 'RGBA')

ims = [make(n, n == 'legendary') for n in ('common', 'rare', 'epic', 'legendary')]
S = Image.new('RGBA', (392 * 4 + 30, 400), (255, 255, 255, 255))
for i, im in enumerate(ims): S.alpha_composite(im, (i * 402, 0))
S.convert('RGB').save('out/apercu_cartes.png')
print('ok')
