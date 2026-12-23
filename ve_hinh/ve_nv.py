"""Nhan vat nguoi choi (tru Khoi, ve trong ve.py): 9 bo hinh 26x32 (4 khung x 3 hang: truoc, ngang, sau) va 10 chan dung 64x80.
ve.py goi ve_nv.ve(save). Chay rieng de xem: python3 ve_nv.py thu_muc_ra"""
import math, sys
import numpy as np
from PIL import Image, ImageDraw
INK = (29, 26, 38, 255)
def C(h): h = h.lstrip("#"); return (int(h[:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255)
def mix(a, b, k): return tuple(int(a[i] + (b[i] - a[i]) * k) for i in range(3)) + (255,)
def dark(c, k=.28): return mix(c, (30, 20, 60), k)
def lite(c, k=.25): return mix(c, (255, 240, 170), k)
def outline(im, col=INK):
    a = np.array(im); m = a[..., 3] > 100; g = np.zeros_like(m)
    g[1:] |= m[:-1]; g[:-1] |= m[1:]; g[:, 1:] |= m[:, :-1]; g[:, :-1] |= m[:, 1:]
    a[g & ~m] = col
    return Image.fromarray(a)

W, H = 26, 32
VANG, DO_, TRANG, NAU = C("#e8b43c"), C("#d0392f"), C("#f4efe0"), C("#8a5a34")
NV = {      # da, toc, ao, quan, vien, nu, vay, vai (rong hep), tay (mau ao hay tran), chan (ong quan)
    "can": dict(da="#c98e62", toc="#2a2030", ao="#b5502e", quan="#3a3444", vien="#6b4a32", vai=1),
    "vinh": dict(da="#c98a5a", toc="#2a2030", ao="#2f928c", quan="#8a7452", vien="#e8dcb8", xan=True),
    "bach": dict(da="#e2ae80", toc="#241c2a", ao="#efe9da", quan="#33303e", vien="#2a2632"),
    "rang": dict(da="#d6a074", toc="#2a2030", ao="#463a68", quan="#2c2540", vien="#f08a34", ao_dai=True),
    "lua": dict(da="#f0c8a0", toc="#1e1a28", ao="#ec7890", quan="#2c2638", vien="#f8e8e0", nu=True, vay=True),
    "thao": dict(da="#eabf92", toc="#33241f", ao="#62a848", quan="#4c5a3c", vien="#f0e6c0", nu=True),
    "thuc": dict(da="#e6b488", toc="#1e1a28", ao="#c23434", quan="#6a2438", vien="#f0c040", nu=True, vai=1),
    "sen": dict(da="#eec49a", toc="#231d2c", ao="#7cc4e4", quan="#f2ead8", vien="#ffffff", nu=True),
    "yen": dict(da="#f4d0ac", toc="#1e1a28", ao="#8a4aa8", quan="#f0e2c0", vien="#f4cc4c", nu=True, vay=True, ao_dai=True),
}

class Khung:
    """mot khung hinh; toa do nhu nguoi 22x28 cu, lech (2,4) de chua cho mu va long chim"""
    def __init__(s, d, f, k):
        s.im = Image.new("RGBA", (W, H)); s.g = ImageDraw.Draw(s.im)
        s.d, s.f = d, f; s.b = f % 2; s.s = [0, 1, 0, -1][f]
        s.da, s.toc, s.ao, s.quan, s.vien = [C(k[x]) for x in ("da", "toc", "ao", "quan", "vien")]
        s.k = k; s.nu = k.get("nu"); s.r = k.get("vai", 0) - (1 if s.nu else 0)
    def R(s, x0, y0, x1, y1, c):
        if x1 >= x0 and y1 >= y0: s.g.rectangle([x0 + 2, y0 + 4, x1 + 2, y1 + 4], fill=c)
    def P(s, c, *ps):
        for x, y in ps: s.R(x, y, x, y, c)
    def L(s, c, *ps, w=1): s.g.line([(x + 2, y + 4) for x, y in ps], fill=c, width=w)
    def poly(s, c, *ps): s.g.polygon([(x + 2, y + 4) for x, y in ps], fill=c)
    def el(s, c, x0, y0, x1, y1): s.g.ellipse([x0 + 2, y0 + 4, x1 + 2, y1 + 4], fill=c)

    def chan(s):
        k, q, f = s.k, s.quan, s.f; q2 = dark(q, .3); de = C("#5a3a28") if not k.get("xan") else s.da
        if k.get("vay"):
            fx = [(8, 12), (7, 13), (8, 12), (9, 11)][f] if s.d != "side" else [(8, 11), (6, 13), (8, 11), (7, 12)][f]
            for i, x in enumerate(fx): s.R(x, 24, x + 2, 25 - (1 if f == (1, 3)[i] and s.d != "side" else 0), de)
            for y in range(18 + s.b, 25):
                n = (y - 18) // 3; e = s.s if y > 21 else 0
                s.R(7 - n + min(e, 0), y, 14 + n + max(e, 0), y, q); s.R(13 + n, y, 14 + n + max(e, 0), y, q2); s.R(10 + e, y, 10 + e, y, q2)
                s.R(8 - n, y, 8 - n, y, lite(q, .15))
            return
        mk = s.da if k.get("xan") else q
        if s.d == "side":
            a, b = [(8, 9), (12, 6), (8, 9), (11, 6)][f]      # hai ban chan
            if f % 2:
                s.poly(q2, (8, 18), (11, 18), (b + 2, 23), (b, 23)); s.R(b - 1, 22, b + 1, 23, dark(mk, .3)); s.R(b - 1, 24, b + 1, 24, dark(de, .3))
                s.poly(q, (9, 18), (13, 18), (a + 2, 23), (a, 23)); s.R(a, 22, a + 2, 24, mk); s.R(a, 25, a + 3, 25, de)
            else:
                s.R(b - 2, 19, b, 24, q2); s.R(a + 1, 19, a + 3, 22, q); s.R(a + 1, 23, a + 3, 24, mk); s.R(a + 1, 25, a + 4, 25, de)
        else:
            for i, x in enumerate((7, 12)):
                u = 2 if f == (1, 3)[i] else 0; c = q if i == 0 else dark(q, .15); m = c if not k.get("xan") else mk
                s.R(x, 19, x + 2, 24 - u, c); s.R(x, 23 - u, x + 2, 24 - u, m); s.R(x, 25 - u, x + 2, 25 - u, de if s.d == "down" else dark(de, .2)); s.R(x, 19, x, 22 - u, lite(c, .12))

    def than(s):
        b, r, c, d = s.b, s.r, s.ao, s.d
        x0, x1 = (7, 14) if d == "side" else (6 - r, 15 + r)
        if d == "side" and s.nu: x0, x1 = 8, 13
        s.R(x0, 12 + b, x1, 19, c); s.R(x1 - 1, 13 + b, x1, 19, dark(c)); s.R(x0, 12 + b, x0 + 1, 14 + b, lite(c, .35))
        if s.k.get("ao_dai"):
            for y in range(19, 24):
                n = (y - 18) // 3; e = s.s if y > 21 else 0
                s.R(x0 - n + min(e, 0), y, x1 + n + max(e, 0), y, c); s.R(x1 + n - 1, y, x1 + n + max(e, 0), y, dark(c))
            s.R(x0 - 1 + min(s.s, 0), 23, x1 + 1 + max(s.s, 0), 23, s.vien)
        s.R(x0, 18, x1, 18, s.vien)
    def tay(s, dai=True):
        b, r, c, d, t = s.b, s.r, s.ao, s.d, s.s
        if d == "side":
            x = 9 + t * 2; s.poly(dark(c, .14), (9, 13 + b), (12, 13 + b), (x + 2, 17 + b), (x, 17 + b)); s.R(x, 16 + b, x + 2, 17 + b, dark(c, .14) if dai else s.da); s.R(x, 18 + b, x + 2, 18 + b, s.da)
        else:
            for x, u, q in ((4 - r, t, c), (16 + r, -t, dark(c, .2))):
                s.R(x, 13 + b, x + 1, 17 + u, q); s.R(x, (18 if dai else 16) + u, x + 1, 18 + u, s.da)
    def dau(s):
        b, d, da = s.b, s.d, s.da; R = s.R
        s.g.rounded_rectangle([7, 6 + b, 18, 16 + b], 3, fill=da)
        if d == "down":
            R(15, 6 + b, 16, 10 + b, dark(da, .14)); R(7, 12 + b, 14, 12 + b, dark(da, .18))
            for x in (8, 13): R(x, 7 + b, x, 9 + b, INK)
            P = s.P; hong = mix(da, (235, 90, 90), .42)
            P(hong, (6, 10 + b), (7, 10 + b), (14, 10 + b), (15, 10 + b))
            if s.nu: P(INK, (7, 7 + b), (14, 7 + b)); P(C("#c8404a"), (10, 11 + b), (11, 11 + b))
            else: R(7, 5 + b, 9, 5 + b, s.toc); R(12, 5 + b, 14, 5 + b, s.toc)
        elif d == "side":
            R(14, 7 + b, 14, 9 + b, INK); R(8, 12 + b, 14, 12 + b, dark(da, .18)); s.P(mix(da, (235, 90, 90), .42), (12, 10 + b), (13, 10 + b)); s.P(dark(da, .15), (10, 8 + b), (10, 9 + b))
            if s.nu: s.P(INK, (13, 7 + b)); s.P(C("#c8404a"), (15, 11 + b))
    def toc_nen(s, dai=0):
        """toc co ban; dai = xoa xuong lung may hang"""
        b, d, h, R = s.b, s.d, s.toc, s.R
        if d == "down":
            R(6, 2 + b, 15, 4 + b, h); R(5, 3 + b, 6, (10 if s.nu else 8) + b, h); R(15, 3 + b, 16, (10 if s.nu else 8) + b, h)
        elif d == "side":
            R(5, 2 + b, 15, 4 + b, h); R(5, 3 + b, 9, (10 if s.nu else 9) + b, h); s.P(h, (16, 4 + b), (15, 5 + b))
        else:
            s.g.rounded_rectangle([7, 6 + b, 18, 15 + b], 3, fill=h); R(8, 3 + b, 12, 3 + b, lite(h, .3)); R(15, 5 + b, 16, 10 + b, dark(h, .3))
        R(7, 2 + b, 10, 2 + b, lite(h, .35))
    def duoi_toc(s, x, y, n, w=2):
        """bim toc dung dua: duoi cang xa goc cang lech"""
        for i in range(n):
            e = round(s.s * i / n * 2.4) - (round(i * .35) if s.d == "side" else 0); s.R(x + e, y + i, x + e + w - (1 if i > n - 3 else 0), y + i, s.toc)
        s.R(x, y + 1, x, y + n // 2, lite(s.toc, .3))

# moi nguoi: sau(k) ve sau lung, tren(k) ve de len than, dau(k) ve toc va mu
def can_sau(k):
    if k.d == "down": k.R(17, 5 + k.b, 21, 9 + k.b, C("#8a92a4")); k.R(17, 5 + k.b, 21, 5 + k.b, C("#c8d0dc")); k.L(NAU, (18, 10 + k.b), (15, 14 + k.b), w=2)
    if k.d == "side": k.R(1, 6 + k.b, 5, 10 + k.b, C("#8a92a4")); k.R(1, 6 + k.b, 5, 6 + k.b, C("#c8d0dc")); k.L(NAU, (4, 11 + k.b), (7, 18 + k.b), w=2)
def can_tren(k):
    b, da = k.b, C("#7a4e30")
    if k.d == "down":
        k.R(7, 14 + b, 14, 21, da); k.R(7, 12 + b, 7, 14 + b, da); k.R(14, 12 + b, 14, 14 + b, da); k.R(7, 14 + b, 14, 14 + b, lite(da)); k.R(13, 15 + b, 14, 21, dark(da)); k.R(5, 18, 16, 18, dark(da, .4)); k.R(10, 18, 11, 18, VANG); k.P(dark(da, .5), (9, 20), (10, 20), (11, 20))
    elif k.d == "side": k.R(11, 14 + b, 14, 21, da); k.R(7, 18, 14, 18, dark(da, .4)); k.R(14, 15 + b, 14, 21, dark(da))
    else:
        k.L(da, (7, 12 + b), (14, 18)); k.L(da, (14, 12 + b), (7, 18)); k.R(5, 18, 16, 18, dark(da, .4)); k.L(NAU, (6, 19 + b), (14, 11 + b), w=2); k.R(13, 5 + b, 19, 10 + b, C("#8a92a4")); k.R(13, 5 + b, 19, 5 + b, C("#c8d0dc")); k.R(18, 6 + b, 19, 10 + b, C("#5c6478"))
def can_dau(k):
    b, v = k.b, C("#a9b0be"); k.toc_nen()
    if k.d == "down": k.R(6, 11 + b, 15, 12 + b, mix(k.da, k.toc, .55)); k.R(9, 11 + b, 12, 11 + b, mix(k.da, k.toc, .25)); k.P(mix(k.da, k.toc, .55), (5, 9 + b), (16, 9 + b), (5, 10 + b), (16, 10 + b))
    if k.d == "side": k.R(10, 11 + b, 15, 12 + b, mix(k.da, k.toc, .55)); k.R(9, 9 + b, 9, 11 + b, mix(k.da, k.toc, .55))
    k.R(5, 1 + b, 16, 4 + b, v); k.R(6, 0 + b, 15, 1 + b, lite(v)); k.L(dark(v), (5, 4 + b), (16, 2 + b)); k.R(5, 4 + b, 16, 4 + b, dark(v))
    if k.d == "side": k.R(3 - k.f % 2, 3 + b, 5, 4 + b, v); k.R(2, 5 + b + k.s, 4, 5 + b + k.s, dark(v))
    elif k.d == "down": k.R(17, 2 + b, 18, 3 + b, v); k.R(17 + (k.s > 0), 4 + b, 18 + (k.s > 0), 6 + b, dark(v))
    else: k.R(9, 3 + b, 12, 5 + b, lite(v)); k.R(8 + k.s, 6 + b, 9 + k.s, 9 + b, v); k.R(12 + k.s, 6 + b, 13 + k.s, 8 + b, dark(v))

def luoi(k, xs, ys):
    for y in range(*ys):
        for x in range(*xs):
            if (x + y) % 3 == 0 or (x - y) % 3 == 0: k.P(C("#e8e0c4"), (x, y))
def vinh_tren(k):
    b = k.b
    if k.d == "down":
        for i in range(8): k.R(6 + i, 12 + b + i * 6 // 8, 9 + i, 13 + b + i * 6 // 8, C("#cfc49c")); k.P(C("#8f8866"), (7 + i, 12 + b + i * 6 // 8))
        k.R(14, 17, 18, 21, C("#c8964a")); k.R(14, 17, 18, 17, C("#ecc888")); k.R(14, 19, 18, 19, NAU)
    elif k.d == "side": luoi(k, (5, 9), (12 + b, 20 + b)); k.R(5, 18, 9, 21, C("#c8964a")); k.R(5, 18, 9, 18, C("#ecc888")); k.R(5, 20, 9, 20, NAU)
    else: k.R(6, 13 + b, 15, 20 + b, mix(k.ao, C("#2a4a52"), .45)); luoi(k, (6, 16), (12 + b, 21 + b)); k.R(6, 12 + b, 15, 12 + b, C("#e8e0c4")); k.R(3, 17, 6, 21, C("#c8964a")); k.R(3, 17, 6, 17, C("#ecc888"))
def vinh_dau(k):
    b, n = k.b, C("#e8cc84"); k.toc_nen()
    if k.d != "up": k.L(NAU, (5, 7 + b), (6, 12 + b)); k.L(NAU, (16, 7 + b), (15, 12 + b)) if k.d == "down" else None
    k.poly(n, (-1, 6 + b), (9, -3 + b), (12, -3 + b), (22, 6 + b)); k.poly(dark(n, .2), (13, -2 + b), (22, 6 + b), (15, 6 + b))
    k.L(lite(n, .5), (2, 5 + b), (9, -2 + b)); k.R(-1, 6 + b, 22, 6 + b, dark(n, .4)); k.L(dark(n, .16), (4, 3 + b), (17, 3 + b)); k.L(dark(n, .16), (7, 0 + b), (14, 0 + b))

def roi(k, a, b): k.L(C("#a87840"), a, b, w=2); k.P(DO_, b, (b[0], b[1] + 1), (b[0] + 1, b[1]))
def bach_sau(k):
    b = k.b
    if k.d == "down": roi(k, (4, 22 + b), (20, -2 + b))
    if k.d == "side": roi(k, (3, 22 + b), (6, -2 + b))
def bach_tren(k):
    b, v = k.b, k.vien
    if k.d == "down":
        k.L(v, (8, 12 + b), (11, 16 + b)); k.L(v, (13, 12 + b), (10, 16 + b)); k.R(10, 12 + b, 11, 13 + b, k.da); k.R(10, 17 + b, 10, 17, v)
        k.R(6, 18, 15, 19, v); k.R(8 + k.s, 20, 9 + k.s, 22, v); k.R(11 + k.s, 20, 11 + k.s, 21, v); k.R(4, 17 + k.s, 5, 17 + k.s, DO_); k.R(16, 17 - k.s, 17, 17 - k.s, DO_)
    elif k.d == "side": k.R(7, 18, 14, 19, v); k.R(6 - (k.f % 2), 20, 7, 22, v); k.R(9 + k.s * 2, 17 + b, 11 + k.s * 2, 17 + b, DO_); k.L(v, (13, 12 + b), (14, 15 + b))
    else: k.R(6, 18, 15, 19, v); k.R(10 + k.s, 20, 11 + k.s, 22, v); roi(k, (3, 22 + b), (19, -2 + b))
def bach_dau(k):
    b = k.b; k.toc_nen(); x = 6 if k.d == "side" else 8
    if k.d == "down": k.R(8, 5 + b, 9, 5 + b, k.toc); k.P(k.toc, (7, 5 + b), (14, 5 + b), (6, 6 + b), (15, 6 + b))
    k.el(k.toc, x, -4 + b, x + 5, 1 + b); k.R(x + 1, -3 + b, x + 2, -3 + b, lite(k.toc, .4)); k.R(x, 1 + b, x + 5, 1 + b, DO_)
    t = -1 if k.d != "up" else 1
    for i in range(6): e = round(k.s * i * .4); k.R(x + (5 if k.d == "down" else 0) + e - (i if k.d == "side" else 0) // 1 + (i // 2 if k.d == "down" else 0), 1 + b + i, x + (6 if k.d == "down" else 1) + e - (i if k.d == "side" else 0) + (i // 2 if k.d == "down" else 0), 1 + b + i, dark(DO_, .1 * (i % 2)))
    if k.d == "side": k.R(9, 4 + b, 9, 8 + b, k.toc)

def rang_tren(k):
    b, v = k.b, k.vien
    if k.d == "down":
        k.R(9, 14 + b, 12, 22, dark(k.ao, .35)); k.R(9, 14 + b, 9, 22, v); k.R(12, 14 + b, 12, 22, v)
        for y in (16, 19, 21): k.P(VANG, (10, y), (11, y))
        for x, y in ((7, 12), (8, 13), (9, 14), (12, 14), (13, 13), (14, 12)): k.P(TRANG, (x, y + b))
        k.R(10, 14 + b, 11, 15 + b, C("#5ac8c0")); k.R(4, 16 + k.s, 5, 17 + k.s, v); k.R(16, 16 - k.s, 17, 17 - k.s, v)
    elif k.d == "side": k.R(13, 13 + b, 14, 22, v); k.R(9 + k.s * 2, 17 + b, 11 + k.s * 2, 17 + b, v); k.P(TRANG, (10, 12 + b), (12, 13 + b), (14, 13 + b)); k.R(7, 20, 8, 21, VANG)
    else:
        k.R(9, 13 + b, 12, 21, dark(k.ao, .3)); [k.P(VANG, (10, y), (11, y + 1)) for y in (14, 17, 20)]; k.R(6, 12 + b, 15, 12 + b, v)
def rang_dau(k):
    b = k.b
    lg = [("#ded6c4", "#2c2838"), ("#f4eedc", "#2c2838"), ("#ffffff", "#c8413c"), ("#f4eedc", "#2c2838"), ("#ded6c4", "#2c2838")]      # mu long chim nhu nguoi tren trong dong
    xs = [(6, 1), (8, 4), (10, 7), (13, 10), (15, 13)] if k.d == "side" else [(6, 2), (8, 5), (11, 10), (13, 16), (15, 20)]
    for i in (0, 4, 1, 3, 2):
        (x, tx), (c, m) = xs[i], lg[i]; tx += k.s * (1 if i % 2 == 0 else 0); y = -4 + b + (2 if i in (0, 4) else 0)
        k.poly(C(c), (x - 1, 3 + b), (tx - 1, y + 1), (tx, y), (tx + 1, y + 1), (x + 1, 3 + b)); k.L(C(m), (tx, y), (tx, y + 1)); k.P(C(m), (tx - 1, y + 1), (tx + 1, y + 1)); k.L(dark(C(c), .22), (x, 2 + b), (tx, y + 3))
    k.toc_nen(); k.R(5, 3 + b, 16, 5 + b, C("#b8803a")); k.R(5, 5 + b, 16, 5 + b, dark(C("#b8803a")))
    for x in range(5, 17, 3): k.P(C("#ffe08a"), (x, 4 + b), (x + 1, 4 + b))
    if k.d == "down": k.R(4, 6 + b, 4, 9 + b, TRANG); k.R(17, 6 + b, 17, 9 + b, TRANG); k.P(k.vien, (4, 10 + b), (17, 10 + b))
    if k.d == "side": k.R(8, 6 + b, 8, 9 + b, TRANG); k.P(k.vien, (8, 10 + b))
    if k.d == "up": k.R(7 + k.s, 6 + b, 8 + k.s, 11 + b, TRANG); k.R(13 + k.s, 6 + b, 14 + k.s, 11 + b, TRANG); k.R(7 + k.s, 11 + b, 8 + k.s, 12 + b, k.vien); k.R(13 + k.s, 11 + b, 14 + k.s, 12 + b, k.vien)

def lua_sau(k):
    if k.d == "side": k.R(3, 13 + k.b, 7, 18 + k.b, C("#f2c14e")); k.R(3, 15 + k.b, 7, 15 + k.b, DO_); k.R(3, 13 + k.b, 7, 13 + k.b, lite(C("#f2c14e"), .5)); k.R(4, 17 + k.b, 6, 17 + k.b, C("#2c8a80"))
def lua_tren(k):
    b = k.b; x0, x1 = (8, 13) if k.d == "side" else (7, 14)
    k.R(x0, 17, x1, 20, C("#c8342e")); k.R(x0, 17, x1, 17, VANG); k.R(x0, 20, x1, 20, C("#e8dcc0"))
    for x in range(x0, x1 + 1, 2): k.P(VANG, (x, 18)); k.P(C("#3fa08a"), (x + (x < x1), 19))
    if k.d == "down": k.R(9, 12 + b, 12, 16, TRANG); k.R(12, 13 + b, 12, 16, dark(TRANG, .15)); k.P(k.da, (10, 12 + b), (11, 12 + b))
    if k.d == "up":
        k.R(5, 13 + b, 16, 17 + b, C("#f2c14e")); k.R(5, 13 + b, 16, 13 + b, lite(C("#f2c14e"), .5)); k.R(8, 13 + b, 9, 17 + b, DO_); k.R(12, 13 + b, 13, 17 + b, C("#2c8a80")); k.R(5, 17 + b, 16, 17 + b, dark(C("#f2c14e")))
def lua_dau(k):
    b = k.b; k.toc_nen(); t = TRANG
    if k.d == "down": k.R(7, 5 + b, 8, 5 + b, k.toc); k.R(13, 5 + b, 14, 5 + b, k.toc); k.R(4, 9 + b, 5, 13 + b, k.toc); k.R(16, 9 + b, 17, 13 + b, k.toc)
    if k.d == "up": k.duoi_toc(8, 11 + b, 7, 5)
    if k.d == "side": k.duoi_toc(5, 9 + b, 8, 3)
    k.R(6, 0 + b, 15, 1 + b, t); k.R(5, 1 + b, 16, 3 + b, t); k.R(5, 3 + b, 16, 3 + b, C("#d0506a")); k.R(14, 1 + b, 16, 2 + b, dark(t, .15))
    if k.d == "side": [k.R(3 - i // 2 + min(k.s, 0) * (i > 2), 3 + b + i, 6 - i // 2, 3 + b + i, t if i < 5 else C("#d0506a")) for i in range(6)]
    if k.d == "up": [k.R(8 + round(k.s * i * .3), 3 + b + i, 13 + round(k.s * i * .3), 3 + b + i, t if i < 7 else C("#d0506a")) for i in range(8)]
    if k.d == "down": k.P(VANG, (5, 11 + b), (16, 11 + b))

def la(k, x, y): k.R(x, y, x + 1, y + 1, C("#8fd45a")); k.P(C("#3f8a3c"), (x + 1, y + 1)); k.P(C("#c8f090"), (x, y))
def thao_sau(k):
    b, g_ = k.b, C("#c89a58")
    if k.d == "down": [la(k, x, y + b) for x, y in ((2, 9), (4, 11), (17, 9), (18, 11))]; k.R(3, 12 + b, 18, 15 + b, g_)
    if k.d == "side":
        k.R(2, 11 + b, 7, 18 + b, g_); k.R(2, 11 + b, 7, 11 + b, C("#ecc888")); k.R(2, 14 + b, 7, 14 + b, NAU); k.R(2, 17 + b, 7, 17 + b, NAU); [la(k, x + (k.s > 0) * (i % 2), y + b) for i, (x, y) in enumerate(((1, 9), (3, 7), (5, 9)))]; k.P(C("#f06a8a"), (4, 6 + b))
def thao_tren(k):
    b, g_ = k.b, C("#c89a58")
    if k.d == "down": k.R(8, 12 + b, 8, 17, NAU); k.R(13, 12 + b, 13, 17, NAU); k.R(10, 12 + b, 11, 17, k.vien); k.P(k.da, (10, 12 + b), (11, 12 + b)); k.R(6, 19, 8, 21, C("#e8d8a8")); k.R(6, 19, 8, 19, C("#b0503c"))
    if k.d == "up":
        k.R(5, 12 + b, 16, 20 + b, g_); k.R(5, 12 + b, 16, 12 + b, C("#ecc888"))
        for y in (15, 18): k.R(5, y + b, 16, y + b, NAU)
        for x in (7, 10, 13): k.R(x, 13 + b, x, 20 + b, dark(g_, .2))
def thao_dau(k):
    b = k.b; k.toc_nen()
    if k.d == "down":
        k.R(7, 5 + b, 8, 5 + b, k.toc); k.R(13, 5 + b, 14, 5 + b, k.toc); k.P(k.toc, (7, 6 + b), (14, 6 + b))
        for x, m in ((5, 1), (15, 1)):          # hai bim truoc vai
            for i in range(7): e = round(k.s * i * .2); k.R(x + e - (x < 9), 10 + b + i, x + e + (x > 9) , 10 + b + i, k.toc if i % 2 else lite(k.toc, .22))
            k.R(x + round(k.s * 1.4) - (x < 9), 16 + b, x + round(k.s * 1.4) + (x > 9), 16 + b, DO_)
    if k.d == "side":
        for i in range(8): e = -round(i * .2) - (k.f % 2) * (i > 4); k.R(7 + e, 10 + b + i, 8 + e, 10 + b + i, k.toc if i % 2 else lite(k.toc, .22))
        k.R(5 - k.f % 2, 17 + b, 7 - k.f % 2, 17 + b, DO_)
    if k.d == "up": [la(k, x + (k.s > 0), y + b) for x, y in ((6, 10), (9, 9), (12, 10), (14, 9))]; k.P(C("#f06a8a"), (8, 9 + b), (11, 8 + b))
    k.R(5, 3 + b, 16, 3 + b, k.vien) if k.d != "up" else k.R(5, 4 + b, 16, 4 + b, k.vien)
    x = 15 if k.d == "down" else 7; la(k, x, 0 + b); la(k, x + 2, 1 + b); la(k, x - 1, 2 + b)

def thuc_sau(k):
    b, c = k.b, C("#a02438")
    if k.d == "down":
        for i in range(10): k.R(3 - i // 4 + min(k.s, 0), 13 + b + i, 18 + i // 4 + max(k.s, 0), 13 + b + i, dark(c, .2))
    if k.d == "side":
        for i in range(11): k.R(6 - i // 2 - (i // 4 if k.f % 2 else 0), 12 + b + i, 9, 12 + b + i, c if i < 10 else VANG)
def thuc_tren(k):
    b, v = k.b, k.vien
    if k.d == "down":
        k.R(7, 13 + b, 14, 17, v); k.R(7, 13 + b, 9, 13 + b, lite(v, .6)); k.R(13, 13 + b, 14, 17, dark(v, .3)); k.R(7, 15 + b, 14, 15 + b, dark(v, .35)); k.R(10, 14 + b, 11, 16 + b, DO_)
        k.R(7, 19, 14, 20, dark(v, .15)); [k.P(dark(v, .5), (x, 20)) for x in range(7, 15, 2)]
        for x in (3, 16): k.R(x, 12 + b, x + 2, 14 + b, v); k.R(x, 14 + b, x + 2, 14 + b, dark(v, .35)); k.P(lite(v, .6), (x, 12 + b))
    elif k.d == "side": k.R(9, 13 + b, 13, 17, v); k.R(9, 15 + b, 13, 15 + b, dark(v, .35)); k.R(8, 12 + b, 11, 14 + b, lite(v, .3)); k.R(8, 14 + b, 11, 14 + b, dark(v, .35)); k.R(8, 19, 13, 20, dark(v, .15))
    else:
        for i in range(12): k.R(5 - i // 4 + min(k.s, 0) * (i > 5), 12 + b + i, 16 + i // 4 + max(k.s, 0) * (i > 5), 12 + b + i, C("#a02438") if i < 11 else VANG)
        for x in (7, 11, 15): k.L(C("#7a1a30"), (x, 14 + b), (x + (x - 11) // 3 + k.s, 21 + b))
        k.R(4, 12 + b, 17, 13 + b, v)
def thuc_dau(k):
    b, v = k.b, k.vien; k.toc_nen()
    for i, x in enumerate((8, 10, 12) if k.d != "side" else (6, 8, 10)):      # ba long cong
        t = x + (i - 1) * 2 + k.s * (i != 1) - (2 if k.d == "side" else 0); y = -4 + (i != 1) + b
        k.L(C("#2f9a74"), (x + 1, 2 + b), (t + 1, y), w=2); k.R(t, y, t + 1, y + 1, C("#3fc8b0")); k.P(C("#28449a"), (t + 1, y + 1))
    k.R(5, 2 + b, 16, 4 + b, v); k.R(5, 4 + b, 16, 4 + b, dark(v, .35)); k.R(6, 2 + b, 9, 2 + b, lite(v, .6))
    if k.d == "down": k.R(10, 1 + b, 11, 4 + b, DO_); k.R(4, 10 + b, 5, 14 + b + k.s, k.toc); k.R(16, 10 + b, 17, 14 + b - k.s, k.toc); k.P(v, (5, 10 + b), (16, 10 + b))
    if k.d == "side": k.R(14, 2 + b, 15, 4 + b, DO_); k.duoi_toc(3, 5 + b, 11, 3); k.R(3, 5 + b, 6, 6 + b, v)
    if k.d == "up": k.duoi_toc(9, 6 + b, 12, 4); k.R(9, 6 + b, 13, 7 + b, v)

HS = C("#f58ab0")
def hoa_sen(k, x, y): k.R(x, y + 1, x + 4, y + 3, HS); k.P(C("#fff0f4"), (x + 2, y), (x + 1, y + 1), (x + 2, y + 1), (x + 3, y + 1)); k.P(dark(HS, .2), (x, y + 3), (x + 4, y + 3)); k.P(VANG, (x + 2, y + 2)); k.P(HS, (x, y), (x + 4, y))
def cheo(k, a, b, dx=1): k.L(C("#b07a42"), a, b, w=2); x, y = b; k.poly(C("#d09a58"), (x - 1, y + 7), (x - 2, y), (x, y - 2), (x + 3, y), (x + 2, y + 7)); k.L(C("#f0c890"), (x - 1, y), (x - 1, y + 5))
def sen_sau(k):
    if k.d == "down": cheo(k, (5, 22 + k.b), (18, 1 + k.b))
    if k.d == "side": cheo(k, (6, 22 + k.b), (3, 0 + k.b))
def sen_tren(k):
    b = k.b
    if k.d == "down": k.R(10, 12 + b, 11, 13 + b, k.da); k.L(TRANG, (8, 12 + b), (11, 16 + b)); k.L(TRANG, (13, 12 + b), (10, 16 + b)); k.R(7, 18, 14, 19, HS); k.R(12 + k.s, 20, 13 + k.s, 22, HS); k.R(7, 20, 14, 20, k.ao); k.R(7, 21, 9, 21, dark(k.ao, .1)); k.R(12 + k.s, 20, 13 + k.s, 22, HS)
    elif k.d == "side": k.R(8, 18, 13, 19, HS); k.R(8, 20, 13, 21, k.ao); k.R(7 - k.f % 2, 20, 8, 22, HS)
    else: k.R(7, 18, 14, 19, HS); k.R(7, 20, 14, 21, dark(k.ao, .1)); k.R(9 + k.s, 20, 10 + k.s, 22, HS); cheo(k, (5, 22 + b), (17, 2 + b))
def sen_dau(k):
    b = k.b; k.toc_nen()
    if k.d == "down": k.poly(k.toc, (5, 3 + b), (12, 3 + b), (6, 7 + b)); k.R(13, 5 + b, 14, 5 + b, k.toc); k.duoi_toc(4, 9 + b, 9, 2); hoa_sen(k, 13, 0 + b)
    if k.d == "side": k.duoi_toc(3, 6 + b, 14, 4); hoa_sen(k, 6, 1 + b)
    if k.d == "up": k.duoi_toc(8, 10 + b, 12, 5); k.R(8, 11 + b, 13, 11 + b, TRANG); hoa_sen(k, 4, 1 + b)

def yen_tren(k):
    b, v = k.b, k.vien
    if k.d == "down":
        k.R(10, 12 + b, 11, 12 + b, TRANG); k.L(v, (11, 13 + b), (14, 17)); k.R(7, 17, 14, 18, v); k.R(9 + k.s, 19, 10 + k.s, 23, v); k.R(12 - k.s, 19, 12 - k.s, 22, C("#f08a9c")); k.R(4 + 1, 17 + k.s, 6, 17 + k.s, v); k.R(15, 17 - k.s, 16, 17 - k.s, v)
        for x, y in ((8, 15), (13, 14), (7, 21), (14, 21)): k.P(lite(k.ao, .5), (x, y))
    elif k.d == "side": k.R(8, 17, 13, 18, v); k.R(7 - k.f % 2, 19, 8, 22, v); k.P(lite(k.ao, .5), (11, 21), (12, 15))
    else: k.R(7, 17, 14, 18, v); k.R(9 + k.s, 18, 12 + k.s, 19, v); k.R(9 + k.s, 20, 9 + k.s, 23, v); k.R(12 + k.s, 20, 12 + k.s, 22, v); [k.P(lite(k.ao, .5), p) for p in ((8, 14), (13, 15), (7, 21), (14, 21))]
def yen_dau(k):
    b, n, kh = k.b, C("#f0d890"), C("#5c2a6e"); k.toc_nen()
    if k.d == "down": k.R(7, 5 + b, 8, 5 + b, k.toc); k.R(13, 5 + b, 14, 5 + b, k.toc)
    k.R(5, 2 + b, 16, 4 + b, kh); [k.P(lite(kh, .3), (x, 3 + b)) for x in range(5, 17, 2)]
    if k.d == "up": k.el(k.toc, 8, 8 + b, 13, 13 + b); k.R(8, 10 + b, 13, 10 + b, VANG)
    k.el(dark(n, .4), -1, -2 + b, 22, 3 + b); k.el(n, -1, -3 + b, 22, 1 + b); k.el(lite(n, .5), 2, -3 + b, 14, -1 + b); k.el(dark(n, .15), 7, -3 + b, 14, 0 + b); k.R(9, -2 + b, 12, -2 + b, n)
    for x in ((1, 20) if k.d != "side" else (2, 18)):
        e = k.s; k.R(x, 2 + b, x, 5 + b, C("#c8413c")); k.R(x + (e if x < 9 else e) * 1, 6 + b, x + e, 9 + b, C("#c8413c")); k.R(x - 1 + e, 8 + b, x + 1 + e, 11 + b, C("#e8546a")); k.R(x - 1 + e, 11 + b, x + 1 + e, 11 + b, VANG)

def bo(ten):
    k = NV[ten]; g = globals(); fr = []
    for d in ("down", "side", "up"):
        for f in range(4):
            s = Khung(d, f, k)
            if ten + "_sau" in g: g[ten + "_sau"](s)
            s.chan(); s.than()
            if d == "up": s.tay(ten != "can"); g[ten + "_tren"](s)
            else: g[ten + "_tren"](s); s.tay(ten != "can")
            if d == "down" and ten in ("bach", "rang", "yen", "thuc"): g[ten + "_tren"](s)      # bao co tay, giap vai de len tay
            s.dau(); g[ten + "_dau"](s); fr.append(outline(s.im))
    o = Image.new("RGBA", (W * 4, H * 3))
    for i, f in enumerate(fr): o.paste(f, (i % 4 * W, i // 4 * H))
    return o

# ---------------- chan dung 64x80 cho man chon ----------------
NEN = {"khoi": "#3a5a7a", "can": "#7a4030", "vinh": "#2c6a70", "bach": "#7a3434", "rang": "#4a3a70", "lua": "#8a4a5c", "thao": "#3f6a3c", "thuc": "#7a2c34", "sen": "#3c6a88", "yen": "#5c3a74"}
KHOI = dict(da="#e8b98a", toc="#2a2030", ao="#33478a", quan="#24305c", vien="#d9a441")

class Tranh:
    def __init__(s, ten):
        s.t = ten; s.k = k = KHOI if ten == "khoi" else NV[ten]; s.nu = k.get("nu")
        s.da, s.toc, s.ao, s.vien = [C(k[x]) for x in ("da", "toc", "ao", "vien")]
        s.im = Image.new("RGBA", (64, 80)); s.g = ImageDraw.Draw(s.im); s.lop = []
    def R(s, x0, y0, x1, y1, c): s.g.rectangle([x0, y0, x1, y1], fill=c)
    def p(s, c, *ps): s.g.polygon(ps, fill=c)
    def l(s, c, *ps, w=1): s.g.line(ps, fill=c, width=w, joint="curve")
    def e(s, c, x0, y0, x1, y1): s.g.ellipse([x0, y0, x1, y1], fill=c)
    def moi(s):                      # lop moi, de to vien rieng tung mang
        s.lop.append(s.im); s.im = Image.new("RGBA", (64, 80)); s.g = ImageDraw.Draw(s.im)
    def dan(s, vien=True):
        o = s.lop.pop(); m = outline(s.im, INK if vien is True else vien); o.alpha_composite(m); s.im = o; s.g = ImageDraw.Draw(o)

def nen(ten):
    c = C(NEN[ten]); y, x = np.mgrid[0:80, 0:64]; a = np.zeros((80, 64, 4), np.uint8); a[..., 3] = 255
    r = np.hypot(x - 32, y - 34); t = np.arctan2(y - 34, x - 32)
    k = np.clip(r / 52, 0, 1); tia = ((t * 14 / math.pi) % 2 < 1) & (r > 25)      # tia mat trong dong
    for i in range(3): a[..., i] = np.clip(lite(c, .34)[i] * (1 - k) + dark(c, .5)[i] * k + tia * 9, 0, 255)
    for q in (27, 29, 41): a[(abs(r - q) < .6), :3] = lite(c, .3)[:3]
    return Image.fromarray(a)

def la_to(s, x, y, ng):              # la thuoc: bung tron, dau nhon, gan giua sang
    s.p(C("#6ab84a"), (x - ng, y + 8), (x - 5 - ng // 2, y + 2), (x - 3, y - 3), (x + ng, y - 7), (x + 4, y - 1), (x + 3, y + 4)); s.p(C("#4c9438"), (x - ng, y + 8), (x + ng, y - 7), (x + 4, y - 1), (x + 3, y + 4)); s.l(C("#c8f090"), (x - ng, y + 6), (x + ng, y - 4))

def mat(ten):
    s = Tranh(ten); s.im = nen(ten); s.g = ImageDraw.Draw(s.im); k, da, toc, ao, v, nu = s.k, s.da, s.toc, s.ao, s.vien, s.nu
    bong, sang = dark(da, .24), lite(da, .3); h2, h3 = lite(toc, .22), dark(toc, .45)
    R, p, l, e = s.R, s.p, s.l, s.e
    def L(fn, vien=True):
        nonlocal R, p, l, e
        s.moi(); fn(); s.dan(vien)
    # --- sau lung ---
    def sau():
        if ten == "khoi": s.p(C("#b98a4a"), (6, 52), (58, 52), (62, 80), (2, 80)); [s.R(4, y, 60, y + 1, C("#8a6232")) for y in (57, 65, 73)]; s.R(6, 51, 58, 53, C("#e8c080"))
        if ten == "can": s.l(NAU, (54, 80), (54, 30), w=4); s.R(44, 18, 62, 31, C("#8a92a4")); s.R(44, 18, 62, 20, C("#d4dce8")); s.R(58, 21, 62, 31, C("#5c6478"))
        if ten == "bach": s.l(C("#a87840"), (6, 80), (60, 4), w=4); s.l(C("#d8a868"), (6, 78), (59, 3)); s.l(DO_, (52, 16), (55, 11), w=5)
        if ten == "rang":
            for i, (x, y) in enumerate(((6, 14), (15, 5), (25, 1), (39, 1), (49, 5), (58, 14))):
                bx = 20 + i * 5; m = TRANG if i in (2, 3) else C("#e4dcc8"); n = (x + bx) / 2; s.p(m, (bx - 3, 26), (n - 5, (y + 26) / 2 - 3), (x, y), (n + 5, (y + 26) / 2 - 1), (bx + 3, 26)); s.p(C("#2c2838"), (x - 3, y + 7), (x, y), (x + 3, y + 7)); s.l(C("#a89c88"), (bx, 26), (x, y + 6))
        if ten == "lua": s.p(toc, (14, 24), (50, 24), (53, 66), (11, 66)); s.R(2, 64, 12, 80, C("#f2c14e")); s.R(2, 69, 12, 71, DO_); s.R(2, 74, 12, 75, C("#2c8a80"))
        if ten == "thao":
            s.p(C("#c89a58"), (6, 54), (58, 54), (60, 80), (4, 80)); s.R(6, 53, 58, 55, C("#ecc888"))
            for x, y in ((5, 46), (11, 41), (16, 47), (49, 46), (54, 40), (59, 47)): la_to(s, x, y, 0)
            s.e(C("#f06a8a"), 8, 44, 13, 49); s.R(10, 46, 11, 47, VANG)
        if ten == "thuc":
            s.p(C("#a02438"), (8, 50), (56, 50), (64, 80), (0, 80)); s.p(toc, (12, 20), (6, 44), (10, 66), (20, 60), (18, 28)); s.p(toc, (50, 20), (56, 40), (53, 58), (45, 56))
            for x, y, b in ((16, 5, 26), (24, 1, 29), (32, 0, 32), (40, 1, 35), (48, 5, 38)): s.l(C("#2f9a74"), (b, 22), (x, y + 5), w=5); s.e(C("#3fc8b0"), x - 4, y, x + 4, y + 10); s.e(C("#28449a"), x - 2, y + 3, x + 2, y + 8); s.R(x - 1, y + 4, x, y + 5, VANG)
        if ten == "sen": s.l(C("#b07a42"), (6, 80), (50, 20), w=4); s.p(C("#d09a58"), (44, 24), (52, 4), (59, 1), (62, 6), (60, 15), (50, 29)); s.l(C("#f0c890"), (48, 20), (56, 5)); s.p(toc, (13, 24), (8, 50), (4, 74), (14, 80), (22, 70), (22, 30))
    L(sau)
    # --- co, vai, ao ---
    def than():
        r = {"can": 3, "thuc": 1}.get(ten, 0) - (4 if nu else 0); c = ao
        s.p(c, (32, 52), (22, 57), (8 - r, 62), (4 - r, 80), (60 + r, 80), (56 + r, 62), (42, 57))
        s.p(dark(c, .22), (44, 58), (56 + r, 62), (60 + r, 80), (48, 80)); s.l(lite(c, .3), (22, 58), (9 - r, 63), (6 - r, 72), w=2); s.l(dark(c, .3), (15, 70), (14, 80)); s.l(dark(c, .4), (49, 70), (50, 80))
    L(than)
    s.R(26, 46, 38, 58, INK); s.R(27, 46, 37, 57, da); s.p(bong, (27, 50), (37, 47), (37, 55), (30, 56)); s.p(da, (26, 56), (38, 56), (32, 64)); s.l(bong, (27, 58), (31, 61)); s.l(bong, (37, 58), (33, 61))
    def ao2():
        if ten == "khoi": s.p(v, (25, 55), (32, 66), (39, 55), (42, 57), (35, 80), (29, 80), (22, 57)); s.p(da, (27, 56), (37, 56), (32, 64)); s.R(13, 60, 17, 80, C("#8a6232")); s.R(47, 60, 51, 80, C("#8a6232"))
        if ten == "can": s.p(C("#7a4e30"), (18, 68), (46, 68), (48, 80), (16, 80)); s.R(18, 68, 46, 69, C("#a8784c")); s.l(C("#7a4e30"), (20, 68), (24, 56), w=3); s.l(C("#7a4e30"), (44, 68), (40, 56), w=3); s.R(20, 71, 22, 73, VANG); s.R(42, 71, 44, 73, VANG)
        if ten == "vinh": s.p(C("#cfc49c"), (8, 60), (18, 57), (54, 80), (34, 80))
        if ten == "bach": s.p(v, (22, 56), (26, 55), (36, 72), (34, 80), (30, 80), (31, 73)); s.p(v, (42, 56), (38, 55), (28, 70), (33, 76))
        if ten == "rang":
            s.p(dark(ao, .4), (26, 62), (38, 62), (39, 80), (25, 80)); s.l(v, (22, 57), (27, 64), (26, 80), w=2); s.l(v, (42, 57), (37, 64), (38, 80), w=2)
            for i in range(9): a = math.pi * (.08 + .84 * i / 8); s.e(TRANG if i % 2 else C("#e88a3a"), 30 + 15 * math.cos(a), 55 + 14 * math.sin(a), 34 + 15 * math.cos(a), 59 + 14 * math.sin(a))
            s.e(VANG, 28, 70, 36, 78); s.e(dark(VANG, .4), 31, 73, 33, 75)
        if ten == "lua": s.p(TRANG, (25, 57), (39, 57), (41, 80), (23, 80)); s.l(VANG, (25, 57), (32, 62), (39, 57), w=2); s.e(C("#dfe6f0"), 29, 62, 35, 68); s.e(C("#8f98b0"), 31, 64, 33, 66)
        if ten == "thao": s.p(v, (24, 56), (40, 56), (38, 80), (26, 80)); s.p(da, (27, 55), (37, 55), (32, 61)); s.l(ao, (32, 64), (32, 80)); s.R(12, 63, 15, 80, NAU); s.R(48, 63, 51, 80, NAU)
        if ten == "thuc":
            s.p(v, (18, 62), (46, 62), (48, 80), (16, 80)); s.p(dark(v, .3), (38, 62), (46, 62), (48, 80), (40, 80)); s.l(lite(v, .6), (18, 62), (38, 62), w=2)
            [s.l(dark(v, .5), (17, y), (47, y)) for y in (68, 74)]; s.p(DO_, (32, 63), (36, 68), (32, 73), (28, 68))
            for x in (3, 47): s.e(v, x, 57, x + 14, 70); s.e(dark(v, .35), x + 2, 63, x + 12, 70); s.l(lite(v, .7), (x + 3, 60), (x + 8, 58), w=2)
        if ten == "sen": s.l(TRANG, (24, 56), (36, 72), (37, 80), w=3); s.l(TRANG, (40, 56), (28, 72), w=3)
        if ten == "yen": s.R(26, 54, 38, 57, TRANG); s.l(v, (32, 58), (40, 66), (43, 80), w=2); s.e(v, 38, 63, 41, 66); [(s.e(lite(ao, .5), x, y, x + 4, y + 4), s.R(x + 2, y + 2, x + 2, y + 2, ao)) for x, y in ((14, 66), (22, 73), (49, 68), (30, 70))]
    L(ao2)
    if ten == "vinh": [s.l(C("#8f8866"), (10 + i * 5, 60 + i * 3), (4 + i * 5 + 8, 66 + i * 3 + 2)) for i in range(8)]; [s.l(C("#8f8866"), (10 + j * 4, 60 + j), (34 + j * 5, 80)) for j in (1, 2)]
    # --- toc sau tai va mat ---
    def dau():
        x0, x1, cam = (19, 45, 51) if nu else (18, 46, 52)
        s.e(da, x0 - 3, 32, x0 + 3, 41); s.e(bong, x1 - 3, 32, x1 + 3, 41)
        s.p(da, (x0, 20), (x1, 20), (x1, 38), (x1 - 3, 45), (36, cam), (28, cam), (x0 + 3, 45), (x0, 38))
        s.p(bong, (x1 - 3, 22), (x1, 22), (x1, 38), (x1 - 3, 45), (36, cam), (30, cam), (38, 47), (x1 - 4, 40))
        if ten == "can": s.p(mix(da, toc, .42), (18, 38), (22, 43), (28, 44), (36, 44), (42, 43), (46, 38), (45, 45), (37, 53), (27, 53), (19, 45))
    L(dau, dark(da, .62))
    hong = mix(da, (236, 96, 86), .34); s.e(hong, 20, 38, 25, 41); s.e(hong, 39, 38, 44, 41)
    # mat, long may, mui, mieng
    mm = {"khoi": "#5a3a24", "can": "#4a3020", "vinh": "#2c5a60", "bach": "#3a2a2a", "rang": "#5a3a70", "lua": "#6a3a3a", "thao": "#3f6a34", "thuc": "#7a4a1c", "sen": "#2f5a88", "yen": "#5c3a74"}[ten]
    for x in (22, 35):
        s.R(x, 33, x + 7, 37, TRANG); s.R(x + 2, 32, x + 5, 37, C(mm)); s.R(x + 3, 33, x + 4, 36, INK); s.R(x + 2, 33, x + 3, 34, (255, 255, 255, 255)); s.R(x, 32, x + 7, 32, INK); s.R(x + 2, 38, x + 5, 38, dark(da, .4))
        s.R(x + (7 if x > 30 else 0), 33, x + (7 if x > 30 else 0), 34, INK)
        if nu: s.R(x + (8 if x > 30 else -1), 31, x + (8 if x > 30 else -1), 32, INK); s.R(x, 31, x + 7, 31, INK); s.l(toc, (x + 1, 28), (x + 6, 28)) ; s.R(x + (7 if x > 30 else 0), 29, x + (7 if x > 30 else 0), 29, toc)
        else: q = 1 if ten in ("bach", "can", "rang") else 0; s.l(toc, (x, 28 + (0 if x < 30 else q)), (x + 7, 28 + (q if x < 30 else 0)), w=2)
    s.R(32, 39, 33, 41, bong); s.R(31, 42, 33, 42, dark(da, .4)); s.R(30, 38, 30, 40, sang)
    if nu: s.R(29, 46, 35, 46, C("#a83440")); s.R(30, 47, 34, 47, C("#e06a70")); s.R(30, 45, 34, 45, C("#c8485a"))
    else: s.R(28, 46, 36, 46, dark(C("#a8503c"), .2)); s.R(30, 48, 34, 48, bong); s.P = None
    if ten in ("khoi", "vinh", "sen", "thao"): s.R(27 if not nu else 28, 45, 27 if not nu else 28, 45, dark(da, .5)); s.R(37 if not nu else 36, 45, 37 if not nu else 36, 45, dark(da, .5))
    if ten == "rang": [s.R(x, 41, x + 4, 41, C("#e88a3a")) for x in (20, 39)]; [s.R(x, 43, x + 3, 43, TRANG) for x in (21, 40)]
    if ten == "bach": s.l(dark(da, .45), (41, 38), (44, 43))
    # --- toc truoc va mu ---
    def truoc():
        if nu:
            s.p(toc, (32, 13), (20, 16), (14, 26), (14, 44), (19, 46), (20, 32), (25, 27), (32, 21)); s.p(toc, (32, 13), (44, 16), (50, 26), (50, 44), (45, 46), (44, 32), (39, 27), (32, 21))
            s.p(toc, (17, 24), (32, 14), (47, 24), (43, 27), (32, 21), (21, 27)); s.l(h2, (18, 24), (25, 17), (31, 15), w=2); s.l(h2, (16, 32), (16, 42)); s.l(h2, (39, 17), (46, 25))
        else:
            s.p(toc, (17, 36), (15, 24), (19, 15), (28, 11), (38, 11), (46, 16), (49, 25), (47, 36), (45, 35), (44, 27), (39, 25), (36, 28), (32, 24), (27, 28), (24, 25), (20, 28), (19, 35))
            s.l(h2, (20, 20), (25, 15), (32, 13), w=2); s.l(h3, (36, 16), (43, 21))
    if ten != "vinh": L(truoc)
    else: L(lambda: (s.R(17, 24, 20, 38, toc), s.R(44, 24, 47, 38, toc)))
    def mu():
        if ten == "khoi": c = C("#c8413c"); s.p(c, (15, 22), (32, 18), (49, 22), (49, 27), (32, 23), (15, 27)); s.l(lite(c), (16, 22), (32, 19), (44, 21)); s.p(c, (47, 24), (58, 27), (62, 38), (56, 34), (50, 28)); s.p(dark(c), (48, 26), (54, 38), (52, 44), (48, 32))
        if ten == "can":
            c = C("#a9b0be"); s.p(c, (14, 26), (15, 14), (24, 8), (40, 8), (49, 14), (50, 26), (40, 22), (24, 22)); s.l(lite(c, .5), (18, 15), (26, 10), (36, 10), w=2)
            [s.l(dark(c, .3), a, b) for a, b in (((15, 23), (40, 12)), ((22, 22), (46, 13)), ((36, 21), (49, 19)))]; s.p(dark(c, .15), (12, 18), (5, 14), (3, 22), (8, 24), (4, 34), (10, 32), (15, 24))
        if ten == "vinh":
            n = C("#e8cc84"); s.p(n, (-3, 27), (28, 1), (36, 1), (67, 27), (32, 31)); s.p(dark(n, .2), (36, 1), (67, 27), (46, 30)); s.l(lite(n, .5), (4, 23), (28, 3), w=2); s.l(dark(n, .4), (0, 27), (32, 31), (64, 27), w=2)
            for y, w in ((8, 9), (14, 17), (20, 24)): s.l(dark(n, .16), (32 - w, y), (32, y + 2), (32 + w, y))
        if ten == "bach": s.e(toc, 23, -3, 41, 14); s.l(h2, (26, 4), (30, 0), (35, 0), w=2); s.R(24, 11, 40, 14, DO_); s.R(24, 11, 40, 11, lite(DO_)); s.p(DO_, (40, 12), (52, 16), (55, 28), (49, 22), (40, 16)); s.p(dark(DO_), (24, 12), (13, 18), (8, 30), (15, 24), (24, 16))
        if ten == "rang":
            c = C("#b8803a"); s.p(c, (15, 18), (32, 14), (49, 18), (49, 27), (32, 23), (15, 27)); s.l(lite(c, .5), (15, 18), (32, 14), (49, 18)); s.l(dark(c, .4), (15, 26), (32, 22), (49, 26))
            [s.e(C("#ffe08a"), 32 + i * 7 - 2, 17 + abs(i) * 1.2, 32 + i * 7 + 2, 21 + abs(i) * 1.2) for i in (-2, -1, 0, 1, 2)]
            for x in (13, 51): s.R(x - 1, 28, x + 1, 42, TRANG); s.R(x - 1, 40, x + 1, 44, v)
        if ten == "lua":
            t = TRANG; s.p(t, (12, 30), (12, 16), (20, 8), (44, 8), (52, 16), (52, 30), (44, 20), (20, 20)); s.p(dark(t, .16), (42, 8), (52, 16), (52, 30), (44, 20)); s.l(C("#d0506a"), (12, 29), (20, 20), (44, 20), (52, 29), w=2)
            s.l(dark(t, .2), (18, 15), (40, 12)); s.l(VANG, (22, 17), (42, 17)); [s.R(x, 16, x + 1, 18, C("#d0506a")) for x in range(23, 42, 4)]
            for x in (15, 47): s.e(VANG, x, 42, x + 3, 47)
        if ten == "thao":
            s.p(v, (16, 23), (32, 16), (48, 23), (48, 26), (32, 19), (16, 26))
            for x, y in ((43, 12), (49, 16), (47, 7)): la_to(s, x, y, 4)
            for x, m in ((14, -1), (50, 1)):
                for i in range(7): s.e(toc if i % 2 else h2, x - 4, 42 + i * 4, x + 4, 48 + i * 4)
                s.R(x - 4, 71, x + 4, 73, DO_); s.p(toc, (x - 3, 74), (x + 3, 74), (x, 79))
        if ten == "thuc":
            s.p(v, (15, 24), (17, 15), (24, 17), (28, 10), (32, 14), (36, 10), (40, 17), (47, 15), (49, 24), (32, 20)); s.l(lite(v, .7), (17, 17), (24, 19), (32, 17), w=1); s.l(dark(v, .4), (15, 24), (32, 20), (49, 24)); s.p(DO_, (32, 12), (35, 16), (32, 20), (29, 16)); s.R(31, 14, 32, 15, (255, 190, 170, 255))
            for x in (15, 48): s.e(v, x - 1, 42, x + 3, 46); s.R(x, 47, x + 1, 52, DO_)
        if ten == "sen":
            for q, m in (((40, 20, 34, 10), HS), ((44, 20, 58, 10), HS), ((41, 20, 38, 5), lite(HS, .2)), ((44, 20, 52, 5), lite(HS, .2)), ((43, 21, 45, 2), C("#fff0f4"))):
                a, b, x, y = q; d = (y - b) * .28; s.p(m, (a - 1, b), ((a + x) / 2 - 3, (b + y) / 2), (x, y), ((a + x) / 2 + 4, (b + y) / 2), (a + 2, b)); 
            s.e(VANG, 40, 16, 46, 21)
        if ten == "yen":
            kh = C("#5c2a6e"); s.p(kh, (14, 27), (15, 14), (49, 14), (50, 27), (32, 20)); s.l(lite(kh, .3), (15, 22), (32, 17), (49, 22), w=1)
            n = C("#f0d890"); s.e(dark(n, .42), -6, 2, 70, 19); s.e(n, -6, 0, 70, 15); s.e(lite(n, .5), 4, 1, 44, 8); s.e(dark(n, .14), 20, 2, 48, 11); s.e(n, 22, 2, 46, 9)
            for x in (6, 57): s.l(C("#c8413c"), (x, 15), (x, 40), w=2); s.e(VANG, x - 2, 38, x + 3, 42); s.p(C("#e8546a"), (x - 2, 42), (x + 3, 42), (x + 5, 58), (x - 4, 58)); s.l(dark(C("#e8546a")), (x, 43), (x, 57)); s.R(x - 3, 57, x + 4, 58, VANG)
    L(mu)
    return s.im

def ve(save):
    for ten in NV: save("nv_" + ten, bo(ten), 4, 3)
    for ten in ["khoi"] + list(NV): save("mat_" + ten, mat(ten))

if __name__ == "__main__":
    ra = sys.argv[1]
    ve(lambda n, im, *a: im.save(f"{ra}/{n}.png"))
