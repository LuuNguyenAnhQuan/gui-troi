"""Hinh cho cac vung san boss: 12 boss, quai theo hau, canh vat, 6 ban do. ve.py goi ve_ai.tat_ca(globals())."""
import math, random
import numpy as np
from PIL import Image, ImageDraw

san = {}                       # ban do san, de rieng khoi 32 vung cot truyen
V = None                       # do nghe cua ve.py


class Lech:                    # but ve co doi goc, de noi rong khung ma khong doi so do
    def __init__(s, g, o): s.g, s.o = g, o
    def __getattr__(s, k):
        f, (a, b) = getattr(s.g, k), s.o
        def h(xy, *q, **w):
            xy = [(x + a, y + b) for x, y in xy] if isinstance(xy[0], (tuple, list)) else [v + (a, b)[i % 2] for i, v in enumerate(xy)]
            return f(xy, *q, **w)
        return h


class B:                       # khung ve mot khung hinh boss
    def __init__(s, w, h, le=(0, 0, 0)): s.im = Image.new("RGBA", (w + le[0] + le[1], h + le[2])); s.g = Lech(ImageDraw.Draw(s.im), (le[0], le[2]))
    def m(s, c): return V.C(c) if isinstance(c, str) else c
    def p(s, pts, c): s.g.polygon([(round(x), round(y)) for x, y in pts], fill=s.m(c))
    def e(s, x, y, rx, ry, c): s.g.ellipse([round(x - rx), round(y - ry), round(x + rx), round(y + ry)], fill=s.m(c))
    def r(s, x0, y0, x1, y1, c): s.g.rectangle([round(min(x0, x1)), round(min(y0, y1)), round(max(x0, x1)), round(max(y0, y1))], fill=s.m(c))
    def l(s, pts, c, w=1): s.g.line([(round(x), round(y)) for x, y in pts], fill=s.m(c), width=w, joint="curve")
    def chi(s, pts, c, w0, w1):                               # tay, chan, duoi: to o goc nho o ngon
        n = 14 * (len(pts) - 1)
        for i in range(n + 1):
            t = i / n * (len(pts) - 1); k = min(int(t), len(pts) - 2); u = t - k; a, b = pts[k], pts[k + 1]
            q = w0 + (w1 - w0) * i / n; s.e(a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u, q, q, c)
    def vuot(s, x, y, dx, n=3, c="#f4ead0", d=5):             # mong vuot
        for i in range(n): s.p([(x + i * 3 - n, y), (x + i * 3 - n + 2, y), (x + i * 3 - n + 1 + dx, y + d)], c)


def khoi(im, manh=.3):                                        # sang mep tren trai, toi mep duoi phai, roi vien den
    a = np.array(im).astype("float32"); m = a[..., 3] > 100
    def dich(dx, dy):
        o = np.zeros_like(m); H, W = m.shape
        o[max(0, dy):H + min(0, dy), max(0, dx):W + min(0, dx)] = m[max(0, -dy):H + min(0, -dy), max(0, -dx):W + min(0, -dx)]; return o
    sang = m & ~dich(1, 2); toi = m & ~dich(-2, -3); toi2 = m & ~dich(-1, -1)
    for q, c, k in ((toi, (30, 20, 60), manh), (toi2, (30, 20, 60), manh * .6), (sang & ~toi, (255, 240, 180), manh)):
        a[q, :3] = a[q, :3] * (1 - k) + np.array(c) * k
    return V.outline(Image.fromarray(a.astype("uint8")))


def boss(ten, w, h, f, n=6, le=(0, 0, 0)):                                  # 0-3 di, 4 lay da, 5 ra don
    fr = []
    for i in range(n):
        b = B(w, h, le); f(b, i, [0, 1, 2, 1, 1, 0][i % 6], i == 4, i == 5); fr.append(khoi(b.im))
    V.save(ten, V.sheet(fr), n); V.index[ten]["trang"] = 1


def vat(ten, w, h, f, foot=None, n=1):
    fr = []
    for i in range(n): b = B(w, h); f(b, i); fr.append(khoi(b.im, .22))
    V.save(ten, V.sheet(fr), n, foot=foot)


