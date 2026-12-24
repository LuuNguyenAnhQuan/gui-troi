"""Hinh mon do, nguyen lieu cua dot Bao Hoang Thien. Vu khi ve cheo: can goc duoi trai, mui goc tren phai."""
import math


def _nhap(g): globals().update({k: v for k, v in g.items() if not k.startswith("__")})


def dang(k, g, c, id=""):                                                   # tra ve False neu khong phai dang moi
    d, l = dark(c), lite(c, .4); T, W, V = C("#7a5636"), C("#ffffff"), C("#ffe07a")
    if k == "no":                                                           # no: bang no cheo, canh cung uon, mui ten
        g.line([(2, 19), (15, 6)], fill=T, width=3); g.line([(3, 18), (15, 6)], fill=lite(T, .3)); g.line([(7, 4), (9, 7), (14, 12), (17, 14)], fill=c, width=3); g.line([(5, 5), (8, 6)], fill=c, width=2); g.line([(15, 13), (16, 16)], fill=c, width=2); g.line([(5, 5), (8, 13)], fill=W); g.line([(8, 13), (16, 16)], fill=W); g.line([(9, 12), (18, 3)], fill=C("#e8ecf8")); g.polygon([(20, 1), (15, 3), (18, 6)], fill=l)
        if id != "no3": g.line([(7, 10), (15, 2)], fill=V); g.line([(12, 14), (20, 6)], fill=V)
        if id == "no5": el(g, 3, 14, 8, 19, C("#ff5a4a")); g.point((5, 15), fill=W)
    elif k == "kiem":                                                       # kiem thang, chan tay ngang
        g.line([(2, 19), (6, 15)], fill=T, width=3); g.polygon([(6, 13), (17, 2), (20, 1), (19, 4), (8, 15)], fill=c); g.line([(7, 13), (18, 2)], fill=l); g.line([(8, 15), (19, 4)], fill=d); g.line([(4, 11), (10, 17)], fill=V if id != "kiem3" else d, width=3); el(g, 0, 18, 3, 21, V if id != "kiem3" else d)
        if id == "kiem4": g.line([(10, 11), (15, 6)], fill=C("#4a9ae0"))
        if id == "kiem5": g.line([(9, 12), (16, 5)], fill=V, width=2); el(g, 5, 12, 9, 16, C("#4ac07a")); g.point((6, 13), fill=W)
        if id == "kiem3": g.line([(5, 17), (2, 21)], fill=C("#e0402e"), width=2)
    elif k == "giao":                                                       # giao dai, ngu do
        g.line([(1, 20), (13, 8)], fill=T, width=3); g.line([(2, 19), (13, 8)], fill=lite(T, .3)); el(g, 9, 8, 14, 12, C("#e0402e"))
        if id == "giao4": g.line([(9, 8), (14, 13)], fill=c, width=2); g.line([(12, 9), (19, 2)], fill=c, width=2); g.line([(9, 8), (13, 2)], fill=c, width=2); g.line([(14, 13), (20, 8)], fill=c, width=2); [g.point(q, fill=W) for q in ((20, 1), (14, 1), (20, 7))]
        else: g.polygon([(11, 9), (12, 5), (20, 1), (16, 9), (12, 10)], fill=c); g.line([(13, 8), (19, 2)], fill=l)
        if id == "giao5": g.polygon([(9, 6), (12, 7), (10, 10)], fill=V); g.polygon([(15, 12), (14, 9), (11, 11)], fill=V); [el(g, x, y, x + 2, y + 2, V) for x, y in ((3, 16), (6, 13))]
    elif k == "chuy":                                                       # chuy: can ngan, dau tron gai / roi sat dot
        if id == "chuy4": g.line([(2, 19), (6, 15)], fill=T, width=3); g.line([(6, 15), (18, 3)], fill=c, width=5); g.line([(6, 14), (17, 3)], fill=l, width=2); [g.line([(x - 2, 19 - x), (x + 2, 23 - x)], fill=d) for x in (9, 12, 15)]; g.line([(4, 13), (8, 17)], fill=V, width=2)
        else: g.line([(2, 19), (11, 10)], fill=T, width=3); [g.polygon([(13 + 9 * math.cos(a), 8 + 8 * math.sin(a)), (13 + 5 * math.cos(a + .4), 8 + 5 * math.sin(a + .4)), (13 + 5 * math.cos(a - .4), 8 + 5 * math.sin(a - .4))], fill=l) for a in [i * math.pi / 4 for i in range(8)]]; el(g, 8, 3, 18, 13, c); g.arc([8, 3, 18, 13], 0, 120, fill=d, width=2); el(g, 10, 5, 13, 8, l)
    elif k == "quat":                                                       # quat xoe, can duoi trai
        g.polygon([(5, 17), (3, 4), (8, 1), (14, 2), (18, 6), (20, 12), (18, 17)], fill=c) if id == "quat3" else [el(g, x, y, x + 9, y + 9, c) for x, y in ((5, 1), (10, 2), (12, 7), (6, 7), (4, 5))]
        [g.line([(6, 16), q], fill=d) for q in ((9, 3), (14, 4), (18, 7), (19, 12))] ; g.line([(6, 15), (11, 3)], fill=l); g.line([(2, 20), (7, 15)], fill=T, width=3)
        if id == "quat4": g.line([(6, 15), (18, 5)], fill=l, width=2); g.line([(2, 20), (0, 17)], fill=C("#e0402e"))
    elif k == "cung":                                                       # cung: luong cong ve tren phai, ten dat san
        g.arc([-3, 1, 19, 23], 262, 368, fill=c, width=3); g.arc([-2, 2, 18, 22], 275, 350, fill=l); g.line([(7, 2), (18, 14)], fill=W); g.line([(2, 19), (18, 3)], fill=C("#d8b070")); g.polygon([(20, 1), (15, 3), (18, 6)], fill=C("#e8ecf8")); g.line([(1, 17), (4, 20)], fill=C("#e0402e"), width=2)
        if id == "cung4": el(g, 12, 5, 16, 9, V); g.point((14, 7), fill=W); [el(g, x, y, x + 2, y + 2, V) for x, y in ((6, 1), (17, 13))]
    elif k == "song":                                                       # song dao bat cheo
        for s in (0, 1): F = (lambda x, y: (x, y)) if s == 0 else (lambda x, y: (21 - x, y)); g.polygon([F(7, 13), F(12, 5), F(18, 1), F(18, 6), F(10, 15)], fill=c if s else d); g.line([F(9, 12), F(17, 2)], fill=l); g.line([F(3, 19), F(7, 14)], fill=T, width=3); g.line([F(5, 12), F(9, 16)], fill=V, width=2)
    elif k == "lieu":                                                       # cau liem: can dai, luoi trang khuyet
        g.line([(2, 20), (15, 5)], fill=T, width=3); g.line([(3, 18), (14, 5)], fill=lite(T, .3)); g.polygon([(13, 7), (8, 2), (12, 0), (17, 1), (20, 6), (20, 13), (17, 17), (17, 11), (15, 7)], fill=c); g.line([(12, 1), (17, 2), (19, 6), (19, 12)], fill=l); g.rectangle([13, 5, 16, 8], fill=V)
    elif k == "nhan": nhan(g, c, d, l, id)
    elif k == "tui": g.polygon([(6, 7), (15, 7), (19, 14), (17, 19), (4, 19), (2, 14)], fill=c); g.polygon([(7, 6), (5, 1), (9, 3), (11, 1), (13, 3), (16, 1), (14, 6)], fill=l); g.line([(6, 6), (15, 6)], fill=C("#e0402e"), width=2); g.line([(5, 10), (4, 15)], fill=l, width=2); g.polygon([(10, 11), (14, 13), (11, 17), (8, 15)], fill=d); g.line([(9, 16), (13, 12)], fill=l)
    elif k == "sach": g.polygon([(2, 5), (15, 2), (19, 16), (6, 20)], fill=C("#8a4a3a")); g.polygon([(4, 5), (15, 3), (18, 14), (7, 17)], fill=c); g.line([(4, 6), (7, 18)], fill=V, width=2); g.line([(7, 18), (18, 15)], fill=W); g.polygon([(12, 5), (13, 8), (16, 9), (13, 10), (12, 13), (11, 10), (8, 9), (11, 8)], fill=C("#ff9a3a")); g.point((12, 9), fill=W)
    elif k == "dan": g.line([(9, 12), (18, 3)], fill=T, width=3); el(g, 2, 9, 13, 20, c); el(g, 4, 11, 9, 15, l); el(g, 7, 13, 10, 16, INK); g.line([(5, 17), (18, 4)], fill=W); g.line([(16, 1), (20, 5)], fill=V, width=2); g.line([(14, 4), (12, 2)], fill=V); g.line([(18, 7), (20, 9)], fill=V)
    elif k == "guong": g.line([(10, 14), (10, 20)], fill=C("#c8863c"), width=3); el(g, 2, 0, 19, 16, C("#c8863c")); el(g, 4, 2, 17, 14, c); g.polygon([(6, 9), (12, 3), (14, 4), (7, 11)], fill=W); [el(g, x, y, x + 2, y + 2, V) for x, y in ((9, 0), (2, 7), (17, 7), (9, 14))]; g.line([(8, 20), (13, 20)], fill=V, width=2)
    elif k == "trong": g.polygon([(3, 6), (18, 6), (15, 12), (18, 19), (3, 19), (6, 12)], fill=dark(c, .2)); g.line([(5, 14), (4, 18)], fill=l, width=2); el(g, 1, 1, 20, 10, l); el(g, 3, 2, 18, 9, c); g.polygon([(10, 2), (12, 5), (16, 5), (12, 6), (11, 9), (9, 6), (5, 5), (9, 5)], fill=W); g.line([(4, 19), (17, 19)], fill=V); g.line([(6, 12), (15, 12)], fill=V)
    elif k == "to":                                                         # to: vanh lam, do an day, khoi
        g.pieslice([1, 1, 20, 20], 0, 180, fill=C("#e8f0f8")); g.rectangle([7, 18, 14, 20], fill=C("#b8c8dc")); g.line([(3, 14), (17, 14)], fill=C("#3a6aa8")); el(g, 1, 6, 20, 13, C("#ffffff")); el(g, 2, 7, 19, 12, c); mon_to(g, id); [g.line([(x, 1), (x + 1, 3), (x, 5)], fill=C("#dfe8f4")) for x in (7, 13)]
    else: return False
    return True


