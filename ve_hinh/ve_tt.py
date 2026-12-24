"""Hinh nhung nguoi trong truyen chua co mat trong tran, dung cho bang Tro Thu: tt_<so thu tu>. ve.py goi hinh(g)."""
from PIL import Image, ImageDraw

DEN, NAU, TRANG = "#1e1826", "#3a2a24", "#eceaf0"
DA, NGAM, HONG = "#e8b98a", "#b87a52", "#f4d4b8"
# so: (toc, ao, quan, tuy chon, do cam tay, mau do cam)
NGUOI = {
    1: (NAU, "#8a7a68", "#5a4e44", dict(skin="#a8806a", beard="#5a4838", trim="#d8b070"), "cot", "#b0a08c"),
    2: (DEN, "#a86a3a", "#5a3a28", dict(skin=NGAM, scarf="#e0a040", beard=DEN), "xeng", "#c8a070"),
    3: ("#c84a20", "#ffb03a", "#e86a2a", dict(skin=HONG, bun=True, skirt=True, trim="#fff0a0", scarf="#ffe14d"), "mattroi", "#ffd23f"),
    6: (DEN, "#d8b04a", "#7a9a3a", dict(skin=HONG, bun=True, skirt=True, trim="#fff0b0"), "lua", "#ffd84a"),
    7: ("#d8d4dc", "#b85a7a", "#6a3a5a", dict(skin="#e0b088", bun=True, skirt=True, trim="#ffd8a0"), "bat", "#e8d8c0"),
    8: (DEN, "#f4f0ff", "#8ad0c0", dict(skin=HONG, bun=True, skirt=True, trim="#ffd86a", scarf="#ffd86a"), "trung", "#fff4d8"),
    9: (DEN, "#2a8a9a", "#1e5a78", dict(skin=DA, beard=DEN, trim="#ffd86a", hat="#ffd23f", armor="#4ac0b0"), "kiem", "#a8f0e8"),
    12: (DEN, "#2a2a4a", "#1e1e38", dict(skin=DA, trim="#f05a7a", scarf="#e8e4f0"), "khen", "#c89a5a"),
    29: (DEN, "#6a9ad0", "#4a6a9a", dict(skin=HONG, trim="#ffffff", hat="#2a2a3a"), "sach", "#fff0d0"),
    31: (DEN, "#c8382e", "#7a2424", dict(skin="#d89a70", beard=DEN, hat="#2a1a1a", trim="#ffd23f", skirt=True), "ca", "#ff8a4a"),
    32: ("#d8b090", "#a8784a", "#8a5e38", dict(skin=HONG, skirt=True, trim="#e8c890"), "chuong", "#d8a83a"),
    33: (DEN, "#6a8a9a", "#4a4a5a", dict(skin=DA, scarf="#c8d8e0"), "gao", "#8ad0f0"),
    34: (DEN, "#a88a5a", "#6a5a44", dict(skin=NGAM, scarf="#8a6a3a"), "tui", "#ffd23f"),
    35: ("#8a8490", "#8a7a5a", "#5a4e3e", dict(skin=NGAM, beard="#c8c0c8", hat="#d8c088"), "ngoc", "#a8f0ff"),
    36: (DEN, "#4a9a5a", "#3a5a4a", dict(skin=HONG, trim="#ffe08a", bun=True), "chim", "#e8c060"),
    37: (DEN, "#c890b8", "#7a5a8a", dict(skin=DA, trim="#f0e0f0"), "vusua", "#8a5ab0"),
    38: ("#e8e0d8", "#f0ece4", "#a89a8a", dict(skin=DA, beard="#f8f4ec", trim="#c8a070"), "sao", "#c8a060"),
    39: (DEN, "#c85a3a", "#6a3a3a", dict(skin=DA, scarf="#ffd08a"), "luoihai", "#d0d8e8"),
    42: (DEN, "#f0e8d8", "#d8a83a", dict(skin="#d8a078", bun=True, skirt=True, trim="#ffd23f", hat="#ffd23f"), "sen", "#ffb8d0"),
    43: (DEN, "#c83a5a", "#7a2a4a", dict(skin="#d8a078", bun=True, skirt=True, trim="#ffd23f", scarf="#ffd23f"), "quat", "#8ae0c0"),
    44: ("#d8b090", "#e8963a", "#b86a2a", dict(skin=DA, skirt=True, trim="#fff0c0"), "gay", "#b8884a"),
    45: ("#c8a080", "#c87a3a", "#8a5030", dict(skin=NGAM, skirt=True, trim="#ffe0a0", beard="#4a3a34"), "tuidong", "#d89a4a"),
    47: (DEN, "#3a6ab0", "#2a4470", dict(skin=HONG, trim="#ffd86a", armor="#8ab8e0", scarf="#ffd86a"), "co", "#ff5a4a"),
    51: (DEN, "#d8a02a", "#8a5a1e", dict(skin=DA, beard=DEN, trim="#fff0a0", armor="#b8782a", hat="#ffd23f"), "kiem", "#c8f0ff"),
    53: (DEN, "#7a3a8a", "#4a2a5a", dict(skin=HONG, bun=True, skirt=True, trim="#ff9ac0", scarf="#f0e0ff"), "khan", "#ff8ab0"),
    54: (DEN, "#2a3a6a", "#1e2a4a", dict(skin=DA, trim="#ff9a6a", scarf="#3a4a8a"), "khen", "#d8a860"),
    55: (DEN, "#2a4a8a", "#c83a6a", dict(skin=HONG, bun=True, skirt=True, trim="#5ae0c0", scarf="#ffffff"), "o", "#ff6a8a"),
    56: (DEN, "#3a4a7a", "#2a3450", dict(skin=NGAM, trim="#e8e0f0", scarf="#c8453c"), "duoc", "#ffb03a"),
    58: (DEN, "#b83a2a", "#2a2028", dict(skin=NGAM, trim="#ffd23f", scarf="#ffd23f"), "khien", "#c88a3a"),
    60: (DEN, "#8a4a2a", "#3a2a28", dict(skin=NGAM, trim="#f0c060", scarf="#f04a3a"), "giao", "#d8d0c0"),
    61: (DEN, "#5a6a3a", "#3a3a28", dict(skin=NGAM, trim="#e0c070", bun=True), "sung", "#e8d8b8"),
    62: (DEN, "#c8502a", "#4a2a24", dict(skin=NGAM, trim="#ffe08a", armor="#8a3a24"), "khien", "#e87a3a"),
    63: (DEN, "#4a8a4a", "#2a4a38", dict(skin="#c89068", bun=True, skirt=True, trim="#ffd86a", scarf="#ff7a9a"), "hoa", "#ff9ac0"),
    64: (DEN, "#e8e0d0", "#8a4a5a", dict(skin=NGAM, trim="#ffd23f", hat="#d8a83a", skirt=True, beard=DEN), "gao", "#7ac8f0"),
    69: (DEN, "#5a8a4a", "#3a5a34", dict(skin=DA, beard=DEN, trim="#f0e0a0", skirt=True), "batquai", "#f8f4e8"),
    70: (NAU, "#6a9a3a", "#4a6a2a", dict(skin=NGAM, beard=NAU, trim="#d8e08a"), "lua", "#c8e06a"),
    71: (DEN, "#a84a24", "#5a2a1e", dict(skin=NGAM, beard=DEN, trim="#ffb04a"), "duoc", "#ff8a2a"),
    72: (DEN, "#e8b82a", "#a87a1e", dict(skin=DA, beard=DEN, trim="#fff0b0", hat="#2a2434", skirt=True), "kiem", "#ffe9a0"),
    73: (DEN, "#e8e4f0", "#a8b8d8", dict(skin=HONG, bun=True, skirt=True, trim="#b8e0a0"), "to", "#ffffff"),
    74: (DEN, "#5a5a7a", "#3a3a52", dict(skin=DA, beard=DEN, trim="#e8e0f0", skirt=True), "sach", "#f0e0b0"),
    80: (DEN, "#e8f0ff", "#a8c0f0", dict(skin=HONG, bun=True, skirt=True, trim="#ffd8f0", scarf="#d8e8ff"), "trang", "#fff8d0"),
    81: (DEN, "#5a7a4a", "#3a4a34", dict(skin=NGAM, beard=DEN, scarf="#c8e0a0"), "riu", "#d8e0f0"),
    82: (NAU, "#8a6a3a", "#4a3a28", dict(skin=NGAM, beard=NAU, trim="#e0c080"), "xeng", "#b8c878"),
    89: (DEN, "#7a8a9a", "#4a5260", dict(skin=DA, trim="#e8e8f0"), "to", "#ffd8e8"),
    90: (DEN, "#4a7a8a", "#2e4a5a", dict(skin=HONG, trim="#ff9ab0", hat="#2a2a3a"), "hoa", "#ff6a8a"),
    91: (DEN, "#5a8ac8", "#3a5a8a", dict(skin=HONG, trim="#ffffff", hat="#26263a", skirt=True), "thu", "#fff0d0"),
    94: (TRANG, "#9a7a4a", "#5a4a34", dict(skin=NGAM, beard=TRANG, hat="#d8c088"), "xeng", "#a8a8b8"),
    95: (DEN, "#a83a4a", "#5a2434", dict(skin=HONG, trim="#ffd86a", hat="#d8a83a", skirt=True), "chim", "#d84a5a"),
    96: ("#6a6470", "#6a9a8a", "#3e5a54", dict(skin=NGAM, hat="#e0c888"), "hoa", "#ff9ac8"),
    97: (DEN, "#d8dcf0", "#8a90b0", dict(skin=HONG, bun=True, trim="#e84a5a", scarf="#e84a5a"), "kiem", "#f0f4ff"),
    98: (DEN, "#d84a2a", "#7a2a24", dict(skin=HONG, bun=True, skirt=True, trim="#ffc04a"), "songkiem", "#ffc8a0"),
    99: (DEN, "#4a5a8a", "#2e3858", dict(skin=DA, beard=DEN, hat="#22222e", trim="#e8e8f8", skirt=True), "thu", "#e8d8b0"),
    100: ("#5a5460", "#3a7a9a", "#28506a", dict(skin=DA, beard="#5a5460", hat="#26303e", trim="#c8f0ff", skirt=True), "xeng", "#8ad0e8"),
    108: (DEN, "#d8dce8", "#8a94b0", dict(skin=HONG, armor="#b8c0d8", trim="#ffd23f", hat="#ffd86a", scarf="#4a6ac8"), "dinhba", "#f0f4ff"),
    113: (DEN, "#9a7a5a", "#6a523e", dict(skin="#d8a078", hat="#4a4458", trim="#c8b090", skirt=True), "quat", "#d8b878"),
    116: (DEN, "#ff9ac0", "#8ad0a0", dict(skin=HONG, bun=True, skirt=True, trim="#fff0f8"), "sen", "#ff9ac8"),
    117: (TRANG, "#a8703a", "#6a4a2e", dict(skin="#e0b088", beard=TRANG, trim="#ffe0a0", skirt=True), "trongca", "#e8b04a"),
    118: (DEN, "#6ab88a", "#3e7a5e", dict(skin=HONG, trim="#ffffff", bun=True, skirt=True), "sao", "#b8e08a"),
    119: (DEN, "#5a9ae0", "#e87a4a", dict(skin=HONG, trim="#ffe08a", bun=True), "gio", "#ffb84a")}