# ---------------------------------------------------------------- 12 boss
def ve_boss():
    mix, C = V.mix, V.C
    def mat(b, x, y, c="#ffe14d", r=3, ng="#1d1a26"): b.e(x, y, r, r, c); b.r(x, y - r + 1, x, y + r - 1, ng)

    def babi(b, i, u, da, danh):                              # ong gia gu lung, ba cai bi co mat
        ao, v = "#7a5a3c", "#5e4430"; vai = -10 if da else 0
        def bi(x, y, k, c):
            b.e(x, y, 11 * k, 12 * k, c); b.p([(x - 5 * k, y - 10 * k), (x + 5 * k, y - 10 * k), (x + 3 * k, y - 16 * k), (x - 4 * k, y - 15 * k)], c); b.r(x - 4 * k, y - 11 * k, x + 4 * k, y - 9 * k, "#d8b45a")
            for a, o in ((-5, -3), (3, -4), (-3, 4), (5, 3)): b.e(x + a * k, y + o * k, 2.6 * k, 2.3 * k, "#fff6d0"); b.r(x + a * k, y + o * k - 1, x + a * k, y + o * k + 1, "#a8202a")
        bi(16, 30 + u, 1.1, "#9a7444"); bi(50, 27 + u, 1.0, "#86643c")
        b.r(24, 56, 29, 66 - (u == 2) * 2, "#c89a6a"); b.r(37, 56, 42, 66 - (u == 0) * 2, "#c89a6a"); b.r(22, 64, 29, 67, "#4a3626"); b.r(37, 64, 44, 67, "#4a3626")
        b.p([(20, 34 + u), (32, 26 + u), (46, 34 + u), (50, 58), (43, 55), (38, 60), (32, 56), (26, 60), (22, 55), (16, 58)], ao)
        b.p([(32, 28 + u), (46, 34 + u), (50, 58), (43, 55), (38, 59)], v); b.r(26, 42 + u, 32, 48 + u, "#a8824e"); b.l([(26, 42 + u), (32, 48 + u)], "#4a3626"); b.r(38, 48, 43, 53, "#8a4a3a"); b.l([(19, 46 + u), (48, 46 + u)], "#d8b45a", 2)
        b.e(32, 20 + u, 9, 9, "#d8a878"); b.p([(28, 21 + u), (22, 25 + u), (29, 25 + u)], "#c8885a")          # mui khoam
        b.e(29, 18 + u, 2.4, 2.4, "#fff6d0"); b.e(37, 18 + u, 2.4, 2.4, "#fff6d0"); b.r(28, 18 + u, 29, 19 + u, "#1d1a26"); b.r(36, 18 + u, 37, 19 + u, "#1d1a26")
        b.p([(26, 26 + u), (40, 25 + u), (38, 31 + u), (29, 31 + u)], "#4a1a20"); [b.r(x, 26 + u, x + 1, 28 + u, "#fff6d0") for x in (28, 32, 36)]
        b.p([(25, 28 + u), (32, 44 + u), (41, 27 + u), (37, 32 + u), (30, 32 + u)], "#d8d4cc")
        b.p([(12, 15 + u), (31, 1 + u), (38, 3 + u), (53, 14 + u), (42, 17 + u), (32, 15 + u), (20, 18 + u)], "#b89a58"); b.p([(35, 2 + u), (53, 14 + u), (42, 17 + u), (35, 14 + u)], "#8e7440"); [b.l([(32, 3 + u), (x, 15 + u)], "#8e7440") for x in (18, 25, 40, 47)]
        b.chi([(21, 36 + u), (12, 40 + u + vai), (8, 46 + u + vai * 2)], ao, 5, 4); b.e(8, 48 + u + vai * 2, 4, 4, "#d8a878")
        hx, hy = (50, 14) if da else ((58, 54) if danh else (54, 50 + u)); b.chi([(44, 36 + u), (50, 38 + u + vai), (hx, hy - 4)], ao, 5, 4); b.e(hx, hy - 3, 4, 4, "#d8a878"); bi(hx + 1, hy + 11, .95, "#a8804a")
        b.vuot(7, 51 + u + vai * 2, -1)
    boss("babi", 72, 74, babi)

    def bamuoi(b, i, u, da, danh):                            # ho chua: dung nghieng, dau quay ra
        c, s, t = "#e08a2e", "#2a1a20", "#fff0d8"; y = 5 if da else (-3 if danh else u); dx = -4 if da else (4 if danh else 0)
        b.chi([(12, 30 + y), (4, 22 + y), (6, 10 + u * 2), (12, 6 + u * 2)], c, 3.4, 2.6); b.e(12, 6 + u * 2, 3, 3, s); b.e(5, 17 + u, 3, 2, s)
        ch = [(18, 0), (28, 2), (56, 2), (66, 0)] if not danh else [(14, 0), (22, 0), (66, -4), (76, -8)]
        for k, (x, q) in enumerate(ch):
            z = [(3, 0), (0, 2), (0, 3), (2, 0)][k][i % 2] if i < 4 else 0; sau = k in (1, 2); m = mix(C(c), (30, 20, 60), .3) if sau else c
            b.chi([(x, 36 + y), (x + z, 46 + q), (x + z * 2, 54 + q - (2 if z else 0))], m, 6, 4); b.r(x + z * 2 - 5, 53 + q, x + z * 2 + 6, 57 + q, t if not sau else "#c8b8a8")
        b.e(38, 30 + y, 27, 13, c); b.e(20, 30 + y, 12, 12, c); b.e(36, 39 + y, 20, 5, t)
        for x in range(16, 58, 8): b.p([(x, 17 + y + abs(x - 38) * .12), (x + 4, 17 + y + abs(x - 38) * .12), (x + 1, 32 + y)], s)
        X, Y = 62 + dx, 25 + y
        b.e(X - 11, Y - 13, 5, 5, c); b.e(X + 11, Y - 13, 5, 5, c); b.e(X - 11, Y - 12, 2.4, 2.4, s); b.e(X + 11, Y - 12, 2.4, 2.4, s)
        b.e(X, Y, 16, 14, c); b.p([(X - 16, Y), (X - 21, Y + 6), (X - 14, Y + 6), (X - 15, Y + 11), (X - 8, Y + 9)], t); b.p([(X + 16, Y), (X + 20, Y + 6), (X + 14, Y + 6), (X + 14, Y + 11), (X + 8, Y + 9)], t)
        b.e(X, Y + 7, 9, 6, t); b.p([(X - 3, Y + 2), (X + 3, Y + 2), (X, Y + 5)], "#d85a5a")
        for q in (-1, 1): b.p([(X + q * 3, Y - 2), (X + q * 12, Y - 6), (X + q * 10, Y + 1)], "#ffe14d"); b.r(X + q * 7 - 1, Y - 3, X + q * 7, Y, s); b.p([(X + q * 2, Y - 4), (X + q * 14, Y - 11), (X + q * 12, Y - 6)], t); b.p([(X + q * 10, Y + 3), (X + q * 15, Y + 2), (X + q * 13, Y + 5)], s)
        b.r(X - 4, Y - 12, X + 4, Y - 12, s); b.r(X - 3, Y - 9, X + 3, Y - 9, s); b.r(X - 4, Y - 6, X + 4, Y - 6, s); b.r(X, Y - 12, X, Y - 6, s)      # chu vuong tren tran
        if da or danh: b.e(X, Y + 11, 8, 6, "#5a1420"); b.p([(X - 6, Y + 6), (X - 3, Y + 6), (X - 5, Y + 12)], "#ffffff"); b.p([(X + 3, Y + 6), (X + 6, Y + 6), (X + 5, Y + 12)], "#ffffff"); b.e(X, Y + 14, 4, 2, "#e86a6a")
        else: b.l([(X - 5, Y + 9), (X, Y + 7), (X + 5, Y + 9)], s); b.p([(X - 5, Y + 9), (X - 3, Y + 8), (X - 4, Y + 13)], "#ffffff"); b.p([(X + 5, Y + 9), (X + 3, Y + 8), (X + 4, Y + 13)], "#ffffff")
        b.l([(28, 20 + y), (36, 30 + y)], "#a8424a", 2)
    boss("bamuoi", 88, 62, bamuoi)

    def mada(b, i, u, da, danh):                              # ma da: toc dai phu mat, nua nguoi duoi la nuoc
        d, toc, ao = "#a8d8c4", "#14202a", "#4a7a84"; r = random.Random(3)
        for k, (rx, c) in enumerate(((30, "#2c6a80"), (24, "#4a98ac"), (17, "#7ac8d0"))): b.e(34, 66 - k + (u == 1), rx, 7 - k * 1.5, c)
        b.p([(22, 34 + u), (46, 34 + u), (52, 64), (44, 60), (36, 66), (27, 61), (16, 65)], ao); b.p([(36, 34 + u), (46, 34 + u), (52, 64), (44, 60)], "#35606c")
        for x in (24, 32, 42): b.l([(x, 42 + u), (x - 2, 52), (x + 1, 60)], "#6a9a4a", 2)
        L = [(22, 38 + u), (10, 44 + u), (4, 54)] if not da and not danh else ([(22, 38 + u), (8, 26), (4, 10)] if da else [(22, 40), (8, 48), (2, 62)])
        R = [(46, 38 + u), (58, 44 + u), (64, 52)] if not da and not danh else ([(46, 38 + u), (60, 26), (64, 10)] if da else [(46, 40), (60, 48), (66, 62)])
        for q, s_ in ((L, -1), (R, 1)):
            b.chi(q, d, 4, 2.6); x, y = q[-1]; z = -1 if da else 1; [b.l([(x, y), (x + k * 3, y + z * 7)], d, 2) for k in (-1, 0, 1)]; [b.r(x + k * 3, y + z * 7, x + k * 3, y + z * 9, "#e8fff0") for k in (-1, 0, 1)]
        b.e(34, 20 + u, 11, 13, d); b.e(34, 26 + u, 4, 4 if da or danh else 2, "#1a2a34")
        for x in (29, 39): b.e(x, 19 + u, 3.4, 3.8, "#0e161c"); b.e(x, 19 + u, 1.4, 1.6, "#8ffff0")
        b.p([(34, 5 + u), (20, 9 + u), (16, 24 + u), (13, 46 + u), (18, 58), (22, 44 + u), (24, 24 + u), (30, 12 + u)], toc); b.p([(34, 5 + u), (48, 9 + u), (52, 24 + u), (56, 46 + u), (50, 58), (46, 44 + u), (44, 24 + u), (38, 12 + u)], toc)
        b.e(34, 9 + u, 14, 7, toc); b.p([(31, 8 + u), (36, 8 + u), (33, 30 + u)], toc)
        for _ in range(9): x = r.choice((r.randint(15, 24), r.randint(44, 53))); y = r.randint(12, 40); b.l([(x, y + u), (x - 1, y + 9 + u)], "#2f4a58")
        b.e(22, 10 + u, 4, 2, "#6a9a4a"); b.e(45, 13 + u, 3, 2, "#6a9a4a")
        for x, y in ((12, 60), (56, 61), (34, 58)): b.l([(x - 4, y + u), (x + 4, y + u)], "#d8fff8")
    boss("mada", 70, 76, mada)

    def namcheo(b, i, u, da, danh):                           # sau nam cheo: nam chan nhu mai cheo
        c, b2, g = "#4f6a3c", "#c8c48a", "#38502e"; mo = 15 if da else (3 if danh else 4 + u)
        b.chi([(30, 28), (16, 27 - u), (6, 21 - u * 2), (1, 13 - u * 2)], c, 9, 2)
        for k in range(6): x = 4 + k * 5; b.p([(x, 20 + k * .6 - u), (x + 5, 20 + k - u), (x + 1, 11 + k * .8 - u)], g)
        for k, x in enumerate((26, 38, 50, 62, 44)):          # chan thu nam nam giua, to nhu mai cheo
            z = [4, 0, -4, 0][(i + k * 2) % 4] if i < 4 else 0; m = c if k % 2 == 0 else g
            if k == 4: b.chi([(x, 34), (x + z, 44)], m, 5, 4); b.p([(x + z - 7, 42), (x + z + 7, 42), (x + z + 9, 53), (x + z - 9, 53)], m); [b.p([(x + z - 8 + q * 5, 52), (x + z - 5 + q * 5, 52), (x + z - 7 + q * 5, 56)], "#f4ead0") for q in range(4)]
            else: b.chi([(x, 34), (x + z, 42), (x + z + 3, 47)], m, 4, 3); b.r(x + z - 2, 46, x + z + 7, 49, m); [b.r(x + z + q * 3, 49, x + z + q * 3, 50, "#f4ead0") for q in range(3)]
        b.e(44, 29, 26, 12, c); b.e(44, 37, 24, 4, b2)
        for x in range(22, 68, 7): b.p([(x, 20 + abs(x - 44) * .14), (x + 7, 20 + abs(x - 44) * .14), (x + 3, 11 + abs(x - 44) * .2)], g)
        for x in range(26, 64, 6): b.r(x, 26 + (x % 4), x + 2, 28 + (x % 4), "#6a8a50")
        X = 68 + (4 if danh else 0)
        b.p([(X - 6, 30), (X + 4, 33), (X + 26, 34 + mo * .5), (X + 26, 38 + mo * .5), (X + 2, 41)], b2); b.p([(X, 34), (X + 24, 34 + mo * .5), (X + 2, 28)], "#a83a48")
        b.p([(X - 8, 17), (X + 2, 14), (X + 12, 20 - mo * .3), (X + 27, 25 - mo * .7), (X + 28, 30 - mo * .7), (X + 8, 31), (X - 4, 33)], c); b.e(X + 25, 25 - mo * .7, 3, 3, c)
        for k in range(5): b.p([(X + 7 + k * 4, 29 - mo * .14 * k), (X + 10 + k * 4, 29 - mo * .14 * k), (X + 8.5 + k * 4, 34 - mo * .14 * k)], "#ffffff"); b.p([(X + 6 + k * 4, 35 + mo * .1 * k), (X + 9 + k * 4, 35 + mo * .1 * k), (X + 7.5 + k * 4, 30 + mo * .1 * k)], "#ffffff")
        b.e(X, 15, 5, 5, g); mat(b, X + 1, 15, "#ffd23f", 3)
        b.l([(30, 24), (36, 32)], "#c8d0a0"); b.p([(48, 12), (52, 2), (50, 14)], "#c8d0e0"); b.l([(52, 2), (55, 0)], "#8a5a34", 2)       # mui lao gay con cam tren lung
    boss("namcheo", 100, 58, namcheo, le=(0, 3, 4))

    def hotinh(b, i, u, da, danh):                            # cao chin duoi
        c, t, l = "#f4ede4", "#ff9a5a", "#ffd86a"; y = 3 if da else u; dx = 5 if danh else 0
        for k in range(9):
            g = math.radians(-172 + k * 17 + [0, 2, 4, 2][i % 4] * (1 if k % 2 else -1)); R = 33 + (k % 2) * 4 + (5 if da else 0); x0, y0 = 30, 46 + y
            q = [(x0, y0), (x0 + math.cos(g - .25) * R * .55, y0 + math.sin(g - .25) * R * .55), (x0 + math.cos(g) * R, y0 + math.sin(g) * R)]
            b.chi(q, c if k % 2 else "#e4d4cc", 3, 6); b.e(q[2][0], q[2][1], 5, 5, t); b.e(q[2][0] + math.cos(g) * 3, q[2][1] + math.sin(g) * 3, 3, 3, l)
        for k, x in enumerate((32, 40, 58, 64)):
            z = [3, 0, -3, 0][(i + k) % 4] if i < 4 else (5 if danh and k > 1 else 0); b.chi([(x, 52 + y), (x + z * .5, 60), (x + z, 68)], c if k % 2 else "#d8c8c4", 4, 2.6); b.r(x + z - 3, 67, x + z + 4, 70, "#5a3440")
        b.e(47, 50 + y, 19, 10, c); b.e(60, 46 + y, 9, 10, c); b.p([(56, 46 + y), (66, 44 + y), (68, 56 + y), (62, 62 + y), (57, 56 + y)], "#ffffff")
        X, Y = 68 + dx, 34 + y
        b.p([(X - 10, Y - 4), (X - 9, Y - 21), (X - 1, Y - 8)], c); b.p([(X + 2, Y - 7), (X + 9, Y - 20), (X + 8, Y - 2)], c); b.p([(X - 8, Y - 8), (X - 8, Y - 16), (X - 4, Y - 9)], t); b.p([(X + 4, Y - 8), (X + 8, Y - 15), (X + 7, Y - 6)], t)
        b.e(X, Y, 10, 9, c); b.p([(X + 1, Y - 2), (X + 19, Y + 5), (X + 18, Y + 8), (X + 2, Y + 9)], c); b.p([(X + 4, Y + 6), (X + 18, Y + 7), (X + 5, Y + (14 if da or danh else 10))], "#a8324a" if da or danh else "#ffffff"); b.e(X + 19, Y + 5, 2, 2, "#1d1a26")
        b.p([(X + 1, Y - 1), (X + 9, Y - 4), (X + 7, Y + 2)], "#ffd23f"); b.r(X + 5, Y - 2, X + 5, Y + 1, "#c8202a"); b.l([(X, Y - 3), (X + 10, Y - 6)], "#c8202a", 2); b.e(X - 1, Y - 6, 2, 3, "#c8202a"); b.l([(X - 8, Y + 4), (X - 2, Y + 3)], t); b.l([(X - 7, Y + 7), (X - 2, Y + 6)], t)
        b.chi([(56, 40 + y), (62, 44 + y), (69, 43 + y)], "#c8413c", 2, 2); b.e(65, 47 + y, 2.6, 2.6, l)
    boss("hotinh", 96, 74, hotinh, le=(8, 0, 2))

    def moctinh(b, i, u, da, danh):                           # cay chien dan nghin nam: than co mat, canh la tay
        v, s, la = "#6a4a36", "#4a3228", ("#3f6a3a", "#558a44", "#76a852"); r = random.Random(5)
        for k, (x, d) in enumerate(((26, -14), (36, -5), (52, 6), (62, 15))): z = [2, 0, -2, 0][(i + k) % 4]; b.chi([(x, 74), (x + d * .6 + z, 82), (x + d + z, 90)], v if k % 2 else s, 6, 2.4)
        tay = (-26 if da else (12 if danh else u * 2))
        b.chi([(28, 50), (12, 48 + tay * .5), (6, 56 + tay)], v, 6, 3); b.chi([(60, 50), (76, 48 + tay * .5), (83, 56 + tay)], s, 6, 3)
        for x, q in ((6, -1), (83, 1)): [b.chi([(x, 56 + tay), (x + k * 5, 64 + tay)], v if q < 0 else s, 2, 1) for k in (-1, 0, 1)]
        b.p([(24, 34), (64, 34), (60, 56), (66, 80), (52, 77), (44, 82), (36, 77), (22, 80), (28, 56)], v); b.p([(48, 34), (64, 34), (60, 56), (66, 80), (52, 77)], s)
        for _ in range(12): x = r.randint(28, 60); y = r.randint(36, 74); b.l([(x, y), (x + r.randint(-1, 1), y + 6)], r.choice((s, "#8a6448")))
        for q in (-1, 1): b.p([(44 + q * 4, 50), (44 + q * 15, 44), (44 + q * 13, 54)], "#1a1014"); b.e(44 + q * 9, 50, 2.6, 2.6, "#ff5a2a" if da or danh else "#b8ff5a"); b.p([(44 + q * 2, 47), (44 + q * 17, 38), (44 + q * 16, 43)], "#8a6448")
        b.p([(41, 52), (47, 52), (49, 60), (39, 60)], "#7e5a40"); h = 12 if da or danh else 7
        b.p([(31, 63), (57, 63), (53, 63 + h), (44, 65 + h), (35, 63 + h)], "#1a1014"); [b.p([(x, 63), (x + 4, 63), (x + 2, 68)], "#e8d8b0") for x in (33, 40, 47, 52)]; [b.p([(x, 63 + h), (x + 4, 63 + h), (x + 2, 59 + h)], "#e8d8b0") for x in (37, 45)]
        for x, y, R, k in ((22, 26, 15, 0), (66, 26, 15, 0), (44, 16, 20, 0), (30, 20, 15, 1), (58, 20, 15, 1), (42, 12, 16, 1), (28, 16, 9, 2), (50, 9, 10, 2)): b.e(x, y + (u if k else 0), R, R * .72, la[k])
        for _ in range(46): x = r.randint(10, 78); y = r.randint(3, 34); b.r(x, y, x + 1, y, r.choice(la + ("#2c4c30",))) if b.im.getpixel((x, y))[3] else None
        for x, y in ((17, 34), (35, 32), (54, 33), (71, 34)): b.l([(x, y), (x, y + 10 + u)], "#c8302a", 2); b.r(x - 2, y + 9 + u, x + 2, y + 13 + u, "#e8d8b0")      # dai do nguoi xua treo cung
        b.p([(26, 34), (20, 20), (24, 22), (22, 12), (30, 32)], s); b.p([(62, 34), (69, 20), (65, 22), (67, 12), (58, 32)], s)
    boss("moctinh", 90, 94, moctinh)

    def ngutinh(b, i, u, da, danh):                           # dau ca khong lo, rau dai, vay dung
        c, d, v = "#3a7a9a", "#28566e", "#ff8a5a"; m = 10 if da else (2 if danh else 4 + u)
        b.p([(6, 20), (0, 6 + u), (12, 10), (18, 0 + u), (26, 8), (34, 1 + u), (40, 12)], v); b.p([(10, 44), (4, 56 - u), (18, 50), (24, 58 - u), (32, 48)], v)
        b.e(24, 29, 22, 20, c); b.p([(30, 11), (48, 15 - m * .2), (61, 23 - m * .5), (62, 28 - m * .5), (40, 31)], c); b.p([(28, 47), (46, 46 + m * .2), (60, 38 + m * .5), (60, 34 + m * .5), (40, 29)], "#d8e4c8"); b.p([(38, 29), (60, 27 - m * .5), (59, 35 + m * .5), (40, 34)], "#7a2038")
        [b.p([(42 + k * 5, 28 - m * .1 * k), (45 + k * 5, 28 - m * .1 * k), (43.5 + k * 5, 33 - m * .1 * k)], "#ffffff") for k in range(4)]; [b.p([(41 + k * 5, 34 + m * .1 * k), (44 + k * 5, 34 + m * .1 * k), (42.5 + k * 5, 29 + m * .1 * k)], "#ffffff") for k in range(4)]
        b.e(24, 38, 14, 8, "#d8e4c8"); [b.g.arc([4 + k * 6, 16 + k * 2, 16 + k * 6, 40 - k * 2], 60, 300, fill=C(d), width=2) for k in range(3)]
        b.e(35, 20, 6, 6, "#f4ffd8"); b.e(36, 20, 3.4, 4, "#ffb02a"); b.r(36, 17, 37, 23, "#1d1a26"); b.p([(28, 14), (43, 12), (42, 17)], d)
        for q in (0, 1): b.l([(50, 38 + m * .4), (58, 48 + q * 5), (66 - q * 4, 52 + u * 2 + q * 4)], "#f0d08a", 2)
        for x, y in ((12, 24), (16, 34), (20, 22)): b.r(x, y, x + 2, y + 1, "#6ab0c8")
    boss("ngutinh", 70, 62, ngutinh, le=(0, 0, 2))
    def dot(b, i):                                            # mot khuc than co hai chan nhu ret
        z = 3 if i else -3; c = "#3a7a9a"; [b.chi([(20, 20), (20 + z * q, 20 + q * 11), (20 + z * q * 2, 20 + q * 17)], "#c8642e", 2.6, 1.2) for q in (-1, 1)]
        b.p([(12, 9), (20, 2), (28, 9)], "#ff8a5a"); b.e(20, 20, 14, 12, c); b.e(20, 25, 11, 5, "#d8e4c8"); b.g.arc([9, 9, 25, 31], 90, 270, fill=C("#28566e"), width=2); b.r(18, 14, 21, 15, "#6ab0c8"); b.r(24, 17, 26, 18, "#6ab0c8")
    vat("ngudot", 40, 40, dot, n=2)
    def duoi(b, i): b.p([(34, 15), (22, 12), (4, 1 + i * 3), (10, 16), (2, 31 - i * 3), (22, 22), (34, 21)], "#ff8a5a"); b.e(28, 17, 8, 7, "#3a7a9a"); [b.l([(22, 17), (x, y)], "#c8502e") for x, y in ((7, 6), (7, 27), (12, 16))]
    vat("nguduoi", 38, 34, duoi, n=2)

    def quybien(b, i, u, da, danh):                           # quy mui do: da xanh reu, toc do dung, dinh ba
        d, s = "#4a8a84", "#35686a"; t = "#d8401f"
        for q, z in ((-1, u), (1, 2 - u)): b.chi([(36 + q * 8, 56), (36 + q * 11, 66 - z), (36 + q * 11, 76 - z)], s if q > 0 else d, 7, 5); b.p([(36 + q * 11 - 9, 80 - z), (36 + q * 11 + 9, 80 - z), (36 + q * 11 + 5, 73 - z), (36 + q * 11 - 5, 73 - z)], d); [b.r(36 + q * 11 + k, 79 - z, 36 + q * 11 + k + 1, 81 - z, "#f4ead0") for k in (-8, -2, 4)]
        b.p([(22, 50), (50, 50), (54, 66), (46, 62), (40, 68), (34, 62), (26, 68), (19, 62)], "#8a7a3a"); [b.l([(x, 52), (x - 1, 63)], "#5e6a34", 2) for x in (25, 32, 39, 47)]
        b.p([(16, 32 + u), (56, 32 + u), (52, 52), (20, 52)], d); b.e(28, 39 + u, 8, 6, "#5ea49a"); b.e(44, 39 + u, 8, 6, "#569a92"); [b.l([(29, y + u), (43, y + u)], s) for y in (46, 49)]; b.l([(36, 34 + u), (36, 52)], s)
        for x, y in ((20, 34), (24, 31), (50, 33)): b.e(x, y + u, 3, 2.4, "#e8dcc4"); b.r(x, y + u, x, y + u, "#6a5a4a")
        b.p([(20, 22 + u), (12, 8 + u), (20, 12 + u), (18, 0 + u), (28, 8 + u), (32, -2 + u), (38, 7 + u), (47, -1 + u), (48, 9 + u), (58, 5 + u), (54, 22 + u), (60, 34 + u), (50, 30 + u), (22, 30 + u), (11, 36 + u)], t); b.p([(26, 12 + u), (32, 3 + u), (38, 12 + u), (46, 5 + u), (46, 16 + u), (26, 16 + u)], "#ff7a3a")
        b.e(36, 22 + u, 13, 12, d); b.p([(23, 20 + u), (14, 13 + u), (25, 26 + u)], d); b.p([(49, 20 + u), (59, 13 + u), (47, 26 + u)], d)
        for q in (-1, 1): b.e(36 + q * 6, 18 + u, 3.6, 3, "#fff0a0"); b.r(36 + q * 6, 17 + u, 36 + q * 6 + 1, 19 + u, "#1d1a26"); b.l([(36 + q * 2, 15 + u), (36 + q * 11, 11 + u)], "#8a2a1a", 3)
        b.e(36, 23 + u, 4.5, 3.6, "#e83a2a"); b.p([(26, 27 + u), (46, 27 + u), (43, 33 + u + (3 if da or danh else 0)), (29, 33 + u + (3 if da or danh else 0))], "#3a1420"); [b.p([(x, 33 + u), (x + 4, 33 + u), (x + 2, 25 + u)], "#fff6d8") for x in (27, 41)]; b.r(33, 28 + u, 38, 29 + u, "#fff6d8")
        b.chi([(18, 36 + u), (9, 46 + u), (12, 56 + u)], d, 6, 4.5); b.e(13, 58 + u, 5, 5, d); b.vuot(13, 61 + u, 0)
        hx, hy = (62, 22) if da else ((66, 46) if danh else (60, 48 + u)); b.chi([(54, 36 + u), (64, 38 + u if not da else 32), (hx, hy)], d, 6, 4.5)
        a = math.radians(-88 if not danh else -20); ux, uy = math.cos(a), math.sin(a); A = (hx - ux * 24, hy - uy * 24); Z = (hx + ux * 26, hy + uy * 26); b.l([A, Z], "#8a6a4a", 3); n = (-uy, ux)
        b.l([(Z[0] - n[0] * 7, Z[1] - n[1] * 7), (Z[0] + n[0] * 7, Z[1] + n[1] * 7)], "#d8b45a", 3); [b.l([(Z[0] + n[0] * k, Z[1] + n[1] * k), (Z[0] + n[0] * k + ux * 11, Z[1] + n[1] * k + uy * 11)], "#e8f0f8", 3) for k in (-7, 0, 7)]; b.e(hx, hy, 5, 5, d)
    boss("quybien", 98, 84, quybien, le=(0, 12, 14))

    def nhaptrang(b, i, u, da, danh):                         # xac cung do, khan liem trang, dang nhay
        n = 5 if i in (1, 3) else 0; d, l, s = "#9ab09a", "#e8e4d4", "#b8b4a8"; y = -n; T = -8 if da else (4 if danh else 0)
        b.r(20, 58 + y, 27, 74 + y, "#3a3448"); b.r(31, 58 + y, 38, 74 + y, "#2c2838"); b.r(18, 72 + y, 28, 76 + y, "#1d1a26"); b.r(30, 72 + y, 40, 76 + y, "#1d1a26")
        b.p([(15, 30 + y), (43, 30 + y), (46, 66 + y), (38, 62 + y), (30, 68 + y), (22, 62 + y), (12, 67 + y)], "#4a4668"); b.p([(31, 30 + y), (43, 30 + y), (46, 66 + y), (38, 62 + y), (31, 66 + y)], "#383454")
        for k, q in enumerate((36, 44, 52)): b.p([(14, q + y), (45, q - 4 + y), (45, q + y), (14, q + 4 + y)], l if k % 2 == 0 else s)
        b.p([(28, 60 + y), (34, 59 + y), (36, 72 + y), (30, 70 + y)], l)
        for q, c in ((38, "#383454"), (34, "#4a4668")): b.chi([(24, q + y), (44, q - 1 + y + T), (54, q - 2 + y + T)], c, 5.5, 5); b.r(53, q - 6 + y + T, 60, q + 1 + y + T, d); [b.p([(60, q - 6 + k * 3 + y + T), (68, q - 5 + k * 3 + y + T), (60, q - 4 + k * 3 + y + T)], "#4a3a34") for k in range(3)]
        b.r(42, 28 + y + T, 47, 42 + y + T, l)
        b.e(29, 18 + y, 11, 12, d); b.p([(31, 6 + y), (40, 12 + y), (40, 24 + y), (34, 30 + y)], "#7e947e"); b.r(17, 8 + y, 41, 13 + y, l); b.p([(17, 9 + y), (8, 16 + y + u), (12, 20 + y + u), (18, 13 + y)], l); b.p([(18, 8 + y), (22, 2 + y), (36, 2 + y), (40, 8 + y)], "#241c2c")
        for x in (26, 36): b.e(x, 18 + y, 3.6, 3.6, "#1a1420"); b.e(x, 18 + y, 1.8, 1.8, "#ff4a3a" if da or danh else "#ffd23f")
        b.p([(23, 24 + y), (39, 24 + y), (37, 28 + y + (4 if da or danh else 0)), (25, 28 + y + (4 if da or danh else 0))], "#2a1420"); [b.r(x, 24 + y, x + 1, 26 + y, "#e8dcb8") for x in (25, 29, 33, 37)]; b.l([(22, 21 + y), (26, 25 + y)], "#6a3a44"); b.e(31, 27 + y, 2, 2, "#d8a83a")      # dong tien ngam mieng
    boss("nhaptrang", 72, 80, nhaptrang)
    def linhmieu(b, i, u, da, danh):
        c = "#241c30"; z = i % 2 * 3; b.chi([(8, 18), (3, 10), (6, 3 + z)], c, 2.4, 1.6); [b.chi([(x, 20), (x + q * (z - 1), 27)], c, 2.6, 1.8) for x, q in ((11, -1), (15, 1), (25, -1), (28, 1))]; b.e(19, 17, 11, 6, c); b.e(30, 12, 7, 6.4, c); b.p([(24, 9), (25, 1), (30, 7)], c); b.p([(31, 7), (36, 1), (37, 10)], c)
        for x in (28, 34): b.e(x, 12, 2, 2, "#8fff5a"); b.r(x, 11, x, 13, "#1d1a26")
        b.l([(14, 13), (24, 12)], "#5a4a78"); b.r(30, 15, 32, 16, "#d86a7a")
    boss("linhmieu", 42, 32, linhmieu, 2)

    def nhan(b, X, Y, ha, c="#c8a8b0"):                       # dau Pham Nhan: mu giap co long, rau cong
        b.e(X, Y, 11, 12, c); b.p([(X - 13, Y - 4), (X - 10, Y - 13), (X, Y - 17), (X + 10, Y - 13), (X + 13, Y - 4), (X + 8, Y - 6), (X - 8, Y - 6)], "#5a5470"); b.r(X - 13, Y - 6, X + 13, Y - 3, "#d8a83a"); b.e(X, Y - 7, 3, 3, "#e83a4a"); b.p([(X - 1, Y - 17), (X + 1, Y - 17), (X + 4, Y - 26), (X - 5, Y - 24)], "#c8302a")
        b.p([(X - 13, Y - 3), (X - 9, Y - 3), (X - 10, Y + 10), (X - 16, Y + 8)], "#7a5a3a"); b.p([(X + 13, Y - 3), (X + 9, Y - 3), (X + 10, Y + 10), (X + 16, Y + 8)], "#7a5a3a")
        for q in (-1, 1): b.p([(X + q * 2, Y + 1), (X + q * 9, Y - 2), (X + q * 7, Y + 3)], "#fff0a0"); b.r(X + q * 5, Y - 1, X + q * 5, Y + 2, "#a8202a")
        b.p([(X - 5, Y + 6), (X + 5, Y + 6), (X + 3, Y + 7 + ha), (X - 3, Y + 7 + ha)], "#4a1420"); b.l([(X - 1, Y + 5), (X - 7, Y + 7), (X - 10, Y + 13)], "#241c2c", 2); b.l([(X + 1, Y + 5), (X + 7, Y + 7), (X + 10, Y + 13)], "#241c2c", 2); b.p([(X - 2, Y + 11), (X + 2, Y + 11), (X, Y + 18)], "#241c2c")
    def phamnhan(co_dau):
        def f(b, i, u, da, danh):
            ao, s, v = "#6a3a8a", "#4a2868", "#d8a83a"
            b.p([(22, 40 + u), (46, 40 + u), (58, 78), (46, 75 + u), (34, 80), (22, 75 + u), (10, 78)], ao); b.p([(36, 40 + u), (46, 40 + u), (58, 78), (46, 75 + u), (36, 79)], s); b.p([(30, 44 + u), (38, 44 + u), (41, 78), (28, 78)], "#2c2440"); [b.e(34, y, 3, 3, v) for y in (54, 64, 73)]
            b.p([(14, 42 + u), (54, 42 + u), (47, 34 + u), (21, 34 + u)], v); b.e(16, 42 + u, 6, 5, "#8a7a9a"); b.e(52, 42 + u, 6, 5, "#8a7a9a"); b.r(19, 53 + u, 49, 56 + u, v)
            L = [(16, 44 + u), (6, 50 + u), (4, 58 + u)] if not da else [(16, 44), (6, 34), (8, 22)]; b.chi(L, ao, 6, 6); x, y = L[-1]; b.e(x, y, 4, 4, "#c8a8b0"); b.r(x - 3, y - 14, x + 3, y - 4, "#ffe08a"); b.l([(x, y - 13), (x - 1, y - 6)], "#c8202a", 2)
            hx, hy, a = (62, 30, -100) if da else ((68, 50, 0) if danh else (62, 54 + u, -75)); b.chi([(52, 44 + u), (62, 46 + u), (hx, hy)], s, 6, 5); a = math.radians(a); b.l([(hx, hy), (hx + math.cos(a) * 28, hy + math.sin(a) * 28)], "#e8f0ff", 4); b.l([(hx, hy), (hx + math.cos(a) * 26, hy + math.sin(a) * 26)], "#a8b8d8"); b.e(hx, hy, 4, 4, "#c8a8b0"); b.l([(hx - 4, hy - 3), (hx + 4, hy + 3)], v, 3)
            if co_dau: nhan(b, 34, 27 + u, 4 if da or danh else 1)
            else: b.e(34, 34 + u, 6, 3, "#8a2a3a"); [b.e(34 + [0, -2, 2][k % 3], 28 + u - k * 6 - i % 2 * 2, 5 - k, 5 - k, ("#c8413c", "#8a4aa8", "#b88ae0")[k]) for k in range(3)]
        return f
    boss("phamnhan", 98, 84, phamnhan(True)); boss("phamnhan0", 98, 84, phamnhan(False))
    def daunhan(b, i, u, da, danh): b.p([(12, 32), (30, 32), (27, 42 + i % 2 * 3), (22, 38), (18, 46 - i % 2 * 3), (14, 38)], "#c8413c"); nhan(b, 21, 26, 3 if i % 2 else 6)
    boss("daunhan", 44, 48, daunhan, 2)
    def dia(b, i, u, da, danh): z = i % 2; b.chi([(4, 11 - z), (9, 5 + z * 3), (16, 9 - z), (22, 6 + z)], "#5a2a3a", 3, 4.6); b.e(23, 6 + z, 3, 3, "#d86a6a"); b.r(23, 5 + z, 24, 7 + z, "#fff0e0"); b.l([(6, 7 + z), (15, 6)], "#a8586a")
    boss("dia", 30, 16, dia, 2)

    def thienloi(b, i, u, da, danh):                          # Thien Loi: than set, trong sau lung, hai luoi tam set
        d, s, v = "#4a78c8", "#345a9e", "#ffd23f"
        for k in range(7):                                    # vanh trong sam
            g = math.radians(180 + k * 30); x, y = 48 + math.cos(g) * 34, 38 + math.sin(g) * 32 + u; b.e(x, y, 7, 7, "#8a3a2a"); b.e(x, y, 5, 5, "#f4e4c0"); b.e(x, y, 2, 2, "#c8413c")
        b.g.arc([14, 6 + u, 82, 70 + u], 180, 360, fill=C(v), width=2)
        for x, y, r, c in ((26, 82, 13, "#8a94c0"), (46, 85, 16, "#a8b4d8"), (68, 82, 13, "#8a94c0"), (36, 79, 10, "#d0daf0"), (57, 80, 11, "#c0ccea")): b.e(x + (u - 1), y, r, r * .55, c)
        for q in (-1, 1): b.chi([(48 + q * 7, 60), (48 + q * 11, 70), (48 + q * 10, 78)], s if q > 0 else d, 6.5, 5)
        b.p([(33, 54), (63, 54), (67, 70), (57, 66), (48, 72), (39, 66), (29, 70)], "#e8782a"); [b.p([(x, 56), (x + 4, 56), (x + 1, 65)], "#5a2a1a") for x in (35, 45, 56)]; b.r(33, 53, 63, 56, v)
        b.p([(28, 36 + u), (68, 36 + u), (62, 55), (34, 55)], d); b.e(40, 43 + u, 7, 5, "#6a98e0"); b.e(56, 43 + u, 7, 5, "#5f8cd6"); b.l([(29, 38 + u), (60, 54)], "#c8413c", 4)
        b.p([(36, 20 + u), (28, 8 + u), (38, 11 + u), (40, 0 + u), (48, 8 + u), (57, 0 + u), (59, 11 + u), (69, 8 + u), (60, 22 + u)], v); b.p([(42, 14 + u), (44, 6 + u), (48, 13 + u), (54, 6 + u), (55, 15 + u)], "#fff6b0")
        b.e(48, 25 + u, 12, 12, d)
        for q in (-1, 1): b.p([(48 + q * 2, 23 + u), (48 + q * 11, 18 + u), (48 + q * 9, 26 + u)], "#ffffff"); b.r(48 + q * 6, 21 + u, 48 + q * 6 + 1, 24 + u, "#c8202a"); b.p([(48 + q, 19 + u), (48 + q * 13, 12 + u), (48 + q * 12, 17 + u)], "#fff0a0")
        b.p([(44, 25 + u), (52, 25 + u), (50, 33 + u), (48, 36 + u), (46, 33 + u)], "#ffb02a"); b.l([(45, 30 + u), (51, 30 + u)], "#8a4a1a"); b.p([(38, 32 + u), (44, 36 + u), (48, 44 + u), (52, 36 + u), (58, 32 + u), (55, 40 + u), (48, 47 + u), (41, 40 + u)], "#fff0a0")
        def tay(q, hx, hy, a):
            b.chi([(48 + q * 19, 40 + u), (48 + q * 29, 44 + (hy - 44) * .4), (hx, hy)], d if q < 0 else s, 6.5, 4.6); b.r(hx - 5, hy - 2, hx + 5, hy + 2, v); a = math.radians(a); ux, uy = math.cos(a), math.sin(a)
            b.l([(hx - ux * 7, hy - uy * 7), (hx + ux * 19, hy + uy * 19)], "#6a4a34", 3); X, Y = hx + ux * 17, hy + uy * 17; n = (-uy, ux); b.p([(X + n[0] * q * -3 - ux * 5, Y + n[1] * q * -3 - uy * 5), (X + n[0] * q * 12 - ux * 9, Y + n[1] * q * 12 - uy * 9), (X + n[0] * q * 14 + ux * 8, Y + n[1] * q * 14 + uy * 8), (X + n[0] * q * -3 + ux * 5, Y + n[1] * q * -3 + uy * 5)], "#d8ecff"); b.e(hx, hy, 4.5, 4.5, d)
        if da: tay(-1, 16, 22, -100); tay(1, 80, 22, -80)
        elif danh: tay(-1, 14, 58, 100); tay(1, 82, 58, 80)
        else: tay(-1, 13, 52 + u, -110); tay(1, 83, 50 + u, -70)
    boss("thienloi", 100, 94, thienloi, le=(6, 6, 4))

    def quychua(b, i, u, da, danh):                           # Quy Chua: chua dat, sung lon, mieng bung
        d, s, v = "#a8323a", "#7a2234", "#ffc83a"
        for q, z in ((-1, u), (1, 2 - u)): b.chi([(52 + q * 13, 72), (52 + q * 17, 82), (52 + q * 17, 94 - z)], d if q < 0 else s, 10, 7); b.r(52 + q * 17 - 11, 93 - z, 52 + q * 17 + 11, 99 - z, s); [b.p([(52 + q * 17 + k, 96 - z), (52 + q * 17 + k + 5, 96 - z), (52 + q * 17 + k + 2, 101 - z)], "#f4ead0") for k in (-10, -3, 4)]
        b.p([(28, 40 + u), (76, 40 + u), (82, 60 + u), (74, 80), (30, 80), (22, 60 + u)], d); b.p([(56, 40 + u), (76, 40 + u), (82, 60 + u), (74, 80), (56, 80)], s)
        h = 10 if da or danh else 5 + u; b.p([(32, 58 + u), (72, 58 + u), (66, 60 + u + h), (52, 63 + u + h), (38, 60 + u + h)], "#2a0e1c"); [b.p([(x, 58 + u), (x + 6, 58 + u), (x + 3, 64 + u)], "#fff6d8") for x in (34, 42, 50, 58, 65)]; [b.p([(x, 62 + u + h), (x + 6, 62 + u + h), (x + 3, 57 + u + h)], "#fff6d8") for x in (42, 53)]
        b.e(42, 49 + u, 4, 3, v); b.e(62, 49 + u, 4, 3, v); b.r(42, 48 + u, 43, 50 + u, "#1d1a26"); b.r(61, 48 + u, 62, 50 + u, "#1d1a26")
        b.p([(26, 74), (78, 74), (82, 92), (72, 86), (64, 94), (52, 86), (42, 94), (34, 86), (22, 91)], "#d8963a"); [b.p([(x, 75), (x + 4, 75), (x + 1, 86)], "#3a2020") for x in (29, 38, 47, 57, 67, 75)]; [b.e(x, 74, 4, 4, "#f4ead0") for x in (30, 41, 52, 63, 74)]; [b.r(x + k, 73, x + k + 1, 74, "#1d1a26") for x in (30, 41, 52, 63, 74) for k in (-2, 1)]
        for q in (-1, 1):
            hx, hy = (52 + q * 40, 26) if da else ((52 + q * 34, 78) if danh else (52 + q * 43, 72 + u)); b.chi([(52 + q * 25, 46 + u), (52 + q * 40, (46 + hy) / 2), (hx, hy)], d if q < 0 else s, 9, 6.5); b.e(hx, hy, 8, 7, d if q < 0 else s); z = -1 if da else 1; [b.p([(hx + k * 5 - 2, hy + z * 5), (hx + k * 5 + 2, hy + z * 5), (hx + k * 6, hy + z * 14)], "#f4ead0") for k in (-1, 0, 1)]; b.r(52 + q * 41 - 7, (46 + hy) / 2 + 2, 52 + q * 41 + 6, (46 + hy) / 2 + 5, v)
            b.p([(52 + q * 9, 16 + u), (52 + q * 22, 12 + u), (52 + q * 28, 0 + u), (52 + q * 31, 14 + u), (52 + q * 24, 24 + u), (52 + q * 12, 26 + u)], "#2c2030"); b.l([(52 + q * 20, 14 + u), (52 + q * 24, 21 + u)], "#6a5a70", 2); b.l([(52 + q * 25, 8 + u), (52 + q * 30, 14 + u)], "#6a5a70", 2)
        b.p([(36, 24 + u), (30, 40 + u), (40, 38 + u), (44, 46 + u), (52, 40 + u), (60, 46 + u), (64, 38 + u), (74, 40 + u), (68, 24 + u)], "#1a1220"); b.e(52, 25 + u, 17, 15, d)
        for q in (-1, 1): b.p([(52 + q * 3, 24 + u), (52 + q * 15, 17 + u), (52 + q * 13, 27 + u)], v); b.r(52 + q * 8, 21 + u, 52 + q * 8 + 1, 25 + u, "#1d1a26"); b.p([(52 + q * 2, 20 + u), (52 + q * 17, 10 + u), (52 + q * 16, 16 + u)], "#1a1220")
        b.p([(47, 25 + u), (57, 25 + u), (59, 31 + u), (45, 31 + u)], "#c84a4a"); b.p([(39, 33 + u), (65, 33 + u), (61, 38 + u), (43, 38 + u)], "#2a0e1c"); [b.p([(x, 38 + u), (x + 5, 38 + u), (x + 2.5, 28 + u)], "#fff6d8") for x in (38, 61)]; [b.r(x, 33 + u, x + 3, 35 + u, "#fff6d8") for x in (45, 50, 55)]
        b.p([(36, 13 + u), (39, 2 + u), (45, 9 + u), (52, -2 + u), (59, 9 + u), (65, 2 + u), (68, 13 + u)], v); b.r(36, 12 + u, 68, 15 + u, "#d8903a"); b.e(52, 9 + u, 3, 3, "#5ad8ff"); b.e(41, 11 + u, 1.6, 1.6, "#ff5a5a"); b.e(63, 11 + u, 1.6, 1.6, "#ff5a5a")
    boss("quychua", 106, 104, quychua, le=(0, 0, 3))

    # quai theo hau
    def matranh(b, i, u, da, danh): z = i % 2; c = "#b8a8d8"; b.p([(6, 12), (3, 30 - z), (8, 26 + z), (13, 31 - z), (18, 26 + z), (23, 30 - z), (20, 12)], c); b.e(13, 11, 9, 9, c); [b.p([(x, 3), (x + 3, 3), (x + 1, 10)], "#4a3a68") for x in (7, 12, 17)]; [b.e(x, 12, 2, 3, "#2a1a3a") for x in (9, 17)]; b.e(13, 18, 2, 3, "#2a1a3a"); b.chi([(20, 18), (26, 14 + z * 2)], c, 2.4, 1.6); b.chi([(6, 18), (1, 22 - z * 2)], c, 2.4, 1.6)
    boss("matranh", 30, 34, matranh, 2)
    def quynho(b, i, u, da, danh): z = i % 2; c = "#c8503a"; [b.chi([(x, 24), (x, 31 - (z if x == 10 else 1 - z) * 2)], c, 3, 2.4) for x in (10, 18)]; b.e(14, 20, 8, 7, c); b.r(7, 23, 21, 26, "#d8963a"); b.e(14, 10, 9, 8, c); b.p([(6, 7), (3, 0), (10, 4)], "#2c2030"); b.p([(22, 7), (25, 0), (18, 4)], "#2c2030"); [b.e(x, 10, 2.2, 2.2, "#ffe14d") for x in (10, 18)]; [b.r(x, 10, x, 11, "#1d1a26") for x in (10, 18)]; b.r(9, 14, 19, 16, "#2a0e1c"); b.r(10, 14, 11, 15, "#ffffff"); b.r(17, 14, 18, 15, "#ffffff"); b.chi([(21, 18), (27, 13 + z * 3)], c, 2.6, 2); b.l([(27, 20), (28, 4)], "#8a94a8", 2)
    boss("quynho", 32, 34, quynho, 2)