def net(id, g, c):                                                         # net rieng cho mon quy, ve chong len dang chung
    W, V, T, d, l = C("#ffffff"), C("#ffe07a"), C("#7a5636"), dark(c), lite(c, .4)
    sao = lambda x, y, q=V: (g.line([(x - 2, y), (x + 2, y)], fill=q), g.line([(x, y - 2), (x, y + 2)], fill=q), g.point((x, y), fill=W))
    if id == "lo4": g.rectangle([0, 0, 21, 21], fill=(0, 0, 0, 0)); el(g, 3, 9, 18, 21, c); el(g, 6, 2, 15, 11, c); el(g, 6, 11, 10, 16, l); el(g, 8, 4, 10, 6, l); g.line([(6, 10), (15, 10)], fill=C("#e0402e"), width=2); g.line([(15, 11), (18, 15)], fill=C("#e0402e")); g.rectangle([9, 0, 12, 2], fill=C("#5aa04a"))
    elif id == "riu5": g.rectangle([0, 0, 21, 21], fill=(0, 0, 0, 0)); g.line([(2, 20), (14, 6)], fill=T, width=3); g.polygon([(9, 6), (7, 1), (13, 0), (20, 2), (21, 9), (20, 14), (14, 12)], fill=c); g.line([(8, 1), (14, 0), (20, 2), (21, 9), (20, 14)], fill=V, width=2); g.line([(11, 5), (16, 10)], fill=d, width=2); el(g, 12, 4, 17, 9, V); g.point((14, 6), fill=W); g.line([(4, 16), (6, 18)], fill=V, width=2)
    elif id == "gay4n": g.line([(3, 18), (6, 15)], fill=C("#c8322e"), width=5); g.line([(15, 6), (18, 3)], fill=C("#c8322e"), width=5); g.line([(6, 15), (7, 14)], fill=W, width=3); g.line([(14, 7), (15, 6)], fill=W, width=3); sao(19, 9)
    elif id == "da5": [el(g, x, y, x + 6, y + 6, C(k)) for x, y, k in ((4, 9, "#ffd23f"), (11, 10, "#5ab8ff"), (8, 13, "#7ade6a"), (11, 4, "#c58bff"))]; el(g, 5, 5, 9, 9, W); g.line([(9, 8), (12, 11), (9, 14)], fill=V); sao(18, 3)
    elif id == "rong5": g.line([(4, 3), (7, 5), (14, 5), (17, 3)], fill=V, width=2); el(g, 8, 7, 13, 12, V); el(g, 9, 8, 11, 10, W); g.line([(7, 19), (14, 19)], fill=V); g.polygon([(3, 3), (0, 6), (4, 8)], fill=V); g.polygon([(18, 3), (21, 6), (17, 8)], fill=V)
    elif id == "auco5": [g.line([(x, y), (x + a, y + 3)], fill=W, width=2) for x, y, a in ((9, 7, -2), (12, 7, 2), (7, 12, -2), (13, 12, 2), (10, 15, 0))]; g.line([(8, 2), (13, 2)], fill=V, width=2); el(g, 9, 3, 12, 6, V)
    elif id == "long4": g.line([(7, 15), (9, 11), (12, 12), (14, 8)], fill=V, width=2); g.point((14, 7), fill=C("#e0302a")); g.line([(6, 19), (15, 19)], fill=V); g.line([(7, 3), (14, 3)], fill=V)
    elif id == "casa4": [g.rectangle([x, y, x + 3, y + 3], fill=C(k)) for x, y, k in ((6, 6, "#ffc85a"), (12, 9, "#c8642a"), (7, 13, "#c8642a"), (12, 15, "#ffc85a"))]; g.line([(6, 4), (15, 13)], fill=C("#ffe8b0"))
    elif id == "sat4": [g.point(q, fill=W) for q in ((6, 8), (14, 8), (6, 13), (14, 13), (10, 17))]; g.line([(10, 5), (10, 19)], fill=C("#4a5470")); g.line([(4, 3), (7, 5)], fill=l, width=2)
    elif id == "lac3a": g.ellipse([6, 7, 14, 15], outline=V); g.polygon([(10, 8), (11, 10), (13, 11), (11, 12), (10, 14), (9, 12), (7, 11), (9, 10)], fill=V)
    elif id == "cong3": [(el(g, x, y, x + 3, y + 3, V), g.point((x + 1, y + 1), fill=C("#2a3a9a"))) for x, y in ((8, 7), (5, 11), (12, 11), (8, 14), (3, 15), (14, 15))]
    elif id == "co3": [g.line([(x, y), (x + 2, y + 3)], fill=l) for x, y in ((5, 9), (9, 7), (13, 10), (4, 13), (8, 13), (12, 14))]
    elif id == "than3": g.polygon([(9, 3), (12, 3), (12, 11), (9, 11)], fill=C("#ffe8b0")); g.line([(6, 12), (15, 12)], fill=C("#5ab86a"), width=2); g.line([(10, 13), (8, 19)], fill=C("#5ab86a"), width=2)
    elif id == "hinh4": sao(15, 6, W); sao(5, 13, W); g.line([(8, 11), (12, 13)], fill=W)
    elif id == "dia3": el(g, 7, 4, 14, 11, C("#f8d0a0")); g.point([(9, 7), (12, 7)], fill=INK); g.line([(9, 9), (12, 9)], fill=C("#c8322e")); el(g, 6, 11, 15, 18, C("#e0503a")); g.line([(8, 14), (13, 14)], fill=V)
    elif id == "voi3": g.line([(4, 13), (17, 13)], fill=C("#a8302a"), width=2); [el(g, x, 6, x + 2, 8, W) for x in (9, 12)]; g.arc([8, 0, 13, 4], 0, 360, fill=V)
    elif id == "coi3": g.rectangle([0, 0, 21, 21], fill=(0, 0, 0, 0)); g.polygon([(1, 17), (4, 20), (18, 9), (20, 2), (12, 5)], fill=c); el(g, 12, 1, 20, 9, d); el(g, 14, 2, 19, 7, C("#4a2f20")); g.line([(4, 17), (13, 7)], fill=l, width=2); g.line([(5, 14), (8, 17)], fill=C("#e0402e"), width=2); g.point((1, 17), fill=W)
    elif id == "cakho3": g.rectangle([0, 0, 21, 21], fill=(0, 0, 0, 0)); el(g, 1, 7, 20, 20, c); el(g, 2, 5, 19, 12, C("#4a2418")); g.polygon([(5, 9), (12, 6), (15, 8), (18, 6), (18, 11), (15, 9), (11, 11)], fill=C("#e0a050")); g.point((7, 8), fill=INK); g.line([(5, 14), (8, 17)], fill=l, width=2); [g.line([(x, 0), (x + 1, 2), (x, 4)], fill=C("#dfe8f4")) for x in (8, 13)]
    elif id == "nuong2": g.rectangle([0, 0, 21, 21], fill=(0, 0, 0, 0)); g.line([(2, 20), (19, 3)], fill=C("#d8c070"), width=2); [(el(g, x - 3, y - 3, x + 3, y + 3, C("#a8482a")), el(g, x - 2, y - 2, x, y, C("#e8905a"))) for x, y in ((6, 16), (10, 11), (15, 7))]
    elif id == "bac2": g.rectangle([0, 0, 21, 21], fill=(0, 0, 0, 0)); g.arc([4, 0, 17, 9], 180, 360, fill=C("#c84a3a"), width=2); g.polygon([(1, 5), (5, 4), (10, 7), (15, 4), (20, 5), (18, 12), (10, 14), (3, 12)], fill=c); g.line([(4, 6), (10, 9), (17, 6)], fill=W); el(g, 9, 9, 12, 12, C("#5a8ad0")); [g.line([(x, 13), (x, 18 + (x == 10) * 2)], fill=l) for x in (5, 10, 15)]; [g.rectangle([x - 1, 17 + (x == 10) * 2, x + 1, 19 + (x == 10)], fill=c) for x in (5, 10, 15)]      # khanh bac deo co
    elif id == "rua4": el(g, 4, 0, 17, 8, C("#3f8a5a")); [g.line(q, fill=C("#a8e08a")) for q in ([(7, 1), (10, 4)], [(14, 1), (11, 4)], [(10, 4), (10, 7)], [(5, 5), (10, 4)], [(16, 5), (11, 4)])]
    elif id == "kho4": [g.polygon([(x, 16), (x + 3, 16), (x + 1, 20)], fill=C("#2a2a3a")) for x in (2, 6, 10, 14, 17)]; g.rectangle([7, 2, 14, 4], fill=C("#e0302a")); g.line([(10, 5), (10, 14)], fill=C("#c8d8e8"))      # hac trang: chop canh den, mao do
    elif id == "ao4": [g.line([(x, y), (x + 2, y + 2), (x + 4, y)], fill=C("#c8a868")) for x, y in ((8, 7), (5, 11), (11, 11), (3, 15), (8, 15), (13, 15))]; g.rectangle([7, 2, 14, 4], fill=C("#6a9ad0"))
    elif id == "kho2": [g.line([(x, y + (x % 4 > 1) * 2), (x + 2, y + (x % 4 < 2) * 2)], fill=C(k)) for y, k in ((8, "#ffe07a"), (12, "#4ad0c0"), (16, "#ffe07a")) for x in range(6, 15, 2)]
    elif id == "ao2": [g.line(q, fill=l) for q in ([(6, 8), (15, 17)], [(6, 13), (10, 17)], [(10, 7), (15, 12)], [(15, 8), (6, 17)], [(15, 13), (11, 17)], [(11, 7), (6, 12)])]
    elif id == "ao3": [g.line([(x, y), (x + 2, y + 2)], fill=d) for y in (7, 11, 15) for x in (5, 9, 13)]; [g.line([(x + 2, y), (x, y + 2)], fill=V) for y in (9, 13) for x in (6, 10, 14)]
    elif id == "to3": g.rectangle([9, 8, 14, 13], fill=C("#a07a5a")); [g.point(q, fill=W) for q in ((8, 8), (8, 11), (15, 9), (15, 12), (10, 14), (13, 14))]; g.line([(4, 3), (7, 5)], fill=C("#c89a6a"), width=2); g.line([(17, 3), (14, 5)], fill=C("#c89a6a"), width=2)
    elif id == "trau2": g.rectangle([0, 0, 21, 21], fill=(0, 0, 0, 0)); g.polygon([(2, 16), (4, 6), (10, 1), (16, 6), (19, 16), (10, 20)], fill=c); g.polygon([(2, 16), (10, 9), (19, 16), (10, 20)], fill=d); g.line([(10, 2), (10, 9)], fill=l); g.line([(5, 7), (9, 9)], fill=l); g.line([(15, 7), (11, 9)], fill=l); el(g, 7, 9, 14, 16, C("#ff9a3a")); el(g, 9, 11, 12, 14, C("#fff0d0"))      # canh phuong, ruot cau
    elif id == "ngoc4": g.rectangle([0, 0, 21, 21], fill=(0, 0, 0, 0)); g.pieslice([1, 3, 20, 27], 180, 360, fill=C("#7a8ab8")); g.pieslice([1, 0, 20, 20], 0, 180, fill=C("#e8b0c8")); [g.line([(10, 19), (x, 12)], fill=C("#b8708c")) for x in (4, 7, 13, 16)]; el(g, 5, 4, 15, 14, C("#fff8f0")); el(g, 7, 5, 10, 8, W); g.arc([5, 4, 15, 14], 20, 110, fill=C("#b8c0e8"), width=2); [g.line([(x, 3), (x + (x > 10) - (x < 10), 0)], fill=V) for x in (4, 16)]
    elif id == "nieu4": el(g, 4, 0, 17, 7, C("#fffbe8")); g.rectangle([3, 6, 18, 8], fill=C("#fff0a0")); [g.point(q, fill=C("#d8c8a0")) for q in ((8, 3), (12, 2), (13, 5), (7, 5))]; g.line([(5, 13), (16, 13)], fill=C("#c8802a"))
    elif id == "can3": [g.line(q, fill=C("#e8d088"), width=2) for q in ([(9, 3), (5, 0)], [(12, 3), (17, 0)])]; g.line([(6, 7), (15, 7)], fill=C("#e0402e"), width=2)
    elif id == "dao4b": g.rectangle([0, 0, 21, 21], fill=(0, 0, 0, 0)); g.polygon([(10, 1), (17, 6), (19, 12), (16, 18), (10, 20), (4, 18), (1, 12), (4, 6)], fill=c); g.polygon([(10, 1), (15, 5), (12, 8), (7, 7)], fill=C("#ff6a8a")); g.line([(10, 3), (12, 8), (11, 14)], fill=C("#e85a80")); g.polygon([(10, 19), (3, 21), (1, 16)], fill=C("#5aa04a")); g.polygon([(10, 19), (18, 21), (19, 16)], fill=C("#7ac85a")); el(g, 4, 8, 7, 12, W)
    elif id == "no4": g.line([(5, 16), (11, 10)], fill=C("#3a8ae0"), width=2); [g.polygon([(x, y), (x - 4, y + 1), (x - 1, y + 4)], fill=C("#8af0ff")) for x, y in ((16, 1), (20, 5))]      # ba mui ten mot luc
    elif id == "giay4": el(g, 5, 5, 16, 11, W); el(g, 9, 6, 12, 9, C("#ff6a6a")); g.line([(1, 13), (20, 13)], fill=C("#8ac85a"))


