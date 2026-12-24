"""Hinh cho sau tro giai tri o Bao Hoang Thien: 24 loai ca ca_<id>, de choi de_<mau>, nieu dat, nen tung tro ch_<ten>."""
import math, random


def _nhap(g): globals().update({k: v for k, v in g.items() if not k.startswith("__")})


# id: (dai, cao, than, bung, vay, kieu duoi, net rieng)
CA = {
    "ro": (26, 14, "#6a7a4a", "#c8c08a", "#4a5a3a", "tron", "soc gai"), "giec": (26, 13, "#b8c0a8", "#f0f0e0", "#d88a5a", "che", "vay"), "tre": (32, 11, "#5a4a3a", "#c8b088", "#3a3028", "tron", "rau dai"),
    "loc": (34, 11, "#4a5238", "#d8d0a8", "#3a4030", "tron", "van dai"), "bong": (22, 10, "#c8a06a", "#f0e0b8", "#a8784a", "tron", "cham"), "me": (30, 16, "#a8b8c8", "#eef4f8", "#7a8aa0", "che", "vay"),
    "tep": (18, 8, "#e8b8a0", "#fff0e0", "#d87a5a", "tep", ""), "chach": (32, 7, "#a8824a", "#e8d098", "#7a5a30", "tron", "cham dai"), "linh": (22, 10, "#c8d8d8", "#ffffff", "#e8c85a", "che", "vach"),
    "chep": (32, 16, "#d89a3a", "#ffe8b0", "#c8642a", "che", "vay rau"), "lang": (38, 13, "#7a828a", "#e0e4e0", "#c85a4a", "che", "rau"), "thatlat": (34, 17, "#c0c8d0", "#f0f4f8", "#8a94a0", "nhon", "dom gu"),
    "luon": (40, 7, "#c8922a", "#ffe07a", "#a8701a", "nhon", "dai"), "chim": (26, 22, "#a8b8d0", "#f0f4ff", "#6a7a98", "che", "vay"), "anhvu": (32, 15, "#7a5a8a", "#e8d0d8", "#d86a7a", "che", "moi vay"),
    "bongtam": (26, 13, "#ffb85a", "#fff0c8", "#ff7a5a", "tron", "cham yem"), "trecoc": (34, 13, "#4a5a5a", "#b8c0a0", "#2a3434", "tron", "rau khan"), "ongtao": (32, 16, "#e8382a", "#ffd86a", "#ffb02a", "lua", "vay rau mu"),
    "trang": (28, 16, "#b8d8ff", "#ffffff", "#e8f4ff", "lua", "sao"), "thonbon": (28, 18, "#8a7a5a", "#d8c89a", "#6a5a3a", "tron", "cham meo"),
    "vumon": (42, 18, "#f0c02a", "#fff4b0", "#ff6a2a", "lua", "vay rau sung"), "kinh": (44, 24, "#2a4a6a", "#a8c8d8", "#1a3048", "che", "rang gai"), "caong": (46, 24, "#4a6a9a", "#e8f0f8", "#3a5480", "che", "voi"), "ngoclong": (40, 17, "#2ab89a", "#d0fff0", "#7affd0", "lua", "vay rau sung sao"),
}


