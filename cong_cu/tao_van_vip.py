#!/usr/bin/env python3
# tao_van_vip.py: tao ban_thu/thu_vip.json (van thu du moi mon do) tu thu_pha_dao.json va vatpham.txt.
import json, os
G = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
d = json.load(open(G + "/ban_thu/thu_pha_dao.json", encoding="utf-8"))
HE = {"kim": "Kim", "moc": "Mộc", "thuy": "Thủy", "hoa": "Hỏa", "tho": "Thổ"}
VP = [c for c in (l.strip().split("|") for l in open(G + "/game_hd/vatpham.txt", encoding="utf-8")) if len(c) > 6 and not c[0].startswith("#")]
SL = {1: 12, 2: 12, 3: 12, 4: 4, 5: 2}          # do cap thap de du nguyen lieu va do
it = {c[0]: 99 if c[2] == "an" else SL[int(c[3])] for c in VP}
for c in VP:
    if c[2] != "an" and int(c[3]) == 5:
        it.update({c[0] + "." + h: 1 for h in HE})
BO = {"kim": "kiem5 rong5 trong5", "moc": "riu5 auco5 da5", "thuy": "giao5 rong5 da5", "hoa": "no5 auco5 trong5", "tho": "riu5 rong5 trong5"}
O = ["vu", "ao", "bua", "nhan", "nhan2"]
bo = [{"ten": "Bộ " + HE[h], "wear": {o: i + "." + h for o, i in zip(O, m.split() + ["nhat5", "nguyet5"])}} for h, m in BO.items()]
deo = {o: i + ".kim.hoa" for o, i in zip(O, ["riu5", "rong5", "da5", "nhat5", "nguyet5"])}      # hai hao quang mot luc
it.update({i: 1 for i in deo.values()})
mac = set(deo.values()) | {i for b in bo for i in b["wear"].values()}
d.update({
    "items": it, "wear": dict(deo, an="yen4"), "bo": bo,
    "dap": {i: 10 for i in mac}, "kham": {i: ["kim4", "hoa4", "moc4"] for i in mac},
    "da": {h + str(b): 99 for h in HE for b in range(1, 5)},
    "vl": dict({k: 999 for k in "go dong da nep hon dava keo mai thit ca rau nam tieu mat sen".split()}, loi=300, manh=99, giu=99, may=99, ho=99, luc=99),
    "xu": 9999999, "trang": {h: 99 for h in HE}, "hung": {k: 10 for k in d["hung"]}, "du": 1, "thap": 24, "hut": {}, "ruong": [],
    "room": "baohoang", "x": 1100, "y": 1196})
d["bht"].pop("hang", None)
json.dump(d, open(G + "/ban_thu/thu_vip.json", "w", encoding="utf-8"), ensure_ascii=False)
print(len(it), "loai do,", os.path.getsize(G + "/ban_thu/thu_vip.json"), "byte")