def mon_to(g, id):
    W, V = C("#ffffff"), C("#ffe07a")
    if id == "canh2": g.polygon([(4, 9), (10, 7), (13, 9), (10, 11), (5, 10)], fill=C("#8a96a8")); g.polygon([(12, 9), (16, 7), (15, 11)], fill=C("#8a96a8")); [g.point(q, fill=C("#e0402e")) for q in ((14, 8), (6, 8), (9, 11))]
    elif id == "nam3": g.rectangle([0, 0, 21, 21], fill=(0, 0, 0, 0)); g.polygon([(6, 21), (8, 16), (10, 19), (12, 15), (14, 21)], fill=C("#ff9a2a")); g.polygon([(1, 9), (20, 9), (17, 17), (4, 17)], fill=C("#8a93a8")); g.line([(4, 11), (6, 15)], fill=W); el(g, 1, 5, 20, 12, C("#c8d0e0")); el(g, 3, 6, 18, 11, C("#b8582a")); [(g.rectangle([x + 1, 5, x + 3, 9], fill=C("#fff0d8")), g.pieslice([x - 1, y, x + 5, y + 7], 180, 360, fill=C(k))) for x, y, k in ((3, 2, "#8a5434"), (8, 0, "#f0dcc0"), (13, 2, "#c86a3a"))]      # noi lau, lua duoi day
    elif id == "pho3": [g.arc([3 + i * 3, 7, 9 + i * 3, 12], 180, 360, fill=C("#ffffff")) for i in range(4)]; [g.rectangle([x, 8, x + 3, 9], fill=C("#b86a5a")) for x in (5, 11)]; [g.point(q, fill=C("#4a9a4a")) for q in ((9, 8), (15, 9), (8, 11), (13, 11))]
    elif id == "che3": g.rectangle([0, 0, 21, 21], fill=(0, 0, 0, 0)); g.polygon([(4, 5), (17, 5), (14, 16), (7, 16)], fill=C("#d8f0ff")); g.polygon([(5, 8), (16, 8), (14, 15), (7, 15)], fill=C("#f8b8cc")); g.rectangle([9, 16, 12, 18], fill=C("#a8c8e0")); g.rectangle([6, 19, 15, 20], fill=C("#d8f0ff")); [el(g, x, y, x + 3, y + 3, W) for x, y in ((7, 9), (11, 8), (9, 12))]; g.polygon([(10, 6), (4, 3), (8, 2), (10, 0), (13, 2), (17, 3), (11, 6)], fill=C("#ff7aa8")); g.point((10, 4), fill=V)      # coc che, bong sen
    else: g.rectangle([0, 0, 21, 21], fill=(0, 0, 0, 0)); g.polygon([(1, 14), (20, 14), (15, 18), (6, 18)], fill=C("#ffd23f")); g.rectangle([8, 18, 13, 20], fill=C("#c8862a")); g.line([(1, 14), (20, 14)], fill=C("#fff4b0")); [(el(g, x, y, x + 6, y + 6, C("#ffa8b8")), g.line([(x + 3, y), (x + 3, y + 2)], fill=C("#e8406a"))) for x, y in ((2, 8), (8, 8), (13, 8), (5, 4), (10, 4), (8, 0))]; g.line([(12, 1), (15, 0)], fill=C("#5ac04a"), width=2)      # mam vang chat dao tien