def ca(id, d, c0, than, bung, vay, duoi, net):
    W, H = 60, 42; im, g = new(W, H); g._image = im; c, b, v = C(than), C(bung), C(vay); x0, x1, y = 34 - d / 2, 34 + d / 2, 23; W_ = C("#ffffff")      # dau quay phai
    cong = "dai" in net
    def tam(t): return y + (math.sin(t * math.pi * 2.2) * 3.2 if cong else 0)
    def nua(t):                                                             # nua be cao than tai vi tri t (0 duoi, 1 mui)
        if duoi == "tep": return c0 / 2 * (.35 + .65 * t)
        k = math.sin(math.pi * min(1, .12 + t * .86)) ** (.42 if cong or net.startswith("rau") else .75); return max(1.2, c0 / 2 * k)
    # duoi
    s = c0 * .62 + 2; ty = tam(0)
    if duoi == "che": g.polygon([(x0 + 4, ty), (x0 - 8, ty - s), (x0 - 4, ty), (x0 - 8, ty + s)], fill=v); g.line([(x0 + 2, ty - 1), (x0 - 6, ty - s + 2)], fill=lite(v, .4))
    elif duoi == "tron": g.polygon([(x0 + 3, ty - 2), (x0 - 4, ty - s * .75), (x0 - 7, ty - s * .3), (x0 - 7, ty + s * .3), (x0 - 4, ty + s * .75), (x0 + 3, ty + 2)], fill=v); [g.line([(x0 + 1, ty), (x0 - 6, ty + q)], fill=dark(v)) for q in (-3, 0, 3)]
    elif duoi == "lua": [g.polygon([(x0 + 5, ty), (x0 - 3, ty + q * .5 - 2), (x0 - 12 + abs(q) * .2, ty + q), (x0 - 1, ty + q * .3 + 3)], fill=mix(v, C("#fff0a0"), abs(q) / 40)) for q in (-14, 12, -7, 5)]
    elif duoi == "nhon": g.polygon([(x0 + 5, ty - 3), (x0 - 5, ty), (x0 + 5, ty + 3)], fill=v)
    elif duoi == "tep": g.polygon([(x0 + 3, y - 1), (x0 - 5, y - 5), (x0 - 3, y), (x0 - 5, y + 4)], fill=v)
    # vay lung, bung
    if duoi != "tep":
        if cong: [g.line([(x0 + i, tam(i / d) - nua(i / d) - 1), (x0 + i, tam(i / d))], fill=v) for i in range(3, int(d * .8))]
        elif "gai" in net: [g.polygon([(x0 + d * q, y - nua(q) + 2), (x0 + d * q - 3, y - nua(q) - 5), (x0 + d * q + 4, y - nua(q) + 2)], fill=v) for q in (.3, .42, .54, .66)]
        else: h = 5 + c0 * .18; g.polygon([(x0 + d * .3, y - nua(.3) + 2), (x0 + d * .34, y - nua(.4) - h * .7), (x0 + d * .52, y - nua(.55) - h), (x0 + d * .72, y - nua(.72) + 2)], fill=v); [g.line([(x0 + d * q, y - nua(q)), (x0 + d * q - 1, y - nua(q) - h * .5)], fill=dark(v)) for q in (.42, .52, .6)]
        if not cong: g.polygon([(x0 + d * .35, y + nua(.35) - 2), (x0 + d * .3, y + nua(.35) + 5), (x0 + d * .52, y + nua(.5) - 1)], fill=v)
    # than theo tung cot: lung toi, bung sang
    for i in range(int(d) + 1):
        t = i / d; n = nua(t); m = tam(t); X = x0 + i
        g.line([(X, m - n), (X, m + n)], fill=c); g.line([(X, m + n * .25), (X, m + n)], fill=b); g.line([(X, m - n), (X, m - n * .5)], fill=dark(c)); g.point((X, m - n * .3), fill=lite(c, .45))
        if n > 4 and i % 2: g.point((X, m + n * .2), fill=mix(c, b, .5))
    hx = x1 - max(6, d * .2); hy = tam((hx - x0) / d)
    # hoa tiet
    if "vay" in net.split(): [g.arc([x0 + d * .2 + i * 4 + (j % 2) * 2, y - c0 * .28 + j * 4, x0 + d * .2 + i * 4 + 4 + (j % 2) * 2, y - c0 * .28 + j * 4 + 4], 300, 60, fill=mix(c, W_, .5)) for i in range(int(d * .55 / 4)) for j in range(max(1, int(c0 * .45 / 4) + 1))]
    if "soc" in net: [g.line([(x0 + d * q, y - nua(q) + 2), (x0 + d * q - 1, y + 2)], fill=dark(c, .5)) for q in (.25, .38, .51, .64)]
    if "van" in net: [g.polygon([(x0 + d * q, y - nua(q) + 1), (x0 + d * q + 3, y + 1), (x0 + d * q + 5, y - nua(q) + 1)], fill=dark(c, .55)) for q in (.12, .28, .44, .6)]
    if "cham" in net: [g.rectangle([x0 + d * q, tam(q) + o, x0 + d * q + 1, tam(q) + o + 1], fill=dark(c, .45)) for q, o in ((.2, -1), (.3, -3), (.42, 0), (.5, -3), (.62, -1), (.36, 1))]
    if "vach" in net: g.line([(x0 + 3, y), (x1 - 6, y)], fill=C("#e8c85a"), width=2)
    if "dom" in net: [(el(g, x0 + d * q, y + 1, x0 + d * q + 4, y + 5, C("#2a2a34"))) for q in (.12, .28, .44, .6)]
    if "gu" in net: el(g, hx - 7, y - c0 * .5 - 3, hx + 2, y, c)
    if "sao" in net: [(g.line([(x0 + d * q - 1, y + o), (x0 + d * q + 1, y + o)], fill=W_), g.line([(x0 + d * q, y + o - 1), (x0 + d * q, y + o + 1)], fill=W_)) for q, o in ((.25, -2), (.45, 2), (.6, -4))]
    if "yem" in net: g.polygon([(hx - 3, y + 2), (hx + 2, y + 1), (hx - 2, y + 8), (hx - 6, y + 5)], fill=C("#e8384a")); g.line([(hx - 3, y + 1), (hx - 1, y - 4)], fill=C("#e8384a"))
    if "voi" in net: [g.line([(hx - 8 + i * 4, y + 7 + i % 2), (hx - 14 + i * 4, y + 9)], fill=C("#a8bcd8")) for i in range(3)]; [g.line([(hx - 6, y - c0 * .5), (hx - 6 + q, y - c0 * .5 - 5), (hx - 6 + q * 2, y - c0 * .5 - 3)], fill=C("#8ad8ff"), width=2) for q in (-3, 3)]
    # mang, mat, mieng
    if duoi != "tep": g.arc([hx - 5, hy - c0 * .3, hx + 1, hy + c0 * .3], 280, 80, fill=dark(c, .5))
    ex, ey = x1 - max(4, d * .11), tam(.9) - max(1, c0 * .12)
    if duoi == "tep": g.point([(x1 - 2, y - 2), (x1 - 2, y - 1)], fill=INK); [g.line([(x1 - 1, y - 2), (x1 + 5, y - 7 + q), (x1 + 8, y - 6 + q * 2)], fill=v) for q in (0, 4)]; [g.line([(x0 + 5 + i * 3, y + 3), (x0 + 4 + i * 3, y + 6)], fill=v) for i in range(4)]; [g.line([(x0 + 4 + i * 3, y - 3), (x0 + 4 + i * 3, y + 3)], fill=dark(c)) for i in range(4)]
    else:
        g.rectangle([ex - 1, ey - 1, ex + 1, ey + 1], fill=W_); g.rectangle([ex, ey - 1, ex + 1, ey + 1], fill=INK)
        if "meo" in net: g.rectangle([ex - 5, ey - 3, ex - 3, ey - 1], fill=W_); g.point((ex - 4, ey - 2), fill=INK); g.line([(x1 - 4, y + 4), (x1 - 1, y + 1), (x1 + 1, y + 3)], fill=INK)
        elif "rang" in net: g.polygon([(x1 + 1, y + 1), (x1 - 12, y + 3), (x1 - 3, y + 8)], fill=C("#8a2a3a")); [g.polygon([(x1 - 11 + i * 3, y + 2), (x1 - 9 + i * 3, y + 2), (x1 - 10 + i * 3, y + 5)], fill=W_) for i in range(4)]
        else: g.line([(x1 - 3, tam(1) + 2), (x1, tam(1) + 1)], fill=dark(c, .6))
    if "moi" in net: el(g, x1 - 3, y - 1, x1 + 2, y + 4, C("#ff9aa8"))
    if "rau" in net: [g.line([(x1 - 2, y + 1 + (q > 0)), (x1 + 4, y + 3 + q), (x1 + 7, y + 1 + q * 1.5)], fill=dark(c, .3) if id not in ("vumon", "ngoclong", "ongtao") else C("#ffe89a")) for q in ((-5, 4) if d < 38 or "sung" in net else (-6, 5))]
    if "sung" in net: g.line([(hx, y - c0 * .42), (hx - 5, y - c0 * .42 - 7), (hx - 3, y - c0 * .42 - 11)], fill=C("#fff4d8"), width=2); g.line([(hx - 4, y - c0 * .42 - 5), (hx - 9, y - c0 * .42 - 7)], fill=C("#fff4d8")); g.polygon([(hx - 3, y + 2), (hx - 10, y + 6), (hx - 2, y + 7)], fill=v)
    if "mu" in net: q = y - c0 * .45; g.polygon([(hx - 5, q + 2), (hx - 4, q - 4), (hx + 4, q - 4), (hx + 5, q + 2)], fill=C("#2a2a3a")); g.line([(hx - 4, q - 2), (hx - 12, q - 6)], fill=C("#2a2a3a"), width=2); g.line([(hx + 4, q - 2), (hx + 11, q - 5)], fill=C("#2a2a3a"), width=2); g.point((hx, q - 1), fill=C("#ffd86a"))
    if "khan" in net: g.line([(hx - 2, y - c0 * .5), (hx + 5, y - c0 * .36)], fill=C("#e8e0c8"), width=3); g.line([(hx - 2, y - c0 * .5), (hx - 7, y - c0 * .5 - 3)], fill=C("#e8e0c8"), width=2)
    if "khan" not in net and not cong and duoi != "tep": g.polygon([(hx - 6, y + 1), (hx - 13, y + 5), (hx - 6, y + 5)], fill=lite(v, .2))      # vay nguc
    save("ca_" + id, outline(im))


