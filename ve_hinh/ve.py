"""Ve toan bo hinh pixel cua Gui Troi (ban do, nhan vat, quai, nut). Chay: python3 ve.py"""
import json, math, os, random
import numpy as np
from PIL import Image, ImageDraw
import ve_gd
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "game_hd", "hinh")
os.makedirs(OUT, exist_ok=True)
INK = (29, 26, 38, 255)
index = {}
def C(h, a=255): h = h.lstrip("#"); return (int(h[:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)
def mix(a, b, k): return tuple(int(a[i] + (b[i] - a[i]) * k) for i in range(3)) + (255,)
def dark(c, k=.28): return mix(c, (30, 20, 60), k)      # toi thi nga tim
def lite(c, k=.25): return mix(c, (255, 240, 170), k)   # sang thi nga vang
def new(w, h): im = Image.new("RGBA", (w, h)); return im, ImageDraw.Draw(im)
def outline(im, col=INK):
    a = np.array(im); m = a[..., 3] > 100; g = np.zeros_like(m)
    g[1:] |= m[:-1]; g[:-1] |= m[1:]; g[:, 1:] |= m[:, :-1]; g[:, :-1] |= m[:, 1:]
    a[g & ~m] = col
    return Image.fromarray(a)
def save(name, im, frames=1, rows=1, foot=None):
    im.save(f"{OUT}/{name}.png"); index[name] = {"w": im.width // frames, "h": im.height // rows, "n": frames, "rows": rows}
    if foot: index[name]["foot"] = foot
def sheet(fr, rows=1):
    n = len(fr) // rows; w, h = fr[0].size; o = Image.new("RGBA", (w * n, h * rows))
    for i, f in enumerate(fr): o.paste(f, (i % n * w, i // n * h))
    return o

# ---------------- nguoi ----------------
def human(name, hair, shirt, pants, skin="#e8b98a", trim=None, bag=False, scarf=None, bun=False, hat=None, beard=None, skirt=False, armor=None):
    hair, shirt, pants, skin = C(hair), C(shirt), C(pants), C(skin); trim = C(trim) if trim else dark(shirt); fr = []
    for d in ("down", "side", "up"):
        for f in range(4):
            im, g = new(22, 28); b = 1 if f % 2 else 0; R = lambda x0, y0, x1, y1, c: g.rectangle([x0, y0, x1, y1], fill=c)
            # chan
            if skirt: R(6, 18 + b, 15, 24, pants); R(6, 23, 15, 24, trim); R(13, 18 + b, 15, 22, dark(pants))
            elif d == "side":
                o = [(9, 12), (6, 13), (9, 12), (7, 14)][f]
                R(o[0], 19, o[0] + 2, 24, dark(pants)); R(o[1] - 1, 19, o[1] + 1, 25 if f % 2 == 0 else 24, pants)
            else:
                R(7, 19, 9, 25 - (2 if f == 1 else 0), pants); R(12, 19, 14, 25 - (2 if f == 3 else 0), dark(pants, .15))
            if bag and d == "side": R(3, 11 + b, 7, 19 + b, C("#b98a4a")); R(3, 13 + b, 7, 13 + b, C("#8a6232")); R(3, 16 + b, 7, 16 + b, C("#8a6232")); R(3, 11 + b, 7, 11 + b, C("#e0b878"))
            # than
            x0, x1 = (7, 14) if d == "side" else (6, 15)
            R(x0, 12 + b, x1, 19, shirt); R(x1 - 1, 13 + b, x1, 19, dark(shirt)); R(x0, 12 + b, x0 + 1, 13 + b, lite(shirt)); R(x0, 18, x1, 18, trim)
            if armor and d != "up": R(x0 + 1, 13 + b, x1 - 1, 16, C(armor)); R(x0 + 1, 15, x1 - 1, 15, dark(C(armor)))
            if d == "down": R(10, 12 + b, 11, 17, trim)
            s = [0, 1, 0, -1][f]
            if d == "side": R(10 + s * 2, 13 + b, 12 + s * 2, 17 + b, dark(shirt, .15)); R(10 + s * 2, 18 + b, 12 + s * 2, 18 + b, skin)
            else:
                R(4, 13 + b, 5, 17 + s, shirt); R(4, 18 + s, 5, 18 + s, skin); R(16, 13 + b, 17, 17 - s, dark(shirt)); R(16, 18 - s, 17, 18 - s, skin)
            if bag and d == "down": R(7, 12 + b, 7, 17, C("#8a6232")); R(14, 12 + b, 14, 17, C("#8a6232"))
            if bag and d == "up":
                R(6, 11 + b, 15, 20 + b, C("#b98a4a")); R(6, 11 + b, 15, 12 + b, C("#e0b878"))
                for y in (14, 17): R(6, y + b, 15, y + b, C("#8a6232"))
                for x in (8, 11, 14): R(x, 13 + b, x, 20 + b, C("#9c7238"))
            # dau
            g.rounded_rectangle([5, 2 + b, 16, 12 + b], 3, fill=skin)
            if d == "down":
                R(6, 2 + b, 15, 4 + b, hair); R(5, 3 + b, 6, 8 + b, hair); R(15, 3 + b, 16, 8 + b, hair); R(7, 5 + b, 9, 5 + b, hair); R(13, 5 + b, 14, 5 + b, hair)
                R(8, 7 + b, 8, 9 + b, INK); R(13, 7 + b, 13, 9 + b, INK); R(6, 10 + b, 7, 10 + b, mix(skin, (230, 90, 80), .4)); R(14, 10 + b, 15, 10 + b, mix(skin, (230, 90, 80), .4))
                if beard: R(8, 11 + b, 13, 14 + b, C(beard))
            elif d == "side":
                R(5, 2 + b, 13, 4 + b, hair); R(5, 3 + b, 9, 9 + b, hair); R(14, 4 + b, 15, 4 + b, hair); R(14, 7 + b, 14, 9 + b, INK)
                if beard: R(12, 11 + b, 16, 14 + b, C(beard))
            else: g.rounded_rectangle([5, 2 + b, 16, 11 + b], 3, fill=hair); R(8, 3 + b, 12, 3 + b, lite(hair, .3))
            R(7, 2 + b, 10, 2 + b, lite(hair, .35))
            if scarf: R(5, 4 + b, 16, 5 + b, C(scarf)); R(5, 5 + b, 16, 5 + b, dark(C(scarf)))
            if bun: g.ellipse([8, 0 + b, 13, 4 + b], fill=hair)
            if hat: g.polygon([(1, 6 + b), (10, b), (11, b), (20, 6 + b)], fill=C(hat)); g.line([(2, 6 + b), (19, 6 + b)], fill=dark(C(hat)))
            fr.append(outline(im))
    save(name, sheet(fr, 3), 4, 3)
human("khoi", "#2a2030", "#33478a", "#24305c", trim="#d9a441", bag=True, scarf="#c8413c")
human("ba", "#c9c4cf", "#7a4a74", "#3a2f52", trim="#d98a5a", bun=True, skirt=True, skin="#d9a87c")
human("me", "#2a2030", "#a5563c", "#3a2f42", trim="#e8d8a8", bun=True, skirt=True)
human("ren", "#2a2030", "#6b4a32", "#3a3444", trim="#3a281c", scarf="#8a8f9c", beard="#2a2030", skin="#c98e62")
human("gia", "#d8d4dc", "#4d6b5a", "#33403c", trim="#d9c48a", beard="#eceaf0", skin="#d9a87c")
human("chai", "#2a2030", "#8a7a52", "#5a4a36", hat="#e0c888", skin="#c98e62")
human("mua", "#3a5a8a", "#7fb0dc", "#e8f0fa", trim="#ffffff", beard="#e8f0fa", skirt=True)

# chuong 2
human("son", "#2a2030", "#4f7a48", "#4a3a2c", trim="#d9c48a", scarf="#c98a3c", armor="#8a6a42", skin="#c98e62")
human("giong", "#2a2030", "#b8bccb", "#5a6072", trim="#e0b04a", scarf="#e0b04a", armor="#e2e6f0")
human("lieu", "#2a2030", "#d8b45a", "#6b5a36", trim="#7fae4a", scarf="#7fae4a")
human("tiem", "#2a2030", "#c8553d", "#e6d3a8", trim="#3f8a4a", hat="#d8c27a", skin="#b87a50")
human("chu", "#2a2030", "#5f9aa8", "#3a5a6a", trim="#e8e0c0", hat="#efe2b0")
human("tan", "#2a2030", "#6aa050", "#3f5a3a", trim="#f0e8d0", scarf="#e8e0d0")
human("su", "#2a2030", "#a04a8a", "#4a2f52", trim="#f0c850", scarf="#f0c850", skirt=True, skin="#b87a50")
human("vua", "#2a2030", "#d9a42a", "#a83a2a", trim="#a83a2a", scarf="#ffd86a", beard="#2a2030", skirt=True)
human("my", "#1e1a28", "#eef2f6", "#8fc4d8", trim="#e89aa8", bun=True, skirt=True, skin="#f2cda4")
human("linhan", "#3a2a2a", "#8a3a34", "#3a2a34", trim="#c9a04a", hat="#7a5a34", armor="#a87a4a", skin="#d0a078")
human("san", "#3a3028", "#6a5a3a", "#3a3428", trim="#a88a4a", scarf="#3f5a34", skin="#b88a62")
human("ambinh", "#6b4a34", "#a8744a", "#7a5236", trim="#5a3a28", skin="#b98458", armor="#8a5c3a")
human("ly", "#2a2030", "#55688a", "#3a3f52", trim="#d9a441", armor="#9aa6bc", beard="#2a2030", scarf="#a83a2a")
_im = Image.open(f"{OUT}/ly.png"); save("ly", _im.resize((_im.width * 2, _im.height * 2), 0), 4, 3)

# chuong 3
human("tam", "#1e1a28", "#a83a4a", "#2f2a3a", trim="#f0e0b8", bun=True, skirt=True, skin="#f2cda4")
human("sanh", "#2a2030", "#a8703a", "#4a3a2c", trim="#7a4a24", scarf="#7a4a24", skin="#c98e62")
human("khoai", "#2a2030", "#7a9a4a", "#5a4a36", trim="#d9c48a", hat="#d8c27a", skin="#c98e62")
human("vong", "#4a4654", "#8f8f9c", "#74748a", trim="#a9a8b4", bun=True, skirt=True, skin="#b9b6c4")
human("cuoi", "#2a2030", "#4a7a8a", "#5a4a36", trim="#e8d8a8", scarf="#e8d8a8", skin="#d9a87c")
human("lythong", "#2a2030", "#6a3a7a", "#3a2a44", trim="#f0c850", scarf="#f0c850", beard="#2a2030")
human("butu", "#d8d4dc", "#8a5a3a", "#4a3a34", trim="#e8d8a8", beard="#eceaf0")
human("bahang", "#8a8694", "#5a6a4a", "#3a3444", trim="#d9c48a", bun=True, skirt=True)
human("muc", "#2a2030", "#c8a05a", "#6a5a3a", trim="#8a6a3a", hat="#efe2b0", skin="#c98e62")
human("congchua", "#1e1a28", "#f0b8c8", "#c86a8a", trim="#ffe08a", bun=True, skirt=True, skin="#f6d6b4", scarf="#ffd86a")
human("gian", "#2a2030", "#4a4a5a", "#2f2c3a", trim="#a83a2a", scarf="#a83a2a", skin="#c08a62")

# chuong 4
human("hanh", "#1e1a28", "#c8324a", "#f0e0c8", trim="#ffd86a", bun=True, skirt=True, skin="#f6d6b4", scarf="#ffd86a")
human("tolich", "#3a6a7a", "#3f8a9a", "#2a5a6a", trim="#bfe8f4", beard="#c8e8ee", skirt=True, skin="#c8a888")
human("thandc", "#3a2a20", "#a8752a", "#6a4a20", trim="#ffd86a", armor="#d9a441", beard="#4a3020", scarf="#d9a441", skin="#b9804e")
human("nuong", "#2a2030", "#7a6a9a", "#4a4068", trim="#e8d8a8", bun=True, skirt=True, skin="#e0b48c")
human("mye", "#1e1a28", "#e8e4f0", "#7a4a9a", trim="#f0c050", bun=True, skirt=True, skin="#b87a50", scarf="#7a4a9a")
human("lado", "#9a94a4", "#3a3548", "#2a2634", trim="#8a8498", beard="#9a94a4", skin="#b0a0a0", hat="#4a4458")
human("loan", "#2a2030", "#5a6a3a", "#3a3428", trim="#a83a2a", scarf="#a83a2a", skin="#c08a62")
human("tbinh", "#1a1626", "#4a3a6a", "#2a2240", trim="#8a6ac8", armor="#5a4a7a", skin="#8a80a8", scarf="#8a6ac8")
human("phuc", "#2a2030", "#8a2f3a", "#3a2a34", trim="#e6ebf7", armor="#c8ccd8", scarf="#e6ebf7", skin="#d0a078")
_im = Image.open(f"{OUT}/phuc.png").convert("RGBA"); _w, _h = _im.width // 4, _im.height // 3      # dau ong hoi lech, dat lai chua ngay
for _r in range(3):
    for _c in range(4):
        _b = (_c * _w, _r * _h, _c * _w + _w, _r * _h + 13); _t = _im.crop(_b); _im.paste((0, 0, 0, 0), _b); _im.paste(_t.crop((0, 0, _w - 2, 13)), (_c * _w + 2, _r * _h))
save("phuc", _im, 4, 3)

# chuong 5
human("thuta", "#d8d4dc", "#2f3a5a", "#24283c", trim="#d9a441", beard="#eceaf0", scarf="#a83a2a", skin="#c98e62", skirt=True)
human("damsan", "#1e1a28", "#a8322a", "#2a2030", trim="#f0c850", scarf="#d8482a", armor="#c8963a", skin="#9a6238")
human("om", "#1e1a28", "#3f8a8a", "#6a3a5a", trim="#f0c850", bun=True, skirt=True, skin="#a8703f", scarf="#e8e4f0")
human("dit", "#2a2030", "#b8743a", "#3a3044", trim="#f0c850", armor="#d98a4a", scarf="#5a8a4a", skin="#c98e62")
human("dnoi", "#1e1a28", "#4a6a3a", "#2a2430", trim="#d8c49a", scarf="#e8e0c8", skin="#9a6238")
human("phe", "#2a2030", "#8a6a4a", "#4a3a34", trim="#5a8a9a", scarf="#5a8a9a", skin="#9a6238")
human("ailac", "#2a2030", "#4a3a5a", "#2f2a3a", trim="#d9a441", scarf="#8a4a3a", skin="#b87a50", beard="#2a2030")
_im = Image.open(f"{OUT}/ailac.png"); save("ailac", _im.resize((_im.width * 2, _im.height * 2), 0), 4, 3)

# ---------------- thu ----------------
def el(g, x0, y0, x1, y1, c): g.ellipse([x0, y0, x1, y1], fill=c)
def ball(g, x, y, rx, ry, c):
    el(g, x - rx, y - ry, x + rx, y + ry, dark(c)); el(g, x - rx, y - ry, x + rx - 1, y + ry - 2, c); el(g, x - rx * .6, y - ry * .8, x + rx * .1, y - ry * .2, lite(c))
def eyes(g, pts, s=1):
    for x, y in pts: g.rectangle([x, y, x + s, y + s], fill=INK); g.point((x, y), fill=(255, 255, 255, 255))
def animals():
    fr = []
    for f in range(2):                                             # coc
        im, g = new(26, 22); c = C("#7aa53e"); u = f
        el(g, 1, 12, 9, 20, dark(c)); el(g, 16, 12, 24, 20, dark(c)); ball(g, 12, 12 - u, 9, 7, c); el(g, 6, 11 - u, 18, 18 - u, C("#dfe3a0"))
        el(g, 4, 2 - u + 1, 10, 9 - u, c); el(g, 15, 3 - u, 21, 9 - u, c); eyes(g, [(6, 5 - u), (17, 5 - u)], 2); g.line([(7, 12 - u), (17, 12 - u)], fill=dark(c, .5))
        for x, y in ((5, 11), (19, 10), (12, 5)): g.point((x, y - u), fill=dark(c))
        fr.append(outline(im))
    save("coc", sheet(fr), 2); fr = []
    for f in range(2):                                             # cua
        im, g = new(28, 20); c = C("#d2573c"); s = f
        for i in range(3): g.line([(8 + i, 13), (3, 14 + i * 2 - s)], fill=dark(c)); g.line([(19 - i, 13), (24, 14 + i * 2 - 1 + s)], fill=dark(c))
        ball(g, 14, 11, 8, 5, c); el(g, 1, 3 - s, 7, 9 - s, c); el(g, 20, 2 + s, 26, 8 + s, c); g.line([(4, 3 - s), (4, 6 - s)], fill=INK); g.line([(23, 2 + s), (23, 5 + s)], fill=INK)
        g.line([(11, 7), (11, 4)], fill=c); g.line([(16, 7), (16, 4)], fill=c); eyes(g, [(10, 3), (16, 3)]); fr.append(outline(im))
    save("cua", sheet(fr), 2); fr = []
    for f in range(2):                                             # ong
        im, g = new(24, 22); c = C("#f0bf36")
        for x in (7, 14): el(g, x - 3, 1 + f * 3, x + 4, 9 + f, C("#d8ecf8"))
        ball(g, 11, 13 - f, 8, 6, c); [g.rectangle([x, 8 - f, x + 1, 18 - f], fill=C("#3a2a20")) for x in (6, 10)]; el(g, 14, 9 - f, 21, 17 - f, c); eyes(g, [(17, 11 - f)], 2)
        g.polygon([(3, 13 - f), (0, 14 - f), (3, 15 - f)], fill=INK); fr.append(outline(im))
    save("ong", sheet(fr), 2); fr = []
    for f in range(2):                                             # gau
        im, g = new(30, 30); c = C("#7a5236"); b = f
        g.rectangle([7, 21, 11, 28 - b], fill=dark(c)); g.rectangle([18, 21, 22, 27 + b], fill=dark(c)); ball(g, 14.5, 19, 9, 8, c); el(g, 10, 15, 19, 25, lite(c, .25))
        el(g, 5, 1 + b, 11, 7 + b, c); el(g, 18, 1 + b, 24, 7 + b, c); ball(g, 14.5, 9 + b, 9, 7, c); el(g, 11, 9 + b, 18, 14 + b, C("#d8b48a")); eyes(g, [(9, 7 + b), (19, 7 + b)]); g.rectangle([14, 10 + b, 15, 11 + b], fill=INK)
        fr.append(outline(im))
    save("gau", sheet(fr), 2); fr = []
    for f in range(2):                                             # cop
        im, g = new(34, 26); c = C("#e8923a"); b = f
        g.line([(4, 13), (1, 7 + b), (3, 4 + b)], fill=c, width=2)
        for x in (6, 11, 18, 22): g.rectangle([x, 18, x + 2, 24 - (b if x % 4 == 2 else 0)], fill=dark(c, .2))
        ball(g, 14, 15, 11, 6, c); [g.line([(x, 10), (x + 1, 16)], fill=C("#3a2430")) for x in (6, 10, 14)]
        el(g, 18, 1 + b, 22, 6 + b, c); el(g, 27, 1 + b, 31, 6 + b, c); ball(g, 25, 9 + b, 7, 6, c); el(g, 22, 10 + b, 29, 15 + b, C("#f6e6cc")); eyes(g, [(21, 7 + b), (28, 7 + b)]); g.point((25, 11 + b), fill=INK)
        [g.line([(x, 3 + b), (x, 5 + b)], fill=C("#3a2430")) for x in (23, 25, 27)]; fr.append(outline(im))
    save("cop", sheet(fr), 2); fr = []
    for f in range(2):                                             # mo vang
        im, g = new(20, 16); c = C("#2c2c3e"); ball(g, 9, 9, 5, 4, c); el(g, 11, 2, 17, 8, c); g.polygon([(17, 4), (19, 5), (17, 6)], fill=C("#f0b030")); g.rectangle([12, 6, 14, 7], fill=C("#f0c030")); eyes(g, [(14, 4)], 0)
        g.polygon([(4, 8), (0, 6 + f * 3), (5, 11)], fill=dark(c)); g.line([(8, 13), (8, 14)], fill=C("#f0b030")); fr.append(outline(im))
    save("chim", sheet(fr), 2)
animals()

# ---------------- quai ----------------
def foes():
    rnd = random.Random(3)
    for name, R_ in (("dalan", 17), ("dacon", 9)):
        fr = []
        for f in range(2):
            W = R_ * 2 + 6; im, g = new(W, W); c = C("#8f8f9c"); m = W // 2; b = f
            pts = [(m + math.cos(a / 9 * math.tau) * R_ * (.88 + .12 * ((a * 7) % 3) / 2), m + b + math.sin(a / 9 * math.tau) * R_ * .92) for a in range(9)]
            g.polygon(pts, fill=dark(c)); g.polygon([(x * .94 + m * .05 - 1, y * .92 + m * .05 - 1) for x, y in pts], fill=c)
            g.polygon([(m - R_ * .6, m - R_ * .3 + b), (m - R_ * .2, m - R_ * .75 + b), (m + R_ * .2, m - R_ * .6 + b), (m - R_ * .2, m - R_ * .2 + b)], fill=lite(c, .35))
            k = R_ / 17
            for s in (-1, 1):
                ex = m + s * 6 * k; g.rectangle([ex - 2 * k, m - 1 * k + b, ex + 2 * k, m + 3 * k + b], fill=C("#ffd23f")); g.rectangle([ex - .5, m + b, ex + .5, m + 2 * k + b], fill=INK); g.line([(ex - 3 * k * s, m - 1 * k + b), (ex + 3 * k * s, m - 4 * k + b)], fill=INK)
            g.line([(m - 5 * k, m + 8 * k + b), (m - 1, m + 6 * k + b), (m + 5 * k, m + 8 * k + b)], fill=INK)
            el(g, m - R_ * .9, m - R_ * .1 + b, m - R_ * .5, m + R_ * .2 + b, C("#6f9a4a")); fr.append(outline(im))
        save(name, sheet(fr), 2)
    def flame(W, H, f, cols, seed):
        im, g = new(W, H); m = W / 2
        for k, c in zip((1, .74, .46), cols):
            pts = []
            for i in range(13):
                a = math.pi * i / 12; r = W * .44 * k; y = H * .66 - math.sin(a) * (H * .36 if i % 2 == 0 else H * .60) * k + ((i * 5 + f * 3 + seed) % 4) * .06 * H * k; pts.append((m - math.cos(a) * r, y))
            g.polygon(pts, fill=c); el(g, m - W * .44 * k, H * .66 - H * .3 * k, m + W * .44 * k, H * .66 + H * .3 * k, c)
        return im, g
    fr = []
    for f in range(2):
        im, g = flame(24, 28, f, (C("#d8482a"), C("#f5862e"), C("#ffd65a")), 1); eyes(g, [(7, 17), (14, 17)], 2); g.line([(10, 22), (13, 22)], fill=INK); fr.append(outline(im))
    save("nang", sheet(fr), 2); fr = []
    for f in range(2):
        im, g = new(34, 24); c = C("#4a2f3a"); y = 3 if f else 15
        g.polygon([(13, 11), (1, y), (6, y + 4), (12, 16)], fill=dark(c)); g.polygon([(20, 11), (32, y), (27, y + 4), (21, 16)], fill=dark(c)); ball(g, 16.5, 13, 6, 6, c); g.polygon([(15, 14), (18, 14), (16.5, 19)], fill=C("#f0a030"))
        for s in (12, 19): g.rectangle([s, 10, s + 2, 11], fill=C("#ff6a2a"))
        g.polygon([(13, 7), (14, 2), (16, 6), (18, 1), (20, 7)], fill=C("#f5862e")); g.line([(1, y), (6, y + 4)], fill=C("#f5862e")); g.line([(32, y), (27, y + 4)], fill=C("#f5862e")); fr.append(outline(im))
    save("qua", sheet(fr), 2); fr = []
    for f in range(2):                                             # han than
        im, g = flame(84, 88, f, (C("#a8321f"), C("#e0602a"), C("#f79a3a")), 2)
        for s in (-1, 1):
            x = 42 + s * 34; g.line([(42 + s * 22, 52), (x, 62 - f * 2)], fill=C("#a8321f"), width=8); el(g, x - 6, 58 - f * 2, x + 6, 70 - f * 2, C("#e0602a"))
            g.polygon([(42 + s * 10, 34), (42 + s * 24, 14), (42 + s * 19, 36)], fill=C("#3a1f2a")); g.polygon([(42 + s * 5, 45), (42 + s * 17, 40), (42 + s * 15, 49)], fill=C("#fff0a0")); g.rectangle([42 + s * 11 - 1, 43, 42 + s * 11 + 1, 47], fill=INK)
        g.polygon([(30, 58), (54, 58), (50, 67), (34, 67)], fill=C("#3a1f2a")); [g.polygon([(x, 58), (x + 4, 58), (x + 2, 62)], fill=C("#fff6d8")) for x in (32, 39, 46)]
        g.rectangle([24, 73, 60, 76], fill=C("#d9a441")); el(g, 38, 71, 46, 79, C("#ffe08a")); fr.append(outline(im))
    save("han", sheet(fr), 2)
foes()
def foes2():
    def two(n, w, h, f):
        fr = []
        for i in range(2): im, g = new(w, h); f(g, i); fr.append(outline(im))
        save(n, sheet(fr), 2)
    def matroi(g, f):
        for k, c in ((0, "#2f7f8f"), (3, "#5fd0c8"), (6, "#d8fff0")):
            g.polygon([(2 + k, 17), (5 + k * .7, 9), (9, 1 + k + f), (13, 6 + k * .6), (15 - k * .1, 2 + k + f), (19 - k * .7, 10), (21 - k, 17)], fill=C(c)); el(g, 2 + k, 9 + k * .7, 21 - k, 25 - k, C(c))
        for x in (7, 14): g.rectangle([x, 14, x + 2, 17], fill=INK)
        g.rectangle([10, 19, 13, 21], fill=INK)
    two("matroi", 24, 28, matroi)
    def song(g, f):
        c = C("#3f98d8"); g.polygon([(2, 20), (3, 11), (8, 4 + f), (16, 2 + f), (21, 7), (17, 8), (15, 12), (22, 20)], fill=c); g.polygon([(5, 19), (7, 11), (12, 6 + f), (16, 5 + f), (12, 12), (14, 19)], fill=C("#8fd4f8")); g.line([(4, 10), (9, 4 + f), (16, 2 + f), (21, 7)], fill=C("#ffffff"), width=2); eyes(g, [(8, 13), (13, 13)])
    two("song", 25, 23, song)
    def tom(g, f):
        c = C("#e0664a")
        for i in range(4): el(g, 5 + i * 3, 9 + i * 3 - (i == 3) * 2, 17 + i * 3, 19 + i * 2, dark(c, .08 * i)); 
        el(g, 3, 4, 17, 17, c); [g.line([(9 + s, 5), (6 + s * 3, 0 + f)], fill=c) for s in (0, 3)]; eyes(g, [(6, 9), (12, 9)], 1); g.line([(26, 2 + f), (26, 26)], fill=C("#8a6232"), width=2); g.polygon([(24, 4 + f), (26, 0), (29, 4 + f)], fill=C("#dfe6f5"))
    two("tom", 31, 28, tom)
    def haiau(g, f):
        y = 2 if f else 14; c = C("#f0f2f6"); g.polygon([(12, 9), (1, y), (5, y + 5), (12, 14)], fill=C("#aab4c4")); g.polygon([(18, 9), (30, y), (26, y + 5), (19, 14)], fill=C("#aab4c4")); ball(g, 15, 12, 6, 5, c); el(g, 12, 4, 19, 11, c); g.polygon([(14, 9), (17, 9), (15, 13)], fill=C("#f0a030")); eyes(g, [(13, 6), (17, 6)], 0)
    two("haiau", 32, 22, haiau)
    def chuot(g, f):
        c = C("#8d8290"); g.line([(1, 8 + f * 3), (5, 13)], fill=C("#d8a0a8"), width=2); ball(g, 12, 12, 8, 5, c); el(g, 13, 3, 18, 8, c); el(g, 14, 4, 17, 7, C("#d8a0a8")); el(g, 14, 7, 23, 15, c); eyes(g, [(18, 9)]); g.point((23, 11), fill=C("#e88a9a")); g.rectangle([7, 16, 8, 18 - f], fill=dark(c)); g.rectangle([15, 16, 16, 17 + f], fill=dark(c))
    two("chuot", 26, 20, chuot)
    def luong(g, f):
        c = C("#3f8a78")
        for i, (x, y) in enumerate(((5, 23), (10, 19 - f), (16, 20 + f), (21, 16), (23, 10))): el(g, x - 5, y - 4, x + 5, y + 4, dark(c, .3)); el(g, x - 5, y - 4, x + 4, y + 2, c); el(g, x - 2, y, x + 3, y + 3, C("#d8e8a8"))
        el(g, 17, 2, 31, 12, c); g.polygon([(20, 3), (22, -1), (25, 3)], fill=C("#e0664a")); eyes(g, [(26, 5)], 2); g.line([(25, 11), (31, 10)], fill=C("#fff4d0"))
    two("luong", 34, 29, luong)
    def truy(g, f):
        c = C("#3a3058"); g.polygon([(3, 28), (4, 10), (10, 2), (17, 2), (23, 10), (24, 28 - f * 2), (19, 24), (14, 29 - f), (9, 24)], fill=c); g.polygon([(7, 14), (10, 5), (16, 5), (20, 14)], fill=C("#1a1428")); [g.rectangle([x, 9, x + 2, 10], fill=C("#ff5a5a")) for x in (9, 15)]
    two("truy", 27, 31, truy)
    def ke(g, f):
        w, d = C("#f4f1ea"), C("#cfc8c4"); rd, y = C("#d8362e"), C("#f0b030")
        for i, c in enumerate(("#8f98b8", "#e6e2ea", "#b8bccc", "#ffffff", "#a8aec4")): g.arc([0 + i * 3, 4 + i * 6, 44 + i * 2, 62], 150, 268, fill=C(c), width=6)
        for x in (32, 44): g.rectangle([x, 60, x + 3, 74], fill=y); g.line([(x - 5, 76), (x + 8, 76)], fill=y, width=3); g.line([(x - 3, 68), (x, 68)], fill=y, width=2)
        ball(g, 39, 46, 20, 17, w); g.polygon([(44, 40), (47, 16), (63, 16), (60, 48)], fill=w); [g.polygon([(x, 34), (x + 5, 34), (x + 2, 42)], fill=d) for x in (46, 52, 57)]
        if f: g.polygon([(20, 40), (4, 14), (18, 20), (22, 8), (32, 20), (36, 12), (46, 44)], fill=d); g.polygon([(24, 40), (14, 22), (24, 27), (28, 16), (36, 27), (42, 42)], fill=C("#ffffff"))
        else: el(g, 22, 38, 48, 56, d); [g.arc([22 + i * 5, 40, 40 + i * 5, 58], 20, 110, fill=C("#a8a4b4"), width=2) for i in range(3)]
        el(g, 46, 6, 66, 26, w); [el(g, x, yy, x + 8, yy + 9, rd) for x, yy in ((46, 2), (52, 0), (58, 2))]; g.polygon([(64, 13), (77, 18), (64, 22)], fill=y); g.line([(65, 18), (74, 18)], fill=C("#a8701a")); el(g, 62, 21, 68, 32, rd); g.rectangle([57, 12, 61, 16], fill=C("#ffe14d")); g.rectangle([59, 13, 60, 15], fill=INK); g.line([(54, 9), (62, 12)], fill=INK, width=2)
    two("ke", 80, 80, ke)
foes2()
def foes3():
    def two(n, w, h, f):
        fr = []
        for i in range(2): im, g = new(w, h); f(g, i); fr.append(outline(im))
        save(n, sheet(fr), 2)
    def ho(g, f):
        c = C("#d8a860"); g.line([(4, 12), (0, 5 + f * 2)], fill=c, width=3); ball(g, 15, 14, 11, 7, c)
        for x in (8, 13, 18): g.line([(x, 8), (x + 1, 17)], fill=C("#5a3a24"), width=2)
        for x, k in ((7, f), (12, 1 - f), (18, f), (22, 1 - f)): g.rectangle([x, 19, x + 2, 23 - k], fill=dark(c))
        el(g, 20, 3, 33, 16, c); el(g, 20, 1, 24, 6, c); el(g, 29, 1, 33, 6, c); g.rectangle([25, 4, 28, 6], fill=C("#5a3a24")); el(g, 24, 10, 31, 16, C("#fff0d0")); eyes(g, [(23, 8), (29, 8)], 1)
    two("ho", 36, 26, ho)
    def ran(g, f):
        c = C("#5a9a3a")
        for i, (x, y) in enumerate(((4, 16), (8, 13 - f), (12, 15 + f), (16, 12), (18, 8))): el(g, x - 3, y - 3, x + 3, y + 3, dark(c, .25) if i % 2 else c); g.point((x, y + 2), fill=C("#e8e090"))
        el(g, 14, 1, 25, 9, c); eyes(g, [(19, 3)], 1); g.line([(24, 6), (28, 5 + f * 2)], fill=C("#e0405a"))
    two("ran", 30, 21, ran)
    def khi(g, f):
        c = C("#8a6242"); g.arc([0, 6, 12, 20], 60, 260, fill=c, width=2); ball(g, 13, 16, 6, 6, c); el(g, 6, 2, 20, 14, c); el(g, 4, 5, 8, 10, C("#e0b088")); el(g, 18, 5, 22, 10, C("#e0b088")); el(g, 8, 5, 18, 13, C("#e8c098")); eyes(g, [(10, 7), (15, 7)])
        g.line([(8, 16), (3, 12 + f * 6)], fill=c, width=3); g.line([(18, 16), (23, 18 - f * 6)], fill=c, width=3); g.rectangle([9, 21, 11, 24], fill=dark(c)); g.rectangle([15, 21, 17, 24], fill=dark(c))
    two("khi", 27, 26, khi)
    def bdao(g, f):
        c = C("#5a5478"); g.polygon([(3, 9), (22, 3 + f), (30, 9), (22, 14), (3, 13)], fill=C("#c8d0e4")); g.polygon([(3, 11), (24, 9), (30, 9), (22, 14), (3, 13)], fill=c); g.rectangle([0, 9, 7, 13], fill=C("#7a5636")); eyes(g, [(13, 7), (18, 7)]); [g.polygon([(6 + i * 6, 14), (12 + i * 6, 14), (8 + i * 6, 20 - f * 2 + i % 2 * 2)], fill=C("#3a3058")) for i in range(3)]
    two("bdao", 32, 23, bdao)
    def blua(g, f):
        for k, c in ((0, "#6a2a4a"), (3, "#d8482a"), (6, "#ffc04a")): g.polygon([(2 + k, 17), (6 + k * .5, 8 + f), (9, 1 + k), (13, 8 - f + k * .4), (17 - k * .4, 3 + k), (20 - k, 17)], fill=C(c)); el(g, 2 + k, 9 + k * .7, 20 - k, 24 - k, C(c))
        for x in (7, 13): g.rectangle([x, 14, x + 2, 16], fill=INK)
    two("blua", 23, 27, blua)
    def quyhang(g, f):
        c = C("#4a6a7a"); ball(g, 13, 17, 8, 7, c); el(g, 4, 3, 22, 18, c); g.polygon([(6, 6), (3, -1), (10, 3)], fill=C("#d8d0b8")); g.polygon([(20, 6), (23, -1), (16, 3)], fill=C("#d8d0b8"))
        for x in (8, 15): g.rectangle([x, 8, x + 3, 11], fill=C("#ffd23f")); g.rectangle([x + 1, 9, x + 2, 11], fill=INK)
        g.rectangle([9, 14, 17, 15], fill=INK); [g.polygon([(x, 14), (x + 2, 14), (x + 1, 17)], fill=C("#fff6d8")) for x in (9, 14)]
        g.line([(5, 17), (1, 22 - f * 4)], fill=c, width=3); g.line([(21, 17), (25, 18 + f * 4)], fill=c, width=3); g.rectangle([8, 23, 11, 26 - f], fill=dark(c)); g.rectangle([15, 23, 18, 25 + f], fill=dark(c))
    two("quyhang", 27, 28, quyhang)
    def chan(g, f):                                                 # chan tinh: ran lon co tay, vay xanh
        c, b = C("#3f7a4a"), C("#d8d890")
        for x, y, q in ((14, 62, 9), (26, 68, 11), (42, 70, 13), (58, 66, 13), (66, 54, 12), (58, 43, 12)): el(g, x - q, y - q * .8, x + q, y + q * .8, dark(c, .3)); el(g, x - q, y - q * .8, x + q - 2, y + q * .55, c); el(g, x - q * .5, y, x + q * .5, y + q * .6, b); g.arc([x - q, y - q * .8, x + q, y + q * .8], 190, 300, fill=lite(c, .3), width=2)
        g.polygon([(6, 60), (0, 50 + f * 4), (12, 54)], fill=C("#c8553d"))
        for s in (-1, 1): g.line([(54 + s * 10, 42), (54 + s * 24, 50 - f * 5 * s)], fill=dark(c, .15), width=6); [g.line([(54 + s * 24, 50 - f * 5 * s), (54 + s * 24 + d, 57 - f * 5 * s)], fill=C("#f4f0dc"), width=2) for d in (-4, 0, 4)]
        el(g, 34, 6, 74, 38, c); el(g, 38, 20, 70, 40, b)
        for x, s in ((40, -1), (66, 1)): g.polygon([(x - 4, 11), (x + 6 * s, -2), (x + 5, 11)], fill=C("#f0c040"))
        for s in (-1, 1): g.polygon([(54 + s * 4, 21), (54 + s * 16, 14), (54 + s * 15, 24)], fill=C("#ffe14d")); g.rectangle([54 + s * 10 - 1, 17, 54 + s * 10 + 1, 23], fill=INK)
        g.polygon([(40, 28), (68, 28), (64, 36), (44, 36)], fill=C("#5a1a2a")); [g.polygon([(x, 28), (x + 4, 28), (x + 2, 34)], fill=C("#fff6d8")) for x in (41, 48, 57, 64)]; g.line([(54, 34), (54, 42), (50 + f * 4, 47)], fill=C("#e0405a"), width=2)
        [g.polygon([(x, 8 + abs(54 - x) * .15), (x + 6, 8 + abs(54 - x) * .15), (x + 3, 0 + abs(54 - x) * .2)], fill=C("#c8553d")) for x in (46, 51, 56)]
    two("chan", 84, 82, chan)
    def dbang(g, f):
        c, d, y = C("#7a5236"), C("#4a3024"), C("#f0b030"); up = -18 if f else 14
        for s in (-1, 1):
            m = 56; g.polygon([(m + s * 8, 30), (m + s * 26, 24 + up), (m + s * 53, 22 + up * 1.2), (m + s * 46, 34 + up * .9), (m + s * 40, 46 + up * .7), (m + s * 28, 48 + up * .4), (m + s * 8, 50)], fill=d)
            g.polygon([(m + s * 8, 30), (m + s * 26, 26 + up), (m + s * 44, 26 + up), (m + s * 28, 40 + up * .5), (m + s * 8, 44)], fill=c); [g.line([(m + s * (16 + i * 8), 32 + up * .6), (m + s * (20 + i * 9), 44 + up * .8)], fill=C("#b8865a"), width=2) for i in range(3)]
        g.polygon([(46, 52), (66, 52), (72, 72), (56, 66), (40, 72)], fill=d); ball(g, 56, 42, 13, 17, c); [g.arc([48 + i % 2 * 6, 38 + i * 4, 60 + i % 2 * 6, 48 + i * 4], 20, 160, fill=C("#b8865a"), width=2) for i in range(4)]
        for x in (47, 61): g.line([(x + 2, 56), (x + 2, 66)], fill=y, width=4); [g.line([(x + 2, 66), (x + 2 + k, 71)], fill=y, width=2) for k in (-5, 0, 5)]
        el(g, 44, 8, 68, 32, C("#f4efe2")); g.polygon([(50, 21), (62, 21), (56, 35)], fill=y); g.line([(52, 23), (60, 23)], fill=C("#a8701a")); [g.polygon([(56 + s * 3, 17), (56 + s * 11, 12), (56 + s * 9, 20)], fill=C("#ff5a2a")) for s in (-1, 1)]; g.line([(45, 11), (53, 16)], fill=INK, width=2); g.line([(67, 11), (59, 16)], fill=INK, width=2)
        [g.polygon([(50 + i * 5, 10), (53 + i * 5, 1), (55 + i * 5, 10)], fill=C("#f4efe2")) for i in range(3)]
    two("dbang", 112, 76, dbang)
    def so(g, f):                                                   # so dua: qua dua biet lan
        b = f; el(g, 2, 4 + b, 23, 23, C("#6a4a30")); el(g, 4, 5 + b, 17, 16, C("#8a6444")); [g.line([(6 + i * 5, 5 + b), (4 + i * 6, 21)], fill=C("#54381f")) for i in range(4)]; el(g, 7, 10 + b, 19, 20, C("#f2cda4")); eyes(g, [(10, 13 + b), (15, 13 + b)]); g.line([(11, 18), (15, 18)], fill=C("#c86a5a")); g.polygon([(10, 5 + b), (13, 0 + b), (16, 5 + b)], fill=C("#7fae4a")); g.line([(16, 19), (26, 15 + b)], fill=C("#d9c26a"), width=2)
    two("so", 28, 26, so)
foes3()

# ---------------- canh vat ----------------
def leafy(w, h, c, seed, trunk="#7a5236", tr=3, tones=(.0,)):
    rnd = random.Random(seed); im, g = new(w, h); m = w // 2; t = C(trunk)
    g.polygon([(m - tr - 2, h - 2), (m - tr + 1, h * .45), (m + tr - 1, h * .45), (m + tr + 2, h - 2)], fill=t); g.rectangle([m + 1, h * .45, m + tr, h - 3], fill=dark(t))
    bl = [(rnd.uniform(.24, .76) * w, rnd.uniform(.2, .5) * h, rnd.uniform(.16, .24) * w) for _ in range(9)] + [(m, h * .33, w * .3)]
    for x, y, r in bl: el(g, x - r, y - r * .8 + 2, x + r, y + r * .8 + 3, dark(c, .42))
    for x, y, r in bl: el(g, x - r, y - r * .8, x + r, y + r * .8 - 1, c)
    for x, y, r in bl: el(g, x - r * .8, y - r * .75, x + r * .3, y + r * .05, lite(c, .22))
    a = np.array(im)
    for _ in range(int(w * h * .05)):
        x, y = rnd.randrange(w), rnd.randrange(int(h * .62))
        if a[y, x, 3] and x + 1 < w and a[y, x + 1, 3]: q = dark(c, .3) if rnd.random() < .6 else lite(c, .4); a[y, x] = q; a[y, x + 1] = q
    return outline(Image.fromarray(a))
def props():
    G = C("#4f9148")
    save("cay1", leafy(46, 58, G, 1), foot=[10, 6]); save("cay2", leafy(42, 52, C("#6ba344"), 2), foot=[10, 6]); save("cayda", leafy(118, 112, C("#3f8048"), 5, tr=11), foot=[34, 14])
    save("dao", leafy(44, 50, C("#e88aa0"), 4), foot=[10, 6]); save("bui", leafy(22, 18, G, 7, tr=1)); save("bui2", leafy(22, 18, C("#b59a4a"), 8, tr=1))
    for k in range(3):                                             # tre
        rnd = random.Random(k); im, g = new(44, 78); c = C("#7fae4a")
        for i in range(6):
            x = 9 + i * 5 + rnd.randint(-1, 1); top = rnd.randint(4, 18); lean = rnd.randint(-5, 5); q = mix(c, C("#4f8040"), (i % 3) * .35)
            g.line([(x, 76), (x + lean, top)], fill=q, width=3); g.line([(x + 1, 76), (x + lean + 1, top)], fill=dark(q), width=1)
            for y in range(top + 8, 74, 9): xx = x + lean * (76 - y) / (76 - top); g.line([(xx - 1, y), (xx + 1, y)], fill=lite(q, .5))
            for _ in range(7):
                y = rnd.randint(top, top + 34); xx = x + lean * (76 - y) / (76 - top); s = rnd.choice((-1, 1)); l = rnd.randint(5, 9); z = rnd.choice((c, lite(c), dark(c, .2), C("#4f8040")))
                g.polygon([(xx, y), (xx + s * l * .5, y - 1), (xx + s * l, y + 4), (xx + s * l * .4, y + 3)], fill=z)
        save(f"tre{k+1}", outline(im), foot=[26, 8])
    for k in range(2):                                             # cay kho
        im, g = new(44, 54); c = C("#8a6a4e")
        def br(x, y, a, l, w, n):
            x2, y2 = x + math.cos(a) * l, y + math.sin(a) * l; g.line([(x, y), (x2, y2)], fill=c, width=w)
            if w > 1: g.line([(x + w // 2, y), (x2 + w // 2 - 1, y2)], fill=dark(c))
            if n: br(x2, y2, a - .5 - k * .1, l * .7, max(1, w - 2), n - 1); br(x2, y2, a + .6, l * .66, max(1, w - 2), n - 1)
        br(22, 52, -math.pi / 2 + (.1 if k else -.08), 19, 6, 3); save(f"kho{k+1}", outline(im), foot=[10, 6])
    for k, (w, h, c) in enumerate(((26, 20, "#8f919e"), (38, 30, "#858896"), (24, 18, "#b08a62"))):
        im, g = new(w, h); q = C(c); p = [(2, h - 3), (w * .1, h * .45), (w * .35, 2), (w * .68, h * .12), (w * .93, h * .5), (w - 3, h - 3)]
        g.polygon(p, fill=q); g.polygon([(w * .55, h * .5), (w * .68, h * .12), (w * .93, h * .5), (w - 3, h - 3), (w * .5, h - 3)], fill=dark(q)); g.polygon([(w * .15, h * .45), (w * .35, 3), (w * .6, h * .16), (w * .4, h * .42)], fill=lite(q, .3)); save(f"da{k+1}", outline(im), foot=[w - 6, 8])
    def thatch(g, pts, c, y0, y1, seed=0):
        rnd = random.Random(seed); g.polygon(pts, fill=c); im2 = g._image; a = np.array(im2); mk = Image.new("L", im2.size); ImageDraw.Draw(mk).polygon(pts, fill=255); mk = np.array(mk) > 0
        for y in range(int(y0), int(y1)):
            for x in range(im2.width):
                if mk[y, x]:
                    v = (x * 7 + (y // 5) * 13) % 6; col = dark(c, .3) if y % 6 == 5 else (lite(c, .22) if v == 0 else (dark(c, .14) if v == 3 else c)); a[y, x] = col
        im2.paste(Image.fromarray(a))
    def house(name, w, h, roof, wall, stilt=0, door=True, tile=False):
        im, g = new(w, h); r, q = C(roof), C(wall); g._image = im; ry = int(h * .56); by = h - 3 - stilt
        if stilt:
            for x in range(8, w - 6, (w - 18) // 4): g.rectangle([x, by - 2, x + 3, h - 3], fill=C("#5b4028"))
            g.rectangle([9, by, w - 9, h - 8], fill=(40, 28, 40, 200))
            for x in range(8, w - 6, (w - 18) // 4): g.rectangle([x, by - 2, x + 3, h - 3], fill=C("#7a5636"))
        g.rectangle([7, ry - 6, w - 8, by], fill=q)
        for x in range(7, w - 8, 5): g.line([(x, ry), (x, by)], fill=dark(q, .22))
        g.rectangle([7, by - 2, w - 8, by], fill=dark(q, .4)); m = w // 2
        if door: g.rectangle([m - 7, ry + 3, m + 7, by], fill=C("#3a2430")); g.rectangle([m - 8, ry + 2, m + 8, ry + 3], fill=lite(q)); g.rectangle([m + 2, ry + 5, m + 7, by - 1], fill=C("#8a6040"))
        for s in (-1, 1): x = m + s * int(w * .29); g.rectangle([x - 5, ry + 5, x + 5, ry + 11], fill=C("#ffd98a")); g.line([(x, ry + 5), (x, ry + 11)], fill=dark(q)); g.rectangle([x - 6, ry + 4, x + 6, ry + 4], fill=lite(q))
        thatch(g, [(1, ry + 2), (w * .2, 5), (w * .8, 5), (w - 2, ry + 2)], r, 4, ry + 3); g.rectangle([w * .19, 3, w * .81, 6], fill=dark(r, .35))
        if stilt:
            for s in range(5): g.rectangle([m - 5 - s // 2, by + s * stilt // 5, m + 5 + s // 2, by + s * stilt // 5 + 1], fill=C("#c99a62"))
        save(name, outline(im), foot=[w - 14, 26])
    house("nhasan", 116, 98, "#b98f4e", "#9a6b42", 18); house("nha1", 88, 74, "#c0964e", "#d9c096"); house("nha2", 92, 74, "#b5553c", "#e6d6b4")
    im, g = new(32, 38); c = C("#e0b54e"); g._image = im; thatch(g, [(2, 34), (5, 16), (15, 2), (17, 2), (27, 16), (30, 34)], c, 2, 35); save("rom", outline(im), foot=[26, 10])
    im, g = new(32, 32); c = C("#9a9caa"); el(g, 3, 12, 28, 29, dark(c)); el(g, 3, 9, 28, 24, c); el(g, 7, 12, 24, 21, C("#2f5a80")); g.line([(10, 16), (15, 16)], fill=C("#8fd0ea")); [g.rectangle([x, 2, x + 2, 15], fill=C("#7a5636")) for x in (4, 25)]; g.rectangle([3, 1, 28, 3], fill=C("#a87a4c")); save("gieng", outline(im), foot=[26, 14])
    im, g = new(34, 18); c = C("#a87a4c")
    for x in range(3, 32, 7): g.rectangle([x, 2, x + 2, 15], fill=c); g.rectangle([x + 2, 3, x + 2, 15], fill=dark(c))
    for y in (6, 11): g.rectangle([1, y, 32, y + 1], fill=lite(c, .1))
    save("rao", outline(im), foot=[32, 5])
    im, g = new(56, 48); [g.rectangle([x, 16, x + 2, 44], fill=C("#7a5636")) for x in (5, 48)]; g.rectangle([4, 30, 51, 40], fill=C("#a87a4c")); g.rectangle([4, 36, 51, 40], fill=C("#7a5636"))
    for i, k in enumerate(("#d9534f", "#f0c040", "#7fae4a", "#e8923a", "#d9534f", "#c9a0e0")): el(g, 7 + i * 7, 25, 13 + i * 7, 31, C(k))
    for i in range(7): g.polygon([(2 + i * 7.3, 6), (9.3 + i * 7.3, 6), (9.3 + i * 7.3, 18), (2 + i * 7.3, 18)], fill=C("#c8413c") if i % 2 else C("#f0e2c0"))
    save("quan", outline(im), foot=[50, 14])
    im, g = new(44, 46); g.line([(8, 43), (14, 24)], fill=C("#7a5636"), width=3); g.line([(35, 43), (29, 24)], fill=C("#7a5636"), width=3); el(g, 5, 3, 38, 36, C("#8a4a2c")); el(g, 8, 6, 35, 33, C("#d9a65a")); el(g, 11, 9, 32, 30, C("#c08a42"))
    for i in range(12): a = i / 12 * math.tau; g.point((21.5 + math.cos(a) * 15, 19.5 + math.sin(a) * 15), fill=INK)
    g.polygon([(21.5 + math.cos(i * math.pi / 8) * (8 if i % 2 == 0 else 3.4), 19.5 + math.sin(i * math.pi / 8) * (8 if i % 2 == 0 else 3.4)) for i in range(16)], fill=C("#ffe08a")); save("trong", outline(im), foot=[30, 8])
    im, g = new(156, 122); c = C("#c9cede"); r = C("#3f8a86"); g._image = im                     # cong troi
    for x in (16, 116): g.rectangle([x, 44, x + 23, 118], fill=c); g.rectangle([x + 16, 44, x + 23, 118], fill=dark(c)); g.rectangle([x - 3, 110, x + 26, 118], fill=lite(c, .1)); [g.rectangle([x, y, x + 23, y], fill=dark(c, .2)) for y in range(54, 110, 10)]
    for x in (16, 116): g.arc([x + 3, 60, x + 18, 84], 60, 320, fill=C("#d9a441"), width=2)
    g.rectangle([10, 36, 145, 47], fill=C("#b5443c")); g.rectangle([10, 44, 145, 47], fill=C("#d9a441")); g.rectangle([54, 34, 101, 52], fill=C("#2b3a67")); g.rectangle([56, 36, 99, 50], outline=C("#ffe08a")); [g.rectangle([x, 40, x + 5, 46], fill=C("#ffe08a")) for x in (64, 75, 86)]
    thatch(g, [(2, 36), (24, 14), (131, 14), (153, 36)], r, 12, 37); g.polygon([(2, 36), (0, 27), (10, 34)], fill=r); g.polygon([(153, 36), (155, 27), (145, 34)], fill=r); g.rectangle([22, 10, 133, 14], fill=C("#d9a441")); el(g, 70, 1, 85, 14, C("#ffe08a")); save("cong", outline(im))
    im, g = new(54, 50); g.rectangle([3, 26, 34, 46], fill=C("#7c7f8c")); g.rectangle([10, 32, 27, 46], fill=INK); el(g, 12, 34, 25, 47, C("#f5862e")); el(g, 15, 38, 22, 47, C("#ffd65a")); g.rectangle([12, 4, 22, 27], fill=C("#8f919e")); g.rectangle([19, 4, 22, 27], fill=C("#5e6070")); g.rectangle([38, 36, 51, 39], fill=C("#4a4c5a")); g.rectangle([42, 39, 47, 46], fill=C("#7a5636")); save("nharen", outline(im), foot=[46, 14])
    im, g = new(14, 18); g.polygon([(7, 1), (12, 7), (7, 16), (2, 7)], fill=C("#4fc79a")); g.polygon([(7, 1), (7, 16), (2, 7)], fill=C("#a8f0d0")); save("manh", outline(im))
    for i, k in enumerate(("#f0d050", "#e87a8a", "#e8e8f8")):
        im, g = new(12, 12)
        for x, y in ((3, 4), (8, 3), (6, 8)): g.line([(x, y), (x, y + 3)], fill=C("#3f7a3c")); g.rectangle([x - 1, y - 1, x + 1, y + 1], fill=C(k)); g.point((x, y), fill=C("#fff6d8"))
        im.save(f"{OUT}/_hoa{i}.png")
    im, g = new(30, 26); g.polygon([(15, 1), (26, 14), (15, 24), (4, 14)], fill=C("#d9a441")); [g.line([(5, y), (25, y)], fill=C("#a8702c")) for y in (8, 13, 18)]; el(g, 11, 12, 18, 19, INK); save("to", outline(im)) 
    im, g = new(20, 10); el(g, 0, 0, 19, 9, (20, 16, 40, 90)); save("bong", im)
    im, g = new(14, 26); g.rectangle([6, 4, 8, 25], fill=C("#8a6040")); g.rectangle([8, 4, 8, 25], fill=C("#5b4028")); g.polygon([(3, 3), (10, 1), (13, 5), (12, 9), (3, 8)], fill=C("#cfd6e2")); g.line([(12, 4), (12, 9)], fill=(255, 255, 255, 255)); save("riu", outline(im))
props()
def props2():
    W = C("#7a5636")
    im, g = new(26, 62); c = C("#b8452e"); g.rectangle([7, 8, 18, 54], fill=c); g.rectangle([15, 8, 18, 54], fill=dark(c)); g.rectangle([8, 8, 9, 54], fill=lite(c)); g.rectangle([3, 53, 22, 59], fill=C("#a9a8b4")); g.rectangle([3, 57, 22, 59], fill=C("#74738a")); g.rectangle([4, 2, 21, 8], fill=C("#d9a441")); g.rectangle([7, 20, 18, 22], fill=C("#ffd86a")); save("cot", outline(im))
    im, g = new(30, 24); g.rectangle([5, 15, 24, 21], fill=C("#a9a8b4")); g.polygon([(9, 15), (9, 7), (13, 10), (16, 4), (20, 9), (20, 15)], fill=c); g.rectangle([22, 17, 28, 21], fill=dark(c)); save("cotgay", outline(im))
    im, g = new(40, 32); el(g, 3, 18, 14, 29, W); el(g, 25, 18, 36, 29, W); el(g, 6, 21, 11, 26, C("#d9a441")); el(g, 28, 21, 33, 26, C("#d9a441")); g.rectangle([2, 14, 37, 20], fill=C("#a87a4c")); g.polygon([(5, 14), (8, 6), (14, 3), (20, 7), (27, 4), (34, 9), (35, 14)], fill=C("#8d97b0")); g.line([(9, 8), (14, 5)], fill=C("#dfe6f5")); g.line([(22, 8), (27, 6)], fill=C("#dfe6f5")); save("xe", outline(im))
    im, g = new(58, 40); g.polygon([(2, 24), (55, 24), (47, 36), (11, 36)], fill=C("#8a6040")); g.polygon([(2, 24), (55, 24), (53, 27), (5, 27)], fill=C("#c99a62")); g.arc([14, 8, 42, 40], 180, 360, fill=C("#b98a4a"), width=9); [g.line([(x, 12), (x, 23)], fill=C("#8a6232")) for x in (18, 24, 31, 38)]; save("thuyen", outline(im))
    im, g = new(30, 30); g.rectangle([3, 9, 26, 27], outline=C("#c99a52"), width=2); [g.line([(x, 9), (x, 27)], fill=C("#c99a52")) for x in (9, 14, 20)]; g.arc([7, 1, 22, 16], 180, 360, fill=C("#c99a52"), width=2); el(g, 9, 14, 19, 23, C("#ffffff")); el(g, 16, 11, 21, 16, C("#ffffff")); g.line([(9, 18), (4, 24)], fill=C("#e8e8f0"), width=3); g.point((19, 13), fill=C("#c8413c")); save("tri", outline(im))
    im, g = new(24, 22); el(g, 3, 6, 20, 20, C("#4a4450")); g.rectangle([2, 7, 21, 9], fill=C("#74708a")); el(g, 5, 2, 18, 9, C("#f4f0e0")); g.point((9, 4), fill=C("#c9c4b0")); save("noi", outline(im))
    im, g = new(40, 40); [g.line([(6 + i * 7, 36), (33 - i * 7, 30)], fill=C("#7a5636"), width=3) for i in (0, 1)]; [g.polygon([(x, 34), (x + 4, 22), (x + 8, 34)], fill=C(k)) for x, k in ((9, "#f5862e"), (15, "#ffd65a"), (21, "#f5862e"))]; g.rectangle([6, 9, 33, 28], fill=C("#5a5464")); g.rectangle([4, 7, 35, 11], fill=C("#8a8598")); [g.rectangle([x, 3, x + 7, 9], fill=C("#5a9a42")) for x in (9, 17, 25)]; save("noibanh", outline(im))
    im, g = new(22, 20); el(g, 2, 4, 19, 18, C("#3f8a42")); [g.arc([5 + i * 4, 4, 11 + i * 4, 18], 90, 270, fill=C("#255a2c")) for i in range(3)]; g.line([(10, 4), (13, 1)], fill=C("#7a5636")); save("dua", outline(im))
    im, g = new(40, 26); el(g, 4, 8, 35, 23, C("#b98a24")); el(g, 6, 5, 33, 20, C("#f0c040")); [g.line([a, b], fill=C("#b98a24")) for a, b in (((13, 6), (17, 12)), ((26, 6), (22, 12)), ((17, 12), (22, 12)), ((17, 12), (13, 19)), ((22, 12), (27, 19)))]; el(g, 30, 8, 39, 17, C("#e8d070")); eyes(g, [(35, 11)]); g.rectangle([7, 20, 11, 24], fill=C("#d8b040")); g.rectangle([27, 20, 31, 24], fill=C("#d8b040")); save("rua", outline(im))
    im, g = new(34, 24); el(g, 3, 6, 30, 21, C("#c9c8d2")); el(g, 6, 5, 22, 14, C("#eceaf2")); save("tda", outline(im))
    im, g = new(26, 70); g.rectangle([11, 18, 14, 67], fill=C("#b8b49a")); [g.line([(11, y), (14, y)], fill=C("#7a7660")) for y in range(24, 66, 6)]
    for a in range(-160, 0, 26): g.line([(12, 16), (12 + math.cos(math.radians(a)) * 12, 16 + math.sin(math.radians(a)) * 13 + 3)], fill=C("#4f9a48"), width=3)
    [el(g, x, 18, x + 4, 23, C("#e8923a")) for x in (7, 11, 15)]; save("tcau", outline(im), foot=[6, 5])
    im, g = new(28, 34); [g.line([(5 + i * 6, 31), (9 + i * 4, 18), (6 + i * 6, 4)], fill=C("#3f7a3c"), width=2) for i in range(3)]; [g.polygon([(x, y), (x + 6, y - 3), (x + 7, y + 4)], fill=C("#6ab050")) for x, y in ((3, 8), (12, 6), (18, 11), (6, 17), (15, 20), (3, 26), (18, 28))]; save("tday", outline(im))
    im, g = new(150, 96); g._image = im; q = C("#b8452e"); g.rectangle([14, 48, 135, 84], fill=C("#e6d0a0")); [g.rectangle([x, 46, x + 6, 86], fill=q) for x in (14, 42, 101, 129)]; g.rectangle([64, 54, 85, 86], fill=C("#3a2430")); g.rectangle([62, 52, 87, 54], fill=C("#d9a441")); g.rectangle([6, 86, 143, 92], fill=C("#a9a8b4"))
    for pts in ([(2, 48), (26, 24), (123, 24), (147, 48)], [(34, 24), (50, 6), (99, 6), (115, 24)]): g.polygon(pts, fill=C("#8a4a2c")); [g.line([(x, pts[1][1]), (x + (x - 75) * .16, pts[0][1])], fill=C("#6a3420")) for x in range(pts[1][0] + 2, pts[2][0], 7)]; g.line([pts[0], pts[3]], fill=C("#d9a441"), width=2)
    el(g, 68, 28, 81, 41, C("#ffd86a")); save("dien", outline(im), foot=[136, 24])
    im, g = new(34, 60)                                             # cot co hieu, trong ngoai thanh
    g.rectangle([5, 4, 7, 57], fill=W); [g.rectangle([8 + i, 6 + i, 31 - i, 29 - i], fill=C(k)) for i, k in ((0, "#c8413c"), (3, "#f0c040"), (6, "#4f9a48"), (9, "#4f7fc0"))]; save("co", outline(im), foot=[6, 5])
    im, g = new(54, 30)                                             # ke dat giu de
    for r, n in ((0, 4), (1, 3), (2, 2)):
        for i in range(n): x = 4 + r * 6 + i * 12; y = 20 - r * 7; g.rounded_rectangle([x, y, x + 11, y + 7], 3, fill=C("#b98a52")); g.line([(x + 2, y + 1), (x + 8, y + 1)], fill=C("#e0b878")); g.line([(x + 1, y + 7), (x + 10, y + 7)], fill=C("#7a5636"))
    [g.line([(x, 6), (x, 28)], fill=C("#8fae5a"), width=2) for x in (2, 51)]; save("ke_de", outline(im))
def props4():
    t = leafy(176, 156, C("#478a4a"), 15, tr=17); g = ImageDraw.Draw(t); [g.line([(x, 62), (x + (x - 88) * .08, 148)], fill=C("#8a6444"), width=2) for x in (58, 70, 106, 118)]; [g.polygon([(88 + s * 14, 128), (88 + s * 44, 150), (88 + s * 12, 150)], fill=C("#6a4630")) for s in (-1, 1)]; save("dathan", t, foot=[56, 18])
    im, g = new(96, 78); g._image = im; g.rectangle([14, 38, 81, 70], fill=C("#8a8494")); [g.line([(14, y), (81, y)], fill=C("#6a6478")) for y in (46, 54, 62)]; g.rectangle([36, 44, 59, 70], fill=C("#1d1a26")); el(g, 42, 52, 46, 56, C("#ffd23f")); el(g, 50, 52, 54, 56, C("#ffd23f")); g.rectangle([8, 69, 87, 75], fill=C("#74708a"))
    g.polygon([(3, 38), (22, 16), (73, 16), (92, 38)], fill=C("#5a4a5a")); [g.line([(x, 17), (x + (x - 48) * .35, 37)], fill=C("#463a4a")) for x in range(26, 74, 7)]; g.line([(3, 38), (92, 38)], fill=C("#b5443c"), width=3); g.polygon([(20, 18), (12, 8), (28, 15)], fill=C("#b5443c")); g.polygon([(75, 18), (83, 8), (67, 15)], fill=C("#b5443c")); save("mieu", outline(im), foot=[80, 24])
    for k, (w, h) in enumerate(((24, 44), (34, 30))):
        im, g = new(w, h); q = C("#6a6480"); g.polygon([(2, h - 3), (w * .4, 2), (w * .62, h * .3), (w - 3, h - 3)], fill=q); g.polygon([(w * .5, h - 3), (w * .4, 2), (w * .62, h * .3), (w - 3, h - 3)], fill=dark(q)); g.line([(w * .3, h * .5), (w * .38, 6)], fill=lite(q, .3), width=2); save(f"nhu{k+1}", outline(im), foot=[w - 6, 8])
    im, g = new(26, 30); [g.polygon([(x, 27), (x - 2, y + 5), (x + 2, y), (x + 6, y + 6), (x + 5, 27)], fill=C(k)) for x, y, k in ((4, 12, "#4fb8c8"), (16, 9, "#5fc8d8"), (10, 2, "#a8f0f4"))]; save("tinh", outline(im), foot=[20, 7])
    im, g = new(40, 30); [el(g, x, 16, x + 11, 27, C("#6a5a54")) for x in (2, 15, 28)]; [g.polygon([(x, 20), (x + 4, 7), (x + 8, 20)], fill=C(k)) for x, k in ((9, "#d8482a"), (15, "#ffc04a"), (21, "#f5862e"))]; save("bep", outline(im), foot=[36, 10])
    im, g = new(44, 32); c = C("#c8854a"); ball(g, 20, 14, 15, 8, c); el(g, 10, 8, 18, 16, C("#f4ead8")); el(g, 20, 10, 27, 17, C("#f4ead8")); [g.rectangle([x, 20, x + 3, 28], fill=dark(c)) for x in (8, 14, 25, 30)]; el(g, 29, 5, 41, 18, c); g.polygon([(31, 6), (28, 0), (34, 4)], fill=C("#efe2c0")); g.polygon([(38, 6), (42, 0), (35, 4)], fill=C("#efe2c0")); el(g, 32, 12, 41, 18, C("#f0c8a8")); eyes(g, [(33, 9), (38, 9)]); save("bo", outline(im))
    im, g = new(18, 14); g.rectangle([2, 2, 15, 11], fill=C("#f4ead0")); g.line([(2, 2), (8, 7), (15, 2)], fill=C("#a8703a")); g.rectangle([7, 6, 10, 9], fill=C("#c8413c")); save("thu", outline(im))
    im, g = new(26, 60); [g.rectangle([10, y, 15, y + 8], fill=C("#7fae4a" if i % 2 else "#93c25a")) for i, y in enumerate(range(2, 54, 9))]; [g.rectangle([9, y, 16, y + 1], fill=C("#d8e8a0")) for y in range(2, 58, 9)]; [g.polygon([(12, y), (22, y - 4), (17, y + 2)], fill=C("#5a9a3a")) for y in (12, 30)]; save("tredot", outline(im))
    im, g = new(22, 16); [g.line([(2 + i * 6, 14), (5 + i * 5, 6 - i % 2 * 4), (10 + i * 4, 13)], fill=C("#7a5636"), width=3) for i in range(3)]; save("re", outline(im))
    im, g = new(44, 38); c = C("#8a6242"); [g.rectangle([x, 4, x + 3, 34], fill=c) for x in (3, 37)]; [g.rectangle([3, y, 40, y + 3], fill=lite(c)) for y in (4, 20)]; [g.line([(x, 8), (x, 19)], fill=C("#f4ead0")) for x in range(8, 37, 3)]; g.rectangle([8, 24, 35, 30], fill=C("#c84a5a")); [g.line([(x, 24), (x, 30)], fill=C("#f0c050")) for x in range(10, 35, 5)]; save("khungcui", outline(im))
    im, g = new(20, 22); ball(g, 10, 13, 8, 7, C("#f5b52e")); g.polygon([(10, 6), (4, 2), (10, 4), (16, 1), (12, 6)], fill=C("#5a9a3a")); save("thi", outline(im))

def props5():
    def two(n, w, h, f):
        fr = []
        for i in range(2): im, g = new(w, h); f(g, i); fr.append(outline(im))
        save(n, sheet(fr), 2)
    def vlac(g, f):                                                 # vong lac: bong nguoi duoi song, hai tay voi
        c = C("#7fb8c0"); el(g, 6, 2, 22, 19, c); g.polygon([(6, 11), (22, 11), (24, 25 + f), (19, 22), (15, 28 - f), (11, 22), (5, 26 - f)], fill=c); g.polygon([(6, 5), (14, 0), (22, 5), (23, 15), (20, 9), (8, 9), (5, 15)], fill=C("#2f4a5a"))
        for x in (10, 16): g.rectangle([x, 10, x + 2, 13], fill=C("#e8ffff")); g.point((x + 1, 12), fill=INK)
        el(g, 12, 15, 16, 19, C("#2f4a5a")); g.line([(6, 17), (1, 12 + f * 4)], fill=lite(c), width=3); g.line([(22, 17), (27, 16 - f * 4)], fill=lite(c), width=3)
    two("vlac", 29, 30, vlac)
    def bua(g, f):                                                  # bua song: to giay vang co mat
        q = f * 2; g.polygon([(5, 2 + q), (19, 1), (20 - q, 25), (13, 23 + q), (4, 26)], fill=C("#f0d060")); g.polygon([(5, 2 + q), (19, 1), (19, 5), (5, 6 + q)], fill=C("#c8413c")); eyes(g, [(8, 9), (15, 9)], 1); g.line([(8, 13), (12, 15), (16, 13)], fill=C("#c8413c"), width=2)
        for y in (17, 20): g.line([(8, y), (11, y + 2), (14, y), (17, y + 1)], fill=C("#c8413c"))
        g.line([(4, 15), (0, 11 + q)], fill=C("#d8b040"), width=2); g.line([(20, 14), (24, 18 - q)], fill=C("#d8b040"), width=2)
    two("bua", 25, 28, bua)
    def ngua(g, f):                                                 # ngua chien
        c, d = C("#8a5a3a"), C("#3a2a24")
        for i, x in enumerate((14, 21, 38, 45)):
            k = (6 if (i + f) % 2 else -5); g.line([(x, 28), (x + k * .5, 36), (x + k, 43)], fill=dark(c, .2 if i % 2 else .05), width=4); g.line([(x + k - 1, 43), (x + k + 2, 43)], fill=INK, width=2)
        g.polygon([(11, 20), (2, 17 + f * 4), (0, 32 - f * 3), (6, 27), (12, 26)], fill=d); el(g, 9, 14, 51, 32, c); el(g, 12, 14, 44, 24, lite(c, .15)); g.polygon([(40, 18), (50, 3), (57, 8), (51, 27)], fill=c); g.polygon([(49, 3), (56, 1), (66, 10), (64, 15), (54, 13)], fill=c); g.polygon([(50, 3), (52, -2), (55, 3)], fill=c)
        g.polygon([(39, 17), (47, 2), (51, 3), (45, 18)], fill=d); eyes(g, [(57, 5)], 1); g.line([(60, 8), (62, 14)], fill=C("#d9a441"), width=1); g.rectangle([22, 13, 36, 21], fill=C("#a83a2a")); g.rectangle([22, 20, 36, 21], fill=C("#f0c850"))
    two("ngua", 68, 46, ngua)
    im, g = new(26, 62); w = C("#7a5a42"); g.polygon([(7, 8), (12, 1), (18, 8), (17, 57), (12, 61), (8, 57)], fill=w); g.rectangle([15, 9, 17, 56], fill=dark(w)); [g.line([(8, y), (16, y + 1)], fill=dark(w, .45)) for y in (14, 47, 53)]
    g.rectangle([5, 18, 20, 41], fill=C("#f0d060")); g.rectangle([5, 18, 20, 21], fill=C("#c8413c")); [g.line([(8, y), (12, y + 3), (17, y)], fill=C("#c8413c"), width=2) for y in (25, 30, 35)]; g.rectangle([4, 43, 20, 45], fill=C("#a83a2a")); save("cocyem", outline(im))
    im, g = new(26, 16); el(g, 3, 6, 22, 14, C("#4a3a30")); g.polygon([(8, 9), (10, 2), (13, 6), (16, 1), (17, 9)], fill=w); save("cocgay", outline(im))
    im, g = new(58, 44); b = C("#b98a3a")                            # trong dong
    g.polygon([(6, 12), (51, 12), (45, 24), (52, 40), (5, 40), (12, 24)], fill=b); g.polygon([(33, 12), (51, 12), (45, 24), (52, 40), (33, 40)], fill=dark(b, .2)); [g.line([(9, y), (48, y)], fill=dark(b, .4)) for y in (24, 35)]; [g.arc([x, 25, x + 7, 33], 0, 360, fill=lite(b, .3)) for x in range(12, 44, 8)]
    el(g, 4, 2, 53, 20, lite(b, .25)); g.arc([10, 5, 47, 17], 0, 360, fill=dark(b, .35), width=1); [g.line([(28, 11), (28 + math.cos(a) * 11, 11 + math.sin(a) * 4)], fill=C("#fff0b0"), width=2) for a in [math.pi * i / 5 for i in range(10)]]; save("trongda", outline(im), foot=[48, 12])
    im, g = new(84, 30); w = C("#7a5636"); g.rounded_rectangle([3, 8, 78, 25], 8, fill=w); g.rectangle([10, 9, 70, 12], fill=lite(w, .2)); [g.line([(x, 14 + x % 5), (x + 14, 14 + x % 5)], fill=dark(w, .35)) for x in (12, 30, 48)]; el(g, 66, 8, 80, 25, C("#d9b07a")); el(g, 69, 12, 77, 21, C("#b98a52")); g.polygon([(24, 8), (28, 1), (34, 3), (30, 9)], fill=C("#6fae4a")); el(g, 38, 13, 50, 22, C("#ffe9a8")); el(g, 41, 15, 47, 20, C("#fff8e0")); save("gothan", outline(im))
    im, g = new(132, 92); g._image = im; w = C("#7a5636")            # quan nuoc ben duong
    g.rectangle([16, 42, 115, 80], fill=C("#d8b888")); [g.line([(16, y), (115, y)], fill=C("#b8945e")) for y in range(48, 80, 7)]; g.rectangle([46, 48, 100, 80], fill=C("#3a2a30")); [g.rectangle([x, 40, x + 4, 86], fill=w) for x in (12, 42, 100, 116)]
    g.polygon([(2, 44), (24, 10), (107, 10), (130, 44)], fill=C("#c8a050")); [g.line([(24 + i * 8, 11), (4 + i * 12.2, 43)], fill=C("#a07c38"), width=2) for i in range(11)]; g.line([(24, 11), (107, 11)], fill=C("#e8cc80"), width=3)
    g.rectangle([44, 66, 102, 72], fill=C("#a87a4c")); g.rectangle([44, 72, 102, 86], fill=dark(w, .1)); [el(g, x, 58, x + 9, 67, C(k)) for x, k in ((50, "#5a8a6a"), (63, "#b8683a"), (76, "#5a8a6a"))]; [el(g, x, 60, x + 7, 66, C("#f0c040")) for x in (88, 93)]
    [el(g, x, 44, x + 9, 56, C("#e0483a")) for x in (24, 106)]; g.rectangle([8, 86, 121, 89], fill=C("#8a7a64")); save("quannuoc", outline(im), foot=[116, 22])
    im, g = new(44, 40); g.rectangle([3, 16, 40, 22], fill=C("#a83a2a")); g.rectangle([6, 22, 9, 37], fill=C("#7a2a20")); g.rectangle([34, 22, 37, 37], fill=C("#7a2a20")); [g.line([(x, 15), (x, 5)], fill=C("#c86a4a")) for x in (19, 22, 25)]; [g.point((x, 4), fill=C("#ffd23f")) for x in (19, 22, 25)]; el(g, 16, 11, 28, 18, C("#8a8498")); [el(g, x, 8, x + 7, 16, C(k)) for x, k in ((5, "#f0b040"), (31, "#e8e4f0"))]; g.line([(3, 16), (40, 16)], fill=C("#f0c850")); save("dan", outline(im))
    im, g = new(20, 30); [g.polygon([(x, 28), (x + 1, 6 + y), (x + 3, 1 + y), (x + 5, 6 + y), (x + 5, 28)], fill=C(k)) for x, y, k in ((1, 3, "#8a6a3a"), (7, 0, "#a8844a"), (13, 4, "#8a6a3a"))]; g.rectangle([0, 17, 19, 19], fill=C("#5a3a24")); save("chong", outline(im))
    im, g = new(20, 20); c = C("#a8683a"); el(g, 2, 6, 17, 18, c); g.polygon([(6, 7), (4, 1), (15, 1), (13, 7)], fill=c); g.line([(6, 7), (13, 7)], fill=C("#f0c850"), width=2); el(g, 7, 10, 12, 15, C("#ffd86a")); save("tui", outline(im))
    im, g = new(150, 92); g._image = im; q = C("#7a3a2a")            # dinh lang
    g.rectangle([18, 46, 131, 80], fill=C("#a8683a")); [g.line([(x, 46), (x, 80)], fill=C("#7a4a28")) for x in range(24, 130, 7)]; [g.rectangle([x, 44, x + 5, 84], fill=q) for x in (16, 46, 98, 128)]; g.rectangle([62, 52, 87, 82], fill=C("#2a1a20")); el(g, 70, 58, 79, 68, C("#ffd86a")); g.rectangle([8, 82, 141, 88], fill=C("#a9a8b4"))
    g.polygon([(0, 36), (8, 42), (30, 14), (119, 14), (141, 42), (149, 36), (143, 50), (6, 50)], fill=C("#6a4a44")); [g.line([(x, 15), (x + (x - 75) * .28, 48)], fill=C("#4a3230")) for x in range(34, 118, 6)]; g.line([(30, 14), (119, 14)], fill=C("#d9a441"), width=3); [g.arc([x, 4, x + 14, 18], a, a + 150, fill=C("#d9a441"), width=3) for x, a in ((22, 180), (113, 210))]; el(g, 70, 4, 79, 13, C("#ffd86a")); save("dinh", outline(im), foot=[134, 24])

def props6():
    def two(n, w, h, f):
        fr = []
        for i in range(2): im, g = new(w, h); f(g, i); fr.append(outline(im))
        save(n, sheet(fr), 2)
    def bongr(g, f):                                                # bong rung: khoi den mat lua, sung canh cay
        c = C("#3a3450"); g.polygon([(5, 9), (13, 2), (22, 9), (25, 22 + f), (20, 19), (17, 27 - f), (13, 20), (8, 27 - f), (6, 19), (1, 23 + f)], fill=c); g.polygon([(9, 7), (13, 3), (18, 7), (17, 12), (10, 12)], fill=lite(c, .2))
        for s in (-1, 1): g.line([(13 + s * 4, 5), (13 + s * 9, 0 + f)], fill=C("#5a4a3a"), width=2); g.line([(13 + s * 7, 2), (13 + s * 11, 4)], fill=C("#5a4a3a"))
        for x in (9, 15): g.rectangle([x, 9, x + 2, 11], fill=C("#ff9a4a")); g.point((x + 1, 10), fill=C("#fff0b0"))
    two("bongr", 28, 29, bongr)
    def marung(g, f):                                               # ma rung: toc dai, ao la, mieng rong
        c = C("#7a9a6a"); g.polygon([(6, 12), (22, 12), (26, 30 - f), (20, 27), (14, 31), (8, 27), (2, 30 - f)], fill=c); [g.polygon([(x, 16), (x + 4, 16), (x + 2, 25)], fill=dark(c, .3)) for x in (5, 11, 18)]
        el(g, 5, 1, 23, 18, C("#c8d0a8")); g.polygon([(4, 9), (6, 1), (14, -1), (22, 1), (24, 9), (26, 22 + f), (22, 15), (21, 6), (7, 6), (6, 15), (2, 22 + f)], fill=C("#24302a")); eyes(g, [(9, 8), (17, 8)], 1); el(g, 11, 12, 17, 15 + f * 2, C("#7a2030"))
        g.line([(5, 18), (0, 13 + f * 5)], fill=C("#c8d0a8"), width=2); g.line([(23, 18), (28, 17 - f * 4)], fill=C("#c8d0a8"), width=2)
    two("marung", 30, 33, marung)
    def horung(g, f):                                               # ho rung: to hon ho doi, long sam, soc den
        c = C("#c8702a"); g.line([(5, 13), (1, 5 + f * 2), (4, 2 + f)], fill=c, width=3); ball(g, 17, 15, 13, 8, c)
        for x in (8, 13, 18, 23): g.line([(x, 8), (x + 2, 13), (x, 18)], fill=C("#2a2030"), width=2)
        for x, k in ((7, f), (13, 1 - f), (20, f), (25, 1 - f)): g.rectangle([x, 21, x + 3, 26 - k], fill=dark(c)); g.line([(x, 26 - k), (x + 3, 26 - k)], fill=C("#fff0d0"))
        el(g, 22, 2, 38, 18, c); el(g, 22, 0, 27, 6, c); el(g, 33, 0, 38, 6, c); [g.line([(x, 2), (x, 6)], fill=C("#2a2030"), width=1) for x in (28, 30, 32)]; el(g, 26, 10, 36, 18, C("#fff0d0")); eyes(g, [(25, 8), (33, 8)], 1); g.line([(29, 16), (29, 19)], fill=C("#ffffff")); g.line([(33, 16), (33, 19)], fill=C("#ffffff"))
    two("horung", 42, 30, horung)
    def tho(g, f):                                                  # tho than: tai dai, khan soc
        c = C("#f0ece4"); [g.polygon([(x, 12), (x - 1 + f * k, 1), (x + 3 + f * k, 0), (x + 4, 12)], fill=c) for x, k in ((7, -1), (14, 1))]; [g.line([(x + 1, 10), (x + 1, 3)], fill=C("#f0a8b0"), width=1) for x in (8, 15)]
        ball(g, 12, 22, 8, 7, c); el(g, 4, 8, 21, 20, c); eyes(g, [(8, 12), (15, 12)], 1); el(g, 11, 15, 14, 17, C("#e08a94")); g.rectangle([6, 19, 19, 21], fill=C("#c8413c")); [g.point((x, 20), fill=C("#ffffff")) for x in range(7, 19, 2)]
        el(g, 5, 26 - f, 11, 30, c); el(g, 14, 26 + f - 1, 20, 30, c); el(g, 19, 20, 24, 25, c)
    two("tho", 26, 32, tho)
    def casau(g, f):                                                # ca sau nhin tu tren xuong: lung lam cau
        c = C("#5a7a4a"); g.polygon([(0, 13 + f * 3), (12, 9), (12, 19)], fill=c); el(g, 8, 4, 48, 24, c); el(g, 12, 7, 44, 19, lite(c, .18)); [g.polygon([(x, 14), (x + 3, 9), (x + 6, 14), (x + 3, 17)], fill=dark(c, .3)) for x in range(13, 42, 7)]
        for x in (14, 38): g.line([(x, 6), (x - 3, 1)], fill=c, width=3); g.line([(x, 22), (x - 3, 27)], fill=c, width=3)
        g.polygon([(46, 8), (64, 11), (66, 14), (64, 17), (46, 20)], fill=c); [el(g, 47, y, 52, y + 5, C("#e8d860")) for y in (6, 17)]; [g.rectangle([49, y + 1, 50, y + 4], fill=INK) for y in (6, 17)]; [g.point((63, y), fill=INK) for y in (13, 15)]
    two("casau", 68, 29, casau)
    im, g = new(30, 40); w = C("#a8683a")                           # re cay chu dong
    g.polygon([(4, 38), (6, 22), (2, 10), (9, 2), (16, 0), (22, 5), (18, 9), (13, 8), (12, 14), (17, 24), (20, 38)], fill=w); g.polygon([(12, 14), (17, 24), (20, 38), (14, 38), (11, 24)], fill=dark(w, .3)); [g.line([(6 + y % 3, y), (13, y + 1)], fill=lite(w, .45)) for y in (12, 18, 24, 30)]; el(g, 0, 33, 26, 39, C("#6a4a34")); save("rechu", outline(im))
    im, g = new(210, 190); g._image = im; w = C("#a8602f"); r = random.Random(9)                 # cay chu dong: than dong la dong qua thiec
    g.polygon([(82, 186), (88, 90), (122, 90), (130, 186), (156, 188), (138, 176), (134, 172), (130, 188), (82, 188), (76, 172), (70, 178), (52, 188)], fill=w); g.polygon([(110, 90), (122, 90), (130, 186), (112, 186)], fill=dark(w, .28)); [g.line([(90 + r.randint(0, 6), y), (104 + r.randint(0, 8), y + 3)], fill=lite(w, .5)) for y in range(98, 180, 8)]
    for a, b in (((94, 104), (40, 72)), ((116, 104), (172, 70)), ((104, 94), (104, 40)), ((98, 96), (64, 38)), ((112, 96), (146, 36))): g.line([a, b], fill=w, width=9)
    bl = [(r.uniform(.14, .86) * 210, r.uniform(.10, .45) * 190, r.uniform(18, 30)) for _ in range(22)]; c = C("#c8963a")
    for x, y, q in bl: el(g, x - q, y - q * .7 + 4, x + q, y + q * .7 + 5, C("#6a4426"))
    for x, y, q in bl: el(g, x - q, y - q * .7, x + q, y + q * .7, c)
    for x, y, q in bl: el(g, x - q * .75, y - q * .65, x + q * .25, y, lite(c, .35))
    for _ in range(260):
        x, y = r.randint(8, 200), r.randint(8, 104)
        if im.getpixel((x, y))[3]: g.line([(x, y), (x + 3, y + 1)], fill=r.choice((C("#fff0a0"), C("#8a5a2a"), C("#5a9a7a"))))
    for _ in range(13): x, y = r.randint(30, 180), r.randint(50, 108); el(g, x - 5, y - 5, x + 5, y + 5, C("#c8ccd8")); el(g, x - 4, y - 4, x, y, C("#ffffff"))
    save("caychu", outline(im), foot=[60, 18])
    im, g = new(92, 44); g.polygon([(14, 40), (22, 14), (70, 14), (78, 40)], fill=w); [g.line([(x, 18), (x - 3, 39)], fill=dark(w, .3), width=2) for x in (30, 42, 56, 66)]; el(g, 20, 4, 72, 24, C("#e8b060")); g.arc([28, 7, 64, 21], 0, 360, fill=C("#a8702f"), width=2); g.arc([38, 10, 54, 18], 0, 360, fill=C("#a8702f"), width=2)
    g.line([(60, 10), (64, 0)], fill=C("#6fae4a"), width=2); el(g, 62, 0, 70, 5, C("#8fcf6a")); el(g, 56, 1, 63, 5, C("#8fcf6a")); save("gocchu", outline(im), foot=[60, 18])
    for k in range(2):                                              # cay sap den: than nhoe, sap ro giot
        im, g = new(46, 74); c = C("#2f2a3a"); r = random.Random(k); g.polygon([(16, 72), (19, 30), (27, 30), (31, 72)], fill=C("#3a3044")); el(g, 4, 6, 42, 36, c); el(g, 0 + k * 4, 14, 24 + k * 4, 38, c); el(g, 22, 12 - k * 4, 45, 34, c); el(g, 8, 8, 26, 20, C("#4a4458"))
        for x in range(5, 42, 5): h = r.randint(6, 20); g.rounded_rectangle([x, 28, x + 3, 32 + h], 2, fill=C("#1e1a28") if x % 2 else c); g.point((x + 1, 31), fill=C("#8a84a0"))
        el(g, 6, 66, 40, 73, C("#241f30")); save(f"caysap{k+1}", outline(im), foot=[14, 6])
    im, g = new(74, 44); w = C("#8a6a44"); r = random.Random(3)      # re noi tren sap: cho dung duoc
    el(g, 8, 8, 65, 36, C("#6a4e34")); [g.line([(37, 22), (37 + math.cos(a) * 34, 22 + math.sin(a) * 19)], fill=w, width=6) for a in [i * math.pi / 4 + .2 for i in range(8)]]; [g.line([(37, 21), (37 + math.cos(a) * 30, 21 + math.sin(a) * 16)], fill=lite(w, .3), width=2) for a in [i * math.pi / 4 + .2 for i in range(8)]]; el(g, 22, 13, 52, 30, w); el(g, 26, 15, 45, 25, lite(w, .25)); save("resap", outline(im))
    im, g = new(150, 130); g._image = im; q = C("#e8a030")           # nha cua Nu than Mat Troi
    [g.polygon([(74, 46), (74 + math.cos(a) * 70, 46 + math.sin(a) * 44), (74 + math.cos(a + .16) * 70, 46 + math.sin(a + .16) * 44)], fill=C("#ffd86a")) for a in [i * math.pi / 8 for i in range(16)]]; el(g, 40, 14, 108, 78, C("#fff0a0")); el(g, 46, 20, 102, 72, C("#ffc84a"))
    g.rectangle([26, 70, 122, 106], fill=q); [g.line([(x, 70), (x, 106)], fill=dark(q, .2)) for x in range(32, 122, 8)]; [g.rectangle([x, 100, x + 5, 126], fill=C("#a8602f")) for x in (26, 56, 88, 117)]; g.polygon([(12, 74), (34, 44), (114, 44), (136, 74)], fill=C("#c8482a")); g.line([(34, 44), (114, 44)], fill=C("#ffe08a"), width=4); [g.line([(34 + i * 9, 46), (18 + i * 12.6, 73)], fill=C("#8a2a20"), width=2) for i in range(1, 9)]
    g.rectangle([64, 78, 84, 106], fill=C("#fff8d0")); g.polygon([(62, 106), (86, 106), (92, 128), (56, 128)], fill=C("#b8743a")); [g.line([(60 - i, 110 + i * 5), (88 + i, 110 + i * 5)], fill=C("#7a4a28"), width=2) for i in range(4)]; save("nhatroi", outline(im), foot=[110, 26])
    im, g = new(70, 118); w = C("#8a7a64"); g.polygon([(26, 114), (30, 30), (40, 30), (45, 114), (58, 116), (50, 104), (22, 104), (12, 116)], fill=w); g.rectangle([36, 30, 40, 112], fill=dark(w)); im2 = leafy(66, 60, C("#4a8a4a"), 21, tr=1); im.alpha_composite(im2, (2, 0)); save("caydau", outline(im), foot=[20, 8])      # cay dau ao Ba Om
    im, g = new(20, 26); g.line([(10, 0), (10, 5)], fill=C("#5a3a24"), width=2); g.polygon([(5, 5), (15, 5), (18, 12), (15, 21), (5, 21), (2, 12)], fill=C("#e8b84a")); el(g, 5, 8, 15, 19, C("#fff4c0")); g.rectangle([6, 21, 14, 23], fill=C("#a83a2a")); save("denao", outline(im))
    im, g = new(26, 18); [g.line([(3 + i, 5 + i * 3), (22 - i % 2 * 2, 3 + i * 3)], fill=C(k), width=4) for i, k in enumerate(("#a87a4c", "#8a6040", "#b98a52", "#7a5236"))]; g.line([(11, 2), (13, 16)], fill=C("#e0c888"), width=2); save("cui", outline(im))
    im, g = new(46, 28); [el(g, x, y, x + 9, y + 7, C("#8d8d98")) for x, y in ((1, 12), (8, 18), (18, 20), (28, 18), (35, 12), (6, 7), (30, 7))]; g.line([(12, 20), (32, 9)], fill=C("#6a4430"), width=4); g.line([(12, 9), (32, 20)], fill=C("#7a5236"), width=4); save("beplua", outline(im))
    im, g = new(48, 34); w = C("#8a5a34"); g.line([(4, 24), (30, 22)], fill=w, width=5); g.line([(30, 22), (45, 5)], fill=w, width=4); g.line([(8, 23), (14, 8), (22, 6)], fill=w, width=4); g.polygon([(0, 22), (12, 21), (15, 32), (5, 31)], fill=C("#a9b0c0")); g.line([(1, 23), (6, 31)], fill=C("#eef2fa"), width=2); save("cay", outline(im))
    im, g = new(126, 128); g._image = im; w = C("#8a5a34")           # nha rong: mai cao vut
    [g.rectangle([x, 96, x + 5, 124], fill=dark(w, .1)) for x in (16, 44, 76, 104)]; g.rectangle([12, 76, 113, 102], fill=C("#b98a52")); [g.line([(x, 78), (x, 101)], fill=C("#8a6238")) for x in range(16, 113, 6)]; g.rectangle([54, 80, 72, 102], fill=C("#2a1a20"))
    g.polygon([(2, 82), (24, 4), (101, 4), (123, 82)], fill=C("#a88448")); [g.line([(24 + i * 7, 6), (4 + i * 10.7, 81)], fill=C("#86662f"), width=2) for i in range(12)]; [g.line([(20 - (y - 20) * .27, y), (105 + (y - 20) * .27, y)], fill=C("#c8a868")) for y in (24, 44, 64)]; g.line([(22, 4), (103, 4)], fill=C("#e8cc80"), width=4); [g.line([(x, 4), (x + k, 0)], fill=C("#c8413c"), width=2) for x, k in ((24, -5), (44, 0), (62, 0), (82, 0), (101, 5))]
    g.polygon([(54, 102), (72, 102), (78, 126), (48, 126)], fill=w); [g.line([(52 - i, 107 + i * 5), (74 + i, 107 + i * 5)], fill=C("#5a3a24"), width=2) for i in range(4)]; save("nharong", outline(im), foot=[108, 26])
    im, g = new(40, 40); [g.rectangle([x, 4, x + 3, 38], fill=C("#7a5236")) for x in (2, 33)]; g.rectangle([1, 3, 37, 6], fill=C("#8a6040")); g.line([(12, 6), (12, 10)], fill=C("#e0c888")); g.line([(26, 6), (26, 10)], fill=C("#e0c888")); el(g, 7, 9, 31, 33, C("#c8963a")); g.arc([10, 12, 28, 30], 0, 360, fill=C("#8a5a24"), width=2); el(g, 15, 17, 23, 25, C("#ffe08a")); save("chieng", outline(im))
def props7():                                                       # chuong 6: Khai Thien Trung Hoa
    def two(n, w, h, f):
        fr = []
        for i in range(2): im, g = new(w, h); f(g, i); fr.append(outline(im))
        save(n, sheet(fr), 2)
    human("nuoa", "#2a2436", "#4aa07a", "#3a7a8a", trim="#f0c850", bun=True, skirt=True, scarf="#e8c860")
    human("khoaphu", "#5a2f1c", "#c8602a", "#6a3a24", trim="#f0b040", skin="#b87848", beard="#5a2f1c", scarf="#e8482a")
    human("daivu", "#2a2030", "#5a7890", "#3a4a58", trim="#c8b080", hat="#d8b868", beard="#2a2030", skin="#c08a5c")
    human("haunghe", "#2a2030", "#a83232", "#3a2a34", trim="#f0c850", scarf="#f0c850", armor="#c8963a")
    human("banco", "#3a2a20", "#8a6a48", "#6a4e34", trim="#d8c8a0", skin="#c08a60", beard="#3a2a20")
    human("congc", "#d8402a", "#3a5a8a", "#2a3a5a", trim="#8fd0ea", skin="#a8b8b0", beard="#d8402a")
    human("hinhthien", "#8a5a3a", "#b8804e", "#4a3a34", trim="#6a4a34", skin="#b8804e")      # khong dau: mat o nguc, mieng o ron
    im = Image.open(f"{OUT}/hinhthien.png"); fr = []
    for r in range(3):
        for c in range(4):
            q = im.crop((c * 22, r * 28, c * 22 + 22, r * 28 + 28)); g = ImageDraw.Draw(q); b = c % 2; g.rectangle([0, 0, 21, 11 + b], fill=(0, 0, 0, 0)); a = np.array(q); a[(a == np.array(INK)).all(-1)] = 0; q = Image.fromarray(a.astype("uint8")); g = ImageDraw.Draw(q)
            g.rectangle([8, 11 + b, 13, 12 + b], fill=C("#8a3a34"))
            if r == 0: g.rectangle([7, 13 + b, 9, 14 + b], fill=C("#fff4d8")); g.rectangle([12, 13 + b, 14, 14 + b], fill=C("#fff4d8")); g.point([(8, 14 + b), (13, 14 + b)], fill=INK); g.rectangle([9, 17, 12, 17], fill=C("#6a1f24"))
            if r == 1: g.rectangle([12, 13 + b, 14, 14 + b], fill=C("#fff4d8")); g.point((14, 14 + b), fill=INK); g.rectangle([12, 17, 14, 17], fill=C("#6a1f24"))
            ex = 19 if r != 1 else 15; g.line([(ex, 24), (ex, 7 + b)], fill=C("#8a5a34"), width=1); g.polygon([(ex - 1, 6 + b), (ex + 2, 4 + b), (ex + 2, 12 + b), (ex - 1, 10 + b)], fill=C("#c8d0dc"))
            if r != 2: g.ellipse([0, 12 + b, 6, 20 + b], fill=C("#a83a2a")); g.ellipse([2, 14 + b, 4, 18 + b], fill=C("#f0c850"))
            fr.append(outline(q))
    save("hinhthien", sheet(fr, 3), 4, 3)
    def tinhve(g, f):                                               # chim dau dom, mo trang, chan do
        c = C("#4a6a98"); g.polygon([(3, 15), (0, 20), (8, 18)], fill=dark(c)); el(g, 4, 9, 19, 20, c); el(g, 12, 3, 22, 13, lite(c, .1)); g.point([(15, 5), (18, 5), (16, 7), (14, 8)], fill=C("#f0d060")); g.rectangle([18, 7, 19, 8], fill=INK); g.polygon([(21, 7), (26, 9), (21, 11)], fill=W)
        g.polygon([(6, 12), (14, 12), (4 - f * 2, 2 + f * 14)], fill=lite(c, .35)); g.line([(9, 20), (9, 23)], fill=C("#e0483a")); g.line([(14, 20), (14, 23)], fill=C("#e0483a")); el(g, 24, 9, 28, 13, C("#a8a8b4"))
    W = C("#ffffff"); two("tinhve", 30, 25, tinhve)
    def thu5(g, f):                                                 # thu Son Hai nam mau: ve trang xam de game nhuom he
        c = C("#e4e2ea"); d = C("#a8a4b4"); g.polygon([(6, 14), (0, 6 + f * 2), (3, 17)], fill=d); ball(g, 14, 16, 9, 7, c)
        for x, k in ((7, f), (12, 1 - f), (17, f)): g.rectangle([x, 21, x + 2, 25 - k], fill=d)
        el(g, 14, 4, 27, 17, c); g.polygon([(16, 6), (14, -1), (19, 4)], fill=C("#fff4d0")); g.polygon([(23, 4), (28, -1), (26, 7)], fill=C("#fff4d0")); eyes(g, [(18, 9), (23, 9)], 1); g.line([(18, 14), (24, 14)], fill=INK); [g.line([(x, 11), (x + 3, 9)], fill=d, width=1) for x in (8, 12)]
    two("thu5", 30, 27, thu5)
    def tphuong(g, f):                                              # Tat Phuong: hac lua mot chan
        c = C("#4a78b8"); g.line([(15, 20), (15 + f, 31)], fill=C("#e8a040"), width=2); g.line([(12, 31), (19, 31)], fill=C("#e8a040")); g.polygon([(6, 16), (0, 22 + f * 2), (9, 22)], fill=C("#e0482a")); el(g, 6, 11, 23, 23, c); [el(g, x, y, x + 2, y + 2, C("#e0482a")) for x, y in ((10, 14), (15, 17), (18, 13))]
        g.polygon([(8, 14), (17, 14), (6, 4 + f * 12)], fill=lite(c, .3)); g.line([(20, 14), (22, 6)], fill=c, width=3); el(g, 19, 1, 27, 9, W); g.point((24, 4), fill=INK); g.polygon([(26, 4), (33, 6), (26, 7)], fill=C("#e8c860")); g.polygon([(20, 2), (17, -1), (23, 1)], fill=C("#e0482a"))
    two("tphuong", 35, 33, tphuong)
    def cungky(g, f):                                               # Cung Ky: ho co canh
        c = C("#d0a04a"); g.line([(5, 16), (1, 8 + f * 2)], fill=c, width=3); ball(g, 17, 18, 13, 8, c); [g.line([(x, 12), (x + 1, 20)], fill=C("#4a2a2a"), width=2) for x in (9, 14, 20)]
        for x, k in ((7, f), (13, 1 - f), (20, f), (25, 1 - f)): g.rectangle([x, 24, x + 3, 29 - k], fill=dark(c))
        g.polygon([(10, 14), (22, 13), (14, 0 + f * 6), (4, 2 + f * 7)], fill=C("#8a3a3a")); [g.line([(12 + i * 3, 13), (6 + i * 3, 3 + f * 6)], fill=C("#c86a5a")) for i in range(3)]
        el(g, 22, 5, 38, 21, c); el(g, 22, 3, 27, 9, c); el(g, 33, 3, 38, 9, c); eyes(g, [(25, 11), (33, 11)], 1); el(g, 26, 14, 36, 21, C("#fff0d0")); [g.line([(x, 19), (x, 22)], fill=W) for x in (28, 34)]
    two("cungky", 42, 33, cungky)
    def songdu(g, f):                                               # Song Du: ngon song co mat, bom trang
        c = C("#2a6aa8"); g.polygon([(1, 29), (4, 12), (13, 3 + f), (25, 2), (32, 9), (27, 12), (23, 9), (20, 15), (26, 29)], fill=c); g.polygon([(6, 28), (9, 14), (15, 8 + f), (18, 14), (17, 28)], fill=lite(c, .22)); [el(g, x, y + f, x + 5, y + 5 + f, W) for x, y in ((12, 1), (18, 0), (24, 1), (29, 6))]
        eyes(g, [(10, 16), (17, 16)], 1); g.line([(9, 14), (12, 15)], fill=INK); g.line([(20, 14), (17, 15)], fill=INK); el(g, 12, 21, 18, 25, C("#16324a"))
    two("songdu", 35, 32, songdu)
    def hontron(g, f):                                              # Hon Don: cuc may dat khong mat mui, sau chan bon canh
        c = C("#7a6a78"); [g.rectangle([x, 21, x + 2, 26 - (i + f) % 2], fill=dark(c, .4)) for i, x in enumerate((6, 12, 18, 24))]; el(g, 3, 5, 29, 24, c); el(g, 6, 6, 21, 15, lite(c, .2)); [g.polygon([(x, 10), (x + s * 7, 2 + f * 5), (x + s * 5, 12)], fill=C("#b8a8b4")) for x, s in ((6, -1), (26, 1))]
        [g.arc([x, 11, x + 9, 20], a, a + 220, fill=dark(c, .5), width=1) for x, a in ((8, 20 + f * 60), (16, 200 + f * 60))]
    two("hontron", 34, 28, hontron)
    def mtroi(g, f):                                                # qua mat troi: qua ba chan trong vang lua
        for i in range(10):
            a = i * math.tau / 10 + f * .3; g.polygon([(15 + math.cos(a - .2) * 10, 15 + math.sin(a - .2) * 10), (15 + math.cos(a) * 15, 15 + math.sin(a) * 15), (15 + math.cos(a + .2) * 10, 15 + math.sin(a + .2) * 10)], fill=C("#ffb03a"))
        el(g, 4, 4, 26, 26, C("#ffd84a")); el(g, 6, 5, 21, 18, C("#fff0a0")); k = C("#3a1f24"); el(g, 9, 11, 20, 20, k); el(g, 16, 7, 22, 13, k); g.polygon([(21, 9), (25, 11), (21, 12)], fill=C("#e8602a")); g.polygon([(11, 13), (17, 13), (8, 7 + f * 7)], fill=C("#6a3038")); g.point((19, 9), fill=W); [g.line([(x, 19), (x, 23)], fill=k) for x in (11, 14, 17)]
    two("mtroi", 31, 31, mtroi)
    save("cdao", leafy(48, 54, C("#e890ac"), 31), foot=[12, 6])
    fr = []                                                         # boss Cong Cong: dau nguoi toc do, than ran nuoc
    for f in range(2):
        im, g = new(92, 84); g._image = im; c = C("#2f6a94"); d = dark(c, .3); q = f * 2
        for x0, y0, x1, y1, w in ((14, 74, 44, 80, 11), (44, 80, 70, 70, 13), (70, 70, 58, 56, 15)): g.line([(x0, y0), (x1, y1)], fill=c, width=w); el(g, x1 - w / 2, y1 - w / 2, x1 + w / 2, y1 + w / 2, c)
        g.polygon([(27, 58), (65, 58), (68, 70), (52, 80), (34, 79), (28, 72)], fill=c); g.polygon([(18, 69), (2, 62 + q), (6, 74), (0, 82 - q), (18, 80)], fill=C("#8fd0ea")); [g.arc([x, y, x + 9, y + 9], 0, 180, fill=lite(c, .4), width=1) for x, y in ((24, 70), (36, 73), (50, 71), (60, 64))]
        g.polygon([(30, 34), (62, 34), (68, 62), (24, 62)], fill=C("#a8b8b0")); g.polygon([(30, 44), (62, 44), (66, 60), (26, 60)], fill=C("#3a5a8a")); g.polygon([(26, 57), (66, 57), (68, 63), (24, 63)], fill=C("#e0b04a")); g.rectangle([43, 34, 49, 58], fill=C("#e0b04a"))
        for s in (-1, 1): x = 46 + s * 20; g.line([(x, 38), (x + s * 12, 50 + q * s), (x + s * 10, 62)], fill=C("#a8b8b0"), width=8); el(g, x + s * 10 - 5, 58, x + s * 10 + 5, 68, C("#8aa09a"))
        r = C("#e0402a"); [g.polygon([(46 + math.cos(t) * 13, 21 + math.sin(t) * 12), (46 + math.cos(t + .22) * (27 + (i + f) % 2 * 4), 20 + math.sin(t + .22) * (22 + (i + f) % 2 * 3)), (46 + math.cos(t + .45) * 13, 21 + math.sin(t + .45) * 12)], fill=r if i % 2 else C("#ff7a3a")) for i, t in enumerate([math.pi * .9 + k * .3 for k in range(12)])]
        el(g, 33, 8, 59, 36, C("#b8c8c0")); g.polygon([(33, 20), (36, 7), (46, 4), (56, 7), (59, 20), (52, 13), (40, 13)], fill=r); el(g, 40, 6, 52, 13, C("#8a94a0")); [g.line(z, fill=INK, width=2) for z in ([(37, 17), (43, 20)], [(55, 17), (49, 20)])]; [g.rectangle([x, 20, x + 4, 23], fill=C("#fff0a0")) for x in (38, 50)]; g.point([(41, 22), (51, 22)], fill=INK); g.rectangle([41, 29, 51, 31 + f], fill=C("#5a1f24")); g.line([(42, 29), (50, 29)], fill=W); g.polygon([(38, 31), (54, 31), (50, 44), (46, 47 + f), (42, 44)], fill=r); g.rectangle([42, 30, 50, 31], fill=C("#5a1f24"))
        fr.append(outline(im))
    save("congcong", sheet(fr), 2)
    im, g = new(96, 92); g._image = im; b = C("#8a5a3a")            # lo luyen da cua Nu Oa: vac ba chan
    [g.line([(x, 60), (x2, 88)], fill=dark(b, .2), width=8) for x, x2 in ((24, 16), (72, 80), (48, 48))]; el(g, 8, 24, 88, 76, b); el(g, 14, 28, 60, 62, lite(b, .16)); g.rectangle([8, 40, 88, 46], fill=C("#c8963a")); [g.arc([x, 48, x + 12, 60], 180, 480, fill=C("#e8c060"), width=2) for x in range(14, 76, 14)]
    el(g, 10, 14, 86, 38, C("#c8963a")); el(g, 16, 17, 80, 35, C("#3a1f24")); [el(g, 22 + i * 10, 19 + (i % 2) * 4, 36 + i * 10, 31 + (i % 2) * 3, C(k)) for i, k in enumerate(("#e6ebf7", "#86d65a", "#5ab8ff", "#ff7a3a", "#e0b04a"))]
    for x, s in ((8, -1), (88, 1)): g.rectangle([min(x, x + s * 4), 8, max(x, x + s * 4), 30], fill=b); g.arc([x - 7, 0, x + 7, 14], 0, 360, fill=C("#e8c060"), width=3)
    save("lodan", outline(im), foot=[74, 18])
    im, g = new(300, 236); g._image = im; r = random.Random(5); c = C("#6a6f86")      # nui Bat Chu: cot troi gay ngang
    g.polygon([(6, 232), (40, 150), (74, 96), (96, 26), (118, 44), (140, 12), (158, 38), (186, 20), (206, 92), (246, 150), (294, 232)], fill=c); g.polygon([(186, 20), (206, 92), (246, 150), (294, 232), (190, 232), (168, 120)], fill=dark(c, .3)); g.polygon([(96, 26), (118, 44), (112, 120), (80, 232), (40, 200), (74, 96)], fill=lite(c, .14))
    for _ in range(60):
        x, y = r.randint(20, 280), r.randint(50, 226)
        if im.getpixel((x, y))[3]: g.line([(x, y), (x + r.randint(-6, 6), y + r.randint(8, 18))], fill=dark(c, r.uniform(.2, .5)), width=r.choice((1, 2)))
    [g.line(z, fill=C("#2a2436"), width=3) for z in ([(140, 14), (134, 60), (148, 96), (138, 150), (152, 200)], [(148, 96), (178, 118), (172, 150)], [(134, 60), (110, 84)])]; [g.line(z, fill=C("#8fd0ea"), width=1) for z in ([(141, 20), (136, 60), (149, 96), (140, 150)],)]
    [el(g, x, y, x + w, y + 14, C("#eef2fa", 255)) for x, y, w in ((20, 108, 74), (190, 128, 86), (54, 120, 60))]; g.polygon([(96, 26), (118, 44), (112, 56), (92, 52)], fill=C("#eef2fa")); g.polygon([(186, 20), (194, 52), (176, 46)], fill=C("#eef2fa")); save("nuibc", outline(im), foot=[276, 60])
    im, g = new(66, 46); c = C("#8a8c98"); g.polygon([(2, 40), (8, 18), (24, 8), (46, 7), (60, 20), (64, 40), (50, 45), (14, 45)], fill=c); el(g, 9, 5, 57, 27, lite(c, .3)); [g.line([(x, 27), (x - 2, 42)], fill=dark(c, .35), width=2) for x in (16, 30, 46)]; [el(g, x, y, x + 5, y + 3, C("#7aa85a")) for x, y in ((14, 12), (44, 17), (30, 8))]; save("goda", outline(im))
    im, g = new(104, 34); w = C("#a8602f"); g.rectangle([0, 6, 103, 27], fill=w); g.rectangle([0, 6, 103, 11], fill=lite(w, .35)); g.rectangle([0, 22, 103, 27], fill=dark(w, .3)); r = random.Random(2); [g.line([(x, y), (x + r.randint(10, 24), y)], fill=dark(w, .35)) for x, y in ((r.randint(0, 80), r.randint(12, 21)) for _ in range(12))]; g.line([(30, 6), (36, 0)], fill=C("#6fae4a"), width=2); el(g, 33, 0, 41, 5, C("#8fcf6a")); a = np.array(im); a[[5, 28]] = np.where(a[[6, 27]][..., 3:] > 0, np.array(INK, "uint8"), a[[5, 28]]); save("thancay", Image.fromarray(a))
    im, g = new(20, 14); [el(g, x, y, x + 8, y + 6, C(k)) for x, y, k in ((1, 6, "#9a9aa8"), (9, 7, "#84869a"), (5, 1, "#b4b6c4"))]; save("dacuoi", outline(im))
    for k in range(2):                                              # cum may dung canh duong
        im, g = new(58, 34); [el(g, x, y, x + r1, y + r1 * .7, C("#f4f8ff") if y > 6 else C("#dfe8f8")) for x, y, r1 in ((2, 14, 24), (14, 4 + k * 3, 30), (30, 12 - k * 2, 26), (12, 16, 34))]; el(g, 10, 24, 48, 32, C("#c4d2ec")); save(f"may{k+1}", outline(im, C("#8ea6d6")), foot=[36, 8])
    im, g = new(26, 40); g.line([(5, 38), (9, 2)], fill=C("#8a5a34"), width=3); g.line([(12, 38), (12, 6)], fill=C("#a8703c"), width=3); el(g, 0, 32, 24, 39, C("#8a6a44")); save("gaycam", outline(im))
def props8():                                                       # chuong 7: Tinh va Nghia
    def two(n, w, h, f):
        fr = []
        for i in range(2): im, g = new(w, h); f(g, i); fr.append(outline(im))
        save(n, sheet(fr), 2)
    W = C("#ffffff")
    human("nguulang", "#2a2030", "#6aa84a", "#6a5236", trim="#e8d8a8", hat="#dcc07a", skin="#c98e62")
    human("manhkh", "#1e1a28", "#e4ecf8", "#8fb0d8", trim="#5a80b0", bun=True, skirt=True, skin="#f2cda4", scarf="#f6f8ff")
    human("banha", "#2a2030", "#d0bc7a", "#8a7440", trim="#5a4326", scarf="#4a3a5a", beard="#3a3040", skirt=True)
    human("bachxa", "#1e1a28", "#f6faff", "#cfe2f4", trim="#58c0b8", bun=True, skirt=True, skin="#f8dcc0", scarf="#8fdcd4")
    human("truongchi", "#2a2030", "#4f6fa8", "#33405e", trim="#d8c89a", hat="#efe2b0", skin="#a86f48")
    human("chucanh", "#1e1a28", "#e8a0d0", "#8a5a9a", trim="#fff0c8", skirt=True, skin="#f6d6b4", scarf="#5a4a8a")
    human("moclan", "#1e1a28", "#c03a3e", "#3a2a3a", trim="#f0c850", armor="#c8ccd8", scarf="#e84a4a", bun=True, skin="#f0c8a0")
    human("chutieu", "#dcb48c", "#f0b43a", "#d08a2a", trim="#a83a2a", skirt=True, skin="#ecc49a")
    human("phaphai", "#d8b088", "#c8482a", "#f0c040", trim="#ffe08a", skirt=True, beard="#eceaf0", armor="#f0c040", skin="#dcb088")
    human("caithanh", "#2a2030", "#5a5064", "#3a3444", trim="#c84a3a", armor="#8a90a4", hat="#6a4038", skin="#c89a70")
    human("gianhan", "#2a2030", "#3f7a5a", "#2f3a3a", trim="#e8d8a8", scarf="#2f5a4a", beard="#2a2030", skin="#d0a078")
    human("giatran", "#3a2a22", "#b09058", "#5a4a36", trim="#7a3a2a", armor="#d8b870", scarf="#7a3a2a", skin="#d0a078")
    for n, f0 in (("chutieu", "beads"), ("phaphai", "staff"), ("moclan", "spear"), ("caithanh", "whip"), ("gianhan", "stick"), ("giatran", "stick")):      # do cam tay
        im = Image.open(f"{OUT}/{n}.png"); fr = []
        for r in range(3):
            for c in range(4):
                q = im.crop((c * 22, r * 28, c * 22 + 22, r * 28 + 28)); g = ImageDraw.Draw(q); b = c % 2; x = 19 if r != 1 else 17
                if f0 == "beads":
                    if r != 2: [g.point(p, fill=C("#7a2a24")) for p in ((8, 13 + b), (9, 15 + b), (11, 16 + b), (13, 15 + b), (14, 13 + b))]
                elif f0 == "staff": g.line([(x, 25), (x, 5 + b)], fill=C("#e8c050")); g.ellipse([x - 2, 1 + b, x + 2, 6 + b], outline=C("#ffe08a"))
                elif f0 == "spear": g.line([(x, 25), (x, 6 + b)], fill=C("#8a5a34")); g.polygon([(x - 1, 6 + b), (x, 1 + b), (x + 1, 6 + b)], fill=C("#eef2fa")); g.rectangle([x - 1, 7 + b, x + 1, 8 + b], fill=C("#e84a4a"))
                elif f0 == "whip": g.line([(x, 20), (x, 15 + b)], fill=C("#6a4030"), width=1); g.arc([x - 4, 17, x + 1, 25], 270, 90, fill=C("#d8a060"))
                else: g.line([(x, 25), (x, 9 + b)], fill=C("#a8783c"))
                fr.append(outline(q))
        save(n, sheet(fr, 3), 4, 3)
    im = Image.open(f"{OUT}/nguulang.png"); fr = []
    for r in range(3):
        for c in range(4):
            q = Image.new("RGBA", (38, 28)); g = ImageDraw.Draw(q); b = c % 2; v = (0, 1, 0, -1)[c]
            if r == 2: g.line([(4, 12 + b), (33, 12 + b)], fill=C("#c89a50"), width=2)
            q.alpha_composite(im.crop((c * 22, r * 28, c * 22 + 22, r * 28 + 28)), (8, 0))
            if r != 2: g.line([(4, 13 + b), (33, 13 + b)], fill=C("#d8aa5c"), width=2)
            for x, k, ao in ((5, v, "#e86a5a"), (32, -v, "#6ab0e0")):      # quang ganh va dua nho
                g.line([(x, 14 + b), (x - 3, 20 + k)], fill=C("#8a6232")); g.line([(x, 14 + b), (x + 3, 20 + k)], fill=C("#8a6232")); g.rectangle([x - 2, 19 + k, x + 2, 21 + k], fill=C(ao)); g.rectangle([x - 2, 15 + k, x + 2, 18 + k], fill=C("#f0c8a0")); g.rectangle([x - 2, 14 + k, x + 2, 15 + k], fill=C("#2a2030")); g.rectangle([x - 4, 21 + k, x + 4, 25 + k], fill=C("#b98a4a")); g.line([(x - 4, 23 + k), (x + 4, 23 + k)], fill=C("#8a6232")); g.line([(x - 4, 21 + k), (x + 4, 21 + k)], fill=C("#e0b878"))
                if r != 2: g.point([(x - 1, 17 + k), (x + 1, 17 + k)], fill=INK)
            fr.append(outline(q))
    save("nguulang", sheet(fr, 3), 4, 3)
    def othuoc(g, f):                                               # o thuoc: den tuyen, vai trang, duoi dai anh xanh
        k = C("#2a2c44"); g.polygon([(8, 10), (0, 13), (1, 15), (9, 13)], fill=C("#3a5a9a")); el(g, 5, 7, 16, 15, k); el(g, 8, 10, 15, 15, W); el(g, 13, 4, 20, 11, k); g.point((17, 7), fill=W); g.polygon([(20, 7), (23, 8), (20, 9)], fill=C("#e8b040"))
        g.polygon([(7, 9), (14, 9), (6, 1 + f * 13)], fill=C("#4a6ab0")); g.line([(8, 9), (7, 4 + f * 8)], fill=W)
    two("othuoc", 24, 18, othuoc)
    def hac7(g, f):                                                 # hac tien: than trang, dinh do, duoi den
        g.line([(12, 22), (12 - f, 33)], fill=C("#4a4454"), width=1); g.line([(16, 22), (16 + f, 33)], fill=C("#4a4454"), width=1); g.polygon([(8, 14), (0, 18), (2, 22), (10, 21)], fill=C("#2f2c3e")); el(g, 4, 12, 21, 24, C("#f4f6fc")); g.arc([6, 13, 17, 22], 20, 160, fill=C("#c4cce0")); g.polygon([(6, 17), (13, 16), (4, 23)], fill=C("#d8e0f0"))
        g.line([(19, 15), (22, 9), (21, 6 + f)], fill=C("#f4f6fc"), width=3); el(g, 18, 1 + f, 25, 8 + f, C("#f4f6fc")); g.rectangle([19, 1 + f, 23, 2 + f], fill=C("#e0362e")); g.point((23, 4 + f), fill=INK); g.polygon([(25, 4 + f), (31, 5 + f), (25, 6 + f)], fill=C("#d8b060"))
    two("hac7", 32, 35, hac7)
    def saoroi(g, f):                                               # sao roi: ngoi sao gian du, duoi lua
        g.polygon([(1, 1 + f * 2), (14, 9), (9, 15)], fill=C("#ff8a3a")); g.polygon([(5, 0), (17, 9), (10, 12)], fill=C("#ffc850")); g.polygon([(0, 9 - f), (13, 13), (9, 18)], fill=C("#e8502a"))
        cx, cy = 19, 18; g.polygon([(cx + math.cos(i * math.pi / 5 - math.pi / 2 + f * .12) * (11 if i % 2 == 0 else 5.5), cy + math.sin(i * math.pi / 5 - math.pi / 2 + f * .12) * (11 if i % 2 == 0 else 5.5)) for i in range(10)], fill=C("#ffe27a"))
        el(g, 14, 13, 24, 23, C("#fff2b0")); eyes(g, [(16, 17), (21, 17)], 1); g.line([(15, 15), (17, 16)], fill=INK); g.line([(23, 15), (21, 16)], fill=INK); g.line([(17, 21), (21, 21)], fill=C("#a83a2a"))
    two("saoroi", 32, 31, saoroi)
    def thuytoc(g, f):                                              # thuy toc: linh ca deo giap vo oc, cam dinh ba
        c = C("#3f9a9a"); g.line([(27, 32), (27, 4 + f)], fill=C("#d8c070"), width=1); [g.line([(x, 1 + f), (x, 6 + f)], fill=C("#fff0b0")) for x in (24, 27, 30)]; g.line([(24, 6 + f), (30, 6 + f)], fill=C("#fff0b0"))
        g.polygon([(7, 24), (0, 30 - f * 2), (3, 33), (11, 30)], fill=dark(c)); [g.rectangle([x, 28, x + 3, 33 - k], fill=dark(c)) for x, k in ((9, f), (16, 1 - f))]; el(g, 5, 15, 23, 31, C("#d8b088")); [g.arc([8, 17 + i * 4, 20, 23 + i * 4], 0, 180, fill=C("#a87a5a")) for i in range(3)]
        el(g, 4, 3, 24, 19, c); g.polygon([(9, 5), (13, -1), (18, 4)], fill=C("#e8706a")); g.polygon([(5, 10), (0, 6 + f), (1, 14)], fill=C("#e8706a")); el(g, 8, 11, 21, 19, lite(c, .4)); eyes(g, [(10, 8), (18, 8)], 1); g.line([(12, 15), (18, 15)], fill=INK); g.line([(22, 20), (27, 21)], fill=c, width=3)
    two("thuytoc", 33, 35, thuytoc)
    fr = []                                                         # boss: thap Loi Phong nam tang, mai cong, cua la mieng, cua so la mat
    for f in range(2):
        im, g = new(116, 156); g._image = im; br = C("#a85a3a"); tl = C("#3f5a58"); gd = C("#e8b848"); r = random.Random(7)
        g.polygon([(12, 155), (18, 143), (98, 143), (104, 155)], fill=C("#9a96a2")); g.line([(18, 144), (98, 144)], fill=C("#c4c0ca")); [g.line([(x, 147), (x - 1, 154)], fill=C("#6a6674")) for x in range(24, 100, 12)]
        y = 143
        for i in range(5):
            w = 37 - i * 5; h = 21 - i; x0, x1 = 58 - w, 58 + w; g.rectangle([x0, y - h, x1, y], fill=br); g.rectangle([x1 - 5, y - h, x1, y], fill=dark(br, .3)); g.rectangle([x0, y - h, x0 + 2, y], fill=lite(br, .3))
            for yy in range(y - h + 3, y, 4):
                g.line([(x0 + 1, yy), (x1 - 1, yy)], fill=dark(br, .2)); [g.line([(xx, yy), (xx, yy + 3)], fill=dark(br, .2)) for xx in range(x0 + 4 + (yy // 4 % 2) * 4, x1, 8)]
            [g.rectangle([x, y - h, x + 2, y], fill=C("#7a2f2a")) for x in (x0 + 3, x1 - 9)]
            y -= h; e = w + 11 - i; g.polygon([(58 - e, y - 5), (58 - e + 5, y + 1), (58 + e - 5, y + 1), (58 + e, y - 5), (58 + w - 6, y - 7), (58 - w + 6, y - 7)], fill=tl); g.line([(58 - w + 6, y - 7), (58 + w - 6, y - 7)], fill=lite(tl, .35)); g.line([(58 - e + 5, y + 1), (58 + e - 5, y + 1)], fill=gd)
            [g.line([(x, y - 6), (x + (x - 58) // 9, y)], fill=dark(tl, .35)) for x in range(58 - w + 6, 58 + w - 4, 6)]; [g.rectangle([x - 1, y + 1, x + 1, y + 4 + (f + i) % 2], fill=gd) for x in (58 - e + 5, 58 + e - 5)]; y -= 7
        g.polygon([(50, y + 2), (58, y - 8), (66, y + 2)], fill=tl); g.line([(58, y - 6), (58, 1)], fill=gd, width=2) if y > 8 else None; [el(g, 58 - k, yy, 58 + k, yy + 4, gd) for k, yy in ((4, y - 9), (3, y - 14))]
        el(g, 45, 121, 71, 151, C("#2a1a20")); g.rectangle([45, 136, 71, 142], fill=C("#2a1a20")); g.rectangle([42, 143, 74, 148], fill=C("#8a8692")); [g.polygon([(x, 124 + (abs(x - 56) > 5)), (x + 4, 124 + (abs(x - 56) > 5)), (x + 2, 130)], fill=C("#f4ecd8")) for x in (49, 56, 63)]; [g.polygon([(x, 142), (x + 4, 142), (x + 2, 137)], fill=C("#f4ecd8")) for x in (52, 60)]
        lit = C("#ffd84a") if f == 0 else C("#fff6c0"); [g.polygon(p, fill=C("#2a1a20")) for p in ([(32, 97), (52, 102), (52, 111), (35, 109)], [(84, 97), (64, 102), (64, 111), (81, 109)])]; [g.polygon(p, fill=lit) for p in ([(35, 100), (50, 104), (50, 109), (37, 107)], [(81, 100), (66, 104), (66, 109), (79, 107)])]; [g.rectangle([x, 103, x + 2, 108], fill=C("#a8281e")) for x in (44, 70)]
        for i, (yy, d) in enumerate(((78, 8), (53, 6), (30, 5))): [g.rectangle([x, yy, x + 4, yy + 7 - i], fill=C("#ffb03a") if (f + i) % 2 else C("#ffe07a")) for x in (58 - d - 4, 58 + d)]
        fr.append(outline(im))
    save("loiphong", sheet(fr), 2, foot=[88, 30])
    im, g = new(24, 26); [g.line([(12, 24), (x, y)], fill=C("#58b06a"), width=2) for x, y in ((3, 13), (7, 6), (12, 4), (17, 6), (21, 13))]; [el(g, x - 3, y - 3, x + 2, y + 2, C(k)) for x, y, k in ((3, 12, "#c86ad8"), (8, 5, "#e88af0"), (13, 4, "#fff0a0"), (18, 6, "#e88af0"), (22, 13, "#c86ad8"))]; [g.point(p, fill=W) for p in ((2, 10), (8, 4), (12, 2), (18, 4), (21, 11))]; save("colinh", outline(im, C("#3a2a5a")))
    im, g = new(58, 46); g._image = im; c = C("#c8302e"); gd = C("#f0c050"); g.rectangle([0, 28, 57, 30], fill=C("#8a5a34")); g.rectangle([12, 16, 45, 40], fill=c); g.rectangle([40, 16, 45, 40], fill=dark(c)); g.polygon([(6, 17), (14, 7), (43, 7), (51, 17), (45, 18), (12, 18)], fill=C("#e04a3a")); g.line([(7, 17), (50, 17)], fill=gd, width=2); el(g, 25, 1, 32, 8, gd); g.rectangle([21, 22, 36, 38], fill=C("#7a1f2a")); g.line([(28, 22), (28, 38)], fill=gd); [g.line([(x, 19), (x, 22)], fill=gd) for x in range(14, 45, 4)]; el(g, 15, 25, 19, 29, gd); el(g, 38, 25, 42, 29, gd); g.rectangle([12, 39, 45, 41], fill=gd); [g.rectangle([x, 42, x + 3, 45], fill=C("#8a5a34")) for x in (13, 41)]; save("kieu", outline(im), foot=[36, 12])
    im, g = new(78, 34); w = C("#8a5a34"); g.polygon([(1, 14), (12, 20), (64, 20), (77, 12), (66, 32), (14, 32)], fill=w); g.line([(4, 15), (12, 21), (64, 21), (75, 14)], fill=lite(w, .4), width=2); g.line([(12, 27), (67, 27)], fill=dark(w)); g.polygon([(24, 20), (27, 7), (36, 3), (47, 7), (51, 20)], fill=C("#b89a5a")); [g.line([(x, 8), (x - 1, 19)], fill=C("#8a7040")) for x in (31, 37, 43)]; g.rectangle([32, 12, 43, 20], fill=C("#3a2a34")); el(g, 8, 8, 14, 15, C("#ffd86a")); g.line([(58, 4), (72, 31)], fill=C("#c89a60"), width=2); save("dodo", outline(im))
    im, g = new(232, 92); g._image = im; st = C("#b4b0bc"); d = dark(st, .3); r = random.Random(12)      # cau gay: hai nua vom da, giua trong
    for s in (0, 1):
        X = (lambda x: x) if s == 0 else (lambda x: 231 - x)
        g.polygon([(X(0), 90), (X(0), 58), (X(30), 38), (X(64), 26), (X(94), 21), (X(90), 30), (X(97), 36), (X(86), 42), (X(66), 46), (X(48), 60), (X(40), 90)], fill=st if s == 0 else mix(st, (60, 50, 90), .16)); [g.line([(X(x), y), (X(x + 3), y + 9)], fill=d) for x, y in ((12, 62), (26, 50), (42, 46), (58, 36), (74, 32), (20, 74), (32, 66))]; g.line([(X(0), 66), (X(34), 46), (X(66), 34), (X(90), 30)], fill=d)
        for x, y in ((3, 56), (20, 44), (40, 34), (60, 26), (80, 21)): g.rectangle([min(X(x), X(x + 5)), y - 15, max(X(x), X(x + 5)), y + 1], fill=lite(st, .35)); el(g, min(X(x), X(x + 5)) - 1, y - 19, max(X(x), X(x + 5)) + 1, y - 13, st)
        g.line([(X(4), 48), (X(24), 36), (X(44), 26), (X(64), 18), (X(84), 13)], fill=lite(st, .2), width=3); [el(g, min(X(x), X(x + 9)), y, max(X(x), X(x + 9)), y + 5, C("#6a9a5a")) for x, y in ((6, 78), (26, 82), (44, 56))]
    save("caugay", outline(im), foot=[224, 40])
    im, g = new(28, 38); st = C("#a4a2b0"); g.rectangle([4, 6, 23, 33], fill=st); el(g, 4, 0, 23, 14, st); g.rectangle([20, 7, 23, 33], fill=dark(st)); g.rectangle([1, 32, 26, 37], fill=dark(st, .2)); [g.line([(x, 10 + (x % 3)), (x, 27)], fill=C("#a8322a")) for x in (9, 13, 17)]; el(g, 2, 28, 9, 34, C("#6a9a5a")); save("bialang", outline(im), foot=[22, 10])
    im, g = new(76, 44); r = random.Random(8); br = C("#a89a86")      # tuong do: gach vun chong dong
    [g.rectangle([x, y, x + 13, y + 6], fill=mix(br, (90, 70, 70), r.uniform(0, .35))) for y in range(38, 6, -7) for x in range(2 + (38 - y) + r.randint(0, 4), 62 - (38 - y) // 2, 14)]; g.rectangle([48, 6, 68, 42], fill=br); g.polygon([(48, 14), (48, 2), (54, 6), (60, 0), (64, 8), (68, 6), (68, 14)], fill=br); [g.line([(48, y), (68, y)], fill=dark(br, .35)) for y in range(8, 42, 7)]; [g.line([(x, y), (x, y + 6)], fill=dark(br, .35)) for y in range(8, 38, 7) for x in ((55, 63) if y % 2 else (59,))]; g.rectangle([65, 12, 68, 42], fill=dark(br)); save("tuongdo", outline(im), foot=[62, 14])
    im, g = new(40, 24); st = C("#8a92b4"); el(g, 1, 4, 38, 23, dark(st, .35)); el(g, 1, 1, 38, 19, st); el(g, 6, 4, 33, 16, lite(st, .3)); [g.line([(9, y), (30, y)], fill=C("#fff4d0")) for y in (7, 10, 13)]; g.rectangle([18, 5, 20, 15], fill=C("#8a5a34")); save("danda", outline(im))
    im, g = new(46, 26); [(el(g, x, y, x + a, y + a * .5, C(k)), g.line([(x + a / 2, y + a * .25), (x + a, y + a * .2)], fill=C("#2f6a4a"))) for x, y, a, k in ((1, 11, 20, "#4a9a5a"), (22, 15, 20, "#3f8a54"), (17, 5, 16, "#5fae66"))]; [(g.polygon([(x - 5, y), (x - 3, y - 6), (x, y - 2), (x + 3, y - 6), (x + 5, y), (x, y + 4)], fill=C("#f090b8")), g.polygon([(x - 2, y), (x, y - 7), (x + 2, y), (x, y + 3)], fill=C("#ffd0e0")), g.point((x, y), fill=C("#ffe08a"))) for x, y in ((12, 10), (34, 13))]; save("senho", outline(im, C("#1f4a4a")))
    im, g = new(66, 78); g._image = im; r = random.Random(3); tr = C("#6a4a34"); g.polygon([(28, 77), (30, 50), (24, 30), (30, 26), (35, 40), (42, 24), (46, 27), (38, 50), (40, 77)], fill=tr); g.line([(38, 76), (36, 50)], fill=dark(tr), width=2)      # lieu ru
    [el(g, x, y, x + a, y + a * .62, C(k)) for x, y, a, k in ((4, 8, 30, "#4f8a48"), (30, 7, 32, "#477e44"), (14, 0, 36, "#64a254"), (20, 10, 30, "#5a964e"))]
    for i in range(24): x = 4 + i * 2.5; y0 = 14 + r.randint(0, 8); y1 = y0 + r.randint(18, 42) * (1 if abs(x - 34) > 7 else .45); g.line([(x, y0), (x + (x - 34) * .05, y1)], fill=C(r.choice(("#4f8a48", "#64a254", "#7dbb62", "#8fca6e"))), width=1 + i % 2)
    save("lieuho", outline(im), foot=[14, 8]); q = outline(im); a = np.array(q).astype(float); a[..., :3] = a[..., :3] * .62 + np.array([44, 58, 116]) * .38; save("lieudem", Image.fromarray(a.astype("uint8")), foot=[14, 8])      # lieu ban dem
props2()
props4()
props5()
props6()
props7()
props8()

# ---------------- nut ----------------
def props9():                                                       # chuong 8: Nui Yeu Ma
    def two(n, w, h, f, foot=None):
        fr = []
        for i in range(2): im, g = new(w, h); g._image = im; f(g, i); fr.append(outline(im))
        save(n, sheet(fr), 2, foot=foot)
    def held(n, f0):                                                # do cam tay
        im = Image.open(f"{OUT}/{n}.png"); fr = []
        for r in range(3):
            for c in range(4):
                q = im.crop((c * 22, r * 28, c * 22 + 22, r * 28 + 28)); f0(ImageDraw.Draw(q), r, c % 2, 19 if r != 1 else 17); fr.append(outline(q))
        save(n, sheet(fr, 3), 4, 3)
    human("thien", "#17141f", "#eef4fc", "#c8daf0", trim="#a8c4e8", skirt=True, skin="#f4e6e0", scarf="#dfeaff")
    human("chungquy", "#17141f", "#b8322e", "#3a2430", trim="#f0c050", hat="#241c2c", beard="#17141f", skirt=True, skin="#b86a4e", armor="#7a2028")
    human("vuongthat", "#2a2030", "#6f8f9f", "#4a5a68", trim="#e8dcc0", bun=True, skin="#ecc49a")
    human("vuongsinh", "#1e1a28", "#5a7ab0", "#3a4a70", trim="#e8e0c8", hat="#2a2438", skirt=True, skin="#f0cca4")
    human("thanhdanh", "#4a4048", "#8f8a5a", "#5f5840", trim="#c8b880", hat="#c8a860", beard="#8a8088", skin="#c08a60")
    human("duoinien", "#2a2030", "#d8402c", "#7a2424", trim="#ffd24a", scarf="#ffd24a", skin="#d89a6a")
    human("hoabi", "#120e18", "#d83a5a", "#8a2444", trim="#ffd86a", bun=True, skirt=True, skin="#fae0d0", scarf="#f09ab0")
    human("thisinh", "#1e1a28", "#d8d4c4", "#a8a494", trim="#7a86a0", hat="#3a3850", skirt=True, skin="#ecc8a0")
    def lamp(g, r, b, x): g.line([(x, 9 + b), (x, 14 + b)], fill=C("#8a5a34")); el(g, x - 3, 14 + b, x + 2, 21 + b, C("#ffd86a")); g.point((x, 17 + b), fill=C("#fff8d8"))
    held("thien", lamp)
    held("chungquy", lambda g, r, b, x: (g.line([(x, 20), (x, 5 + b)], fill=C("#e8ecf6"), width=1), g.line([(x - 2, 19), (x + 2, 19)], fill=C("#f0c050"))))
    held("vuongsinh", lambda g, r, b, x: (g.line([(x, 20), (x, 10 + b)], fill=C("#a8703a")), g.rectangle([x - 1, 7 + b, x, 10 + b], fill=C("#1d1a26"))))
    held("thanhdanh", lambda g, r, b, x: (g.rectangle([x - 2, 14 + b, x + 1, 21], fill=C("#a8c868")), g.line([(x - 2, 17), (x + 1, 17)], fill=C("#6a8a3a"))))
    held("duoinien", lambda g, r, b, x: (g.line([(x, 9 + b), (x, 24)], fill=C("#8a5a34")), [g.rectangle([x - 1, y + b, x + 1, y + 2 + b], fill=C("#ff5a3a")) for y in (10, 14, 18)]))
    def remo(g, f):                                                 # re cua Mo Mo: bui re den co mat xanh
        w = C("#4a3a44"); [g.line([(14, 26), (x + f * s, y)], fill=mix(w, C("#8a7a6a"), k), width=3) for x, y, s, k in ((3, 8, 1, .1), (9, 3, -1, .3), (17, 2, 1, .0), (24, 7, -1, .25), (2, 18, 1, .2), (26, 17, -1, .1))]
        el(g, 6, 13, 22, 28, w); el(g, 8, 14, 17, 21, lite(w, .15)); eyes(g, [(10, 19), (17, 19)], 1); g.rectangle([9, 18, 11, 20], fill=C("#8fe06a")); g.rectangle([16, 18, 18, 20], fill=C("#8fe06a")); g.point([(10, 19), (17, 19)], fill=INK); g.line([(10, 25), (13, 23), (15, 25), (18, 23)], fill=C("#1d1420"))
    two("remo", 28, 30, remo)
    def hondoi(g, f):                                               # hon doi: bong xanh nhat, bung to, mieng ha
        c = C("#8fb8d0"); g.polygon([(6, 12), (3, 26 + f), (7, 23), (11, 28 - f), (15, 23), (19, 27 + f), (20, 12)], fill=c); el(g, 4, 2, 22, 20, c); el(g, 7, 4, 15, 11, lite(c, .4)); el(g, 8, 8, 11, 12, INK); el(g, 15, 8, 18, 12, INK); g.point([(9, 9), (16, 9)], fill=C("#d8f8ff")); el(g, 10, 13, 16, 19 + f, C("#22304a")); g.line([(4, 16), (0, 12 + f * 2)], fill=c, width=2); g.line([(21, 16), (25, 13 - f * 2)], fill=c, width=2)
    two("hondoi", 26, 30, hondoi)
    def quytrao(g, f):                                              # quy trao bai: ao thi sinh rach, mat giay cuoi, mong vuot
        c = C("#5a5a86"); g.polygon([(5, 14), (2, 28), (8, 26 + f), (12, 29), (17, 26 + f), (22, 28), (19, 14)], fill=c); g.line([(12, 15), (12, 26)], fill=lite(c)); [g.rectangle([x, 27, x + 2, 30 - k], fill=dark(c)) for x, k in ((7, f), (15, 1 - f))]
        g.rectangle([5, 1, 19, 15], fill=C("#f6efda")); g.rectangle([17, 2, 19, 15], fill=C("#d8ceb0")); g.line([(7, 6), (10, 5)], fill=INK, width=2); g.line([(14, 5), (17, 6)], fill=INK, width=2); g.arc([8, 6, 16, 13], 10, 170, fill=C("#c8302a"), width=2); g.rectangle([10, 1, 14, 2], fill=C("#c8302a"))
        g.line([(4, 17), (0, 21 - f * 3)], fill=c, width=3); g.line([(20, 17), (25, 14 + f * 3)], fill=c, width=3); g.rectangle([22, 10 + f * 3, 27, 16 + f * 3], fill=W9); g.line([(23, 12 + f * 3), (26, 12 + f * 3)], fill=INK); g.line([(23, 14 + f * 3), (26, 14 + f * 3)], fill=INK)
    W9 = C("#fffaf0"); two("quytrao", 28, 31, quytrao)
    def gachoi(g, f):                                               # ga choi: mao do, duoi xanh den
        c = C("#c8602a"); g.polygon([(8, 14), (0, 3), (1, 12), (0, 17), (8, 20)], fill=C("#24466a")); g.polygon([(8, 13), (3, 2), (7, 8)], fill=C("#3a7a5a")); el(g, 5, 10, 20, 23, c); g.polygon([(8, 14), (16, 13), (6, 20 - f * 3)], fill=C("#7a2f24")); g.line([(18, 15), (20, 6 + f)], fill=C("#e8a040"), width=5); el(g, 17, 2 + f, 24, 9 + f, C("#e88a3a")); g.polygon([(17, 3 + f), (18, -1 + f), (20, 2 + f), (22, -1 + f), (23, 3 + f)], fill=C("#e83a2e")); g.polygon([(24, 5 + f), (28, 6 + f), (24, 8 + f)], fill=C("#ffd24a")); g.point((21, 5 + f), fill=INK); g.rectangle([21, 9 + f, 23, 12 + f], fill=C("#e83a2e")); [g.line([(x, 22), (x + s, 28)], fill=C("#e8b040")) for x, s in ((10, f), (15, -f))]; [g.line([(x - 2, 28), (x + 2, 28)], fill=C("#e8b040")) for x in (10 + f, 15 - f)]
    two("gachoi", 30, 30, gachoi)
    def damuc(g, f):                                                # da ve: nguoi giay mong, nua mat con chua ve xong
        c = C("#f2e4d4"); g.polygon([(7, 12), (4, 28 - f), (9, 26 + f), (13, 29 - f), (18, 25 + f), (21, 28), (17, 12)], fill=c); g.polygon([(7, 14), (5, 26), (12, 27), (11, 14)], fill=C("#d85a78")); el(g, 5, 0, 19, 14, c); g.polygon([(5, 6), (6, -1), (18, -1), (19, 6), (12, 3)], fill=C("#17141f")); g.line([(7, 7), (10, 6)], fill=INK); g.point((9, 8), fill=INK); g.line([(8, 11), (11, 11)], fill=C("#d8304a")); [g.line([(14, y), (18, y + 1)], fill=C("#b8a898")) for y in (6, 9)]; g.line([(18, 15), (24, 11 + f * 3)], fill=c, width=2); g.line([(24, 15 + f * 3), (24, 6 + f * 3)], fill=C("#a8703a")); g.rectangle([23, 3 + f * 3, 25, 6 + f * 3], fill=INK); [g.point(p, fill=INK) for p in ((15, 20), (16, 23), (13, 24))]
    two("damuc", 28, 31, damuc)
    def tamda(g, f):                                                # tam da: chiec ao nguoi rong ruot dang bay
        c = C("#f4d8c4"); g.polygon([(12, 12), (0, 8 + f * 4), (2, 15 + f * 3), (11, 18), (8, 34 - f), (13, 31), (17, 36), (21, 31), (26, 34 - f), (23, 18), (32, 15 - f * 3 + 3), (33, 8 - f * 4 + 4), (22, 12)], fill=c); g.polygon([(12, 14), (22, 14), (24, 28), (10, 28)], fill=C("#d83a5a")); g.line([(17, 14), (17, 28)], fill=C("#ffd86a")); el(g, 10, 0, 24, 14, c); g.polygon([(10, 6), (11, -1), (23, -1), (24, 6), (17, 3)], fill=C("#120e18")); el(g, 12, 6, 15, 9, INK); el(g, 19, 6, 22, 9, INK); el(g, 15, 10, 19, 13, INK); g.line([(13, 32), (10, 28)], fill=dark(c, .2))
    two("tamda", 35, 38, tamda)
    def nien(g, f):                                                 # con Nien: su tu mot sung, bom lua, rang to
        c = C("#4a5a9a"); m = C("#e8762a"); [g.rectangle([x, 27, x + 6, 36 - k], fill=dark(c)) for x, k in ((8, f * 2), (18, 2 - f * 2), (28, f * 2))]; g.polygon([(6, 20), (0, 8 + f * 3), (3, 6), (8, 12), (12, 18)], fill=m); el(g, 4, 13, 38, 33, c); [g.line([(x, 15), (x + 2, 21)], fill=lite(c, .35), width=2) for x in (12, 18, 24)]
        r = random.Random(5); [el(g, 41 + math.cos(a) * 14 - 5, 17 + math.sin(a) * 13 - 5, 41 + math.cos(a) * 14 + 5, 17 + math.sin(a) * 13 + 5, mix(m, C("#ffd24a"), r.random() * .6)) for a in [i * math.pi / 6 for i in range(12)]]; el(g, 29, 5, 53, 30, lite(c, .1)); g.polygon([(38, 7), (41, -2), (44, 7)], fill=C("#fff0c0")); el(g, 33, 11, 39, 17, C("#ffe14d")); el(g, 43, 11, 49, 17, C("#ffe14d")); g.rectangle([36, 13, 37, 16], fill=INK); g.rectangle([45, 13, 46, 16], fill=INK); g.line([(32, 10), (39, 12)], fill=INK, width=2); g.line([(50, 10), (43, 12)], fill=INK, width=2); g.rectangle([34, 21, 48, 27 + f], fill=C("#7a1a24")); [g.polygon([(x, 21), (x + 3, 21), (x + 1, 25)], fill=W9) for x in (34, 38, 42, 46)]; el(g, 38, 17, 44, 21, C("#e85a4a"))
    two("nien", 58, 38, nien)
    im, g = new(14, 12); c = C("#6a4a24"); el(g, 2, 4, 11, 10, c); el(g, 8, 3, 13, 9, C("#8a6432")); g.line([(4, 5), (1, 0), (0, 8)], fill=c); g.line([(12, 3), (13, 0)], fill=c); g.point((11, 5), fill=W9); g.line([(5, 10), (4, 11)], fill=c); save("conde", outline(im))
    im, g = new(20, 22); el(g, 3, 6, 17, 21, C("#b06a3a")); g.rectangle([6, 3, 14, 8], fill=C("#c8804a")); g.rectangle([5, 2, 15, 4], fill=C("#d8402c")); g.line([(6, 11), (8, 18)], fill=lite(C("#b06a3a"), .4)); save("hucot", outline(im))
    for n, on in (("trudat", 0), ("trusang", 1)):                   # den da ven duong
        im, g = new(24, 40); st = C("#9a98a8"); g.rectangle([5, 35, 18, 39], fill=dark(st)); g.rectangle([9, 20, 14, 35], fill=st); g.rectangle([13, 20, 14, 35], fill=dark(st)); g.rectangle([5, 9, 18, 20], fill=st); g.rectangle([8, 11, 15, 18], fill=C("#ffd86a") if on else C("#2a2438")); g.polygon([(2, 9), (11, 2), (21, 9)], fill=dark(st, .2)); g.rectangle([10, 0, 13, 3], fill=st)
        if on: g.rectangle([10, 12, 13, 17], fill=C("#fff6d0"))
        save(n, outline(im), foot=[14, 7])
    im, g = new(150, 104); g._image = im; w = C("#6a5a64"); t = C("#46505e"); r = random.Random(9)      # chua hoang mai lech
    g.rectangle([8, 92, 141, 103], fill=C("#7a7684")); [g.line([(x, 93), (x - 2, 102)], fill=C("#5a5666")) for x in range(16, 140, 13)]; g.rectangle([18, 52, 131, 92], fill=w); g.rectangle([18, 52, 131, 57], fill=dark(w)); [g.rectangle([x, 52, x + 4, 92], fill=C("#7a3436")) for x in (18, 44, 100, 127)]; g.rectangle([60, 60, 90, 92], fill=C("#1d1826")); g.polygon([(60, 60), (72, 62), (70, 90), (60, 92)], fill=C("#5a3a34")); [g.rectangle([x, 64, x + 12, 78], fill=C("#2a2438")) for x in (27, 108)]; g.line([(27, 71), (39, 71)], fill=C("#8a7a6a")); g.line([(114, 64), (114, 78)], fill=C("#8a7a6a"))
    g.polygon([(0, 56), (22, 22), (128, 26), (149, 58), (132, 52), (18, 50)], fill=t); [g.line([(x, 25), (x + (x - 75) * .28, 51)], fill=dark(t, .3)) for x in range(26, 126, 7)]; g.line([(22, 22), (128, 26)], fill=lite(t, .3), width=3); g.polygon([(84, 30), (104, 32), (100, 45), (88, 43)], fill=C("#221c2c")); g.polygon([(40, 24), (58, 6), (94, 8), (108, 26)], fill=dark(t, .15)); g.line([(58, 6), (94, 8)], fill=lite(t, .3), width=2); g.rectangle([64, 40, 88, 50], fill=C("#7a2a2a")); g.line([(68, 45), (84, 45)], fill=C("#e0b84a"), width=2)
    for _ in range(40): x = r.randint(10, 140); y = r.randint(48, 60); g.line([(x, y), (x + r.randint(-2, 2), y + r.randint(3, 10))], fill=C(r.choice(("#4f7a58", "#3f6a50"))))
    save("chuahoang", outline(im), foot=[136, 34])
    im, g = new(112, 122); g._image = im; w = C("#3f3440"); r = random.Random(21)      # cay Mo Mo: goc to co mat ba gia
    g.polygon([(34, 121), (40, 70), (28, 44), (36, 40), (48, 58), (52, 26), (60, 26), (64, 56), (80, 38), (86, 43), (72, 72), (80, 121)], fill=w); g.polygon([(66, 60), (72, 72), (80, 121), (66, 121)], fill=dark(w)); [g.line([(56, 110), (x, 120)], fill=w, width=5) for x in (14, 24, 90, 100)]
    [el(g, x, y, x + a, y + a * .6, C(k)) for x, y, a, k in ((2, 20, 44, "#2f4a48"), (62, 16, 48, "#2c4446"), (24, 2, 60, "#3a5a52"), (36, 14, 44, "#34504c"))]
    for _ in range(46): x = r.randint(6, 106); y = r.randint(24, 44); g.line([(x, y), (x + r.randint(-3, 3), y + r.randint(10, 34))], fill=C(r.choice(("#2f4a48", "#3f625a", "#54786a"))))
    el(g, 44, 76, 51, 83, C("#8fe06a")); el(g, 60, 76, 67, 83, C("#8fe06a")); g.rectangle([47, 78, 48, 82], fill=INK); g.rectangle([63, 78, 64, 82], fill=INK); g.polygon([(54, 82), (58, 82), (59, 91), (53, 91)], fill=lite(w, .15)); g.arc([44, 90, 68, 106], 200, 340, fill=C("#120c16"), width=3); [g.line([(a, b), (c1, d)], fill=dark(w, .5)) for a, b, c1, d in ((42, 72, 52, 74), (69, 72, 59, 74), (42, 88, 46, 96), (69, 88, 66, 96))]; save("caymo", outline(im), foot=[44, 16])
    im, g = new(46, 34); el(g, 2, 12, 43, 40, C("#6a8a5a")); g.rectangle([0, 32, 45, 33], fill=(0, 0, 0, 0)); el(g, 8, 14, 30, 26, C("#84a66a")); g.rectangle([17, 4, 28, 24], fill=C("#aaa8b6")); g.rectangle([26, 5, 28, 24], fill=C("#7a7888")); g.line([(22, 8), (22, 19)], fill=C("#a8322a")); [el(g, x, y, x + 3, y + 3, C(k)) for x, y, k in ((8, 24, "#fff0f0"), (34, 22, "#ffd86a"), (31, 27, "#ff9ab8"))]; save("momoi", outline(im), foot=[36, 10])
    im, g = new(46, 50); g._image = im; w = C("#8a6a48"); g.rectangle([4, 20, 6, 49], fill=w); g.rectangle([39, 20, 41, 49], fill=dark(w)); g.rectangle([7, 22, 38, 47], fill=C("#3a3244")); g.rectangle([7, 36, 38, 40], fill=C("#b08a5c")); g.rectangle([7, 40, 38, 42], fill=dark(w)); g.polygon([(0, 22), (8, 5), (38, 5), (45, 22)], fill=C("#a89058")); [g.line([(x, 6), (x + (x - 23) * .3, 21)], fill=C("#7a6438")) for x in range(9, 40, 4)]; g.line([(8, 5), (38, 5)], fill=C("#d0b87a"), width=2); g.rectangle([14, 32, 22, 36], fill=W9); g.line([(16, 34), (20, 34)], fill=INK); save("leuthi", outline(im), foot=[36, 12])
    im, g = new(74, 66); g._image = im; rd = C("#a83a34"); [g.rectangle([x, 22, x + 6, 65], fill=rd) for x in (6, 61)]; [g.rectangle([x + 4, 22, x + 6, 65], fill=dark(rd)) for x in (6, 61)]; g.rectangle([10, 24, 64, 36], fill=C("#3a2430")); g.line([(18, 30), (56, 30)], fill=C("#f0c050"), width=3); g.polygon([(0, 22), (10, 8), (64, 8), (73, 22), (66, 18), (8, 18)], fill=C("#4f5a62")); [g.line([(x, 9), (x + (x - 37) * .15, 18)], fill=C("#36404a")) for x in range(12, 64, 5)]; g.line([(10, 8), (64, 8)], fill=C("#8a98a0"), width=2); save("congthi", outline(im))
    im, g = new(58, 58); g._image = im; w = C("#8a6242"); g.rectangle([4, 26, 53, 56], fill=C("#d8c8a4")); [g.rectangle([x, 24, x + 3, 57], fill=w) for x in (4, 27, 50)]; g.rectangle([33, 34, 46, 57], fill=C("#4a3430")); g.rectangle([10, 34, 21, 44], fill=C("#5a4a44")); g.line([(15, 34), (15, 44)], fill=w); g.polygon([(0, 28), (10, 6), (48, 6), (57, 28)], fill=C("#7a5a3e")); [g.line([(x, 8), (x + (x - 29) * .28, 27)], fill=C("#5a4230")) for x in range(12, 48, 5)]; g.line([(10, 6), (48, 6)], fill=C("#a88460"), width=2); save("nhanui", outline(im), foot=[50, 24])
    im, g = new(40, 32); [g.line([(x, 28 - y * 5), (x + 21 - y * 2, 26 - y * 5)], fill=mix(C("#a8743a"), C("#5a3a24"), ((x + y) % 3) * .3), width=4) for y in range(4) for x in (4 + y, 14 + y)]; [el(g, 3 + y, 25 - y * 5, 8 + y, 30 - y * 5, C("#e8c890")) for y in range(4)]; save("dongcui", outline(im))
    im, g = new(34, 34); g.rectangle([3, 12, 30, 33], fill=C("#8a6a5a")); [g.rectangle([x + (y // 6 % 2) * 4, y, x + 6 + (y // 6 % 2) * 4, y + 4], fill=C("#a88470")) for y in range(14, 32, 6) for x in (4, 13, 21)]; el(g, 10, 20, 23, 36, C("#2a1a20")); el(g, 13, 25, 20, 34, C("#ff8a3a")); el(g, 15, 28, 18, 34, C("#ffe07a")); el(g, 5, 3, 28, 15, C("#3a3444")); el(g, 7, 4, 26, 11, C("#6a6474")); save("bepnui", outline(im))
    for n, on in (("guongup", 0), ("guongsang", 1)):                # guong dong tren gia
        im, g = new(30, 40); w = C("#7a4a30"); g.line([(8, 39), (12, 24)], fill=w, width=3); g.line([(21, 39), (17, 24)], fill=w, width=3); el(g, 2, 2, 27, 27, C("#c8963a")); el(g, 5, 5, 24, 24, C("#e8f6ff") if on else C("#7a5a34"))
        if on: g.line([(9, 17), (17, 8)], fill=C("#ffffff"), width=3); g.line([(14, 20), (21, 13)], fill=C("#b8e4ff"), width=2)
        else: el(g, 11, 11, 18, 18, C("#a87c40")); [g.point((14 + int(math.cos(a) * 7), 14 + int(math.sin(a) * 7)), fill=C("#c8963a")) for a in (0, 1, 2, 3, 4, 5)]
        save(n, outline(im), foot=[16, 6])
    im, g = new(122, 92); g._image = im; rd = C("#8a3a3a"); wl = C("#e8dcc4"); t = C("#3f4a5e")      # tu gia ho Vuong
    g.rectangle([6, 84, 115, 91], fill=C("#8a8692")); g.rectangle([12, 44, 109, 84], fill=wl); g.rectangle([12, 44, 109, 48], fill=dark(wl)); [g.rectangle([x, 44, x + 3, 84], fill=rd) for x in (12, 42, 76, 106)]; g.rectangle([48, 52, 73, 84], fill=C("#5a2a2e")); g.line([(60, 52), (60, 84)], fill=C("#2a1a20")); [el(g, x, 66, x + 2, 68, C("#f0c050")) for x in (57, 62)]
    for x in (20, 84): g.rectangle([x, 54, x + 16, 70], fill=C("#ffd88a")); [g.line([(x + k, 54), (x + k, 70)], fill=rd) for k in (4, 8, 12)]; g.line([(x, 62), (x + 16, 62)], fill=rd)
    g.ellipse([88, 56, 94, 70], fill=C("#3a2430")); g.polygon([(0, 48), (16, 18), (105, 18), (121, 48), (108, 42), (13, 42)], fill=t); [g.line([(x, 20), (x + (x - 60) * .22, 42)], fill=dark(t, .3)) for x in range(20, 104, 6)]; g.rectangle([14, 14, 107, 19], fill=lite(t, .15)); [g.polygon([(x, 14), (x + s, 7), (x + s * 2, 14)], fill=lite(t, .3)) for x, s in ((14, -4), (107, 4))]; [el(g, x, 46, x + 8, 57, C("#e84a3a")) for x in (34, 80)]; [g.rectangle([x + 3, 57, x + 5, 60], fill=C("#ffd24a")) for x in (34, 80)]; save("nhavuong", outline(im), foot=[108, 36])
    im, g = new(60, 42); g._image = im; w = C("#6a3a30")             # binh phong ve my nhan
    for i, k in enumerate(("#f4e8d0", "#efe0c4", "#f4e8d0")): x = 2 + i * 19; y = 3 if i != 1 else 0; g.rectangle([x, y, x + 17, 40], fill=w); g.rectangle([x + 2, y + 2, x + 15, 36], fill=C(k)); g.line([(x + 4, 34), (x + 7, 12), (x + 12, 8)], fill=C("#6a8a5a")) if i != 1 else (el(g, x + 5, 8, x + 12, 16, C("#fae0d0")), g.polygon([(x + 4, 11), (x + 8, 5), (x + 13, 11)], fill=INK), g.polygon([(x + 6, 16), (x + 11, 16), (x + 14, 35), (x + 3, 35)], fill=C("#d85a78"))); [el(g, x + a, b, x + a + 4, b + 4, C("#e87a9a")) for a, b in ((6, 10), (10, 18))] if i != 1 else None
    save("binhphong", outline(im), foot=[52, 8])
    for i in range(2):                                              # hoa bi ngan: hoa do ben bo vuc yeu
        im, g = new(24, 26); [g.line([(x, 25), (x, 11)], fill=C("#4a7a4a")) for x in (7, 16)]; [(g.arc([x - 6, 1 + y, x + 6, 13 + y], 180, 360, fill=C("#e8304a"), width=2), g.arc([x - 4, 3 + y, x + 4, 15 + y], 190, 350, fill=C("#ff7a8a")), [g.line([(x, 9 + y), (x + d, 2 + y)], fill=C("#ff5a6a")) for d in (-5, 0, 5)]) for x, y in ((7, i * 2), (16, 3 - i * 2))]; save(f"bingan{i+1}", outline(im))
    for n in ("kho1", "kho2", "cay2"):                              # cay ban dem
        q = Image.open(f"{OUT}/{n}.png"); a = np.array(q).astype(float); a[..., :3] = a[..., :3] * .55 + np.array([38, 44, 100]) * .45; save(n + "d", Image.fromarray(a.astype("uint8")), foot=[10, 6])
props9()
import ve_tt; ve_tt.hinh(globals())                              # nguoi chi co trong bang Tro Thu
import ve_ch9; ve_ch9.hinh(globals())                            # chuong 9: Tien va Than
import ve_bht, ve_bht_mon, ve_bht_thu, ve_bht_choi; ve_bht.hinh(globals()); ve_bht_mon.khoi(globals()); ve_bht_thu.ve(globals()); ve_bht_choi.ve(globals())      # Bao Hoang Thien
def icons():
    def ic(n, fn): im, g = new(22, 22); fn(g); save("i_" + n, outline(im))
    Y, B, W, G = C("#ffd24a"), C("#5ab8ff"), C("#eef4fa"), C("#9aa8b8")
    def cloud(g, c, y=0): g.ellipse([3, 6 + y, 11, 13 + y], fill=c); g.ellipse([7, 3 + y, 16, 13 + y], fill=c); g.ellipse([12, 7 + y, 19, 13 + y], fill=c)
    def sun(g):
        for k in range(8):
            a = k * math.pi / 4; g.line([11 + 6 * math.cos(a), 11 + 6 * math.sin(a), 11 + 9 * math.cos(a), 11 + 9 * math.sin(a)], fill=Y, width=2)
        g.ellipse([6, 6, 16, 16], fill=Y); g.ellipse([8, 8, 12, 12], fill=C("#fff0b0"))
    ic("quang", sun)
    def moon(g): g.ellipse([4, 3, 18, 17], fill=C("#f4ecc0")); g.ellipse([9, 1, 21, 13], fill=(0, 0, 0, 0)); g.point([(16, 7), (18, 10), (15, 4)], fill=W)
    ic("trang", moon)
    def rain(g): cloud(g, G); [g.line([x, 14, x - 2, 19], fill=B, width=2) for x in (7, 12, 17)]
    ic("mua", rain)
    def hot(g): sun(g); g.ellipse([7, 7, 15, 15], fill=C("#ff7a3a"))
    ic("nang", hot)
    ic("suong", lambda g: [g.line([a, y, b, y], fill=c, width=2) for a, y, b, c in ((3, 5, 15, W), (6, 9, 19, G), (2, 13, 16, W), (7, 17, 18, G))])
    ic("gio", lambda g: (g.arc([9, 2, 17, 10], 180, 90, fill=W, width=2), g.line([2, 10, 13, 10], fill=W, width=2), g.arc([12, 13, 19, 19], 270, 120, fill=W, width=2), g.line([3, 13, 16, 13], fill=W, width=2)))
    def storm(g): cloud(g, C("#6a7488")); g.polygon([(12, 11), (7, 16), (11, 16), (9, 20), (15, 14), (11, 14)], fill=Y)
    ic("dong", storm)
    def flake(g): [g.line([11 - 8 * math.cos(a), 11 - 8 * math.sin(a), 11 + 8 * math.cos(a), 11 + 8 * math.sin(a)], fill=C("#cfeaff"), width=2) for a in (math.pi / 2, math.pi / 6, -math.pi / 6)]
    ic("ret", flake)
    ic("d_uot", lambda g: (g.polygon([(11, 2), (16, 11), (6, 11)], fill=B), g.ellipse([5, 8, 17, 19], fill=B), g.ellipse([8, 11, 11, 15], fill=W)))
    ic("d_bong", lambda g: (g.polygon([(11, 1), (18, 11), (16, 18), (6, 18), (4, 11), (8, 8)], fill=C("#ff5a2a")), g.polygon([(11, 9), (14, 15), (11, 18), (8, 15)], fill=C("#ffe07a"))))
    ic("d_doc", lambda g: (g.ellipse([4, 3, 18, 15], fill=C("#a4d65a")), g.rectangle([8, 14, 14, 18], fill=C("#a4d65a")), g.rectangle([7, 8, 9, 11], fill=C("#1d1a26")), g.rectangle([13, 8, 15, 11], fill=C("#1d1a26"))))
    ic("d_cong", flake)
    ic("d_say", hot)
    ic("d_lam", lambda g: (g.ellipse([3, 9, 19, 18], fill=C("#9a6a3a")), g.ellipse([6, 4, 11, 9], fill=C("#9a6a3a")), g.ellipse([13, 3, 17, 7], fill=C("#9a6a3a")), g.ellipse([6, 11, 12, 14], fill=C("#c89a62"))))
    ic("d_via", lambda g: (g.ellipse([5, 2, 17, 14], fill=C("#d8c8ff")), g.polygon([(5, 8), (17, 8), (17, 19), (14, 16), (11, 19), (8, 16), (5, 19)], fill=C("#d8c8ff")), g.rectangle([8, 7, 9, 9], fill=C("#1d1a26")), g.rectangle([13, 7, 14, 9], fill=C("#1d1a26"))))
    W, Y, B, Rr = C("#f4ead0"), C("#f0c040"), C("#a87a4c"), C("#d9534f")
    ic("danh", lambda g: (g.line([(4, 18), (14, 6)], fill=B, width=3), g.polygon([(9, 4), (16, 2), (20, 8), (17, 13)], fill=C("#d5dce8")), g.line([(19, 7), (17, 12)], fill=(255,) * 4)))
    ic("ne", lambda g: (g.polygon([(9, 5), (13, 5), (14, 11), (20, 14), (19, 17), (8, 17)], fill=B), g.rectangle([8, 16, 19, 18], fill=W), g.line([(1, 7), (6, 7)], fill=W), g.line([(2, 11), (6, 11)], fill=W), g.line([(1, 15), (5, 15)], fill=W)))
    ic("noi", lambda g: (g.rounded_rectangle([2, 3, 19, 14], 4, fill=W), g.polygon([(6, 14), (11, 14), (6, 19)], fill=W), [g.rectangle([x, 8, x + 1, 9], fill=INK) for x in (6, 10, 14)]))
    ic("com", lambda g: (g.polygon([(3, 14), (14, 3), (19, 8), (8, 19)], fill=C("#7fae4a")), g.polygon([(14, 3), (19, 8), (16, 11), (11, 6)], fill=W), g.line([(6, 11), (11, 16)], fill=C("#4f8040"))))
    ic("doi", lambda g: [(el(g, x, y, x + 5, y + 5, C("#e8b98a")), g.rounded_rectangle([x - 1, y + 6, x + 6, y + 12], 2, fill=c)) for x, y, c in ((2, 3, C("#7aa53e")), (14, 3, C("#e8923a")), (8, 6, C("#33478a")))])
    ic("gui", lambda g: (g.polygon([(4, 7), (17, 7), (15, 19), (6, 19)], fill=C("#b98a4a")), g.rectangle([3, 5, 18, 7], fill=C("#e0b878")), [g.line([(5, y), (16, y)], fill=C("#8a6232")) for y in (11, 15)], g.arc([6, 0, 15, 10], 180, 360, fill=Rr, width=2)))
    ic("bando", lambda g: (g.polygon([(2, 5), (8, 3), (14, 5), (20, 3), (20, 17), (14, 19), (8, 17), (2, 19)], fill=C("#ecd9a4")), g.line([(8, 3), (8, 17)], fill=C("#b99a5a")), g.line([(14, 5), (14, 19)], fill=C("#b99a5a")), g.line([(4, 15), (10, 9), (16, 12)], fill=Rr, width=1), g.rectangle([15, 7, 17, 9], fill=Rr)))
    ic("cai", lambda g: ([g.line([(10.5, 10.5), (10.5 + math.cos(i * math.pi / 4) * 9, 10.5 + math.sin(i * math.pi / 4) * 9)], fill=C("#c9cede"), width=4) for i in range(8)], el(g, 4, 4, 17, 17, C("#c9cede")), el(g, 8, 8, 13, 13, INK)))
    ic("lenh", lambda g: (g.rectangle([4, 2, 5, 20], fill=B), g.polygon([(6, 3), (19, 6), (6, 12)], fill=Rr), g.line([(6, 4), (15, 6)], fill=C("#f0a090"))))
    ic("vo", lambda g: (g.rounded_rectangle([5, 6, 17, 16], 3, fill=C("#e8b98a")), [g.line([(x, 6), (x, 10)], fill=C("#a8704c")) for x in (8, 11, 14)], g.rectangle([6, 16, 15, 19], fill=Rr), g.line([(5, 12), (10, 12)], fill=C("#a8704c"))))
    # hinh chieu: moi kieu don mot net, to mau theo mon
    def glyph(k, c):
        w = (255, 255, 255, 255); star = [(10.5 + math.cos(i * math.pi / 8 - math.pi / 2) * (10 if i % 2 == 0 else 4), 10.5 + math.sin(i * math.pi / 8 - math.pi / 2) * (10 if i % 2 == 0 else 4)) for i in range(16)]
        return {"non": lambda g: [g.arc([x, 1, x + 13, 20], 290, 70, fill=q, width=3) for x, q in ((-3, c), (2, w), (7, c))],
            "vong": lambda g: (g.ellipse([2, 5, 19, 17], outline=c, width=3), g.line([(10, 1), (10, 4)], fill=w, width=2), g.line([(1, 2), (4, 5)], fill=w, width=2), g.line([(20, 2), (17, 5)], fill=w, width=2), el(g, 8, 9, 13, 13, w)),
            "dai": lambda g: (g.line([(2, 19), (17, 4)], fill=c, width=3), g.polygon([(20, 1), (19, 8), (13, 3)], fill=w), g.line([(2, 12), (8, 6)], fill=w), g.line([(9, 19), (15, 13)], fill=w)),
            "luot": lambda g: [g.line([(x, 3), (x + 6, 10), (x, 17)], fill=q, width=3) for x, q in ((2, c), (7, c), (12, w))],
            "hut": lambda g: (g.arc([1, 1, 20, 20], 0, 250, fill=c, width=3), g.arc([5, 5, 16, 16], 120, 380, fill=w, width=2), el(g, 9, 9, 12, 12, c)),
            "quat": lambda g: (el(g, 2, 9, 7, 14, c), g.line([(5, 14), (6, 20)], fill=c, width=3), g.line([(6, 13), (12, 6)], fill=c, width=2), g.line([(11, 4), (19, 8)], fill=w, width=3), el(g, 17, 9, 20, 12, w), g.arc([8, 10, 20, 22], 280, 20, fill=w)),
            "the": lambda g: (g.polygon([(10, 1), (19, 4), (18, 12), (10, 20), (2, 12), (1, 4)], fill=c), g.polygon([(10, 4), (16, 6), (15, 11), (10, 16)], fill=w)),
            "ho": lambda g: (el(g, 7, 2, 13, 8, w), g.polygon([(10, 8), (18, 18), (2, 18)], fill=c), g.arc([0, 3, 20, 21], 200, 340, fill=w)),
            "tuyet": lambda g: (g.polygon(star, fill=c), el(g, 7, 7, 14, 14, w))}[k]
    for m, c, ks in (("hoa", "#ff8a3c", "non luot vong tuyet"), ("moc", "#9fdc6a", "dai vong the tuyet"), ("thuy", "#7fd0ff", "luot hut the tuyet"), ("tho", "#e0b04a", "quat non ho tuyet"), ("kim", "#c3cbe0", "non luot the tuyet")):
        for k in ks.split(): ic(f"{k}_{m}", glyph(k, C(c)))
    im, g = new(12, 30); g.rectangle([5, 20, 7, 28], fill=C("#7a3a2c")); g.rectangle([3, 18, 9, 19], fill=C("#d9a441")); g.polygon([(5, 18), (4, 8), (7, 1), (10, 6), (8, 18)], fill=C("#dfe6f5")); g.line([(5, 17), (5, 8)], fill=C("#8d97b0")); save("dao", outline(im))
    im, g = new(9, 62); g.rectangle([3, 2, 5, 59], fill=C("#c99a52")); g.rectangle([5, 2, 5, 59], fill=C("#8a6232")); [g.rectangle([3, y, 5, y], fill=C("#7a5636")) for y in range(8, 58, 8)]; g.rectangle([3, 50, 5, 59], fill=C("#c8413c")); save("roi", outline(im))
icons()
def items():
    W = (255, 255, 255, 255); T = C("#7a5636")
    def shape(k, c):
        d, l = dark(c), lite(c, .35)
        def f(g):
            if k == "riu": g.line([(4, 19), (13, 7)], fill=T, width=3); g.polygon([(8, 4), (15, 1), (20, 8), (17, 14)], fill=c); g.line([(19, 7), (17, 13)], fill=l)
            elif k == "gay": g.line([(3, 19), (18, 3)], fill=d, width=4); g.line([(3, 18), (17, 3)], fill=c, width=2); [g.point((x, 21 - x), fill=l) for x in (6, 10, 14)]
            elif k == "dao": g.line([(3, 19), (7, 15)], fill=T, width=3); g.polygon([(6, 13), (15, 3), (20, 1), (18, 8), (10, 16)], fill=c); g.line([(8, 13), (18, 3)], fill=l)
            elif k == "ao": g.polygon([(6, 3), (15, 3), (20, 9), (17, 12), (15, 10), (15, 19), (6, 19), (6, 10), (4, 12), (1, 9)], fill=c); g.line([(10, 3), (10, 19)], fill=l); g.line([(6, 16), (15, 16)], fill=d)
            elif k == "giap": g.polygon([(4, 3), (8, 5), (13, 5), (17, 3), (18, 12), (14, 19), (7, 19), (3, 12)], fill=c); [g.arc([x, y, x + 5, y + 4], 0, 180, fill=d) for y in (6, 10, 14) for x in (4 + (y // 4 % 2) * 2, 9 + (y // 4 % 2) * 2)]; g.line([(5, 4), (4, 11)], fill=l)
            elif k == "khoac": g.polygon([(8, 2), (13, 2), (19, 16), (15, 19), (10, 17), (6, 19), (2, 16)], fill=c); [g.line([(10, 5), (x, 17)], fill=d) for x in (5, 10, 16)]; g.line([(8, 3), (3, 15)], fill=l)
            elif k == "vong": g.ellipse([3, 4, 18, 19], outline=c, width=3); [el(g, x, y, x + 3, y + 3, l) for x, y in ((9, 2), (2, 9), (16, 9), (9, 16))]
            elif k == "nanh": g.arc([3, 0, 17, 8], 0, 180, fill=T); g.polygon([(7, 6), (14, 6), (13, 13), (8, 20), (9, 12)], fill=c); g.line([(8, 7), (9, 12)], fill=l); g.rectangle([7, 5, 14, 7], fill=T)
            elif k == "chuong": g.arc([7, 1, 14, 7], 180, 360, fill=T, width=2); g.polygon([(7, 5), (14, 5), (18, 16), (3, 16)], fill=c); g.line([(7, 6), (5, 15)], fill=l); el(g, 9, 15, 12, 19, d)
            elif k == "ngoc": el(g, 3, 3, 18, 18, c); g.arc([3, 3, 18, 18], 0, 120, fill=dark(c, .4), width=2); el(g, 6, 6, 9, 9, W)
            elif k == "long": g.polygon([(17, 1), (19, 7), (10, 16), (6, 16), (6, 11)], fill=c); g.line([(3, 20), (17, 3)], fill=l)
            elif k == "bua": g.rectangle([6, 2, 15, 19], fill=c); g.line([(8, 6), (13, 6)], fill=d); g.line([(10, 6), (10, 15)], fill=d); g.line([(8, 11), (13, 13)], fill=d); g.line([(6, 2), (6, 19)], fill=l)
            elif k == "dui": g.line([(4, 19), (14, 7)], fill=T, width=3); el(g, 11, 1, 19, 9, c); g.arc([11, 1, 19, 9], 180, 300, fill=l, width=2)
            elif k == "com": g.polygon([(3, 14), (14, 3), (19, 8), (8, 19)], fill=c); g.polygon([(14, 3), (19, 8), (16, 11), (11, 6)], fill=C("#f4ead0"))
            elif k == "khoai": el(g, 2, 6, 19, 16, c); g.polygon([(12, 6), (19, 9), (18, 14), (12, 15)], fill=C("#f0c040")); g.line([(4, 9), (9, 7)], fill=l)
            elif k == "banh": g.rectangle([3, 4, 18, 18], fill=c); [g.line([(3, y), (18, y)], fill=l) for y in (8, 14)]; [g.line([(x, 4), (x, 18)], fill=l) for x in (8, 13)]
            elif k == "xoi": g.polygon([(1, 13), (20, 13), (15, 19), (6, 19)], fill=C("#5a8f3c")); el(g, 4, 4, 17, 16, c); [g.point((x, y), fill=d) for x, y in ((8, 8), (12, 7), (10, 11), (14, 11))]
            elif k == "dua": el(g, 3, 5, 18, 19, c); g.line([(10, 5), (11, 1)], fill=T, width=2); el(g, 11, 1, 17, 5, C("#5aa04a")); el(g, 6, 8, 9, 11, W)
            elif k == "binh": el(g, 3, 6, 18, 19, c); g.rectangle([7, 2, 14, 7], fill=d); g.rectangle([5, 2, 16, 3], fill=l); g.arc([5, 8, 16, 17], 150, 230, fill=l, width=2)
        return f
    for l in open("../game_hd/vatpham.txt", encoding="utf-8"):
        if l.strip() and l[0] != "#":
            p = l.split("|"); im, g = new(22, 22); ve_bht_mon.dang(p[4], g, C(p[5]), p[0]) or shape(p[4], C(p[5]))(g); ve_bht_mon.net(p[0], g, C(p[5])); assert im.getbbox(), p[4]; save("vp_" + p[0], outline(outline(im), C("#ffc83a")) if p[3].strip() == "5" else outline(im))      # do Than Thoai: them mot vien vang ngoai
    for n, up in (("ruong", 0), ("ruong_mo", 1)):
        im, g = new(26, 24); g.rectangle([3, 11, 22, 21], fill=C("#a8702c")); g.rectangle([3, 17, 22, 21], fill=C("#7a4a24"))
        if up: g.polygon([(3, 10), (5, 2), (20, 2), (22, 10)], fill=C("#7a4a24")); g.rectangle([5, 10, 20, 13], fill=INK)
        else: g.rounded_rectangle([3, 5, 22, 12], 3, fill=C("#c98a3c")); g.line([(5, 6), (20, 6)], fill=C("#e8b868"))
        [g.line([(x, 5 if not up else 12), (x, 21)], fill=C("#e0b04a"), width=2) for x in (6, 18)]
        if not up: g.rectangle([11, 10, 14, 14], fill=C("#ffe08a"))
        save(n, outline(im))
items(); ve_bht_mon.nguyen_lieu(save)
def effects():                                                      # manh nho cho hieu ung; mau trang de game nhuom mau
    W = C("#ffffff"); G = C("#c8c8d0"); K = INK
    def s(n, w, h, f, line=False):
        im, g = new(w, h); f(g); save("hu_" + n, outline(im) if line else im)
    s("long", 13, 5, lambda g: (g.polygon([(1, 2), (5, 0), (11, 1), (12, 2), (11, 3), (5, 4)], fill=W), g.line([(0, 2), (10, 2)], fill=G)))
    s("la", 12, 5, lambda g: (g.polygon([(0, 2), (4, 0), (11, 2), (4, 4)], fill=W), g.line([(1, 2), (9, 2)], fill=G)))
    s("giot", 5, 7, lambda g: (g.polygon([(2, 0), (4, 4), (2, 6), (0, 4)], fill=W), g.point((1, 4), fill=G)))
    s("canh", 6, 5, lambda g: (g.polygon([(0, 2), (2, 0), (5, 1), (4, 3), (5, 4), (2, 4)], fill=W), g.line([(1, 2), (3, 2)], fill=G)))
    s("sao", 7, 7, lambda g: (g.line([(3, 0), (3, 6)], fill=W), g.line([(0, 3), (6, 3)], fill=W), g.rectangle([2, 2, 4, 4], fill=W)))
    s("hat", 5, 3, lambda g: (g.line([(1, 0), (3, 0)], fill=W), g.line([(0, 1), (4, 1)], fill=W), g.line([(1, 2), (3, 2)], fill=G)))
    s("bui", 11, 9, lambda g: (el(g, 0, 3, 6, 8, W), el(g, 4, 1, 10, 7, W), el(g, 3, 4, 7, 8, G)))
    s("da", 9, 8, lambda g: (g.polygon([(1, 6), (2, 2), (5, 1), (7, 3), (7, 6)], fill=C("#a08058")), g.polygon([(2, 2), (5, 1), (4, 4)], fill=C("#d0b080"))), True)
    s("cua", 16, 12, lambda g: (g.polygon([(1, 9), (4, 4), (10, 1), (15, 1), (10, 4), (6, 10)], fill=W), g.line([(4, 7), (12, 2)], fill=G)))
    s("song", 24, 24, lambda g: (g.polygon([(1, 22), (2, 12), (7, 4), (14, 1), (20, 3), (22, 8), (18, 7), (15, 9), (16, 15), (21, 22)], fill=C("#3f98d8")), g.polygon([(4, 21), (5, 12), (10, 6), (15, 4), (12, 9), (12, 16), (15, 21)], fill=C("#7fcbf4")), g.line([(3, 11), (8, 4), (14, 1), (20, 3), (22, 8)], fill=W, width=2), [el(g, x, y, x + 2, y + 2, W) for x, y in ((19, 9), (22, 11), (17, 5))]))
    def rong(g):
        g.polygon([(3, 12), (6, 6), (12, 5), (18, 7), (26, 8), (27, 11), (22, 13), (26, 15), (24, 17), (16, 17), (8, 18)], fill=C("#3fb0a0")); g.polygon([(6, 7), (12, 5), (17, 7), (12, 9)], fill=C("#9ff0dc"))
        g.line([(8, 6), (3, 1)], fill=C("#ffe08a"), width=2); g.line([(12, 5), (8, 0)], fill=C("#ffe08a"), width=2); g.polygon([(3, 9), (0, 13), (3, 14), (1, 18), (7, 18)], fill=C("#e8583a"))
        g.rectangle([14, 8, 16, 10], fill=C("#fff4c0")); g.point((16, 9), fill=K); [g.point((x, 14), fill=W) for x in (20, 22, 24)]; g.line([(25, 9), (29, 5)], fill=C("#ffe08a")); g.line([(24, 16), (28, 19)], fill=C("#ffe08a"))
    s("rong", 31, 21, rong, True)
    def lan(g):                                                     # dau lan nhin thang nhu mua lan
        [el(g, x, y, x + 6, y + 6, C("#ffd23f")) for x, y in ((0, 5), (0, 12), (2, 19), (22, 5), (22, 12), (20, 19), (6, 23), (11, 24), (16, 23))]
        el(g, 3, 3, 25, 25, C("#e8483a")); g.polygon([(12, 5), (14, 0), (16, 5)], fill=C("#fff0b0")); el(g, 4, 1, 9, 6, C("#ffb03a")); el(g, 19, 1, 24, 6, C("#ffb03a"))
        for x in (5, 16): g.line([(x, 8), (x + 7, 8)], fill=C("#fff0b0"), width=2); el(g, x, 9, x + 7, 15, W); g.rectangle([x + 3, 11, x + 4, 13], fill=K)
        el(g, 11, 13, 17, 18, C("#ffd23f")); g.polygon([(6, 18), (22, 18), (19, 24), (9, 24)], fill=C("#5a1216")); [g.rectangle([x, 18, x + 1, 19], fill=W) for x in (8, 11, 16, 19)]; g.rectangle([12, 21, 16, 23], fill=C("#ff8a9a"))
    s("lan", 29, 31, lan, True)
    def rua(g):
        el(g, 2, 2, 25, 24, C("#3f7a4a")); el(g, 4, 4, 23, 22, C("#6ab070")); hx = [(13, 7), (18, 10), (18, 16), (13, 19), (8, 16), (8, 10)]; g.polygon(hx, fill=C("#a8e0a0"), outline=C("#2f5a3a"))
        [g.line([a, b], fill=C("#2f5a3a")) for a, b in zip(hx, ((13, 2), (23, 7), (23, 19), (13, 24), (4, 19), (4, 7)))]; g.arc([4, 4, 23, 22], 200, 280, fill=W)
    s("rua", 28, 27, rua, True)
    def phuong(g):
        g.polygon([(17, 14), (3, 3), (6, 11), (1, 11), (8, 16), (4, 18), (16, 19)], fill=C("#e8483a")); g.polygon([(19, 14), (33, 3), (30, 11), (35, 11), (28, 16), (32, 18), (20, 19)], fill=C("#e8483a"))
        g.polygon([(16, 15), (7, 8), (12, 16)], fill=C("#ffb03a")); g.polygon([(20, 15), (29, 8), (24, 16)], fill=C("#ffb03a")); el(g, 14, 9, 22, 21, C("#ff8a3c")); el(g, 15, 3, 21, 10, C("#ffd23f"))
        g.line([(18, 3), (16, 0)], fill=C("#e8483a")); g.line([(18, 3), (20, 0)], fill=C("#e8483a")); g.point((17, 6), fill=K); g.point((20, 6), fill=K); g.polygon([(17, 8), (20, 8), (18, 10)], fill=C("#a8501a"))
        [g.line([(18, 20), (x, 30)], fill=C(c), width=2) for x, c in ((11, "#ffd23f"), (18, "#e8483a"), (25, "#ffd23f"))]; [el(g, x - 1, 28, x + 2, 31, C("#4ad8c0")) for x in (11, 18, 25)]
    s("phuong", 37, 33, phuong, True)
    s("lac", 25, 13, lambda g: (g.line([(0, 4), (8, 5)], fill=W), g.polygon([(7, 4), (10, 3), (17, 6), (13, 8), (9, 6)], fill=W), g.polygon([(12, 6), (9, 0), (15, 5)], fill=G), g.polygon([(12, 7), (10, 12), (16, 7)], fill=G), g.line([(16, 6), (23, 3)], fill=W), g.line([(16, 7), (24, 8)], fill=W), g.point((9, 4), fill=K)))
    def sun(g):
        import math
        g.ellipse([1, 1, 27, 27], outline=W); g.ellipse([4, 4, 24, 24], outline=G); pts = []
        for i in range(24): r = 9 if i % 2 == 0 else 3.5; pts.append((14 + r * math.cos(i * math.pi / 12), 14 + r * math.sin(i * math.pi / 12)))
        g.polygon(pts, fill=W)
    s("mattroi", 29, 29, sun)
    s("canhhac", 24, 18, lambda g: ([g.polygon([(1, 4 + i), (8 + i * 2, 1 + i * 2), (23 - i * 3, 3 + i * 4), (8, 6 + i * 2)], fill=W if i % 2 == 0 else C("#dfe6f0")) for i in range(4)], g.line([(18, 2), (23, 3)], fill=K), g.line([(16, 6), (20, 7)], fill=K)))
    im, g = new(9, 12); g.polygon([(4, 0), (8, 6), (7, 10), (4, 11), (1, 10), (0, 6), (2, 4)], fill=C("#f5622e")); g.polygon([(4, 4), (6, 8), (4, 10), (2, 8)], fill=C("#ffe07a")); save("hu_lua", im)

effects()
def them():                                                         # da kham, vat lieu, bi kip, bia ai, linh thu bac Thong Than
    W = C("#ffffff"); HE = {"kim": "#e6ebf7", "moc": "#6fce5a", "thuy": "#4aa8f0", "hoa": "#ff6a3a", "tho": "#f0b83a"}
    for h, col in HE.items():
        c = C(col)
        for b in (1, 2, 3):
            im, g = new(22, 22)
            if b == 1: P = [(6, 9), (11, 6), (16, 9), (15, 15), (9, 16)]; g.polygon(P, fill=dark(c, .15)); g.polygon([(6, 9), (11, 6), (12, 11)], fill=lite(c, .4)); g.polygon([(12, 11), (16, 9), (15, 15)], fill=dark(c, .4))
            elif b == 2: g.polygon([(11, 2), (18, 8), (15, 18), (7, 18), (4, 8)], fill=c); g.polygon([(11, 2), (4, 8), (11, 9)], fill=lite(c, .55)); g.polygon([(11, 9), (18, 8), (15, 18)], fill=dark(c, .32)); g.polygon([(11, 9), (15, 18), (7, 18)], fill=dark(c, .12)); g.point((8, 6), fill=W)
            else:
                [g.line([(11 - 10 * math.cos(a), 11 - 10 * math.sin(a)), (11 + 10 * math.cos(a), 11 + 10 * math.sin(a))], fill=C("#ffe08a")) for a in (math.pi / 4, 3 * math.pi / 4)]
                g.polygon([(11, 1), (17, 6), (19, 12), (11, 20), (3, 12), (5, 6)], fill=c); g.polygon([(11, 1), (5, 6), (3, 12), (9, 9)], fill=lite(c, .6)); g.polygon([(11, 1), (17, 6), (13, 9), (9, 9)], fill=lite(c, .3)); g.polygon([(17, 6), (19, 12), (11, 20), (13, 9)], fill=dark(c, .3)); g.ellipse([8, 8, 13, 13], fill=W); g.ellipse([9, 9, 12, 12], fill=C("#fff4b0"))
            save(f"da_{h}{b}", outline(im))
    def ic(n, fn): im, g = new(22, 22); fn(g); save(n, outline(im))
    T, L = C("#8a6242"), C("#c99a5e")
    ic("vl_go", lambda g: [(g.line([(3, y + 5), (17, y)], fill=c, width=4), el(g, 15, y - 2, 19, y + 2, C("#f0dca8"))) for y, c in ((13, T), (8, L), (4, C("#a87a4c")))])
    ic("vl_dong", lambda g: (g.polygon([(3, 17), (5, 9), (10, 5), (16, 7), (19, 13), (17, 18)], fill=C("#b0703a")), g.polygon([(5, 9), (10, 5), (12, 11)], fill=C("#f0b070")), g.polygon([(12, 11), (16, 7), (19, 13)], fill=C("#7a4a2a")), g.rectangle([8, 13, 10, 15], fill=C("#6fc0a0"))))
    ic("vl_da", lambda g: (g.polygon([(3, 4), (8, 6), (13, 6), (18, 4), (16, 11), (19, 17), (13, 16), (11, 20), (8, 16), (2, 17), (5, 11)], fill=C("#b8865a")), g.polygon([(7, 8), (14, 8), (13, 14), (8, 14)], fill=C("#dcb488"))))
    ic("vl_nep", lambda g: (g.line([(5, 20), (11, 5)], fill=C("#8aa04a"), width=2), [el(g, x, y, x + 4, y + 3, C("#ffe08a")) for x, y in ((9, 1), (13, 4), (7, 5), (12, 8), (15, 8), (6, 9), (11, 12), (4, 13))]))
    ic("vl_hon", lambda g: (g.polygon([(11, 1), (17, 8), (18, 14), (14, 20), (7, 20), (3, 14), (5, 8), (8, 9)], fill=C("#b88aff")), g.polygon([(11, 7), (14, 12), (13, 17), (8, 17), (7, 12)], fill=C("#fff0ff"))))
    for m, col in (("hoa", "#ff8a3c"), ("moc", "#7ac84a"), ("thuy", "#5ab8ff"), ("tho", "#e0b04a"), ("kim", "#b8c4e0")):
        ic("trang_" + m, lambda g: (g.rectangle([4, 3, 17, 18], fill=C("#f0e0b0")), g.rectangle([3, 2, 18, 4], fill=C("#a8702c")), g.rectangle([3, 17, 18, 19], fill=C("#a8702c")), [g.line([(6, y), (9, y)], fill=C("#9a7a4a")) for y in (7, 10, 13)], el(g, 10, 7, 16, 13, C(col))))
    ic("i_chay", lambda g: (el(g, 11, 1, 16, 6, C("#ffe0b8")), g.line([(12, 7), (9, 13)], fill=C("#5ab0ff"), width=4), g.line([(9, 13), (14, 16), (12, 20)], fill=C("#ffd86a"), width=2), g.line([(9, 13), (6, 17), (2, 17)], fill=C("#ffd86a"), width=2), g.line([(12, 8), (16, 11), (19, 9)], fill=C("#ffe0b8"), width=2), g.line([(11, 8), (6, 8), (5, 11)], fill=C("#ffe0b8"), width=2)))
    ic("i_tu", lambda g: (g.line([(5, 17), (15, 5)], fill=C("#e8eef8"), width=3), g.line([(4, 12), (10, 18)], fill=C("#a8702c"), width=2), g.line([(3, 19), (6, 16)], fill=C("#7a4a2a"), width=3), g.arc([8, 8, 20, 20], 300, 170, fill=C("#8fe08f"), width=2), g.polygon([(17, 5), (21, 11), (15, 11)], fill=C("#8fe08f"))))
    ic("i_viec", lambda g: (el(g, 2, 2, 19, 19, C("#f0e0b0")), g.ellipse([2, 2, 19, 19], outline=C("#a8702c"), width=2), g.polygon([(15, 5), (12, 12), (9, 9)], fill=C("#e8483a")), g.polygon([(6, 16), (12, 12), (9, 9)], fill=C("#33478a"))))
    for n, glow in (("bia", "#8a8a96"), ("bia_sang", "#ffd86a"), ("bia_xong", "#7fd08a")):
        im, g = new(30, 38); S = C("#7c7a88"); g.rectangle([2, 31, 27, 36], fill=dark(S, .3)); g.rectangle([4, 29, 25, 32], fill=S); g.rounded_rectangle([6, 3, 23, 30], 7, fill=S); g.rounded_rectangle([8, 5, 21, 28], 5, fill=dark(S, .35)); g.line([(7, 9), (7, 28)], fill=lite(S, .5))
        G = C(glow); g.ellipse([11, 7, 18, 14], outline=G, width=1); [g.point((x, y), fill=G) for x, y in ((14, 10), (15, 11), (14, 11), (15, 10))]; [g.line([(11, y), (18, y)], fill=G) for y in (17, 20, 23, 26)]; g.polygon([(4, 31), (8, 27), (10, 32)], fill=C("#5a9a4a")); save(n, outline(im))
    # linh thu: ve mau sang, game se to trong suot va phong to
    def linh(n, w, h, f):
        im, g = new(w, h); f(g); a = np.array(im); al = a[..., 3] > 0; y = np.arange(h)[:, None] / h
        a[..., 3] = np.where(al, (255 * (1 - .45 * y)).astype("uint8"), 0); save("hu_linh_" + n, Image.fromarray(a))
    def ga(g):
        O, Y, R = C("#ff7a2a"), C("#ffd86a"), C("#e8402a")
        for i, (x, y) in enumerate(((2, 6), (6, 0), (0, 16), (4, 26))): g.polygon([(28, 34), (x, y), (x + 9, y + 2), (30, 28)], fill=(R, O, Y, O)[i])
        g.ellipse([18, 22, 48, 46], fill=O); g.polygon([(38, 30), (44, 10), (54, 12), (50, 34)], fill=Y); el(g, 43, 6, 57, 19, Y); [el(g, x, y, x + 6, y + 7, R) for x, y in ((43, 1), (48, 0), (53, 3))]; g.polygon([(56, 11), (64, 14), (56, 17)], fill=C("#fff0b0")); el(g, 54, 17, 58, 23, R); g.rectangle([51, 10, 53, 12], fill=C("#5a1216"))
        g.polygon([(22, 28), (44, 28), (30, 44)], fill=R); g.polygon([(24, 30), (38, 30), (29, 40)], fill=Y); [g.line([(x, 44), (x + 2, 56), (x + 8, 57)], fill=Y, width=3) for x in (29, 37)]; [g.polygon([(x, 50), (x - 7, 46), (x, 53)], fill=W) for x in (30, 38)]
    linh("hoa", 66, 60, ga)
    def tre(g):
        A, B, D = C("#4f9a3a"), C("#a8e86a"), C("#e8ffb0")
        for x, y0, l in ((14, 10, -6), (24, 2, -3), (33, 0, 0), (42, 3, 3), (52, 12, 6)):
            g.line([(x, 60), (x + l, y0)], fill=A, width=7); g.line([(x - 1, 60), (x + l - 1, y0)], fill=B, width=3)
            for y in range(y0 + 6, 60, 10): t = (60 - y) / (60 - y0); q = x + l * t; g.line([(q - 4, y), (q + 3, y)], fill=D, width=1)
            for s in (-1, 1): g.polygon([(x + l, y0 + 5), (x + l + s * 14, y0 + 1), (x + l + s * 9, y0 + 7)], fill=B)
    linh("moc", 66, 60, tre)
    def rongnuoc(g):
        A, B, D = C("#2f88d0"), C("#8fdcff"), C("#eafaff"); P = [(8 + i * 1.05 + 10 * math.sin(i * .17), 56 - i * .95) for i in range(40)]
        for i, (x, y) in enumerate(P): r = 4 + i * .13; g.ellipse([x - r, y - r, x + r, y + r], fill=A)
        for i, (x, y) in enumerate(P): r = 2 + i * .08; g.ellipse([x - r + 1, y - r - 1, x + r - 1, y + r - 2], fill=B)
        g.polygon([(36, 14), (44, 5), (54, 6), (65, 13), (64, 18), (54, 19), (62, 23), (50, 26), (38, 24)], fill=A); g.polygon([(40, 13), (45, 8), (54, 9), (62, 14), (48, 17)], fill=B); g.line([(44, 7), (34, 0)], fill=D, width=2); g.line([(50, 6), (43, 0)], fill=D, width=2); g.rectangle([51, 10, 54, 12], fill=W); g.line([(62, 15), (66, 7)], fill=D); g.polygon([(37, 18), (28, 14), (32, 21), (26, 24), (38, 26)], fill=D)
    linh("thuy", 68, 62, rongnuoc)
    def trau(g):
        A, B, D = C("#b07a34"), C("#f0c060"), C("#fff0b8")
        g.ellipse([8, 20, 50, 48], fill=A); g.ellipse([12, 22, 44, 36], fill=B); [g.rectangle([x, 42, x + 7, 58], fill=A) for x in (12, 22, 34, 43)]; [g.rectangle([x, 55, x + 7, 58], fill=D) for x in (12, 22, 34, 43)]
        g.polygon([(42, 20), (62, 22), (66, 34), (60, 42), (50, 38), (42, 32)], fill=A); g.polygon([(46, 22), (60, 24), (56, 32), (48, 30)], fill=B); g.arc([32, -8, 58, 24], 60, 200, fill=D, width=5); g.arc([46, -10, 76, 24], 110, 230, fill=D, width=5); g.rectangle([56, 27, 58, 29], fill=W); el(g, 60, 34, 63, 37, D); g.line([(9, 28), (2, 44)], fill=A, width=3)
    linh("tho", 70, 60, trau)
    def dao(g):
        A, B, D = C("#8a9ac8"), C("#dfe8ff"), C("#ffe08a")
        for i, (x, l) in enumerate(((33, 0), (20, -9), (46, 9), (9, -17), (57, 17))):
            t = (0, 7, 7, 17, 17)[i]; g.polygon([(x - 4 + l * -.4, 46), (x - 5 + l * .3, t + 10), (x + l * .4, t), (x + 5 + l * .3, t + 12), (x + 4 + l * -.4, 46)], fill=B); g.line([(x + 2 + l * -.4, 46), (x + 2 + l * .35, t + 8)], fill=A, width=2); g.rectangle([x - 7 + l * -.4, 45, x + 7 + l * -.4, 48], fill=D); g.rectangle([x - 1 + l * -.5, 48, x + 2 + l * -.5, 58], fill=C("#c8503a"))
    linh("kim", 68, 60, dao)
them()

# ---------------- ban do ----------------
def noise(w, h, s, seed):
    r = np.random.default_rng(seed); a = r.random((h // s + 3, w // s + 3)).astype("float32")
    return np.asarray(Image.fromarray(a).resize(((w // s + 3) * s, (h // s + 3) * s), Image.BICUBIC))[:h, :w]
def tones(n, cols, cuts):
    out = np.zeros(n.shape + (3,), "uint8"); out[:] = C(cols[0])[:3]
    for c, k in zip(cols[1:], cuts): out[n > k] = C(c)[:3]
    return out
class Map:
    def __init__(s, id, name, w, h, seed):
        s.id, s.name, s.w, s.h = id, name, w, h; s.Y, s.X = np.mgrid[0:h, 0:w].astype("float32"); s.n = noise(w, h, 24, seed); s.f = noise(w, h, 6, seed + 1); s.e = (noise(w, h, 16, seed + 2) - .5) * 14 + (noise(w, h, 5, seed + 3) - .5) * 5
        s.rnd = random.Random(seed); s.solid = np.zeros((h, w), bool); s.props = []; s.spots = {}; s.exits = []; s.packs = []; s.keep = []
    def ground(s, cols, cuts=(.42, .58, .74)): s.a = tones(s.n * .65 + s.f * .35, cols, cuts)
    def line(s, pts):
        d = np.full((s.h, s.w), 1e9, "float32")
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            vx, vy = x1 - x0, y1 - y0; t = np.clip(((s.X - x0) * vx + (s.Y - y0) * vy) / (vx * vx + vy * vy + 1e-6), 0, 1); d = np.minimum(d, np.hypot(s.X - x0 - t * vx, s.Y - y0 - t * vy))
        return d
    def paint(s, m, cols, cuts=(.45, .65)): t = tones(s.f * .6 + s.n * .4, cols, cuts); s.a[m] = t[m]
    def path(s, pts, w, cols=("#b98f5c", "#cda56c", "#dcb87e"), edge="#94703f"):
        d = s.line(pts) + s.e * .6; s.paint(d < w + 2, (edge, edge, edge)); s.paint(d < w, cols); s.keep.append((pts, w)); return d
    def water(s, m, shore=True):
        ve_gd.nuoc(s, m)
        if shore:
            b = np.asarray(Image.fromarray((m * 255).astype("uint8")).resize((s.w, s.h))) > 0; g = b.copy()
            for _ in range(4): g[1:] |= g[:-1]; g[:-1] |= g[1:]; g[:, 1:] |= g[:, :-1]; g[:, :-1] |= g[:, 1:]
            s.a[g & ~b] = C("#d9c48e")[:3]
        s.paint(m, ("#3a78a8", "#4a90be", "#5aa6d0")); up = np.roll(m, 3, 0); s.a[m & ~up] = C("#2c5a86")[:3]
        for _ in range(int(m.sum() / 260)):
            x, y = s.rnd.randrange(s.w - 8), s.rnd.randrange(s.h)
            if m[y, x] and m[y, x + 7]: s.a[y, x:x + s.rnd.randint(3, 7)] = C(s.rnd.choice(("#8fd0ea", "#bfe8f4")))[:3]
        s.solid |= m
    def tufts(s, n, c1, c2, ok=None):
        for _ in range(n):
            x, y = s.rnd.randrange(3, s.w - 4), s.rnd.randrange(4, s.h - 2)
            if ok is not None and not ok[y, x]: continue
            q, r = C(c1)[:3], C(c2)[:3]; s.a[y, x] = q; s.a[y - 1, x] = q; s.a[y - 2, x + 1] = r; s.a[y - 1, x - 2] = q; s.a[y, x - 1] = q; s.a[y - 1, x + 2] = r
    def stamp(s, file, x, y):
        im = Image.fromarray(s.a); p = Image.open(f"{OUT}/{file}.png"); im.paste(p, (int(x), int(y)), p); s.a = np.array(im)
    def flowers(s, n, ok):
        for _ in range(n):
            x, y = s.rnd.randrange(s.w - 12), s.rnd.randrange(s.h - 12)
            if ok[y, x] and ok[y + 11, x + 11]: s.stamp(f"_hoa{s.rnd.randrange(3)}", x, y)
    def prop(s, n, x, y):
        s.props.append([n, int(x), int(y)]); f = index[n].get("foot")
        if f: s.solid[max(0, int(y - f[1])):int(y), max(0, int(x - f[0] / 2)):int(x + f[0] / 2)] = True
    def scatter(s, names, n, gap, ok):
        got = []; t = 0
        while len(got) < n and t < n * 60:
            t += 1; x, y = s.rnd.randrange(16, s.w - 16), s.rnd.randrange(30, s.h - 6)
            if not ok[y, x] or any(abs(x - a) < gap and abs(y - b) < gap * .7 for a, b in got): continue
            if any(math.hypot(x - a, y - b) < 46 for a, b in s.clear()): continue
            got.append((x, y)); s.prop(s.rnd.choice(names), x, y)
    def clear(s): return list(s.spots.values()) + [p["pos"] for p in s.packs] + [e["at"] for e in s.exits] + [e["back"] for e in s.exits]
    def exit(s, to, rect, at, back, label): s.exits.append({"to": to, "rect": rect, "at": at, "back": back, "label": label})
    def cliff(s, inside, face, cols):                               # vach nui duoi mep san
        sh = np.zeros_like(inside); sh[face:] = inside[:-face]; f = sh & ~inside
        for k in range(face): t = np.zeros_like(inside); t[k:] = inside[:s.h - k] if k else inside; f |= t & ~inside
        v = (np.sin(s.X * .55 + s.f * 9) + s.f * 1.5); t = tones(v, cols, (.2, 1.1)); s.a[f] = t[f]
        d = np.zeros_like(inside); d[3:] = inside[:-3]; s.a[d & ~inside] = C("#3a3044")[:3]
    def done(s, start):
        Image.fromarray(s.a).save(f"{OUT}/map_{s.id}.png"); g = 8; H, W = s.h // g, s.w // g
        k = s.solid[:H * g, :W * g].reshape(H, g, W, g).mean((1, 3)) > .4
        seen = np.zeros_like(k); q = [(start[1] // g, start[0] // g)]; assert not k[q[0]], (s.id, "start"); seen[q[0]] = True
        while q:
            y, x = q.pop()
            for yy, xx in ((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)):
                if 0 <= yy < H and 0 <= xx < W and not k[yy, xx] and not seen[yy, xx]: seen[yy, xx] = True; q.append((yy, xx))
        def reach(p, r=3): y, x = int(p[1]) // g, int(p[0]) // g; return seen[max(0, y - r):y + r + 1, max(0, x - r):x + r + 1].any()
        for n, p in s.spots.items(): assert reach(p), (s.id, n)
        for e in s.exits: assert reach((e["rect"][0] + e["rect"][2] / 2, e["rect"][1] + e["rect"][3] / 2)) and reach(e["back"], 0), (s.id, e)
        for p in s.packs: assert reach(p["pos"], 0), (s.id, p)
        maps[s.id] = {"name": s.name, "w": s.w, "h": s.h, "start": start, "solid": ["".join("1" if v else "0" for v in r) for r in k], "props": s.props, **({"goc": s.goc} if hasattr(s, "goc") else {}), **({"den": s.den} if hasattr(s, "den") else {}), **{k: getattr(s, k) for k in ("lach", "doan", "day", "co", "lo", "tru", "cua", "guong", "da", "sen", "ngon", "chot", "canh") if hasattr(s, k)}, "spots": s.spots, "exits": s.exits, "packs": s.packs}
        ve_gd.xong(s, maps)
        print(s.id, s.w, s.h, "canh vat", len(s.props), "di duoc %d%%" % (100 * seen.mean()))
maps = {}
GRASS = ("#4c8a48", "#589a4e", "#66a852", "#78b65a")
def nui():
    m = Map("nui", "Đỉnh Mù", 800, 560, 11); r = np.hypot((m.X - 400) / 368, (m.Y - 250) / 222); inside = (r + m.e / 260 < 1); ex = m.line([(610, 420), (640, 560)]) + m.e * .5 < 30; inside |= ex
    m.a = tones(m.n * .7 + m.f * .3, ("#a9bfd8", "#bfd2e4", "#d6e4ef", "#eef5f9"), (.38, .52, .68)); land = Map("x", "", 800, 560, 12); land.ground(GRASS); m.cliff(inside, 34, ("#5c5668", "#74708a", "#8e8ba2")); m.a[inside] = land.a[inside]; m.solid |= ~inside
    riv = m.line([(560, 20), (540, 130), (600, 230), (690, 300), (760, 330)]) + m.e * .5; m.water((riv < 15) & inside)
    m.spots = {"ba": [262, 212], "chim": [380, 170], "suoi": [508, 160], "manh": [402, 330], "nghi": [160, 250], "ruong1": [140, 330]}
    m.path([(236, 214), (300, 260), (430, 290), (560, 370), (612, 430), (640, 560)], 11); m.path([(300, 260), (400, 200), (516, 168)], 8)
    m.exit("rung", [600, 536, 80, 24], [70, 300], [622, 490], "Rừng Tre")
    ok = inside & (riv > 30) & (m.line([(236, 214), (300, 260), (430, 290), (560, 370), (612, 430), (640, 560)]) > 26) & (m.line([(300, 260), (400, 200), (516, 168)]) > 22); ok[:, :60] = False
    for y in range(302, 372, 14): m.paint((m.Y > y) & (m.Y < y + 8) & (m.X > 330) & (m.X < 478), ("#6b4a32", "#7a5638", "#8a6340"))
    for y in range(302, 372, 14): m.tufts(150, "#3f7a3c", "#8fcf62", (m.Y > y + 1) & (m.Y < y + 7) & (m.X > 334) & (m.X < 474) & (np.hypot(m.X - 402, m.Y - 330) > 14))
    g = ok & ~((m.X > 312) & (m.X < 496) & (m.Y > 286) & (m.Y < 392)); m.tufts(1500, "#3c7440", "#8fcf62", g); m.flowers(46, g)
    m.prop("nhasan", 206, 194); [m.prop("rao", x, 392) for x in (346, 380, 414, 448)]; m.prop("rom", 120, 240); m.prop("gieng", 330, 176)
    m.scatter(["cay1", "cay2", "cay1", "dao"], 24, 44, g & (r < .93) & (np.hypot(m.X - 206, m.Y - 170) > 92)); m.scatter(["da1", "da2", "bui", "bui"], 22, 34, g & (r < .95) & (np.hypot(m.X - 206, m.Y - 170) > 84)); m.done([300, 250])
def rung():
    m = Map("rung", "Rừng Tre", 1040, 560, 21); m.ground(("#2f5c46", "#386b4a", "#447a4c", "#528a50")); P = [(0, 300), (150, 300), (270, 200), (430, 180), (540, 280), (560, 400), (720, 430), (860, 320), (1040, 300)]
    clr = np.minimum(np.hypot(m.X - 430, m.Y - 200) - 60, np.hypot(m.X - 700, m.Y - 410) - 75); B = [(480, 190), (560, 110), (560, 0)]; d = np.minimum(np.minimum(m.line(P), m.line(B)), clr + 24); pond = np.hypot((m.X - 300) / 1.5, m.Y - 400) + m.e * .5
    m.tufts(1500, "#28503c", "#6aa35a"); m.path(P, 12, ("#8a7350", "#9c845c", "#b0986c"), "#5e5238"); m.path(B, 11, ("#8a7350", "#9c845c", "#b0986c"), "#5e5238"); m.water(pond < 46)
    for _ in range(420):
        x, y = m.rnd.randrange(8, m.w - 8), m.rnd.randrange(8, m.h - 4); m.a[y, x:x + 5] = C(m.rnd.choice(("#b8a860", "#8a8048", "#6f9a4a")))[:3]
    m.solid |= (d > 96) & (np.hypot((m.X - 300) / 1.5, m.Y - 400) > 80) | ((m.Y < 30) & (np.abs(m.X - 560) > 44))
    m.solid[:8] = m.solid[-8:] = True; m.solid[:8, 516:604] = False
    m.spots = {"gia": [300, 330], "suoi2": [372, 350], "ruong1": [430, 150], "ruong2": [250, 462]}; m.path([(290, 215), (300, 330)], 7, ("#8a7350", "#9c845c", "#b0986c"), "#5e5238"); m.solid[200:345, 280:320] = False
    m.packs = [{"pos": [440, 210], "waves": [["dacon", "dacon"]]}, {"pos": [700, 405], "waves": [["dacon", "dacon", "dacon"], ["dalan"]]}]
    m.exit("nui", [0, 260, 14, 80], [628, 500], [46, 300], "Đỉnh Mù"); m.exit("dong", [1026, 260, 14, 80], [60, 400], [990, 304], "Đồng Hạn"); m.exit("duong", [515, 0, 90, 14], [480, 545], [560, 56], "Quán Bên Đường")
    ok = (d > 34) & (pond > 66) & (m.line([(290, 215), (300, 330)]) > 26); m.scatter(["tre1", "tre2", "tre3"], 170, 27, ok); m.scatter(["bui", "da1", "bui"], 30, 30, (d > 22) & (pond > 60)); m.done([60, 300])
def cracks(m, n, seed, ok):
    r = np.random.default_rng(seed); p = np.stack([r.uniform(0, m.w, n), r.uniform(0, m.h, n)], 1).astype("float32"); f1 = np.full((m.h, m.w), 1e9, "float32"); f2 = f1.copy()
    for x, y in p:
        d = np.hypot(m.X - x + m.e * .4, m.Y - y); f2 = np.where(d < f1, f1, np.minimum(f2, d)); f1 = np.minimum(f1, d)
    c = (f2 - f1 < 1.7) & ok; m.a[c] = C("#8a5c3a")[:3]; l = np.roll(c, 1, 0) & ~c & ok; m.a[l] = C("#e0b87c")[:3]
def dong():
    m = Map("dong", "Đồng Hạn", 1160, 720, 31); m.ground(("#bd9058", "#c99c62", "#d4a96e", "#dfb67a")); P1 = [(0, 400), (240, 410), (520, 380), (800, 400), (1160, 380)]; P2 = [(560, 390), (590, 220), (580, 0)]; P3 = [(560, 390), (590, 560), (585, 720)]
    pd = [(110, 110, 300, 200), (700, 500, 960, 640), (200, 520, 460, 650), (780, 110, 1000, 190)]; inp = np.zeros_like(m.solid)
    for x0, y0, x1, y1 in pd: inp |= (m.X > x0) & (m.X < x1) & (m.Y > y0) & (m.Y < y1)
    cracks(m, 560, 5, (np.minimum(m.line(P1), m.line(P2)) > 14))
    for x0, y0, x1, y1 in pd:
        b = (m.X > x0 - 5) & (m.X < x1 + 5) & (m.Y > y0 - 5) & (m.Y < y1 + 5); i = (m.X > x0) & (m.X < x1) & (m.Y > y0) & (m.Y < y1); m.paint(b & ~i, ("#94703f", "#a57e4a", "#b58d56"))
        for x in range(x0 + 7, x1 - 4, 10):
            for y in range(y0 + 9, y1 - 2, 11):
                if m.rnd.random() < .8: m.a[y - 4:y, x] = C("#a8883c")[:3]; m.a[y - 5, x + m.rnd.choice((-1, 1))] = C("#c9a94e")[:3]; m.a[y - 3, x + 1] = C("#8a6c30")[:3]
    path = ("#dcc08a", "#e6cd9a", "#efdaac"); m.path(P1, 12, path, "#b08a56"); m.path(P2, 10, path, "#b08a56"); m.path(P3, 9, path, "#b08a56")
    pond = np.hypot((m.X - 760) / 1.35, m.Y - 300) + m.e * .5; m.paint(pond < 38, ("#8a6844", "#97734c", "#a47e54")); m.water(pond < 19); hole = np.hypot((m.X - 960) / 1.3, m.Y - 240); m.paint(hole < 15, ("#4a3428", "#5b4028", "#5b4028"))
    m.spots = {"coc": [330, 360], "cua": [985, 262], "ong": [830, 560], "gau": [190, 262], "cop": [960, 470], "nuoc": [730, 318], "lo": [960, 256], "to": [830, 590], "chai": [470, 340], "ruong1": [1090, 90], "ruong2": [90, 660]}
    m.packs = [{"pos": [640, 480], "waves": [["nang", "nang"]]}, {"pos": [420, 230], "waves": [["nang", "qua"]]}, {"pos": [1040, 540], "waves": [["qua", "qua", "nang"]]}]
    m.exit("rung", [0, 360, 14, 90], [980, 304], [44, 405], "Rừng Tre"); m.exit("troi", [540, 0, 90, 14], [320, 410], [582, 50], "Cổng Trời"); m.exit("lang", [1146, 340, 14, 90], [60, 380], [1110, 384], "Làng Gióng"); m.exit("doi", [540, 706, 90, 14], [505, 60], [585, 660], "Đồi Gió")
    m.tufts(260, "#a8883c", "#c9a94e"); m.solid[:8, :530] = m.solid[:8, 640:] = True; m.solid[-8:, :530] = m.solid[-8:, 640:] = True
    pathd = np.minimum(np.minimum(m.line(P1), m.line(P2)), m.line(P3)); ok = (pathd > 34) & ~inp & (pond > 66) & (hole > 60); m.prop("nha1", 400, 330); m.prop("rom", 460, 318); m.prop("rom", 690, 636); ok &= np.hypot(m.X - 400, m.Y - 300) > 80
    m.scatter(["kho1", "kho2"], 26, 60, ok); m.scatter(["da3", "da3", "bui2", "bui2"], 46, 40, ok); m.done([60, 400])
def troi():
    m = Map("troi", "Cổng Trời", 640, 480, 41); r = np.maximum(np.abs(m.X - 320) / 250, np.abs(m.Y - 230) / 175); r = (np.abs((m.X - 320) / 268) ** 4 + np.abs((m.Y - 230) / 180) ** 4) ** .25; inside = r + m.e / 420 < 1; inside |= (np.abs(m.X - 320) < 34) & (m.Y > 300)
    m.a = tones(m.n * .7 + m.f * .3, ("#6f86c0", "#8ea6d6", "#b4c8ea", "#e2ecfa"), (.36, .5, .66)); fl = tones(m.f, ("#b8bfd2", "#c4cadb", "#cfd5e4"), (.4, .7)); gx = ((m.Y // 20).astype(int) % 2) * 16; seam = ((m.Y.astype(int) % 20) == 0) | (((m.X.astype(int) + gx) % 32) == 0); fl[seam] = C("#969db6")[:3]; hl = ((m.Y.astype(int) % 20) == 1) & ~seam; fl[hl] = C("#dde2ee")[:3]
    m.cliff(inside, 30, ("#7480a4", "#8f9bbd", "#aab5d2")); m.a[inside] = fl[inside]; m.solid |= ~inside
    d = np.hypot(m.X - 320, m.Y - 250)
    for a, b, c in ((92, 95, "#d9a441"), (76, 78, "#d9a441"), (30, 32, "#d9a441")): m.a[(d > a) & (d < b)] = C(c)[:3]
    th = np.arctan2(m.Y - 250, m.X - 320); m.a[(d < 26) & (np.cos(th * 8) * 9 + 14 > d)] = C("#e8c060")[:3]; m.a[(d > 80) & (d < 90) & (np.cos(th * 24) > .55)] = C("#b8863a")[:3]
    for y in range(400, 480, 9): m.a[y:y + 2, 288:352] = C("#8f97b2")[:3]
    m.spots = {"troi": [320, 122], "mua": [320, 150], "ruong1": [120, 250]}; m.exit("dong", [286, 466, 68, 14], [582, 70], [320, 430], "Đồng Hạn")
    m.prop("cong", 320, 110); m.solid[:104] = True; m.prop("trong", 130, 160); m.prop("trong", 510, 160); [m.prop("da2", x, y) for x, y in ((90, 330), (548, 336))]; m.done([320, 410])
def lang():
    m = Map("lang", "Làng Gióng", 1120, 720, 51); m.ground(GRASS); P1 = [(0, 380), (260, 380), (520, 340), (820, 360), (1000, 420), (1120, 420)]; P2 = [(520, 340), (520, 140)]; P3 = [(640, 345), (660, 560)]
    riv = m.line([(0, 640), (300, 620), (640, 660), (900, 610), (1120, 630)]) + m.e; pd = [(740, 90, 900, 180), (920, 90, 1070, 180), (740, 200, 900, 290), (920, 200, 1070, 290)]; inp = np.zeros_like(m.solid)
    for x0, y0, x1, y1 in pd:
        b = (m.X > x0 - 6) & (m.X < x1 + 6) & (m.Y > y0 - 6) & (m.Y < y1 + 6); i = (m.X > x0) & (m.X < x1) & (m.Y > y0) & (m.Y < y1); inp |= b; m.paint(b, ("#94703f", "#a57e4a", "#b58d56")); m.paint(i, ("#4f93a8", "#5fa5b4", "#74b8c0"))
        for x in range(x0 + 5, x1 - 3, 7):
            for y in range(y0 + 8, y1 - 1, 8): m.a[y - 4:y, x] = C("#4f9a48")[:3]; m.a[y - 5, x + 1] = C("#9fd860")[:3]; m.a[y - 4, x - 1] = C("#7cc050")[:3]
    m.water(riv < 44); m.path(P1, 13); m.path(P2, 9); m.path(P3, 9); pl = np.hypot((m.X - 530) / 1.5, m.Y - 330) + m.e; m.paint(pl < 66, ("#b98f5c", "#cda56c", "#dcb87e"))
    for y in range(556, 640, 5): m.a[y:y + 4, 646:676] = C("#a87a4c")[:3]; m.a[y + 4, 646:676] = C("#6b4a32")[:3]
    m.solid[556:636, 646:676] = False; m.solid[-90:] |= (m.X[-90:] < 646) | (m.X[-90:] > 676)
    m.spots = {"me": [250, 330], "ren": [850, 420], "gia": [470, 312], "chai": [660, 600], "ruong1": [1060, 480], "com1": [380, 240], "com2": [640, 230], "com3": [150, 540], "com4": [330, 520], "com5": [520, 150], "lieu": [252, 566], "banh": [300, 578], "xe": [470, 356], "lo": [838, 420]}; m.packs = [{"pos": [200, 440], "min": 9, "waves": [["matroi", "matroi"]]}, {"pos": [580, 220], "min": 9, "waves": [["matroi", "matroi", "matroi"]]}]; m.exit("dam", [1106, 380, 14, 80], [60, 330], [1070, 420], "Bến Đầm"); m.exit("dong", [0, 336, 14, 90], [1090, 384], [44, 380], "Đồng Hạn")
    for n, x, y in (("nha1", 230, 300), ("nha2", 380, 220), ("nha1", 640, 210), ("nha2", 150, 520), ("nha1", 330, 500), ("nha2", 520, 130), ("cayda", 440, 296), ("gieng", 600, 300), ("quan", 560, 400), ("quan", 470, 420), ("nharen", 880, 400), ("rom", 300, 306), ("rom", 220, 530), ("rom", 700, 200)): m.prop(n, x, y)
    big = np.full((m.h, m.w), 1e9, "float32")
    for n, x, y in m.props: big = np.minimum(big, np.hypot(m.X - x, m.Y - y + 20))
    ok = (np.minimum(np.minimum(m.line(P1), m.line(P2)), m.line(P3)) > 30) & ~inp & (riv > 62) & (pl > 84) & (big > 60); m.tufts(1700, "#3c7440", "#8fcf62", ok); m.flowers(70, ok); m.solid[:10] = True; m.solid[:376, -8:] = m.solid[464:, -8:] = True
    m.scatter(["cay1", "cay2", "tre1", "tre2"], 44, 42, ok); m.scatter(["bui", "bui", "da1"], 40, 32, ok); m.done([60, 380])
def dam():
    m = Map("dam", "Bến Đầm", 1000, 620, 61); m.ground(("#4a8a58", "#569a5e", "#62a864", "#74b66a")); P1 = [(0, 330), (300, 330), (560, 300), (760, 390), (830, 455)]; P2 = [(560, 300), (620, 160), (640, 0)]
    sh = m.Y - (482 + 14 * np.sin(m.X / 80)) + m.e * .3; m.path(P1, 12); m.path(P2, 11); dk = (sh > -44) & (sh < -18); m.paint(dk, ("#8a6844", "#9c7850", "#ae8a60")); m.paint((sh > -18) & (sh < 4), ("#c8b078", "#d6c08a", "#e2ce9c")); m.water(sh > 4)
    for x in range(20, 980, 26): m.a[int(446 + 14 * math.sin(x / 80)):int(452 + 14 * math.sin(x / 80)), x:x + 3] = C("#5b4028")[:3]
    for y in range(452, 572, 5): m.a[y:y + 4, 814:846] = C("#a87a4c")[:3]; m.a[y + 4, 814:846] = C("#6b4a32")[:3]
    m.solid[440:570, 814:846] = False; m.solid[:8, :590] = m.solid[:8, 690:] = True; m.solid[:, -8:] = True; m.solid[-40:] = True
    m.spots = {"son": [420, 372], "de": [430, 432], "chu": [700, 420], "tan": [240, 170], "tda": [170, 210], "tcau": [240, 120], "tday": [320, 200], "ruong1": [90, 120], "ruong2": [930, 250], "bt1": [560, 486], "bt2": [796, 486]}
    m.packs = [{"pos": [560, 130], "waves": [["song", "song", "tom"]]}, {"pos": [860, 330], "waves": [["song", "song"], ["tom", "tom"]]}]
    m.exit("lang", [0, 290, 14, 80], [1060, 420], [44, 330], "Làng Gióng"); m.exit("dao", [814, 548, 32, 14], [380, 440], [830, 520], "Thuyền ra Đảo Dưa"); m.exit("loa", [596, 0, 90, 14], [500, 700], [640, 50], "Loa Thành")
    ok = (np.minimum(m.line(P1), m.line(P2)) > 30) & (sh < -60); ok &= np.minimum(np.hypot(m.X - 240, m.Y - 170), np.hypot(m.X - 420, m.Y - 372)) > 40; m.tufts(1500, "#3c7440", "#8fcf62", ok); m.flowers(60, ok); m.prop("nha2", 460, 260); m.prop("nha1", 860, 240); m.prop("quan", 660, 370); m.prop("co", 380, 380); ok &= (np.hypot(m.X - 460, m.Y - 236) > 76) & (np.hypot(m.X - 860, m.Y - 216) > 76)
    for x, y in ((170, 210), (240, 120), (320, 200), (90, 120), (930, 250)): ok &= np.hypot(m.X - x, m.Y - y) > 34
    m.scatter(["cay1", "tre1", "cay2", "tre2"], 46, 42, ok); m.scatter(["bui", "da1", "bui"], 34, 32, ok); m.done([60, 330])
def dao():
    m = Map("dao", "Đảo Dưa", 760, 540, 71); r = np.hypot((m.X - 380) / 300, (m.Y - 250) / 185) + m.e / 220; m.a = tones(m.n * .7 + m.f * .3, ("#d8bf84", "#e4cd94", "#eedaa6", "#f6e6ba"), (.36, .52, .68)); m.water(r > 1); gr = Map("x", "", 760, 540, 72); gr.ground(("#5a9a4a", "#68a852", "#7ab65a", "#8cc465")); i = r < .66; m.a[i] = gr.a[i]
    for y in range(400, 482, 5): m.a[y:y + 4, 364:396] = C("#a87a4c")[:3]; m.a[y + 4, 364:396] = C("#6b4a32")[:3]
    m.solid[396:482, 364:396] = False
    for y in range(250, 330, 16): m.paint((m.Y > y) & (m.Y < y + 9) & (m.X > 200) & (m.X < 330), ("#8a6340", "#9a7048", "#aa8052"))
    m.spots = {"tiem": [360, 210], "vuon": [264, 340], "bien": [560, 330], "ruong1": [600, 180], "ruong2": [170, 170]}; m.packs = [{"pos": [500, 170], "waves": [["haiau", "haiau"], ["haiau", "haiau", "haiau"]]}]
    m.exit("dam", [364, 468, 32, 14], [830, 510], [380, 430], "Thuyền về Bến Đầm")
    ok = (r < .9) & ~((m.X > 180) & (m.X < 350) & (m.Y > 230) & (m.Y < 356)) & (np.hypot(m.X - 380, m.Y - 400) > 60) & ~((np.abs(m.Y - 340) < 34) & (m.X > 240) & (m.X < 610)); [m.prop("dua", x, y) for y in (258, 274, 290, 306, 322) for x in range(212 + (y // 16 % 2) * 8, 326, 27)]; m.prop("nha1", 420, 190)
    for x, y, d in ((420, 166, 74), (600, 180, 30), (170, 170, 30), (560, 330, 40), (360, 210, 34), (500, 170, 34)): ok &= np.hypot(m.X - x, m.Y - y) > d
    m.tufts(500, "#3c7440", "#a8d870", ok & i); m.scatter(["tcau", "cay2", "tcau"], 24, 46, ok); m.scatter(["da3", "bui", "da1"], 22, 34, ok); m.done([380, 440])
def loa():
    m = Map("loa", "Loa Thành", 1000, 780, 81); m.ground(("#7a8a52", "#88985a", "#96a664", "#a4b270")); cx, cy = 500, 350; X, Y = m.X - cx, m.Y - cy; th = np.degrees(np.arctan2(Y, X)) % 360; walls = np.zeros_like(m.solid)
    q = lambda a, b: np.hypot(X / a, Y / b); m.paint(q(432, 322) < 1, ("#a89468", "#b6a274", "#c4b080", "#d0bd8e")); m.paint(q(250, 160) < 1, ("#b4aea4", "#c0bab0", "#ccc6bc"))
    fl = (((m.Y.astype(int) % 22) == 0) | (((m.X.astype(int) + (m.Y // 22).astype(int) % 2 * 20) % 40) == 0)) & (q(250, 160) < 1); m.a[fl] = C("#9a948c")[:3]
    for a, b, gate, half in ((432, 322, 62, 8), (346, 244, 180, 9), (256, 166, 90, 10)):         # ba vong, cua lech nhau nen duong vao xoay nhu vo oc
        d = np.minimum(np.abs(th - gate), 360 - np.abs(th - gate)); walls |= (np.abs(q(a, b) - 1) * (a + b) / 2 < 9) & (d > half)
    f = np.zeros_like(walls); f[16:] = walls[:-16]
    for k in range(16): t = np.zeros_like(walls); t[k:] = walls[:m.h - k] if k else walls; f |= t
    m.paint(f & ~walls, ("#6a4a36", "#7a5840", "#8a664a")); br = f & ~walls & ((m.Y.astype(int) % 6) == 0); m.a[br] = C("#56392a")[:3]; m.paint(walls, ("#b8905c", "#c8a06a", "#d6b07a")); m.solid |= f
    edge = walls & ~np.roll(walls, 1, 0); m.a[edge] = C("#f0d49a")[:3]
    P = [(500, 780), (520, 700), (690, 645)]; m.path(P, 13); m.solid[-8:, :460] = m.solid[-8:, 540:] = True; m.solid[:8] = True; m.solid[:, :8] = m.solid[:, -8:] = True
    m.spots = {"vua": [500, 268], "rua": [560, 300], "my": [330, 350], "su": [380, 700], "ly": [760, 690], "ruong1": [920, 90], "ruong2": [500, 72], "ruong3": [80, 350]}
    m.packs = [{"pos": [845, 480], "waves": [["ambinh", "ambinh"], ["ambinh", "matroi", "ambinh"]]}, {"pos": [500, 636], "waves": [["ambinh", "ambinh", "ambinh"]]}, {"pos": [250, 450], "waves": [["linhan", "ambinh"], ["linhan", "matroi", "matroi"]]}]
    m.exit("dam", [460, 766, 80, 14], [640, 60], [500, 730], "Bến Đầm")
    ok = (q(470, 362) > 1) & (m.line(P) > 34); [m.prop("co", x, y) for x, y in ((676, 664), (742, 640), (446, 548), (560, 548))]; m.prop("dien", 500, 250); m.solid[214:252, 430:570] = True
    for x, y in ((380, 700), (760, 690), (920, 90), (80, 350)): ok &= np.hypot(m.X - x, m.Y - y) > 40
    m.tufts(1400, "#5a7040", "#c0cc80", ok); m.flowers(40, ok); m.scatter(["cay1", "cay2", "tre3", "tre1"], 60, 42, ok); m.scatter(["da1", "bui", "da2"], 30, 34, ok); m.done([500, 720])
def doi():
    m = Map("doi", "Đồi Gió", 1000, 660, 91); m.ground(("#6a9a48", "#7aaa50", "#8aba58", "#9cc864")); P1 = [(505, 0), (500, 140), (420, 300), (260, 370), (0, 370)]; P2 = [(420, 300), (600, 300), (740, 260)]
    sea = m.X - (866 + 16 * np.sin(m.Y / 60)) + m.e; m.paint(sea > -46, ("#c8b078", "#d6c08a", "#e2ce9c")); m.water(sea > 0); m.path(P1, 12); m.path(P2, 9)
    for k in range(5): d = np.abs(np.hypot((m.X - 300 - k * 90) / 2.2, m.Y - 560 + k * 100) - 60) + m.e * .2; m.a[(d < 1.6) & (sea < -50)] = C("#a8d070")[:3]
    m.spots = {"so": [330, 262], "muc": [455, 232], "bo": [230, 470], "chuong": [540, 470], "vong": [740, 205], "ta": [790, 430], "tb": [745, 240], "d1": [700, 385], "d2": [806, 345], "d3": [700, 300], "ruong1": [120, 120], "ruong2": [930, 90] if False else [800, 600]}
    m.packs = [{"pos": [200, 230], "min": 16, "waves": [["ho"], ["ran", "ran"]]}, {"pos": [620, 560], "min": 16, "waves": [["ran", "ran", "ran"], ["ho", "ho"]]}]
    m.exit("dong", [460, 0, 90, 14], [585, 650], [505, 60], "Đồng Hạn"); m.exit("xom", [0, 325, 14, 90], [1060, 370], [46, 370], "Xóm Bếp"); m.solid[:8, :455] = m.solid[:8, 555:] = m.solid[-8:] = True; m.solid[:320, :8] = m.solid[420:, :8] = True
    [m.prop("da2", x, y) for x, y in ((700, 385), (806, 345), (700, 300))]; [m.prop("rao", x, y) for x, y in ((590, 440), (624, 440), (590, 520), (624, 520))]; m.prop("rom", 640, 484)
    ok = (np.minimum(m.line(P1), m.line(P2)) > 30) & (sea < -54) & ~((m.X > 640) & (m.Y > 170) & (m.Y < 460)) & ~((m.X > 170) & (m.X < 660) & (m.Y > 380) & (m.Y < 545)); m.tufts(1900, "#5a8a3a", "#c0e080", ok); m.flowers(90, ok); m.scatter(["cay2", "cay1"], 26, 60, ok); m.scatter(["bui", "da1", "da2"], 34, 36, ok); m.done([505, 60])
def xom():
    m = Map("xom", "Xóm Bếp", 1120, 700, 101); m.ground(("#4a7a48", "#568a4e", "#629a54", "#70aa5c")); P1 = [(1120, 370), (820, 370), (540, 380), (280, 400), (0, 400)]; P2 = [(300, 395), (300, 250)]; P3 = [(820, 370), (850, 260)]
    pond = np.hypot((m.X - 640) / 1.7, m.Y - 580) + m.e * .5; m.water(pond < 56); m.path(P1, 13); m.path(P2, 9); m.path(P3, 9); pl = np.hypot((m.X - 540) / 1.6, m.Y - 370) + m.e; m.paint(pl < 74, ("#a8835a", "#bc966a", "#ccaa7a"))
    m.spots = {"tam": [300, 262], "kiep": [300, 330], "khoai": [850, 330], "tre": [830, 420], "bahang": [640, 345], "lythong": [520, 385], "sanh": [452, 372], "congchua": [580, 330], "ruong1": [1040, 600], "ruong2": [90, 120]}
    m.packs = [{"pos": [960, 500], "min": 17, "waves": [["blua", "blua"], ["bdao", "blua"]]}, {"pos": [130, 540], "min": 17, "waves": [["bdao", "bdao"], ["blua", "blua", "bdao"]]}]
    m.exit("doi", [1106, 325, 14, 90], [60, 370], [1070, 370], "Đồi Gió"); m.exit("goc", [0, 355, 14, 90], [1020, 380], [46, 400], "Gốc Đa"); m.solid[:8] = m.solid[-8:] = True; m.solid[:320, -8:] = m.solid[420:, -8:] = True; m.solid[:350, :8] = m.solid[450:, :8] = True
    for n, x, y in (("nha1", 420, 220), ("gieng", 190, 250), ("nha2", 850, 236), ("nha2", 960, 250), ("nha1", 560, 230), ("nha1", 200, 640), ("nha1", 420, 620), ("nha1", 980, 640), ("quan", 690, 340), ("bep", 610, 440), ("rom", 500, 236), ("rom", 1010, 270), ("cay1", 190, 330)): m.prop(n, x, y)
    big = np.full((m.h, m.w), 1e9, "float32")
    for n, x, y in m.props: big = np.minimum(big, np.hypot(m.X - x, m.Y - y + 20))
    ok = (np.minimum(np.minimum(m.line(P1), m.line(P2)), m.line(P3)) > 30) & (pond > 74) & (pl > 90) & (big > 58) & ~((m.X > 130) & (m.X < 480) & (m.Y > 225) & (m.Y < 460)) & ~((m.X > 700) & (m.X < 970) & (m.Y > 290) & (m.Y < 520))
    m.tufts(1700, "#3c6a3c", "#8fcf62", ok); m.flowers(60, ok); m.scatter(["cay1", "cay2", "tre1", "tre2"], 46, 42, ok); m.scatter(["bui", "bui", "da1"], 36, 32, ok); m.done([1060, 370])
def goc():
    m = Map("goc", "Gốc Đa", 1080, 740, 111); m.ground(("#33563c", "#3e6642", "#4a764a", "#578650")); P1 = [(1080, 380), (840, 400), (560, 430), (260, 400), (0, 400)]; P2 = [(550, 430), (480, 200)]
    clr = np.minimum(np.hypot((m.X - 450) / 1.75, m.Y - 215) - 132, np.hypot((m.X - 830) / 1.5, m.Y - 330) - 150); d = np.minimum(np.minimum(m.line(P1), m.line(P2)), clr + 26); mud = ("#6a5a44", "#7a684e", "#8a785a")
    m.tufts(1700, "#28483a", "#6aa35a"); m.path(P1, 12, mud, "#4a3e30"); m.path(P2, 11, mud, "#4a3e30"); e = np.hypot((m.X - 450) / 1.75, m.Y - 215) + m.e * .5; m.paint(e < 92, ("#6e6a5c", "#7c7868", "#8a8676"))
    m.solid |= (d > 100) | (m.Y < 30); m.solid[:8] = m.solid[-8:] = True; m.solid[:, :6] = m.solid[:, -6:] = True; m.solid[350:440, :6] = m.solid[335:430, -6:] = False
    m.spots = {"butu": [330, 372], "mieu": [450, 225], "sanh": [960, 330], "cuoi": [745, 352], "goc": [840, 330], "ruong1": [250, 200], "ruong2": [700, 230], "r1": [770, 300], "r2": [910, 300], "r3": [775, 372], "r4": [905, 372], "r5": [840, 392]}
    m.packs = [{"pos": [640, 440], "min": 18, "waves": [["khi", "khi"], ["ran", "ran", "khi"]]}, {"pos": [170, 400], "min": 18, "waves": [["ran", "ho"], ["ho", "khi", "khi"]]}]
    m.exit("xom", [1066, 335, 14, 90], [60, 400], [1030, 380], "Xóm Bếp"); m.exit("hang", [0, 350, 14, 90], [830, 340], [46, 400], "Hang Đại Bàng")
    m.prop("mieu", 450, 132); m.prop("dathan", 840, 335); m.prop("nha1", 985, 290); [m.prop("da1", x, y) for x, y in ((280, 160), (630, 160))]
    ok = (d > 36) & ~((np.hypot((m.X - 450) / 1.75, m.Y - 215)) < 126) & ~(np.hypot((m.X - 830) / 1.5, m.Y - 330) < 136); m.scatter(["tre1", "tre3", "cay1", "cay1", "tre2"], 190, 28, ok); m.scatter(["bui", "da1", "bui"], 30, 30, (d > 24) & ok); m.done([1020, 380])
def hang():
    m = Map("hang", "Hang Đại Bàng", 900, 640, 121); r = np.hypot((m.X - 380) / 330, (m.Y - 320) / 235) + m.e / 300; inside = (r < 1) | ((np.abs(m.Y - 340 + m.e) < 46) & (m.X > 560)); m.a = tones(m.n * .6 + m.f * .4, ("#1a1624", "#221c2e", "#2a2438"), (.45, .65))
    fl = tones(m.n * .5 + m.f * .5, ("#4a465c", "#565268", "#625e76", "#706c84"), (.4, .56, .72)); m.cliff(inside, 26, ("#2e283e", "#3a344c", "#484260")); m.a[inside] = fl[inside]; m.solid |= ~inside
    nest = np.hypot((m.X - 170) / 1.4, m.Y - 230) + m.e * .4; m.paint((nest < 44) & inside, ("#6a4e34", "#7e6040", "#94744e")); m.a[(np.abs(np.hypot((m.X - 380) / 1.35, m.Y - 330) + m.e * .3 - 104) < 1.5) & inside] = C("#8a86a0")[:3]
    m.spots = {"sanh": [640, 330], "congchua": [172, 236], "giua": [380, 330], "ruong1": [380, 130], "ruong2": [150, 430]}; m.packs = [{"pos": [745, 345], "min": 19, "waves": [["quyhang", "quyhang"], ["quyhang", "ran", "quyhang"]]}]
    m.exit("goc", [886, 292, 14, 96], [60, 400], [846, 340], "Gốc Đa")
    ok = inside & (r > .72) & (r < .95) & (m.X < 560) & (nest > 60); m.scatter(["nhu1", "nhu2", "nhu1"], 20, 44, ok); m.scatter(["tinh", "tinh", "da1"], 11, 52, ok); [m.prop("tinh", x, y) for x, y in ((590, 268), (720, 306))]; m.done([830, 340])
def duong():
    m = Map("duong", "Quán Bên Đường", 960, 600, 131); m.ground(("#5a8a4a", "#689a50", "#78a858", "#8cb864")); P1 = [(480, 600), (480, 320), (480, 0)]; P2 = [(0, 330), (300, 320), (480, 320), (700, 330), (960, 330)]
    m.tufts(1500, "#4a7a3c", "#a8d070"); m.path(P1, 13); m.path(P2, 13); pl = np.hypot((m.X - 480) / 1.7, m.Y - 320) + m.e; m.paint(pl < 84, ("#a8835a", "#bc966a", "#ccaa7a"))
    m.spots = {"hanh": [470, 268], "k1": [296, 330], "k2": [664, 292], "k3": [392, 396], "tui": [530, 292], "phuc": [512, 140], "ngua": [592, 160], "ruong1": [120, 120], "ruong2": [850, 500]}
    m.packs = [{"pos": [180, 440], "min": 23, "waves": [["bua", "bua"], ["bua", "vlac", "bua"]]}, {"pos": [770, 170], "min": 23, "waves": [["vlac", "vlac"], ["vlac", "bua", "bua"]]}]
    m.exit("rung", [435, 586, 90, 14], [560, 60], [480, 545], "Rừng Tre"); m.exit("songto", [946, 285, 14, 90], [60, 340], [910, 330], "Sông Tô"); m.exit("dongco", [0, 285, 14, 90], [830, 360], [50, 330], "Núi Trống"); m.exit("coso", [435, 0, 90, 14], [520, 420], [480, 56], "Làng Cổ Sở")
    m.solid[:8, :430] = m.solid[:8, 530:] = m.solid[-8:, :430] = m.solid[-8:, 530:] = True; m.solid[:280, :8] = m.solid[380:, :8] = m.solid[:280, -8:] = m.solid[380:, -8:] = True
    m.prop("quannuoc", 580, 236); m.prop("cay1", 370, 236); m.prop("dan", 250, 230); m.prop("rom", 740, 440); m.prop("nha1", 230, 520); m.prop("nha2", 760, 80)
    ok = (np.minimum(m.line(P1), m.line(P2)) > 34) & (pl > 104)
    for x, y, r in ((120, 120, 34), (850, 500, 34), (180, 440, 60), (770, 170, 60), (230, 500, 66), (760, 60, 66), (740, 430, 40), (250, 220, 36)): ok &= np.hypot(m.X - x, m.Y - y) > r
    m.flowers(80, ok); m.scatter(["cay2", "tre1", "cay1", "tre2"], 60, 42, ok & ((m.Y < 300) | (m.Y > 410)) & ~((m.Y > 240) & (m.Y < 420) & (m.X > 330) & (m.X < 640))); m.scatter(["bui", "da1", "bui"], 34, 32, ok); m.done([480, 545])
def songto():
    m = Map("songto", "Sông Tô", 1080, 700, 141); m.ground(("#4a7a58", "#56885e", "#629664", "#72a46a")); P1 = [(0, 340), (180, 340), (300, 350)]; P2 = [(300, 420), (220, 520), (260, 610), (480, 620)]; P3 = [(700, 270), (780, 180), (800, 110)]
    mid = 350 + 24 * np.sin(m.X / 170); riv = np.abs(m.Y - mid) + m.e; sh = np.hypot((m.X - 540) / 1.8, m.Y - 352) + m.e * .4; lk = np.minimum(np.minimum(m.line(P1), m.line(P2)), m.line(P3)) + m.e * .3
    m.tufts(1500, "#3c6a4c", "#8fcf82", riv > 170); m.path(P2, 9); m.path(P3, 9); dry = (sh < 156) | (lk < 32); m.water((riv < 150) & ~dry); m.paint((riv < 158) & dry, ("#8ab0a8", "#9cbeae", "#b4ccb2", "#cdd6b4")); m.paint(sh < 112, ("#c8b888", "#d6c698", "#e0d2a8"))
    for _ in range(260):                                             # gon nuoc nong tren bai can
        x, y = m.rnd.randrange(8, m.w - 12), m.rnd.randrange(200, 500)
        if dry[y, x] and dry[y, x + 8] and sh[y, x] > 112: m.a[y, x:x + m.rnd.randint(4, 8)] = C("#e8f8f4")[:3]
    m.spots = {"tolich": [440, 330], "lado": [660, 330], "giua": [540, 352], "nuong": [470, 588], "g1": [300, 540], "g2": [560, 632], "mye": [800, 104], "dan": [760, 134], "ruong1": [90, 90], "ruong2": [980, 620]}
    m.packs = [{"pos": [980, 110], "min": 25, "waves": [["vlac", "vlac", "vlac"], ["vlac", "bua", "vlac", "bua"]]}, {"pos": [800, 620], "min": 25, "waves": [["bua", "bua"], ["vlac", "vlac", "bua", "bua"]]}]
    m.exit("duong", [0, 295, 14, 90], [905, 330], [50, 340], "Quán Bên Đường"); m.solid[:8] = m.solid[-8:] = True; m.solid[:290, :8] = m.solid[390:, :8] = m.solid[:, -8:] = True
    m.prop("dan", 760, 124); ok = (riv > 176) & (lk > 34) & ~((m.X > 250) & (m.X < 690) & (m.Y > 545)) & ~((m.X > 670) & (m.X < 930) & (m.Y < 180))
    for x, y, r in ((90, 90, 34), (980, 620, 34), (980, 110, 60), (800, 620, 60)): ok &= np.hypot(m.X - x, m.Y - y) > r
    m.flowers(50, ok); m.scatter(["cay2", "tre1", "tre2", "cay1"], 62, 42, ok); m.scatter(["bui", "da1", "bui"], 26, 32, ok); m.done([60, 340])
def dongco():
    m = Map("dongco", "Núi Trống", 900, 660, 151); r = np.hypot((m.X - 400) / 345, (m.Y - 320) / 250) + m.e / 280; inside = (r < 1) | ((np.abs(m.Y - 360 + m.e) < 46) & (m.X > 560)); m.a = tones(m.n * .7 + m.f * .3, ("#8a9ab8", "#a4b2ca", "#c0cbdc", "#dde4ee"), (.38, .52, .68))
    land = Map("x", "", 900, 660, 152); land.ground(("#7a8a5a", "#889862", "#98a86a", "#aab878")); m.cliff(inside, 34, ("#5a4a44", "#74605a", "#8e7a70")); m.a[inside] = land.a[inside]; m.solid |= ~inside
    P = [(900, 360), (640, 360), (420, 330)]; m.path(P, 11); e = np.hypot((m.X - 420) / 1.45, m.Y - 320) + m.e * .5; m.paint((e < 92) & inside, ("#9a8e78", "#aa9e86", "#bab096")); m.a[(np.abs(e - 76) < 1.6)] = C("#7a6e5a")[:3]; m.a[(np.abs(e - 52) < 1.2)] = C("#7a6e5a")[:3]
    m.spots = {"thandc": [476, 300], "mat": [420, 330], "ruong1": [150, 250], "ruong2": [560, 510]}
    m.packs = [{"pos": [690, 365], "min": 25, "waves": [["loan", "loan"], ["loan", "bua", "loan"]]}, {"pos": [260, 460], "min": 25, "waves": [["loan", "loan", "loan"], ["loan", "bua", "bua", "loan"]]}]
    m.exit("duong", [886, 315, 14, 90], [55, 330], [840, 360], "Quán Bên Đường"); m.prop("trongda", 420, 318); [m.prop("co", x, y) for x, y in ((300, 250), (540, 250))]
    ok = inside & (r < .94) & (e > 112) & (m.line(P) > 32) & (np.hypot(m.X - 150, m.Y - 250) > 34) & (np.hypot(m.X - 560, m.Y - 510) > 34) & (np.hypot(m.X - 260, m.Y - 460) > 52); m.tufts(900, "#5a6a40", "#c0cc88", ok); m.flowers(30, ok); m.scatter(["cay1", "da2", "nhu2", "tre3"], 26, 52, ok & ~((m.Y > 340) & (m.Y < 450) & (m.X > 520))); m.scatter(["da1", "bui", "da3"], 24, 38, ok); m.done([830, 360])
def coso():
    m = Map("coso", "Làng Cổ Sở", 3000, 480, 161); m.ground(("#6a8a48", "#789850", "#88a65a", "#9ab466")); P = [(2950, 250), (2500, 232), (2050, 280), (1600, 236), (1150, 274), (750, 240), (450, 262), (0, 262)]; Q = [(520, 255), (520, 480)]; d = m.line(P) + m.e * .5
    m.tufts(3300, "#56763a", "#b8d880"); m.path(P, 20); m.path(Q, 12); vil = m.X < 430
    for y in range(330, 460, 15): m.paint((m.Y > y) & (m.Y < y + 9) & (m.X > 620) & (m.X < 2820) & (d > 84), ("#a89848", "#b8a850", "#c8b85c"))
    m.solid |= (d > 74) & ~vil & ~((np.abs(m.X - 520) < 40) & (m.Y > 250)); m.solid[:8] = True; m.solid[-8:, :475] = m.solid[-8:, 565:] = True; m.solid[:215, :8] = m.solid[310:, :8] = m.solid[:, -8:] = True
    m.spots = {"di": [2880, 250], "dich": [240, 262], "gia4": [150, 300], "ruong1": [330, 100], "ruong2": [90, 420]}
    m.packs = [{"pos": [1000, 264], "min": 27, "waves": [["loan", "loan", "bua"], ["loan", "vlac", "loan", "vlac"]]}]
    m.exit("duong", [475, 466, 90, 14], [480, 60], [520, 420], "Quán Bên Đường"); m.exit("muong", [0, 217, 14, 90], [940, 330], [60, 262], "Bản Mường"); m.prop("dinh", 190, 200); m.prop("nha1", 380, 180); m.prop("nha2", 330, 400); m.prop("gieng", 100, 340); m.prop("co", 100, 210); m.prop("co", 290, 210); m.prop("rom", 220, 420)
    big = np.full((m.h, m.w), 1e9, "float32")
    for n, x, y in m.props: big = np.minimum(big, np.hypot(m.X - x, m.Y - y + 20))
    ok = (d > 84) & (big > 62) & (np.abs(m.X - 520) > 48) & ~(vil & (m.Y > 215) & (m.Y < 340)) & (np.hypot(m.X - 330, m.Y - 100) > 34) & (np.hypot(m.X - 90, m.Y - 420) > 34)
    m.scatter(["cay1", "cay2", "tre1", "tre3"], 230, 36, ok & ((m.Y < 200) | (m.Y > 440) | (m.X > 2830))); m.scatter(["bui", "rom", "da1"], 76, 40, ok & (m.Y > 340)); m.done([520, 420])
def muong():
    m = Map("muong", "Bản Mường", 1000, 660, 171); m.ground(("#4c8450", "#589058", "#669e5e", "#78ae66")); P1 = [(1000, 330), (760, 330), (500, 340), (260, 320), (0, 330)]; P2 = [(500, 340), (470, 470), (330, 540)]
    ter = (m.Y > 440) & (np.abs(m.X - 770) + m.e * 2.4 + (m.Y - 440) * -.2 < 176); m.tufts(1500, "#3e7044", "#9cd684"); m.path(P1, 12); m.path(P2, 9)
    for k in range(5):                                               # ruong bac thang
        q = np.hypot((m.X - 780) / (1.9 - k * .1), m.Y - 680) + m.e * .3; b = (q > 60 + k * 30) & (q < 86 + k * 30) & ter & (m.Y < 648); m.paint(b, ("#8ab87a", "#9cc67c", "#b4d47c") if k % 2 else ("#6aa8b8", "#7ab8c4", "#94cad0")); e = (np.abs(q - 88 - k * 30) < 2) & ter; m.a[e] = C("#8a6a42")[:3]
    pl = np.hypot((m.X - 490) / 1.6, m.Y - 330) + m.e; m.paint(pl < 92, ("#a8835a", "#bc966a", "#ccaa7a")); rg = (np.abs(m.X - 230) < 168) & (np.abs(m.Y - 540) < 74); m.paint(rg, ("#7a5638", "#8a6442", "#9a7450"))
    for y in range(474, 612, 13): m.a[(np.abs(m.Y - y - m.e * .1) < 1) & rg] = C("#5a3e2a")[:3]
    m.spots = {"thuta": [440, 318], "lua": [500, 340], "ailac": [330, 440], "ra": [100, 500], "ruong1": [110, 110], "ruong2": [900, 160], "dv": [560, 420]}
    m.packs = [{"pos": [820, 330], "min": 27, "waves": [["bongr", "bongr"], ["bongr", "horung"]]}, {"pos": [200, 200], "min": 28, "waves": [["horung"], ["bongr", "marung", "bongr"]]}]
    m.exit("coso", [986, 285, 14, 90], [70, 262], [945, 330], "Làng Cổ Sở"); m.exit("sapden", [0, 285, 14, 90], [2530, 250], [55, 330], "Rừng Sáp Đen")
    m.solid[:8] = m.solid[-8:] = True; m.solid[:280, :8] = m.solid[380:, :8] = m.solid[:280, -8:] = m.solid[380:, -8:] = True
    m.prop("nhasan", 380, 210); m.prop("nhasan", 640, 220); m.prop("nhasan", 510, 176); m.prop("beplua", 500, 352); m.prop("gieng", 690, 300)
    ok = (np.minimum(m.line(P1), m.line(P2)) > 32) & (pl > 112) & ~ter & ~((np.abs(m.X - 230) < 190) & (np.abs(m.Y - 540) < 104)) & ~((m.X > 310) & (m.X < 730) & (m.Y < 250))
    for x, y, r in ((110, 110, 34), (900, 160, 34), (820, 330, 60), (200, 200, 60)): ok &= np.hypot(m.X - x, m.Y - y) > r
    m.flowers(70, ok); m.scatter(["cay1", "tre1", "cay2", "tre3", "nhu1"], 58, 44, ok); m.scatter(["bui", "da1", "bui"], 30, 34, ok); m.done([945, 330])
def sapden():
    m = Map("sapden", "Rừng Sáp Đen", 2600, 480, 181); m.ground(("#2c2838", "#363144", "#403a50", "#4c465e")); P = [(2600, 250), (2200, 236), (1800, 268), (1400, 232), (1000, 266), (600, 238), (230, 250)]; Q = [(2440, 245), (2440, 480)]; d = m.line(P) + m.e * .5
    m.tufts(2200, "#24202e", "#6a6480"); m.paint(d < 66, ("#3a3448", "#443e54", "#4e4860")); sun = np.hypot((m.X - 170) / 1.3, m.Y - 220) + m.e; m.paint(sun < 176, ("#b88a4a", "#cc9e58", "#dcb068")); m.paint(sun < 120, ("#d8a850", "#e6bc62", "#f0cc78")); m.path(Q, 11, ("#5a4c4a", "#685852", "#76665c"), "#2a2430")
    for _ in range(420):                                             # vet sap bong
        x, y = m.rnd.randrange(330, m.w - 20), m.rnd.randrange(150, 350)
        if d[y, x] < 62: m.a[y, x:x + m.rnd.randint(4, 11)] = C(m.rnd.choice(("#6e6888", "#5c5674", "#7e78a0")))[:3]
    m.solid |= (d > 78) & (sun > 168) & ~((np.abs(m.X - 2440) < 40) & (m.Y > 240)) & (m.X < 2360) & ~((np.abs(m.X - 1190) < 44) & (m.Y > 230) & (m.Y < 400)); m.solid[:8] = True; m.solid[-8:, :2395] = m.solid[-8:, 2485:] = True; m.solid[:, :8] = True; m.solid[:205, -8:] = m.solid[295:, -8:] = True
    m.goc = [[x, int(np.interp(x, [230, 600, 1000, 1400, 1800, 2200, 2600], [250, 238, 266, 232, 268, 236, 250]) + k)] for x, k in zip(range(420, 2260, 122), (0, 34, -30, 10, -36, 30, 0, -34, 26, -10, 36, -28, 14, -36, 24, 0))]
    m.spots = {"damsan": [262, 262], "het": [2330, 236], "ruong1": [1190, 376], "ruong2": [70, 120]}
    m.packs = [{"pos": [2020, 250], "min": 28, "waves": [["bongr", "marung"], ["bongr", "bongr", "marung"]]}, {"pos": [1480, 238], "min": 28, "waves": [["horung", "horung"], ["marung", "horung"]]}, {"pos": [820, 252], "min": 28, "waves": [["bongr", "bongr", "bongr"], ["horung", "marung", "bongr"]]}]
    m.exit("muong", [2586, 205, 14, 90], [60, 330], [2535, 250], "Bản Mường"); m.exit("aobaom", [2395, 466, 90, 14], [540, 60], [2440, 420], "Ao Bà Om"); m.prop("nhatroi", 170, 214)
    big = np.full((m.h, m.w), 1e9, "float32")
    ok = (d > 90) & (sun > 186) & (np.abs(m.X - 2440) > 52) & ~((np.abs(m.X - 1190) < 62) & (m.Y > 230) & (m.Y < 420)); m.scatter(["caysap1", "caysap2"], 230, 34, ok); m.scatter(["da1", "bui2"], 20, 50, ok); m.done([2535, 250])
def aobaom():
    m = Map("aobaom", "Ao Bà Om", 1080, 700, 191); m.ground(("#5a8a4a", "#6a9a50", "#7caa58", "#92bc64")); P1 = [(540, 0), (540, 130), (300, 190), (250, 360), (300, 540), (540, 590), (540, 700)]; P2 = [(540, 130), (780, 180), (800, 360)]
    m.tufts(1500, "#4a7a3c", "#b8dc78"); m.path(P1, 11, ("#c0a070", "#ceb080", "#dcc090"), "#94703f"); m.path(P2, 11, ("#c0a070", "#ceb080", "#dcc090"), "#94703f"); pond = (np.abs(m.X - 520 + m.e) < 178) & (np.abs(m.Y - 360 + m.e) < 118); str_ = (np.abs(m.X - 900 + m.e * .8 - 14 * np.sin(m.Y / 50)) < 86); m.water(pond); lil = m.solid.copy(); m.water(str_); m.solid = lil      # suoi ca sau: can, loi duoc
    for _ in range(46):
        x, y = m.rnd.randrange(370, 660), m.rnd.randrange(262, 460); q = np.hypot((m.X - x) / 1.5, m.Y - y)
        if pond[y, x]: m.a[(q < 6) & pond] = C("#5aa05a")[:3]; m.a[(q < 4) & pond] = C("#7cbc6a")[:3]; (m.rnd.random() < .35) and m.a.__setitem__(np.hypot(m.X - x, m.Y - y + 2) < 2.4, C("#f0a8c8")[:3])
    m.spots = {"om": [236, 326], "ao": [250, 380], "tho": [790, 400], "saua": [800, 470], "saub": [1010, 470], "ruong1": [110, 110], "ruong2": [1030, 560]}
    m.packs = [{"pos": [120, 560], "min": 29, "waves": [["marung", "marung"], ["horung", "marung", "bongr"]]}, {"pos": [700, 110], "min": 29, "waves": [["horung", "bongr"], ["horung", "horung", "bongr"]]}]
    m.exit("sapden", [495, 0, 90, 14], [2440, 415], [540, 56], "Rừng Sáp Đen"); m.exit("chudong", [495, 686, 90, 14], [560, 60], [540, 640], "Đồi Chu Đồng"); m.solid[:8, :490] = m.solid[:8, 590:] = m.solid[-8:, :490] = m.solid[-8:, 590:] = True; m.solid[:, :8] = m.solid[:, -8:] = True
    m.den = [[160, 370], [300, 340], [190, 470]]; [m.prop("caydau", x, y) for x, y in m.den]; m.prop("nha2", 420, 600 + 60)
    ok = (np.minimum(m.line(P1), m.line(P2)) > 32) & (np.abs(m.X - 520) > 214 + 0 * m.X) | ((m.Y < 200) | (m.Y > 520)) & (np.minimum(m.line(P1), m.line(P2)) > 32); ok &= (np.abs(m.X - 900) > 124) & ~((m.X < 370) & (m.Y > 215) & (m.Y < 500)) & ~((m.X > 740) & (m.Y > 330) & (m.Y < 560)) & ~((m.X > 340) & (m.X < 500) & (m.Y > 540))
    for x, y, r in ((110, 110, 34), (120, 560, 56), (700, 110, 60)): ok &= np.hypot(m.X - x, m.Y - y) > r
    m.flowers(80, ok); m.scatter(["caydau", "dua", "cay1", "caydau"], 44, 52, ok); m.scatter(["bui", "da1", "bui"], 24, 36, ok); m.done([540, 56])
def chudong():
    m = Map("chudong", "Đồi Chu Đồng", 1080, 720, 201); m.ground(("#7a7a48", "#8a8a50", "#9c9a58", "#b0ac66")); P1 = [(560, 0), (560, 120), (330, 200), (320, 400), (480, 560), (540, 600)]; P2 = [(320, 400), (170, 480)]
    m.tufts(1500, "#66683c", "#d8d07c"); m.path(P1, 11); m.path(P2, 9); ha = np.hypot((m.X - 640) / 1.5, m.Y - 350) + m.e; m.paint(ha < 158, ("#9a6a44", "#a87850", "#b8885c")); m.paint(ha < 70, ("#a87a3a", "#ba8c48", "#cc9e58"))
    for k in range(14):                                              # re an duoi dat
        a = k * math.tau / 14; pts = [(640 + math.cos(a + math.sin(t * 3) * .12) * t * 230, 338 + math.sin(a + math.sin(t * 3) * .12) * t * 150) for t in (0, .3, .6, 1)]; m.a[m.line(pts) < 1.6] = C("#7a4a2a")[:3]
    m.spots = {"dit": [470, 330], "goccay": [640, 352], "dnoi": [190, 470], "chieng": [140, 520], "trai": [540, 616], "ruong1": [960, 120], "ruong2": [90, 220]}
    m.packs = [{"pos": [900, 560], "min": 30, "waves": [["horung", "marung"], ["horung", "horung", "marung"]]}, {"pos": [200, 130], "min": 30, "waves": [["marung", "marung", "bongr"], ["horung", "marung", "horung"]]}]
    m.exit("aobaom", [515, 0, 90, 14], [540, 635], [560, 56], "Ao Bà Om"); m.exit("congmay", [1066, 280, 14, 80], [70, 390], [1015, 330], "Lên Cổng Mây"); m.solid[:8, :510] = m.solid[:8, 610:] = m.solid[-8:] = True; m.solid[:, :8] = m.solid[:270, -8:] = m.solid[368:, -8:] = True
    m.prop("caychu", 640, 336); m.prop("nharong", 140, 440); m.prop("beplua", 540, 628); m.prop("chieng", 140, 516)
    ok = (np.minimum(m.line(P1), m.line(P2)) > 32) & (ha > 186) & ~((m.X > 760) & (np.abs(m.Y - 322) < 52)) & ~((m.X < 330) & (m.Y > 330) & (m.Y < 620)) & (np.hypot(m.X - 540, m.Y - 620) > 84)
    for x, y, r in ((960, 120, 34), (90, 220, 34), (900, 560, 60), (200, 130, 60)): ok &= np.hypot(m.X - x, m.Y - y) > r
    m.flowers(50, ok); m.scatter(["cay2", "kho1", "nhu2", "cay1", "tre3"], 50, 48, ok); m.scatter(["da1", "bui2", "da3"], 28, 36, ok); m.done([560, 56])
def congmay():
    m = Map("congmay", "Cổng Mây", 1000, 680, 211); e = m.e / 200
    def dao_(x, y, rx, ry): return np.hypot((m.X - x) / rx, (m.Y - y) / ry) + e < 1
    B = [[(0, 390), (220, 390)], [(560, 330), (690, 250)], [(560, 440), (780, 470)], [(780, 470), (1000, 450)]]; br = np.minimum.reduce([m.line(b) for b in B]) + m.e * .5 < 30
    isl = dao_(395, 390, 222, 158) | dao_(745, 180, 218, 124) | dao_(790, 470, 104, 64); inside = isl | br
    m.a = tones(m.n * .7 + m.f * .3, ("#7088c4", "#90a8da", "#b8cbee", "#e6eefb"), (.36, .5, .66)); m.cliff(inside, 26, ("#6a7090", "#848cae", "#a0a9c8"))
    gr = Map("x", "", 1000, 680, 212); gr.ground(("#7a9a78", "#8aaa80", "#9cba8a", "#b2cc98")); m.a[inside] = gr.a[inside]; cl = tones(m.f, ("#d4e0f4", "#e4ecfa", "#f4f8ff"), (.4, .7)); m.a[br & ~isl] = cl[br & ~isl]
    pl = np.hypot((m.X - 395) / 1.35, m.Y - 392) + m.e; m.paint(pl < 118, ("#9c9aa8", "#aeacba", "#c0beca")); th = np.arctan2(m.Y - 392, (m.X - 395) / 1.35); d = np.hypot((m.X - 395) / 1.35, m.Y - 392)
    for i, k in enumerate(("#e6ebf7", "#86d65a", "#5ab8ff", "#ff7a3a", "#e0b04a")): m.a[(d > 92) & (d < 98) & (((th + math.pi) * 5 / math.tau).astype(int) % 5 == i)] = C(k)[:3]
    m.a[(d > 99) & (d < 101)] = C("#6a6880")[:3]; m.solid |= ~inside; m.solid[:8] = m.solid[-8:] = True
    m.spots = {"nuoa": [322, 384], "lodan": [395, 382], "banco": [745, 172], "ruong1": [905, 150], "ruong2": [250, 480]}
    m.packs = [{"pos": [800, 474], "min": 32, "waves": [["thu5", "tphuong"], ["thu5", "thu5", "cungky"]]}, {"pos": [610, 300], "min": 33, "waves": [["cungky"], ["tphuong", "thu5", "thu5"]]}]
    m.exit("chudong", [0, 345, 14, 90], [1010, 330], [60, 390], "Đồi Chu Đồng"); m.exit("dongnang", [986, 405, 14, 90], [70, 250], [940, 452], "Đồng Đuổi Nắng"); m.prop("lodan", 395, 366)
    m.tufts(500, "#6a8a68", "#c8e0a8", isl & (pl > 124)); ok = isl & (pl > 130) & ~dao_(745, 180, 176, 92) & (np.minimum.reduce([m.line(b) for b in B]) > 44) & np.roll(isl, 30, 0) & np.roll(isl, -14, 0) & np.roll(isl, 16, 1) & np.roll(isl, -16, 1)
    m.flowers(24, ok); m.scatter(["may1", "may2", "da2", "tcau", "may1"], 20, 46, ok); m.done([70, 390])
def dongnang():
    m = Map("dongnang", "Đồng Đuổi Nắng", 2640, 480, 221); m.ground(("#b0904a", "#bf9e54", "#ceae60", "#dcc070")); P = [(0, 250), (500, 240), (1000, 262), (1500, 236), (2000, 258), (2640, 250)]; d = m.line(P) + m.e * .5
    m.tufts(2600, "#94783a", "#f0dc88"); m.paint(d < 82, ("#c49a58", "#d2aa66", "#e0ba76")); cracks(m, 90, 7, d < 118)
    dg = np.hypot((m.X - 2360) / 1.7, m.Y - 245) + m.e; gr = Map("x", "", 2640, 480, 222); gr.ground(("#6a9a50", "#7cac58", "#8cbc62", "#a0cc70")); m.a[(dg < 176)] = gr.a[dg < 176]; m.tufts(500, "#4a7a3c", "#f0b8c8", dg < 170)
    m.goc = [[640, 210], [1000, 296], [1350, 200], [1700, 292], [2010, 222]]                                # vung nuoc doc duong
    for x, y in m.goc: q = np.hypot((m.X - x) / 1.6, m.Y - y) + m.e * .4; m.paint(q < 25, ("#a88a50", "#8fae5a", "#a0bc62")); w0 = m.solid.copy(); m.water(q < 19, False); m.solid = w0
    m.spots = {"khoaphu": [250, 246], "het": [2230, 250], "gaycam": [2290, 206], "haunghe": [2470, 176], "ruong1": [1180, 116], "ruong2": [2570, 380]}
    m.packs = [{"pos": [820, 250], "min": 33, "waves": [["nang", "nang", "tphuong"], ["cungky", "nang", "tphuong"]]}, {"pos": [1520, 238], "min": 33, "waves": [["cungky", "cungky"], ["tphuong", "tphuong", "cungky"]]}]
    m.exit("congmay", [0, 205, 14, 90], [930, 452], [60, 250], "Cổng Mây"); m.exit("bienbac", [2626, 205, 14, 90], [70, 340], [2580, 250], "Bờ Biển Đông"); m.solid[:60] = True; m.solid[-10:] = True; m.solid[:205, :8] = m.solid[295:, :8] = m.solid[:205, -8:] = m.solid[295:, -8:] = True
    rim = tones(m.n * .5 + np.sin(m.X / 60) * .12 + .2, ("#8a5a3a", "#a8703f", "#c88a4a"), (.4, .6)); top = m.Y < 58 + 6 * np.sin(m.X / 45) + m.e * .3; m.a[top] = rim[top]; m.a[(m.Y > 56 + 6 * np.sin(m.X / 45) + m.e * .3) & top] = C("#5a3a2c")[:3]
    [m.prop("cdao", x, y) for x, y in ((2210, 150), (2290, 130), (2370, 142), (2220, 372), (2310, 392), (2400, 372), (2470, 398), (2555, 132), (2590, 190))]
    ok = (d > 112) & (dg > 190) & (np.abs(m.X - 1180) + np.abs(m.Y - 116) > 70) & (m.Y > 96); m.scatter(["kho1", "kho2", "da1", "bui2", "da3"], 90, 56, ok); m.done([60, 250])
def bienbac():
    m = Map("bienbac", "Bờ Biển Đông", 1040, 720, 231); m.ground(("#d2b87c", "#dec68c", "#e9d49e", "#f3e2b2")); sea = m.X > 700 + 16 * np.sin(m.Y / 70) + m.e * 1.4; gx = m.X < 250 + 30 * np.sin(m.Y / 90) + m.e * 2; gr = Map("x", "", 1040, 720, 232); gr.ground(("#5e9a5a", "#6eaa60", "#80ba68", "#94ca74")); m.a[gx] = gr.a[gx]; m.tufts(500, "#4a7a4a", "#b8e08a", gx)
    P = [(0, 340), (260, 340), (470, 350)]; Q = [(330, 345), (300, 540), (310, 720)]; m.path(P, 11); m.path(Q, 11); m.water(sea); dp = np.asarray(m.X - 700 - 16 * np.sin(m.Y / 70) - m.e * 1.4); m.a[(dp > -3) & (dp < 5)] = C("#eef8fa")[:3]; m.a[(dp > 22) & (dp < 25) & (m.f > .45)] = C("#bfe8f4")[:3]
    m.paint((dp > -30) & (dp < -3), ("#b89a68", "#c4a874", "#ceb480"))
    m.spots = {"tinhve": [560, 320], "bobien": [560, 350], "ruong1": [560, 80], "ruong2": [90, 610]}
    m.packs = [{"pos": [540, 580], "min": 34, "waves": [["songdu", "songdu"], ["songdu", "tom", "songdu"]]}, {"pos": [420, 150], "min": 34, "waves": [["songdu", "haiau", "haiau"], ["cungky", "songdu", "songdu"]]}]
    m.exit("dongnang", [0, 295, 14, 90], [2570, 250], [60, 340], "Đồng Đuổi Nắng"); m.exit("batchu", [265, 706, 90, 14], [560, 60], [310, 660], "Núi Bất Chu"); m.solid[:8] = True; m.solid[-8:, :260] = m.solid[-8:, 360:] = True; m.solid[:290, :8] = m.solid[390:, :8] = True
    ok = (np.minimum(m.line(P), m.line(Q)) > 34) & (dp < -60) & ~((m.X > 330) & (m.Y > 210) & (m.Y < 490))
    for x, y, r in ((560, 80, 34), (90, 610, 34), (540, 580, 64), (420, 150, 60)): ok &= np.hypot(m.X - x, m.Y - y) > r
    m.scatter(["dua", "tre2", "cay2", "nhu2"], 40, 50, ok & gx); m.scatter(["dua", "da1", "da2", "da3"], 26, 58, ok & ~gx); m.done([60, 340])
def batchu():
    m = Map("batchu", "Núi Bất Chu", 1240, 800, 241); m.ground(("#5a5e70", "#686c7e", "#787c8c", "#8a8e9c")); P = [(560, 0), (560, 150), (480, 260), (560, 420), (800, 440), (1050, 600)]; m.tufts(1300, "#4a5264", "#a8b4a0"); m.path(P, 12, ("#8a8270", "#9a927e", "#aaa28c"), "#5a5448")
    pd = np.hypot((m.X - 260) / 1.25, m.Y - 330) + m.e * .5; ks = m.solid.copy(); m.water(pd < 26); src = m.solid.copy(); m.solid = ks | src
    m.lach = [[[250, 356], [190, 400], [140, 440], [110, 520], [60, 790]], [[262, 358], [270, 420], [262, 474], [280, 560], [250, 790]], [[276, 356], [340, 396], [388, 436], [420, 520], [460, 790]]]
    for l in m.lach: q = m.line([tuple(p) for p in l]) + m.e * .35; m.paint(q < 13, ("#4a4440", "#4a4440", "#4a4440")); m.paint(q < 10, ("#6a5e50", "#76685a", "#807262"))
    m.spots = {"daivu": [316, 330], "congc": [780, 356], "hinhthien": [1050, 610], "ruong1": [1150, 120], "ruong2": [700, 720]}
    m.packs = [{"pos": [590, 610], "min": 35, "waves": [["cungky", "tphuong"], ["songdu", "songdu", "cungky"]]}, {"pos": [1110, 330], "min": 35, "waves": [["cungky", "cungky"], ["thu5", "thu5", "tphuong", "cungky"]]}]
    m.exit("bienbac", [515, 0, 90, 14], [310, 650], [560, 60], "Bờ Biển Đông"); m.exit("benngan", [1226, 555, 14, 90], [70, 400], [1180, 600], "Bến Sông Ngân"); m.solid[:8, :510] = m.solid[:8, 610:] = m.solid[-8:] = True; m.solid[:, :8] = m.solid[:555, -8:] = m.solid[645:, -8:] = True; m.prop("nuibc", 780, 262)
    ld = np.minimum.reduce([m.line([tuple(p) for p in l]) for l in m.lach]); ok = (m.line(P + [(1240, 600)]) > 34) & (ld > 34) & ~((np.abs(m.X - 780) < 262) & (m.Y > 180) & (m.Y < 500)) & ~((m.X < 510) & (m.Y > 240) & (m.Y < 560)) & ~((np.abs(m.X - 1050) < 130) & (np.abs(m.Y - 610) < 100)) & ~((np.abs(m.X - 780) < 170) & (m.Y < 280))
    for x, y, r in ((1150, 120, 34), (700, 720, 34), (590, 610, 60), (1110, 330, 60)): ok &= np.hypot(m.X - x, m.Y - y) > r
    m.scatter(["da1", "da2", "kho1", "da3", "nhu2"], 74, 48, ok); m.done([560, 60])
def dem_troi(m, k=.5):                                              # phu mau dem len nen
    m.a = (m.a * (1 - k) + np.array([38, 42, 96]) * k).astype("uint8")
def thoang(m, ok, duong, tan=84, them=()):                         # goc cay phai cach duoi duong, nguoi, ruong mot tan la
    b = np.zeros_like(ok)
    for p in duong: b |= m.line(p) < 16
    for _ in range(tan): b[1:] |= b[:-1].copy()
    for x, y in list(m.clear()) + list(them): b |= (np.abs(m.X - x) < 44) & (m.Y > y - 12) & (m.Y < y + tan + 6)
    return ok & ~b
def benngan():
    m = Map("benngan", "Bến Sông Ngân", 1040, 720, 251); m.ground(("#3c5a78", "#46688a", "#52789a", "#6490ac")); dem_troi(m, .34); m.tufts(1500, "#2f4468", "#9cc4dc"); P = [(0, 400), (250, 410), (430, 420), (520, 300)]; Q = [(430, 420), (700, 460), (1040, 400)]; e = ("#6a7aa0", "#7c8cb2", "#92a2c4")
    m.path(P, 11, e, "#46527c"); m.path(Q, 11, e, "#46527c"); song = m.Y < 208 + 6 * np.sin(m.X / 74) + m.e * .4; m.water(song, False); r = m.rnd      # song Ngan: nuoc tim tham, bui sao thanh dai
    v = m.n * .6 + m.f * .4; band = np.exp(-((m.Y - 110 - 26 * np.sin(m.X / 170)) / 52) ** 2); t = tones(v * .55 + band * .5, ("#1c1f4c", "#2b2f70", "#4a4a9c", "#7d74c8", "#b9aee8"), (.34, .5, .68, .84)); m.a[song] = t[song]
    dp = 208 + 6 * np.sin(m.X / 74) + m.e * .4 - m.Y; m.a[(dp > 0) & (dp < 4)] = C("#e0e4ff")[:3]; m.a[(dp > 8) & (dp < 10) & (m.f > .45)] = C("#a8b0f0")[:3]; m.a[(dp < 0) & (dp > -9)] = C("#8a94c0")[:3]
    for _ in range(420):
        x, y = r.randrange(3, 1036), r.randrange(3, 212)
        if not song[y + 2, x]: continue
        c = C(r.choice(("#ffffff", "#ffe9a8", "#bfe0ff", "#ffc8e8")))[:3]; m.a[y, x] = c
        if r.random() < .3: m.a[y, x - 1:x + 2] = c; m.a[y - 1:y + 2, x] = c
        if r.random() < .06: m.a[y, x - 3:x + 4] = c; m.a[y - 3:y + 4, x] = c
    m.spots = {"nguulang": [430, 400], "caudau": [520, 250], "ruong1": [930, 290], "ruong2": [110, 620]}
    m.packs = [{"pos": [830, 570], "min": 37, "waves": [["saoroi", "saoroi"], ["saoroi", "saoroi", "saoroi"]]}, {"pos": [250, 580], "min": 37, "waves": [["saoroi", "tphuong"], ["saoroi", "saoroi", "tphuong"]]}]
    m.exit("batchu", [0, 355, 14, 90], [1180, 600], [70, 400], "Núi Bất Chu"); m.exit("chanthanh", [1026, 355, 14, 90], [70, 270], [980, 400], "Chân Trường Thành"); m.solid[-8:] = True; m.solid[:355, :8] = m.solid[445:, :8] = m.solid[:355, -8:] = m.solid[445:, -8:] = True
    ok = (np.minimum(m.line(P), m.line(Q)) > 34) & ~((np.abs(m.X - 520) < 262) & (np.abs(m.Y - 360) < 152)) & (m.Y > 262)
    for x, y, q in ((930, 290, 34), (110, 620, 34), (830, 570, 60), (250, 580, 60)): ok &= np.hypot(m.X - x, m.Y - y) > q
    ok = thoang(m, ok, (P, Q)); m.flowers(40, ok); m.scatter(["lieudem", "nhu2", "lieudem", "da2", "da1"], 40, 52, ok); m.done([70, 400])
def chanthanh():
    m = Map("chanthanh", "Chân Trường Thành", 1600, 560, 261); m.ground(("#a08a5c", "#ae986a", "#bca67a", "#cab68c")); P = [(0, 270), (400, 262), (800, 276), (1200, 262), (1600, 270)]; m.tufts(1700, "#7a6c48", "#d8cc98"); m.path(P, 26, ("#b89a68", "#c6a876", "#d4b886"), "#947848"); cracks(m, 34, 3, (m.Y > 312) & (m.X > 60) & (m.X < 1540))
    r = m.rnd; tr = tones(m.n * .6 + m.f * .4, ("#5a6a58", "#6a7a62", "#7c8c70"), (.4, .6)); m.a[m.Y < 34] = tr[m.Y < 34]      # tuong thanh: loi di tren mat thanh, lo chau mai, than gach
    m.a[18:26] = C("#6a5e50")[:3]; m.a[26:52] = tones(m.f, ("#a8987c", "#b6a689"), (.5,))[26:52]; body = tones(m.f * .6 + m.n * .4, ("#8a7a66", "#96866f", "#a4937b"), (.4, .6)); m.a[62:146] = body[62:146]; m.a[52:62] = C("#c4b494")[:3]
    for x in range(0, 1600, 22): m.a[44:58, x:x + 13] = C("#b4a486")[:3]; m.a[44:46, x:x + 13] = C("#dccfae")[:3]; m.a[44:58, x + 12] = C("#7a6c58")[:3]; m.a[44:53, x + 13:x + 22] = C("#4e4438")[:3]
    for i, y in enumerate(range(62, 146, 9)):
        m.a[y] = C("#6e604e")[:3]
        for x in range((i % 2) * 11, 1600, 22): m.a[y:y + 9, x] = C("#6e604e")[:3]
    m.a[138:146] = (m.a[138:146] * .72).astype("uint8"); m.a[146:153] = C("#5e5242")[:3]; m.solid[:152] = True
    for x in (250, 600, 930, 1270, 1540):                            # choi canh nho ra khoi mat thanh
        m.a[26:150, x - 34:x + 35] = np.clip(m.a[26:150, x - 34:x + 35].astype(int) + 16, 0, 255); m.a[26:150, x - 35:x - 33] = C("#5e5242")[:3]; m.a[26:150, x + 33:x + 36] = C("#54483a")[:3]; m.a[84:112, x - 7:x + 8] = C("#2f2834")[:3]; m.a[82:84, x - 9:x + 10] = C("#d0c0a0")[:3]
        for k in range(5): m.a[14:28, x - 34 + k * 15:x - 25 + k * 15] = C("#b4a486")[:3]
    m.doan = [[420, 190], [760, 190], [1100, 190], [1430, 190]]
    for x, y in m.doan:                                              # doan tuong nut: cho nang dung khoc
        for k in range(5):
            u, v = x + r.randint(-26, 26), 64
            while v < 146: m.a[v:v + 3, u:u + 2] = C("#2f2834")[:3]; v += 3; u += r.choice((-2, -1, 0, 1, 2))
        q = np.hypot((m.X - x) / 1.6, m.Y - 166); m.paint((q < 17) & (m.Y > 152), ("#8a7c68", "#9c8e78", "#b0a28a"))
    m.spots = {"manhkh": [170, 320], "moclan": [900, 430], "ruong1": [620, 480], "ruong2": [1510, 460]}
    m.packs = [{"pos": [360, 440], "min": 38, "waves": [["caithanh", "caithanh"], ["caithanh", "caithanh", "saoroi"]]}, {"pos": [1240, 440], "min": 38, "waves": [["caithanh", "cungky"], ["caithanh", "caithanh", "cungky"]]}]
    m.exit("benngan", [0, 225, 14, 90], [980, 400], [70, 270], "Bến Sông Ngân"); m.exit("bentrang", [1586, 225, 14, 90], [70, 380], [1530, 270], "Bến Đò Trăng"); m.solid[-8:] = True; m.solid[:225, :8] = m.solid[315:, :8] = m.solid[:225, -8:] = m.solid[315:, -8:] = True
    san = np.hypot((m.X - 900) / 1.5, m.Y - 430) + m.e; m.paint((san < 74) & (m.Y > 330), ("#a88e60", "#b89c6c", "#c8ac7c")); m.a[(san > 72) & (san < 75) & (m.Y > 330)] = C("#7a6844")[:3]
    m.prop("tuongdo", 560, 400); m.prop("tuongdo", 1400, 520); m.prop("bialang", 60, 400)
    ok = (m.Y > 372) & ~((np.abs(m.X - 900) < 262)); ok &= np.abs(m.X - 170) + np.abs(m.Y - 320) > 90
    for x, y, q in ((620, 480, 34), (1510, 460, 34), (360, 440, 64), (1240, 440, 64), (560, 400, 60), (1400, 520, 60)): ok &= np.hypot(m.X - x, m.Y - y) > q
    ok = thoang(m, ok, (), 44); m.scatter(["kho1", "da1", "kho2", "bui2", "da3", "nhu2"], 46, 46, ok); m.done([70, 270])
def bentrang():
    m = Map("bentrang", "Bến Đò Trăng", 1040, 720, 271); m.ground(("#3f6a5e", "#4a7a68", "#588a72", "#6a9c80")); dem_troi(m, .32); m.tufts(1700, "#2f5058", "#a4ccb4"); P = [(0, 380), (180, 390), (480, 400), (760, 390), (1040, 380)]; Q = [(620, 396), (700, 470), (720, 560)]; e = ("#7a7a90", "#8c8ca0", "#a0a0b2")
    m.path(P, 11, e, "#4e5274"); m.path(Q, 11, e, "#4e5274"); bo = 572 + 5 * np.sin(m.X / 66) + m.e * .4; song = m.Y > bo; m.water(song, False); t = tones(m.n * .6 + m.f * .4, ("#1f2f5c", "#28407a", "#355694"), (.42, .64)); m.a[song] = t[song]; dp = m.Y - bo; m.a[(dp > 0) & (dp < 3)] = C("#b8d0f0")[:3]; m.a[(dp > 14) & (dp < 16) & (m.f > .5)] = C("#6a8cc8")[:3]; m.a[(dp < 0) & (dp > -8)] = C("#8a8c9c")[:3]
    tg = np.hypot((m.X - 430) / 1.3, m.Y - 650); m.a[(tg < 21) & song] = C("#fff4c8")[:3]; m.a[(tg >= 21) & (tg < 25) & song & (m.f > .42)] = C("#b8c0d8")[:3]; r = m.rnd      # trang day nuoc, vet sang vo
    for _ in range(90): x, y = 430 + int(r.gauss(0, 60)), r.randrange(600, 712); m.a[y, max(0, x):x + r.randint(4, 16)] = C(r.choice(("#fff4c8", "#c8d4ec")))[:3]
    d = np.hypot((m.X - 300) / 1.25, m.Y - 290) + m.e; m.paint(d < 132, ("#5a6c86", "#667a94", "#7488a2")); m.a[(d > 130) & (d < 133)] = C("#3f4c6c")[:3]
    m.day = [[180, 250], [240, 320], [300, 350], [360, 320], [420, 250]]; m.spots = {"banha": [300, 250], "truongchi": [720, 470], "ruong1": [900, 130], "ruong2": [90, 520]}
    m.packs = [{"pos": [620, 170], "min": 39, "waves": [["thuytoc", "thuytoc"], ["thuytoc", "songdu", "thuytoc"]]}, {"pos": [930, 240], "min": 39, "waves": [["thuytoc", "songdu"], ["thuytoc", "thuytoc", "saoroi"]]}]
    m.exit("chanthanh", [0, 335, 14, 90], [1530, 270], [70, 380], "Chân Trường Thành"); m.exit("tayho", [1026, 335, 14, 90], [70, 400], [980, 380], "Tây Hồ"); m.solid[:8] = m.solid[-8:] = True; m.solid[:335, :8] = m.solid[425:, :8] = m.solid[:335, -8:] = m.solid[425:, -8:] = True
    m.prop("dodo", 760, 604); m.prop("senho", 180, 640); m.prop("senho", 620, 690); m.prop("senho", 960, 630)
    ok = (np.minimum(m.line(P), m.line(Q)) > 34) & (m.Y < 540) & (np.hypot(m.X - 300, m.Y - 280) > 214) & ~((np.abs(m.X - 720) < 262) & (m.Y > 290))
    for x, y, q in ((900, 130, 34), (90, 520, 34), (620, 170, 62), (930, 240, 62)): ok &= np.hypot(m.X - x, m.Y - y) > q
    ok = thoang(m, ok, (P, Q), 78); m.flowers(24, ok); m.scatter(["tre1", "lieuho", "tre2", "bui2", "da2", "tre3"], 46, 46, ok); m.done([70, 380])
def tayho():
    m = Map("tayho", "Tây Hồ", 1280, 800, 281); m.ground(("#5a9a58", "#68a860", "#7ab86a", "#90c87a")); m.tufts(2100, "#457a46", "#c8ec98"); P = [(0, 400), (90, 400), (300, 262), (520, 220), (700, 330), (940, 400), (1180, 470), (1200, 660), (160, 660), (90, 520), (90, 400)]; m.path(P, 12, ("#c0a878", "#cfb888", "#dec898"), "#947c50")
    ho = np.hypot((m.X - 440) / 1.85, m.Y - 448) + m.e * 1.2; m.water(ho < 124)
    ns = np.hypot((m.X - 940) / 1.35, m.Y - 380) + m.e; m.paint(ns < 142, ("#b8a88c", "#c6b69a", "#d4c4a8")); m.a[(ns > 140) & (ns < 144)] = C("#8a7a60")[:3]
    m.co = [[140, 130], [330, 110], [500, 150]]; m.spots = {"bachxa": [300, 240], "thap": [940, 330], "chucanh": [160, 650], "thu_b": [1180, 650], "ruong1": [700, 110], "ruong2": [1210, 210]}
    m.packs = [{"pos": [640, 210], "min": 40, "waves": [["gianhan", "gianhan"], ["gianhan", "thuytoc", "gianhan"]]}, {"pos": [1130, 540], "min": 40, "waves": [["thuytoc", "gianhan"], ["gianhan", "gianhan", "thuytoc"]]}]
    m.exit("bentrang", [0, 355, 14, 90], [980, 380], [70, 400], "Bến Đò Trăng"); m.exit("chuadem", [595, 786, 90, 14], [70, 330], [640, 740], "Chùa Đêm"); m.solid[:8] = m.solid[-8:, :595] = m.solid[-8:, 685:] = True; m.solid[:355, :8] = m.solid[445:, :8] = m.solid[:, -8:] = True
    m.prop("caugay", 440, 480); m.prop("loiphong", 940, 262); [m.prop("senho", x, y) for x, y in ((280, 440), (340, 520), (570, 410), (610, 480), (500, 545))]
    m.prop("bialang", 1090, 260)
    ok = (m.line(P) > 36) & (ho > 150) & (ns > 158) & ~((m.X < 570) & (m.Y < 322)) & ~((m.Y > 604) & (m.Y < 716)) & ~((np.abs(m.X - 940) < 262) & (m.Y > 130) & (m.Y < 545))
    bo = (ho > 134) & (ho < 158) & (m.line(P) > 30) & (m.Y > 330) & (m.Y < 600)
    for x, y, q in ((700, 110, 34), (1210, 210, 34), (640, 210, 62), (1130, 540, 62)): ok &= np.hypot(m.X - x, m.Y - y) > q; bo &= np.hypot(m.X - x, m.Y - y) > q
    bo = thoang(m, bo & ~((np.abs(m.X - 940) < 280) & (m.Y < 630)) & ((m.Y < 420) | (m.X < 700)), (P,)); ok = thoang(m, ok & ~((np.abs(m.X - 940) < 280) & (m.Y > 130) & (m.Y < 604)), (P,)); m.flowers(70, ok); m.scatter(["lieuho"], 9, 74, bo); m.scatter(["lieuho", "cdao", "bui", "da2", "cdao", "nhu2"], 52, 50, ok & (ho > 176)); m.done([70, 400])
def _vien(m, *lo):                                                  # vien kin bon mep, chua cac loi (canh, tu, den)
    k = {c: np.ones(m.w if c in "tb" else m.h, bool) for c in "tblr"}
    for c, a, b in lo: k[c][a:b] = False
    m.solid[:8, k["t"]] = True; m.solid[-8:, k["b"]] = True; m.solid[k["l"], :8] = True; m.solid[k["r"], -8:] = True
def _xa(m, ok, ds):
    for x, y, q in ds: ok &= np.hypot(m.X - x, m.Y - y) > q
    return ok
def chuadem():
    m = Map("chuadem", "Chùa Đêm", 1280, 640, 291); m.ground(("#33504e", "#3c5c56", "#476a60", "#547a6c")); dem_troi(m, .34); m.tufts(1700, "#263e4a", "#7ea89a")
    P = [(0, 330), (150, 330), (300, 420), (470, 440), (610, 340), (770, 250), (930, 300), (1040, 420), (1160, 420)]; Q = [(1040, 420), (1130, 330), (1280, 320)]; e = ("#6a6a80", "#7a7a90", "#8c8ca0")
    m.path(P, 12, e, "#3c4060"); m.path(Q, 12, e, "#3c4060")
    m.lo = [list(p) for p in P[1:]]; m.tru = [[330, 392], [560, 418], [800, 214], [1000, 332]]
    m.spots = {"thien": [150, 300], "mocu": [250, 250], "molanh": [1160, 420], "ruong1": [540, 120], "ruong2": [880, 560]}
    m.packs = [{"pos": [420, 250], "min": 42, "waves": [["hondoi", "hondoi"], ["hondoi", "remo", "hondoi"]]}, {"pos": [700, 500], "min": 42, "waves": [["remo", "remo"], ["remo", "hondoi", "remo"]]}]
    m.exit("tayho", [0, 285, 14, 90], [640, 740], [70, 330], "Tây Hồ"); m.exit("truongthi", [1266, 275, 14, 90], [70, 340], [1210, 320], "Trường Thi Cũ"); _vien(m, ("l", 285, 375), ("r", 275, 365))
    [m.prop("trudat", x, y + 8) for x, y in m.tru]; m.prop("chuahoang", 280, 160); m.prop("caymo", 640, 215); m.prop("momoi", 1190, 392); [m.prop("bialang", x, y) for x, y in ((400, 130), (430, 160), (180, 480), (140, 520), (1040, 180), (1080, 210))]
    ok = _xa(m, (np.minimum(m.line(P), m.line(Q)) > 42) & ~((m.X < 380) & (m.Y < 300)), [(540, 120, 40), (880, 560, 40), (420, 250, 66), (700, 500, 66), (640, 200, 78), (1160, 400, 60)] + [(x, y, 40) for x, y in m.tru])
    ok = thoang(m, ok, (P, Q), 60, m.tru); m.scatter(["kho1d", "kho2d", "cay2d", "da2", "bingan1", "bingan2", "da1"], 62, 46, ok); m.done([70, 330])
def truongthi():
    m = Map("truongthi", "Trường Thi Cũ", 1160, 680, 301); m.ground(("#6a6a5a", "#787664", "#888470", "#98947e")); m.tufts(1900, "#4a5644", "#b0b48a"); P = [(0, 340), (200, 340), (430, 350), (700, 350), (930, 340), (1160, 340)]; Q = [(700, 350), (790, 450), (850, 540)]; m.path(P, 13, ("#8a8074", "#9a9082", "#aaa092"), "#5e564e"); m.path(Q, 9, ("#8a8074", "#9a9082", "#aaa092"), "#5e564e")
    san = np.maximum(np.abs(m.X - 430) / 1.75, np.abs(m.Y - 345)) + m.e * .5; m.paint(san < 112, ("#9a9284", "#a89f90", "#b6ad9c")); m.a[(san > 109) & (san < 113)] = C("#5e564e")[:3]; r = m.rnd
    for x in range(244, 620, 32): m.a[240:452, x:x + 1] = (m.a[240:452, x:x + 1] * .82).astype("uint8")
    for y in range(248, 450, 32): m.a[y, 240:622] = (m.a[y, 240:622] * .82).astype("uint8")
    co = np.hypot((m.X - 850) / 1.5, m.Y - 545) + m.e; m.paint(co < 92, ("#5a7a4a", "#688a52", "#7a9c5e")); m.tufts(900, "#3f5e38", "#b8d08a", co < 90)
    m.spots = {"chungquy": [430, 300], "thanhdanh": [850, 520], "ruong1": [1010, 120], "ruong2": [100, 560]}
    m.packs = [{"pos": [800, 200], "min": 43, "waves": [["quytrao", "quytrao"], ["quytrao", "hondoi", "quytrao"]]}, {"pos": [420, 570], "min": 43, "waves": [["quytrao", "gachoi"], ["gachoi", "gachoi", "quytrao"]]}]
    m.exit("chuadem", [0, 295, 14, 90], [1210, 320], [70, 340], "Chùa Đêm"); m.exit("nuilao", [1146, 295, 14, 90], [70, 400], [1090, 340], "Núi Lao"); _vien(m, ("l", 295, 385), ("r", 295, 385))
    [m.prop("leuthi", x, y) for y in (110, 176) for x in range(150, 720, 62)]; m.prop("congthi", 200, 330); [m.prop("bialang", x, y) for x, y in ((950, 220), (980, 240))]
    ok = _xa(m, (np.minimum(m.line(P), m.line(Q)) > 40) & (san > 126) & (co > 112) & ~((m.X < 750) & (m.Y < 215)) & ~((np.abs(m.X - 850) < 250) & (m.Y > 395)), [(1010, 120, 40), (100, 560, 40), (800, 200, 66), (420, 570, 66), (965, 230, 50)])
    ok = thoang(m, ok, (P, Q), 60); m.scatter(["kho1", "kho2", "nhu2", "da2", "bui2", "bui2", "da1"], 46, 46, ok); m.done([70, 340])
def nuilao():
    m = Map("nuilao", "Núi Lao", 1160, 760, 311); m.ground(("#5a7a5e", "#688a66", "#789a70", "#8aac7c")); m.tufts(2000, "#446450", "#b8d8a0"); P = [(0, 400), (150, 400), (330, 420), (520, 520), (760, 560), (980, 500), (1160, 470)]; Q = [(330, 420), (400, 330), (400, 200)]; c = ("#a8946c", "#b8a47a", "#c8b48a"); m.path(P, 12, c, "#7a6a48"); m.path(Q, 11, c, "#7a6a48")
    doc = np.maximum(np.abs(m.X - 400) / 2.0, np.abs(m.Y - 240)) + m.e * .5; m.paint(doc < 112, ("#8a8476", "#989284", "#a8a292")); m.a[(doc > 109) & (doc < 113)] = C("#66604e")[:3]      # suon da: khuc cui lan
    for y in range(150, 350, 26): x0 = 190 + (y * 7) % 23; m.a[y:y + 2, x0:612] = (m.a[y:y + 2, x0:612] * .84).astype("uint8")
    san = np.hypot((m.X - 760) / 1.7, m.Y - 560) + m.e; m.paint(san < 116, ("#b09a72", "#c0aa80", "#d0ba90"))
    m.cua = [[580, 520], [640, 640], [760, 490], [826, 650], [940, 520]]; m.spots = {"vuongthat": [330, 330], "duoinien": [760, 590], "ruong1": [900, 150], "ruong2": [120, 660]}
    m.packs = [{"pos": [760, 250], "min": 44, "waves": [["gachoi", "gachoi", "hondoi"], ["hondoi", "hondoi", "gachoi"]]}, {"pos": [300, 610], "min": 44, "waves": [["remo", "gachoi"], ["remo", "remo", "gachoi"]]}]
    m.exit("truongthi", [0, 355, 14, 90], [1090, 340], [70, 400], "Trường Thi Cũ"); m.exit("trangvuong", [1146, 425, 14, 90], [70, 420], [1090, 470], "Trang Họ Vương"); _vien(m, ("l", 355, 445), ("r", 425, 515))
    [m.prop("nhanui", x, y - 14) for x, y in m.cua]; m.prop("dongcui", 250, 338); m.prop("bepnui", 560, 162); m.prop("nha2", 1010, 260); m.prop("rao", 1050, 330)
    ok = _xa(m, (np.minimum(m.line(P), m.line(Q)) > 40) & (doc > 128) & ~((np.abs(m.X - 760) < 262) & (m.Y > 405)) & (m.Y > 40), [(900, 150, 40), (120, 660, 40), (760, 250, 66), (300, 610, 66), (1010, 250, 74)]) & ~((m.X > 170) & (m.X < 640) & (m.Y > 100) & (m.Y < 440))
    ok = thoang(m, ok, (P, Q), 78); m.flowers(50, ok); m.scatter(["cay1", "tre1", "cay2", "da2", "nhu1", "bui", "tre2"], 56, 48, ok); m.done([70, 400])
def trangvuong():
    m = Map("trangvuong", "Trang Họ Vương", 1200, 720, 321); m.ground(("#5e6a58", "#6c7862", "#7c886e", "#8e987c")); dem_troi(m, .14); m.tufts(1500, "#465442", "#b8bc94"); P = [(0, 420), (180, 420), (330, 430), (560, 440), (820, 400), (1080, 410), (1200, 410)]; m.path(P, 13, ("#8e8878", "#9e9888", "#aea898"), "#625c50")
    san = np.maximum(np.abs(m.X - 820) / 1.95, np.abs(m.Y - 390)) + m.e * .4; m.paint(san < 128, ("#a49a8e", "#b2a89a", "#c0b6a8")); m.a[(san > 125) & (san < 129)] = C("#6a5e58")[:3]
    for i, y in enumerate(range(262, 520, 24)):
        m.a[y, 572:1068] = (m.a[y, 572:1068] * .86).astype("uint8")
        for x in range(576 + (i % 2) * 20, 1068, 40): m.a[y:y + 24, x] = (m.a[y:y + 24, x] * .86).astype("uint8")
    ho = np.hypot((m.X - 330) / 1.7, m.Y - 590) + m.e; m.water(ho < 66)
    m.guong = [[650, 352], [990, 320], [660, 484], [876, 490]]; m.spots = {"vuongsinh": [330, 390], "hoabi": [820, 340], "ruong1": [1110, 120], "ruong2": [560, 640]}
    m.packs = [{"pos": [330, 200], "min": 45, "waves": [["damuc", "damuc"], ["damuc", "quytrao", "damuc"]]}, {"pos": [1000, 630], "min": 45, "waves": [["damuc", "hondoi", "damuc"], ["damuc", "damuc", "damuc"]]}]
    m.exit("nuilao", [0, 375, 14, 90], [1090, 470], [70, 420], "Núi Lao"); m.exit("benden", [1186, 365, 14, 90], [70, 480], [1130, 410], "Bến Đèn"); _vien(m, ("l", 375, 465), ("r", 365, 455))
    [m.prop("guongup", x, y + 8) for x, y in m.guong]; m.prop("nhavuong", 820, 262); m.prop("nhavuong", 150, 330); [m.prop("binhphong", x, y) for x, y in ((640, 254), (1000, 254))]; [m.prop("senho", x, y) for x, y in ((290, 590), (360, 612))]
    ok = _xa(m, (m.line(P) > 40) & (san > 144) & (ho > 84) & ~((np.abs(m.X - 820) < 270) & (m.Y > 230) & (m.Y < 560)), [(1110, 120, 40), (560, 640, 40), (330, 200, 66), (1000, 630, 66), (150, 310, 86), (330, 390, 60), (820, 250, 90)])
    ok = thoang(m, ok, (P,), 76); m.scatter(["cdao", "lieuho", "bingan1", "bingan2", "da2", "nhu2", "cdao"], 50, 48, ok); m.done([70, 420])
for f in (nui, rung, dong, troi, lang, dam, dao, loa, doi, xom, goc, hang, duong, songto, dongco, coso, muong, sapden, aobaom, chudong, congmay, dongnang, bienbac, batchu, benngan, chanthanh, bentrang, tayho, chuadem, truongthi, nuilao, trangvuong): f()
ve_ch9.ban_do(globals()); ve_bht.ban_do(globals())
NODES = {"nui": (60, 93), "rung": (140, 93), "dong": (205, 120), "troi": (240, 93), "lang": (300, 120), "dam": (395, 147), "dao": (320, 174), "loa": (395, 120), "doi": (215, 147), "xom": (225, 174), "goc": (145, 174), "hang": (56, 174), "duong": (155, 66), "songto": (222, 39), "dongco": (118, 39), "coso": (212, 12), "muong": (132, 12), "sapden": (47, 12), "aobaom": (40, 39), "chudong": (48, 66), "congmay": (290, 12), "dongnang": (384, 12), "bienbac": (384, 39), "batchu": (292, 39), "benngan": (264, 66), "chanthanh": (377, 66), "bentrang": (390, 93), "tayho": (315, 93), "chuadem": (140, 120), "truongthi": (56, 120), "nuilao": (56, 147), "trangvuong": (140, 147)}      # trung voi NODES trong main.gd
NOI = [z.split("-") for z in "nui-rung rung-dong dong-troi dong-lang lang-dam dam-dao dam-loa dong-doi doi-xom xom-goc goc-hang rung-duong duong-songto duong-dongco duong-coso coso-muong muong-sapden sapden-aobaom aobaom-chudong congmay-dongnang dongnang-bienbac bienbac-batchu batchu-benngan benngan-chanthanh chanthanh-bentrang bentrang-tayho chuadem-truongthi truongthi-nuilao nuilao-trangvuong".split()]
def world():
    w, h = 440, 190; X = np.mgrid[0:h, 0:w][1]; n = noise(w, h, 20, 3) * .6 + noise(w, h, 5, 4) * .4; a = tones(n, ("#d9bf86", "#e2ca94", "#ead5a4"), (.4, .62)); im = Image.fromarray(a).convert("RGBA"); g = ImageDraw.Draw(im); ink = C("#8a6438")
    r = random.Random(4)
    for x, y in [(30, 60), (52, 44), (78, 56), (104, 40), (60, 78)]: g.polygon([(x - 18, y + 16), (x, y - 16), (x + 18, y + 16)], fill=C("#b99a68"), outline=ink); g.polygon([(x - 6, y - 5), (x, y - 16), (x + 6, y - 5)], fill=C("#f4ead0"))
    for _ in range(22): x, y = r.randint(110, 190), r.randint(80, 135); g.line([(x, y), (x + 2, y - 11)], fill=C("#7a9a52")); g.line([(x + 2, y - 11), (x + 7, y - 8)], fill=C("#7a9a52"))
    g.line([(0, 176), (120, 170), (260, 182), (440, 166)], fill=C("#6fa8c0"), width=7)
    for x, y in ((300, 30), (322, 24), (344, 32), (280, 36)): el(g, x - 16, y - 8, x + 16, y + 8, C("#f6f0dc"))
    for x, y in ((214, 86), (268, 84), (240, 78), (262, 106)): el(g, x - 15, y - 7, x + 15, y + 7, C("#f6f0dc"))
    for p, q in [((315, 95), (315, 107)), ((315, 107), (140, 107)), ((140, 107), (140, 120))]:      # duong dem tu Tay Ho lac vao Nui Yeu Ma
        n = max(2, int(math.hypot(q[0] - p[0], q[1] - p[1]) / 5)); [g.line([(p[0] + (q[0] - p[0]) * i / n, p[1] + (q[1] - p[1]) * i / n), (p[0] + (q[0] - p[0]) * (i + 1) / n, p[1] + (q[1] - p[1]) * (i + 1) / n)], fill=C("#7a4aa0"), width=2) for i in range(0, n, 2)]
    for a, b in NOI:
        p, q = [(NODES[k][0], NODES[k][1] + 2) for k in (a, b)]
        for i in range(0, 20, 2): t = i / 20; u = (i + 1) / 20; g.line([(p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t), (p[0] + (q[0] - p[0]) * u, p[1] + (q[1] - p[1]) * u)], fill=C("#c8413c"), width=2)
    g.rectangle([0, 0, w - 1, h - 1], outline=ink, width=3); save("thegioi", im)
world(); ve_ch9.the_gioi(globals())
import ve_ai; san = ve_ai.tat_ca(globals())                        # vung san boss: ban do de rieng o khoa "san"
ve_gd.ve(save, sheet)
import ve_nv; ve_nv.ve(save)      # nhan vat nguoi choi: hinh di lai va chan dung
for i in range(3): os.remove(f"{OUT}/_hoa{i}.png")
import ve_tui; ve_tui.ve(save)                                      # giao dien tui do
json.dump({"spr": index, "maps": maps, "san": san}, open(f"{OUT}/hinh.json", "w"), ensure_ascii=False, separators=(",", ":"))
