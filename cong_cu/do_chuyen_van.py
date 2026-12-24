#!/usr/bin/env python3
# do_chuyen_van.py thu_muc: tao ba van sau pha dao (dau, giua, cuoi) tu ban_thu/thu_pha_dao.json de do gio choi chuyen rieng
import json, os, sys
G = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
d0 = json.load(open(G + "/ban_thu/thu_pha_dao.json", encoding="utf-8"))
O = ["vu", "ao", "bua", "nhan", "nhan2"]
VP = [l.split("|") for l in open(G + "/game_hd/vatpham.txt", encoding="utf-8") if "|" in l and l[0] != "#"]
def goc(cap, o, i=0): return [c[0] for c in VP if c[2] == o and c[3] == str(cap)][i]
def exp(c): return sum(round((8 + 3 * k) * (6 + 0.55 * k)) for k in range(1, c))
def bo(caps): return dict(zip(O, [goc(caps[0], "vu"), goc(caps[1], "ao"), goc(caps[2], "bua"), goc(caps[3], "nhan"), goc(caps[4], "nhan", 1)]))
#        do deo         dap  da khac        bac cap
VAN = {"dau": ([4, 4, 3, 3, 3], 4, ["kim1", "moc1"], 2, 50),
       "giua": ([4, 5, 4, 5, 4], 7, ["kim2", "moc2", "hoa2"], 2, 57),
       "cuoi": ([5] * 5, 8, ["kim3", "moc3", "hoa3"], 3, 60)}
os.makedirs(sys.argv[1], exist_ok=True)
for ten, (caps, dap, da, bac, cap) in VAN.items():
    d = json.loads(json.dumps(d0)); w = bo(caps); it = {i: 1 for i in w.values()}
    it.update({"yen4": 60, "riu1": 1, "ao1": 1})
    diem = cap - 1
    d.update({"items": it, "wear": dict(w, an="yen4"), "bo": [], "dap": {i: dap for i in w.values()}, "hut": {},
              "kham": {i: da[:min(len(da), max(1, c - 1))] for i, c in zip(w.values(), caps)}, "bac": {k: bac for k in d["bac"]},
              "exp": exp(cap), "diem": {"suc": diem // 4, "ben": diem // 4, "kheo": diem // 4, "hoi": diem // 4}, "cuoi": "ngua",
              "xu": 0, "vl": {}, "da": {}, "trang": {}, "hung": {}, "du": 0, "room": "dinhvo", "cr": {}})
    json.dump(d, open(f"{sys.argv[1]}/{ten}.json", "w", encoding="utf-8"), ensure_ascii=False)