def de(ten, than, canh):                                                    # de choi: 5 khung: dung, rung rau (can), cui dau (huc), lui (ne), guc
    c, w = C(than), C(canh); d, l = dark(c, .45), lite(c, .45); S = dark(c, .3); fr = []
    for f in range(5):
        im, g = new(84, 50); D = 47; dx = [0, 2, 6, -6, 0][f]; nga = [0, -3, 4, -1, 3][f]; y = 33 + (5 if f == 4 else 0); X = lambda x: x + dx + 8; Y = lambda x: y + nga * (x - 24) / 24      # than nghieng theo tu the
        goi = {0: (9, -19), 1: (8, -17), 2: (11, -22), 3: (12, -15), 4: (4, -7)}[f]
        def cang(c1, c2, ox):                                               # cang sau: dui mup, goi cao hon lung, ong gai
            gx, gy = X(goi[0] + ox), y + goi[1]; hx, hy = X(24 + ox), y + 2; g.polygon([(hx, hy + 3), (hx - 2, hy - 4), ((gx + hx) / 2 - 3, (gy + hy) / 2 - 5), (gx, gy - 1), (gx - 1, gy + 2), ((gx + hx) / 2 - 1, (gy + hy) / 2 + 4)], fill=c1); g.line([(hx - 3, hy - 2), (gx + 1, gy + 1)], fill=c2)
            bx = X(1 + ox - (4 if f == 2 else 0)); g.line([(gx, gy), (bx, D - 1)], fill=c1, width=2); g.line([(bx, D), (bx - 4, D)], fill=c1); [g.point((gx + (bx - gx) * k - 1, gy + (D - gy) * k), fill=c2) for k in (.35, .5, .65, .8)]
        cang(S, d, 5)
        for x, q in ((33, 4), (40, 8)): g.line([(X(x), Y(x) + 3), (X(x + q), y + 3), (X(x + q + 2), D)], fill=S)
        g.line([(X(8), Y(8)), (X(-5), Y(-5) - 5)], fill=d); g.line([(X(8), Y(8) + 2), (X(-5), Y(-5) + 3)], fill=d)
        g.polygon([(X(5), Y(5)), (X(12), Y(12) - 5), (X(36), Y(36) - 6), (X(38), Y(38) + 5), (X(24), Y(24) + 7), (X(11), Y(11) + 5)], fill=c); [g.line([(X(x), Y(x) + 2), (X(x - 1), Y(x) + 5)], fill=d) for x in (13, 17, 21, 25, 29)]
        g.polygon([(X(7), Y(7) - 2), (X(14), Y(14) - 7), (X(36), Y(36) - 7), (X(37), Y(37) - 2), (X(15), Y(15) + 1)], fill=w); [g.line([(X(12 + i * 5), Y(14 + i * 5)), (X(17 + i * 5), Y(17 + i * 5) - 6)], fill=lite(w, .4)) for i in range(5)]; g.line([(X(14), Y(14) - 7), (X(35), Y(35) - 7)], fill=lite(w, .7))
        g.rounded_rectangle([X(35), Y(39) - 8, X(44), Y(39) + 6], 3, fill=dark(c, .18)); g.line([(X(37), Y(39) - 7), (X(42), Y(39) - 7)], fill=l)
        hx, hy = X(48), Y(50) - 2; el(g, hx - 7, hy - 7, hx + 6, hy + 7, c); el(g, hx - 4, hy - 6, hx + 2, hy - 2, l); g.rectangle([hx + 1, hy - 3, hx + 3, hy], fill=C("#fff8d8")); g.rectangle([hx + 2, hy - 3, hx + 3, hy], fill=INK)
        mo = 4 if f == 1 else 1; g.line([(hx + 4, hy + 3), (hx + 8, hy + 3 - mo), (hx + 9, hy + 5 - mo)], fill=C("#fff0c8"), width=2); g.line([(hx + 2, hy + 6), (hx + 6, hy + 6 + mo), (hx + 8, hy + 4 + mo)], fill=C("#fff0c8"), width=2)
        for cong_ in {0: ((9, -10, 19, -9), (6, -13, 14, -16)), 1: ((2, -14, 10, -21), (-2, -14, -4, -22)), 2: ((9, -5, 19, 1), (10, -2, 17, 6)), 3: ((-6, -13, -20, -14), (-3, -14, -14, -19)), 4: ((9, 0, 15, 7), (8, -2, 17, 3))}[f]: a1, b1, a2, b2 = cong_; g.line([(hx, hy - 6), (hx + a1, hy + b1), (hx + a2, max(1, hy + b2))], fill=d)      # rau dai
        for x, q in ((29, -5), (37, 4), (42, 9)): g.line([(X(x), Y(x) + 4), (X(x + q), y + 4), (X(x + q + (2 if q > 0 else -3)), D)], fill=c, width=2)
        cang(c, l, 0); fr.append(outline(im))
    save("de_" + ten, sheet(fr), 5)


