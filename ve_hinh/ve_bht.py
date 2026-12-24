"""Bao Hoang Thien: pho cho tren may. ve.py goi hinh(g) roi ban_do(g); g = globals() cua ve.py."""
import math, random
import numpy as np
from PIL import Image, ImageDraw


def _nhap(g): globals().update({k: v for k, v in g.items() if not k.startswith("__") and k not in ("hinh", "ban_do")})


# ---------------- khoi dung nha ----------------
def ngoi(g, cx, y0, y1, w0, w1, col, cong=1.9, diem=None, noc=True):          # mai ngoi cong: w0 = nua be ngang o noc, w1 = o diem mai
    c = C(col); vien = C(diem) if diem else lite(c, .5); H = y1 - y0
    for y in range(y0, y1 + 1):
        t = (y - y0) / H; w = w0 + (w1 - w0) * (t ** cong * .55 + t * .45); hang = (y - y0) // 4; trong = (y - y0) % 4
        for x in range(int(cx - w), int(cx + w) + 1):
            k = (x + hang % 2 * 3) % 6; s = (x - cx) / w; q = c
            if trong == 3 or (trong == 2 and k in (0, 5)): q = dark(c, .42)
            elif k == 0: q = dark(c, .24)
            elif trong == 0 and k in (2, 3): q = lite(c, .3)
            if s > .45: q = dark(q, .22)
            elif s < -.35 and trong < 2: q = lite(q, .08)
            g.point((x, y), fill=q)
    for s in (-1, 1):                                                      # dau dao hat len
        x = cx + s * w1; g.polygon([(x - s * 12, y1), (x, y1 - 1), (x + s * 5, y1 - 8), (x + s * 3, y1 - 1), (x - s * 3, y1 + 3)], fill=vien); g.point((x + s * 5, y1 - 9), fill=C("#fff0b8"))
    g.rectangle([cx - w1 + 3, y1, cx + w1 - 3, y1 + 2], fill=vien); g.line([(cx - w1 + 3, y1 + 2), (cx + w1 - 3, y1 + 2)], fill=dark(vien, .35))
    if noc: g.rectangle([cx - w0 - 3, y0 - 3, cx + w0 + 3, y0 + 1], fill=vien); g.line([(cx - w0 - 3, y0 - 3), (cx + w0 + 3, y0 - 3)], fill=lite(vien, .5)); [g.polygon([(cx + s * (w0 + 2), y0 + 1), (cx + s * (w0 + 8), y0 - 7), (cx + s * (w0 - 2), y0 - 3)], fill=vien) for s in (-1, 1)]

def tuong(g, x0, y0, x1, y1, col, cot="#8a3a2e", moc=(), van=6):               # tuong van go, cot son
    c = C(col); g.rectangle([x0, y0, x1, y1], fill=c); [g.line([(x, y0), (x, y1)], fill=dark(c, .13)) for x in range(x0 + 4, x1, van)]; g.rectangle([x0, y0, x1, y0 + 4], fill=dark(c, .38)); g.rectangle([x0, y1 - 5, x1, y1], fill=dark(c, .2))
    for x in moc: g.rectangle([x, y0, x + 5, y1 + 2], fill=C(cot)); g.line([(x + 1, y0 + 4), (x + 1, y1)], fill=lite(C(cot), .3)); g.line([(x + 5, y0), (x + 5, y1)], fill=dark(C(cot), .35)); g.rectangle([x - 1, y1, x + 6, y1 + 3], fill=C("#8f8a98"))

