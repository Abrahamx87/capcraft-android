#!/usr/bin/env python3
"""Prepara los 3 archivos de imagen que usa el motor, a partir de UNA portada (jpg/png) con 2 personas.
   Uso: python prep_assets.py portada.jpg ../assets
   Genera en la carpeta de salida:  bg_orig.png (portada a 2112 px de ancho), mask.png (recorte de personas),
                                    plate_fill.png (fondo sin personas, para el paralaje de la cámara)
   Opcional: --clean-top 0.235  rellena la franja superior (si la portada trae el título horneado) con degradado de cielo.
   Requiere: pip install rembg onnxruntime opencv-python numpy pillow  (los modelos de rembg se descargan solos)."""
import os, argparse
import numpy as np, cv2
from PIL import Image

ap = argparse.ArgumentParser()
ap.add_argument('cover'); ap.add_argument('out'); ap.add_argument('--clean-top', type=float, default=0.0)
a = ap.parse_args(); os.makedirs(a.out, exist_ok=True)

im = Image.open(a.cover).convert('RGB'); w0, h0 = im.size; W = 2112; H = int(round(h0 * W / w0))
im = im.resize((W, H), Image.LANCZOS); im.save(os.path.join(a.out, 'bg_orig.png'))

# --- recorte: unión de dos modelos (isnet + u2net_human_seg) para no comerse partes de la cara
from rembg import new_session, remove
masks = []
for name in ('isnet-general-use', 'u2net_human_seg'):
    s = new_session(name, providers=['CPUExecutionProvider'])
    masks.append(np.asarray(remove(im, session=s, only_mask=True)).astype(np.float32) / 255)
u = (np.maximum(*masks) > 0.5).astype(np.uint8)
n, lab, st, _ = cv2.connectedComponentsWithStats(u); keep = np.zeros_like(u)
for i in range(1, n):
    if st[i, 4] > 3000: keep[lab == i] = 1                      # quita islas pequeñas
n, lab, st, _ = cv2.connectedComponentsWithStats(1 - keep)
for i in range(1, n):
    if st[i, 4] < 4000: keep[lab == i] = 1                      # tapa huecos pequeños
keep = cv2.dilate(keep, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (5, 5)))
cv2.imwrite(os.path.join(a.out, 'mask.png'), (cv2.GaussianBlur(keep.astype(np.float32), (0, 0), 1.6) * 255).astype(np.uint8))

# --- fondo limpio (opcional) y sin personas
bg = cv2.cvtColor(np.asarray(im), cv2.COLOR_RGB2BGR); f = bg.astype(np.float32)
if a.clean_top > 0:
    g = cv2.cvtColor(bg, cv2.COLOR_BGR2GRAY).astype(np.float32); y1 = int(a.clean_top * H); out = f.copy()
    for r in range(y1):
        k = g[r] <= np.percentile(g[r], 40); out[r] = np.median(f[r][k], axis=0)
    out[:y1] = cv2.GaussianBlur(out[:y1], (0, 0), sigmaX=40, sigmaY=6)
    wgt = np.zeros(H, np.float32); y0 = int(0.85 * y1); wgt[:y0] = 1; wgt[y0:y1] = np.linspace(1, 0, y1 - y0)
    f = f * (1 - wgt[:, None, None]) + out * wgt[:, None, None]
bgc = np.clip(f, 0, 255).astype(np.uint8)
big = cv2.dilate(keep, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (81, 81))); s4 = 4
sm = cv2.resize(bgc, (W // s4, H // s4), interpolation=cv2.INTER_AREA)
ms = cv2.resize(big, (W // s4, H // s4), interpolation=cv2.INTER_NEAREST)
inp = cv2.GaussianBlur(cv2.inpaint(sm, ms, 9, cv2.INPAINT_TELEA), (0, 0), 5)
fill = cv2.resize(inp, (W, H), interpolation=cv2.INTER_CUBIC).astype(np.float32) * 0.55
fm = cv2.GaussianBlur(big.astype(np.float32), (0, 0), 14)[..., None]
res = bgc.astype(np.float32) * (1 - fm) + fill * fm + np.random.RandomState(2).randn(H, W, 1).astype(np.float32) * 1.5 * fm
cv2.imwrite(os.path.join(a.out, 'plate_fill.png'), np.clip(res, 0, 255).astype(np.uint8))
print('listo en', a.out)