def nieu():                                                                 # nieu treo: nguyen, vo
    fr = []
    for f in range(2):
        im, g = new(34, 44); c = C("#b8623a"); g.line([(17, 0), (17, 12)], fill=C("#d8b070"), width=2)
        if f == 0:
            g.line([(17, 10), (8, 19)], fill=C("#d8b070")); g.line([(17, 10), (26, 19)], fill=C("#d8b070")); el(g, 4, 18, 29, 41, c); el(g, 7, 20, 18, 31, lite(c, .35)); g.pieslice([4, 18, 29, 41], 20, 120, fill=dark(c)); g.rectangle([9, 15, 24, 19], fill=dark(c, .15)); g.line([(9, 15), (24, 15)], fill=lite(c, .5)); g.line([(6, 29), (28, 29)], fill=C("#e8c05a")); [g.point((8 + i * 4, 31), fill=C("#e8c05a")) for i in range(5)]
            g.rectangle([12, 22, 21, 27], fill=C("#d8342a")); g.line([(14, 24), (19, 24)], fill=C("#ffd86a"))
        else:
            g.line([(17, 10), (12, 17)], fill=C("#d8b070")); g.line([(17, 10), (23, 16)], fill=C("#d8b070")); g.polygon([(9, 15), (24, 15), (26, 20), (22, 24), (19, 20), (15, 25), (11, 20), (7, 21)], fill=c); g.line([(9, 15), (24, 15)], fill=lite(c, .5)); [g.polygon([(x, y), (x + 5, y + 2), (x + 2, y + 5)], fill=dark(c, k)) for x, y, k in ((3, 29, .1), (22, 30, 0), (12, 34, .2), (27, 38, .1))]
        fr.append(outline(im))
    save("ch_nieu", sheet(fr), 2)
    im, g = new(44, 14); g.line([(2, 10), (40, 4)], fill=C("#c89a5a"), width=4); g.line([(3, 9), (39, 3)], fill=C("#f0d08a")); g.line([(2, 10), (9, 9)], fill=C("#d8342a"), width=5); save("ch_gay", outline(im))
    im, g = new(12, 20); g.line([(6, 0), (6, 5)], fill=C("#f0e8d0"), width=2); el(g, 1, 4, 10, 15, C("#e8382a")); g.rectangle([1, 10, 10, 11], fill=C("#ffffff")); g.pieslice([1, 4, 10, 15], 0, 180, fill=C("#f8f4e8")); g.line([(3, 6), (5, 5)], fill=C("#ffb0a0")); g.line([(6, 15), (6, 18)], fill=C("#8a6a4a")); save("ch_phao", outline(im))


