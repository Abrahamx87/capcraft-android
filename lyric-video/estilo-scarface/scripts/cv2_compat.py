"""Reemplazo mínimo de OpenCV (cv2) hecho con numpy + scipy + Pillow.
Solo implementa lo que usa el motor del lyric video. Se usa automáticamente si `import cv2` no existe
(por ejemplo en Termux/Android, donde OpenCV no se puede instalar)."""
import math
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi

INTER_NEAREST, INTER_LINEAR, INTER_CUBIC, INTER_AREA = 0, 1, 2, 3
BORDER_CONSTANT, BORDER_REPLICATE, BORDER_REFLECT, BORDER_WRAP, BORDER_REFLECT_101 = 0, 1, 2, 3, 4
LINE_AA = 16
COLOR_BGR2GRAY = 6
MORPH_RECT, MORPH_ELLIPSE = 0, 2


def setNumThreads(n):
    pass


# ---------------------------------------------------------------- io
def imread(path, flag=1):
    im = Image.open(path)
    if flag == 0:
        return np.asarray(im.convert('L')).copy()
    return np.ascontiguousarray(np.asarray(im.convert('RGB'))[..., ::-1])


def imwrite(path, arr):
    a = np.asarray(arr)
    if a.ndim == 3:
        a = a[..., ::-1]
    Image.fromarray(np.ascontiguousarray(a)).save(path)
    return True


# ---------------------------------------------------------------- helpers
def _channels(a):
    return [a] if a.ndim == 2 else [a[..., k] for k in range(a.shape[2])]


def _stack(chs, like):
    out = chs[0] if like.ndim == 2 else np.stack(chs, axis=2)
    if like.dtype == np.uint8:
        out = np.clip(out + 0.5, 0, 255).astype(np.uint8)
    return out


def _f32(a):
    return np.ascontiguousarray(a, dtype=np.float32)


# ---------------------------------------------------------------- resize
def resize(src, dsize, fx=0, fy=0, interpolation=INTER_LINEAR):
    h0, w0 = src.shape[:2]
    if dsize is None or dsize == (0, 0):
        dsize = (int(round(w0 * fx)), int(round(h0 * fy)))
    w, h = int(dsize[0]), int(dsize[1])
    if (w, h) == (w0, h0):
        return src.copy()
    if interpolation == INTER_AREA and w0 % w == 0 and h0 % h == 0:
        fy_, fx_ = h0 // h, w0 // w
        a = src.astype(np.float32).reshape(h, fy_, w, fx_, *src.shape[2:]).mean(axis=(1, 3))
        return a.astype(src.dtype) if src.dtype == np.uint8 else a
    if interpolation == INTER_AREA:
        res = Image.Resampling.BOX if (w <= w0 and h <= h0) else Image.Resampling.BILINEAR
    elif interpolation == INTER_NEAREST:
        res = Image.Resampling.NEAREST
    elif interpolation == INTER_CUBIC:
        res = Image.Resampling.BICUBIC
    else:
        res = Image.Resampling.BILINEAR
    chs = [np.asarray(Image.fromarray(_f32(c)).resize((w, h), res)) for c in _channels(src)]
    return _stack(chs, src)


# ---------------------------------------------------------------- filters
def GaussianBlur(src, ksize, sigmaX, sigmaY=0, borderType=BORDER_REFLECT_101):
    sy = sigmaY if sigmaY else sigmaX
    a = _f32(src)
    sig = (sy, sigmaX) if a.ndim == 2 else (sy, sigmaX, 0)
    out = ndi.gaussian_filter(a, sig, mode='mirror', truncate=3.0)
    return out.astype(src.dtype) if src.dtype == np.uint8 else out


def blur(src, ksize):
    kx, ky = ksize
    a = _f32(src)
    size = (ky, kx) if a.ndim == 2 else (ky, kx, 1)
    out = ndi.uniform_filter(a, size=size, mode='mirror')
    return out.astype(src.dtype) if src.dtype == np.uint8 else out


def getStructuringElement(shape, ksize):
    kx, ky = ksize
    k = np.ones((ky, kx), np.uint8)
    if shape == MORPH_ELLIPSE:
        cy, cx = (ky - 1) / 2.0, (kx - 1) / 2.0
        ry, rx = max(ky / 2.0, 0.5), max(kx / 2.0, 0.5)
        yy, xx = np.mgrid[0:ky, 0:kx]
        k = ((((yy - cy) / ry) ** 2 + ((xx - cx) / rx) ** 2) <= 1.0).astype(np.uint8)
    return k


def dilate(src, kernel, iterations=1):
    fp = np.asarray(kernel) > 0
    out = src
    for _ in range(iterations):
        if fp.all():
            out = ndi.maximum_filter(out, size=fp.shape if out.ndim == 2 else fp.shape + (1,), mode='nearest')
        else:
            f = fp if out.ndim == 2 else fp[..., None]
            out = ndi.maximum_filter(out, footprint=f, mode='nearest')
    return out


def cvtColor(src, code):
    a = _f32(src)
    return (a[..., 0] * 0.114 + a[..., 1] * 0.587 + a[..., 2] * 0.299).astype(np.float32)


