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
j = j[:a] + "var PHO = [\n" + ",\n".join("\t" + g(p) for p in pho["ds"]) + "\n];\nvar NGOAI = " + g(pho["ngoai"]) + ";\n" + j[e:]
open(f, "w", encoding="utf8").write(j)
print(len(pho["ds"]), "pho ban,", sum(len(p["boss"]) for p in pho["ds"]), "boss")
