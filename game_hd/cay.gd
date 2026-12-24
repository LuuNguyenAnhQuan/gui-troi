extends "res://nguoi.gd"
# --cay: choi tiep sau pha dao cho toi khi het thu de nhan. Tran nao cung danh that; di duong va bang bieu thi tinh bu gio.
# Khac nguoi.gd: ne don boss san thi co luc lo dang nhu nguoi thuong (LO), khong phai luc nao cung nhin kip.
const LO := 0.22                 # phan thoi gian khong kip nhin bao truoc
const GIO := {"vung": 6.0, "boss": 4.0, "bimat": 25.0, "ca": 14.0, "quay": 6.0, "bang": 12.0, "ai": 20.0, "tang": 5.0, "dap": 1.5,
	"tim": 12.0, "nhanh": 8.0}      # giay bu cho viec bo qua; tim: do dam trong goc duoc chi, nhanh: mo bang N bam Di nhanh
var dang := false
var bu := 0.0                    # tong giay bu
var chia_bu := {}
var t0 := 0.0                    # gio choi truoc doan nay (--truoc=)
var mocs := {}
var thay := {}                   # moi mon goc tung co
var thua_o := {}                 # ten -> [so lan thua lien, suc luc thua]
var gd_thua := [-1, 0]          # [doan truyen, so lan thua luc vao doan]
var tran := {}                   # loai -> [thang, thua, giay]
var lo_t := 0.0
var lo_on := false
var dot := 0.0
var bao_t := 0.0
var tui_t := 0.0
var phan_dau: Dictionary = {}

func _init() -> void:
	cay = true
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--truoc="): t0 = float(a.substr(8))
		if a.begins_with("--giong="): seed(int(a.substr(8)))
		if a.begins_with("--chuyen="):                    # --chuyen=<so hoi da ke>:<id,id>: chi do may chuyen nay roi thoi
			var x := a.substr(9).split(":")
			mau_h = int(x[0])
			mau_id = Array(x[1].split(","))

func gio_s() -> String:
	var s := int(t0 + clock + bu)
	return "%d:%02d" % [s / 3600, s / 60 % 60]

func them_gio(k: String, n := 1.0) -> void:
	bu += GIO[k] * n
	chia_bu[k] = chia_bu.get(k, 0.0) + GIO[k] * n
	game.troi.tick(minf(GIO[k] * n, 60.0))          # ngay trong game cung troi theo

func fight(dt: float) -> void:
	if not game.arena.v9.co():
		super.fight(dt)
		return
	lo_t -= dt
	if lo_t < 0.0:
		lo_on = randf() < LO
		lo_t = randf_range(0.5, 1.3)
	game.arena.v9.khon = 0.0 if lo_on else 1.0
	game.arena.v9.lai_bot()
	go(game.arena.move * 10.0)

# nguoi choi biet mon Than Thoai chua dap van dang deo: so bang chi so goc, dap va da chuyen sang sau
func _goc(id: String) -> float:
	var d: Dictionary = game.DO.all[id]
	var t: float = 5.0 * game.DO.phep(id).size() + 2.0 * d["he"].size() + (40.0 if d["cap"] == 5 else 0.0)
	for k in d["so"]: t += d["so"][k] * float({"cong": 0.6, "mau": 0.35, "do": 0.6}.get(k, 0.3))
	return t

func mac() -> void:
	if int(game.st["stage"]) < 53:
		super.mac()
		return
	var st: Dictionary = game.st
	for o in ["vu", "ao", "bua", "nhan"]:
		var ds: Array = st["items"].keys().filter(func(k: String) -> bool: return game.DO.all[k]["o"] == o)
		ds.sort_custom(func(a: String, b: String) -> bool: return _goc(a) > _goc(b))
		if o != "nhan":
			if not ds.is_empty() and _goc(ds[0]) > _goc(st["wear"][o]) + 0.01: _deo(ds[0], o)
			continue
		var hai: Array = ds.slice(0, 2)
		var giu_: Array = ["nhan", "nhan2"].filter(func(c: String) -> bool: return hai.has(st["wear"][c]))
		for c in giu_: hai.erase(st["wear"][c])
		for c in ["nhan", "nhan2"]:
			if not giu_.has(c) and not hai.is_empty(): _deo(hai.pop_front(), c)