def nhan(g, c, d, l, id):                                                   # nhan: vong nghieng, mat nhan moi chiec mot kieu
    W, V = C("#ffffff"), C("#ffe07a"); g.ellipse([3, 7, 18, 20], outline=c, width=3); g.arc([3, 7, 18, 20], 20, 120, fill=d, width=3); g.arc([4, 8, 17, 19], 170, 250, fill=l)
    def ngoc(k, n=3): q = C(k); g.polygon([(10 - n, 5), (10, 5 - n), (11, 5 - n), (11 + n, 5), (11, 5 + n), (10, 5 + n)], fill=q); g.line([(10 - n + 1, 5), (10, 5 - n + 1)], fill=W); g.point((12, 7), fill=dark(q))
    if id == "co1": g.line([(8, 7), (4, 2)], fill=l, width=2); g.line([(12, 7), (17, 1)], fill=c, width=2); g.line([(10, 7), (11, 2)], fill=l)
    elif id == "oc1": el(g, 6, 2, 15, 10, c); g.arc([8, 4, 13, 9], 0, 300, fill=d); g.point((10, 6), fill=d)
    elif id == "bac2n": g.polygon([(5, 6), (10, 3), (14, 6), (10, 9)], fill=l); g.polygon([(13, 6), (17, 3), (17, 9)], fill=l); g.point((8, 5), fill=INK)
    elif id == "sung2": g.polygon([(6, 9), (9, 3), (17, 1), (13, 5), (13, 9)], fill=l)
    elif id == "ngoc3n": g.ellipse([3, 6, 18, 20], outline=c, width=5); g.arc([4, 7, 17, 19], 170, 260, fill=W); g.arc([4, 7, 17, 19], 10, 100, fill=d, width=2)
    elif id == "dong3n": g.rectangle([0, 0, 21, 21], fill=(0, 0, 0, 0)); g.rectangle([1, 8, 20, 12], fill=c); g.pieslice([1, 5, 20, 19], 0, 180, fill=c); el(g, 1, 3, 20, 12, d); g.arc([1, 3, 20, 12], 0, 360, fill=l, width=2); el(g, 5, 5, 16, 10, (0, 0, 0, 0)); [g.line([(x, 13), (x + 2, 16), (x + 4, 13)], fill=V) for x in (2, 6, 10, 14)]; g.line([(6, 18), (15, 18)], fill=d)      # ban rong, khac rang cua
    elif id == "trau3n": g.polygon([(10, 8), (4, 5), (6, 0), (11, 2)], fill=C("#5aae4a")); g.polygon([(10, 8), (17, 5), (15, 0), (10, 2)], fill=C("#7ac85a")); el(g, 8, 4, 13, 9, C("#ff6a4a"))
    elif id == "phach3n": g.rectangle([4, 0, 17, 10], fill=C("#8a4a14")); g.rectangle([5, 1, 16, 9], fill=C("#ffb83a")); g.polygon([(5, 1), (11, 1), (5, 7)], fill=C("#ffe89a")); g.line([(11, 4), (11, 7)], fill=INK); [g.point(q, fill=INK) for q in ((9, 3), (13, 3), (9, 7), (13, 7), (10, 5), (12, 5))]      # con muoi trong ho phach
    elif id == "ly4n": g.line([(4, 9), (7, 4), (11, 6), (14, 2)], fill=C("#e8a020"), width=3); el(g, 12, 0, 18, 5, V); g.point((15, 2), fill=C("#e0302a")); g.line([(17, 1), (20, 0)], fill=V)
    elif id == "mua4n": g.polygon([(10, 0), (15, 6), (12, 10), (8, 10), (5, 6)], fill=C("#5ab8ff")); g.line([(8, 6), (10, 2)], fill=W, width=2)
    elif id == "caong4n": [g.arc([x, y, x + 6, y + 6], 180, 360, fill=l, width=2) for x, y in ((3, 4), (8, 4), (13, 4), (6, 1), (10, 1))]; ngoc("#5a8ae0", 2)
    elif id == "trong4n": el(g, 1, -1, 20, 13, C("#8a5a1c")); el(g, 2, 0, 19, 12, V); el(g, 4, 1, 17, 11, c); g.polygon([(10, 1), (12, 4), (17, 6), (12, 7), (10, 11), (9, 7), (4, 6), (9, 4)], fill=W); el(g, 9, 4, 12, 7, C("#d8502a"))
    elif id == "nhat5": [g.line([(10, 5), (10 + 8 * math.cos(a), 5 + 6 * math.sin(a))], fill=C("#ffb03a"), width=2) for a in [i * math.pi / 4 for i in range(8)]]; el(g, 6, 1, 14, 9, C("#ff5a2a")); el(g, 8, 3, 12, 7, C("#fff0a0"))
    elif id == "nguyet5": el(g, 4, 0, 15, 10, C("#fff0c0")); el(g, 8, -1, 17, 8, (0, 0, 0, 0)); g.point([(14, 3), (17, 6)], fill=W); el(g, 12, 2, 15, 5, C("#ff9ad0"))
    else: ngoc("#ff6a8a")