def may(g, x, y, k, c):
    for a, b, r in ((0, 0, 9), (10, -4, 11), (22, -1, 9), (32, 2, 6), (-9, 3, 6)): el(g, x + (a - r) * k, y + (b - r) * k * .8, x + (a + r) * k, y + (b + r) * k * .8, c)
    g.rectangle([x - 14 * k, y + 3 * k, x + 37 * k, y + 8 * k], fill=c)


def dai(w, h, cs):                                                          # nen troi chuyen mau, cham xen de khong lo vach
    im, g = new(w, h); r = random.Random(7); n = len(cs) - 1
    for y in range(h):
        t = y / (h - 1) * n; i = min(n - 1, int(t)); g.line([(0, y), (w, y)], fill=mix(C(cs[i]), C(cs[i + 1]), int((t - i) * 6) / 6))
    return im, g, r


def nen():
    W, H = 448, 212
    # --- ao Van Gioi: chieu tim, nui may xa, mat nuoc phan chieu, sen, cau ao
    im, g, r = dai(W, H, ["#3a3a7a", "#8a5a9a", "#f0a08a", "#ffd8a0"]); el(g, 300, 30, 340, 70, C("#fff0c0")); [may(g, x, y, k, mix(C("#ffd8c8"), C("#a878a8"), q)) for x, y, k, q in ((60, 40, 1.3, .4), (180, 26, 1, .5), (380, 34, 1.2, .3), (270, 62, .9, .1))]
    for cx, h, c in ((40, 40, "#7a5a94"), (130, 56, "#8a689c"), (230, 34, "#7a5a94"), (400, 50, "#80609a")): g.polygon([(cx - 60, 92), (cx - 24, 92 - h * .7), (cx, 92 - h), (cx + 20, 92 - h * .75), (cx + 62, 92)], fill=C(c)); g.polygon([(cx, 92 - h), (cx + 20, 92 - h * .75), (cx + 62, 92), (cx + 14, 92)], fill=dark(C(c), .25))
    [may(g, x, 88, 1.1, C("#ffe0d0")) for x in range(0, 460, 52)]
    for y in range(92, H): t = (y - 92) / (H - 92); g.line([(0, y), (W, y)], fill=mix(C("#c890a8"), C("#1e3a6a"), min(1, int(t * 14) / 11)))
    for i in range(150): y = 94 + int(r.random() ** 1.4 * 116); x = r.randrange(W); k = 4 + (y - 92) // 7; g.line([(x, y), (x + k, y)], fill=mix(C("#ffe8c8"), C("#3a6a9a"), min(1, (y - 88) / 90)))
    [g.line([(320 - k, y), (320 + k, y)], fill=C("#fff0c0")) for y, k in ((95, 18), (98, 14), (102, 16), (106, 9), (111, 11), (117, 6), (124, 7))]
    for x, y, k in ((30, 128, 1.2), (72, 118, .8), (400, 126, 1.1), (430, 150, 1.5), (372, 112, .7), (14, 164, 1.6)):
        el(g, x - 14 * k, y - 4 * k, x + 14 * k, y + 5 * k, C("#2f7a5a")); el(g, x - 11 * k, y - 4 * k, x + 11 * k, y + 3 * k, C("#4aa070")); g.polygon([(x, y), (x + 14 * k, y - 2), (x + 14 * k, y + 2)], fill=C("#33588a")); g.line([(x - 9 * k, y), (x, y)], fill=C("#8fd89a"))
    for x, y in ((36, 122), (404, 120), (20, 156)): [g.polygon([(x, y), (x + q, y - 11 + abs(q) * .5), (x + q * .4 + 1, y - 1)], fill=C(c)) for q, c in ((-10, "#e86a9a"), (10, "#e86a9a"), (-6, "#ff9ab8"), (6, "#ff9ab8"), (0, "#ffc8d8"))]; g.point([(x, y - 3), (x + 1, y - 3)], fill=C("#ffe07a"))
    # cau ao go o goc trai duoi
    g.polygon([(96, H), (118, 178), (206, 178), (214, H)], fill=C("#8a5a3a")); [g.line([(96 + (118 - 96) * (H - y) / 34, y), (214 - 8 * (H - y) / 34, y)], fill=C("#5a3826")) for y in (184, 191, 199, 207)]; g.line([(118, 178), (206, 178)], fill=C("#c88a5a"), width=2)
    for x in (112, 208): g.rectangle([x - 3, 168, x + 3, H], fill=C("#6a4430")); g.rectangle([x - 3, 168, x + 3, 170], fill=C("#d89a68"))
    save("ch_ao", im)
    # --- soi de: long tre tron nhin nghieng, dan den long
    im, g, r = dai(W, H, ["#2a1c34", "#4a2a3a", "#6a3a34"]); [g.line([(x, 0), (x, 80)], fill=C("#3a2430")) for x in range(0, W, 14)]; [g.line([(0, y), (W, y)], fill=C("#54303a")) for y in (26, 27, 78, 79)]
    for i in range(26):                                                     # nguoi xem quanh soi
        x = 8 + i * 17; y = 74 + (i * 7) % 11; c = [C(q) for q in ("#6a4a6a", "#4a5a7a", "#7a4a3a", "#4a6a5a", "#7a6a3a")][i % 5]; g.rectangle([x - 8, y + 6, x + 8, y + 40], fill=dark(c, .3)); el(g, x - 6, y - 6, x + 6, y + 7, C("#c8956a")); g.pieslice([x - 7, y - 8, x + 7, y + 4], 180, 360, fill=C(("#2a2030", "#8a8490", "#3a2a24")[i % 3])); g.point([(x - 2, y + 1), (x + 2, y + 1)], fill=INK)
        if i % 4 == 1: g.polygon([(x - 13, y - 2), (x, y - 11), (x + 13, y - 2)], fill=C("#d8b878")); g.line([(x - 13, y - 2), (x + 13, y - 2)], fill=C("#8a6a3a"))
    el(g, 16, 88, W - 16, 230, C("#5a3a24")); el(g, 20, 90, W - 20, 224, C("#c89a5a")); [g.arc([20, 90 + q, W - 20, 224 + q], 180, 360, fill=C("#8a5e30")) for q in (0, 4, 8)]; el(g, 32, 103, W - 32, 222, C("#a8794a")); el(g, 38, 108, W - 38, 224, C("#d8b07a"))
    for i in range(420): a = r.random() * 6.28; k = r.random() ** .5; x, y = 224 + math.cos(a) * k * 178, 166 + math.sin(a) * k * 54; g.point((x, y), fill=C(r.choice(("#b88a54", "#f0d098", "#a87a48"))))
    [g.line([(x, y), (x + r.randrange(-7, 8), y - r.randrange(3, 7))], fill=C("#c8b040")) for x, y in [(60 + r.randrange(330), 150 + r.randrange(55)) for _ in range(24)]]
    for x in (52, 150, 298, 396): g.line([(x, 0), (x, 14)], fill=C("#d8b070")); el(g, x - 11, 14, x + 11, 38, C("#e8382a")); el(g, x - 6, 14, x + 6, 38, C("#ff8a4a")); g.rectangle([x - 6, 12, x + 6, 15], fill=C("#ffd86a")); g.rectangle([x - 6, 37, x + 6, 39], fill=C("#ffd86a")); g.line([(x, 40), (x, 47)], fill=C("#ffd86a"))
    save("ch_soi", im)
    # --- san dinh dap nieu
    im, g, r = dai(W, H, ["#6ab0e8", "#a8d8f8", "#ffe8c8"]); [may(g, x, y, k, C("#ffffff")) for x, y, k in ((50, 30, 1.2), (190, 20, .9), (350, 34, 1.3))]
    g.polygon([(20, 92), (34, 66), (10, 60), (60, 48), (190, 48), (238, 60), (214, 66), (228, 92)], fill=C("#b8442a")); [g.line([(x, 49), (x + (x - 124) * .22, 90)], fill=C("#8a2e20")) for x in range(62, 192, 9)]; g.line([(56, 48), (194, 48)], fill=C("#ffd86a"), width=3); g.line([(60, 47), (52, 41)], fill=C("#ffd86a"), width=2); g.line([(190, 47), (198, 41)], fill=C("#ffd86a"), width=2)
    g.rectangle([38, 92, 210, 130], fill=C("#7a3a28")); [g.rectangle([x, 92, x + 6, 130], fill=C("#a84a30")) for x in (38, 78, 118, 162, 204)]; [g.rectangle([x, 100, x + 24, 130], fill=C("#4a2420")) for x in (49, 131, 174)]; [g.line([(x + k, 100), (x + k, 130)], fill=C("#c87a4a")) for x in (49, 131, 174) for k in (5, 12, 19)]
    for x, k in ((292, 1.1), (420, 1.4)): g.rectangle([x - 4, 92, x + 4, 132], fill=C("#6a4a34")); [el(g, x + a * k, 60 + b * k, x + (a + 34) * k, 60 + (b + 26) * k, C(c)) for a, b, c in ((-34, 6, "#3a7a44"), (0, 8, "#357040"), (-18, -12, "#4a9450"), (-28, -2, "#4a9450"), (-6, 2, "#5aa85a"))]
    for i in range(27):
        x = 6 + i * 17; y = 118 + (i * 5) % 9; c = C(("#d8543a", "#3a6ab0", "#4a9a5a", "#e0b040", "#9a5ab0", "#e8e0d0")[i % 6]); g.rectangle([x - 6, y + 6, x + 6, y + 26], fill=c); g.rectangle([x + 3, y + 6, x + 6, y + 26], fill=dark(c)); el(g, x - 5, y - 5, x + 5, y + 6, C("#e8b98a")); g.pieslice([x - 6, y - 7, x + 6, y + 3], 180, 360, fill=C("#2a2030")); g.point([(x - 2, y + 1), (x + 2, y + 1)], fill=INK)
        if i % 3 == 0: g.line([(x - 7, y + 8), (x - 10, y - 2)], fill=c, width=3); g.line([(x + 7, y + 8), (x + 10, y - 2)], fill=c, width=3)
        if i % 5 == 2: g.polygon([(x - 11, y - 2), (x, y - 11), (x + 11, y - 2)], fill=C("#f0d898"))
    g.rectangle([0, 140, W, H], fill=C("#e0b880")); g.line([(0, 140), (W, 140)], fill=C("#a87848"), width=2)
    for y, k in ((152, 34), (168, 44), (188, 58)): g.line([(0, y), (W, y)], fill=C("#c89a64")); [g.line([(x, y), (x - 4, y + 18)], fill=C("#c89a64")) for x in range((y * 3) % k, W, k)]
    for x in (14, 434): g.rectangle([x - 4, 24, x + 4, 176], fill=C("#8ab04a")); [g.line([(x - 4, y), (x + 4, y)], fill=C("#5a7a2a"), width=2) for y in range(40, 176, 26)]; g.line([(x - 3, 24), (x - 3, 176)], fill=C("#c8e07a"))
    g.rectangle([8, 28, 440, 33], fill=C("#a8c85a")); g.line([(8, 28), (440, 28)], fill=C("#d8f08a")); [g.rectangle([x, 27, x + 2, 34], fill=C("#5a7a2a")) for x in range(40, 440, 48)]
    for i in range(18): x = 26 + i * 24; g.polygon([(x, 33), (x + 9, 33), (x + 4, 41)], fill=C(("#e8382a", "#ffd23f", "#3a8ad8", "#4ab85a")[i % 4]))
    save("ch_san", im)
    # --- chieu o an quan: nen gach duoi goc da, chieu coi vien do
    im, g, r = dai(W, H, ["#4a6a4a", "#3a5a44"]); [g.line([(x, y), (x + 2, y - 4)], fill=C(r.choice(("#5a8a54", "#6a9a5a", "#2f4c3a")))) for x, y in [(r.randrange(W), r.randrange(H)) for _ in range(500)]]
    g.polygon([(10, 8), (W - 10, 8), (W - 4, H - 4), (4, H - 4)], fill=C("#a8322a")); g.polygon([(16, 13), (W - 16, 13), (W - 11, H - 9), (11, H - 9)], fill=C("#e8c878")); [g.line([(14, y), (W - 14, y)], fill=C("#dcb868")) for y in range(16, H - 10, 3)]; [g.line([(x, 13), (x + (x - 224) * .02, H - 9)], fill=C("#d0a858")) for x in range(24, W - 16, 22)]
    for x, y in ((40, 26), (W - 40, 26), (38, H - 22), (W - 38, H - 22)): [g.polygon([(x, y), (x + a, y + b), (x + a * .5 - b * .5, y + b * .5 + a * .5)], fill=C("#c8443a")) for a, b in ((12, 0), (-12, 0), (0, 8), (0, -8))]; el(g, x - 3, y - 3, x + 3, y + 3, C("#ffe07a"))
    for i in range(16): x, y = r.randrange(W), r.choice((r.randrange(9), H - 2 - r.randrange(5))); el(g, x, y, x + 6, y + 4, C(r.choice(("#e8a83a", "#d8642a", "#8ab84a"))))
    save("ch_chieu", im)