# thua hai lan lien o mot doan truyen: di san boss, nang do cho manh them roi moi quay lai, nhu nguoi choi that
func _luyen() -> void:
	var ve: String = game.room
	var dich: int = game.pl.suc() + 25
	say("  THUA HAI LAN: di luyen tu %d toi %d" % [game.pl.suc(), dich])
	go(Vector2.ZERO); key(KEY_J, false)
	_tui()
	var het_h := clock + 1500.0
	while game.pl.suc() < dich and clock < het_h:
		goal_t = clock
		if not await _san(): await nghi(1.0)
		if clock > tui_t:
			tui_t = clock + 120.0
			_tui()
	await _toi(ve)
	gd_thua = [int(game.st["stage"]), losses]
	goal_t = clock
	say("  luyen xong: suc %d, gio %s" % [game.pl.suc(), gio_s()])

func _deo(id: String, o: String) -> void:
	game.st["wear"][o] = id
	game._sum()
	tui_t = 0.0
	say("  deo %s, suc %d" % [game.DO.all[id]["ten"], game.pl.suc()])

func walk(dt: float) -> void:
	if int(game.st["stage"]) < 53:
		game.visible = false
		if dang: return
		if int(game.st["stage"]) != gd_thua[0]: gd_thua = [int(game.st["stage"]), losses]
		if losses >= gd_thua[1] + 2 and not game.busy and game.room != "":
			dang = true
			await _luyen()
			dang = false
			return
		super.walk(dt)
		return
	if not mocs.has("PHA DAO"):
		mocs["PHA DAO"] = t0 + clock
		mocs["PHA DAO"] += bu
		say("MOC PHA DAO | %s | suc %d, cap %d, %d tran, thua %d" % [gio_s(), game.pl.suc(), game.capdo.cap(), fights, losses])
	key(KEY_J, false)
	goal_t = clock
	if dang:
		go(route(di_toi) if di_toi != Vector2.INF else Vector2.ZERO)
		return
	go(Vector2.ZERO)
	dang = true
	if mau_h < 0: await _viec()
	else: await _mau()
	dang = false

func target() -> Array:              # hai thay day vo khong bat buoc: nguoi choi ky tinh ghe hoc
	var s := int(game.st["stage"])
	if s in [5, 6, 7, 8] and not game.st["vo"].has("thuy"): return ["dong", "chai"]
	if s in [11, 12, 13] and not game.st["vo"].has("kim"): return ["lang", "ren"]
	return super.target()

func nghi(s: float) -> void:
	await get_tree().create_timer(s).timeout

# ---------- moc ----------
func _tat_ca() -> Dictionary:
	var g = game
	var st: Dictionary = g.st
	for id in st["items"]: thay[g.DO.gid(id)] = true
	var w: Array = g.DO.O_HE.map(func(o: String) -> String: return st["wear"][o])
	var da3 := 0
	for id in w:
		for x in st["kham"].get(id, []): da3 += int(int(x.right(1)) >= 3)
	var da4 := 0
	for id in w:
		for x in st["kham"].get(id, []): da4 += int(x.ends_with("4"))
	var do_goc: Array = g.DO.goc.keys()
	return {"mo do du 5": [g.arena.v9.du_cao(), 5], "mo do du 10": [g.arena.v9.du_cao(), 10], "120 dau san than": [g.arena.v9.tong_dau(), 120], "15 da Thanh": [da4, 15],
		"cap 60": [g.capdo.cap(), 60],
		"5 o do Than Thoai": [w.filter(func(i: String) -> bool: return i != "" and g.DO.all[i]["cap"] == 5).size(), 5],
		"5 mon +10": [w.reduce(func(t: int, i: String) -> int: return t + (g.kho.cap_dap(i) if i != "" else 0), 0), 50],
		"15 da bac Troi": [da3, 15],
		"5 mon vo Thong Than": [st["vo"].reduce(func(t: int, m: String) -> int: return t + g.nang.bac(m), 0), 15],
		"36 sao san than": [g.arena.v9.tong_sao(), 36],
		"thap 30 tang": [g.bht_choi.thap_cao(), 30],
		"du 10 do Than Thoai": [do_goc.filter(func(k: String) -> bool: return g.DO.goc[k]["cap"] == 5 and thay.has(k)).size(), 10],
		"du moi mon do": [do_goc.filter(func(k: String) -> bool: return thay.has(k)).size(), do_goc.size()],
		"moi bi mat": [st["bimat"].size(), g.pl.BIMAT.size()],
		"62 chuyen rieng": [g.cr.so_chuyen(), g.cr.ds.size()],
		"moi ai su tich": [st["ai"].size(), g.nang.AI.size()],
		"10 thu cuoi": [st["thu"].size(), 10],
		"24 loai ca": [g.bht_choi.loai_ca(), 24]}

