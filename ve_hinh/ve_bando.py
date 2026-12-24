# Ban do the gioi: mot to lon keo duoc, thay hai to giay cu. Moi vung mot hinh rieng lay tu chinh hinh trong game.
# Vi tri cac vung nam o day va duoc ghi vao hinh.json (khoa "bando") de game doc, khong chep hai noi.
import json, math, random
import numpy as np
from PIL import Image, ImageDraw

W, H = 760, 474
O = lambda c, r, dx=0, dy=0: (58 + c * 92 + dx, 40 + r * 63 + dy)
# vung: (cho, dat, [hinh, cao, lech x, lech y] ...)
V = {
    "nui": (O(1, 3, -4), "nui", [("nhu1", 38, -18, 0), ("nhu2", 34, 16, 0), ("bia", 24, 0, 2)]),
    "rung": (O(2, 3, 0, 3), "rung", [("tre1", 36, -16, 0), ("tre2", 38, 14, 0), ("tre3", 28, 0, 3)]),
    "dong": (O(3, 3, 0, -2), "kho", [("nang", 16, 0, -20), ("kho1", 30, -18, 0), ("kho2", 28, 16, 1), ("da2", 14, 0, 2)]),
    "troi": (O(3, 2, 4, 2), "may", [("cong", 38, 0, 0), ("may1", 14, -22, 5), ("may2", 14, 22, 5)]),
    "lang": (O(4, 3, 0, 2), "ruong", [("nha1", 30, -14, -2), ("nha2", 28, 16, 2), ("rom", 18, 0, 5)]),
    "dam": (O(5, 3, -4, -2), "bo", [("nhasan", 32, -10, 0), ("thuyen", 16, 18, 6)]),
    "dao": (O(5, 4, 10, 26), "dao", [("tcau", 38, -8, 0), ("tcau", 30, 8, 2), ("rua", 12, 16, 5)]),
    "loa": (O(5, 2, 0, 2), "ruong", [("ke_de", 14, -26, 4), ("dien", 36, 0, 0), ("co", 22, 28, 4)]),
    "doi": (O(3, 4, 0, 0), "ruong", [("cay1", 26, -20, 0), ("cay2", 24, 18, 2), ("trongda", 20, 0, 3)]),
    "xom": (O(3, 5, 4, -3), "ruong", [("nhasan", 34, 0, 0), ("bep", 14, 24, 4)]),
    "goc": (O(2, 5, 0, 2), "rung", [("cayda", 42, 0, 2)]),
    "hang": (O(1, 5, -2, -3), "nui", [("nhu1", 34, -18, 0), ("dbang", 34, 0, -2), ("nhu2", 26, 20, 2)]),
    "duong": (O(2, 2, 2, 0), "ruong", [("quannuoc", 34, 0, 0)]),
    "songto": (O(2, 1, 6, 2), "bo", [("lieuho", 34, -14, 0), ("dodo", 18, 14, 6)]),
    "dongco": (O(1, 2, 0, 4), "nui", [("nhu2", 30, -20, 0), ("trong", 28, 2, 2), ("nhu1", 26, 22, 2)]),
    "coso": (O(1, 1, 4, 0), "ruong", [("dinh", 32, 0, 0), ("ngua", 18, 26, 6)]),
    "muong": (O(0, 1, 2, 4), "rung", [("nharong", 40, 0, 0)]),
    "sapden": (O(0, 2, 0, 2), "toi", [("caysap1", 34, -16, 0), ("caysap2", 36, 14, 2)]),
    "aobaom": (O(0, 3, -2, 0), "bo", [("caydau", 38, -8, 0), ("senho", 12, 16, 5)]),
    "chudong": (O(0, 4, 4, 2), "toi", [("hu_linh_moc", 34, -14, 2), ("moctinh", 36, 8, 2)]),
    "congmay": (O(2, 0, 0, 4), "may", [("congthi", 32, 0, 0), ("bh_may", 14, -26, 5), ("bh_may", 14, 26, 6)]),
    "dongnang": (O(3, 0, 0, 0), "kho", [("nhatroi", 40, 0, 2)]),
    "bienbac": (O(4, 0, 0, 5), "bo", [("songdu", 22, -14, 2), ("thuyenmuc", 26, 10, 2)]),
    "batchu": (O(5, 0, 2, 2), "nui", [("mangda", 36, -18, 0), ("cotngoc", 42, 2, 0), ("mangda", 30, 20, 2)]),
    "benngan": (O(6, 0, 2, 5), "may", [("dodo", 24, -4, 2), ("saoroi", 16, 18, -10), ("saoroi", 12, -20, -14)]),
    "chanthanh": (O(7, 0, 0, 6), "kho", [("tuongco", 30, -10, 2), ("tuongdo", 28, 20, 2)]),
    "bentrang": (O(7, 1, 2, 4), "bo", [("lieudem", 32, -16, 0), ("dodo", 20, 12, 5)]),
    "tayho": (O(6, 1, 0, 4), "bo", [("chuahoang", 34, 0, 0), ("senho", 12, 24, 6)]),
    "chuadem": (O(6, 2, 4, 2), "toi", [("mieu", 34, 0, 0), ("trusang", 20, -26, 4), ("trusang", 20, 26, 4)]),
    "truongthi": (O(7, 2, 2, 3), "toi", [("leuthi", 26, -18, 2), ("congthi", 30, 10, 0)]),
    "nuilao": (O(7, 3, 0, 0), "nui", [("nhu1", 34, -20, 0), ("nhanui", 28, 4, 2), ("nhu2", 26, 26, 2)]),
    "trangvuong": (O(7, 4, 2, 2), "ruong", [("nhavuong", 36, 0, 0)]),
    "benden": (O(7, 5, 0, 0), "bo", [("thapden", 42, 0, 0), ("dangam", 14, -20, 5), ("dangam", 12, 18, 6)]),
    "damsen": (O(6, 6, 6, -6), "tien", [("daisen", 24, 0, 0), ("senho", 12, -26, 4), ("senho", 12, 26, 2)]),
    "nuida": (O(5, 6, 0, 0), "tien", [("mangda", 34, -18, 0), ("mangda", 40, 2, -1), ("mangda", 30, 20, 1)]),
    "vuondao": (O(4, 6, 0, -4), "tien", [("daotien", 34, -16, 0), ("daotien", 38, 14, 2)]),
    "dinhvo": (O(3, 6, 0, 0), "dem", [("mangda", 38, -14, 0), ("tinhthe", 24, 12, 3), ("mangda", 28, 24, 1)]),
}
NOI = [z.split("-") for z in "nui-rung rung-dong dong-troi dong-lang lang-dam dam-dao dam-loa dong-doi doi-xom xom-goc goc-hang rung-duong duong-songto duong-dongco duong-coso coso-muong muong-sapden sapden-aobaom aobaom-chudong congmay-dongnang dongnang-bienbac bienbac-batchu batchu-benngan benngan-chanthanh chanthanh-bentrang bentrang-tayho tayho-chuadem chuadem-truongthi truongthi-nuilao nuilao-trangvuong trangvuong-benden benden-damsen damsen-nuida nuida-vuondao vuondao-dinhvo".split()]
MAU = {"nui": ("#6f8a62", "#7f9a6c", "#93ab7a"), "rung": ("#3f8a4e", "#4b9a58", "#5dab64"), "kho": ("#c7a45c", "#d6b56a", "#e2c67e"),
       "may": ("#86b6d6", "#9ac6e2", "#b2d8ec"), "ruong": ("#6fae58", "#80bd62", "#94cb70"), "bo": ("#72a868", "#86b876", "#9cc886"),
       "dao": ("#d8c07e", "#e4cf92", "#eedca6"), "toi": ("#45665e", "#50746a", "#5f8476"), "tien": ("#a99ad8", "#bbaee4", "#cfc4ee"), "dem": ("#4c4a80", "#5a5894", "#6c6aa8")}