def soi():                                                                  # soi dan, soi quan
    r = random.Random(3); fr = []
    for i, c in enumerate(("#8a94a8", "#b8a890", "#6a7a94", "#c8c4bc")):
        im, g = new(11, 10); el(g, 1, 2, 9, 8, C(c)); el(g, 2, 2, 6, 5, lite(C(c), .5)); fr.append(outline(im))
    save("ch_dan", sheet(fr), 4); im, g = new(30, 26); el(g, 2, 3, 27, 23, C("#7a4a9a")); el(g, 5, 5, 18, 14, C("#b88ad8")); g.arc([2, 3, 27, 23], 20, 130, fill=C("#4a2a6a"), width=3); g.line([(8, 13), (13, 17), (20, 12)], fill=C("#ffd86a")); g.point([(9, 8), (10, 8), (9, 9)], fill=C("#ffffff")); save("ch_quan", outline(im))


def ve(g0):
    _nhap(g0); [ca(k, *v) for k, v in CA.items()]
    for t, a, b in (("vang", "#c8762a", "#8a4a1c"), ("than", "#4a4658", "#2a2838"), ("lua", "#d8442a", "#8a201c"), ("troi", "#4a8ad8", "#e8d070"), ("moc", "#7a8a3a", "#4a5a24")): de(t, a, b)
    nieu(); nen(); soi()
