# Giao dien tui do: go, giay do, son mai, hoa van trong dong. ve.py goi ve(save) o cuoi.
import math, random
import numpy as np
from PIL import Image, ImageDraw

def C(h, a=255): h = h.lstrip("#"); return (int(h[:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)
def A(h): return np.array(C(h)[:3], float)

def nhieu(w, h, s, seed, sy=None):                      # nhieu muot, keo dai theo truc x neu sy khac s
    r = np.random.default_rng(seed); sy = sy or s
    g = Image.fromarray((r.random((max(2, int(h / sy) + 2), max(2, int(w / s) + 2))) * 255).astype("uint8")).resize((w, h), Image.BICUBIC)
    return np.asarray(g, float) / 255

def bang(w, h, t, cols):                                # t 0..1 -> dai mau, chia bac cho ra net ve tay
    n = len(cols); i = np.clip((t * n).astype(int), 0, n - 1)
    return np.array([A(c) for c in cols])[i]

def go(w, h, seed, tam=0, cols=("#3a2119", "#4a2b1d", "#5a3522", "#6a4129", "#7a4e31")):      # go: van chay ngang, chia tam
    Y, X = np.mgrid[0:h, 0:w]
    t = nhieu(w, h, 46, seed, 5) * .55 + nhieu(w, h, 90, seed + 1, 2.2) * .45
    t = .5 + (t - .5) * 1.5 + .09 * np.sin((Y + 7 * nhieu(w, h, 60, seed + 2, 16)) * 1.9)
    a = bang(w, h, t, cols)
    if tam:
        r = random.Random(seed)
        for y in range(tam, h, tam):
            a[y] *= .45; a[min(y + 1, h - 1)] = a[min(y + 1, h - 1)] * .8 + A("#a87a4a") * .2
        for y0 in range(0, h, tam):
            x = r.randint(w // 5, w * 4 // 5)
            a[y0:y0 + tam, x] *= .5
            for q in (x - 4, x + 4):
                if y0 + tam // 2 < h: a[y0 + tam // 2, q] = A("#20120e"); a[min(h - 1, y0 + tam // 2 + 1), q] = A("#a87a4a")
    return a

def giay(w, h, seed):                                   # giay do: soi vo cay, mep o vang
    t = nhieu(w, h, 34, seed) * .5 + nhieu(w, h, 7, seed + 1) * .3 + nhieu(w, h, 2, seed + 2) * .2
    a = bang(w, h, .5 + (t - .5) * 1.3, ("#d6bd8a", "#dec796", "#e6d1a3", "#ecdab0", "#f0e0ba"))
    im = Image.fromarray(a.astype("uint8")).convert("RGBA"); r = random.Random(seed)
    lop = Image.new("RGBA", (w, h)); g = ImageDraw.Draw(lop)
    for _ in range(w * h // 90):
        x, y, b, l = r.randint(0, w), r.randint(0, h), r.random() * 6.3, r.randint(3, 9); k = r.random()
        g.line([(x, y), (x + math.cos(b) * l, y + math.sin(b) * l)], fill=C("#b8955c", 70) if k < .55 else C("#fff6dc", 90))
    im.alpha_composite(lop); a = np.asarray(im.convert("RGB"), float)
    Y, X = np.mgrid[0:h, 0:w]; d = np.minimum(np.minimum(X, w - 1 - X), np.minimum(Y, h - 1 - Y)) + 6 * (nhieu(w, h, 9, seed + 3) - .5)
    k = np.clip(1 - d / 13, 0, 1)[..., None] * .55
    return a * (1 - k) + A("#9a6c38") * k

def son(w, h, seed):                                    # son mai: do then, lam tam bui vang
    Y, X = np.mgrid[0:h, 0:w]
    t = nhieu(w, h, 40, seed) * .6 + nhieu(w, h, 10, seed + 1) * .4
    d = np.hypot((X - w / 2) / w, (Y - h * .42) / h)
    a = bang(w, h, np.clip(.95 - d * 1.25 + (t - .5) * .5, 0, .99), ("#1e0f14", "#2a1218", "#38161c", "#481a20", "#5a2024"))
    r = np.random.default_rng(seed); m = r.random((h, w)); a[m > .992] = A("#8a5a30"); a[m > .9985] = A("#d8a850")
    return a

def dan(im, a, x, y): im.paste(Image.fromarray(np.clip(a, 0, 255).astype("uint8")).convert("RGBA"), (x, y))

def khung(im, x0, y0, x1, y1, day=4):                   # khung dong: sang tren trai, toi duoi phai, rang tam giac
    g = ImageDraw.Draw(im)
    for i, c in enumerate(("#170c0c", "#8a5f2c", "#d6a552", "#a87634", "#4a2c18")[:day + 1]):
        g.rectangle([x0 + i, y0 + i, x1 - i, y1 - i], outline=C(c))
    g.line([(x0 + 1, y0 + 1), (x1 - 1, y0 + 1)], fill=C("#f0cf82")); g.line([(x0 + 1, y0 + 1), (x0 + 1, y1 - 1)], fill=C("#dcb264"))
    g.line([(x0 + 2, y1 - 1), (x1 - 1, y1 - 1)], fill=C("#6a4420")); g.line([(x1 - 1, y0 + 2), (x1 - 1, y1 - 1)], fill=C("#6a4420"))

def goc(im, x, y, sx, sy):                              # goc boc dong hinh may cuon
    H = ["ooooooooooo..", "oYYYYYYYYYYo.", "oYyyyyyyyygo.", "oYyooooooyygo", "oYyoYYYo.oygo", "oYyoYyYYo.oo.", "oYyooYyYo....", "oYyo.oYYo....", "oYyyo.oo.....", "oYyyyo.......", "ogyygo.......", ".oggo........", "..oo........."]
    P = {"o": "#170c0c", "Y": "#f4d68c", "y": "#cf9c48", "g": "#8a5f2c"}
    for j, row in enumerate(H):
        for i, c in enumerate(row):
            if c in P:
                q = (x + i * sx, y + j * sy)
                if 0 <= q[0] < im.width and 0 <= q[1] < im.height: im.putpixel(q, C(P[c]))

def bon_goc(im, x0, y0, x1, y1): goc(im, x0, y0, 1, 1); goc(im, x1, y0, -1, 1); goc(im, x0, y1, 1, -1); goc(im, x1, y1, -1, -1)

def rang(g, x0, x1, y, c, len_=1, b=4):                 # hang rang cua
    for x in range(x0, x1 - b + 1, b): g.polygon([(x, y), (x + b - 1, y), (x + b / 2 - .5, y - 3 * len_)], fill=c)

CHIM = ["......#.........", ".....###........", "#...#####.......", "##.########.....", ".###########..##", "..##########.##.", "....#########...", "......###.......", "....###.........", "...##..........."]
def chim(im, x, y, c):                                  # chim Lac bay
    for j, r in enumerate(CHIM):
        for i, k in enumerate(r):
            if k == "#" and 0 <= x + i < im.width and 0 <= y + j < im.height: im.putpixel((x + i, y + j), c)

def trong(R, c1, c2, c3):                               # mat trong dong, ve to gap 3 roi thu lai
    k = 3; S = (R * 2 + 2) * k; im = Image.new("RGBA", (S, S)); g = ImageDraw.Draw(im); o = S / 2; R *= k
    def vong(r, c, w=1): g.ellipse([o - r, o - r, o + r, o + r], outline=c, width=w * k)
    for r, c, w in ((1, c2, 1), (.955, c1, 1), (.80, c2, 1), (.77, c1, 1), (.56, c2, 1), (.53, c1, 1), (.40, c2, 1)): vong(R * r, c, w)
    for i in range(56):                                 # rang cua vanh ngoai
        a = 2 * math.pi * i / 56; b = 2 * math.pi / 56
        g.polygon([(o + R * .945 * math.cos(a), o + R * .945 * math.sin(a)), (o + R * .945 * math.cos(a + b * .9), o + R * .945 * math.sin(a + b * .9)), (o + R * .86 * math.cos(a + b * .45), o + R * .86 * math.sin(a + b * .45))], fill=c2)
    for i in range(44):                                 # vong tron cham giua
        a = 2 * math.pi * i / 44; x, y = o + R * .83 * math.cos(a), o + R * .83 * math.sin(a); g.ellipse([x - k, y - k, x + k, y + k], fill=c1)
    n = 8                                               # chim Lac bay vong
    con = Image.new("RGBA", (16, 10)); chim(con, 0, 0, c1); con = con.resize((int(R * .30), int(R * .19)), Image.NEAREST)
    for i in range(n):
        a = 2 * math.pi * i / n; q = con.rotate(-math.degrees(a) - 90, expand=True, resample=Image.NEAREST)
        im.alpha_composite(q, (int(o + R * .665 * math.cos(a) - q.width / 2), int(o + R * .665 * math.sin(a) - q.height / 2)))
    for i in range(28):
        a = 2 * math.pi * i / 28; g.line([(o + R * .43 * math.cos(a), o + R * .43 * math.sin(a)), (o + R * .51 * math.cos(a + .1), o + R * .51 * math.sin(a + .1))], fill=c2, width=k)
    p = []                                              # mat troi 14 tia
    for i in range(28):
        a = math.pi * i / 14 - math.pi / 2; r = R * (.37 if i % 2 == 0 else .16); p.append((o + r * math.cos(a), o + r * math.sin(a)))
    g.polygon(p, fill=c3); g.ellipse([o - R * .13, o - R * .13, o + R * .13, o + R * .13], fill=c1)
    return im.resize((S // k, S // k), Image.LANCZOS)

L = (6, 32, 126, 264); M = (130, 32, 318, 264); N = (322, 32, 474, 264)      # ba o: nguoi, luoi, the chi tiet

def bong(im, x0, y0, x1, y1, d=5):                      # bong do vao trong o
    lop = Image.new("RGBA", im.size); g = ImageDraw.Draw(lop)
    for i in range(d):
        a = int(120 * (1 - i / d)); g.line([(x0 + i, y0 + i), (x1 - i, y0 + i)], fill=(10, 4, 8, a)); g.line([(x0 + i, y0 + i), (x0 + i, y1 - i)], fill=(10, 4, 8, a))
    im.alpha_composite(lop)

def nen():
    w, h = 480, 270; im = Image.new("RGBA", (w, h)); dan(im, go(w, h, 11, 30), 0, 0); g = ImageDraw.Draw(im)
    dan(im, go(w, 30, 21, 0, ("#2c1712", "#381e16", "#45261a", "#52301f", "#603a26")), 0, 0)
    g.line([(0, 29), (w, 29)], fill=C("#170c0c")); g.line([(0, 28), (w, 28)], fill=C("#8a5f2c")); g.line([(0, 27), (w, 27)], fill=C("#d6a552"))
    for i, c in enumerate(("#170c0c", "#a87634", "#5a3a1e")): g.rectangle([i, i, w - 1 - i, h - 1 - i], outline=C(c))
    # nguoi: son mai, mat trong dong lam vang sau lung
    x0, y0, x1, y1 = L; dan(im, son(x1 - x0, y1 - y0, 5), x0, y0)
    t = trong(54, C("#c88a3e", 150), C("#8a5228", 150), C("#e0a850", 170)); im.alpha_composite(t, ((x0 + x1) // 2 - t.width // 2, 104 - t.height // 2 + 14))
    lop = Image.new("RGBA", (w, h)); q = ImageDraw.Draw(lop); cx = (x0 + x1) // 2
    q.ellipse([cx - 25, 143, cx + 25, 159], fill=C("#120a0e", 160)); im.alpha_composite(lop)
    g.ellipse([cx - 22, 143, cx + 22, 156], fill=C("#5a3820"), outline=C("#170c0c")); g.ellipse([cx - 21, 141, cx + 21, 153], fill=C("#a87634"), outline=C("#f0cf82")); g.ellipse([cx - 17, 143, cx + 17, 151], outline=C("#6a4420")); g.ellipse([cx - 9, 145, cx + 9, 149], outline=C("#f0cf82"))
    # luoi: long go toi
    x0, y0, x1, y1 = M; dan(im, go(x1 - x0, y1 - y0, 33, 0, ("#1c1114", "#231518", "#2a1a1b", "#31201f", "#3a2623")), x0, y0); bong(im, x0, y0, x1, y1, 8)
    # the: giay do, dai hoa van dau va cuoi, trong mo
    x0, y0, x1, y1 = N; dan(im, giay(x1 - x0, y1 - y0, 7), x0, y0)
    t = trong(56, C("#a87840", 52), C("#a87840", 44), C("#a87840", 60)); im.alpha_composite(t, ((x0 + x1) // 2 - t.width // 2, 168 - t.height // 2))
    for r in (L, M, N): khung(im, *r); bon_goc(im, *r)
    x0, y0, x1, y1 = N; g = ImageDraw.Draw(im)
    for yy, s in ((y1 - 6, 1),): rang(g, x0 + 16, x1 - 14, yy, C("#a8763a"), 1)
    return im

O_MAU = [("#4a3a36", "#2e2224", "#1a1216"), ("#a89c90", "#5a5058", "#322c36"), ("#6fd16a", "#2f7a3a", "#173020"), ("#c58bff", "#7a44b8", "#2e1a44"), ("#ffd23f", "#b87a18", "#4a300c"), ("#ff6a4a", "#b8261c", "#4a0e12")]
def o(i, n=32):                                         # o vuong: long lom, vien theo cap, cap cao co mo dong o goc
    v, d, l = [C(c) for c in O_MAU[i]]; im = Image.new("RGBA", (n, n)); g = ImageDraw.Draw(im)
    g.rounded_rectangle([0, 0, n - 1, n - 1], 3, fill=C("#120a0e")); g.rounded_rectangle([1, 1, n - 2, n - 2], 2, fill=v if i else C("#5a463c")); g.rounded_rectangle([2, 2, n - 2, n - 2], 2, fill=d)
    a = np.asarray(im).copy(); Y, X = np.mgrid[0:n, 0:n]; r = np.hypot(X - n / 2 + .5, Y - n / 2 - 1.5) / (n * .62); long = (X > 2) & (X < n - 3) & (Y > 2) & (Y < n - 3)
    b = np.floor(np.clip(1 - r, 0, 1) * 5) / 5; col = np.array(l[:3]) * .62 + (np.array(d[:3]) * .95 - np.array(l[:3]) * .62) * (b[..., None] * (.95 if i else .5))
    a[long] = np.dstack([col, np.full((n, n), 255)])[long].astype("uint8"); im = Image.fromarray(a); g = ImageDraw.Draw(im)
    g.line([(3, 3), (n - 4, 3)], fill=C("#0c060a")); g.line([(3, 3), (3, n - 4)], fill=C("#0c060a"))
    if i >= 3:                                          # moc cau o goc
        for sx, sy in ((0, 0), (1, 0), (0, 1), (1, 1)):
            for x, y, c in ((0, 0, v), (1, 0, v), (2, 0, v), (3, 0, v), (4, 0, v), (0, 1, v), (0, 2, v), (0, 3, v), (0, 4, v), (1, 1, C("#fff4cc")), (2, 1, v), (1, 2, v), (2, 2, v), (3, 1, d), (1, 3, d)):
                im.putpixel((n - 1 - x if sx else x, n - 1 - y if sy else y), c)
    if i == 5:                                          # Than Thoai: vien vang kep, bon mong lua, ngoc giua canh
        g.rounded_rectangle([1, 1, n - 2, n - 2], 2, outline=C("#ffb03a")); g.point([(4 + k, 4 + (k * 5) % 3) for k in range(0, n - 8, 4)], fill=C("#ff9a4a")); g.point([(4 + k, n - 5 - (k * 5) % 3) for k in range(0, n - 8, 4)], fill=C("#ff9a4a"))
        for sx in (0, 1):
            for sy in (0, 1):
                for x, y, c in ((0, 0, "#fff4cc"), (1, 0, "#ffe07a"), (2, 0, "#ffe07a"), (3, 0, "#ffe07a"), (4, 0, "#ffb03a"), (5, 0, "#ffb03a"), (0, 1, "#ffe07a"), (0, 2, "#ffe07a"), (0, 3, "#ffe07a"), (0, 4, "#ffb03a"), (0, 5, "#ffb03a"), (1, 1, "#ffffff"), (2, 2, "#ff6a4a"), (2, 1, "#ffe07a"), (1, 2, "#ffe07a"), (3, 3, "#ffd23f")): im.putpixel((n - 1 - x if sx else x, n - 1 - y if sy else y), C(c))
    if i >= 4:
        for x, y in ((n // 2, 0), (n // 2 - 1, 0), (n // 2, n - 1), (n // 2 - 1, n - 1), (0, n // 2), (n - 1, n // 2), (0, n // 2 - 1), (n - 1, n // 2 - 1)): im.putpixel((x, y), C("#fff4cc"))
    return im

def nut(kieu, n=28, h=22):                              # nut go / nut son do, 9 manh
    bo = {"go": ("#7a4e2c", "#8f5f38", "#5a3620", "#e0b464"), "goan": ("#4e301e", "#5a3a24", "#3a2216", "#c89a4c"), "mo": ("#3a2c2a", "#42322e", "#2e2220", "#6a5648"), "do": ("#a8352a", "#c44a36", "#7a2420", "#ffdc8a"), "doan": ("#7a2420", "#8c2e26", "#5a1a1a", "#e0b464"),
          "tab": ("#3e261a", "#4a2e20", "#2c1a14", "#8a6434"), "tabon": ("#b8823a", "#d8a450", "#8a5c26", "#fff0b8")}[kieu]
    a, s, t, v = [C(c) for c in bo]; im = Image.new("RGBA", (n, h)); g = ImageDraw.Draw(im)
    g.rounded_rectangle([0, 0, n - 1, h - 1], 4, fill=C("#170c0c")); g.rounded_rectangle([1, 1, n - 2, h - 2], 3, fill=v); g.rounded_rectangle([2, 2, n - 3, h - 3], 2, fill=C("#2a1612")); g.rectangle([3, 3, n - 4, h - 4], fill=a)
    g.rectangle([3, 3, n - 4, 5], fill=s); g.rectangle([3, h - 6, n - 4, h - 4], fill=t)
    if kieu not in ("tab", "mo"):
        for x in (4, n - 5):
            for y in (4, h - 5): im.putpixel((x, y), v)
    return im

def ve(save):
    save("tui_nen", nen())
    s = Image.new("RGBA", (32 * 6, 32)); [s.paste(o(i), (32 * i, 0)) for i in range(6)]; save("tui_o", s, 6)
    for k in ("go", "goan", "mo", "do", "doan", "tab", "tabon"): save("tui_n_" + k, nut(k))
    m = Image.new("RGBA", (15, 9))                      # dau chim Lac nho tren tieu de
    chim(m, 0, 0, C("#a8763a")); save("tui_chim", m)

if __name__ == "__main__":                              # xem thu: python3 ve_tui.py thu_muc
    import sys
    ve(lambda n, im, *a: im.save(f"{sys.argv[1]}/{n}.png"))
