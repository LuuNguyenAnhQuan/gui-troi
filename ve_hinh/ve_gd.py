# Hinh cho giao dien: man hinh dau, khung go/dong/giay, nut tron, thanh boss, vat dong trong the gioi (nuoc, co, may, chim).
# ve.py goi: ve_gd.nuoc(map, mask) trong Map.water, ve_gd.xong(map, maps) cuoi Map.done, ve_gd.ve(save, sheet) mot lan.
import math, os, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "game_hd", "hinh")
INK = (29, 26, 38, 255)
def C(h, a=255): h = h.lstrip("#"); return (int(h[:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)
def tron(a, b, k): return tuple(int(a[i] + (b[i] - a[i]) * k) for i in range(3)) + (255,)
def moi(w, h): im = Image.new("RGBA", (w, h)); return im, ImageDraw.Draw(im)
def vien(im, col=INK, cheo=False):
    a = np.array(im); m = a[..., 3] > 100; g = np.zeros_like(m); g[1:] |= m[:-1]; g[:-1] |= m[1:]; g[:, 1:] |= m[:, :-1]; g[:, :-1] |= m[:, 1:]
    if cheo: g[1:, 1:] |= m[:-1, :-1]; g[:-1, :-1] |= m[1:, 1:]; g[1:, :-1] |= m[:-1, 1:]; g[:-1, 1:] |= m[1:, :-1]
    a[g & ~m] = col; return Image.fromarray(a)
DO1, DO2, DO3, DO4 = C("#fff0b8"), C("#e8b84e"), C("#b27c2c"), C("#6e471c")      # dong: sang -> toi
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16 - .47

# ---------------- khung 9 manh ----------------
def _goc(g, x, y, dx, dy):                                       # mieng dong o goc, hoa van xoan
    P = lambda a, b: (x + dx * a, y + dy * b)
    for a in range(12):
        for b in range(12):
            if a + b < 15 and not (a == 0 and b == 0): g.point(P(a, b), DO3)
    for a in range(11): g.point(P(a, 1), DO2); g.point(P(1, a), DO2)
    for a, b in ((3, 3), (4, 3), (5, 3), (6, 3), (7, 4), (7, 5), (7, 6), (6, 7), (5, 7), (4, 6), (4, 5), (5, 5), (3, 4), (3, 5), (3, 6), (3, 7), (3, 8), (8, 3), (9, 3)): g.point(P(a, b), DO1)
    for a, b in ((8, 4), (8, 5), (8, 6), (7, 7), (6, 8), (5, 8), (4, 8), (4, 4), (5, 4), (6, 4), (4, 7), (5, 6), (6, 5), (6, 6)): g.point(P(a, b), DO4)
    for a in range(12): b = 14 - a; b < 12 and g.point(P(a, b), DO1 if a % 2 else DO2)
def khung_go(than="#2a2030", go=("#8e5c32", "#77482a", "#5d3622"), goc=True):
    n = 48; im, g = moi(n, n); r = random.Random(3)
    g.rectangle([0, 0, n - 1, n - 1], fill=INK); g.rectangle([1, 1, n - 2, n - 2], fill=DO3); g.line([1, 1, n - 2, 1], fill=DO1); g.line([1, 1, 1, n - 2], fill=DO2)
    for i in range(2, 7): g.rectangle([i, i, n - 1 - i, n - 1 - i], outline=C(go[0] if i == 2 else go[2] if i == 6 else go[1]))
    for _ in range(16):
        a = r.randrange(12, 36); b = r.randrange(3, 6); L = r.randrange(2, 6)
        for x, y, u, v in ((a, b, 1, 0), (a, n - 1 - b, 1, 0), (b, a, 0, 1), (n - 1 - b, a, 0, 1)): g.line([x, y, x + u * L, y + v * L], fill=C(go[2]))
    g.rectangle([7, 7, n - 8, n - 8], fill=DO4); g.rectangle([8, 8, n - 9, n - 9], fill=INK); g.rectangle([9, 9, n - 10, n - 10], fill=C(than)); t = tron(C(than), (0, 0, 0), .3)
    g.line([9, 9, n - 10, 9], fill=t); g.line([9, 9, 9, n - 10], fill=t); g.line([9, 10, n - 10, 10], fill=tron(C(than), (0, 0, 0), .15))
    if goc:
        for x, y, dx, dy in ((0, 0, 1, 1), (n - 1, 0, -1, 1), (0, n - 1, 1, -1), (n - 1, n - 1, -1, -1)): g.rectangle(sorted([x, x + dx * 1])[:1] + sorted([y, y + dy])[:1] + sorted([x, x + dx])[1:] + sorted([y, y + dy])[1:], fill=(0, 0, 0, 0)); _goc(g, x, y, dx, dy)
        a = np.array(im); im = Image.fromarray(a)
        im = vien(im)
    return im
def khung_giay():
    n = 32; im, g = moi(n, n); r = random.Random(5); g.rectangle([1, 1, n - 2, n - 2], fill=C("#f4e4bf")); a = np.array(im)
    g.rectangle([1, 1, n - 2, n - 2], outline=C("#c89a56")); g.rectangle([2, 2, n - 3, n - 3], outline=C("#e2c68c"))
    for x, y in ((1, 1), (n - 2, 1), (1, n - 2), (n - 2, n - 2)): g.point((x, y), (0, 0, 0, 0))
    for _ in range(5): t = r.randrange(8, 24); g.point((t, 1), C("#e2c68c")); g.point((1, t), C("#e2c68c")); g.point((n - 2, 31 - t), C("#a87a3e")); g.point((31 - t, n - 2), C("#a87a3e"))
    return vien(im, C("#4a2f1c"))
def khung_den():                                                 # nen toi mong cho HUD
    n = 24; im, g = moi(n, n); g.rectangle([1, 1, n - 2, n - 2], fill=C("#231b2c", 226)); g.rectangle([1, 1, n - 2, n - 2], outline=C("#a8783a")); g.line([2, 1, n - 3, 1], fill=C("#f0c868")); g.rectangle([2, 2, n - 3, n - 3], outline=C("#171220", 235))
    for x, y, dx, dy in ((1, 1, 1, 1), (n - 2, 1, -1, 1), (1, n - 2, 1, -1), (n - 2, n - 2, -1, -1)): g.point((x, y), (0, 0, 0, 0)); g.point((x + dx, y + dy), C("#ffe9a8")); g.point((x + 2 * dx, y + dy), DO2); g.point((x + dx, y + 2 * dy), DO2)
    return vien(im)
def nut(than, bam=False, tat=False, rong=24, cao=20):
    im, g = moi(rong, cao); c = C(than); d = (DO3, DO4, DO4) if tat else (DO1, DO2, DO3)
    for y in range(cao):
        k = y / (cao - 1); f = tron(c, (255, 246, 214), .30 * (1 - k * 2.4)) if k < .42 and not bam else tron(c, (12, 6, 30), .34 * (k - .3)) if not bam else tron(c, (12, 6, 30), .3 * (1 - k)); g.line([2, y, rong - 3, y], fill=f)
    g.rectangle([1, 1, rong - 2, cao - 2], outline=d[1]); g.line([2, 1, rong - 3, 1], fill=d[0] if not bam else d[2]); g.line([1, cao - 2, rong - 2, cao - 2], fill=d[2] if not bam else d[0])
    g.rectangle([2, 2, rong - 3, cao - 3], outline=tron(c, (8, 4, 20), .45));  g.line([3, 3, rong - 4, 3], fill=tron(c, (255, 255, 240), .1 if bam or tat else .42))
    a = np.array(im); a[0] = a[-1] = 0; a[:, 0] = a[:, -1] = 0; im = Image.fromarray(a); g = ImageDraw.Draw(im)
    for x, y, dx, dy in ((1, 1, 1, 1), (rong - 2, 1, -1, 1), (1, cao - 2, 1, -1), (rong - 2, cao - 2, -1, -1)):
        for p in ((0, 0), (1, 0), (0, 1)): g.point((x + dx * p[0], y + dy * p[1]), (0, 0, 0, 0))
        g.point((x + dx, y + dy), d[1]); g.point((x + 2 * dx, y + 2 * dy), d[0]); g.point((x + 2 * dx, y + dy), d[1]); g.point((x + dx, y + 2 * dy), d[1])
    return vien(im)
def nut_to(than, sang=False, bam=False):                          # nut man dau: hai dau co moc xoan
    w, h = 64, 24; im = nut(than, bam, False, w, h); g = ImageDraw.Draw(im); s = DO1 if sang else DO2
    for d in (1, -1):
        X = (lambda a: a) if d > 0 else (lambda a: w - 1 - a)
        for a, b in ((6, 11), (6, 12), (7, 10), (8, 9), (9, 9), (10, 10), (10, 11), (9, 12), (8, 11), (7, 13), (8, 14), (9, 14), (10, 14), (11, 14), (12, 13), (13, 12), (14, 11), (15, 11), (12, 9), (13, 10)): g.point((X(a), b), s)
        for a, b in ((17, 11), (19, 11)): g.point((X(a), b), DO3)
    return im
# ---------------- nut tron, thanh ----------------
def nut_tron(r, trong=False, bam=False, to=False):
    n = 2 * r + 5; c = r + 2; Y, X = np.mgrid[0:n, 0:n]; d = np.hypot(X - c, Y - c); g = (X - c + Y - c) / (r * 1.42); im = np.zeros((n, n, 4), "uint8")
    def to_(m, col): im[m] = col
    to_(np.hypot(X - c, Y - c - 1.6) <= r + .4, (14, 10, 26, 150)); to_(d <= r + .4, INK)
    v = -g if not bam else g; vanh = (d <= r - .6) & (d > r - 4.4); to_(vanh, DO3); to_(vanh & (v > .28), DO2); to_(vanh & (v > .72), DO1); to_(vanh & (v < -.55), DO4)
    to_((d <= r - 4.4) & (d > r - 5.5), INK); lo = ("#3d5cae", "#33509a", "#2b4384", "#24376e") if not bam else ("#2a3f7c", "#30498e", "#3a5aa8", "#4668bc")
    if trong: lo = ("#7a4a2a", "#6a3f26", "#583320", "#46281a") if not bam else ("#583320", "#6a3f26", "#7a4a2a", "#8a5630")
    k = np.clip((Y - c) / r * .5 + .5 + BAYER[Y % 4, X % 4] * .22, 0, .999); trg = d <= r - 5.5
    for i in range(4): to_(trg & (k * 4 >= i), C(lo[i]))
    s = (np.hypot((X - c) / 1.0, (Y - c + r * .52) / .42) < r * .56) & trg
    if not bam: im[s] = (im[s].astype(int) * .78 + np.array([255, 255, 255, 255]) * .22).astype("uint8")
    if to:                                                       # khac vach quanh vanh nhu mat trong
        for i in range(24):
            a = math.tau * i / 24; x, y = int(round(c + math.cos(a) * (r - 2.4))), int(round(c + math.sin(a) * (r - 2.4))); im[y, x] = DO4
    return Image.fromarray(im)
def sao_trong(n=19, canh=8):                                      # mat trong nho o dau thanh boss
    c = n // 2; Y, X = np.mgrid[0:n, 0:n]; d = np.hypot(X - c, Y - c); a = np.arctan2(Y - c, X - c); im = np.zeros((n, n, 4), "uint8"); im[d <= c + .3] = INK; im[d <= c - .8] = DO3; im[(d <= c - .8) & (X + Y < 2 * c - 3)] = DO2; im[d <= c - 2.6] = C("#5a2a22"); s = d < (c - 3) * (.45 + .55 * np.abs(np.cos(a * canh / 2)) ** 3); im[s] = DO2; im[d < 2.2] = DO1; return Image.fromarray(im)
def khung_boss():
    w, h = 254, 26; im, g = moi(w, h); y0, y1 = 8, 19
    g.rectangle([14, y0, w - 15, y1], fill=DO3); g.line([14, y0, w - 15, y0], fill=DO1); g.line([14, y0 + 1, w - 15, y0 + 1], fill=DO2); g.line([14, y1, w - 15, y1], fill=DO4); g.rectangle([16, y0 + 2, w - 17, y1 - 2], fill=INK); g.rectangle([17, y0 + 3, w - 18, y1 - 3], fill=(0, 0, 0, 0))
    for x in range(27, w - 24, 25): g.point((x, y0), DO4); g.point((x, y1), DO1)
    for d in (1, -1):                                             # canh chim lac cup ve hai dau
        X = (lambda a: a) if d > 0 else (lambda a: w - 1 - a)
        g.polygon([(X(19), y0), (X(26), y0 - 5), (X(40), y0 - 4), (X(31), y0 - 2), (X(46), y0 - 1), (X(46), y0)], fill=DO2); g.line([(X(19), y0), (X(26), y0 - 5), (X(40), y0 - 4)], fill=DO1); g.polygon([(X(19), y1), (X(26), y1 + 4), (X(38), y1 + 3), (X(46), y1)], fill=DO3)
    m = w // 2; g.polygon([(m - 13, y0), (m - 6, y0 - 4), (m, y0 - 7), (m + 5, y0 - 4), (m + 12, y0)], fill=DO2); g.line([(m - 13, y0), (m - 6, y0 - 4), (m, y0 - 7), (m + 5, y0 - 4), (m + 12, y0)], fill=DO1); g.rectangle([m - 2, y0 - 4, m + 1, y0 - 1], fill=C("#d0402e")); g.point((m - 2, y0 - 4), C("#ffb0a0")); g.polygon([(m - 8, y1), (m, y1 + 4), (m + 7, y1)], fill=DO3)
    im = vien(im); s = sao_trong(23); im.alpha_composite(s, (1, 2)); im.alpha_composite(s, (w - 24, 2)); return im
def khung_mat():
    n = 36; im, g = moi(n, n); g.rectangle([1, 1, n - 2, n - 2], fill=DO3); g.line([1, 1, n - 2, 1], fill=DO1); g.line([1, 1, 1, n - 2], fill=DO1); g.rectangle([2, 2, n - 3, n - 3], outline=DO2); g.line([2, n - 2, n - 2, n - 2], fill=DO4); g.line([n - 2, 2, n - 2, n - 2], fill=DO4); g.rectangle([4, 4, n - 5, n - 5], fill=INK)
    for y in range(5, n - 5): g.line([5, y, n - 6, y], fill=tron(C("#5a78a8"), C("#2a2848"), (y - 5) / 26))
    for x, y, dx, dy in ((1, 1, 1, 1), (n - 2, 1, -1, 1), (1, n - 2, 1, -1), (n - 2, n - 2, -1, -1)):
        for a, b in ((3, 3), (4, 3), (3, 4), (5, 3), (3, 5), (4, 4)): g.point((x + dx * a, y + dy * b), DO2 if a + b < 8 else DO3)
        g.point((x, y), (0, 0, 0, 0)); g.point((x + dx, y + dy), DO4)
    return vien(im)
# ---------------- man hinh dau ----------------
def _troi():                                                     # rang dong: cham tron theo o
    w, h = 480, 270; moc = [(0, "#1c1b45"), (.2, "#33285f"), (.38, "#5f3a78"), (.52, "#a24f7c"), (.63, "#dc7468"), (.72, "#f5a35e"), (.80, "#fccf7a"), (1, "#ffe9ac")]; Y, X = np.mgrid[0:h, 0:w]
    k = (Y / 214 - .10 * np.exp(-((X - 318) / 150) ** 2) * -1 + .02 * np.sin(X / 37)).clip(0, .999); B = 26; k = np.floor((k + BAYER[Y % 4, X % 4] / B) * B) / B; o = np.zeros((h, w, 3))
    for i in range(3): o[..., i] = np.interp(k, [m[0] for m in moc], [C(m[1])[i] for m in moc])
    return Image.fromarray(o.astype("uint8")).convert("RGBA")
def _song(w, ds, seed):                                          # duong nui kin hai dau
    r = random.Random(seed); x = np.arange(w); y = np.zeros(w)
    for n, a in ds: y += a * np.sin(math.tau * (n * x / w + r.random()))
    return y
def _nui(w, h, dinh, seed, cao, mau, nhieu=3.0):                  # nui da voi dung dung; mau: (sang, vua, toi, vien)
    r = random.Random(seed); x = np.arange(w); top = np.full(w, h - 10.0); ph = np.zeros(w)
    for i in range(dinh):
        c = (i + r.uniform(.15, .85)) * w / dinh; H = cao * r.uniform(.5, 1); W = r.uniform(.24, .42) * w / dinh * (1 + H / cao * .5)
        d = (x - c + w / 2) % w - w / 2; y = h - 10 - H * np.clip(1 - np.abs(d / W) ** r.uniform(1.7, 2.6), 0, None) ** .62; m = y < top; top[m] = y[m]; ph[m] = (d / W)[m]
    top += _song(w, ((23, nhieu * .5), (41, nhieu * .35), (67, nhieu * .3)), seed); Y, X = np.mgrid[0:h, 0:w]; a = np.zeros((h, w, 4), "uint8"); trg = Y >= top; R = np.random.default_rng(seed); nn = lambda a, b: np.asarray(Image.fromarray((R.random((h // b + 2, w // a + 2)) * 255).astype('uint8')).resize((w, h), Image.BICUBIC)) / 255.0 - .5; s = ph[None, :] * 1.1 + 1.5 * nn(7, 26) + .8 * nn(4, 9) + BAYER[Y % 4, X % 4] * .35
    a[trg] = C(mau[1]); a[trg & (s > .32)] = C(mau[0]); a[trg & (s < -.38)] = C(mau[2]); a[(Y >= top) & (Y < top + 1.2)] = C(mau[3]); k = np.clip((Y - (h - 46)) / 46 + BAYER[Y % 4, X % 4] * .5, 0, 1) * .75
    for i in range(3): a[..., i] = np.where(trg, a[..., i] * (1 - k) + C(mau[4])[i] * k, 0)
    return Image.fromarray(a)
def _ruong():                                                    # ruong bac thang soi nuoc
    w, h = 640, 112; x = np.arange(w); top = 30 - 24 * np.exp(-(((x - 110) / 105) ** 2)) - 14 * np.exp(-(((x - 520) / 95) ** 2)) + 10 * np.exp(-(((x - 330) / 90) ** 2)) + _song(w, ((3, 2), (7, 1.2)), 9); Y, X = np.mgrid[0:h, 0:w]; z = (Y - top)
    nep = z + 7.5 * np.sin(X / 31.0 + z / 15) + 4.2 * np.sin(X / 13.0 - z / 9 + 1.3); b = np.sqrt(np.maximum(nep, 0) + 2) * 2.35; bac = np.floor(b); f = b - bac; a = np.zeros((h, w, 4), "uint8"); trg = z >= 0
    r = np.random.default_rng(4); loai = r.random(200)[bac.astype(int) % 200]; o = np.floor(X / 26 + bac * 1.7 + .8 * np.sin(bac * 9)); loai2 = np.sin(o * 12.9898 + bac * 78.233) * 43758.5453 % 1
    xanh = (loai2 > .52); sang = np.exp(-((X - 330) / 170) ** 2)
    nuoc = np.zeros((h, w, 3)); n1, n2, n3 = np.array(C("#7a5a92")[:3]), np.array(C("#e99a72")[:3]), np.array(C("#ffdc94")[:3]); q = np.clip(sang * 1.1 + BAYER[Y % 4, X % 4] * .35, 0, 1)[..., None]; nuoc = np.where(q < .5, n1 + (n2 - n1) * q * 2, n2 + (n3 - n2) * (q * 2 - 1))
    lua = np.where((f < .55)[..., None], np.array(C("#5f8a4a")[:3]), np.array(C("#4a7444")[:3])) * (.72 + .5 * sang[..., None]); c = np.where(xanh[..., None], lua, nuoc); c = np.where((f > .8)[..., None], np.array(C("#33473a")[:3]) * (.8 + .4 * sang[..., None]), c); c = np.where((f < .14)[..., None], np.array(C("#9ab45e")[:3]) * (.65 + .5 * sang[..., None]), c)
    toi = np.clip((Y - 62) / 60, 0, .75)[..., None]; c = c * (1 - toi) + np.array([34, 26, 56]) * toi; a[..., :3] = c.clip(0, 255); a[..., 3] = np.where(trg, 255, 0); a[(z >= 0) & (z < 1.3)] = C("#d9b06a"); im = Image.fromarray(a); g = ImageDraw.Draw(im); rr = random.Random(6)
    for hx in (92, 128, 505, 548):                                 # nha san nho tren suon
        y = int(top[hx]) + 9; g.rectangle([hx - 6, y - 4, hx + 6, y], fill=C("#4a2f2c")); g.polygon([(hx - 9, y - 4), (hx - 5, y - 11), (hx + 5, y - 11), (hx + 9, y - 4)], fill=C("#8a5a3c")); g.line([hx - 9, y - 4, hx - 5, y - 11, hx + 5, y - 11], fill=C("#e0a860")); g.rectangle([hx - 1, y - 3, hx + 1, y - 1], fill=C("#ffd86a")); g.line([hx - 5, y, hx - 5, y + 3], fill=INK); g.line([hx + 5, y, hx + 5, y + 3], fill=INK)
    for _ in range(26): X0 = rr.randrange(8, w - 8); y = int(top[X0]) + 1; s = rr.randint(3, 6); g.ellipse([X0 - s, y - s * 1.5, X0 + s, y + 1], fill=C("#3c5a42")); g.ellipse([X0 - s + 1, y - s * 1.5 + 1, X0 + s - 2, y - s * .5], fill=C("#6f8a50"))
    return im
def _truoc():                                                    # tien canh: vach co, tre, da
    w, h = 480, 96; im, g = moi(w, h); r = random.Random(12); x = np.arange(w); top = 66 - 22 * np.clip(1 - x / 150, 0, 1) ** 1.4 - 20 * np.clip((x - 330) / 150, 0, 1) ** 1.4 + _song(w, ((5, 2), (11, 1.2), (23, .7)), 3)
    for i in range(w): g.line([i, int(top[i]), i, h], fill=C("#1f1a34")); g.line([i, int(top[i]), i, int(top[i]) + 2], fill=C("#4a4a5c") if 150 < i < 330 else C("#38405a")); g.point((i, int(top[i])), C("#c98a62") if 120 < i < 380 else C("#7a7a62"))
    for _ in range(420):
        i = r.randrange(w); y = int(top[i]) + r.randint(0, 5); l = r.randint(4, 11); d = r.randint(-3, 3); g.line([i, y, i + d // 2, y - l // 2], fill=C("#2a3148")); g.line([i + d // 2, y - l // 2, i + d, y - l], fill=C(r.choice(("#3b4a52", "#54684e", "#7d8a55", "#2f3a4e"))))
    for _ in range(16): i = r.choice((r.randrange(20, 150), r.randrange(330, 460))); y = int(top[i]) - r.randint(5, 9); g.point((i, y), C(r.choice(("#ffb8d0", "#ffe08a", "#ffffff")))); g.point((i + 1, y), C("#ff8ab0")); g.point((i, y + 1), C("#3b4a52"))
    return im
def tre_den(lat=False):                                          # bui tre rap o hai mep man
    w, h = 96, 200; im, g = moi(w, h); r = random.Random(8 if lat else 21)
    for i in range(7):
        x0 = r.randint(2, 34); nghieng = r.uniform(18, 58); H = r.randint(120, 192); P = [(x0 + nghieng * (t / 14) ** 2.2, h - H * t / 14) for t in range(15)]; c = r.choice(("#28324a", "#303f50", "#3a4a50"))
        for a, b in zip(P, P[1:]): g.line([a, b], fill=C(c), width=3); g.line([(a[0] + 1, a[1]), (b[0] + 1, b[1])], fill=C("#66785a") if i % 2 else C("#4d5f58")); g.line([a[0] - 1, a[1], a[0] + 2, a[1]], fill=C("#8a9464"))
        for t in range(5, 15):
            for _ in range(3): x, y = P[t]; d = r.choice((-1, 1)); L = r.randint(9, 17); g.polygon([(x, y), (x + d * L * .5, y + 1 + r.randint(0, 3)), (x + d * L, y + r.randint(6, 12)), (x + d * L * .45, y + 4)], fill=C(r.choice(("#27354a", "#34484e", "#46604e", "#6a7f50"))))
    im = vien(im, C("#15122a")); return im.transpose(Image.FLIP_LEFT_RIGHT) if lat else im
def _may(w, h, seed, mau):
    r = random.Random(seed); S = 1; im, g = moi(w, h); B = [(r.uniform(.22, .78) * w, h * r.uniform(.5, .7), r.uniform(.10, .19) * w) for _ in range(9)]
    Y, X = np.mgrid[0:h, 0:w]; v = np.zeros((h, w)); hh = np.full((h, w), 99.0)
    for x, y, R in B: d = np.hypot((X - x) / R, (Y - y) / (R * .62)); v = np.maximum(v, 1 - d); hh = np.where(d < 1, np.minimum(hh, (Y - y) / (R * .62)), hh)
    m = (v > 0) & (Y < h * .80 + 2 * np.sin(X / 7)); a = np.zeros((h, w, 4), "uint8"); k = hh + BAYER[Y % 4, X % 4] * .5; a[m] = C(mau[1]); a[m & (k < -.38)] = C(mau[0]); a[m & (k > .22)] = C(mau[2]); return Image.fromarray(a)
def _trong(n=640):                                               # mat trong dong: net vang, nen trong suot
    S = 2; N = n * S; im, g = moi(N, N); c = N / 2; col = (255, 214, 120)
    def vong(r, w=2, a=255): r *= c; g.ellipse([c - r, c - r, c + r, c + r], outline=col + (a,), width=int(w * S))
    def P(r, a): return (c + math.cos(a) * r * c, c + math.sin(a) * r * c)
    for r, w in ((.985, 5), (.955, 2), (.90, 2), (.86, 2), (.68, 2), (.64, 2), (.585, 2), (.40, 2), (.36, 2), (.31, 3)): vong(r, w)
    for i in range(14): a = math.tau * i / 14; g.polygon([P(.285, a), P(.075, a + .17), P(.075, a - .17)], fill=col + (235,)); b = a + math.pi / 14; g.line([P(.25, b), P(.16, b - .07)], fill=col + (200,), width=3 * S); g.line([P(.25, b), P(.16, b + .07)], fill=col + (200,), width=3 * S)
    g.ellipse([c - .085 * c, c - .085 * c, c + .085 * c, c + .085 * c], fill=col + (255,))
    def day(r0, r1, n, kieu):
        for i in range(n):
            a = math.tau * i / n; b = math.tau * (i + 1) / n; m = (a + b) / 2; rm = (r0 + r1) / 2
            if kieu == "rang": g.polygon([P(r0, a), P(r1, m), P(r0, b)], fill=col + (190,))
            elif kieu == "tron": x, y = P(rm, a); q = (r1 - r0) * .36 * c; g.ellipse([x - q, y - q, x + q, y + q], outline=col + (230,), width=2 * S); g.ellipse([x - q * .3, y - q * .3, x + q * .3, y + q * .3], fill=col + (230,)); g.line([P(rm + (r1 - r0) * .3, a), P(rm - (r1 - r0) * .3, b)], fill=col + (170,), width=S)
            elif kieu == "vach": g.line([P(r0, a), P(r1, a)], fill=col + (180,), width=2 * S)
    day(.905, .95, 110, "rang"); day(.862, .898, 60, "tron"); day(.645, .675, 120, "vach"); day(.59, .635, 56, "tron"); day(.365, .397, 44, "rang")
    for vg, sl, rr, k in (("chim", 12, .77, 1.0), ("huou", 10, .492, .72)):
        for i in range(sl):                                          # chim lac bay nguoc chieu kim dong ho
            a = math.tau * i / sl; t = a - math.pi / 2; ux, uy = math.cos(t), math.sin(t); nx, ny = math.cos(a), math.sin(a); x0, y0 = P(rr, a); s = .115 * c * k
            Q = lambda u, v: (x0 + (ux * u + nx * v) * s, y0 + (uy * u + ny * v) * s)
            if vg == "chim": D = [(1.35, .1), (.75, .16), (.62, .34), (.3, .22), (.05, .62), (-.45, .72), (-.2, .2), (-.75, .16), (-1.25, .34), (-1.05, .02), (-.7, -.08), (-.2, -.12), (-.38, -.6), (.02, -.5), (.32, -.05), (.62, .0)]
            else: D = [(1.0, .3), (.72, .42), (.75, .8), (.6, .5), (.45, .85), (.5, .4), (.35, .15), (-.6, .2), (-.85, .4), (-.75, .0), (-.6, -.55), (-.45, -.05), (.2, -.05), (.3, -.55), (.42, .0), (.62, .2)]
            g.polygon([Q(*p) for p in D], fill=col + (225,))
    return im.resize((n, n), Image.LANCZOS)
def _lac():                                                      # chim lac bay, 4 khung
    fr = []
    for k in (1.0, .35, -.55, -.1):
        im, g = moi(44, 30); c, s = C("#3a2348"), C("#e8a860"); g.polygon([(43, 13), (33, 12), (30, 9), (26, 11), (14, 14), (1, 11), (6, 16), (14, 18), (26, 17), (32, 15)], fill=c); g.polygon([(31, 10), (24, 6), (29, 9)], fill=c)
        g.polygon([(26, 14), (15, 14), (9, 14 - 13 * k), (17, 14 - 11 * k), (21, 14 - 5 * k)], fill=c); g.polygon([(25, 15), (19, 15), (17, 15 - 9 * k), (22, 15 - 7 * k)], fill=C("#563261")); g.line([(43, 13), (33, 12), (30, 9), (26, 11), (14, 14)], fill=s); g.line([(9, 14 - 13 * k), (17, 14 - 11 * k)], fill=s); g.point((31, 11), C("#fff0b8")); fr.append(im)
    return fr
# ten game: chu tu ve bang net but
CHU = {"G": (74, [[(66, 22), (52, 8), (32, 6), (13, 20), (8, 50), (14, 80), (34, 94), (54, 92), (66, 78), (66, 54), (44, 54)]]), "U": (76, [[(12, 6), (12, 62), (20, 86), (38, 94), (56, 86), (64, 62), (64, 6)]]), "I": (30, [[(15, 6), (15, 94)]]),
       "T": (76, [[(6, 9), (70, 9)], [(38, 9), (38, 94)]]), "R": (76, [[(13, 94), (13, 8)], [(13, 9), (42, 8), (60, 18), (62, 32), (50, 46), (13, 50)], [(34, 50), (66, 94)]]), "Ơ": (92, [[(42, 6), (20, 14), (9, 38), (9, 62), (20, 86), (42, 94), (64, 86), (75, 62), (75, 38), (64, 14), (42, 6)], [(68, 20), (84, 12), (86, -4)]])}
def ten_game():
    S = 4; cao = .46; day = 15; x = 6; W, H = 262, 84; m = Image.new("L", (W * S, H * S)); g = ImageDraw.Draw(m); tam = None
    def net(P, w):
        P = [(px * S, py * S) for px, py in P]
        for a, b in zip(P, P[1:]):
            L = max(1, int(math.dist(a, b)))
            for i in range(0, L + 1, 2): u = i / L; q = (a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u); r = w * S / 2; g.polygon([(q[0] - r, q[1] - r * .35), (q[0] - r * .35, q[1] - r), (q[0] + r, q[1] - r * .55), (q[0] + r * .9, q[1] + r * .5), (q[0] + r * .3, q[1] + r), (q[0] - r * .95, q[1] + r * .6)], fill=255)
    for o in "GUI TRƠI":
        if o == " ": x += 17; continue
        rong, ds = CHU[o]
        for i, P in enumerate(ds): net([(x + px * cao, 30 + py * cao) for px, py in P], day * cao if not (o == "Ơ" and i == 1) else 4.6)
        if o in "UƠ": cx = x + (38 if o == "U" else 42) * cao; net([(cx - 7, 15), (cx + 5, 23)], 5.2)
        if o == "Ơ": tam = (x + 42 * cao, 30 + 50 * cao)
        x += rong * cao + 4.5
    a = np.asarray(m.resize((W, H), Image.BOX)) > 118; Y, X = np.mgrid[0:H, 0:W]; im = np.zeros((H, W, 4), "uint8")
    def no(z, n):
        for _ in range(n): q = z.copy(); q[1:] |= z[:-1]; q[:-1] |= z[1:]; q[:, 1:] |= z[:, :-1]; q[:, :-1] |= z[:, 1:]; z = q
        return z
    v1, v2 = no(a, 2), no(a, 3); d = np.roll(v2, 3, 0); im[d] = (16, 8, 30, 170); im[v2] = INK; im[v1] = C("#7a2418"); im[v1 & (np.roll(v1, 1, 0) == 0)] = C("#b8432a"); k = np.clip((Y - 27) / 50 + BAYER[Y % 4, X % 4] * .22, 0, .999)
    for i, c in enumerate(("#fff3bf", "#ffe28a", "#ffcb55", "#f2a93a", "#d98426")): im[a & (k * 5 >= i)] = C(c)
    im[a & ~np.roll(a, 1, 0)] = C("#fffdf0"); im[a & ~np.roll(a, 1, 1)] = C("#fff3bf"); im[a & ~np.roll(a, -1, 0)] = C("#9a4a18"); im[a & ~np.roll(a, -1, 1)] = C("#c06a20"); im = Image.fromarray(im)
    s = sao_trong(17); im.alpha_composite(s.crop((1, 1, 16, 16)), (int(tam[0]) - 7, int(tam[1]) - 7)); return im
# ---------------- vat dong trong the gioi ----------------
def the_gioi(save, sheet):
    fr = []
    for k in (0, 1, 2, 1):
        im, g = moi(13, 11)
        for x, l, d in ((2, 5, -1), (4, 8, 0), (6, 9, 1), (8, 7, 1), (10, 5, 2)): g.line([x, 10, x + (d + k) // 2, 10 - l // 2], fill=(165, 165, 165, 255)); g.line([x + (d + k) // 2, 10 - l // 2, x + d + k - 1, 10 - l], fill=(255, 255, 255, 255))
        fr.append(im)
    save("gd_co", sheet(fr), 4)
    fr = []
    for k in (1.0, .3, -.7, -.1):                                  # co trang
        im, g = moi(22, 16); g.polygon([(21, 7), (17, 6), (13, 7), (6, 8), (2, 9), (7, 10), (14, 10), (17, 8)], fill=C("#ffffff")); g.line([19, 7, 21, 7], fill=C("#f0a030")); g.line([1, 10, 5, 9], fill=C("#4a4048")); g.polygon([(14, 8), (8, 8), (5, 8 - 7 * k), (10, 8 - 6 * k)], fill=C("#eef4ff")); g.line([5, 8 - 7 * k, 10, 8 - 6 * k], fill=C("#b8c8e0")); fr.append(vien(im, C("#3a3850", 150)))
    save("gd_cotrang", sheet(fr), 4)
    w, h = 240, 130; r = random.Random(2); Y, X = np.mgrid[0:h, 0:w]; v = np.zeros((h, w))
    for _ in range(11): x, y, R = r.uniform(60, 180), r.uniform(45, 85), r.uniform(24, 48); v = np.maximum(v, 1 - np.hypot((X - x) / R, (Y - y) / (R * .6)))
    a = np.zeros((h, w, 4), "uint8"); a[..., :3] = (18, 20, 52); a[..., 3] = np.clip(v * 3.2, 0, 1) * 255; save("gd_bongmay", Image.fromarray(a))
    fr = []
    for i in range(4): im, g = moi(16, 16); R = (3, 4.6, 6, 7)[i]; Y, X = np.mgrid[0:16, 0:16]; d = np.hypot(X - 7.5, Y - 7.5) + .7 * np.sin(np.arctan2(Y - 7.5, X - 7.5) * 7 + i); a = np.zeros((16, 16, 4), "uint8"); a[d < R] = (205, 200, 205, 255); a[(d < R) & (X + Y < 14)] = (246, 243, 240, 255); a[(d < R) & (X + Y > 17)] = (172, 166, 180, 255); fr.append(Image.fromarray(a))
    save("gd_khoibep", sheet(fr), 4)
def nuoc(m, mask):
    if not hasattr(m, "gdn"): m.gdn = np.zeros((m.h, m.w), bool)
    m.gdn |= mask
def xong(m, maps):                                               # mat na nuoc: do xa bo (0 = khong phai nuoc); cho co cay
    a = m.a.astype(int); xanh = (a[..., 2] > a[..., 0] + 22) & (a[..., 2] >= a[..., 1] - 6); n = getattr(m, "gdn", None)
    if n is not None and (n & xanh).sum() > 200:
        n = n & xanh
        for _ in range(2): n[1:-1, 1:-1] |= (n[:-2, 1:-1] & n[2:, 1:-1]) | (n[1:-1, :-2] & n[1:-1, 2:])      # lap cac vach song sang mau
        d = np.zeros((m.h, m.w), "uint8"); z = n.copy(); k = 0
        while z.any() and k < 15: k += 1; d[z] = k * 16; q = np.pad(z, 1, constant_values=True); z = z & q[:-2, 1:-1] & q[2:, 1:-1] & q[1:-1, :-2] & q[1:-1, 2:]
        Image.fromarray(d).save(f"{OUT}/nuoc_{m.id}.png"); maps[m.id]["nuoc"] = 1
    elif os.path.exists(f"{OUT}/nuoc_{m.id}.png"): os.remove(f"{OUT}/nuoc_{m.id}.png")
    r = random.Random(len(m.id) * 31 + m.w); co = []; la = (a[..., 0] < 146) & (a[..., 1] > a[..., 0] + 14) & (a[..., 1] > a[..., 2] + 14); ne = m.clear()
    for _ in range(int(m.w * m.h / 700)):
        x, y = r.randrange(8, m.w - 8), r.randrange(14, m.h - 4)
        if la[y - 5:y + 1, x - 5:x + 6].all() and not m.solid[y, x] and not any(abs(x - q[0]) < 18 and abs(y - q[1]) < 16 for q in ne): c = [min(255, int(v * 1.32 + 14)) for v in a[y, x]]; co.append([x, y, "%02x%02x%02x" % tuple(c)])
    maps[m.id]["gdco"] = co[:420]
def ve(save, sheet):
    save("gd_go", khung_go()); save("gd_toi", khung_go("#1b1524", ("#6a4a58", "#4a3044", "#352236"))); save("gd_giay", khung_giay()); save("gd_den", khung_den())
    for n, c in (("xanh", "#2f4684"), ("sang", "#4a68b4"), ("go", "#8e5a2c"), ("do", "#a83428"), ("luc", "#2f7048")): save("gd_nut_" + n, nut(c))
    save("gd_nut_bam", nut("#7a5630", True)); save("gd_nut_tat", nut("#575064", tat=True))
    save("gd_to", nut_to("#2c3a74")); save("gd_to_sang", nut_to("#5a4a9e", True)); save("gd_to_bam", nut_to("#7a4a2c", True, True))
    for r in (16, 17, 18, 19, 20, 28, 30): save(f"gd_tron{r}", nut_tron(r, to=r > 24)); save(f"gd_tron{r}b", nut_tron(r, bam=True, to=r > 24))
    save("gd_boss", khung_boss()); save("gd_mat", khung_mat()); save("gd_sao", sao_trong(19))
    save("gd_troi", _troi()); save("gd_nui1", _nui(640, 120, 9, 31, 84, ("#c98088", "#ad6a86", "#955a84", "#eba48e", "#f0a878"))); save("gd_nui2", _nui(640, 130, 7, 47, 104, ("#8a557e", "#6c4374", "#543668", "#c98080", "#d58a7c"), 4)); save("gd_ruong", _ruong()); save("gd_truoc", _truoc()); save("gd_tre", tre_den()); save("gd_tre2", tre_den(True))
    for i, (w, h, s) in enumerate(((150, 44, 5), (110, 34, 9), (190, 46, 14))): save(f"gd_may{i}", _may(w, h, s, ("#ffd9b0", "#e8a59a", "#b47596")))
    save("gd_trong", _trong()); save("gd_lac", sheet(_lac()), 4); save("gd_ten", ten_game()); the_gioi(save, sheet)