def _bez(p, q, k):                       # duong cong nhe giua hai cho
    mx, my = (p[0] + q[0]) / 2, (p[1] + q[1]) / 2; dx, dy = q[0] - p[0], q[1] - p[1]; c = (mx - dy * k, my + dx * k); out = []
    for i in range(41):
        t = i / 40; out.append(((1 - t) ** 2 * p[0] + 2 * t * (1 - t) * c[0] + t * t * q[0], (1 - t) ** 2 * p[1] + 2 * t * (1 - t) * c[1] + t * t * q[1]))
    return out


def ve(g0):
    C, noise, tones, outline, save, OUT, index = (g0[k] for k in ("C", "noise", "tones", "outline", "save", "OUT", "index"))
    r = random.Random(77); Y, X = np.mgrid[0:H, 0:W].astype("float32")
    n1 = noise(W, H, 26, 5); n2 = noise(W, H, 9, 6); n3 = noise(W, H, 4, 7); n4 = noise(W, H, 40, 8)
    wx = X + (n1 - .5) * 46 + (n2 - .5) * 16; wy = Y + (n4 - .5) * 46 + (noise(W, H, 9, 9) - .5) * 16
    ks = list(V); D = np.stack([np.hypot(wx - V[k][0][0], (wy - V[k][0][1]) * 1.25) for k in ks]); gan = D.argmin(0); tex = n2 * .5 + n3 * .5
    a = np.zeros((H, W, 3), "uint8")
    for i, k in enumerate(ks):
        m = gan == i; a[m] = tones(tex, MAU[V[k][1]], (.45, .64))[m]
    # vinh bien giua ban do, bien phia dong nam
    bien = np.minimum(np.hypot((wx - 500) / 1.35, wy - 318) - 72, np.minimum(np.hypot(wx - 590, wy - 340) - 60, np.hypot((wx - 690) / 1.6, wy - 420) - 38))
    bien = np.minimum(bien, W + 6 - wx - 26 * (np.clip((Y - 300) / 60, 0, 1)))
    dx, dy = V["dao"][0]; dao = np.hypot((wx - dx) / 1.5, wy - dy) - 23; song = np.full((H, W), 99., "float32")
    for p, q, k, d in ((V["bienbac"][0], (380, 74), .1, 6), ((452, 60), (430, 150), .2, 4), ((430, 150), (478, 262), -.25, 5), ((178, 60), (330, 116), .2, 3.4), ((330, 116), (430, 150), -.2, 3.8), ((20, 262), (150, 330), .2, 3)):
        for x, y in _bez(p, q, k): song = np.minimum(song, np.hypot(X - x, Y - y) + (n3 - .5) * 3 - d)
    nuoc = ((bien < 0) & (dao > 0)) | (song < 0); bo = (((bien < 7) & (bien >= 0)) | ((dao <= 0) & (dao > -5)) | ((song >= 0) & (song < 2)))
    a[bo & ~nuoc] = C("#e6d49a")[:3]; sau = np.minimum(np.abs(bien), dao)
    a[nuoc] = C("#4a9fd0")[:3]; a[nuoc & (bien < -8) & (dao > 8)] = C("#3a8cc4")[:3]; a[nuoc & (bien < -24) & (dao > 18)] = C("#2f7ab4")[:3]
    a[(np.abs(bien + 4) < .9) & (dao > 4) & (n2 > .4)] = C("#bfe6f6")[:3]; a[(np.abs(dao - 4) < .9) & (n2 > .4)] = C("#bfe6f6")[:3]
    im = Image.fromarray(a).convert("RGBA"); g = ImageDraw.Draw(im)
    for _ in range(60):
        x, y = r.randrange(W), r.randrange(H)
        if nuoc[y, min(W - 1, x + 6)] and nuoc[y, x] and bien[y, x] < -8: g.line([(x, y), (x + 5, y)], fill=C("#8ccbe8"))
    # duong di: vien tham, long sang, cham
    for i, (p, q) in enumerate(NOI):
        l = _bez(V[p][0], V[q][0], .12 if i % 2 else -.12); thuy = "dao" in (p, q)
        if not thuy: g.line(l, fill=C("#5a4a3a"), width=5); g.line(l, fill=C("#e8d2a0"), width=3)
        else:
            for j in range(0, 40, 4): g.line([l[j], l[j + 1]], fill=C("#f4ecd0"), width=2)
    # cay coi, nui nho rai quanh, tranh cho cac vung va duong
    _k = {}
    def hinh(n, cao):
        if (n, cao) not in _k:
            v = index[n]; s = Image.open(f"{OUT}/{n}.png").convert("RGBA").crop((0, 0, v["w"], v["h"])); s = s.crop(s.getbbox())
            if s.height > cao:
                s = s.resize((max(1, round(s.width * cao / s.height)), cao), Image.LANCZOS); b = np.array(s); b[..., 3] = np.where(b[..., 3] > 110, 255, 0); s = outline(Image.fromarray(np.pad(b, ((1, 1), (1, 1), (0, 0)))))
            _k[n, cao] = s
        return _k[n, cao]
    def dat(n, cao, x, y, bong=True):
        s = hinh(n, cao); w = s.width
        if bong: o = Image.new("RGBA", im.size); ImageDraw.Draw(o).ellipse([x - w * .42, y - 3, x + w * .42, y + 3], fill=(20, 24, 40, 80)); im.alpha_composite(o)
        im.alpha_composite(s, (max(0, min(W - w, int(x - w / 2))), max(0, min(H - s.height, int(y - s.height)))))
    duong = np.full((H, W), 99., "float32")
    for i, (p, q) in enumerate(NOI):
        for x, y in _bez(V[p][0], V[q][0], .12 if i % 2 else -.12): duong = np.minimum(duong, np.hypot(X - x, Y - y))
    CAY = {"nui": ("nhu1", "nhu2", "da2"), "rung": ("cay1", "cay2", "tre3"), "kho": ("kho1", "da2"), "may": ("may1", "may2"), "ruong": ("cay1", "cay2", "rom"), "bo": ("cay2", "cay1"), "dao": (), "toi": ("caysap1", "cay2d", "kho1d"), "tien": ("bh_may", "daotien"), "dem": ("mangda", "kho1d")}
    ds = []
    for _ in range(5200):
        x, y = r.randrange(10, W - 10), r.randrange(20, H - 4)
        if duong[y, x] < 11 or nuoc[max(0, y - 6):y + 3, max(0, x - 9):x + 10].any() or bo[y, x]: continue
        if any(abs(x - V[k][0][0]) < 46 and -34 < y - V[k][0][1] < 26 for k in ks) or any(abs(x - u) < 17 and abs(y - v) < 12 for u, v, _ in ds): continue
        c = CAY[V[ks[gan[y, x]]][1]]
        if c: ds.append((x, y, r.choice(c)))
    for x, y, n in sorted(ds, key=lambda z: z[1]): dat(n, r.randint(13, 18), x, y)
    for n, cao, x, y in (("ngudot", 14, 560, 300), ("thuyenchai", 16, 600, 372), ("nien", 0, 0, 0), ("moneo", 0, 0, 0)):
        if cao: dat(n, cao, x, y, False)
    for k in ks:
        (x, y), _, h = V[k]
        for n, cao, dx, dy in sorted(h, key=lambda z: z[3]): dat(n, cao, x + dx, y + 8 + dy, dy > -10)
    # hoa gio goc duoi trai
    cx, cy = 60, 418; g = ImageDraw.Draw(im)
    for i in range(8):
        t = i * math.pi / 4; d = 24 if i % 2 == 0 else 13; e = .28
        g.polygon([(cx + math.cos(t) * d, cy + math.sin(t) * d), (cx + math.cos(t + e * 1.6) * 6, cy + math.sin(t + e * 1.6) * 6), (cx, cy)], fill=C("#f4e6bc")); g.polygon([(cx + math.cos(t) * d, cy + math.sin(t) * d), (cx + math.cos(t - e * 1.6) * 6, cy + math.sin(t - e * 1.6) * 6), (cx, cy)], fill=C("#a8433c"))
    save("bando", im); im.resize((W // 8, H // 8), Image.LANCZOS).save(f"{OUT}/bando_nho.png"); index["bando_nho"] = {"w": W // 8, "h": H // 8, "n": 1, "rows": 1}
    s = Image.new("RGBA", (22, 22)); d = ImageDraw.Draw(s)          # bieu tuong cap do: huy hieu mui ten len
    d.polygon([(10, 1), (19, 5), (18, 15), (10, 21), (2, 15), (1, 5)], fill=C("#6a3ac8")); d.polygon([(10, 3), (17, 6), (16, 14), (10, 18), (4, 14), (3, 6)], fill=C("#9a6af0"))
    d.polygon([(10, 5), (15, 10), (12, 10), (12, 15), (8, 15), (8, 10), (5, 10)], fill=C("#ffe14d")); save("i_cap", outline(s))
    s = Image.new("RGBA", (64, 40)); d = ImageDraw.Draw(s)          # dam may che vung chua toi
    for x0, y0, x1, y1 in ((2, 14, 34, 34), (28, 12, 62, 34), (12, 4, 46, 28), (8, 20, 56, 38)): d.ellipse([x0, y0, x1, y1], fill=C("#8a90a8"))
    for x0, y0, x1, y1 in ((4, 13, 32, 30), (30, 11, 60, 30), (14, 3, 44, 24), (10, 18, 54, 34)): d.ellipse([x0, y0, x1, y1], fill=C("#b4bacd"))
    for x0, y0, x1, y1 in ((16, 4, 36, 16), (32, 12, 50, 20)): d.ellipse([x0, y0, x1, y1], fill=C("#ccd2e0"))
    save("bando_may", s)
    return {"cho": {k: [round(V[k][0][0]), round(V[k][0][1])] for k in ks}, "noi": [[p, q, .12 if i % 2 else -.12] for i, (p, q) in enumerate(NOI)]}


if __name__ == "__main__":               # xem nhanh, khong can ve lai ca bo hinh: python3 ve_bando.py <thu muc hinh>
    import sys, ast, os
    OUT = sys.argv[1]; J = json.load(open(f"{OUT}/hinh.json")); index = J["spr"]
    src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "ve.py")).read(); t = ast.parse(src)
    ns = {"np": np, "Image": Image, "ImageDraw": ImageDraw, "random": random, "math": math}
    for x in t.body:
        if isinstance(x, ast.FunctionDef) and x.name in ("C", "outline", "noise", "tones") or isinstance(x, ast.Assign) and getattr(x.targets[0], "id", "") == "INK": exec(compile(ast.Module([x], []), "ve", "exec"), ns)
    def save(n, im): im.save(f"{OUT}/{n}.png"); index[n] = {"w": im.width, "h": im.height, "n": 1, "rows": 1}
    ns.update(save=save, OUT=OUT, index=index); J["bando"] = ve(ns)
    json.dump(J, open(f"{OUT}/hinh.json", "w"), ensure_ascii=False, separators=(",", ":"))
