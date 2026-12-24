"""Hinh va ban do chuong 9: Tien va Than. ve.py goi hinh(g) roi ban_do(g); g = globals() cua ve.py."""
import math, random
import numpy as np
from PIL import Image, ImageDraw


def _nhap(g): globals().update({k: v for k, v in g.items() if not k.startswith("__") and k not in ("hinh", "ban_do")})


def hinh(g0):
    _nhap(g0)
    W9 = C("#fffaf0")

    def two(n, w, h, f, foot=None):
        fr = []
        for i in range(2): im, g = new(w, h); g._image = im; f(g, i); fr.append(outline(im))
        save(n, sheet(fr), 2, foot=foot)

    def held(n, f0):
        im = Image.open(f"{OUT}/{n}.png"); fr = []
        for r in range(3):
            for c in range(4):
                q = im.crop((c * 22, r * 28, c * 22 + 22, r * 28 + 28)); f0(ImageDraw.Draw(q), r, c % 2, 19 if r != 1 else 17); fr.append(outline(q))
        save(n, sheet(fr, 3), 4, 3)

    def one(n, w, h, f, foot=None): im, g = new(w, h); g._image = im; f(g); save(n, outline(im), foot=foot)

    human("mato", "#1a1622", "#c8323a", "#8a2434", trim="#ffd86a", bun=True, skirt=True, skin="#f4d4b8", scarf="#ffd86a")
    human("natra", "#1a1622", "#f0563a", "#f8b8c4", trim="#8fd07a", bun=True, skin="#f8d8c0", scarf="#e83a3a")
    human("ngokhong", "#a8642c", "#e8b83a", "#b8402c", trim="#c8322e", skin="#e8a878", hat="#e8c04a", scarf="#c8322e")
    human("dongtan", "#1e1a28", "#e8ecf4", "#6a86b0", trim="#4a6aa0", beard="#2a2438", hat="#3a4a70", skirt=True, skin="#ecc8a0")
    human("khuongtn", "#f0eef4", "#8a9a86", "#5a6a62", trim="#d8d0a8", beard="#f4f2f8", hat="#c8b078", skirt=True, skin="#e0b48c")
    human("tramhuong", "#2a2030", "#4a9a6a", "#38584a", trim="#ffd86a", bun=True, skin="#ecbc90", armor="#8a6a3a")
    human("thietquai", "#3a3038", "#7a6248", "#54443a", trim="#c89a4a", beard="#3a3038", skin="#a8704c", hat="#c8a04a")
    human("vuongmau", "#1e1826", "#f0c04a", "#b8425a", trim="#fff0b0", bun=True, skirt=True, skin="#fae0cc", scarf="#e85a7a", hat="#ffd86a")
    human("laodo", "#b8b2c4", "#332e44", "#231f30", trim="#c8b88a", beard="#c4becc", skin="#b8a8a4", hat="#4a4458", skirt=True)
    human("quysai", "#17141f", "#3f5470", "#2a3850", trim="#8fd8e8", hat="#17141f", skirt=True, skin="#9ab8b8")

    def lamp(g, r, b, x): g.line([(x, 9 + b), (x, 14 + b)], fill=C("#8a5a34")); el(g, x - 3, 14 + b, x + 2, 21 + b, C("#ff7a4a")); g.point((x, 17 + b), fill=C("#fff8d8"))
    held("mato", lamp); held("quysai", lambda g, r, b, x: (g.line([(x, 9 + b), (x, 14 + b)], fill=C("#8a8aa0")), el(g, x - 3, 14 + b, x + 2, 20 + b, C("#9ff0ff"))))
    held("natra", lambda g, r, b, x: (g.line([(x, 25), (x, 5 + b)], fill=C("#c8a04a")), g.polygon([(x - 1, 6 + b), (x, 1 + b), (x + 1, 6 + b)], fill=C("#ffb04a")), g.arc([1, 11 + b, 8, 18 + b], 0, 360, fill=C("#ffd84a"), width=1)))
    held("ngokhong", lambda g, r, b, x: (g.line([(x, 26), (x, 4 + b)], fill=C("#b8322a"), width=2), g.line([(x, 26), (x, 24)], fill=C("#ffd84a"), width=2), g.line([(x, 6 + b), (x, 4 + b)], fill=C("#ffd84a"), width=2)))
    held("dongtan", lambda g, r, b, x: (g.line([(x, 20), (x, 5 + b)], fill=C("#e8f2ff")), g.line([(x - 2, 19), (x + 1, 19)], fill=C("#f0c050"))))
    held("khuongtn", lambda g, r, b, x: (g.line([(x, 22), (x, 2 + b)], fill=C("#b8904a")), g.line([(x, 2 + b), (x - 1 if x > 18 else x + 2, 12)], fill=W9)))
    held("tramhuong", lambda g, r, b, x: (g.line([(x, 24), (x, 6 + b)], fill=C("#8a5a34")), g.polygon([(x - 4, 5 + b), (x, 4 + b), (x, 11 + b), (x - 4, 12 + b)], fill=C("#d8e4f0"))))
    held("thietquai", lambda g, r, b, x: (g.line([(x, 25), (x, 9 + b)], fill=C("#8a8a98"), width=2), g.line([(x - 2, 9 + b), (x + 1, 9 + b)], fill=C("#8a8a98"), width=2), el(g, 2, 14 + b, 7, 20 + b, C("#e0a040"))))
    held("laodo", lambda g, r, b, x: (g.rectangle([x - 4, 13 + b, x + 1, 19 + b], fill=C("#efe4c4")), g.line([(x - 3, 15 + b), (x, 15 + b)], fill=INK), g.line([(x - 3, 17 + b), (x - 2, 17 + b)], fill=INK)))

    # ---------- quai ----------
    def magio(g, f):                                                # ma gio bien: luon gio cuon co mat va mieng thoi
        c = C("#a8c4e0"); [g.arc([x, y, x + a, y + a * .7], 200 + f * 20, 520, fill=mix(c, C("#5a6a9a"), k), width=4) for x, y, a, k in ((1, 14, 26, .5), (4, 8, 22, .25), (6, 2, 18, 0))]
        el(g, 7, 3, 24, 18, c); el(g, 10, 4, 19, 10, lite(c, .4)); eyes(g, [(12, 9), (20, 9)], 1); el(g, 14, 12, 19, 16 + f, C("#2a3454")); g.polygon([(9, 24), (20, 24), (14, 31 - f)], fill=mix(c, C("#5a6a9a"), .5))
    two("magio", 30, 33, magio)
    def cuatuong(g, f):                                             # cua tuong Long Cung: mai do, hai cang lon
        c = C("#d8563a"); [g.line([(x, 20), (x + s * 6, 27 - f * (i % 2))], fill=dark(c), width=2) for i, (x, s) in enumerate(((8, -1), (12, -1), (22, 1), (26, 1)))]
        [g.line([(x, 17), (x + s * 6, 9 + f * 2)], fill=c, width=3) for x, s in ((8, -1), (26, 1))]; el(g, -1, 2 + f * 2, 10, 12 + f * 2, lite(c, .15)); el(g, 24, 2 + f * 2, 35, 12 + f * 2, lite(c, .15)); g.polygon([(4, 1 + f * 2), (6, 7 + f * 2), (9, 2 + f * 2)], fill=(0, 0, 0, 0)); g.polygon([(27, 2 + f * 2), (29, 7 + f * 2), (31, 1 + f * 2)], fill=(0, 0, 0, 0))
        el(g, 5, 11, 29, 25, c); el(g, 8, 12, 25, 18, lite(c, .3)); g.line([(13, 12), (12, 7)], fill=c, width=2); g.line([(21, 12), (22, 7)], fill=c, width=2); eyes(g, [(12, 7), (22, 7)], 1); g.arc([13, 17, 21, 23], 10, 170, fill=INK); g.polygon([(14, 11), (17, 5), (20, 11)], fill=C("#ffd84a"))
    two("cuatuong", 36, 30, cuatuong)
    def khilong(g, f):                                              # khi long: ban sao tu mot soi long
        c = C("#d8a04a"); g.arc([-6, 8, 10, 26], 60, 250, fill=c, width=2); [g.rectangle([x, 24, x + 3, 29 - k], fill=dark(c)) for x, k in ((9, f * 2), (16, 2 - f * 2))]; el(g, 7, 13, 21, 27, c); g.rectangle([9, 18, 19, 22], fill=C("#b8402c")); el(g, 6, 1, 22, 16, c); el(g, 3, 5, 8, 11, lite(c)); el(g, 20, 5, 25, 11, lite(c)); el(g, 9, 5, 19, 15, C("#f4cc9c")); eyes(g, [(11, 9), (17, 9)], 1); g.line([(12, 13), (16, 13)], fill=INK)
        g.line([(22, 26 - f * 4), (28, 6 + f * 5)], fill=C("#b8322a"), width=2); g.line([(20, 18), (25, 17 + f)], fill=c, width=3)
    two("khilong", 31, 31, khilong)
    def thienbinh(g, f):                                            # thien binh gi: ao giap rong, mu sat, ben trong la may
        c = C("#8a93a8"); [g.rectangle([x, 26, x + 4, 32 - k], fill=dark(c, .4)) for x, k in ((9, f * 2), (17, 2 - f * 2))]; g.polygon([(7, 14), (23, 14), (25, 27), (5, 27)], fill=c); g.rectangle([9, 16, 21, 22], fill=C("#b88a4a")); [g.line([(x, 23), (x, 27)], fill=dark(c)) for x in (9, 13, 17, 21)]; el(g, 7, 2, 23, 17, c); g.rectangle([9, 8, 21, 14], fill=C("#dfe8f8")); eyes(g, [(12, 10), (18, 10)], 1); g.polygon([(13, 3), (15, -4), (18, 3)], fill=C("#c8323a")); g.point([(8, 18), (22, 24), (10, 5), (20, 25)], fill=C("#b0643a"))
        g.line([(27, 31), (27, 5 + f)], fill=C("#8a5a34"), width=2); g.polygon([(25, 6 + f), (27, 0 + f), (29, 6 + f)], fill=C("#e8eef8"))
    two("thienbinh", 32, 35, thienbinh)
    def dodang(g, f):                                               # chuyen do dang: trang giay rach thanh hinh nguoi, chu bo lung
        c = C("#e8dcc0"); g.polygon([(6, 3), (20, 1), (23, 14), (21, 28 - f), (17, 24), (13, 30 - f * 2), (9, 25), (4, 29 - f)], fill=c); g.polygon([(18, 2), (20, 1), (23, 14), (21, 27), (18, 24)], fill=dark(c, .2)); [g.line([(8, y), (x, y)], fill=C("#8a7a68")) for y, x in ((15, 18), (18, 15), (21, 11))]; el(g, 8, 6, 12, 11, INK); el(g, 15, 6, 19, 11, INK); g.point([(10, 7), (17, 7)], fill=C("#ffb03a")); g.line([(4, 15), (0, 11 + f * 5)], fill=c, width=2); g.line([(23, 14), (28, 10 + f * 5)], fill=c, width=2); g.line([(12, 13), (13, 13)], fill=INK)
    two("dodang", 29, 32, dodang)

    # ---------- do vat ----------
    def thuyenchai(g, f):
        w = C("#8a5a34"); g.polygon([(1, 16), (8, 24), (30, 24), (38, 14), (31, 19), (9, 19)], fill=w); g.line([(3, 17), (9, 20), (30, 20), (36, 15)], fill=lite(w, .4)); g.line([(20, 19), (20, 1)], fill=dark(w)); g.polygon([(21, 2), (32 - f * 2, 9), (21, 16)], fill=C("#e8d8b0")); g.polygon([(19, 3), (9 + f, 10), (19, 16)], fill=C("#d0b888")); el(g, 12, 12, 17, 17, C("#ecbc90")); g.polygon([(9, 13), (14, 8), (20, 13)], fill=C("#d8b868"))
    two("thuyenchai", 40, 26, thuyenchai)
    one("dangam", 34, 26, lambda g: (g.polygon([(1, 25), (5, 12), (12, 15), (16, 2), (23, 10), (27, 8), (33, 25)], fill=C("#5a6078")), g.polygon([(16, 2), (18, 14), (14, 24), (8, 24), (12, 15)], fill=C("#7a829c")), g.line([(0, 24), (33, 24)], fill=C("#d8eefc"), width=2)))
    def thapden(g):
        g.polygon([(14, 88), (18, 34), (36, 34), (41, 88)], fill=C("#b8b0a8")); g.polygon([(30, 34), (36, 34), (41, 88), (32, 88)], fill=C("#8e8690")); [g.line([(17 - (y - 40) // 16, y), (37 + (y - 40) // 16, y)], fill=C("#8a828a")) for y in range(44, 88, 9)]; g.rectangle([23, 72, 31, 88], fill=C("#4a3430")); g.rectangle([12, 30, 42, 35], fill=C("#7a4a34"))
        g.rectangle([17, 14, 37, 30], fill=C("#ffd86a")); g.rectangle([22, 17, 32, 28], fill=C("#fff8d0")); [g.line([(x, 14), (x, 30)], fill=C("#7a3a2a"), width=2) for x in (17, 27, 37)]; g.polygon([(8, 15), (27, 1), (46, 15)], fill=C("#a83a34"))
    one("thapden", 55, 90, thapden, foot=[28, 10])
    one("gianluoi", 58, 36, lambda g: ([g.line([(x, 4), (x, 35)], fill=C("#7a5a3a"), width=2) for x in (4, 28, 53)], g.line([(3, 6), (54, 6)], fill=C("#7a5a3a"), width=2), [g.line([(5 + i * 6, 7), (5 + i * 6 - 4 + 8 * (i % 2), 27)], fill=C("#d8ceb0")) for i in range(9)], [g.line([(4, y), (54, y + 2)], fill=C("#c8bea0")) for y in (12, 18, 24)]), foot=[48, 5])
    # sen: ngo, la, hoa va dai sen
    one("ngosen", 20, 16, lambda g: ([el(g, x, y, x + 8, y + 7, C("#f4e4c8")) for x, y in ((0, 6), (6, 3), (11, 7))], [g.point((x, y), fill=C("#a88a6a")) for x, y in ((3, 9), (10, 6), (15, 10))]))
    one("lasen", 24, 16, lambda g: (el(g, 1, 2, 22, 15, C("#4a9a5a")), el(g, 4, 3, 16, 9, C("#6ab86a")), [g.line([(12, 8), (x, y)], fill=C("#2f6a4a")) for x, y in ((2, 8), (21, 8), (12, 3), (12, 14), (5, 12), (19, 12))]))
    one("hoasen", 22, 18, lambda g: ([g.polygon([(11, 16), (11 + a, 1 + abs(a) // 2), (11 + a // 2 + 4, 14)], fill=C(k)) for a, k in ((-9, "#f08ab0"), (9, "#f08ab0"), (-5, "#f8b0c8"), (5, "#f8b0c8"), (0, "#ffd8e4"))], el(g, 8, 11, 14, 15, C("#ffe06a"))))
    def daisen(g):
        el(g, 0, 14, 49, 30, C("#3f8a5a")); el(g, 5, 13, 44, 25, C("#5aa86a")); [g.polygon([(25 + a, 22), (25 + a - 6, 10), (25 + a, 4 + abs(a) // 5), (25 + a + 6, 10)], fill=C("#f8b0c8" if i % 2 else "#f08ab0")) for i, a in enumerate((-18, 18, -11, 11, -4, 4))]; el(g, 12, 13, 37, 22, C("#ffe9a8"))
    one("daisen", 50, 31, daisen)
    def nguhanh(g):                                                 # nui Ngu Hanh: nam ngon tay da
        r = random.Random(3); st = C("#8a7a78")
        for i, (x, w, y) in enumerate(((6, 34, 66), (44, 36, 24), (84, 38, 6), (126, 36, 22), (166, 32, 52))):
            c = mix(st, C("#b08a60"), .12 * i); g.rounded_rectangle([x, y, x + w, 150], 15, fill=c); g.rounded_rectangle([x + w - 11, y + 5, x + w, 150], 6, fill=dark(c)); g.line([(x + 6, y + 14), (x + 6, 130)], fill=lite(c, .3), width=2); [g.line([(x + 5, yy), (x + w - 5, yy + 2)], fill=dark(c, .3)) for yy in (y + 34, y + 38, y + 74)]
            [el(g, x + r.randint(0, w - 10), y + r.randint(6, 90), x + r.randint(8, w), y + r.randint(96, 104) - 90 + r.randint(0, 80), C("#5f8a56")) for _ in range(0)]
        g.polygon([(0, 159), (8, 112), (60, 100), (150, 100), (196, 116), (203, 159)], fill=st); g.polygon([(110, 159), (150, 100), (196, 116), (203, 159)], fill=dark(st)); [g.line([(x, 112 + r.randint(0, 14)), (x + r.randint(-8, 8), 150)], fill=dark(st, .3)) for x in range(18, 190, 15)]
        [el(g, x, y, x + a, y + a * .5, C("#6a9a5a")) for x, y, a in ((6, 60, 26), (50, 20, 22), (92, 2, 24), (132, 18, 20), (170, 48, 22), (20, 106, 40), (140, 104, 44))]
        el(g, 82, 124, 122, 172, C("#2a2026")); g.rectangle([92, 104, 110, 122], fill=C("#f0d060")); [g.line([(95, y), (107, y)], fill=C("#b8322a"), width=2) for y in (108, 113, 118)]      # khe da va la bua
    one("nguhanh", 204, 160, nguhanh, foot=[190, 46])
    one("chotda", 32, 42, lambda g: (g.polygon([(3, 41), (5, 10), (15, 1), (26, 9), (29, 41)], fill=C("#7a7688")), g.polygon([(18, 3), (26, 9), (29, 41), (20, 41)], fill=C("#5a566a")), g.rectangle([9, 14, 21, 32], fill=C("#f0d060")), [g.line([(12, y), (18, y)], fill=C("#b8322a"), width=2) for y in (18, 23, 28)]))
    one("chotvo", 34, 16, lambda g: [g.polygon([(x, 15), (x + 3, y), (x + 10, y + 3), (x + 11, 15)], fill=C(k)) for x, y, k in ((0, 6, "#7a7688"), (11, 2, "#6a667a"), (22, 7, "#5a566a"))])
    def quanke(g):
        w = C("#a8744a"); g.rectangle([10, 34, 92, 74], fill=C("#d8c49a")); [g.rectangle([x, 34, x + 3, 76], fill=w) for x in (10, 40, 66, 90)]; g.rectangle([44, 46, 65, 74], fill=C("#4a3430")); g.rectangle([16, 44, 36, 58], fill=C("#ffd88a")); [g.line([(x, 44), (x, 58)], fill=w) for x in (21, 26, 31)]; g.polygon([(0, 38), (16, 8), (88, 8), (103, 38), (92, 34), (10, 34)], fill=C("#b89a54")); [g.line([(x, 10), (x + (x - 52) * .3, 34)], fill=C("#8a6e38")) for x in range(18, 90, 7)]
        el(g, 70, 58, 88, 74, C("#3a3444")); g.rectangle([68, 57, 90, 60], fill=C("#5a5468")); el(g, 72, 72, 86, 79, C("#ff8a3a")); g.line([(97, 30), (97, 56)], fill=w); g.rectangle([92, 36, 103, 52], fill=C("#c8322e")); g.line([(97, 39), (97, 49)], fill=C("#ffe07a"), width=2)
    one("quanke", 106, 80, quanke, foot=[88, 28])
    def daotien(g):                                                 # cay dao tien: hoa day va qua to
        r = random.Random(17); tr = C("#6a4438"); g.polygon([(28, 73), (31, 46), (20, 32), (26, 28), (35, 40), (46, 26), (51, 30), (39, 46), (41, 73)], fill=tr)
        [el(g, x, y, x + a, y + a * .66, C(k)) for x, y, a, k in ((2, 14, 32, "#d86a94"), (32, 10, 34, "#d06090"), (14, 0, 38, "#f08ab0"), (20, 14, 30, "#f8a8c4"))]; [el(g, x, y, x + 3, y + 2, C("#ffe0ea")) for x, y in ((r.randint(6, 58), r.randint(4, 32)) for _ in range(34))]
        [(el(g, x, y, x + 8, y + 8, C("#ffb070")), el(g, x + 1, y + 1, x + 5, y + 5, C("#ffd8a0"))) for x, y in ((12, 26), (30, 30), (48, 24), (36, 14))]
    one("daotien", 68, 75, daotien, foot=[14, 8])
    def lua9(g, f): g.polygon([(3, 12), (8 - f, 0), (14, 12), (12, 19), (5, 19)], fill=C("#5ab8f0")); g.polygon([(5, 14), (8 + f, 6), (12, 14), (10, 18), (7, 18)], fill=C("#dff8ff"))
    two("hondom", 17, 20, lua9)
    one("xacmay", 34, 20, lambda g: (el(g, 0, 11, 33, 20, C("#7a6a50")), g.rectangle([10, 7, 29, 15], fill=C("#7a6248")), el(g, 1, 4, 12, 15, C("#a8704c")), g.rectangle([2, 4, 11, 7], fill=C("#3a3038")), g.line([(4, 10), (6, 10)], fill=INK), g.line([(12, 18), (32, 4)], fill=C("#8a8a98"), width=2)))
    one("bep9", 30, 24, lambda g: ([el(g, x, 13, x + 9, 22, C("#7a7484")) for x in (0, 10, 20)], g.polygon([(7, 17), (10, 5), (14, 10), (16, 0), (20, 10), (23, 17)], fill=C("#ff8a3a")), g.polygon([(11, 17), (15, 6), (19, 17)], fill=C("#ffe07a"))))


def ban_do(g0):
    _nhap(g0)
    CAT = ("#c8b078", "#d6c08a", "#e2ce9c")

    def benden():
        m = Map("benden", "Bến Đèn", 1200, 720, 401); m.ground(("#4a7a62", "#568a6c", "#649a76", "#78ac84")); dem_troi(m, .3); m.tufts(1500, "#345a58", "#94c49a")
        P = [(0, 480), (240, 480), (440, 440), (640, 420), (860, 440), (1000, 490), (1200, 490)]; m.path(P, 12, ("#9a8468", "#aa9474", "#b8a282"), "#6a5a50")
        bo = 368 + 5 * np.sin(m.X / 60) + m.e * .25; cat = (m.Y > bo) & (m.Y < bo + 34); m.paint(cat, tuple("#%02x%02x%02x" % tuple(int(v * .82) for v in C(c)[:3]) for c in CAT)); m.water(m.Y < bo)
        sea = m.Y < bo; m.a[sea] = (m.a[sea] * .66 + np.array([24, 34, 92]) * .34).astype("uint8")
        for i in range(54): x = m.rnd.randrange(20, 1150); y = m.rnd.randrange(20, 350); m.a[y, x:x + 14] = C("#9cc8e8")[:3]
        m.da = [[470, 262], [560, 318], [640, 256], [722, 316], [812, 264]]
        m.spots = {"mato": [560, 424], "ruong1": [1080, 640], "ruong2": [120, 640]}
        m.packs = [{"pos": [300, 610], "min": 47, "waves": [["magio", "magio"], ["magio", "cuatuong", "magio"]]}, {"pos": [900, 600], "min": 47, "waves": [["cuatuong", "cuatuong"], ["cuatuong", "magio", "cuatuong"]]}]
        m.exit("trangvuong", [0, 435, 14, 90], [1130, 410], [70, 480], "Trang Họ Vương"); m.exit("damsen", [1186, 445, 14, 90], [70, 340], [1130, 490], "Đầm Sen"); _vien(m, ("l", 435, 525), ("r", 445, 535))
        [m.prop("dangam", x, y + 10) for x, y in m.da]; m.prop("thapden", 360, 400); m.prop("gianluoi", 1010, 430); m.prop("gianluoi", 180, 430); m.prop("nha2", 470, 580); m.prop("nha2", 690, 590); [m.prop("thuyenchai", x, y) for x, y in ((250, 330), (960, 336))]
        ok = _xa(m, (m.line(P) > 40) & (m.Y > 500), [(1080, 640, 40), (120, 640, 40), (300, 610, 66), (900, 600, 66), (470, 560, 70), (690, 570, 70)]); ok = thoang(m, ok, (P,), 60); m.scatter(["dua", "kho1d", "bui", "da2", "cay2d", "dua"], 34, 48, ok); m.done([70, 480])

    def damsen():
        m = Map("damsen", "Đầm Sen", 1240, 720, 411); m.ground(("#5a9a68", "#68a870", "#78b67a", "#90c68a")); m.tufts(2000, "#3f7a56", "#c0e8a8"); P = [(0, 340), (300, 335), (640, 335), (930, 335), (1240, 340)]; Q = [(930, 335), (1000, 430), (1010, 500)]; c = ("#c0a47c", "#ccb28a", "#d8c098"); m.path(P, 13, c, "#8a7252"); m.path(Q, 9, c, "#8a7252")
        h1 = np.hypot((m.X - 640) / 3.3, m.Y - 128) + m.e * .6; h2 = np.hypot((m.X - 620) / 3.2, m.Y - 550) + m.e * .6; h3 = np.hypot((m.X - 1040) / 1.8, m.Y - 620) + m.e * .5; m.water((h1 < 88) | (h2 < 96) | (h3 < 80))
        m.sen = [[470, 262], [640, 268], [810, 262], [470, 412], [640, 420], [810, 412]]; m.spots = {"natra": [640, 335], "khuongtn": [1040, 500], "ruong1": [120, 120], "ruong2": [140, 610]}
        m.packs = [{"pos": [240, 190], "min": 48, "waves": [["cuatuong", "cuatuong"], ["cuatuong", "magio", "cuatuong"]]}, {"pos": [1070, 180], "min": 48, "waves": [["cuatuong", "magio", "magio"], ["cuatuong", "cuatuong", "magio"]]}]
        m.exit("benden", [0, 295, 14, 90], [1130, 490], [70, 340], "Bến Đèn"); m.exit("nuida", [1226, 295, 14, 90], [70, 400], [1170, 340], "Ngũ Hành Sơn"); _vien(m, ("l", 295, 385), ("r", 295, 385))
        r = m.rnd
        for hx, hy, a, b, n in ((640, 128, 270, 62, 26), (620, 550, 280, 70, 26), (1040, 630, 120, 50, 9)):
            for _ in range(n): an = r.random() * 6.28; q = math.sqrt(r.random()); m.stamp(r.choice(("lasen", "lasen", "hoasen")), hx + math.cos(an) * a * q * .9 - 12, hy + math.sin(an) * b * q * .85 - 8)
        [m.prop("senho", x, y) for x, y in ((520, 130), (760, 118), (480, 560), (740, 556))]
        ok = _xa(m, (np.minimum(m.line(P), m.line(Q)) > 42) & (h1 > 108) & (h2 > 116) & (h3 > 98) & ~((np.abs(m.X - 640) < 270) & (np.abs(m.Y - 335) < 140)) & ~((np.abs(m.X - 1040) < 130) & (np.abs(m.Y - 500) < 80)), [(120, 120, 40), (140, 610, 40), (240, 190, 66), (1070, 180, 66)])
        ok = thoang(m, ok, (P, Q), 66); m.flowers(70, ok); m.scatter(["lieuho", "cay1", "da2", "nhu1", "bui", "lieuho"], 44, 48, ok); m.done([70, 340])

    def nuida():
        m = Map("nuida", "Ngũ Hành Sơn", 1240, 760, 421); m.ground(("#8a7a62", "#988870", "#a8987e", "#b8aa90")); m.tufts(1500, "#6a6a4a", "#c8c08a"); P = [(0, 400), (260, 400), (430, 440), (620, 450), (820, 440), (1000, 400), (1240, 400)]; Q = [(820, 440), (930, 540), (1000, 580)]; c = ("#a89a8a", "#b8aa98", "#c8baa6"); m.path(P, 12, c, "#6a5e54"); m.path(Q, 9, c, "#6a5e54")
        tay = np.maximum(np.abs(m.X - 620) / 1.95, np.abs(m.Y - 366)) + m.e * .5; m.paint(tay < 104, ("#c0a88a", "#ccb698", "#d8c4a6"));
        for k in range(3): v = np.abs(np.hypot((m.X - 620) / 1.7, m.Y - 250 - k * 10) - 92 - k * 34) ; m.a[(v < 1.3) & (tay < 100)] = C("#8a7058")[:3]      # duong chi tay
        san = np.hypot((m.X - 1000) / 1.6, m.Y - 580) + m.e; m.paint(san < 104, ("#8e8a90", "#9c98a0", "#aaa6b0"))
        m.ngon = [[440, 420], [510, 330], [620, 300], [730, 330], [800, 420]]; m.chot = [[880, 590], [1010, 510], [1120, 610]]
        m.spots = {"ngokhong": [620, 246], "tramhuong": [980, 600], "ruong1": [1130, 130], "ruong2": [130, 660]}
        m.packs = [{"pos": [250, 230], "min": 49, "waves": [["khilong", "khilong"], ["khilong", "thienbinh", "khilong"]]}, {"pos": [470, 620], "min": 49, "waves": [["thienbinh", "thienbinh"], ["thienbinh", "khilong", "thienbinh"]]}]
        m.exit("damsen", [0, 355, 14, 90], [1170, 340], [70, 400], "Đầm Sen"); m.exit("vuondao", [1226, 355, 14, 90], [70, 420], [1170, 400], "Vườn Đào"); _vien(m, ("l", 355, 445), ("r", 355, 445))
        m.prop("nguhanh", 620, 226); [m.prop("chotda", x, y + 12) for x, y in m.chot]
        ok = _xa(m, (np.minimum(m.line(P), m.line(Q)) > 42) & (tay > 118) & (san > 122) & ~((np.abs(m.X - 620) < 270) & (m.Y < 480)), [(1130, 130, 40), (130, 660, 40), (250, 230, 66), (470, 620, 66)])
        ok = thoang(m, ok, (P, Q), 70); m.scatter(["da1", "da2", "nhu1", "nhu2", "bui2", "cay2", "da2"], 54, 48, ok); m.done([70, 400])

    def vuondao():
        m = Map("vuondao", "Vườn Đào", 1240, 760, 431); m.ground(("#7ab088", "#8abe92", "#9ccc9e", "#b4dcb0")); m.tufts(2200, "#5a9a78", "#e8f8c8"); P = [(0, 420), (240, 410), (460, 420), (700, 410), (960, 420), (1240, 420)]; Q = [(330, 410), (330, 330)]; R = [(240, 410), (150, 580)]; c = ("#d8c8c0", "#e4d6cc", "#f0e4da"); m.path(P, 13, c, "#a88a90"); m.path(Q, 10, c, "#a88a90"); m.path(R, 8, c, "#a88a90")
        mo = np.maximum(np.abs(m.X - 330) / 2.05, np.abs(m.Y - 590)) + m.e * .5; m.paint(mo < 96, ("#6a7a72", "#76867c", "#849488")); r = m.rnd
        for _ in range(420): x, y = r.randrange(6, 1230), r.randrange(6, 750); m.a[y:y + 2, x:x + 2] = C(r.choice(("#f8b8cc", "#ffd8e4", "#f090b0")))[:3]
        m.canh = [[[232, 520], [232, 660]], [[330, 664], [330, 516]], [[428, 520], [428, 660]]]
        m.spots = {"vuongmau": [330, 320], "dongtan": [700, 360], "thietquai": [140, 590], "xac": [530, 590], "ruong1": [1120, 130], "ruong2": [1120, 660]}
        m.packs = [{"pos": [1000, 230], "min": 50, "waves": [["thienbinh", "khilong", "thienbinh"], ["thienbinh", "thienbinh", "thienbinh"]]}, {"pos": [850, 620], "min": 50, "waves": [["khilong", "khilong", "khilong"], ["khilong", "thienbinh", "khilong", "khilong"]]}]
        m.exit("nuida", [0, 375, 14, 90], [1170, 400], [70, 420], "Ngũ Hành Sơn"); m.exit("dinhvo", [1226, 375, 14, 90], [600, 470], [1170, 420], "Đường về Đỉnh Mù"); _vien(m, ("l", 375, 465), ("r", 375, 465))
        m.prop("quanke", 700, 322); m.prop("dan", 330, 296); [m.prop("daotien", x, y) for x, y in ((230, 270), (430, 270), (180, 210), (480, 200), (330, 190))]
        ok = _xa(m, (np.minimum(np.minimum(m.line(P), m.line(Q)), m.line(R)) > 42) & (mo > 116) & ~((np.abs(m.X - 700) < 260) & (m.Y > 280) & (m.Y < 570)) & ~((np.abs(m.X - 330) < 200) & (m.Y > 150) & (m.Y < 400)), [(1120, 130, 40), (1120, 660, 40), (1000, 230, 66), (850, 620, 66), (700, 290, 84)])
        ok = thoang(m, ok, (P, Q, R), 74); m.flowers(90, ok); m.scatter(["daotien", "daotien", "cdao", "da2", "bui", "daotien"], 46, 52, ok); m.done([70, 420])

    def dinhvo():                                                   # Dinh Mu dem cuoi: troi sa sat mai nha, vet nut sang
        m = Map("dinhvo", "Đỉnh Mù, Đêm Cuối", 860, 600, 441); r = np.hypot((m.X - 430) / 400, (m.Y - 300) / 240); inside = (r + m.e / 260 < 1) | ((np.abs(m.X - 600) < 36) & (m.Y > 400))
        m.a = tones(m.n * .7 + m.f * .3, ("#1c1a44", "#2a2860", "#3c3a7e", "#54509c"), (.38, .52, .68)); land = Map("x", "", 860, 600, 442); land.ground(("#4a5a72", "#566880", "#64768e", "#7888a0")); land.tufts(900, "#38486a", "#a4b8d0"); m.cliff(inside, 34, ("#332f4e", "#423e62", "#524e76")); m.a[inside] = land.a[inside]; m.solid |= ~inside
        rd = m.rnd
        for _ in range(130): x, y = rd.randrange(2, 856), rd.randrange(2, 596); m.a[y, x] = C("#e8ecff")[:3] if not inside[y, x] else m.a[y, x]
        for x0, y0, dx in ((40, 0, 1), (820, 30, -1), (430, 0, 0), (0, 420, 1), (858, 400, -1)):              # vet nut sang xanh quanh troi
            x, y = x0, y0
            for _ in range(60):
                for a in range(-1, 2):
                    yy, xx = min(599, max(0, int(y))), min(859, max(0, int(x) + a))
                    if not inside[yy, xx]: m.a[yy, xx] = C("#9ffce8" if a == 0 else "#4ab8b8")[:3]
                x += dx * rd.uniform(0, 5) + rd.uniform(-3, 3); y += rd.uniform(0, 5) * (1 if y0 < 100 else -1)
        P = [(600, 580), (596, 440), (500, 370), (430, 330), (290, 280), (230, 250)]; m.path(P, 11, ("#6a6470", "#78727e", "#86808c"), "#46425a"); san = np.hypot((m.X - 440) / 1.8, m.Y - 330) + m.e; m.paint(san < 92, ("#5e6a80", "#6a768c", "#78849a"))
        m.spots = {"ba": [290, 262], "bep": [330, 268], "laodo": [440, 292], "cho1": [330, 380], "cho2": [440, 412], "cho3": [550, 370], "ruong1": [140, 330], "ruong2": [700, 230]}
        m.packs = [{"pos": [650, 330], "min": 51, "waves": [["dodang", "dodang", "dodang"], ["dodang", "dodang", "dodang", "dodang"]]}]
        m.exit("vuondao", [560, 584, 80, 16], [1170, 420], [600, 500], "Vườn Đào"); m.prop("nhasan", 200, 214); m.prop("bep9", 330, 262); m.prop("gieng", 560, 170); [m.prop("rao", x, 128) for x in (400, 434, 468)]
        ok = _xa(m, inside & (r < .93) & (m.line(P) > 34) & (san > 112), [(200, 190, 96), (140, 330, 40), (700, 230, 40), (650, 330, 66), (560, 160, 46), (440, 120, 60)]); m.scatter(["kho1d", "kho2d", "da2", "cay2d", "da1"], 22, 46, ok); m.done([600, 490])
    for f in (benden, damsen, nuida, vuondao, dinhvo): f()


NODES2 = {"trangvuong": (70, 40), "benden": (70, 140), "damsen": (160, 100), "nuida": (250, 140), "vuondao": (340, 100), "dinhvo": (340, 36)}


def the_gioi(g0):                                                   # trang ban do thu hai: Mien Tien
    _nhap(g0); w, h = 440, 190; n = noise(w, h, 20, 33) * .6 + noise(w, h, 5, 34) * .4; a = tones(n, ("#a8a4d8", "#b8b4e2", "#ccc6ec"), (.4, .62)); im = Image.fromarray(a).convert("RGBA"); g = ImageDraw.Draw(im); ink = C("#5a4a8a"); r = random.Random(8)
    [el(g, x, y, x + a, y + a * .34, C("#f0ecfa")) for x, y, a in ((r.randint(-20, 420), r.randint(0, 180), r.randint(30, 74)) for _ in range(24))]
    g.rectangle([0, 164, 120, 190], fill=C("#5a86b8")); [g.line([(x, 170 + (x // 9 % 2) * 6), (x + 7, 170 + (x // 9 % 2) * 6)], fill=C("#c8e4f8")) for x in range(4, 112, 9)]
    [el(g, x, 118 + (x % 3) * 3, x + 9, 123 + (x % 3) * 3, C("#6ab88a" if x % 2 else "#f0a0c0")) for x in range(130, 196, 11)]
    [g.rounded_rectangle([x, 178 - k, x + 11, 190], 5, fill=C("#a88a78"), outline=ink) for x, k in ((222, 12), (235, 22), (248, 26), (261, 21), (274, 14))]
    for x in (296, 312, 368, 384): el(g, x, 78, x + 15, 90, C("#f0a0c0")); g.line([(x + 7, 89), (x + 7, 97)], fill=C("#7a5040"), width=2)
    g.polygon([(280, 62), (340, 4), (400, 62)], fill=C("#7a78b0"), outline=ink); g.polygon([(324, 20), (340, 4), (357, 20), (346, 17), (338, 23)], fill=C("#f4f0ff")); g.line([(400, 2), (386, 14), (394, 24), (378, 38)], fill=C("#9ffce8"), width=2)
    q = list(NODES2.values())
    for (x0, y0), (x1, y1) in zip(q, q[1:]):
        for i in range(0, 20, 2): t = i / 20; u = (i + 1) / 20; g.line([(x0 + (x1 - x0) * t, y0 + 2 + (y1 - y0) * t), (x0 + (x1 - x0) * u, y0 + 2 + (y1 - y0) * u)], fill=C("#c8413c"), width=2)
    g.rectangle([0, 0, w - 1, h - 1], outline=ink, width=3); save("thegioi2", im)