def cuaso(g, x0, y0, x1, y1, khung="#7a4028"):                               # cua so sang den, chan song
    g.rectangle([x0 - 1, y0 - 1, x1 + 1, y1 + 1], fill=C(khung)); g.rectangle([x0, y0, x1, y1], fill=C("#ffd88a")); g.rectangle([x0 + 1, y0 + 1, max(x0 + 1, (x0 + x1) // 2), max(y0 + 1, (y0 + y1) // 2)], fill=C("#fff2c0")); [g.line([(x, y0), (x, y1)], fill=C(khung)) for x in range(x0 + 4, x1, 5)]; g.line([(x0, (y0 + y1) // 2), (x1, (y0 + y1) // 2)], fill=C(khung))

def longden(g, x, y, r=5, col="#e8402e", day=3):                             # long den: day treo, bung, tua
    c = C(col); g.line([(x, y - r - day), (x, y - r)], fill=C("#6a3a24")); el(g, x - r, y - r + 1, x + r, y + r - 1, c); el(g, x - r + 2, y - r + 3, x + 1, y + r - 3, mix(c, (255, 226, 140), .65)); g.line([(x + r - 2, y - 2), (x + r - 2, y + 2)], fill=dark(c, .25))
    g.rectangle([x - 2, y - r, x + 2, y - r + 1], fill=C("#f0c050")); g.rectangle([x - 2, y + r - 1, x + 2, y + r], fill=C("#f0c050")); g.line([(x, y + r), (x, y + r + 4)], fill=C("#f0a030"))

def nen_da(g, x0, y0, x1, y1): g.rectangle([x0, y0, x1, y1], fill=C("#aaa6b8")); g.line([(x0, y0), (x1, y0)], fill=C("#d8d4e0"), width=2); [g.line([(x, y0 + 2), (x, y1)], fill=C("#86829a")) for x in range(x0 + 9, x1, 15)]

def bien(g, x0, y0, x1, y1, col="#7a2420"): g.rectangle([x0, y0, x1, y1], fill=C("#e8b84e")); g.rectangle([x0 + 1, y0 + 1, x1 - 1, y1 - 1], fill=C(col)); g.line([(x0 + 1, y0 + 1), (x1 - 1, y0 + 1)], fill=lite(C(col), .25))


def canh_vat():
    def one(n, w, h, f, foot=None): im, g = new(w, h); g._image = im; f(g); save(n, outline(im), foot=foot)
    V = C("#ffd86a")

    def ren(g):                                                             # lo ren: ong khoi lon, mieng lo do ruc, de, ong be
        g.rectangle([108, 4, 128, 60], fill=C("#7c7a8c")); [g.line([(108, y), (128, y)], fill=C("#5a586c")) for y in range(10, 60, 7)]; [g.line([(x + (y // 7 % 2) * 5, y), (x + (y // 7 % 2) * 5, y + 7)], fill=C("#5a586c")) for y in range(10, 58, 7) for x in (112, 121)]; g.rectangle([105, 2, 131, 8], fill=C("#94909f")); g.rectangle([111, 2, 125, 4], fill=C("#ff8a3a"))
        tuong(g, 18, 58, 140, 104, "#a8764a", "#5a3428", (16, 60, 136)); nen_da(g, 10, 104, 148, 112); ngoi(g, 74, 18, 58, 36, 70, "#4a5878", diem="#c8863c")
        g.rectangle([72, 66, 128, 106], fill=C("#6a6878")); [g.rectangle([x, y, x + 9, y + 5], fill=C(k)) for y, o in ((67, 0), (73, 5), (79, 0)) for i, x in enumerate(range(73 + o, 119, 11)) for k in (("#7e7c8e", "#74728a")[i % 2],)]; g.pieslice([82, 72, 118, 122], 180, 360, fill=C("#2a1a20")); g.rectangle([82, 96, 118, 105], fill=C("#2a1a20"))
        el(g, 86, 82, 114, 108, C("#e8482a")); el(g, 90, 88, 110, 108, C("#ff9a3a")); el(g, 95, 94, 106, 108, C("#ffe88a")); g.rectangle([80, 105, 120, 108], fill=C("#4a4658"))
        g.rectangle([26, 68, 56, 98], fill=C("#3a2430")); [(g.line([(x, 72), (x, 92)], fill=C("#d8e0f0"), width=2), g.rectangle([x - 1, 72, x + 2, 76], fill=C("#8a5a34"))) for x in (31, 38)]; g.polygon([(44, 74), (52, 74), (52, 84), (48, 88), (44, 84)], fill=C("#c88a3c")); bien(g, 60, 40, 88, 54); g.line([(66, 51), (79, 45)], fill=C("#d8b070"), width=2); g.rectangle([76, 42, 83, 47], fill=C("#dfe6f4"))
        g.rectangle([20, 107, 34, 117], fill=C("#7a4e2c")); g.polygon([(10, 100), (38, 98), (42, 102), (34, 107), (18, 107)], fill=C("#6e7488")); g.line([(12, 100), (38, 99)], fill=C("#c0c8dc"), width=2); g.line([(24, 98), (32, 95)], fill=C("#ff9a3a"), width=2)
    one("bh_ren", 152, 118, ren, foot=[132, 40])

    def da(g):                                                              # tiem da: tu bay ngoc, tinh the moc tren noc
        tuong(g, 16, 56, 126, 100, "#cfe0dc", "#2f6a78", (14, 122)); nen_da(g, 8, 100, 134, 108); ngoi(g, 71, 22, 56, 32, 66, "#2f8a92", diem="#e8c060")
        for x, y, h, k in ((58, 20, 14, "#ff7ac0"), (72, 20, 20, "#7ad8ff"), (84, 20, 12, "#ffd84a")): c = C(k); g.polygon([(x - 6, y - h * .55), (x, y - h), (x + 6, y - h * .55), (x + 4, y + 1), (x - 4, y + 1)], fill=c); g.polygon([(x + 1, y - h), (x + 6, y - h * .55), (x + 4, y + 1), (x + 1, y + 1)], fill=dark(c)); g.line([(x - 3, y - h * .5), (x - 2, y - 1)], fill=lite(c, .7))
        g.rectangle([24, 64, 82, 98], fill=C("#22304a")); [g.rectangle([24, y, 82, y + 2], fill=C("#b8803c")) for y in (74, 85, 96)]; pal = ("#e83a4a", "#5ab8ff", "#7ade6a", "#ffd23f", "#c58bff", "#ffffff")
        for j, y in enumerate((67, 78, 89)):
            for i in range(6): c = C(pal[(i + j * 2) % 6]); x = 27 + i * 9; g.polygon([(x, y + 3), (x + 3, y), (x + 6, y + 3), (x + 3, y + 6)], fill=c); g.point((x + 2, y + 2), fill=C("#ffffff"))
        g.rectangle([90, 66, 114, 101], fill=C("#1a3040")); g.polygon([(90, 66), (102, 66), (96, 84), (92, 101), (90, 101)], fill=C("#3aa0a8")); g.polygon([(114, 66), (103, 66), (109, 84), (112, 101), (114, 101)], fill=C("#3aa0a8")); bien(g, 58, 42, 84, 57, "#1f4a5a"); g.polygon([(64, 48), (71, 44), (78, 48), (71, 55)], fill=C("#8ff0ff")); g.line([(65, 48), (77, 48)], fill=C("#ffffff"))
    one("bh_da", 142, 110, da, foot=[122, 40])

    def bua(g):                                                             # tiem bua: mai tim, cua tron, day bua vang
        tuong(g, 18, 56, 124, 100, "#e0cce0", "#6a3470", (16, 120)); nen_da(g, 8, 100, 134, 108); ngoi(g, 71, 20, 56, 30, 66, "#6a4a9a", diem="#f0b04a"); el(g, 65, 4, 77, 18, V); el(g, 69, 2, 81, 14, (0, 0, 0, 0))
        el(g, 50, 62, 92, 106, C("#8a3a5a")); el(g, 53, 65, 89, 103, C("#2a1a3a")); g.rectangle([48, 101, 94, 108], fill=C("#aaa6b8")); el(g, 62, 74, 80, 92, C("#6a4a9a")); el(g, 66, 78, 76, 88, C("#c8a0ff")); g.line([(48, 101), (94, 101)], fill=C("#d8d4e0"), width=2)
        for x, y in ((26, 64), (36, 67), (98, 67), (108, 64)): g.rectangle([x, y, x + 7, y + 22], fill=C("#ffe07a")); g.rectangle([x, y, x + 7, y + 2], fill=C("#d8483a")); [g.line([(x + 2, y + q), (x + 5, y + q + (q % 2))], fill=C("#c8322e")) for q in (6, 9, 12, 15)]; g.line([(x + 3, y + 5), (x + 3, y + 17)], fill=C("#c8322e"))
        el(g, 6, 92, 20, 108, C("#5a5468")); g.rectangle([6, 92, 20, 96], fill=C("#7a748c")); [g.line([(x, 92), (x + d, 80)], fill=C("#d88a5a")) for x, d in ((10, -1), (13, 0), (16, 1))]; [g.point((x, 79), fill=C("#ff6a3a")) for x in (9, 13, 17)]; bien(g, 58, 40, 84, 54, "#4a2060"); el(g, 64, 42, 78, 52, C("#ffe07a")); g.line([(71, 42), (71, 52)], fill=C("#4a2060")); el(g, 67, 44, 69, 46, C("#4a2060")); el(g, 73, 48, 75, 50, C("#4a2060"))
    one("bh_bua", 142, 110, bua, foot=[122, 40])

    def buon(g):                                                            # nha buon: hai tang, mai do, bat soc, hang hoa day
        tuong(g, 40, 40, 116, 62, "#f0dcb0", "#b03a2e", (38, 74, 112)); cuaso(g, 49, 46, 68, 57); cuaso(g, 86, 46, 105, 57); ngoi(g, 78, 12, 40, 26, 54, "#c04a34", diem="#f0c050"); el(g, 72, 0, 84, 12, V); g.rectangle([76, 4, 80, 8], fill=C("#a8681c"))
        tuong(g, 16, 76, 140, 118, "#f0dcb0", "#b03a2e", (14, 136)); ngoi(g, 78, 62, 77, 54, 74, "#c04a34", diem="#f0c050", noc=False); nen_da(g, 8, 118, 148, 126)
        g.rectangle([28, 86, 128, 112], fill=C("#3a2430")); [g.polygon([(24 + i * 12, 82), (36 + i * 12, 82), (37 + i * 12, 91), (31 + i * 12, 94), (24 + i * 12, 91)], fill=C("#e8503a" if i % 2 else "#fff0d8")) for i in range(9)]
        [(g.line([(x, 97), (x, 109)], fill=C(k), width=6), g.line([(x - 2, 97), (x - 2, 109)], fill=lite(C(k), .4))) for x, k in ((36, "#4a8ad8"), (45, "#e86a9a"), (54, "#6ab86a"))]; [el(g, x, 99, x + 11, 111, C(k)) for x, k in ((62, "#e8f0f8"), (76, "#6a9ac8"))]; [g.arc([x + 2, 101, x + 9, 109], 20, 200, fill=C("#3a6aa8")) for x in (62, 76)]; g.rectangle([24, 109, 132, 118], fill=C("#8a5a34")); g.line([(24, 109), (132, 109)], fill=C("#c89060"), width=2)
        [el(g, x, 101, x + 5, 105, V) for x in (94, 99, 104, 97, 102)]; [el(g, x, 98, x + 5, 102, C("#ffe8a0")) for x in (97, 102)]; el(g, 113, 94, 126, 109, C("#c8a060")); g.rectangle([117, 92, 122, 96], fill=C("#8a5a34")); longden(g, 22, 90, 6); longden(g, 134, 90, 6)
        g.rectangle([4, 110, 22, 126], fill=C("#a8743c")); g.line([(4, 110), (22, 126)], fill=C("#7a4e2c"), width=2); g.rectangle([4, 110, 22, 126], outline=C("#6a4024")); el(g, 136, 108, 154, 126, C("#d8c090")); g.rectangle([142, 105, 148, 110], fill=C("#b89860"))
    one("bh_buon", 158, 128, buon, foot=[138, 40])

    def thuoc(g):                                                           # nha thuoc: mai xanh, tu ngan keo, ho lo, la phoi
        tuong(g, 18, 56, 126, 100, "#e8e4c8", "#4a6a3a", (16, 122)); nen_da(g, 8, 100, 136, 108); ngoi(g, 72, 18, 56, 32, 67, "#4a8a5a", diem="#d8c878")
        g.rectangle([26, 64, 74, 98], fill=C("#7a4a2c"));
        for j in range(4):
            for i in range(6): x, y = 28 + i * 8, 66 + j * 8; g.rectangle([x, y, x + 5, y + 5], fill=C("#b8804c" if (i + j) % 2 else "#c89058")); g.point((x + 2, y + 3), fill=C("#ffe8a0"))
        g.rectangle([84, 66, 112, 101], fill=C("#2a3028")); g.polygon([(84, 66), (112, 66), (112, 74), (105, 80), (98, 75), (91, 80), (84, 74)], fill=C("#3f8a5a")); el(g, 94, 70, 102, 78, C("#ffffff")); g.line([(98, 71), (98, 77)], fill=C("#d8483a"), width=2); g.line([(95, 74), (101, 74)], fill=C("#d8483a"), width=2)
        g.line([(118, 60), (134, 60)], fill=C("#7a4e2c"), width=2); el(g, 126, 72, 138, 86, C("#d88a3a")); el(g, 128, 64, 136, 74, C("#e8a04a")); g.line([(132, 60), (132, 65)], fill=C("#6a3a24")); g.line([(127, 73), (137, 73)], fill=C("#c8322e"), width=2); el(g, 128, 75, 131, 80, C("#ffd89a"))
        [(g.line([(x, 58), (x, 63)], fill=C("#8a6a3a")), g.polygon([(x - 3, 62), (x + 3, 62), (x + 2, 71), (x, 74), (x - 2, 71)], fill=C(k))) for x, k in ((8, "#6a9a4a"), (15, "#a8b85a"))]; bien(g, 58, 40, 86, 54, "#2a5a3a"); g.polygon([(66, 51), (65, 45), (72, 42), (79, 45), (76, 51)], fill=C("#8fe07a")); g.line([(66, 52), (77, 44)], fill=C("#e8ffd0"))
        g.polygon([(6, 98), (24, 98), (21, 108), (9, 108)], fill=C("#9a9aa8")); g.line([(17, 97), (24, 86)], fill=C("#c8c8d4"), width=3); el(g, 7, 95, 23, 100, C("#5a8a4a"))
    one("bh_thuoc", 144, 110, thuoc, foot=[122, 40])

    def bep(g):                                                             # bep: mai cam, chao lua, noi khoi, thit treo
        tuong(g, 18, 58, 134, 102, "#f0d0a0", "#a04a28", (16, 130)); nen_da(g, 8, 102, 144, 110); ngoi(g, 76, 20, 58, 34, 70, "#d8783a", diem="#ffe0a0"); g.rectangle([110, 6, 122, 34], fill=C("#a87a60")); g.rectangle([108, 4, 124, 9], fill=C("#c89878"))
        g.rectangle([26, 66, 126, 96], fill=C("#43262a")); [(g.line([(x, 62), (x, 68)], fill=C("#c8c8d4")), g.polygon([(x - 4, 68), (x + 4, 68), (x + 3, 80), (x - 2, 82)], fill=C(k)), g.line([(x - 2, 70), (x - 2, 78)], fill=lite(C(k), .4))) for x, k in ((34, "#c8543a"), (45, "#e0a070"), (56, "#c8543a"))]
        [g.line([(66 + i * 5, 66), (66 + i * 5, 74 + i % 2 * 3)], fill=C(k), width=3) for i, k in enumerate(("#f0ece0", "#d84a3a", "#f0ece0", "#6a9a4a"))]; g.rectangle([22, 90, 88, 102], fill=C("#a86a3c")); g.line([(22, 90), (88, 90)], fill=C("#e0a868"), width=2)
        [el(g, x, 84, x + 13, 91, C("#f4f0e4")) for x in (28, 46, 64)]; [el(g, x + 2, 82, x + 11, 88, C(k)) for x, k in ((28, "#f0b040"), (46, "#7ac05a"), (64, "#e85a3a"))]; g.rectangle([92, 90, 126, 104], fill=C("#8a8494")); el(g, 98, 92, 120, 108, C("#2a1a20")); g.polygon([(100, 104), (104, 94), (108, 99), (112, 92), (118, 104)], fill=C("#ff8a2a")); g.polygon([(105, 104), (109, 98), (114, 104)], fill=C("#ffe88a"))
        g.pieslice([90, 74, 128, 100], 0, 180, fill=C("#3a3848")); g.line([(90, 87), (128, 87)], fill=C("#8a88a0"), width=2); el(g, 95, 82, 123, 89, C("#e8a850")); [el(g, x, 82, x + 4, 86, C(k)) for x, k in ((99, "#7ac05a"), (106, "#e85a3a"), (113, "#fff0d0"))]; g.line([(128, 87), (137, 82)], fill=C("#8a5a34"), width=2)
        bien(g, 60, 42, 92, 56, "#a83428"); g.pieslice([68, 42, 84, 56], 0, 180, fill=C("#fff0d8")); [g.arc([71 + i * 5, 41, 75 + i * 5, 49], 90, 270, fill=C("#ffe07a")) for i in range(3)]; longden(g, 12, 74, 6); longden(g, 140, 74, 6)
    one("bh_bep", 152, 112, bep, foot=[130, 40])

    def chuong(g):                                                          # chuong thu: ba gian vom, mai rom cong, mong ngua
        g.rectangle([14, 52, 182, 98], fill=C("#9a6a40")); ngoi(g, 98, 18, 52, 66, 94, "#c89a4a", diem="#8a5a30")
        for i, x in enumerate((20, 74, 128)):
            g.pieslice([x, 56, x + 48, 104], 180, 360, fill=C("#3a2428")); g.rectangle([x, 80, x + 48, 98], fill=C("#3a2428")); g.rectangle([x, 84, x + 48, 98], fill=C("#d8b050")); [g.line([(x + q, 84), (x + q - 3 + q % 5, 79)], fill=C("#f0d070")) for q in range(3, 47, 4)]; g.rectangle([x, 88, x + 48, 91], fill=C("#8a5a34")); g.line([(x, 88), (x + 48, 88)], fill=C("#c08a54")); g.arc([x, 56, x + 48, 104], 180, 360, fill=C("#d8a860"), width=2)
        g.polygon([(89, 62), (107, 62), (105, 80), (102, 90), (94, 90), (91, 80)], fill=C("#a8683c")); g.polygon([(89, 64), (87, 55), (94, 61)], fill=C("#a8683c")); g.polygon([(107, 64), (109, 55), (102, 61)], fill=C("#a8683c")); g.polygon([(96, 64), (100, 64), (100, 82), (96, 82)], fill=C("#f4e8d8")); el(g, 93, 81, 103, 91, C("#e0b898")); g.point([(96, 86), (100, 86)], fill=INK); eyes(g, [(91, 69), (103, 69)], 1); g.polygon([(92, 63), (94, 55), (98, 58), (102, 55), (104, 63), (98, 69)], fill=C("#4a2c24"))      # mot chu ngua tho dau ra
        [g.rectangle([x, 52, x + 5, 102], fill=C("#6a4024")) for x in (14, 68, 122, 177)]; bien(g, 78, 34, 118, 50, "#5a3a20"); g.arc([90, 36, 106, 52], 150, 390, fill=C("#e8ecf4"), width=3); g.rectangle([8, 100, 60, 110], fill=C("#8a5a34")); g.rectangle([11, 100, 57, 103], fill=C("#7ac0e8")); el(g, 142, 92, 186, 112, C("#d8b050")); [g.line([(x, 98 + x % 3), (x + 5, 108)], fill=C("#a8822e")) for x in range(148, 180, 5)]
    one("bh_chuong", 196, 114, chuong, foot=[170, 38])

    def thap(g):                                                            # Thap Chin Tang May: chin tang mai, dinh ngoc
        cx = 80; y = 262; nen_da(g, 14, 262, 146, 274); nen_da(g, 24, 252, 136, 263)
        tang = []
        for i in range(9): w = 47 - i * 4; h = 27 - i; tang.append((y - 10, w, h)); y -= h
        for i, (yy, w, h) in reversed(list(enumerate(tang))):
            c = "#f2e2c0" if i % 2 == 0 else "#ead0c8"; tuong(g, cx - w + 6, yy - h + 8, cx + w - 6, yy, c, "#a83a34", (cx - w + 5, cx + w - 10), 5)
            if i: [cuaso(g, x, yy - h + 14, x + 5, max(yy - h + 16, yy - 3), "#a83a34") for x in ((cx - w // 2 - 3, cx - 3, cx + w // 2 - 3) if w > 26 else (cx - 3,))]
        for i, (yy, w, h) in reversed(list(enumerate(tang))): ngoi(g, cx, yy - h - 3 if i < 8 else yy - h - 12, yy - h + 8, max(4, w - 12) if i < 8 else 3, w + 6, ("#2f8a8a", "#3a7ab0")[i % 2] if i < 8 else "#d8a02a", 1.6, "#f0c050", noc=i == 8)
        for i, (yy, w, h) in enumerate(tang[:7]):
            for s in (-1, 1): longden(g, cx + s * (w + 6), yy - h + 17, 3, "#ff5a3a", 1)
        yy, w, h = tang[0]; g.pieslice([cx - 15, yy - 21, cx + 15, yy + 12], 180, 360, fill=V); g.pieslice([cx - 12, yy - 18, cx + 12, yy + 10], 180, 360, fill=C("#3a1a24")); g.rectangle([cx - 12, yy - 5, cx + 12, yy], fill=C("#3a1a24")); g.rectangle([cx - 15, yy - 5, cx - 13, yy], fill=V); g.rectangle([cx + 13, yy - 5, cx + 15, yy], fill=V); el(g, cx - 6, yy - 13, cx + 6, yy + 1, C("#ffb84a")); el(g, cx - 3, yy - 10, cx + 3, yy + 1, C("#fff2b8"))
        [g.rectangle([cx - 20 - k * 3, 252 + k * 6, cx + 20 + k * 3, 257 + k * 6], fill=C(q)) for k, q in enumerate(("#d8d4e0", "#c4c0d0", "#d8d4e0", "#c4c0d0"))]
        t = tang[8]; q = t[0] - t[2] - 12; g.line([(cx, q - 18), (cx, q)], fill=V, width=3); [el(g, cx - r, q - k - r, cx + r, q - k + r, C(c)) for k, r, c in ((4, 5, "#e8a830"), (12, 4, "#f0c050"), (20, 6, "#8ff0ff"))]; el(g, cx - 3, q - 24, cx, q - 21, C("#ffffff"))
        for x, yy, a in ((-4, 236, 44), (112, 232, 50), (118, 150, 38), (0, 146, 36), (18, 70, 30), (100, 62, 28)): el(g, x, yy, x + a, yy + a * .34, C("#e4ecfa")); el(g, x + a * .2, yy - a * .14, x + a * .7, yy + a * .22, C("#ffffff")); el(g, x + a * .1, yy + a * .16, x + a * .9, yy + a * .34, C("#c4d4f0"))
    one("bh_thap", 162, 276, thap, foot=[124, 44])

    def quay(g):                                                            # vong quay lon: tam mui, dinh nhon tren dau
        cx, cy, R = 52, 54, 42; [g.line([(cx + s * 6, cy), (cx + s * 34, 112)], fill=C("#8a4a2c"), width=7) for s in (-1, 1)]; g.rectangle([10, 108, 94, 116], fill=C("#a86a3c")); g.line([(10, 108), (94, 108)], fill=C("#e0a868"), width=2); el(g, cx - R - 6, cy - R - 6, cx + R + 6, cy + R + 6, C("#b8762a")); el(g, cx - R - 4, cy - R - 4, cx + R + 4, cy + R + 4, C("#f0c050"))
        for i in range(12): c = ("#e8483a", "#ffe9b8", "#3a8ad0", "#ffe9b8", "#4aa85a", "#ffe9b8")[i % 6]; g.pieslice([cx - R, cy - R, cx + R, cy + R], i * 30 - 105, i * 30 - 75, fill=C(c)); a = math.radians(i * 30 - 90); x, y = cx + 30 * math.cos(a), cy + 30 * math.sin(a); el(g, x - 4, y - 4, x + 4, y + 4, C("#ffd23f" if i % 2 == 0 else "#c86aa0")); g.point((x - 1, y - 2), fill=C("#ffffff"))
        for i in range(24): a = math.tau * i / 24; x, y = cx + 45 * math.cos(a), cy + 45 * math.sin(a); el(g, x - 1, y - 1, x + 1, y + 1, C("#fff8d8" if i % 2 else "#e8402e"))
        el(g, cx - 9, cy - 9, cx + 9, cy + 9, C("#b8762a")); el(g, cx - 7, cy - 7, cx + 6, cy + 6, C("#ffe07a")); g.polygon([(cx - 7, 0), (cx + 7, 0), (cx, 15)], fill=C("#e8342a")); g.line([(cx - 4, 2), (cx - 1, 9)], fill=C("#ffb0a0")); longden(g, 8, 96, 5, day=5); longden(g, 97, 96, 5, day=5)
    one("bh_quay", 105, 118, quay, foot=[80, 16])

    def thuydinh(g):                                                        # thuy dinh giua ao: hai tang mai, san go
        [g.rectangle([x, 84, x + 4, 100], fill=C("#5a3a34")) for x in (12, 40, 68, 96)]; g.rectangle([6, 78, 106, 86], fill=C("#a8703c")); g.line([(6, 78), (106, 78)], fill=C("#e0b070"), width=2); g.rectangle([18, 44, 94, 78], fill=C("#4a2a34")); el(g, 46, 50, 66, 74, C("#ffc86a")); el(g, 51, 55, 61, 70, C("#fff2c0")); [(g.rectangle([x, 42, x + 5, 80], fill=C("#c03a2e")), g.line([(x + 1, 44), (x + 1, 78)], fill=C("#f08a6a"))) for x in (18, 36, 71, 89)]
        g.rectangle([18, 68, 94, 70], fill=C("#e0a850")); [g.line([(x, 70), (x, 78)], fill=C("#e0a850")) for x in range(24, 92, 7)]; ngoi(g, 56, 28, 44, 30, 50, "#c8503a", diem="#f0c050", noc=False); g.rectangle([36, 20, 76, 28], fill=C("#f0dcb0")); ngoi(g, 56, 8, 22, 14, 34, "#c8503a", diem="#f0c050"); el(g, 52, 0, 60, 7, V); longden(g, 12, 56, 5); longden(g, 100, 56, 5)
    one("bh_thuydinh", 112, 102, thuydinh, foot=[96, 26])

    def ghe(g): w = C("#8a4a2c"); g.polygon([(1, 22), (10, 32), (46, 32), (57, 20), (48, 26), (11, 27)], fill=w); g.line([(3, 23), (11, 28), (47, 28), (55, 22)], fill=C("#e0a060")); g.rectangle([18, 12, 38, 26], fill=C("#c8a05a")); g.pieslice([16, 6, 40, 24], 180, 360, fill=C("#d8b46a")); [g.line([(x, 8), (x, 16)], fill=C("#a88040")) for x in (22, 28, 34)]; longden(g, 47, 16, 4)
    one("bh_ghe", 59, 34, ghe)

    def de(g):                                                              # san choi de: ban tron, chau su, long tre
        el(g, 6, 22, 66, 48, C("#7a4a2c")); el(g, 6, 18, 66, 42, C("#b87a48")); el(g, 11, 20, 61, 39, C("#d09a60")); g.rectangle([32, 40, 40, 52], fill=C("#7a4a2c")); el(g, 18, 12, 54, 38, C("#3a6a9a")); el(g, 18, 10, 54, 32, C("#e8f0f8")); el(g, 21, 12, 51, 30, C("#c89a60")); [g.arc([20 + i * 9, 28, 28 + i * 9, 36], 10, 170, fill=C("#e8f0f8")) for i in range(4)]
        for x, s in ((29, 1), (42, -1)): el(g, x - 4, 19, x + 4, 23, C("#3a2420")); g.line([(x + s * 3, 20), (x + s * 7, 16)], fill=C("#3a2420")); g.line([(x - s * 2, 21), (x - s * 5, 17)], fill=C("#3a2420"))
        for x in (0, 60): g.rounded_rectangle([x + 1, 36, x + 13, 52], 4, fill=C("#d8b46a")); [g.line([(x + q, 37), (x + q, 51)], fill=C("#8a6a34")) for q in (4, 7, 10)]; g.arc([x + 4, 32, x + 10, 40], 180, 360, fill=C("#8a6a34"))
    one("bh_de", 76, 54, de, foot=[56, 18])

    def nieu(g):                                                            # gia dap nieu: xa tre, ba nieu dat that lua do
        b = C("#b8a04a"); [(g.line([(x, 12), (x, 84)], fill=b, width=5), [g.line([(x - 2, y), (x + 2, y)], fill=C("#7a6a2a")) for y in range(22, 84, 13)]) for x in (10, 122)]; g.line([(2, 14), (130, 14)], fill=b, width=5); [g.line([(x, 12), (x, 16)], fill=C("#7a6a2a")) for x in range(16, 126, 17)]
        for i, (x, y) in enumerate(((36, 38), (66, 42), (96, 38))): g.line([(x, 16), (x, y - 10)], fill=C("#d8c090")); el(g, x - 11, y - 9, x + 11, y + 11, C("#a8542e")); el(g, x - 9, y - 7, x + 1, y + 3, C("#c8744a")); g.rectangle([x - 6, y - 12, x + 6, y - 8], fill=C("#8a3e20")); g.line([(x - 10, y + 1), (x + 10, y + 1)], fill=C("#e8402e"), width=3); g.polygon([(x, y + 1), (x - 4, y + 8), (x + 4, y + 8)], fill=C("#e8402e"))
        [g.polygon([(10 + i * 14, 17), (24 + i * 14, 17), (17 + i * 14, 24)], fill=C(("#e8483a", "#ffd23f", "#4aa85a", "#3a8ad0")[i % 4])) for i in range(8)]; g.polygon([(74, 88), (80, 81), (88, 84), (94, 88)], fill=C("#a8542e")); g.polygon([(40, 88), (45, 83), (52, 88)], fill=C("#c8744a"))
    one("bh_nieu", 133, 90, nieu)

    def oan(g):                                                             # chieu coi va ban o an quan
        g.polygon([(12, 4), (84, 4), (96, 40), (0, 40)], fill=C("#d8a850")); g.polygon([(17, 7), (79, 7), (88, 37), (8, 37)], fill=C("#e8c878")); g.line([(12, 4), (84, 4)], fill=C("#c8483a"), width=2); g.line([(1, 39), (95, 39)], fill=C("#c8483a"), width=2)
        q = C("#7a4a2c"); g.rounded_rectangle([16, 13, 80, 32], 9, fill=C("#a8683c")); g.rounded_rectangle([18, 14, 78, 29], 8, fill=C("#c88a54")); g.line([(26, 21), (70, 21)], fill=q); [g.line([(x, 14), (x, 29)], fill=q) for x in (26, 35, 44, 53, 61, 70)]
        r = random.Random(5); [g.point((x + r.randint(1, 6), y + r.randint(1, 5)), fill=C(r.choice(("#f4f0e4", "#5a586c", "#e85a3a")))) for x in (27, 36, 45, 54, 62) for y in (14, 22) for _ in range(5)]; el(g, 19, 18, 24, 25, C("#e8e4f0")); el(g, 72, 18, 77, 25, C("#5a586c"))
    one("bh_oan", 97, 43, oan)

    def cong(g, treo=True):                                                            # cong tam quan
        for x in (22, 66, 156, 200): g.rectangle([x, 60, x + 15, 148], fill=C("#c0382c")); g.rectangle([x + 2, 62, x + 5, 146], fill=C("#e8684a")); g.rectangle([x + 11, 60, x + 15, 148], fill=C("#8a2424")); g.rectangle([x - 3, 144, x + 18, 156], fill=C("#b0acc0")); g.line([(x - 3, 144), (x + 18, 144)], fill=C("#e4e0ee"), width=2); [g.rectangle([x, y, x + 15, y + 3], fill=V) for y in (74, 134)]; g.line([(x + 3, 128), (x + 12, 116), (x + 4, 104), (x + 12, 92), (x + 5, 82)], fill=V, width=2)
        g.rectangle([10, 62, 228, 72], fill=C("#2f7a80")); g.line([(10, 62), (228, 62)], fill=V, width=2); g.line([(10, 72), (228, 72)], fill=V); [g.polygon([(x, 64), (x + 4, 67), (x, 70), (x - 4, 67)], fill=V) for x in range(18, 228, 12)]
        for cx in (44, 194): ngoi(g, cx, 38, 58, 22, 40, "#2f8a92", diem="#f0c050")
        g.rectangle([70, 40, 168, 62], fill=C("#b0342a")); ngoi(g, 119, 12, 38, 42, 66, "#2f8a92", diem="#f0c050"); el(g, 109, 0, 129, 18, V); el(g, 113, 4, 125, 14, C("#ff8a3a")); el(g, 116, 6, 122, 12, C("#fff2c0")); [g.polygon([(119 + s * 12, 9), (119 + s * 32, 1), (119 + s * 27, 9), (119 + s * 40, 6), (119 + s * 34, 13)], fill=C("#f0a030")) for s in (-1, 1)]
        bien(g, 80, 42, 158, 62, "#22305a"); el(g, 112, 45, 125, 58, V); el(g, 115, 48, 122, 55, C("#ff8a3a"))
        for t in (-1, 1): [el(g, 119 + t * x - 4, y - 3, 119 + t * x + 4, y + 3, V) for x, y in ((13, 55), (19, 52), (25, 55), (32, 54))]; g.line([(119 + t * 11, 58), (119 + t * 36, 58)], fill=V)
        for x in (52, 98, 140, 186) if treo else (): longden(g, x, 86, 7, day=6)
    one("bh_cong", 240, 158, cong); one("bh_cong0", 240, 158, lambda g: cong(g, False))

    def den(g): g.rectangle([9, 14, 12, 60], fill=C("#8a3428")); g.line([(9, 16), (9, 58)], fill=C("#d8684a")); g.rectangle([5, 56, 16, 62], fill=C("#a8a4b8")); g.line([(5, 56), (16, 56)], fill=C("#dcd8e8")); g.polygon([(0, 14), (10, 3), (11, 3), (21, 14), (17, 12), (4, 12)], fill=C("#2f7a80")); el(g, 9, 0, 12, 4, V); g.rectangle([5, 14, 16, 28], fill=C("#ffd06a")); g.rectangle([8, 16, 13, 26], fill=C("#fff6cc")); [g.line([(x, 14), (x, 28)], fill=C("#8a3428")) for x in (5, 16)]; g.rectangle([4, 28, 17, 30], fill=C("#8a3428")); g.line([(6, 31), (6, 36)], fill=C("#e8402e")); g.line([(15, 31), (15, 36)], fill=C("#e8402e"))
    one("bh_den", 22, 64, den, foot=[10, 5])
    def day(g, treo=True):                                                             # day long den bac ngang duong, nguoi di duoi
        [(g.rectangle([x, 8, x + 4, 94], fill=C("#8a3428")), g.line([(x + 1, 10), (x + 1, 92)], fill=C("#d8684a")), el(g, x - 1, 2, x + 5, 9, V), g.rectangle([x - 3, 90, x + 7, 97], fill=C("#a8a4b8"))) for x in (4, 162)]; P = [(8 + i * 8, 14 + 16 * (1 - ((i - 9.6) / 9.6) ** 2)) for i in range(20)]; g.line(P, fill=C("#6a3a24"), width=1)
        if treo: [longden(g, int(P[i][0]), int(P[i][1]) + 9, 6 if i % 2 == 0 else 5, k) for i, k in ((2, "#e8402e"), (5, "#f0a030"), (8, "#e8402e"), (11, "#e86a9a"), (14, "#e8402e"), (17, "#f0a030"))]
    one("bh_day", 171, 99, day); one("bh_day0", 171, 99, lambda g: day(g, False))      # bh_day0, bh_cong0: khong den; den ve roi tu bh_ld cho dung dua (bht_canh.gd)
    fr = []
    for r, k, dy in ((6, "#e8402e", 3), (5, "#f0a030", 3), (5, "#e86a9a", 3), (7, "#e8402e", 6)): im, g = new(18, 30); longden(g, 9, 2 + r + dy, r, k, dy); fr.append(outline(im))
    save("bh_ld", sheet(fr, 1), 4, 1)
    def sap(g, c1, c2, ve): g.rectangle([4, 14, 7, 50], fill=C("#7a4e2c")); g.rectangle([56, 14, 59, 50], fill=C("#7a4e2c")); g.rectangle([8, 18, 55, 34], fill=C("#4a2c30")); ve(g); g.rectangle([3, 34, 60, 48], fill=C("#a8703c")); g.line([(3, 34), (60, 34)], fill=C("#e0b070"), width=2); [g.line([(x, 37), (x, 47)], fill=C("#8a5a30")) for x in range(9, 60, 8)]; [g.polygon([(i * 8, 4), (8 + i * 8, 4), (8 + i * 8, 15), (4 + i * 8, 19), (i * 8, 15)], fill=C(c1 if i % 2 else c2)) for i in range(8)]; g.line([(1, 3), (62, 3)], fill=C("#8a5a34"), width=3)
    one("bh_sap1", 64, 52, lambda g: sap(g, "#e8503a", "#fff0d8", lambda g: [(el(g, 9 + i * 9, 26, 17 + i * 9, 34, C(k)), g.point((12 + i * 9, 28), fill=C("#ffffff"))) for i, k in enumerate(("#ff8a3a", "#7ac05a", "#e83a4a", "#ffd23f", "#b86ad0"))]), foot=[52, 14])
    one("bh_sap2", 64, 52, lambda g: sap(g, "#3a8ab0", "#fff0d8", lambda g: [(g.rectangle([10 + i * 9, 20, 16 + i * 9, 34], fill=C(k)), g.line([(12 + i * 9, 21), (12 + i * 9, 34)], fill=lite(C(k), .5)), g.line([(10 + i * 9, 29), (16 + i * 9, 29)], fill=C("#ffe07a"))) for i, k in enumerate(("#c8324a", "#3f8a6a", "#6a4ab0", "#e8923a", "#3a6ac0"))]), foot=[52, 14])
    one("bh_sap3", 64, 52, lambda g: sap(g, "#6aa84a", "#fff0d8", lambda g: [(g.line([(13 + i * 9, 26), (13 + i * 9, 34)], fill=C("#d8b070")), el(g, 9 + i * 9, 20, 17 + i * 9, 28, C(k)), g.point([(11 + i * 9, 23), (14 + i * 9, 23)], fill=INK)) for i, k in enumerate(("#ff6a5a", "#ffd23f", "#7ad86a", "#ff9ac8", "#8ac8ff"))]), foot=[52, 14])      # to he
    def su(g):                                                              # su tu da ngoi tren be
        s, d = C("#c4c0d0"), C("#908ca4"); g.rectangle([3, 36, 29, 46], fill=C("#a09cb0")); g.line([(3, 36), (29, 36)], fill=C("#e0dcec"), width=2); el(g, 6, 20, 24, 37, s); g.rectangle([18, 24, 24, 36], fill=s); g.line([(17, 26), (17, 36)], fill=d); [el(g, x, y, x + 9, y + 9, d) for x, y in ((4, 8), (4, 15), (9, 3), (17, 2), (21, 7))]; el(g, 9, 5, 27, 22, s); eyes(g, [(15, 11), (22, 11)], 1); el(g, 17, 14, 25, 20, lite(s, .3)); g.line([(18, 18), (24, 18)], fill=INK); el(g, 1, 24, 9, 33, d)
    one("bh_su", 32, 48, su, foot=[24, 10])
    def chau(g): g.polygon([(3, 20), (21, 20), (18, 32), (6, 32)], fill=C("#3a6a9a")); g.rectangle([2, 18, 22, 21], fill=C("#e8f0f8")); g.line([(6, 26), (18, 26)], fill=C("#e8f0f8")); [el(g, x, y, x + 9, y + 9, C(k)) for x, y, k in ((1, 8, "#4a9a4a"), (13, 8, "#4a9a4a"), (7, 9, "#5aae54"))]; [(el(g, x, y, x + 6, y + 6, C(k)), g.point((x + 3, y + 3), fill=C("#fff0a0"))) for x, y, k in ((2, 4, "#ff7a9a"), (9, 1, "#ffd23f"), (15, 5, "#ff7a9a"), (8, 9, "#ff9a4a"))]
    one("bh_chau", 24, 34, chau, foot=[16, 6])
    def ngo(g):                                                             # cay ngo dong la vang
        r = random.Random(29); g.polygon([(38, 91), (41, 54), (28, 38), (34, 34), (45, 48), (58, 32), (64, 36), (50, 54), (54, 91)], fill=C("#7a5040")); g.polygon([(48, 54), (50, 54), (54, 91), (48, 91)], fill=C("#583830"))
        for x, y, a, k in ((0, 20, 44, "#c87a1e"), (44, 16, 46, "#c0701c"), (18, 0, 56, "#e8a02e"), (24, 20, 46, "#f0b83c"), (8, 12, 34, "#f0b83c")): el(g, x, y, x + a, y + a * .62, C(k))
        for _ in range(150):
            x, y = r.randint(3, 86), r.randint(2, 46)
            if g._image.getpixel((x, y))[3]: g.line([(x, y), (x + 2, y)], fill=C(r.choice(("#ffd86a", "#fff0a0", "#a85a18"))))
    one("bh_ngo", 92, 93, ngo, foot=[16, 8])
    def maybay(g): c = C("#ffffff"); [el(g, x, y, x + a, y + a * .5, C(k)) for x, y, a, k in ((0, 14, 40, "#c4d4f0"), (34, 12, 46, "#c4d4f0"), (4, 8, 38, "#e4ecfa"), (32, 6, 40, "#e4ecfa"), (18, 0, 36, "#ffffff"))]
    im, g = new(82, 36); maybay(g); save("bh_may", outline(im, C("#a8bce0")))


NGUOI = ("loren", "tiemda", "tiembua", "nhabuon", "thaythuoc", "daubep", "chuongthu")
def nguoi():
    def held(n, f0):
        im = Image.open(f"{OUT}/{n}.png"); fr = []
        for r in range(3):
            for c in range(4): q = im.crop((c * 22, r * 28, c * 22 + 22, r * 28 + 28)); f0(ImageDraw.Draw(q), r, c % 2, 19 if r != 1 else 17); fr.append(outline(q))
        save(n, sheet(fr, 3), 4, 3)
    human("loren", "#4a3a38", "#6a4028", "#3a3444", trim="#e8a04a", beard="#4a3a38", skin="#b8744a", scarf="#e8503a", armor="#4a3440")
    human("tiemda", "#1e1a28", "#2f8a92", "#1f5a6a", trim="#ffe07a", bun=True, skirt=True, skin="#f2cda4", scarf="#8ff0ff")
    human("tiembua", "#e4e0ec", "#6a4a9a", "#3a2a5a", trim="#ffd86a", beard="#f0ecf8", hat="#4a2f7a", skirt=True, skin="#e0b48c")
    human("nhabuon", "#2a2030", "#c8483a", "#5a2a3a", trim="#ffd23f", hat="#f0c050", beard="#2a2030", skin="#e8b98a", armor="#ffd23f")
    human("thaythuoc", "#d8d4dc", "#f0ece0", "#4a7a4a", trim="#5a9a5a", beard="#eceaf0", skirt=True, skin="#e0b48c", scarf="#5a9a5a")
    human("daubep", "#2a2030", "#fff4e0", "#b8543a", trim="#e8503a", skin="#ecbc90", armor="#e8703a")
    human("chuongthu", "#3a2a24", "#a8843a", "#5a4a30", trim="#4a7a3a", hat="#d8b85a", skin="#b8744a", scarf="#4a7a3a")
    held("loren", lambda g, r, b, x: (g.line([(x, 20), (x, 10 + b)], fill=C("#8a5a34"), width=2), g.rectangle([x - 3, 7 + b, x + 1, 11 + b], fill=C("#c8d0e0"))))
    held("tiemda", lambda g, r, b, x: g.polygon([(x - 2, 14 + b), (x, 11 + b), (x + 1, 14 + b), (x, 17 + b)], fill=C("#ff7ac0")))
    held("tiembua", lambda g, r, b, x: (g.rectangle([x - 3, 10 + b, x + 1, 18 + b], fill=C("#ffe07a")), g.line([(x - 1, 12 + b), (x - 1, 16 + b)], fill=C("#c8322e"))))
    held("nhabuon", lambda g, r, b, x: (el(g, x - 4, 14 + b, x + 1, 20 + b, C("#c89a4a")), g.line([(x - 3, 14 + b), (x, 14 + b)], fill=C("#8a2a2a"))))
    held("thaythuoc", lambda g, r, b, x: (el(g, x - 3, 15 + b, x + 1, 20 + b, C("#e0903a")), el(g, x - 2, 12 + b, x, 15 + b, C("#e0903a"))))
    def mu(g, r, b, x): g.rectangle([6, 1 + b, 15, 4 + b], fill=C("#ffffff")); el(g, 4, -3 + b, 17, 3 + b, C("#ffffff")); g.line([(6, 4 + b), (15, 4 + b)], fill=C("#c8ccd8")); g.line([(x, 20), (x, 11 + b)], fill=C("#a8703c")); el(g, x - 2, 8 + b, x + 1, 12 + b, C("#d8a868"))
    held("daubep", mu)
    held("chuongthu", lambda g, r, b, x: (g.line([(x, 22), (x, 9 + b)], fill=C("#8a5a34")), g.arc([x - 3, 4 + b, x + 2, 11 + b], 90, 300, fill=C("#d8c090"))))

    # khach di cho may: chi di dao, noi vai cau
    human("kd_tien", "#1e1a28", "#ffc0d8", "#fff0f4", trim="#ff7ab0", bun=True, skirt=True, skin="#f8d8b8", scarf="#ffe07a")
    human("kd_ganh", "#2a2030", "#8a5a3a", "#2a2432", trim="#c8a068", hat="#e8d8a0", skirt=True, skin="#d8a070")
    human("kd_do", "#d8d4dc", "#2a3450", "#e8e4d8", trim="#8a94b0", beard="#eceaf0", hat="#20202c", skirt=True, skin="#e0b48c")
    human("kd_linh", "#2a2030", "#c8a040", "#8a2a2a", trim="#fff0b0", skin="#d8a070", scarf="#c8322e", armor="#e8d080")
    human("kd_tieu", "#c8a088", "#b8743a", "#8a5428", trim="#e8b060", skin="#f0c8a0")
    human("kd_say", "#2a2030", "#5a8a6a", "#4a4450", trim="#c8e0a0", bun=True, skin="#e89a80")
    human("kd_be", "#1e1a28", "#e85a4a", "#3a5a9a", trim="#ffd86a", bun=True, skin="#f4c8a0")
    held("kd_tien", lambda g, r, b, x: (el(g, x - 3, 11 + b, x + 2, 16 + b, C("#fff4d8")), g.line([(x, 16 + b), (x, 19 + b)], fill=C("#8a5a34"))))
    held("kd_ganh", lambda g, r, b, x: (g.line([(0, 13 + b), (21, 13 + b)], fill=C("#d8b060")), [(g.line([(q, 13 + b), (q, 18)], fill=C("#6a4a2a")), g.rectangle([q - 2, 18, q + 2, 21], fill=C("#b8803c")), g.line([(q - 2, 17), (q + 2, 17)], fill=C(k), width=2)) for q, k in ((2, "#ff8a5a"), (19, "#8ade5a"))]))
    held("kd_do", lambda g, r, b, x: g.rectangle([x - 3, 14 + b, x + 1, 17 + b], fill=C("#fff4d8")))
    held("kd_linh", lambda g, r, b, x: (g.line([(x, 24), (x, 3 + b)], fill=C("#8a3428")), g.polygon([(x - 1, 4 + b), (x, 0 + b), (x + 1, 4 + b)], fill=C("#e8f0ff"))))
    held("kd_tieu", lambda g, r, b, x: (g.line([(x, 24), (x, 11 + b)], fill=C("#a8803c")), g.polygon([(x - 2, 26), (x, 21), (x + 2, 26)], fill=C("#e0c060"))))
    held("kd_say", lambda g, r, b, x: (el(g, x - 3, 14 + b, x + 1, 19 + b, C("#c8783a")), el(g, x - 2, 11 + b, x, 14 + b, C("#c8783a"))))
    def lun(n):                                                            # em be: rut bot than va chan, them chong chong
        im = Image.open(f"{OUT}/{n}.png"); fr = []
        for r in range(3):
            for c in range(4):
                q = im.crop((c * 22, r * 28, c * 22 + 22, r * 28 + 28)); o = Image.new("RGBA", (22, 28)); o.paste(q.crop((0, 0, 22, 15)), (0, 5)); o.paste(q.crop((0, 17, 22, 20)), (0, 20)); o.paste(q.crop((0, 23, 22, 28)), (0, 23))
                g = ImageDraw.Draw(o); x = 19; g.line([(x, 21), (x, 13)], fill=C("#8a5a34")); [g.line([(x, 12), (x + a, 12 + e)], fill=C(k)) for a, e, k in (((2, 0, "#ff5a5a"), (-2, 0, "#ffe05a"), (0, 2, "#5ab8ff"), (0, -2, "#6ade7a")) if c % 2 else ((1, 1, "#ff5a5a"), (-1, -1, "#ffe05a"), (-1, 1, "#5ab8ff"), (1, -1, "#6ade7a")))]; fr.append(outline(o))
        save(n, sheet(fr, 3), 4, 3)
    lun("kd_be")


def hinh(g0): _nhap(g0); canh_vat(); nguoi()


# ---------------- ban do ----------------
def lat(m, mask, cols, w=22, h=13, mach="#8a7a80", so=1):                    # lat gach so le: moi vien mot sac, mach toi, mep tren sang
    X, Y = m.X.astype(int), m.Y.astype(int); hg = Y // h; cot = (X + hg % 2 * (w // 2)) // w; k = (cot * 7919 + hg * 104729 + so * 31 + (cot * hg) % 13) % 97 % len(cols)
    pal = np.array([C(c)[:3] for c in cols], float); a = pal[k] + ((m.f - .5) * 16)[..., None]; ty = Y % h; tx = (X + hg % 2 * (w // 2)) % w
    a[(ty == 1) | (tx == 1)] += 13; a[(ty == h - 1) | (tx == w - 1)] -= 10; a[(ty == 0) | (tx == 0)] = C(mach)[:3]; m.a[mask] = a.clip(0, 255).astype("uint8")[mask]

def vien_da(m, mask, d=5, cols=("#6e6478", "#b4aabb", "#dcd4de")):            # bo via: vien toi ngoai, than sang
    no = lambda z: np.pad(z, 1)[:-2, 1:-1] | np.pad(z, 1)[2:, 1:-1] | np.pad(z, 1)[1:-1, :-2] | np.pad(z, 1)[1:-1, 2:] | z
    z = mask.copy()
    for i in range(d): z2 = no(z); r = z2 & ~z; m.a[r] = C(cols[0] if i == d - 1 or i == 0 else cols[1] if i < d - 2 else cols[2])[:3]; z = z2
    return z

def ban_do(g0):
    _nhap(g0); import ve_tui
    m = Map("baohoang", "Bảo Hoàng Thiên", 2200, 1440, 501); X, Y = m.X, m.Y; CX = 1100
    # dao may: hinh vien thuoc rong, mep luon
    s = (np.abs((X - CX) / 1010) ** 3.4 + np.abs((Y - 716) / 596) ** 3.4) ** (1 / 3.4) + m.e / 420 + .018 * np.sin(X / 52) + .016 * np.sin(Y / 47); dao = (s < 1) | ((np.abs(X - CX) < 96 + m.e * .3) & (Y > 1200) & (Y < 1412))
    m.a = tones(m.n * .62 + m.f * .2 + (Y / m.h) * .22, ("#8f9ede", "#a4b4ea", "#bccaf2", "#d6def8", "#eef0fc"), (.34, .46, .58, .70)); r = m.rnd
    m.cliff(dao, 40, ("#6a5f86", "#857aa2", "#a298ba")); co = Map("x", "", 2200, 1440, 502); co.ground(("#62a878", "#70b480", "#82c08a", "#9ace98")); co.tufts(5200, "#4a8a68", "#c8eeb0"); m.a[dao] = co.a[dao]; m.solid |= ~dao
    vanh = dao & ~((np.roll(dao, 10, 0)) & np.roll(dao, -8, 0) & np.roll(dao, 9, 1) & np.roll(dao, -9, 1)); m.paint(vanh, ("#a8d8a8", "#c0e4b4", "#d8f0c8"))
    # duong va quang truong
    tron = np.hypot(X - CX, (Y - 780) * 1.0); QT = 176
    dai = (np.abs(X - CX) < 46) & (Y > 330) & (Y < 1412); ngang = (np.abs(Y - 590) < 32) & (X > 270) & (X < 1930); giua = (np.abs(Y - 780) < 26) & (X > 330) & (X < 1740); duoi = (np.abs(Y - 1130) < 26) & (X > 440) & (X < CX); ao_d = (np.abs(X - 1420) < 24) & (Y > 780) & (Y < 960)
    san_t = np.maximum(np.abs(X - CX) / 1.5, np.abs(Y - 340)) < 74; san_c = (np.abs(X - CX) < 150) & (np.abs(Y - 1240) < 60)
    san_de = np.hypot((X - 520) / 1.3, Y - 1150) < 74; san_n = np.maximum(np.abs(X - 830) / 1.35, np.abs(Y - 1130)) < 76; san_o = np.hypot((X - 760) / 1.3, Y - 790) < 66; san_ch = np.maximum(np.abs(X - 420) / 1.9, np.abs(Y - 800)) < 72; san_ao = np.maximum(np.abs(X - 1420) / 2.3, np.abs(Y - 916)) < 38
    truoc = np.zeros_like(dao)
    for x in (400, 630, 860, 1340, 1570, 1800): truoc |= (np.abs(X - x) < 78) & (Y > 500) & (Y < 580)
    qt = tron < QT; pho = dai | ngang | giua | duoi | ao_d | truoc; san = san_t | san_c | san_de | san_n | san_o | san_ch | san_ao; tat = (pho | san | qt) & dao
    vien_da(m, tat, 5); lat(m, pho & dao, ("#d8c4b8", "#e2d0c2", "#ceb8b0", "#dccabc"), mach="#a08c90"); lat(m, san & dao, ("#c8c4d4", "#d4d0de", "#bcb8cc", "#ccc8d8"), 26, 16, "#928ca4", 3); lat(m, dai & (np.abs(X - CX) < 17) & dao, ("#d88a6a", "#e09878", "#cc7c60"), 17, 11, "#a85a4a", 5); m.a[dai & dao & (np.abs(np.abs(X - CX) - 18) < 1.2)] = C("#f0d08a")[:3]
    lat(m, qt, ("#e4d8c4", "#eadfcc", "#dacdb8"), 20, 12, "#b8a68e", 7)
    for a, b, k in ((176, 168, "#b8863c"), (168, 164, "#f0d08a"), (160, 158, "#c89a4c")): m.a[(tron < a) & (tron >= b)] = C(k)[:3]
    im = Image.fromarray(m.a).convert("RGBA"); t = ve_tui.trong(152, C("#a87430", 235), C("#c08a3c", 225), C("#e0a040", 240)); im.alpha_composite(t, (CX - t.width // 2, 780 - t.height // 2)); m.a = np.array(im.convert("RGB"))      # mat trong dong kham giua quang truong
    # nuoc: hai ho sen canh thap noi nhau bang muong, ao Van Gioi phia dong nam
    muong = (np.abs(Y - 452 - 5 * np.sin(X / 40)) < 17) & (np.abs(X - CX) < 330); h1 = np.hypot((X - 800) / 1.75, Y - 370) + m.e * .6; h2 = np.hypot((X - 1400) / 1.75, Y - 370) + m.e * .6; ao = np.minimum(np.hypot((X - 1610) / 1.85, Y - 1090), np.hypot((X - 1420) / 1.3, Y - 1070) + 30) + m.e * .7; cau = np.abs(X - CX) < 46
    nuoc = ((h1 < 74) | (h2 < 74) | muong | (ao < 150)) & dao & ~(cau & (np.abs(Y - 452) < 40)); den = vien_da(m, nuoc, 6, ("#5a5470", "#a8a2b8", "#d4cede")); lam = nuoc & (Y < 1300)
    m.water(lam, False); m.paint(lam, ("#2f86a8", "#3c98b4", "#4eacc0")); sau = (ao < 120) & lam; m.paint(sau, ("#2a78a0", "#3488ac", "#4098b8"))
    for _ in range(620):
        x, y = r.randrange(10, 2180), r.randrange(280, 1330)
        if lam[y, x] and lam[y, x + 8]: m.a[y, x:x + r.randint(3, 8)] = C(r.choice(("#9ae4ea", "#d0f6f4", "#6cc8d4")))[:3]
    up = lam & ~np.roll(lam, 4, 0); m.a[up] = C("#1f5a80")[:3]
    # cau son do qua muong
    c = cau & (np.abs(Y - 452) < 30); lat(m, c, ("#b8603c", "#c46c46", "#ac5636"), 92, 8, "#7a3a28", 2); m.a[c & (np.abs(X - CX) > 38)] = C("#c8382c")[:3]; m.a[c & (np.abs(np.abs(X - CX) - 39) < 1.2)] = C("#ff9a6a")[:3]; m.solid |= c & (np.abs(X - CX) > 39)
    for x in (CX - 46, CX + 40):
        for y in range(424, 484, 14): m.a[y:y + 5, x:x + 6] = C("#ffd86a")[:3]; m.a[y + 5:y + 7, x:x + 6] = C("#8a2424")[:3]
    # cau ao go
    cg = (np.abs(X - 1420) < 20) & (Y > 936) & (Y < 1014); lat(m, cg, ("#b8804c", "#c48c56", "#a87242"), 40, 7, "#6a4028", 4); m.a[cg & (np.abs(X - 1420) > 17)] = C("#6a4028")[:3]; m.solid[cg] = False
    # hoa van vien quanh cac san, chu tren san
    for sx, sy, rx, ry in ((520, 1150, 74 * 1.3, 74), (760, 790, 66 * 1.3, 66)): v = np.hypot((X - sx) / rx, (Y - sy) / ry); m.a[(np.abs(v - .9) < .012)] = C("#e8b85a")[:3]
    for sx, sy, a, b in ((CX, 340, 103, 66), (CX, 1240, 140, 52), (830, 1130, 94, 68), (420, 800, 128, 64)): q = np.maximum(np.abs(X - sx) - a, np.abs(Y - sy) - b); m.a[(np.abs(q) < 1.1) & ~(dai & (sy != 340))] = C("#e8b85a")[:3]
    # cho dung
    m.spots = {"ve": [1100, 1356], "loren": [396, 556], "tiemda": [650, 552], "tiembua": [880, 552], "nhabuon": [1320, 556], "thaythuoc": [1560, 552], "daubep": [1818, 556], "chuongthu": [470, 800], "vongquay": [1100, 742], "aocau": [1420, 990], "choide": [520, 1172], "dapnieu": [830, 1140], "oanquan": [760, 806], "thap": [1100, 344]}
    P = m.prop
    P("bh_thap", 1100, 318)
    for n, x in (("bh_ren", 400), ("bh_da", 630), ("bh_bua", 860), ("bh_buon", 1340), ("bh_thuoc", 1575), ("bh_bep", 1805)): P(n, x, 520)
    P("bh_chuong", 380, 762); P("bh_quay", 1100, 712); P("bh_de", 520, 1146); P("bh_nieu", 830, 1108); P("bh_oan", 760, 782); P("cayda", 700, 742); P("bh_thuydinh", 1660, 1070); P("bh_cong", 1100, 1396)
    for px in (-90, -46, 44, 88): m.solid[1382:1396, 1100 + px - 8:1100 + px + 10] = True
    for x, y in ((1520, 1130), (1700, 1170), (1770, 1060), (1560, 1010), (820, 360), (1385, 372)): P("bh_ghe" if x in (1520, 1770) else "senho", x, y)
    [m.stamp(r.choice(("lasen", "lasen", "hoasen")), x, y) for x, y in ((735, 330), (770, 400), (850, 345), (860, 402), (700, 372), (790, 318), (1330, 340), (1350, 400), (1420, 330), (1450, 392), (1480, 352), (1390, 412), (1390, 1110), (1450, 1150), (1530, 1190), (1640, 1200), (1740, 1210), (1800, 1140), (1820, 1080), (1600, 960), (1680, 960), (1370, 1060), (1500, 1060), (1760, 985))]
    for y in (424, 520, 990, 1100, 1180): [P("bh_den", CX + s * 60, y) for s in (-1, 1)]
    for y in (556, 1056, 1190): P("bh_day", CX, y)
    for x in (300, 515, 745, 975, 1225, 1457, 1690, 1910): P("bh_den", x, 556)
    [P("bh_day", x, y) for x, y in ((520, 640), (1690, 640))]
    [P("bh_su", CX + s * 88, 388) for s in (-1, 1)]; [P("bh_su", CX + s * 134, 1290) for s in (-1, 1)]
    for i, (x, y) in enumerate(((1250, 690), (1345, 690), (1440, 690), (940, 1070), (1240, 1130), (1240, 1040), (620, 700), (545, 1040))): P("bh_sap%d" % (i % 3 + 1), x, y)
    for x, y in ((980, 640), (1220, 640), (980, 925), (1220, 925), (1330, 880), (1512, 880), (320, 880), (520, 880), (640, 850), (745, 1190), (915, 1190), (960, 330), (1240, 330)): P("bh_chau", x, y)
    [P(n, x, y) for n, x, y in (("bh_ngo", 930, 296), ("bh_ngo", 1270, 296), ("daotien", 640, 330), ("daotien", 1560, 330), ("lieuho", 1380, 1262), ("lieuho", 1900, 1010), ("lieuho", 1290, 960), ("bh_ngo", 930, 985), ("daotien", 1270, 880), ("gieng", 1570, 742), ("quannuoc", 1690, 742), ("nha2", 470, 372), ("nha2", 1760, 356), ("nha1", 1930, 770), ("nha1", 250, 1010))]
    [P("bh_may", x, y) for x, y in ((130, 230), (60, 520), (120, 1000), (260, 1330), (560, 1410), (900, 1430), (1330, 1420), (1700, 1400), (2030, 1240), (2130, 900), (2110, 480), (1960, 190), (1500, 90), (700, 80), (360, 110), (1800, 60), (2060, 700))]
    # troi: may cum duoi mep dao, chim ngoi sao nho
    for _ in range(70):
        x, y = r.randrange(0, 2110), r.randrange(0, 1400)
        if not dao[max(0, y - 6):min(1439, y + 40), max(0, x - 6):min(2199, x + 88)].any(): m.stamp("bh_may", x, y)
    # cay coi quanh bia
    keo = np.zeros_like(dao); z = tat | lam | den
    d = np.asarray(Image.fromarray((z * 255).astype("uint8")).resize((550, 360))) > 40
    for _ in range(6): e2 = d.copy(); e2[1:] |= d[:-1]; e2[:-1] |= d[1:]; e2[:, 1:] |= d[:, :-1]; e2[:, :-1] |= d[:, 1:]; d = e2
    keo = np.asarray(Image.fromarray((d * 255).astype("uint8")).resize((2200, 1440), 0)) > 0
    ok = dao & ~keo & (s < .95) & np.roll(dao, 30, 0)
    for n, x, y in m.props:
        w, h = index[n]["w"], index[n]["h"]
        if n != "bh_may": ok &= ~((np.abs(X - x) < w / 2 + 20) & (Y > y - h) & (Y < y + 22))
    # khong cho tan cay che duong, che nguoi
    b = tat.copy()
    for _ in range(58): b[1:] |= b[:-1].copy()
    cay = ok & ~b; ok &= ~(np.abs(X - CX) < 70)
    m.flowers(230, ok); m.scatter(["daotien", "cdao", "cay1", "bh_ngo", "cay1", "daotien", "tcau"], 74, 70, cay); m.scatter(["bui", "da2", "bh_chau", "bui", "da1", "bh_sap3"][:5], 60, 54, ok)
    m.solid[:8] = m.solid[-8:] = True; m.done([1100, 1196])