const NHAN_VAT := ["cap 60", "5 o do Than Thoai", "5 mon +10", "15 da bac Troi", "5 mon vo Thong Than", "36 sao san than", "thap 30 tang"]
func moc() -> bool:
	var t := _tat_ca()
	for k in t:
		if t[k][0] >= t[k][1] and not mocs.has(k):
			mocs[k] = t0 + clock + bu
			say("MOC %s | %s | suc %d" % [k, gio_s(), game.pl.suc()])
	if not mocs.has("FULL NHAN VAT") and NHAN_VAT.all(func(k: String) -> bool: return mocs.has(k)):
		mocs["FULL NHAN VAT"] = t0 + clock + bu
		say("MOC FULL NHAN VAT | %s | suc %d" % [gio_s(), game.pl.suc()])
	if clock > bao_t:
		bao_t = clock + 600.0
		say("TINH HINH %s: suc %d, xu %d, %s, tran %s" % [gio_s(), game.pl.suc(), game.kho.xu(), JSON.stringify(t), JSON.stringify(tran)])
	return t.keys().all(func(k: String) -> bool: return mocs.has(k))

func het() -> void:
	say("KET CAY: %s" % JSON.stringify({"mocs": mocs, "tran": tran, "ca": game.st["ca"].values().reduce(func(a, b): return a + b, 0), "bu": bu, "bu_chia": chia_bu, "danh": dot, "tong": t0 + clock + bu, "suc": game.pl.suc(), "xu": game.kho.xu(), "con": _tat_ca(), "vl": game.st["vl"], "da": game.st["da"], "wear": game.st["wear"].values(), "dap": game.st["dap"]}))
	finish("cay xong")

func ghi_tran(k: String, thang: bool, tu: float) -> void:
	if not tran.has(k): tran[k] = [0, 0, 0.0]
	tran[k][0 if thang else 1] += 1
	tran[k][2] += clock - tu
	dot += clock - tu
	thua_o[k] = [0, 0] if thang else [thua_o.get(k, [0, 0])[0] + 1, game.pl.suc()]

func ngan(k: String) -> bool:        # vua thua hai lan o day thi cho manh them da
	var x: Array = thua_o.get(k, [0, 0])
	return x[0] >= 2 and game.pl.suc() < x[1] + 4 * (x[0] - 1)

# ---------- chon viec ----------
func _viec() -> void:
	if game.room == "" or game.busy: return
	game.visible = false                    # khoi ton suc ve, chay nhanh hon
	await nghi(0.3)
	if int(game.st["stage"]) < 53: finish("chua pha dao"); return
	if clock > tui_t:
		tui_t = clock + 240.0
		_tui()
	if moc(): het(); return
	var c = game.bht_choi
	# 1. bi mat con sot: bam Di nhanh roi tim
	for r in game.pl.BIMAT:
		if not game.st["bimat"].has(r):
			await _toi(r)
			game.arena.hero["pos"] = game.pl.cho_bimat(r)
			them_gio("bimat")
			game.pl.dao()
			await nghi(0.5)
			return
	# chuyen rieng: het bi mat thi ke cho tron tung nguoi
	for id in game.cr.ds:
		if game.cr.mo(id) and not game.cr.xong(id) and not ngan("chuyen " + id):
			var tu := clock
			await _chuyen(id)
			ghi_tran("chuyen " + id, game.cr.xong(id), tu)
			return
	# 2. ai su tich
	for k in game.nang.AI:
		if not game.st["ai"].has(k) and not ngan("ai " + k) and (game.nang.co_mon(k) or game.nang.che(k)):
			await _toi(game.nang.AI[k]["room"])
			game.arena.hero["pos"] = Vector2(game.nang.AI[k]["pos"]) + Vector2(0, 26)
			them_gio("ai")
			var tu := clock
			game.busy = true; game._chot()
			await game.nang.vao_ai(k)
			game.busy = false; game._tha()
			ghi_tran("ai " + k, game.st["ai"].has(k), tu)
			mac()
			return
	# 3. thap
	var t: int = c.thap_cao() + 1
	if t <= 30 and game.pl.suc() >= c.SUC_THAP[(t - 1) / 5] - 10 and not ngan("thap %d" % t):
		await _leo(t)
		return
	if mocs.has("FULL NHAN VAT") and c.loai_ca() < 24:
		tui_t = 0.0
		return
	# 4. san boss
	if await _san(): return
	await nghi(1.0)

