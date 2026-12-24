"""Muoi thu cuoi c_<id>: hai khung chay, quay mat sang phai. Lung o giua hinh, cao hon day hinh (cao + 14) diem, vi chan nguoi ngoi roi vao do."""
import math


def _nhap(g): globals().update({k: v for k, v in g.items() if not k.startswith("__")})


CAO = {"trau": 9, "ga": 10, "voi": 14, "ngua": 10, "ho": 9, "rua": 9, "sat": 11, "lan": 11, "phuong": 12, "rong": 13}


def ve(g0):
    _nhap(g0); V, W = C("#ffe07a"), C("#ffffff")

    def con(id, w, h, f):                                                   # them(g, khung, y lung, y dat)
        fr = []
        for i in range(2): im, g = new(w, h); g._image = im; f(g, i, h - 2 - CAO[id] - 14, h - 2); fr.append(outline(im))
        save("c_" + id, sheet(fr), 2)

    def chan(g, x, y, dat, c, dx, day=5, mong="#3a2a2a", co=0, gap=0):      # chan: dui to, ong thon, mong; dx = buoc, gap = co goi
        yy = dat - co; mx = x + dx * .45 + gap; my = y + (yy - y) * .5
        g.polygon([(x - day * .75, y), (x + day * .75, y), (mx + day * .5, my), (mx - day * .5, my)], fill=c); g.polygon([(mx - day * .5, my), (mx + day * .5, my), (x + dx + day * .4, yy), (x + dx - day * .4, yy)], fill=c); g.rectangle([x + dx - day * .5, yy - 2, x + dx + day * .5 + 1, yy], fill=C(mong))

    def bon_chan(g, f, xs, xt, y, dat, c, day=5, mong="#3a2a2a", buoc=6):   # khung 0 duoi, khung 1 thu
        s = dark(c, .34)
        if f == 0: chan(g, xs + 4, y, dat, s, buoc - 2, day, mong, 1); chan(g, xt - 3, y, dat, s, -buoc + 2, day, mong, 1); chan(g, xs - 2, y, dat, c, -buoc, day, mong); chan(g, xt + 2, y, dat, c, buoc, day, mong)
        else: chan(g, xs + 5, y, dat, s, -3, day, mong); chan(g, xt - 4, y, dat, s, 3, day, mong, 0); chan(g, xs - 1, y, dat, c, buoc - 1, day, mong, 2, 1); chan(g, xt + 2, y, dat, c, -buoc + 2, day, mong, 3, 3)

    def tham(g, x, y, c, vien="#ffd86a", r=9, cao=13):                      # tham yen
        g.polygon([(x - r, y), (x + r, y), (x + r + 1, y + cao), (x - r - 1, y + cao)], fill=C(c)); g.line([(x - r - 1, y + cao), (x + r + 1, y + cao)], fill=C(vien), width=2); [g.point((q, y + cao + 2), fill=C(vien)) for q in range(int(x - r), int(x + r) + 1, 3)]; g.line([(x - r, y), (x + r, y)], fill=lite(C(c), .4), width=2); g.line([(x - r + 2, y + cao - 4), (x + r - 2, y + cao - 4)], fill=mix(C(c), C(vien), .5))

    def mat(g, x, y, c="#ffffff"): g.rectangle([x, y, x + 2, y + 2], fill=C(c)); g.rectangle([x + 1, y, x + 2, y + 2], fill=INK)

    def trau(g, f, B, D):
        c = C("#e0a830"); d = dark(c); b = f; g.line([(9, B + 6), (3, B + 12 + f * 2), (2, B + 19)], fill=d, width=2); el(g, 0, B + 17, 5, B + 23, C("#8a5a1c")); bon_chan(g, f, 17, 48, B + 11, D, c, 7, "#5a3a1c", 5)
        el(g, 7, B, 32, B + 15, c); el(g, 30, B - 2, 57, B + 15, c); g.rectangle([18, B + 1, 46, B + 13], fill=c); g.pieslice([10, B + 4, 54, B + 16], 0, 180, fill=d); el(g, 34, B - 1, 50, B + 6, lite(c, .4)); el(g, 11, B + 1, 26, B + 7, lite(c, .35))
        g.polygon([(50, B + 1 + b), (62, B - 1 + b), (71, B + 9 + b), (70, B + 15 + b), (62, B + 16 + b), (51, B + 14 + b)], fill=c); el(g, 62, B + 8 + b, 73, B + 17 + b, lite(c, .35)); g.point([(70, B + 11 + b), (71, B + 11 + b)], fill=INK); g.line([(65, B + 15 + b), (70, B + 15 + b)], fill=C("#8a5a1c")); g.arc([63, B + 11 + b, 69, B + 18 + b], 20, 200, fill=C("#c8322e"), width=2)
        g.polygon([(50, B + 3 + b), (43, B + 7 + b), (46, B + 10 + b), (53, B + 7 + b)], fill=d); mat(g, 60, B + 4 + b)
        for k, q in ((3, "#8a7a68"), (0, "#fff0c8")): g.line([(57 - k, B + b), (54 - k, B - 7 + b), (47 - k, B - 12 + b), (38 - k, B - 13 + b)], fill=C(q), width=4 if k == 0 else 3); g.point((36 - k, B - 13 + b), fill=C(q))
        el(g, 50, B + 14 + b, 57, B + 21 + b, V); g.line([(53, B + 18 + b), (53, B + 20 + b)], fill=C("#8a5a1c")); g.line([(50, B + 1 + b), (52, B + 15 + b)], fill=C("#c8322e"), width=2); tham(g, 34, B - 1, "#c8322e")
    con("trau", 74, 42, trau)

    def ga(g, f, B, D):
        c = C("#d8522a"); vang = C("#ffc23a")
        for i, (x, y, q) in enumerate(((3, B - 3, "#1f5a5a"), (0, B - 10, "#2f8a7a"), (5, B - 17, "#1f6a8a"), (13, B - 21, "#3aa88a"), (21, B - 20, "#2f6ab0"))): g.line([(25, B + 8), (x + 8, y + 3 + f), (x, y + 8 + f * 2), (x - 1, y + 14 + f * 2)], fill=C(q), width=5); g.line([(24, B + 7), (x + 8, y + 2 + f)], fill=C("#8ff0c8"))
        s = C("#f0b030")
        for x, dx, q, up in (((32, -6, dark(s), 1), (42, 7, s, 0)) if f == 0 else ((36, 4, dark(s), 0), (38, -4, s, 4))):
            g.line([(x, B + 16), (x + dx * .4, B + 21), (x + dx, D - 1 - up)], fill=q, width=3); g.line([(x + dx - 3, D - up), (x + dx + 6, D - up)], fill=q, width=2); [g.line([(x + dx * .7, D - 3 - up - k * 2), (x + dx * .7 - 5, D - 5 - up - k * 2)], fill=C("#fff0c8")) for k in range(3)]      # cua ga
        g.polygon([(16, B + 4), (30, B), (48, B - 1), (56, B + 6), (53, B + 15), (42, B + 20), (28, B + 18)], fill=c); el(g, 24, B, 48, B + 19, c); g.pieslice([26, B + 4, 54, B + 20], 10, 150, fill=C("#5a2430")); [g.arc([38 + i * 4, B + 9, 44 + i * 4, B + 15], 20, 160, fill=C("#e8824a")) for i in range(3)]
        b = f; g.polygon([(46, B + 9), (45, B - 2), (52, B - 13 + b), (61, B - 12 + b), (60, B), (57, B + 9)], fill=vang); [g.line([(x, B - 6 + b), (x - 2, B + 8)], fill=C("#e8822a")) for x in (51, 54, 57)]; g.line([(48, B + 9), (47, B)], fill=C("#fff0a0")); el(g, 50, B - 20 + b, 63, B - 9 + b, C("#f08030")); g.polygon([(61, B - 17 + b), (70, B - 13 + b), (61, B - 11 + b)], fill=C("#ffe07a")); g.line([(62, B - 13 + b), (68, B - 13 + b)], fill=C("#a86a1c"))
        [el(g, x, B - 26 + y + b, x + 6, B - 18 + y + b, C("#e8242e")) for x, y in ((47, 4), (50, 1), (54, 0), (58, 2))]; el(g, 59, B - 11 + b, 64, B - 3 + b, C("#e8242e")); mat(g, 57, B - 16 + b)
        g.polygon([(24, B + 7), (40, B + 5), (44, B + 11), (34, B + 16), (20, B + 14)], fill=C("#2f6a7a")); g.line([(22, B + 13), (36, B + 15)], fill=C("#8ff0c8"), width=2); g.line([(26, B + 10), (40, B + 10)], fill=C("#4aa8a0")); tham(g, 35, B - 1, "#3a4a9a", r=7, cao=9)
    con("ga", 72, 53, ga)

    def voi(g, f, B, D):
        c = C("#8f97b0"); d = dark(c); b = f; g.line([(8, B + 6), (4, B + 13 + f), (5, B + 18)], fill=d, width=2); bon_chan(g, f, 19, 50, B + 14, D, c, 10, "#e8e4d8", 4)
        el(g, 6, B, 40, B + 20, c); el(g, 28, B - 1, 60, B + 20, c); g.pieslice([8, B + 6, 58, B + 21], 10, 170, fill=d); el(g, 12, B + 1, 34, B + 8, lite(c, .3))
        P = [(70, B + 1 + b), (78, B + 1 + b), (83, B - 6 + b), (81, B - 14 + b), (87 - f, B - 20 + b)]; [g.line([p, q], fill=c, width=7 - i) for i, (p, q) in enumerate(zip(P, P[1:]))]; [el(g, x - 3 + i * .5, y - 3 + i * .5, x + 3 - i * .5, y + 3 - i * .5, c) for i, (x, y) in enumerate(P)]; [g.line([(80, y + b), (85, y - 1 + b)], fill=d) for y in (B - 3, B - 6, B - 9)]
        el(g, 48, B - 11 + b, 74, B + 13 + b, c); el(g, 54, B - 10 + b, 68, B - 3 + b, lite(c, .35))
        for i in range(9):                                                  # chin nga xoe quat
            a = math.radians(-24 + i * 16); x0, y0 = 66, B + 5 + b; q = lambda r, k: (x0 + math.cos(a + k) * r, y0 + math.sin(a + k) * r); g.line([q(8, .12), q(14, .14), q(20, 0)], fill=C("#fffbe8")); g.line([q(8, .2), q(13, .2)], fill=C("#fffbe8"))
        el(g, 60, B - 1 + b, 73, B + 11 + b, c); el(g, 45, B - 9 + b, 62, B + 11 + b, d); el(g, 46, B - 8 + b, 60, B + 9 + b, C("#c89aa8")); el(g, 44, B - 9 + b, 57, B + 9 + b, c); mat(g, 65, B - 2 + b); g.polygon([(58, B - 11 + b), (70, B - 10 + b), (66, B - 4 + b), (61, B - 4 + b)], fill=C("#c8322e")); el(g, 62, B - 10 + b, 66, B - 6 + b, V); tham(g, 38, B - 1, "#b02a3a", r=10, cao=15); [el(g, x, B + 7, x + 3, B + 10, V) for x in (30, 36, 42)]
    con("voi", 92, 54, voi)

    def ngua_(g, f, B, D, c, mong, bom, duoi, giap=False):
        b = f; d = dark(c); bon_chan(g, f, 18, 48, B + 9, D, c, 6, mong, 8); g.polygon([(9, B + 5), (17, B), (32, B + 1), (46, B - 1), (55, B + 3), (54, B + 11), (44, B + 14), (30, B + 11), (18, B + 13), (10, B + 10)], fill=c); g.polygon([(12, B + 11), (18, B + 13), (30, B + 11), (44, B + 14), (54, B + 11), (54, B + 7), (40, B + 10), (24, B + 9)], fill=d); el(g, 11, B + 1, 24, B + 7, lite(c, .35))
        g.polygon([(45, B + 6), (47, B - 1), (55, B - 15 + b), (63, B - 17 + b), (64, B - 8 + b), (57, B + 9)], fill=c); g.polygon([(57, B - 17 + b), (66, B - 17 + b), (76, B - 7 + b), (74, B - 3 + b), (67, B - 4 + b), (60, B - 7 + b)], fill=c); el(g, 70, B - 9 + b, 77, B - 3 + b, lite(c, .2)); g.polygon([(57, B - 16 + b), (57, B - 23 + b), (62, B - 17 + b)], fill=c); g.point((74, B - 7 + b), fill=INK); g.line([(70, B - 4 + b), (74, B - 4 + b)], fill=d)
        return b, d
    def ngua(g, f, B, D):
        c = C("#f4e4d4"); lua = ("#e8302a", "#ff6a2a", "#ffb03a")
        for i, (x, y) in enumerate(((0, B - 4), (-2, B + 4), (2, B + 11))): g.polygon([(13, B + 3), (x + 6, y - 2 + f * 2), (x, y + f * 3), (x + 5, y + 4 + f), (13, B + 9)], fill=C(lua[i]))
        b, d = ngua_(g, f, B, D, c, "#d84a2a", None, None)
        for i in range(9): t = i / 8; x, y = 58 - t * 15, B - 21 + t * 21 + b; g.polygon([(x + 3, y), (x - 9 - i % 2 * 4, y - 5 + (f * 3 if i % 2 else 0)), (x + 1, y + 6)], fill=C(lua[i % 3]))      # chin bom lua
        g.polygon([(60, B - 18 + b), (66, B - 22 + b), (66, B - 14 + b)], fill=C(lua[1])); mat(g, 65, B - 13 + b); g.line([(62, B - 8 + b), (71, B - 10 + b)], fill=C("#c8322e")); g.line([(68, B - 13 + b), (69, B - 4 + b)], fill=C("#c8322e")); tham(g, 38, B - 1, "#2f6ab0", r=8, cao=11)
    con("ngua", 78, 51, ngua)
    def sat(g, f, B, D):
        c = C("#7a86a0"); lua = ("#e8402a", "#ff8a2a", "#ffe07a"); [g.polygon([(12, B + 3), (x + 4, y - 3 + f), (x, y + f * 3), (x + 6, y + 4), (13, B + 8)], fill=C(q)) for x, y, q in ((0, B - 3, lua[0]), (1, B + 6, lua[1]), (5, B + 2, lua[2]))]
        b, d = ngua_(g, f, B, D, c, "#ff8a2a", None, None)
        for x in (15, 23, 48): g.line([(x, B + 2), (x - 1, B + 11)], fill=C("#4a5470")); [g.point((x + 2, y), fill=C("#dfe8f8")) for y in (B + 3, B + 6, B + 9)]
        g.polygon([(56, B - 18 + b), (66, B - 18 + b), (72, B - 11 + b), (62, B - 9 + b)], fill=C("#aeb9d0")); g.line([(58, B - 17 + b), (65, B - 17 + b)], fill=W); g.polygon([(47, B + 2), (55, B - 14 + b), (60, B - 8 + b), (55, B + 8)], fill=C("#8e9ab4")); [g.line([(49 + i * 2, B - i * 5 + b), (57 + i * 2, B + 2 - i * 5 + b)], fill=C("#4a5470")) for i in range(3)]
        for i in range(6): t = i / 5; x, y = 57 - t * 13, B - 20 + t * 18 + b; g.polygon([(x + 2, y), (x - 5 - i % 2 * 3, y - 6), (x - 2, y + 5)], fill=C("#c8d2e6" if i % 2 else "#4a5470"))
        el(g, 64, B - 14 + b, 68, B - 10 + b, C("#ff3a1a")); g.point((66, B - 12 + b), fill=V); [g.polygon([(74, B - 6 + b), (x, y + b), (x + 3, y + 5 + b), (74, B - 3 + b)], fill=C(q)) for x, y, q in ((88 - f * 3, B - 8, lua[0]), (85 + f * 3, B - 5, lua[1]), (81, B - 5, lua[2]))]      # phun lua
        tham(g, 41, B - 1, "#8a2430", r=8, cao=12)
    con("sat", 92, 52, sat)

    def ho(g, f, B, D):
        c = C("#f2f4fc"); d = C("#b4bcd8"); s = C("#2a3050"); b = f; P = [(12, B + 6), (4, B + 2), (1, B - 7 + f * 2), (6, B - 14 + f)]; [g.line([p, q], fill=c, width=5) for p, q in zip(P, P[1:])]; [g.line([p, (p[0] + 3, p[1] - 1)], fill=s, width=2) for p in ((2, B - 1), (1, B - 6 + f * 2), (4, B - 11 + f))]
        for x, dx, q, up in (((22, 5, d, 1), (48, -5, d, 1), (16, -7, c, 0), (54, 9, c, 0)) if f == 0 else ((22, -2, d, 0), (47, 4, d, 0), (17, 7, c, 1), (54, -5, c, 3))): chan(g, x, B + 7, D, q, dx, 7, "#dfe4f4", up); g.line([(x + dx * .5 - 3, B + 13), (x + dx * .5 + 2, B + 13)], fill=s)
        el(g, 9, B, 33, B + 14, c); el(g, 34, B - 2, 61, B + 14, c); g.rectangle([20, B, 48, B + 11], fill=c); g.pieslice([12, B + 3, 58, B + 14], 0, 180, fill=d)
        [g.polygon([(x, B), (x + 3, B), (x - 1, B + 9)], fill=s) for x in (14, 19, 49, 54)]; el(g, 51, B - 13 + b, 73, B + 7 + b, c); [el(g, x, B - 16 + b, x + 7, B - 9 + b, c) for x in (52, 63)]; [el(g, x + 2, B - 14 + b, x + 5, B - 11 + b, C("#f0a8b8")) for x in (52, 63)]; el(g, 62, B - 4 + b, 75, B + 6 + b, W); g.rectangle([71, B - 4 + b, 74, B - 2 + b], fill=C("#e87a90")); g.line([(67, B + 3 + b), (73, B + 2 + b)], fill=INK); g.polygon([(69, B + 3 + b), (71, B + 3 + b), (70, B + 6 + b)], fill=C("#fffbe0"))
        g.line([(61, B - 13 + b), (61, B - 9 + b)], fill=s, width=2); g.line([(58, B - 11 + b), (64, B - 11 + b)], fill=s); [g.line([(52, y + b), (57, y + 1 + b)], fill=s, width=2) for y in (B - 6, B - 2, B + 2)]; g.rectangle([64, B - 8 + b, 67, B - 5 + b], fill=C("#4ac8ff")); g.rectangle([66, B - 8 + b, 66, B - 5 + b], fill=INK); g.line([(63, B - 9 + b), (68, B - 8 + b)], fill=s); tham(g, 38, B - 1, "#3a4a8a", "#dfe8ff", r=8, cao=10)
    con("ho", 78, 41, ho)

    def rua(g, f, B, D):
        c = C("#e8a828"); da = C("#8aa850"); dd = dark(da); b = f; g.polygon([(8, B + 14), (0, B + 18 + f), (9, B + 18)], fill=da)
        for x, dx, q in (((17, -3, dd), (48, 3, dd), (22, 3, da), (52, -2, da)) if f == 0 else ((17, 2, dd), (48, -3, dd), (22, -3, da), (52, 4, da))): g.polygon([(x - 6, B + 14), (x + 6, B + 14), (x + 6 + dx, D), (x - 5 + dx, D)], fill=q); [g.point((x + dx + k, D), fill=C("#fff4d0")) for k in (-3, 0, 3)]
        g.polygon([(54, B + 16), (57, B + 7 + b), (63, B - 2 + b), (70, B + 1 + b), (66, B + 9 + b), (63, B + 18)], fill=da); el(g, 60, B - 7 + b, 76, B + 5 + b, da); el(g, 62, B - 6 + b, 71, B - 1 + b, lite(da, .35)); g.line([(69, B + 2 + b), (75, B + 1 + b)], fill=INK); mat(g, 69, B - 4 + b); g.polygon([(66, B + 4 + b), (72, B + 4 + b), (67, B + 11 + b)], fill=C("#f8f0d8")); g.polygon([(60, B - 6 + b), (56, B - 11 + b), (64, B - 7 + b)], fill=C("#fff0a0"))
        g.pieslice([5, B, 63, B + 34], 180, 360, fill=c); g.pieslice([5, B, 63, B + 34], 300, 360, fill=dark(c, .22)); g.pieslice([9, B + 1, 50, B + 22], 180, 290, fill=lite(c, .4)); l = C("#8a5a14")
        for x in (12, 26, 42, 56): g.line([(x, B + 5 + abs(x - 34) // 3), (x - (34 - x) // 6, B + 16)], fill=l)
        g.line([(17, B + 7), (51, B + 7)], fill=l); [g.polygon([(x - 5, B + 9), (x, B + 7), (x + 5, B + 9), (x + 5, B + 13), (x, B + 15), (x - 5, B + 13)], outline=l) for x in (20, 34, 48)]; g.rounded_rectangle([3, B + 15, 65, B + 19], 2, fill=C("#ffd86a")); g.line([(4, B + 18), (64, B + 18)], fill=C("#a8701c")); tham(g, 34, B - 1, "#2f7a6a", r=8, cao=9)
    con("rua", 78, 39, rua)

    def lan(g, f, B, D):
        c = C("#2fa898"); d = dark(c); b = f; lua = ("#ff6a3a", "#ffb03a", "#fff0a0")
        for x, y, q in ((0, B - 8, lua[0]), (3, B - 14, lua[1]), (6, B - 3, lua[0]), (8, B - 9, lua[2])): g.polygon([(15, B + 6), (x + 2, y + 9), (x, y + f * 3), (x + 7, y + 5), (18, B + 2)], fill=C(q))
        bon_chan(g, f, 18, 48, B + 9, D, c, 7, "#ffd86a", 7); [g.polygon([(x, D - 6), (x - 5, D - 9), (x - 2, D - 3)], fill=C(lua[1])) for x in ((14, 52) if f == 0 else (24, 46))]
        g.polygon([(9, B + 5), (17, B), (32, B + 1), (46, B - 2), (57, B + 3), (55, B + 11), (44, B + 14), (30, B + 12), (18, B + 14), (10, B + 10)], fill=c); g.polygon([(12, B + 11), (18, B + 14), (30, B + 12), (44, B + 14), (55, B + 10), (40, B + 10), (24, B + 9)], fill=C("#ffe0a0")); [g.arc([x, y, x + 5, y + 4], 20, 170, fill=lite(c, .5)) for y in (B + 2, B + 6, B + 9) for x in range(11 + int(y - B) % 4, 52, 6)]
        for x, y, q in ((42, B - 10, lua[0]), (40, B - 3, lua[1]), (46, B - 16, lua[1]), (45, B + 3, lua[0]), (49, B + 6, lua[1])): g.polygon([(60, y + 2 + b), (x, y + b + f), (x + 5, y + 7 + b), (59, y + 10)], fill=C(q))
        el(g, 51, B - 16 + b, 69, B + 1 + b, c); g.polygon([(62, B - 12 + b), (75, B - 7 + b), (77, B - 2 + b), (71, B + 3 + b), (60, B + 1 + b)], fill=c); el(g, 71, B - 9 + b, 78, B - 3 + b, C("#ffb03a")); g.point((76, B - 6 + b), fill=INK); g.polygon([(63, B - 1 + b), (75, B + b), (70, B + 3 + b), (63, B + 3 + b)], fill=C("#a8242e")); [g.polygon([(x, B - 1 + b), (x + 2, B - 1 + b), (x + 1, B + 2 + b)], fill=W) for x in (66, 70, 73)]
        g.line([(58, B - 15 + b), (54, B - 25 + b), (57, B - 31 + b)], fill=V, width=3); g.line([(55, B - 24 + b), (48, B - 27 + b)], fill=V, width=2); g.line([(62, B - 15 + b), (63, B - 23 + b)], fill=C("#d8a030"), width=2); g.rectangle([62, B - 11 + b, 66, B - 7 + b], fill=C("#fff8d0")); g.rectangle([64, B - 10 + b, 65, B - 8 + b], fill=INK); g.line([(60, B - 13 + b), (67, B - 12 + b)], fill=C(lua[0]), width=2); g.line([(72, B + 3 + b), (76, B + 9 + b)], fill=C(lua[2])); tham(g, 34, B - 1, "#b02a4a", r=8, cao=11)
    con("lan", 82, 61, lan)

    def phuong(g, f, B, D):
        do, cam, V2 = C("#e8342a"), C("#ff8a2a"), C("#ffd84a")
        for i, (x, y, q) in enumerate(((2, B + 21, do), (0, B + 13, cam), (4, B + 4, V2))): P = [(38, B + 9), (26, y - 2 + f * 2), (14, y + 3 - f), (x, y + f * 3)]; g.line(P, fill=q, width=5); g.line(P, fill=lite(q, .5)); el(g, x - 1, y - 4 + f * 3, x + 9, y + 5 + f * 3, q); el(g, x + 1, y - 2 + f * 3, x + 6, y + 3 + f * 3, C("#3ac8b0")); el(g, x + 3, y - 1 + f * 3, x + 5, y + 1 + f * 3, INK)
        def canh(dx, k, ds):
            s = -1 if f == 0 else 1
            for i in range(6): t = i / 5; x1, y1 = 50 + dx - 34 * t * .95 - 4, B + 6 + s * (27 - 17 * t) * k - (4 if s > 0 else 0); g.polygon([(56 + dx, B + 3), (x1, y1), (x1 + 7, y1 - s * -3 + 1), (46 + dx - t * 4, B + 11)], fill=C(ds[i % len(ds)]))
        canh(9, .92, ("#a8242a", "#c8442a")); el(g, 32, B, 62, B + 17, do); g.pieslice([36, B + 3, 62, B + 18], 0, 170, fill=V2); g.polygon([(55, B + 7), (60, B - 8 + f), (69, B - 12 + f), (71, B - 5 + f), (65, B + 8)], fill=do); g.polygon([(60, B + 8), (64, B - 4 + f), (70, B - 6 + f), (66, B + 7)], fill=V2); el(g, 62, B - 17 + f, 75, B - 5 + f, cam); g.polygon([(74, B - 13 + f), (83, B - 9 + f), (74, B - 7 + f)], fill=V2); mat(g, 69, B - 13 + f)
        [(g.line([(66, B - 16 + f), (x, y + f)], fill=q, width=2), el(g, x - 2, y - 2 + f, x + 2, y + 2 + f, C("#3ac8b0"))) for x, y, q in ((57, B - 21, do), (62, B - 25, V2), (68, B - 24, cam))]; canh(0, 1.0, ("#ffd84a", "#ff8a2a", "#e8342a")); g.line([(48, B + 17), (42, B + 22)], fill=V2, width=2); g.line([(52, B + 17), (47, B + 23)], fill=V2, width=2); tham(g, 48, B - 1, "#7a2a6a", r=7, cao=8)
    con("phuong", 96, 69, phuong)

    def rong(g, f, B, D):                                                   # rong vang than dai uon ba khuc, moi khuc mot vay lung
        c = C("#ffc42e"); d = dark(c, .3); bg = C("#fff0b8"); n = 64; pts = []
        for i in range(n + 1):
            t = i / n; x = 6 + t * 82; y = B + 9 + 10 * math.sin(t * 9.6 + 1.15 + f * .55) * (1 - .75 * math.exp(-((t - .5) / .17) ** 2)) * (.5 + .6 * abs(t - .5) * 2) + (t < .5) * (.5 - t) * -6; pts.append((x, y, 2.2 + 6.2 * math.sin(math.pi * min(1, t * .8 + .1))))
        for i, (x, y, r) in enumerate(pts):
            if i % 4 == 0: g.polygon([(x - 3, y - r + 2), (x - 3 - (1 - f) * 2, y - r - 5), (x + 3, y - r + 1)], fill=C("#e8452a"))
        for x, dx in ((26, -5 + f * 7), (66, 6 - f * 7)): yy = pts[int((x - 6) / 82 * n)][1]; g.line([(x, yy + 3), (x + dx, yy + 12), (x + dx + 4, yy + 16)], fill=d, width=4); [g.line([(x + dx + 4, yy + 16), (x + dx + 4 + q, yy + 19)], fill=C("#fff8e0"), width=2) for q in (-3, 1, 5)]
        [el(g, x - r, y - r, x + r, y + r, d) for x, y, r in pts]; [el(g, x - r, y - r, x + r - 1, y + r - 2.5, c) for x, y, r in pts]; [g.line([(x - 1, y + r - 3), (x + 1, y + r - 1)], fill=bg, width=2) for i, (x, y, r) in enumerate(pts) if i % 2 == 0]
        [g.arc([x - 3, y - r + 2, x + 3, y - r + 7], 200, 340, fill=C("#fff6b0")) for i, (x, y, r) in enumerate(pts) if i % 5 == 2]; [g.arc([x - 2, y - 1, x + 3, y + 4], 20, 160, fill=C("#d88a1a")) for i, (x, y, r) in enumerate(pts) if i % 5 == 0 and i > 8]
        x, y, _ = pts[0]; [g.polygon([(x + 4, y + 2), (x - 6 + k, y - 9 + j + f * 2), (x + 2, y - 3)], fill=C(q)) for k, j, q in ((0, 0, "#e8452a"), (4, -4, "#ff8a2a"), (0, 9, "#ff8a2a"))]
        x, y, _ = pts[-1]; y -= 4; y = min(max(y, B - 4), B + 7); [g.polygon([(x + 4, y - 5 + j), (x - 13 + k, y - 11 + j + f), (x - 5, y - 2 + j)], fill=C(q)) for k, j, q in ((0, 0, "#e8452a"), (4, -6, "#ff8a2a"), (0, 7, "#ff8a2a"), (5, 13, "#e8452a"))]
        el(g, x - 6, y - 10, x + 11, y + 7, c); g.polygon([(x + 3, y - 7), (x + 17, y - 5), (x + 21, y - 1), (x + 19, y + 3), (x + 4, y + 3)], fill=c); g.polygon([(x + 5, y + 3), (x + 18, y + 3), (x + 14, y + 8 + f), (x + 4, y + 8)], fill=C("#a8242e")); g.polygon([(x + 3, y + 6), (x + 14, y + 8 + f), (x + 12, y + 11 + f), (x + 2, y + 9)], fill=c); [g.polygon([(x + k, y + 3), (x + k + 2, y + 3), (x + k + 1, y + 6)], fill=W) for k in (7, 11, 15)]; el(g, x + 16, y - 7, x + 21, y - 2, lite(c, .4)); g.point((x + 19, y - 4), fill=INK)
        g.line([(x + 1, y - 9), (x - 5, y - 17), (x - 12, y - 19)], fill=C("#fff4d0"), width=3); g.line([(x - 4, y - 16), (x - 4, y - 22)], fill=C("#fff4d0"), width=2); g.rectangle([x + 5, y - 6, x + 9, y - 3], fill=W); g.rectangle([x + 7, y - 6, x + 8, y - 3], fill=C("#c8202a")); g.line([(x + 3, y - 8), (x + 10, y - 7)], fill=C("#e8452a"), width=2); g.line([(x + 18, y), (x + 23, y + 5), (x + 20, y + 13 - f * 2)], fill=C("#e8452a")); g.line([(x + 4, y + 10), (x + 3, y + 16), (x + 8, y + 17)], fill=C("#fff4d0"), width=2); tham(g, 56, B - 1, "#c8202a", r=8, cao=12)
    con("rong", 112, 62, rong)