def copyMakeBorder(a, top, bottom, left, right, borderType=BORDER_CONSTANT, value=0):
    pw = ((top, bottom), (left, right)) + (((0, 0),) if a.ndim == 3 else ())
    return np.pad(a, pw, mode='constant', constant_values=value)


# ---------------------------------------------------------------- geometry
def getRotationMatrix2D(center, angle, scale):
    cx, cy = center
    a = math.radians(angle)
    al, be = scale * math.cos(a), scale * math.sin(a)
    return np.array([[al, be, (1 - al) * cx - be * cy], [-be, al, be * cx + (1 - al) * cy]], np.float64)


def _reflect_idx(idx, n):
    j = np.mod(idx, 2 * n)
    return np.where(j >= n, 2 * n - 1 - j, j)


def warpAffine(src, M, dsize, flags=INTER_LINEAR, borderMode=BORDER_CONSTANT, borderValue=0):
    w, h = int(dsize[0]), int(dsize[1])
    M = np.asarray(M, np.float64)
    H0, W0 = src.shape[:2]
    if borderMode == BORDER_WRAP:   # solo traslación (niebla): desplazamiento con envoltura
        tx, ty = M[0, 2], M[1, 2]
        a = _f32(src)
        out = ndi.shift(a, (ty, tx) if a.ndim == 2 else (ty, tx, 0), order=1, mode='grid-wrap')
        return out
    A = np.vstack([M, [0, 0, 1]])
    Ai = np.linalg.inv(A)
    corners = np.array([[0, 0, 1], [w - 1, 0, 1], [0, h - 1, 1], [w - 1, h - 1, 1]], np.float64).T
    sc = Ai @ corners
    x0 = int(math.floor(sc[0].min())) - 2; x1 = int(math.ceil(sc[0].max())) + 3
    y0 = int(math.floor(sc[1].min())) - 2; y1 = int(math.ceil(sc[1].max())) + 3
    a = _f32(src)
    if borderMode in (BORDER_REFLECT, BORDER_REFLECT_101):
        xi = _reflect_idx(np.arange(x0, x1), W0); yi = _reflect_idx(np.arange(y0, y1), H0)
        crop = a[np.ix_(yi, xi)]
    else:
        cx0, cy0, cx1, cy1 = max(x0, 0), max(y0, 0), min(x1, W0), min(y1, H0)
        if cx1 <= cx0 or cy1 <= cy0:
            return np.zeros((h, w) + src.shape[2:], np.float32)
        crop = a[cy0:cy1, cx0:cx1]
        x0, y0 = cx0, cy0
    # inversa en coordenadas del recorte; PIL usa centros de pixel desplazados medio pixel
    ia, ib, ic = Ai[0]
    id_, ie, if_ = Ai[1]
    ic = ic - x0; if_ = if_ - y0
    c_pil = ic - 0.5 * (ia + ib) + 0.5
    f_pil = if_ - 0.5 * (id_ + ie) + 0.5
    res = Image.Resampling.NEAREST if flags == INTER_NEAREST else Image.Resampling.BILINEAR
    chs = [np.asarray(Image.fromarray(np.ascontiguousarray(c)).transform((w, h), Image.Transform.AFFINE, (ia, ib, c_pil, id_, ie, f_pil), resample=res))
           for c in _channels(crop)]
    out = chs[0] if src.ndim == 2 else np.stack(chs, axis=2)
    return out if src.dtype != np.uint8 else np.clip(out + 0.5, 0, 255).astype(np.uint8)


# ---------------------------------------------------------------- dibujo (en sitio)
def circle(img, center, radius, color, thickness=-1, lineType=0):
    cx, cy = int(center[0]), int(center[1])
    r = int(radius)
    H, W = img.shape[:2]
    x0, x1, y0, y1 = max(cx - r - 1, 0), min(cx + r + 2, W), max(cy - r - 1, 0), min(cy + r + 2, H)
    if x1 <= x0 or y1 <= y0:
        return img
    yy, xx = np.mgrid[y0:y1, x0:x1]
    m = np.clip(r + 0.5 - np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2), 0, 1).astype(np.float32)
    reg = img[y0:y1, x0:x1]
    img[y0:y1, x0:x1] = reg * (1 - m) + color * m
    return img


def line(img, p1, p2, color, thickness=1, lineType=0):
    H, W = img.shape[:2]
    n = int(max(abs(p2[0] - p1[0]), abs(p2[1] - p1[1]))) + 2
    xs = np.rint(np.linspace(p1[0], p2[0], n)).astype(int)
    ys = np.rint(np.linspace(p1[1], p2[1], n)).astype(int)
    ok = (xs >= 0) & (xs < W) & (ys >= 0) & (ys < H)
    xs, ys = xs[ok], ys[ok]
    img[ys, xs] = np.maximum(img[ys, xs], color)
    return img


def fillConvexPoly(img, pts, color, lineType=0):
    H, W = img.shape[:2]
    m = Image.new('L', (W, H), 0)
    ImageDraw.Draw(m).polygon([(int(x), int(y)) for x, y in np.asarray(pts).reshape(-1, 2)], fill=255)
    mk = np.asarray(m) > 0
    img[mk] = color
    return img