func _toi(r: String) -> void:
	if game.room == r: return
	game.enter(r, Vector2(game.maps[r]["start"][0], game.maps[r]["start"][1]))
	game.packs.clear()
	them_gio("vung")
	await nghi(0.3)

func _leo(t: int) -> void:
	if not game.bht.o():
		await game.bht.vao()
		them_gio("vung")
	them_gio("tang")
	var tu := clock
	var ok: bool = await game.bht_choi.leo(t)
	ghi_tran("thap %d" % t, ok, tu)

func _san() -> bool:
	var v = game.arena.v9
	var t := _tat_ca()
	var suc: int = game.pl.suc()
	var tren := 0
	for b in 6:
		if v.vao_duoc(b) and suc >= game.cb.MOC[b]["tu"] - 12 and not v.SO.VUNG[b]["boss"].all(func(k: String) -> bool: return ngan(k)): tren = b
	var can_do: bool = t["du 10 do Than Thoai"][0] < 10
	var chi_cap: bool = not can_do and t["36 sao san than"][0] >= 36 and not mocs.has("cap 60")
	# do du: chon do cao nhat vua suc, uu tien boss chua qua do do
	var l := 0
	if suc >= v.du_suc(1) - 20:
		for x in range(1, v.du_cao() + 1):
			if suc >= v.du_suc(x) - 20 and not v.SO.BOSS.keys().all(func(k: String) -> bool: return v.hung(k) >= x or ngan("%s du %d" % [k, x])): l = x
		if l == 0 and v.tong_dau() >= 120: l = v.du_cao()
	if chi_cap and l < 1 and game.bht_choi.thap_cao() >= 30:      # chi con thieu cap: thap co quai ngang cap minh, nhieu kinh nghiem nhat
		await _leo(29)
		return true
	var ds: Array = []
	for b in range(tren, -1, -1):
		for k in v.SO.VUNG[b]["boss"]:
			if ngan(k): continue
			if b == tren or v.lan(k) < 10: ds.append([b, k])
	if ds.is_empty() and l < 1: fail("khong con boss nao danh duoc"); return false
	if l > 0:
		ds = []
		for b in 6:
			for k in v.SO.VUNG[b]["boss"]:
				if (v.hung(k) < l or v.tong_dau() >= 120 and (v.lan(k) < 10 or t["36 sao san than"][0] >= 36)) and not ngan("%s du %d" % [k, l]): ds.append([b, k])
	game.st["du"] = l
	var san: Array = ds.filter(func(x: Array) -> bool: return v.con_hoi(x[1]) <= 0.0)
	if san.is_empty(): return false
	var b: int = san[0][0]
	var k: String = san[0][1]
	if game.room != v.SO.VUNG[b]["id"]:
		if game.bht.o(): await game.bht.ve()
		await v.vao(b)
		them_gio("vung")
		await nghi(0.3)
	if game.room != v.SO.VUNG[b]["id"]: fail("khong vao duoc vung san %d" % b); return false
	game.packs.clear()
	them_gio("boss")
	var tu := clock
	var n: int = v.lan(k)
	var c0: int = t["du 10 do Than Thoai"][0]
	game.busy = true; game._chot()
	await v.thach(k)
	game.busy = false; game._tha()
	ghi_tran(k if l < 1 else "%s du %d" % [k, l], v.lan(k) > n, tu)
	mac()
	if _tat_ca()["du 10 do Than Thoai"][0] > c0: tui_t = 0.0
	return true