def hinh(G):
    C, dark, lite, OUT, INK = G["C"], G["dark"], G["lite"], G["OUT"], G["INK"]

    def cam(g, k, x, b, m):                       # do cam tay, x = cho ban tay
        c, d, go = C(m), dark(C(m)), C("#8a5a34"); y = 17 + b
        L = lambda *p, f=c, w=1: g.line(list(p), fill=f, width=w); E = lambda a, e, r, f=c: g.ellipse([a - r, e - r, a + r, e + r], fill=f)
        if k in ("cot",): g.rectangle([x - 2, 3 + b, x + 1, 25], fill=c); L((x - 2, 3 + b), (x - 2, 25), f=lite(c, .3)); [L((x - 2, q), (x + 1, q), f=d) for q in (8, 14, 20)]
        elif k in ("xeng", "gay", "giao", "dinhba", "co", "luoihai", "riu", "duoc"):
            L((x, 26), (x, 5 + b), f=go)
            if k == "xeng": g.polygon([(x - 2, 6 + b), (x + 2, 6 + b), (x + 2, 2 + b), (x, 0 + b), (x - 2, 2 + b)], fill=c)
            elif k == "gay": E(x, 4 + b, 2); g.point((x, 4 + b), fill=C("#fff0c0"))
            elif k == "giao": g.polygon([(x - 2, 7 + b), (x, b), (x + 2, 7 + b)], fill=c); L((x - 1, 8 + b), (x + 1, 8 + b), f=C("#e84a3a"))
            elif k == "dinhba": L((x - 2, 1 + b), (x - 2, 5 + b), (x + 2, 5 + b), (x + 2, 1 + b)); L((x, 0 + b), (x, 6 + b))
            elif k == "co": g.polygon([(x - 6, 2 + b), (x, 1 + b), (x, 9 + b), (x - 6, 8 + b)], fill=c); g.point((x - 3, 5 + b), fill=C("#ffe14d"))
            elif k == "luoihai": g.arc([x - 7, 2 + b, x + 1, 10 + b], 180, 360, fill=c, width=2)
            elif k == "riu": g.polygon([(x - 5, 3 + b), (x, 4 + b), (x, 9 + b), (x - 5, 10 + b)], fill=c); L((x - 5, 3 + b), (x - 5, 10 + b), f=C("#ffffff"))
            else: E(x, 4 + b, 3); E(x, 3 + b, 1.5, C("#fff0a0"))
        elif k in ("kiem", "songkiem"):
            for q in ([x] if k == "kiem" else [x, 3]): L((q, 16 + b), (q, 4 + b), w=1); L((q + 1, 15 + b), (q + 1, 6 + b), f=d); L((q - 1, 16 + b), (q + 2, 16 + b), f=C("#ffd23f")); L((q, 18 + b), (q, 19 + b), f=go)
        elif k in ("mattroi", "trang", "ngoc", "trung", "batquai"):
            E(x - 1, 12 + b, 3); E(x - 2, 11 + b, 1, C("#ffffff"))
            if k == "mattroi": [L((x - 1 + p, 12 + b + q), (x - 1 + p * 1.5, 12 + b + q * 1.5)) for p, q in ((0, -4), (4, 0), (0, 4), (-4, 0))]
            if k == "batquai": g.pieslice([x - 4, 9 + b, x + 2, 15 + b], 90, 270, fill=C("#2a2434"))
            if k == "trang": E(x + 1, 11 + b, 2, C("#c8d8f8"))
        elif k in ("sen", "hoa", "lua", "gio", "vusua"):
            if k == "gio": g.arc([x - 5, 9 + b, x + 2, 19 + b], 180, 360, fill=go); g.rectangle([x - 5, 16 + b, x + 2, 20 + b], fill=go); [E(x - 4 + 2 * i, 14 + b, 1.4, C(q)) for i, q in enumerate((m, "#ff7a9a", "#ffffff"))]
            elif k == "vusua": E(x - 1, 16 + b, 3); L((x - 1, 13 + b), (x + 1, 11 + b), f=C("#6ab04a"))
            else:
                L((x, 21 + b), (x, 9 + b), f=C("#5aa04a"))
                if k == "lua": [g.point((x + (i % 2) * 2 - 1, 5 + i + b), fill=c) for i in range(7)]; L((x, 4 + b), (x, 10 + b))
                else: g.polygon([(x - 3, 7 + b), (x - 1, 3 + b), (x, 5 + b), (x + 1, 3 + b), (x + 3, 7 + b), (x, 10 + b)], fill=c); g.point((x, 7 + b), fill=C("#fff0a0"))
        elif k in ("sach", "thu"): g.rectangle([x - 4, 13 + b, x + 1, 19 + b], fill=c); [L((x - 3, q + b), (x, q + b), f=C("#8a6a5a")) for q in (15, 17)]; L((x - 4, 13 + b), (x - 4, 19 + b), f=C("#c8453c") if k == "sach" else d)
        elif k in ("tui", "tuidong"): E(x - 1, 18 + b, 3, go if k == "tui" else c); L((x - 2, 14 + b), (x, 14 + b), f=C("#c8453c")); g.point((x - 1, 17 + b), fill=C("#ffe9a0"))
        elif k in ("bat", "gao", "chuong"):
            if k == "chuong": g.pieslice([x - 4, 11 + b, x + 2, 21 + b], 180, 360, fill=c); L((x - 4, 16 + b), (x + 2, 16 + b), f=d); g.point((x - 1, 17 + b), fill=C("#fff0c0"))
            else: g.pieslice([x - 4, 12 + b, x + 2, 20 + b], 0, 180, fill=C("#d8c0a0") if k == "gao" else c); L((x - 4, 16 + b), (x + 2, 16 + b), f=c)
        elif k in ("khen", "sao"):
            if k == "khen": [L((x - 3 + i, 8 + i + b), (x - 3 + i, 18 + b), f=c if i % 2 else d) for i in range(4)]; L((x - 5, 17 + b), (x + 2, 17 + b), f=go)
            else: L((x - 9, 12 + b), (x + 1, 10 + b)); [g.point((x - 7 + 2 * i, 12 + b - i // 2), fill=INK) for i in range(4)]
        elif k == "quat": g.pieslice([x - 5, 8 + b, x + 3, 18 + b], 200, 340, fill=c); L((x - 1, 13 + b), (x - 1, 18 + b), f=go)
        elif k in ("khan", "to"): [g.point((x - 1 + (i // 2 + (f0 := b)) % 2, 11 + i + b), fill=c) for i in range(11)]; L((x + 1, 12 + b), (x, 22 + b), f=c)
        elif k == "o": g.pieslice([x - 7, 2 + b, x + 3, 14 + b], 180, 360, fill=c); L((x - 2, 8 + b), (x - 2, 18 + b), f=go); L((x - 7, 8 + b), (x + 3, 8 + b), f=d)
        elif k == "khien": E(x - 1, 16 + b, 4); E(x - 1, 16 + b, 2, d); g.point((x - 1, 16 + b), fill=C("#ffe9a0"))
        elif k == "sung": g.arc([x - 7, 8 + b, x + 2, 18 + b], 0, 150, fill=c, width=2)
        elif k == "chim": E(x - 1, 13 + b, 2); E(x + 1, 11 + b, 1.3); L((x - 4, 14 + b), (x - 2, 13 + b)); g.point((x + 2, 11 + b), fill=C("#ff8a3a"))
        elif k == "ca": E(x - 1, 15 + b, 2.6); g.polygon([(x - 6, 13 + b), (x - 3, 15 + b), (x - 6, 17 + b)], fill=c); g.point((x, 14 + b), fill=INK)
        elif k == "trongca": g.rectangle([x - 4, 13 + b, x + 1, 18 + b], fill=C("#a8402e")); L((x - 4, 13 + b), (x + 1, 13 + b)); L((x - 4, 18 + b), (x + 1, 18 + b))

    for i, (toc, ao, quan, more, do, mau) in NGUOI.items():
        n = f"tt_{i}"; G["human"](n, toc, ao, quan, **more)
        im = Image.open(f"{OUT}/{n}.png"); hang = []
        for c in range(4):                       # bang Tro Thu chi can huong nhin thang
            q = im.crop((c * 22, 0, c * 22 + 22, 28)); cam(ImageDraw.Draw(q), do, 18, c % 2, mau); hang.append(G["outline"](q))
        G["save"](n, G["sheet"](hang), 4)