# ---------------------------------------------------------------- canh vat
def ve_canh():
    r = random.Random(11); C, mix = V.C, V.mix
    def cong(b, i):                                           # cong da co sung va mat troi dong
        for x in (12, 68): b.p([(x - 8, 83), (x - 6, 26), (x + 6, 26), (x + 8, 83)], "#7a7890"); [b.l([(x - 7, y), (x + 7, y)], "#5a586e") for y in range(34, 82, 9)]; b.r(x - 10, 77, x + 10, 84, "#5a586e"); b.e(x, 48, 4, 5, "#d8a83a")
        b.p([(0, 26), (8, 13), (72, 13), (80, 26), (72, 30), (8, 30)], "#8a3a34"); b.p([(8, 13), (0, 2), (16, 12)], "#e0b04a"); b.p([(72, 13), (80, 2), (64, 12)], "#e0b04a"); b.r(8, 13, 72, 16, "#e0b04a"); b.r(24, 28, 56, 37, "#2a2233")
        b.e(40, 15, 11, 11, "#e0b04a"); b.e(40, 15, 7, 7, "#8a5a1c"); [b.l([(40, 15), (40 + math.cos(k * math.pi / 4) * 9, 15 + math.sin(k * math.pi / 4) * 9)], "#ffe08a") for k in range(8)]; b.e(40, 15, 3, 3, "#fff0b0")
        for k, c in enumerate(("#3a2a68", "#5a3a98", "#8a5ad0", "#c8a8ff")): b.e(40, 60, 20 - k * 5, 23 - k * 6, c)
        for k in range(10): g = k * .628 + i * .3; b.r(40 + math.cos(g) * (17 - k), 60 + math.sin(g) * (20 - k), 41 + math.cos(g) * (17 - k), 60 + math.sin(g) * (20 - k), "#f0e0ff")
        for x in (24, 56): b.p([(x - 2, 33), (x + 2, 33), (x, 39)], "#f4ead0")
    vat("congsan", 82, 86, cong, n=2); vat("congsanv", 82, 86, cong, [80, 8])
    # rung may
    def cayso(b, i):
        for k, (x, d) in enumerate(((20, -6), (30, 2), (38, 8))): b.chi([(28, 76), (x, 50), (x + d, 24)], ("#7a8a44", "#6a7a3c", "#8a9a50")[k], 2.6, 1.6); [b.l([(x + d * q, 72 - q * 48), (x + d * q + 3, 69 - q * 48)], "#d8d08a") for q in (.3, .5, .7, .9)]
        for X, Y in ((14, 24), (32, 20), (46, 28)):
            for k in range(7): g = math.radians(-190 + k * 34); x, y = X + math.cos(g) * 17, Y + math.sin(g) * 13; b.l([(X, Y), ((X + x) / 2, (Y + y) / 2 - 3), (x, y + 4)], ("#3f7a44", "#58984e", "#7ab85e")[k % 3], 3); b.l([(X, Y), (x, y + 4)], "#2f5a38")
    vat("maygai", 62, 80, cayso, [16, 8])
    def cuon(b, i): [b.g.arc([4 + k * 7, 4 + k % 2 * 6, 28 + k * 7, 28 + k % 2 * 4], 0, 360, fill=C(("#8a9a50", "#6a7a3c", "#a8b468")[k % 3]), width=2) for k in range(4)]; [b.p([(x, y), (x + 4, y - 3), (x + 3, y + 1)], "#e8e0a0") for x, y in ((8, 10), (18, 6), (30, 9), (42, 14), (12, 26), (34, 28))]; [b.e(x, 29, 5, 3, "#3f7a44") for x in (10, 24, 38)]
    vat("maycuon", 54, 34, cuon, [44, 10])
    def mieuho(b, i): b.r(4, 40, 57, 51, "#6a6a72"); b.r(8, 34, 53, 41, "#82828c"); b.p([(14, 34), (12, 16), (20, 6), (41, 6), (49, 16), (47, 34)], "#96929c"); b.p([(16, 11), (15, 1), (24, 7)], "#96929c"); b.p([(45, 11), (46, 1), (37, 7)], "#96929c"); [b.p([(30 + q * 3, 18), (30 + q * 13, 14), (30 + q * 11, 21)], "#e8a02a") for q in (-1, 1)]; b.p([(20, 25), (41, 25), (37, 33), (24, 33)], "#3a2a34"); [b.p([(x, 25), (x + 4, 25), (x + 2, 31)], "#f4ead0") for x in (21, 36)]; [b.r(26, y, 35, y, "#3a2a34") for y in (9, 12)]; b.e(12, 33, 4, 3, "#5f8a44"); b.e(50, 39, 6, 3, "#5f8a44"); [b.l([(x, 34), (x, 28)], "#c8302a") for x in (24, 30, 36)]
    vat("mieuho", 62, 54, mieuho, [56, 12])
    def xuong(b, i): b.e(12, 10, 8, 7, "#e8dcc0"); b.r(8, 14, 17, 19, "#e8dcc0"); b.e(9, 10, 2, 3, "#3a2a34"); b.e(15, 10, 2, 3, "#3a2a34"); [b.g.arc([20 + k * 6, 3, 34 + k * 6, 25], 180, 340, fill=C("#d8ccb0"), width=2) for k in range(3)]; b.l([(18, 20), (44, 18)], "#d8ccb0", 3)
    vat("xuong", 50, 24, xuong)
    # dam
    def duoc(b, i):
        for k, x in enumerate((8, 16, 25, 39, 48, 57)): b.g.arc([min(x, 33) - 1, 44, max(x, 33) + 1, 100], 180 if x < 33 else 270, 270 if x < 33 else 360, fill=C("#5a4436" if k % 2 else "#6e5442"), width=3); b.r(x - 1, 70, x + 1, 82, "#5a4436" if k % 2 else "#6e5442")
        b.p([(28, 30), (38, 30), (40, 58), (26, 58)], "#6e5442"); [b.e(x, y, R, R * .66, c) for x, y, R, c in ((16, 26, 15, "#2f5a4a"), (50, 26, 15, "#2f5a4a"), (33, 18, 19, "#3a6e54"), (24, 16, 12, "#4f8a62"), (44, 14, 11, "#4a8460"))]; [b.r(x, y, x + 1, y, "#8ab87a") for x, y in [(r.randint(8, 58), r.randint(6, 30)) for _ in range(26)] if b.im.getpixel((x, y))[3]]; [b.l([(x, 32), (x + 1, 46)], "#4f8a62", 2) for x in (14, 24, 46, 54)]
    vat("cayduoc", 68, 84, duoc, [52, 10])
    def lau(b, i): [(b.l([(x, 38), (x + d, y)], c, 2), b.e(x + d, y - 1, 2, 5, "#b8905a") if k % 2 else None) for k, (x, d, y, c) in enumerate(((5, -3, 14, "#6a8a4a"), (9, 1, 6, "#84a058"), (14, 3, 12, "#5a7a44"), (18, -1, 3, "#84a058"), (22, 4, 10, "#6a8a4a"), (27, 2, 16, "#5a7a44")))]
    vat("laudam", 34, 40, lau); vat("denca", 26, 46, lambda b, i: (b.r(11, 12, 14, 45, "#5a4436"), b.l([(12, 12), (20, 8)], "#5a4436", 2), b.e(20, 16, 5, 6, "#6affc8"), b.e(20, 16, 2.4, 3.4, "#e8fff4"), b.e(12, 43, 6, 2, "#3a6e54")), [12, 6])
    def thuyen(b, i): b.p([(0, 20), (12, 26), (58, 30), (70, 14), (62, 36), (14, 36)], "#6a4a38"); b.p([(4, 21), (14, 26), (56, 30), (66, 19), (58, 24), (16, 22)], "#3a2a2a"); [b.l([(x, 22), (x - 1, 34)], "#8a6448", 2) for x in (18, 30, 42, 54)]; b.l([(38, 24), (46, 0)], "#8a6448", 3); b.p([(45, 3), (46, 18), (30, 16)], "#a89a84"); b.e(20, 35, 9, 2, "#4f8a62")
    vat("thuyenmuc", 74, 40, thuyen, [62, 12])
    # hang
    def mang(b, i): [(b.p([(x - w, 47), (x - 1, 47 - h), (x + 1, 47 - h), (x + w, 47)], c), b.p([(x + 1, 47 - h), (x + w, 47), (x + w * .3, 47)], mix(C(c), (30, 20, 60), .3)), [b.l([(x - w * q, 47 - h * (1 - q)), (x + w * q, 47 - h * (1 - q) + 1)], "#9a90b0") for q in (.35, .6, .85)]) for x, w, h, c in ((10, 8, 26, "#665c80"), (36, 8, 22, "#6e6488"), (23, 10, 44, "#7a7096"))]
    vat("mangda", 48, 48, mang, [40, 9])
    def tinhthe(b, i): [(b.p([(x, y), (x + dx - 4, y - h + 6), (x + dx, y - h), (x + dx + 4, y - h + 6), (x + 7, y)], c), b.l([(x + 2, y - 2), (x + dx, y - h + 3)], "#fff0ff")) for x, y, dx, h, c in ((4, 33, -2, 20, "#c86ad8"), (22, 33, 6, 22, "#a85ad0"), (12, 34, 2, 33, "#e08aff"))]
    vat("tinhthe", 38, 36, tinhthe, [28, 7])
    def cotda(b, i): b.p([(4, 92), (12, 56), (8, 30), (2, 0), (45, 0), (39, 32), (36, 58), (43, 92)], "#6a6086"); b.p([(28, 0), (45, 0), (39, 32), (36, 58), (43, 92), (28, 92), (26, 40)], "#4e466a"); [b.l([(6 + k, y), (38 - k, y + 2)], "#8a80a6") for k, y in ((0, 12), (3, 26), (6, 44), (4, 60), (1, 76))]; [b.e(x, y, 3, 2, "#5ad8c0") for x, y in ((12, 70), (32, 82), (16, 34))]
    vat("cotnhu", 48, 94, cotda, [40, 10])
    def nam(b, i): [(b.r(x - 1, y, x + 1, 25, "#e8dcf0"), b.e(x, y, w, w * .6, c), b.r(x - 2, y - 1, x - 1, y - 1, "#ffffff")) for x, y, w, c in ((8, 14, 7, "#5ad8c0"), (20, 8, 8, "#4ac0d8"), (28, 17, 5, "#7af0d0"))]
    vat("namsang", 36, 27, nam)
    # dao san ho
    def sanho(c, c2, seed):
        def f(b, i):
            q = random.Random(seed)
            def nhanh(x, y, g, L, w):
                if L < 5: b.e(x, y, 2, 2, c2); return
                X, Y = x + math.cos(g) * L, y + math.sin(g) * L; b.chi([(x, y), (X, Y)], c, w, max(1.4, w * .75)); [nhanh(X, Y, g + d + q.uniform(-.15, .15), L * .74, w * .75) for d in (-.5, .45)]
            nhanh(24, 44, -1.57, 13, 4)
        return f
    vat("sanho1", 50, 46, sanho("#e8506a", "#ffb0b8", 2), [18, 7]); vat("sanho2", 50, 46, sanho("#e8a03a", "#ffe08a", 5), [18, 7]); vat("sanho3", 50, 46, sanho("#8a5ad0", "#d0b0ff", 9), [18, 7])
    def so(b, i): b.p([(2, 26), (6, 10), (16, 2), (26, 1), (36, 4), (44, 12), (46, 26)], "#e8c8d0"); [b.l([(24, 27), (x, y)], "#c898a8", 2) for x, y in ((6, 12), (14, 5), (24, 3), (34, 6), (43, 14))]; b.p([(1, 27), (47, 27), (42, 36), (24, 39), (6, 36)], "#d0a8b8"); b.r(5, 26, 43, 29, "#6a3a54"); b.e(24, 27, 5, 4, "#ffffff")
    vat("sokhong", 50, 42, so, [42, 9])
    def neo(b, i): b.l([(22, 4), (17, 46)], "#5a6474", 5); b.g.arc([2, 18, 38, 52], 10, 170, fill=C("#5a6474"), width=5); b.g.ellipse([17, 0, 27, 9], outline=C("#5a6474"), width=3); b.l([(12, 13), (31, 16)], "#7a4a34", 4); [b.e(x, y, 2.4, 2, "#c88a5a") for x, y in ((19, 26), (8, 40), (31, 42))]; b.e(12, 48, 8, 3, "#4fa08a")
    vat("moneo", 42, 52, neo, [30, 7])
    # thanh co
    def tuong(b, i): g = "#96725e"; b.p([(2, 57), (2, 22), (12, 22), (12, 14), (24, 14), (24, 20), (36, 24), (44, 34), (58, 36), (64, 46), (75, 48), (75, 57)], g); [b.r(x + (y // 7 % 2) * 5, y, x + 8 + (y // 7 % 2) * 5, y + 4, r.choice(("#a8806a", "#86624e", "#b48c74"))) for y in range(16, 56, 7) for x in range(3, 72, 11) if b.im.getpixel((min(75, x + 10), y))[3]]; [b.l([(x, y), (x - 1, y + 9), (x + 1, y + 17)], "#4f7a4a", 2) for x, y in ((8, 24), (20, 17), (40, 34))]; [b.e(x, y, 4, 2, "#6a9a54") for x, y in ((8, 23), (20, 16), (42, 33), (66, 47))]
    vat("tuongco", 78, 58, tuong, [74, 12])
    def cotco(b, i): b.r(3, 46, 27, 53, "#7a7080"); b.p([(7, 46), (7, 14), (12, 8), (17, 12), (23, 4), (23, 46)], "#a89ca8"); b.r(18, 10, 23, 46, "#84788a"); [b.l([(7, y), (23, y)], "#6a6072") for y in (18, 32)]; b.g.arc([8, 20, 22, 32], 200, 520, fill=C("#d8a83a"), width=2); b.l([(9, 14), (6, 28), (10, 42)], "#4f7a4a", 2)
    vat("cotco", 32, 56, cotco, [24, 9])
    def voida(b, i): b.r(4, 46, 47, 53, "#6a6072"); b.p([(8, 46), (8, 26), (14, 18), (38, 18), (45, 28), (45, 46), (36, 46), (34, 38), (18, 38), (17, 46)], "#94909c"); b.e(12, 18, 10, 11, "#a09ca8"); b.e(5, 17, 4, 7, "#84808e"); b.chi([(6, 24), (4, 34), (8, 40)], "#a09ca8", 3.4, 2.4); b.r(12, 15, 14, 16, "#1d1a26"); b.p([(8, 24), (3, 28), (9, 27)], "#e8e0d0"); b.r(20, 16, 34, 26, "#a83a3a"); b.r(20, 24, 34, 26, "#d8a83a"); [b.e(x, y, 4, 2, "#5f8a4a") for x, y in ((36, 19), (43, 44))]
    vat("voida", 52, 56, voida, [44, 9])
    vat("denma", 24, 44, lambda b, i: (b.r(9, 18, 13, 43, "#5a5468"), b.r(5, 38, 17, 43, "#46405a"), b.p([(4, 18), (18, 18), (15, 12), (7, 12)], "#5a5468"), b.e(11, 10, 5, 7, "#7a5aff"), b.e(11, 11, 3, 5, "#c8b0ff"), b.e(11, 12, 1.4, 2.6, "#ffffff")), [12, 6])
    # dinh may
    def cotngoc(b, i): b.r(3, 66, 31, 73, "#c8a03a"); b.r(8, 10, 26, 66, "#b8d8e8"); b.r(20, 10, 26, 66, "#8ab0cc"); b.r(4, 4, 30, 11, "#e0b84a"); [b.chi([(8, 60 - k * 14), (17, 55 - k * 14), (26, 50 - k * 14)], "#e8c860", 2.2, 2.2) for k in range(4)]; b.e(17, 3, 5, 3, "#fff0b0")
    vat("cotngoc", 36, 76, cotngoc, [28, 9])
    def trongsam(b, i): [b.l([(24, 26), (x, 46)], "#7a3a2a", 4) for x in (8, 40)]; b.e(24, 21, 20, 20, "#a8322a"); b.e(24, 21, 16, 16, "#f4e4c4"); [b.e(24 + math.cos(k * .785) * 18, 21 + math.sin(k * .785) * 18, 1.6, 1.6, "#ffd86a") for k in range(8)]; b.p([(27, 9), (17, 23), (23, 23), (20, 33), (32, 18), (25, 18)], "#4a78c8")
    vat("trongsam", 50, 50, trongsam, [36, 8])
    def maydong(b, i): [b.e(x, y, R, R * .62, c) for x, y, R, c in ((16, 24, 15, "#5a6090"), (48, 24, 15, "#5a6090"), (32, 18, 19, "#6e76a8"), (24, 16, 12, "#8a94c4"), (42, 14, 10, "#98a2d0"))]; b.p([(30, 27), (24, 37), (30, 36), (27, 45), (39, 33), (33, 33), (37, 27)], "#ffe14d")
    vat("maydong", 66, 48, maydong)
    def neu(b, i): b.l([(14, 83), (15, 30), (22, 4), (34, 2)], "#8ab05a", 3); [b.r(13, y, 16, y + 1, "#5a7a3a") for y in range(34, 82, 9)]; [b.l([(22, 6), (x, y)], "#6fa84a", 2) for x, y in ((12, 2), (30, 10), (36, 6))]; b.l([(34, 3), (34, 12)], "#c8302a"); b.e(34, 16, 5, 5, "#e8402a"); b.r(31, 21, 37, 22, "#ffd24a"); b.p([(16, 30), (32, 32), (32, 48), (16, 46)], "#e8a83a"); [b.l([(16, 30 + k * 5), (32, 32 + k * 5)], "#b86a2a") for k in (1, 2)]; b.e(14, 82, 7, 2, "#c8b48a")
    vat("cayneu", 44, 86, neu)
    # nut va dau tren man hinh
    b = B(22, 22); b.e(11, 11, 9, 9, "#e0b04a"); b.e(11, 11, 6.6, 6.6, "#7a2430"); b.p([(4, 6), (3, 0), (9, 4)], "#f4ead0"); b.p([(18, 6), (19, 0), (13, 4)], "#f4ead0"); b.p([(6, 9), (10, 11), (7, 12)], "#ffe14d"); b.p([(16, 9), (12, 11), (15, 12)], "#ffe14d"); b.r(7, 14, 15, 15, "#1d1a26"); b.r(8, 14, 9, 16, "#ffffff"); b.r(13, 14, 14, 16, "#ffffff"); V.save("i_san", V.outline(b.im))
    b = B(22, 22); b.p([(2, 11), (10, 4), (10, 8), (19, 8), (19, 19), (12, 19), (12, 14), (10, 14), (10, 18)], "#8fe08f"); V.save("i_ve", V.outline(b.im))


# ---------------------------------------------------------------- 6 ban do
def san_dau(m, x, y, rx, ry, cols, vien_, hoa=None):          # san dau boss: nen rieng, vong khac quanh mep
    d = np.hypot((m.X - x) / rx, (m.Y - y) / ry) + m.e / 420; m.paint(d < 1.05, (vien_,) * 3); m.paint(d < 1.0, cols); m.a[(d > .86) & (d < .885)] = V.C(vien_)[:3]
    if hoa:
        th = np.arctan2((m.Y - y) / ry, (m.X - x) / rx); m.a[(d > .9) & (d < .97) & (np.cos(th * 24) > .5)] = V.C(hoa)[:3]; q = (d < .3) & (np.abs(np.cos(th * 4)) * .16 + .12 > d); m.a[q] = (m.a[q] * .55 + np.array(V.C(hoa)[:3]) * .45).astype("uint8"); m.a[(d > .3) & (d < .322)] = V.C(hoa)[:3]
    return d


def xong(m, dau, canh, P, them, n, gap, tan=70, trong=()):
    """canh vat chi rai ngoai hai san, ngoai duong, ngoai bai quai"""
    A = [m.spots["sanboss0"], m.spots["sanboss1"]]
    ok = canh.copy()
    for p in P: ok &= m.line(p) > 34
    for x, y in A: ok &= ~((np.abs(m.X - x) < 250) & (m.Y > y - 138) & (m.Y < y + 158 + tan * .4))
    for p in m.packs: ok &= np.hypot(m.X - p["pos"][0], m.Y - p["pos"][1]) > 58
    ok &= np.hypot(m.X - dau[0], m.Y - dau[1]) > 74
    for x, y, q in trong: ok &= np.hypot(m.X - x, m.Y - y) > q
    ok = V.thoang(m, ok, P, tan); m.scatter(them, n, gap, ok)
    m.solid[:8] = m.solid[-8:] = True; m.solid[:, :8] = m.solid[:, -8:] = True
    V.maps.pop(m.id, None); m.done(dau); q = V.maps.pop(m.id); q["san"] = m.bac; q["troi"] = m.troi; san[m.id] = q


def bay(m, *ds): m.packs = [{"pos": [x, y], "waves": w} for x, y, w in ds]


def rung_may():
    m = V.Map("sanmay", "Rừng Mây Hổ Trành", 1120, 720, 501); m.bac = 0; m.troi = {"suong": 3, "quang": 3, "mua": 1}
    m.ground(("#2f5a3c", "#3a6a42", "#467a48", "#568a50")); m.tufts(2600, "#24482f", "#8ab862")
    P = [(80, 620), (250, 560), (360, 430), (330, 250)]; Q = [(360, 430), (560, 470), (800, 470)]; R = [(560, 470), (640, 300), (800, 160), (980, 170)]; c = ("#7a6a48", "#8a7850", "#9a885c")
    for p in (P, Q, R): m.path(p, 11, c, "#4a4a30")
    suoi = m.line([(520, -10), (500, 120), (590, 220), (500, 330), (470, 520), (560, 640), (540, 730)]) + m.e * .7; m.water(suoi < 13); qua = np.minimum(np.minimum(m.line(P), m.line(Q)), m.line(R)) < 17; m.solid[qua] = False; m.paint(qua & (suoi < 18), ("#8a6a44", "#9a7a50", "#a8885a"))
    for x, y in ((480, 455), (578, 420)): pass
    m.spots = {"sanboss0": [330, 230], "sanboss1": [810, 480], "congsan": [70, 560]}
    san_dau(m, 330, 230, 172, 96, ("#6a5a3c", "#786646", "#867452"), "#3a3a28", "#c8a860"); san_dau(m, 810, 480, 178, 98, ("#8a7a4c", "#9a8856", "#a89662"), "#4a4028", "#e08a2e")
    bay(m, (640, 640, [["khi", "khi"], ["ran", "khi", "ran"]]), (690, 230, [["ho"], ["ran", "ran", "ho"]]), (1000, 180, [["ho", "ran"], ["ho", "ho"]]), (120, 400, [["ran", "ran"], ["khi", "ran", "khi"]]))
    m.prop("congsanv", 70, 548); m.prop("mieuho", 810, 366); m.prop("mieuho", 330, 122); [m.prop("xuong", x, y) for x, y in ((700, 420), (930, 425), (905, 548), (230, 180), (420, 290))]
    ok = suoi > 26; m.flowers(26, ok & (m.line(Q) > 30)); xong(m, [95, 610], ok, (P, Q, R), ["maygai", "tre1", "maygai", "tre2", "maycuon", "nhu1", "maygai", "bui"], 74, 46)


def dam_lay():
    m = V.Map("sandam", "Đầm Ma Da", 1160, 720, 521); m.bac = 1; m.troi = {"suong": 4, "mua": 3, "quang": 2}
    m.ground(("#3a4a38", "#45563e", "#526446", "#617250")); V.dem_troi(m, .12); m.tufts(2200, "#2a3a34", "#9aa868")
    P = [(1080, 620), (930, 590), (800, 480), (840, 250)]; Q = [(800, 480), (560, 520), (330, 480)]; R = [(330, 480), (200, 320), (330, 170), (540, 170)]; g = np.minimum.reduce([m.line(p) for p in (P, Q, R, [(600, 516), (650, 610)])])
    bo = np.minimum.reduce([np.hypot((m.X - x) / a, (m.Y - y) / b) for x, y, a, b in ((840, 230, 222, 132), (330, 500, 226, 134), (1060, 610, 90, 70), (550, 170, 100, 74), (190, 230, 90, 74), (640, 610, 96, 60))]) + m.e / 160
    dat = (bo < 1) | (g + m.e < 26); m.water(~dat, False)
    w = V.tones(m.f * .5 + m.n * .5, ("#24464a", "#2c5454", "#36625e"), (.42, .62)); m.a[~dat] = w[~dat]; up = np.roll(dat, 5, 0) & ~dat; m.a[up] = V.C("#1a3034")[:3]; m.a[np.roll(dat, 6, 0) & ~np.roll(dat, 5, 0) & ~dat] = V.C("#7aa88a")[:3]
    r = m.rnd; im = Image.fromarray(m.a); d = ImageDraw.Draw(im)
    for _ in range(170):                                      # beo va hoa sung tren mat nuoc
        x, y = r.randrange(20, 1140), r.randrange(20, 700)
        if not dat[max(0, y - 12):y + 12, max(0, x - 14):x + 14].any(): d.pieslice([x - 7, y - 4, x + 7, y + 4], 20, 335, fill=V.C(r.choice(("#4f8a5a", "#3f7a52", "#66a064")))[:3]); r.random() < .3 and d.ellipse([x - 2, y - 4, x + 2, y - 1], fill=V.C("#f0a8c8")[:3])
    m.a = np.array(im); m.paint(g < 11, ("#6a5a48", "#786650", "#86745a"))
    m.spots = {"sanboss0": [840, 230], "sanboss1": [330, 500], "congsan": [1090, 580]}
    san_dau(m, 840, 230, 180, 98, ("#4a6a62", "#557870", "#61867c"), "#24403c", "#8ae0c8"); san_dau(m, 330, 500, 184, 100, ("#7a6a4a", "#887654", "#968460"), "#40382c", "#c8c48a")
    for x, y, a in ((760, 200, 16), (920, 262, 20), (884, 180, 12)): q = np.hypot((m.X - x) / a, (m.Y - y) / a * 1.8) < 1; m.a[q] = V.C("#3a7a7e")[:3]
    bay(m, (560, 170, [["luong", "matroi"], ["luong", "luong"]]), (190, 240, [["matroi", "matroi"], ["matroi", "luong", "matroi"]]), (640, 600, [["tom", "tom"], ["tom", "luong", "tom"]]))
    m.prop("congsanv", 1090, 570); [m.prop("denca", x, y) for x, y in ((690, 330), (985, 322), (170, 410), (490, 420), (860, 560), (440, 180))]; m.prop("thuyenmuc", 700, 160); m.prop("thuyenmuc", 200, 600)
    xong(m, [1050, 620], (bo < .93), (P, Q, R), ["laudam", "cayduoc", "laudam", "da2"], 46, 34, 60)
    for _ in range(46):                                       # duoc moc duoi nuoc, chi de nhin
        x, y = r.randrange(40, 1120), r.randrange(80, 700)
        if not dat[max(0, y - 90):y + 8, max(0, x - 40):x + 40].any(): san["sandam"]["props"].append(["cayduoc" if r.random() < .6 else "laudam", x, y])


def hang_ho():
    m = V.Map("sanhang", "Hang Xác Cáo", 1120, 740, 541); m.bac = 2; m.troi = {"quang": 1}
    P = [(560, 680), (560, 540), (400, 440), (290, 270)]; Q = [(560, 540), (740, 460), (830, 280)]; R = [(290, 270), (460, 130), (640, 130), (830, 280)]
    tr = np.minimum.reduce([np.hypot((m.X - x) / a, (m.Y - y) / b) for x, y, a, b in ((290, 270, 246, 150), (830, 280, 248, 154), (560, 660, 110, 70), (560, 500, 120, 80), (560, 130, 150, 76), (930, 580, 130, 90), (190, 560, 130, 90))]) + m.e / 170
    g = np.minimum.reduce([m.line(p) for p in (P, Q, R, [(560, 540), (930, 580)], [(560, 540), (190, 560)])]) + m.e; ins = (tr < 1) | (g < 30)
    m.a = V.tones(m.n * .7 + m.f * .3, ("#120e1e", "#181228", "#1e1830"), (.45, .65)); sm = V.Map("x", "", 1120, 740, 542); sm.ground(("#4a4460", "#544e6c", "#605a7a", "#6e6888")); m.cliff(ins, 24, ("#2c2640", "#3a3352", "#4a4266")); m.a[ins] = sm.a[ins]; m.solid |= ~ins
    m.tufts(700, "#3a3450", "#8a84a8", ins)
    for p in (P, Q, R): m.paint((m.line(p) + m.e * .6 < 11) & ins, ("#6e6684", "#7c7492", "#8a82a0"))
    d = np.hypot((m.X - 830) / 1.75, m.Y - 280) + m.e * .5; gr = V.Map("y", "", 1120, 740, 543); gr.ground(V.GRASS); m.a[(d < 118) & ins] = gr.a[(d < 118) & ins]; m.tufts(900, "#3c7440", "#a8d878", (d < 112) & ins)
    m.spots = {"sanboss0": [290, 270], "sanboss1": [830, 285], "congsan": [500, 640]}
    san_dau(m, 290, 270, 178, 98, ("#6a5478", "#785f86", "#866c94"), "#342848", "#ff9a5a"); san_dau(m, 830, 285, 180, 98, ("#5a7a4a", "#688a52", "#789a5e"), "#2f4a30", "#d8e8a0")
    k = np.clip(1 - np.hypot((m.X - 830) / 1.9, m.Y - 285) / 150, 0, 1)[..., None] * .3; m.a = (m.a * (1 - k) + np.array([255, 246, 190]) * k).astype("uint8")       # gieng troi roi nang
    for x in (720, 800, 880): q = (np.abs(m.X - x + (m.Y - 100) * .28) < 13) & (m.Y > 130) & (m.Y < 390) & ins; m.a[q] = (m.a[q] * .86 + np.array([255, 248, 200]) * .14).astype("uint8")
    bay(m, (930, 580, [["quyhang", "dacon"], ["quyhang", "quyhang"]]), (190, 560, [["dacon", "dacon", "dalan"], ["quyhang", "dalan"]]), (560, 130, [["quyhang", "quyhang"], ["dalan", "quyhang", "quyhang"]]))
    m.prop("congsanv", 500, 634); [m.prop("tinhthe", x, y) for x, y in ((130, 190), (450, 190), (120, 370), (455, 372), (560, 420), (640, 600))]; [m.prop("cotnhu", x, y) for x, y in ((420, 560), (690, 560), (60 + 20, 300), (560, 330))]
    xong(m, [560, 670], ins & np.roll(ins, 26, 0) & np.roll(ins, -10, 0) & np.roll(ins, 22, 1) & np.roll(ins, -22, 1), (P, Q, R), ["mangda", "namsang", "mangda", "da2", "namsang"], 44, 36, 30)


def dao_san_ho():
    m = V.Map("sandao", "Đảo San Hô Đỏ", 1160, 740, 561); m.bac = 3; m.troi = {"quang": 3, "gio": 3, "mua": 1, "nang": 1}
    P = [(580, 660), (580, 480), (330, 420), (310, 270)]; Q = [(580, 480), (820, 460), (850, 300)]; R = [(310, 270), (560, 160), (850, 300)]
    bo = np.minimum.reduce([np.hypot((m.X - x) / a, (m.Y - y) / b) for x, y, a, b in ((310, 280, 250, 160), (850, 300, 254, 164), (580, 650, 120, 74), (580, 480, 170, 90), (570, 165, 130, 80), (960, 580, 110, 74), (190, 560, 110, 74))]) + m.e / 150
    g = np.minimum.reduce([m.line(p) for p in (P, Q, R, [(820, 460), (960, 580)], [(330, 420), (190, 560)])]) + m.e; dat = (bo < 1) | (g < 28); n = m.n * .6 + m.f * .4
    m.a = V.tones(n, ("#1f7aa8", "#2a8cb8", "#38a0c4"), (.42, .6)); can = (bo < 1.22) | (g < 52); t = V.tones(n, ("#3ab0c4", "#52c4cc", "#74d8d4"), (.42, .6)); m.a[can] = t[can]; bot = (bo < 1.05) | (g < 34); m.a[bot] = V.C("#e8fbf4")[:3]
    t = V.tones(m.n * .6 + m.f * .4, ("#e4cc94", "#ecd8a4", "#f4e4b8"), (.42, .62)); m.a[dat] = t[dat]; m.solid |= ~dat; r = m.rnd; im = Image.fromarray(m.a); d = ImageDraw.Draw(im)
    for _ in range(330):                                      # san ho mo mo duoi nuoc
        x, y = r.randrange(10, 1150), r.randrange(10, 730)
        if can[y, x] and not bot[max(0, y - 8):y + 8, max(0, x - 8):x + 8].any(): c = V.mix(V.C(r.choice(("#e8506a", "#e8a03a", "#8a5ad0", "#ff8a9a"))), V.C("#3ab0c4"), .45)[:3]; [d.ellipse([x + k * 4 - 3, y - abs(k) - 2, x + k * 4 + 2, y - abs(k) + 3], fill=c) for k in (-1, 0, 1)]
    for _ in range(260):
        x, y = r.randrange(4, 1140), r.randrange(4, 730)
        if not bot[y, x]: d.line([(x, y), (x + r.randint(4, 9), y)], fill=V.C("#a8e8f0")[:3])
        elif dat[y, x]: d.point([(x, y), (x + 1, y)], fill=V.C(r.choice(("#c8a870", "#ff9a8a", "#ffffff")))[:3])
    m.a = np.array(im); m.spots = {"sanboss0": [310, 280], "sanboss1": [850, 300], "congsan": [520, 630]}
    san_dau(m, 310, 280, 180, 100, ("#a8d4c8", "#b8e0d2", "#c8ecdc"), "#4a9a98", "#e8506a"); san_dau(m, 850, 300, 182, 100, ("#c8a078", "#d4ae84", "#e0bc92"), "#8a5a44", "#d8401f")
    bay(m, (960, 575, [["tom", "tom"], ["thuytoc", "tom", "tom"]]), (190, 555, [["haiau", "haiau"], ["haiau", "haiau", "tom"]]), (570, 160, [["songdu", "songdu"], ["thuytoc", "songdu", "songdu"]]))
    m.prop("congsanv", 520, 624); [m.prop("moneo", x, y) for x, y in ((650, 420), (1040, 250))]; [m.prop("sokhong", x, y) for x, y in ((120, 330), (520, 420), (700, 640))]; m.prop("thuyenmuc", 850, 172)
    xong(m, [580, 655], bo < .9, (P, Q, R), ["sanho1", "sanho2", "dua", "sanho3", "da2", "dua"], 46, 38, 60)
    q = san["sandao"]["props"]
    for _ in range(80):
        x, y = r.randrange(20, 1140), r.randrange(50, 730)
        if can[y, x] and not dat[max(0, y - 44):y + 6, max(0, x - 24):x + 24].any(): q.append([r.choice(("sanho1", "sanho2", "sanho3")), x, y])


def thanh_co():
    m = V.Map("santhanh", "Thành Cổ Hồn Binh", 1200, 740, 581); m.bac = 4; m.troi = {"suong": 3, "quang": 3, "gio": 1}
    m.ground(("#4a4a4e", "#56545a", "#626068", "#706e76")); V.dem_troi(m, .26); m.tufts(1900, "#34403c", "#7a9a78")
    P = [(600, 670), (600, 440), (340, 400), (320, 270)]; Q = [(600, 440), (860, 430), (880, 270)]; R = [(600, 440), (600, 140)]
    for p in (P, Q, R): m.path(p, 15, ("#6e6672", "#7c7480", "#8a828e"), "#3a3648")
    for p in (P, Q, R):                                       # lat gach
        q = m.line(p) < 14; k = ((m.Y.astype(int) % 12) == 0) | (((m.X.astype(int) + (m.Y // 12).astype(int) % 2 * 9) % 18) == 0); m.a[q & k] = (m.a[q & k] * .8).astype("uint8")
    hao = np.maximum(np.abs(m.X - 600) - 572, np.abs(m.Y - 370) - 345); 
    m.spots = {"sanboss0": [320, 270], "sanboss1": [880, 270], "congsan": [530, 640]}
    for x, c, h in ((320, ("#6a6a60", "#78786a", "#868676"), "#b8c8a8"), (880, ("#6a5474", "#785f82", "#866c90"), "#d8a83a")):
        san_dau(m, x, 270, 184, 102, c, "#302a40", h); d = np.hypot((m.X - x) / 184, (m.Y - 270) / 102); k = ((m.Y.astype(int) % 22) == 0) | (((m.X.astype(int) + (m.Y // 22).astype(int) % 2 * 16) % 32) == 0); q = k & (d < .84) & (d > .34); m.a[q] = (m.a[q] * .84).astype("uint8")
    bay(m, (600, 150, [["linhan", "ambinh"], ["linhan", "ambinh", "ambinh"]]), (180, 580, [["hondoi", "hondoi"], ["ambinh", "hondoi", "ambinh"]]), (1010, 580, [["quytrao", "linhan"], ["quytrao", "quytrao", "hondoi"]]))
    [m.prop("tuongco", x, 74) for x in range(70, 1160, 84) if abs(x - 600) > 60]; [m.prop("tuongco", x, 712) for x in range(60, 1180, 90) if abs(x - 600) > 80]
    m.prop("congsanv", 530, 634); [m.prop("cotco", x, y) for x, y in ((100, 200), (100, 340), (545, 240), (545, 340), (655, 240), (655, 340), (1100, 200), (1100, 340))]; [m.prop("voida", x, y) for x, y in ((520, 500), (690, 500))]; [m.prop("denma", x, y) for x, y in ((440, 420), (240, 420), (780, 420), (980, 420), (560, 560), (650, 590))]
    xong(m, [600, 660], (m.Y > 130) & (m.Y < 640), (P, Q, R), ["cotco", "kho1d", "tuongco", "da2", "bingan1", "kho2d", "bialang"], 34, 50, 56)


def dinh_may():
    m = V.Map("sandinh", "Đỉnh Mây Sấm", 1160, 740, 601); m.bac = 5; m.troi = {"dong": 4, "gio": 2, "quang": 2}; e = m.e / 190
    P = [(580, 660), (580, 520), (330, 440), (300, 280)]; Q = [(580, 520), (830, 450), (860, 280)]; R = [(300, 280), (580, 170), (860, 280)]
    isl = np.minimum.reduce([np.hypot((m.X - x) / a, (m.Y - y) / b) for x, y, a, b in ((300, 285, 246, 152), (860, 285, 248, 154), (580, 650, 116, 66), (580, 165, 128, 78), (970, 590, 110, 72), (180, 580, 110, 72))]) + e < 1
    br = np.minimum.reduce([m.line(p) for p in (P, Q, R, [(830, 450), (970, 590)], [(330, 440), (180, 580)])]) + m.e * .6 < 24; ins = isl | br
    k = np.clip(m.Y / 740, 0, 1)[..., None]; m.a = V.tones(m.n * .7 + m.f * .3, ("#3a3a78", "#4c4e92", "#666cb0", "#8a94cc"), (.4, .56, .7)); m.a = (m.a * (1 - k * .25) + np.array([255, 150, 140]) * k * .25).astype("uint8")
    m.cliff(ins, 30, ("#4a4470", "#5e5888", "#7a74a4")); ng = V.tones(m.n * .5 + m.f * .5, ("#a8b8d4", "#b8c8e0", "#ccd8ec"), (.42, .62)); m.a[isl] = ng[isl]; cl = V.tones(m.f, ("#d8def4", "#e8ecfa", "#f8faff"), (.4, .7)); m.a[br & ~isl] = cl[br & ~isl]; m.solid |= ~ins
    s = isl & (((m.Y.astype(int) % 24) == 0) | (((m.X.astype(int) + (m.Y // 24).astype(int) % 2 * 18) % 36) == 0)); m.a[s] = (m.a[s] * .88).astype("uint8")
    m.spots = {"sanboss0": [300, 285], "sanboss1": [860, 285], "congsan": [520, 634]}
    san_dau(m, 300, 285, 182, 100, ("#7a90c8", "#889ed4", "#98aee0"), "#3a4684", "#ffd23f"); san_dau(m, 860, 285, 184, 102, ("#8a4a58", "#985462", "#a8606c"), "#401a30", "#ffc83a")
    bay(m, (580, 160, [["tphuong", "thu5"], ["cungky", "tphuong"]]), (970, 585, [["cungky", "cungky"], ["thu5", "cungky", "thu5"]]), (180, 575, [["saoroi", "saoroi"], ["saoroi", "tphuong", "saoroi"]]))
    m.prop("congsanv", 520, 628); [m.prop("cotngoc", x, y) for x, y in ((90, 210), (90, 380), (510, 380), (650, 380), (1066, 210), (1066, 380), (490, 120), (670, 120))]; [m.prop("trongsam", x, y) for x, y in ((180, 170), (420, 170))]; m.prop("cayneu", 1040, 160); m.prop("cayneu", 700, 160)
    xong(m, [580, 655], isl & np.roll(isl, 26, 0) & np.roll(isl, -12, 0) & np.roll(isl, 16, 1) & np.roll(isl, -16, 1), (P, Q, R), ["may1", "maydong", "da2", "may2"], 26, 40, 40)
    r = m.rnd; q = san["sandinh"]["props"]
    for _ in range(60):
        x, y = r.randrange(30, 1130), r.randrange(50, 736)
        if not ins[max(0, y - 52):y + 34, max(0, x - 36):x + 36].any(): q.append([r.choice(("maydong", "may1", "may2")), x, y])


def tat_ca(v):
    global V
    class _: pass
    V = _(); V.__dict__ = v
    ve_boss(); ve_canh()
    for f in (rung_may, dam_lay, hang_ho, dao_san_ho, thanh_co, dinh_may): f()
    return san