# ---------- don gui: nang vo, ghep da, kham, va, dap, ban, mua ----------
func _tui() -> void:
	var g = game
	var st: Dictionary = g.st
	them_gio("bang")
	mac()
	for m in st["vo"]: g.nang.len_bac(m)
	var w: Array = g.DO.O_HE.map(func(o: String) -> String: return st["wear"][o]).filter(func(i: String) -> bool: return i != "")
	# da: go khoi do cu, ghep, kham vien cao nhat
	for id in st["kham"].keys():
		if not w.has(id):
			while st["kham"].has(id): g.nang.go(id, 0)
	for b in ["1", "2"]:
		for m in g.nang.DA:
			while g.nang.ghep(m + b) != "": pass
	for id in w:
		for lan in 8:
			var lo: Array = st["kham"].get(id, [])
			var tot := ""
			for s in st["da"]:
				if int(st["da"][s]) > 0 and not lo.any(func(x: String) -> bool: return x.left(-1) == s.left(-1)) and (tot == "" or s.right(1) > tot.right(1)): tot = s
			var cung := -1                                     # thay chinh vien cung mau bac thap hon
			for i in lo.size():
				for s in st["da"]:
					if int(st["da"][s]) > 0 and s.left(-1) == lo[i].left(-1) and s.right(1) > lo[i].right(1): cung = i
			if cung >= 0:
				g.nang.go(id, cung); continue
			if tot == "": break
			if lo.size() < g.nang.LO[g.DO.all[id]["cap"]]:
				if not g.nang.kham(id, tot): break
				continue
			var kem := -1
			for i in lo.size():
				if lo[i].right(1) < tot.right(1) and (kem < 0 or lo[i].right(1) < lo[kem].right(1)): kem = i
			if kem < 0: break
			g.nang.go(id, kem)
	g.gon.tu_kham()                                            # co Loi Than thi nung da Thanh
	# chuyen cap dap tu mon cu cung loai
	for id in w:
		for cu in st["dap"].keys():
			if not w.has(cu) and g.DO.all[cu]["o"] == g.DO.all[id]["o"] and g.kho.cap_dap(cu) > g.kho.cap_dap(id) + 1: g.kho.chuyen(cu, id)
	# mon trung: va khi du muoi, con lai do Than ban lay xu
	for cap in [1, 2, 3]:
		while g.kho.du_va(cap) and _trung(cap) >= 10:
			if g.merge_up(cap) == "": break
	_tat_ca()
	for id in st["items"].keys():
		var d: Dictionary = g.DO.all[id]
		if d["o"] == "an" or d["cap"] < 4 or w.has(id): continue
		var con: Array = g.kho.dang_co(d["gid"])
		if con.size() > 1 or int(st["items"][id]) > 1: g.bht.ban_di("do", id, int(st["items"][id]) - int(con.size() == 1))
	# dap: do Than Thoai toi +10, do khac toi +7
	for lan in 200:
		var ds: Array = w.filter(func(i: String) -> bool: return g.kho.cap_dap(i) < (10 if g.DO.all[i]["cap"] == 5 else 7))
		if ds.is_empty(): break
		ds.sort_custom(func(a: String, b: String) -> bool: return g.kho.cap_dap(a) < g.kho.cap_dap(b))
		var id: String = ds[0]
		var n: int = g.kho.cap_dap(id)
		var gia: Array = g.kho.gia_dap(id)
		if g.kho.nut(id):
			for x in g.kho.VA_NUT:
				if g.nang.n("vl", x[0]) < x[1]: g.bht.mua("vl", x[0], x[1] - g.nang.n("vl", x[0]))
			if not g.kho.va_nut(id): break
		if g.kho.khac_duoc(id): g.kho.khac_an(id)
		var giu: int = g.kho.can_giu(id)
		var may := n >= 4
		var them: int = maxi(0, giu - g.nang.n("vl", "giu")) * g.bht.gia_mua("vl", "giu") + (g.bht.gia_mua("vl", "may") if may and g.nang.n("vl", "may") < 1 else 0) + maxi(0, gia[1] - g.nang.n("vl", "mai")) * g.bht.gia_mua("vl", "mai")
		if g.kho.xu() < gia[0] + them: break
		if g.nang.n("vl", "giu") < giu: g.bht.mua("vl", "giu", giu - g.nang.n("vl", "giu"))
		if may and g.nang.n("vl", "may") < 1: g.bht.mua("vl", "may", 1)
		if g.nang.n("vl", "mai") < gia[1]: g.bht.mua("vl", "mai", gia[1] - g.nang.n("vl", "mai"))
		if g.kho.dap(id, giu > 0, may) == "": break
		them_gio("dap")
	# dap xong moi toi thu cuoi, hang hiem, vong quay, ao cau
	var du_dap: bool = w.all(func(i: String) -> bool: return g.kho.cap_dap(i) >= (10 if g.DO.all[i]["cap"] == 5 else 7))
	for c in ["trau", "ga", "voi", "ngua"]:
		if not g.cuoi.co(c) and g.kho.xu() >= g.cuoi.DS[c]["gia"] + (0 if du_dap else 6000) and g.kho.tra(g.cuoi.DS[c]["gia"]): g.cuoi.them(c)
	if du_dap:
		for i in g.bht.hang().size():
			var h: Dictionary = g.bht.hang()[i]
			if not h["het"] and (h["loai"] == "do" and not thay.has(g.DO.gid(h["id"])) or h["loai"] == "da" and not mocs.has("15 da bac Troi")): g.bht.mua_hiem(i)
		for id in g.DO.goc:                                   # che not mon con thieu
			if not thay.has(id) and g.nang.che(id): thay[id] = true
	var c = g.bht_choi
	while not g.cuoi.co("lan") and (int(c.so()["quay"]) > 0 or du_dap and g.kho.xu() > 1200):
		if not c.quay_tra(): break
		c.quay_thuong(c.quay_gieo())
		them_gio("quay")
	if mocs.has("FULL NHAN VAT") and c.loai_ca() < 24:        # du manh roi moi thong tha di cau
		for i in 10:
			var moi := 2 if g.nang.n("vl", "mat") > 0 else (1 if g.nang.n("vl", "nep") > 0 else 0)
			if moi > 0: g.nang.add("vl", c.MOI[moi][1], -1)
			c.ca_duoc(c.ca_gieo(moi))
			them_gio("ca")
	for x in ["rong", "phuong", "sat", "ho", "lan"]:
		if g.cuoi.co(x):
			if g.cuoi.dang() != x: g.cuoi.chon(x)
			break
	mac()