def nguyen_lieu(save):
    W, V, T = C("#ffffff"), C("#ffe07a"), C("#7a5636")
    def ic(n, fn): im, g = new(22, 22); fn(g); save(n, outline(im))
    ic("vl_dava", lambda g: (g.polygon([(1, 17), (4, 9), (9, 11), (8, 19)], fill=C("#e85a6a")), g.polygon([(9, 10), (6, 4), (12, 1), (15, 7)], fill=C("#5ab8ff")), g.polygon([(11, 19), (10, 12), (16, 9), (20, 14), (17, 20)], fill=C("#ffd23f")), g.line([(4, 10), (3, 16)], fill=W), g.line([(8, 4), (12, 2)], fill=W), g.line([(12, 12), (16, 10)], fill=W)))
    ic("vl_keo", lambda g: (g.polygon([(4, 8), (17, 8), (19, 14), (16, 20), (5, 20), (2, 14)], fill=C("#8a5a44")), g.rectangle([5, 5, 16, 8], fill=C("#a87258")), [g.line([(6 + i * 2, 5), (6 + i * 2, 9 + (i * 5) % 7)], fill=C(k), width=2) for i, k in enumerate(("#ff5a5a", "#ffb03a", "#ffe85a", "#6ade7a", "#5ab8ff"))], g.arc([6, 0, 15, 7], 180, 360, fill=C("#ffd8f0"), width=2)))
    ic("vl_loi", lambda g: (g.polygon([(10, 0), (13, 7), (21, 10), (13, 13), (10, 21), (7, 13), (0, 10), (7, 7)], fill=C("#7a3ad0")), g.polygon([(10, 3), (12, 8), (17, 10), (12, 12), (10, 17), (8, 12), (3, 10), (8, 8)], fill=C("#c08aff")), el(g, 7, 7, 13, 13, C("#ffe07a")), el(g, 8, 8, 11, 11, W), [g.point(q, fill=V) for q in ((3, 3), (17, 3), (3, 17), (17, 17))]))
    ic("vl_manh", lambda g: (g.polygon([(3, 15), (6, 4), (13, 1), (12, 7), (18, 9), (14, 18), (8, 20)], fill=C("#c8322c")), g.polygon([(6, 14), (8, 6), (12, 3), (10, 9), (15, 10), (12, 16)], fill=C("#ff6a4a")), g.line([(8, 7), (11, 4)], fill=W), g.line([(8, 15), (12, 14)], fill=V, width=2), g.polygon([(17, 1), (18, 3), (20, 4), (18, 5), (17, 7), (16, 5), (14, 4), (16, 3)], fill=V)))      # manh vo cua do Than Thoai
    ic("vl_mai", lambda g: (g.polygon([(2, 13), (13, 4), (20, 8), (9, 18)], fill=C("#a8b4c8")), g.polygon([(2, 13), (9, 18), (9, 21), (2, 16)], fill=C("#6a7488")), g.polygon([(9, 18), (20, 8), (20, 11), (9, 21)], fill=C("#84909f")), g.line([(6, 13), (14, 7)], fill=W, width=2), g.polygon([(16, 0), (17, 3), (20, 4), (17, 5), (16, 8), (15, 5), (12, 4), (15, 3)], fill=V)))
    def la(n, mau, ve):                                                    # la bua: giay vang, dau son, hinh o giua
        def f(g): g.polygon([(5, 1), (16, 1), (17, 20), (14, 18), (11, 20), (8, 18), (4, 20)], fill=C("#ffe89a")); g.rectangle([5, 1, 16, 4], fill=C(mau)); g.line([(5, 5), (5, 17)], fill=C("#fff8d8")); ve(g)
        ic(n, f)
    la("vl_giu", "#3a7ad0", lambda g: (g.polygon([(6, 7), (15, 7), (14, 13), (10, 17), (7, 13)], fill=C("#3a7ad0")), g.line([(8, 10), (10, 13), (13, 8)], fill=W, width=2)))
    la("vl_may", "#3a9a4a", lambda g: [el(g, x, y, x + 4, y + 4, C("#3fae4f")) for x, y in ((6, 7), (11, 7), (6, 11), (11, 11))] + [g.line([(10, 11), (12, 17)], fill=C("#2a7a3a"))])
    la("vl_ho", "#8a4ac0", lambda g: (el(g, 6, 7, 15, 16, C("#8a4ac0")), el(g, 8, 9, 13, 14, C("#ffe89a")), g.rectangle([10, 6, 11, 17], fill=C("#8a4ac0"))))
    la("vl_luc", "#d8402e", lambda g: (el(g, 6, 7, 14, 14, C("#d8402e")), g.line([(13, 11), (15, 14), (13, 17)], fill=C("#d8402e"), width=2), g.line([(9, 13), (8, 16)], fill=W, width=2), g.point((11, 9), fill=W)))
    ic("vl_thit", lambda g: (g.line([(14, 14), (18, 18)], fill=C("#f8f0e0"), width=4), el(g, 16, 15, 20, 19, C("#f8f0e0")), el(g, 1, 2, 16, 16, C("#a83a34")), el(g, 3, 3, 14, 13, C("#d8584a")), el(g, 5, 5, 10, 9, C("#f0a090")), g.arc([2, 3, 16, 16], 20, 100, fill=C("#ffe0c8"), width=2)))
    ic("vl_ca", lambda g: (g.polygon([(1, 5), (6, 10), (1, 16), (8, 13), (8, 8)], fill=C("#4a7ab0")), el(g, 5, 5, 20, 16, C("#6aa8d8")), g.pieslice([5, 5, 20, 16], 10, 170, fill=C("#d8ecf8")), g.polygon([(10, 6), (13, 2), (15, 6)], fill=C("#4a7ab0")), g.rectangle([16, 8, 17, 9], fill=INK), [g.arc([x, 8, x + 4, 13], 90, 270, fill=C("#4a7ab0")) for x in (9, 12)]))
    ic("vl_rau", lambda g: ([g.polygon([(10, 19), (x, y), (x + 4, y - 3), (x + 7, y + 1)], fill=C(k)) for x, y, k in ((1, 7, "#3f8a3a"), (11, 6, "#4a9a42"), (6, 4, "#6abf52"))], g.line([(10, 18), (9, 4)], fill=C("#d8f0a8")), g.line([(10, 18), (4, 7)], fill=C("#a8d880")), g.line([(10, 18), (15, 7)], fill=C("#a8d880")), g.rectangle([7, 16, 13, 18], fill=C("#d8483a"))))
    ic("vl_nam", lambda g: (g.polygon([(8, 10), (13, 10), (14, 20), (7, 20)], fill=C("#f4e8d0")), g.pieslice([1, 1, 20, 20], 180, 360, fill=C("#8a5434")), g.rectangle([2, 10, 19, 12], fill=C("#d8b890")), [g.line([(x, 4 + abs(x - 10) // 3), (x + 2, 6 + abs(x - 10) // 3)], fill=C("#e8c8a0")) for x in (5, 9, 13)], g.line([(9, 13), (9, 18)], fill=W)))
    ic("vl_tieu", lambda g: (g.line([(10, 1), (12, 19)], fill=C("#5a8a3a"), width=2), [el(g, x, y, x + 5, y + 5, C(k)) for x, y, k in ((5, 4, "#4a9a3a"), (12, 6, "#c83a2a"), (6, 9, "#c83a2a"), (12, 12, "#3a2a2a"), (7, 14, "#3a2a2a"))], [g.point(q, fill=W) for q in ((6, 5), (13, 7), (7, 10), (13, 13), (8, 15))], g.polygon([(11, 2), (18, 0), (16, 5)], fill=C("#6ab04a"))))
    ic("vl_mat", lambda g: (el(g, 3, 6, 18, 20, C("#e89a2a")), el(g, 5, 8, 10, 13, C("#ffe08a")), g.rectangle([5, 3, 16, 7], fill=C("#f0dcb0")), g.line([(4, 7), (17, 7)], fill=C("#c8483a"), width=2), [g.polygon([(x, y), (x + 2, y - 2), (x + 4, y), (x + 4, y + 2), (x + 2, y + 4), (x, y + 2)], fill=C("#c87a1a")) for x, y in ((9, 14), (13, 12))]))
    ic("vl_sen", lambda g: (g.line([(10, 13), (12, 20)], fill=C("#5a8a3a"), width=2), g.polygon([(2, 6), (19, 6), (15, 15), (6, 15)], fill=C("#7ab05a")), el(g, 1, 2, 20, 10, C("#a8d07a")), [el(g, x, y, x + 3, y + 2, C("#fff4d8")) for x, y in ((4, 4), (9, 3), (14, 4), (6, 7), (12, 7))]))
    def xu(g): el(g, 1, 2, 20, 20, C("#c8801e")); el(g, 1, 1, 19, 18, C("#ffd23f")); el(g, 3, 3, 17, 16, C("#f0a828")); g.arc([2, 2, 18, 17], 160, 280, fill=C("#fff8d0"), width=2); g.rectangle([8, 7, 12, 12], fill=C("#6a3a14")); [g.line([a, b], fill=C("#ffe89a"), width=2) for a, b in (((10, 4), (10, 5)), ((10, 14), (10, 15)), ((5, 9), (5, 10)), ((15, 9), (15, 10)))]
    ic("xu", xu); ic("vl_xu", xu)
    ic("vl_qua", lambda g: (g.rectangle([3, 9, 18, 19], fill=C("#d8402e")), g.rectangle([2, 6, 19, 10], fill=C("#f0604a")), g.rectangle([9, 6, 12, 19], fill=V), g.line([(10, 6), (5, 2)], fill=V, width=2), g.line([(11, 6), (16, 2)], fill=V, width=2)))


def khoi(g0): _nhap(g0)
