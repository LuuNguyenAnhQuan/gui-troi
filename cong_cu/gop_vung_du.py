#!/usr/bin/env python3
"""Rut ban do, quai, do dac cua game ra may_chu/mo_dun/vung_du.json cho may chu dung. Chay lai moi khi doi ban do, arena.gd (FOES) hay vatpham.txt."""
import json, os, re
D = os.path.dirname(os.path.abspath(__file__)); H = os.path.join(D, "..", "game_hd")
maps = json.load(open(H + "/hinh/hinh.json", encoding="utf8"))["maps"]
s = open(H + "/arena.gd", encoding="utf8").read(); s = s[s.index("static var FOES"):]
s += "\n" + open(H + "/san_so.gd", encoding="utf8").read() + "\n" ; foe = {}
for l in s.split("\n"):
    m = re.match(r'\t"(\w+)": \{(.*)', l)
    if m:
        t = m.group(2); so = lambda k: float(re.search(r'"%s": ([\d.]+)' % k, t).group(1))
        try: foe[m.group(1)] = {"ten": re.search(r'"name": "([^"]+)"', t).group(1), "hp": so("hp"), "dmg": so("dmg"), "r": so("r"), "spd": so("spd")}
        except AttributeError: pass
VUNG = [  # vung, ten, quai, boss: luat rieng tung vung nam trong index.js (VD)
    ("dong", ["nang", "qua", "dacon"]), ("lang", ["matroi", "linhan", "ambinh"]), ("muong", ["bongr", "marung", "horung"]), ("vuondao", ["khilong", "thienbinh"]),
    ("trangvuong", ["damuc", "quytrao", "hondoi"]), ("nuilao", ["gachoi", "hondoi", "remo"]), ("batchu", ["cungky", "tphuong", "songdu", "thu5"])]
vung = {}
BOSS = ["mada", "babi", "hotinh", "ngutinh", "moctinh", "quybien", "phamnhan"]
for r, q in VUNG:
    m = maps[r]
    vung[r] = {"w": m["w"], "h": m["h"], "dau": m["start"], "dac": m["solid"], "quai": q}
pho = json.load(open(D + "/../may_chu/mo_dun/pho_ban.json", encoding="utf8")); hinh = json.load(open(H + "/hinh/hinh.json", encoding="utf8"))["spr"]
for i, p in enumerate(pho["ds"]):
    m = maps[p["map"]]
    vung["pho%d" % i] = {"w": m["w"], "h": m["h"], "dau": m["start"], "dac": m["solid"], "quai": p["quai"], "map": p["map"]}
    for b in p["boss"]: b["r"] = round(max(13, min(25, hinh[b["hinh"]]["w"] * b["to"] * 0.24)))
def thoang(m):  # cho dat boss: di bo toi duoc, xa cong, it vat can va it canh che nhat, cach nhau
    W, H, g = m["w"] // 8, len(m["solid"]), m["solid"]; x0, y0 = m["start"]; o = (int(x0) // 8, int(y0 + 7) // 8); co = {o}; q = [o]
    for x, y in q:
        for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            k = (x + a, y + b)
            if 0 <= k[0] < W and 0 <= k[1] < H and k not in co and g[k[1]][k[0]] == "0": co.add(k); q.append(k)
    che = [[0] * W for _ in range(H)]
    for p in m["props"]:
        w, h = hinh[p[0]]["w"], hinh[p[0]]["h"]
        for y in range(max(0, int(p[2] - h) // 8), min(H, int(p[2]) // 8 + 1)):
            for x in range(max(0, int(p[1] - w / 2) // 8), min(W, int(p[1] + w / 2) // 8 + 1)): che[y][x] = 1
    ung = []
    for x, y in co:
        if x % 2 or y % 2 or x * 8 < 60 or x * 8 > m["w"] - 60 or y * 8 < 80 or y * 8 > m["h"] - 60 or (x * 8 - x0) ** 2 + (y * 8 - y0) ** 2 < 240 ** 2: continue
        d = sum((2 if (x + i, y + j) not in co else 0) + (0 <= x + i < W and 0 <= y + j < H and che[y + j][x + i]) for i in range(-11, 12, 2) for j in range(-9, 10, 2))
        ung.append((d, x * 8 + 4, y * 8 - 3))
    ung.sort(); ra = []
    for d, x, y in ung:
        if all((x - a) ** 2 + (y - b) ** 2 > 170 ** 2 for a, b in ra): ra.append((x, y))
        if len(ra) == 5: break
    return ra
hinh = json.load(open(H + "/hinh/hinh.json", encoding="utf8"))["spr"]
for r in vung: vung[r]["cho"] = thoang(maps[vung[r].get("map", r)]); assert len(vung[r]["cho"]) >= 3, r
do = {}
for l in open(H + "/vatpham.txt", encoding="utf8"):
    p = l.rstrip("\n").split("|")
    if l.startswith("#") or len(p) < 7 or p[2] == "an": continue
    do[p[0]] = {"ten": p[1], "o": p[2], "cap": int(p[3]), "so": {x.split()[0]: float(x.split()[1]) for x in p[6].split(",") if len(x.split()) == 2}}
can = {k for v in vung.values() for k in v["quai"]} | set(BOSS) | {b["phu"] for p in pho["ds"] for b in p["boss"] if "phu" in b}
assert can <= set(foe), can - set(foe)
json.dump({"vung": vung, "quai": {k: foe[k] for k in sorted(can)}, "do": do}, open(D + "/../may_chu/mo_dun/vung_du.json", "w", encoding="utf8"), ensure_ascii=False, separators=(",", ":"))
print(len(do), "mon,", len(can), "loai quai,", len(vung), "vung")
f = D + "/../may_chu/mo_dun/index.js"; j = open(f, encoding="utf8").read(); a = j.index("// PHO:DAU"); a = j.index("\n", a) + 1; e = j.index("// PHO:CUOI")
g = lambda x: json.dumps(x, ensure_ascii=False)
j = j[:a] + "var PHO_BAN = [\n" + ",\n".join("\t" + g(p) for p in pho["ds"]) + "\n];\nvar NGOAI = " + g(pho["ngoai"]) + ";\n" + j[e:]
open(f, "w", encoding="utf8").write(j)
print(len(pho["ds"]), "pho ban,", sum(len(p["boss"]) for p in pho["ds"]), "boss")

# ban offline doc chung mot nguon: game_hd/pho_ban_so.gd (cho dung ba chang: gan cong truoc, xa cong sau)
ds = []
for i, p in enumerate(pho["ds"]):
    v = vung["pho%d" % i]; ch = []
    for _ in range(3): ch.append(max((c for c in v["cho"] if c not in ch), key=lambda c: min((c[0] - q[0]) ** 2 + (c[1] - q[1]) ** 2 for q in ch + [tuple(v["dau"])])))
    ch.sort(key=lambda c: (c[0] - v["dau"][0]) ** 2 + (c[1] - v["dau"][1]) ** 2)
    ds.append({**p, "cho": ch})
open(H + "/pho_ban_so.gd", "w", encoding="utf8").write("extends RefCounted\n# cong_cu/gop_vung_du.py ghi tu may_chu/mo_dun/pho_ban.json, dung sua tay. chieu: [ma chieu, ten, tham so]; cho: ba cho dung boss tren ban do.\nconst DS := [\n" + ",\n".join("\t" + g(p) for p in ds) + "]\n")