func _trung(cap: int) -> int:
	var s: Array = game.spare(cap)
	var d := {}
	for id in s:
		if not game.st["wear"].values().has(id): d[id] = true
	return s.size() - d.size()

# ---------- chuyen rieng ----------
var mau_h := -1                      # --chuyen=: so hoi coi nhu da ke xong
var mau_id: Array = []
var cr_id := ""                      # chuyen dang choi: moi khung hinh cong gio vao dung loai hoi
var di_toi := Vector2.INF
var loai := {}                       # loai hoi -> {danh, di, bu, tran, thua, lan}
var _f0 := 0
var _l0 := 0
var _hp := -1.0
var _gan := ""                       # loai cua khung hinh truoc (tran thua xong thi job da xoa)

func _loai() -> String:
	var c = game.cr
	if c.xong(cr_id): return "ve"
	var h: int = c.hoi(cr_id)
	if h == 2 and game.arena.fighting:
		return {"giu": "giu", "hotong": "dua", "ganh": "vac"}.get(game.arena.job.get("kind", ""), "bien")
	return "ve" if c.buoc(cr_id) != 1 else ["san", "dau", "bien", "dan", "trum"][h]

func _o(k: String) -> Dictionary:
	if not loai.has(k): loai[k] = {"danh": 0.0, "di": 0.0, "bu": 0.0, "tran": 0, "thua": 0, "lan": 0}
	return loai[k]

func _process(dt: float) -> void:
	if cr_id != "":
		if losses > _l0: say("  thua: Khoi con %d mau, vat phai giu con %d" % [int(low), int(_hp)])
		if game.arena.fighting: _hp = game.arena.job.get("hp", -1.0)
		if losses > _l0: _o(_gan if _gan != "" else _loai())["thua"] += losses - _l0
		var k := _loai()
		if game.arena.fighting: _gan = k
		if fights > _f0: _o(k)["tran"] += fights - _f0
		_o(k)["danh" if game.arena.fighting else "di"] += dt
	_f0 = fights
	_l0 = losses
	super._process(dt)

func bu_cr(k: String) -> void:
	them_gio(k)
	_o(_loai())["bu"] += GIO[k]

# di bo that toi mot cho, gap bay quai giua duong thi danh; tra ve false neu ket
func _di(q: Vector2, sat: float, con_do: Callable) -> bool:
	var het_h := clock + 150.0
	while con_do.call() and clock < het_h:
		if not game.arena.fighting and not game.busy:
			if Vector2(game.arena.hero["pos"]).distance_to(q) < sat: break
			if stuck > 4.0: break
			di_toi = q
		await get_tree().process_frame
	di_toi = Vector2.INF
	var ok: bool = not con_do.call() or Vector2(game.arena.hero["pos"]).distance_to(q) < sat + 8.0
	if not ok:
		fail("di toi khong duoc %s %s" % [game.room, q.round()])
		game.arena.hero["pos"] = q
	return ok

func _sang(r: String) -> void:
	if game.room == r: return
	game.enter(r, Vector2(game.maps[r]["start"][0], game.maps[r]["start"][1]))
	bu_cr("nhanh")
	await nghi(0.3)

func _chuyen(id: String) -> void:
	var c = game.cr
	cr_id = id
	var thua1 := 0
	var het_h := clock + 1800.0
	while clock < het_h and not c.xong(id):
		var h: int = c.hoi(id)
		var b: int = c.buoc(id)
		var n: int = c.dem(id)
		await _sang(c.vung(id))
		if h == 0 and b == 1:
			var q: Vector2 = game.nang.cho(game.room, "bay")
			if q == Vector2.INF:              # sach bai: ra xa cho quai quay lai
				var xa: Vector2 = game.arena.hero["pos"]
				for p in game.cho_ve:
					var o := Vector2(p[0]["pos"][0], p[0]["pos"][1])
					if o.distance_to(xa) < 175.0: xa = Vector2(game.maps[game.room]["start"][0], game.maps[game.room]["start"][1])
				if xa.distance_to(game.arena.hero["pos"]) > 30.0: await _di(xa, 24.0, func() -> bool: return game.packs.is_empty())
				else: await nghi(0.5)
				continue
			var f0 := fights
			await _di(q, 40.0, func() -> bool: return fights == f0)
			while game.arena.fighting or game.busy: await get_tree().process_frame
			continue
		var tid := ("cr_" if b != 1 or h == 2 else "crv_") + id
		var cho: Vector2 = c.cho_vat(tid)
		if h == 1 and b == 1: bu_cr("tim")
		await _di(cho, 26.0, func() -> bool: return true)
		var t0_: int = losses
		game.busy = true; game._chot()
		await c.noi_vat(tid)
		game.busy = false; game._tha()
		await get_tree().process_frame
		await get_tree().process_frame
		if h != c.hoi(id) or b != c.buoc(id) or n != c.dem(id):
			_o(["san", "dau", "bien", "dan", "trum"][h])["lan"] += 1
			thua1 = 0
		elif losses > t0_:
			thua1 += 1
			if thua1 >= 5:                    # nguoi that se di nang do; o day ghi lai roi cho qua de do tiep
				fail("chuyen %s hoi %d: thua 5 lan lien" % [id, h])
				c.dat(id, h, 2, c.can(id))
				thua1 = 0
		if clock > tui_t:
			tui_t = clock + 300.0
			if mau_h < 0: _tui()
	if not c.xong(id): fail("chuyen %s bo do o hoi %d buoc %d" % [id, c.hoi(id), c.buoc(id)])
	cr_id = ""

func _mau() -> void:
	if game.room == "" or game.busy or ended: return
	game.visible = false
	var c = game.cr
	mocs["PHA DAO"] = 0.0
	for k in game.maps:
		if game.capdo.VUNG.has(k) and not game.st["seen"].has(k): game.st["seen"].append(k)
	for k in c.ds:
		if not game.nang.co(k): game.st["call"].append(k)
	for k in c.ds:
		if c.so_hoi() + c.HOI <= mau_h and not mau_id.has(k): c.dat(k, c.HOI, 0)
	say("MAU %d hoi, suc %d, cap %d, quai x%s, mau %d" % [c.so_hoi(), game.pl.suc(), game.capdo.cap(), c.he(), game.arena.hero["max"]])
	for id in mau_id:
		var tu := clock
		var bu0 := bu
		await _chuyen(id)
		say("CHUYEN %s: %d giay ca bu" % [id, int(clock - tu + bu - bu0)])
	say("KET MAU %s" % JSON.stringify({"hoi": mau_h, "suc": game.pl.suc(), "loai": loai, "xu": game.kho.xu(), "da": game.st["da"], "vl": game.st["vl"], "trang": game.st["trang"]}))
	finish("mau xong")
