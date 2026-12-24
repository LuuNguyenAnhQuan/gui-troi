extends RefCounted
# --part=kt: gieo thử nhiều người chơi, gọi đúng hàm rơi đồ và đập đồ của game, xem mấy giờ thì đủ bộ:
#   5 món Thần Thoại đang đeo, đều +10, 15 đá bậc Trời, 5 môn võ Thông Thần.
# --part=ktpb: như kt, thêm phó bản và Leo Dốc. KT_PB = phần của giờ cày sau cùng dành cho phó bản (0 tới 1).
# --part=ktdo: điểm chỉ số từng món trong cùng cấp, cùng loại.
# PHÚT dưới đây là giả định cho người chơi bình thường, không phải số đo người thật.
var g

var PHUT := {
	"truyen": 240.0,       # cốt truyện, kể cả đọc thoại (robot 58-78 phút)
	"ben_le": 240.0,       # bí mật, ải sự tích, tháp, câu cá
	"hoi": 6.3,            # một hồi chuyện riêng; robot đo 16,6 phút một chuyện (năm hồi), nhân 1,9 cho người
	"boss": 2.6,           # một lần hạ boss săn thần, kể cả đi, chờ, thua
	"pb": 11.0,            # một lượt phó bản ba chặng (robot chừng 5-6 phút, nhân 1,9)
	"leo": 15.0,           # một lượt Leo Dốc
	"tui": 0.12}           # phần thời gian thêm để dọn gùi, đập đồ
const BOSS_MOI_HOI := 0.25 # trong lúc làm chuyện riêng, cứ bốn hồi đi săn boss một lần
const NGUOI := 24
const TRAN_GIO := 160.0
const O := ["vu", "ao", "bua", "nhan", "nhan2"]

var phut := 0.0
var moc := {}
var boss := 0
var xu_luc := []
var co_pb := false
var phan_pb := 0.0

func dat(ok: bool, s: String) -> void:
	g._check(ok, s)

func chay(game, p: String) -> void:
	g = game
	g.busy = true
	g.save_path = "user://khong_co_thu_muc/luu.json"      # khỏi ghi đĩa hàng vạn lần
	co_pb = p == "ktpb"
	phan_pb = float(OS.get_environment("KT_PB"))
	match p:                         # thử giả định khác: chơi nhanh, chơi chậm
		"ktnhanh": PHUT.merge({"truyen": 130.0, "ben_le": 120.0, "hoi": 5.5, "boss": 2.0}, true)
		"ktcham": PHUT.merge({"truyen": 220.0, "ben_le": 240.0, "hoi": 7.5, "boss": 3.2}, true)
	if p == "ktdo":
		_diem_do()
		return
	var kq := {}
	var so_boss := []
	var tu := int(OS.get_environment("KT_TU"))      # KT_TU, KT_SO: chia ra nhieu may chay cung luc, chi in so
	var so := int(OS.get_environment("KT_SO"))
	for i in range(tu, tu + (so if so > 0 else NGUOI)):
		_mot(1000 + i)
		if so > 0: print("KTR %.2f %.2f %.2f" % [moc["het chuyen"], moc.get("5 mon TT", 160.0), moc["du bo"]])
		so_boss.append(boss)
		for k in moc:
			if not kq.has(k): kq[k] = []
			kq[k].append(moc[k])
		if i % 10 == 9: await g.get_tree().process_frame
	if so > 0:
		return
	print("KT gio (p10 | giua | p90 | lau nhat), %d nguoi" % NGUOI)
	for k in kq:
		var a: Array = kq[k]
		a.sort()
		print("  %-14s %.1f | %.1f | %.1f | %.1f" % [k, a[NGUOI / 10], a[NGUOI / 2], a[NGUOI * 9 / 10], a[-1]])
	so_boss.sort()
	print("  xu con luc het chuyen | ", xu_luc[0])
	print("  so boss ha: giua %d" % so_boss[NGUOI / 2])
	if p != "kt":
		return
	var x: Array = kq["du bo"]
	dat(kq["het chuyen"][NGUOI / 2] >= 40.0 and kq["het chuyen"][NGUOI / 2] <= 50.0, "nguoi giua xong het nhiem vu trong 40-50 gio")
	dat(x[NGUOI / 2] >= 64.0 and x[NGUOI / 2] <= 76.0, "nguoi giua du bo quanh 70 gio")
	dat(x[-1] <= 90.0 and x[NGUOI * 9 / 10] <= 85.0, "nguoi xui khong qua lau")

func _moc(k: String) -> void:
	if not moc.has(k):
		moc[k] = phut / 60.0

func _tran(waves: Array, kieu: String) -> void:      # đi đúng đường thật rot.vao, rot.ha, rot.ket
	g.arena.fighting = true
	g.rot.vao(waves, kieu, true)
	for w in waves:
		for q in w:
			var f: Dictionary = g.arena.FOES[q].duplicate()
			f.merge({"kind": q, "pos": g.arena.hero["pos"]}, true)
			if kieu == "bay" and not g.rot.con_ta and randf() < g.rot.CO_TA: f["ta"] = 1.3
			g.rot.con_ta = g.rot.con_ta or f.has("ta")
			g.rot.ha(f)
	g.arena.fighting = false
	g.rot.ket(true)
	g.rot.ds.clear()
	g.nang.drops.clear()
	g.toasts.clear()

func _boss(bac: int) -> void:
	boss += 1
	g.rot.boss(g.arena.hero["pos"], bac)
	g.rot.ds.clear()
	g.nang.drops.clear()
	g.toasts.clear()

func _pho_ban(i: int, dau: bool) -> void:      # như pho_ban._thuong, đủ ba chặng
	var b: int = g.arena.v9.pb.BAC[i]
	phut += PHUT["pb"]
	for j in 4: _boss(b)            # boss cuối rơi hai phần
	if dau: _mon_moc(i)

func _chang(b: int) -> void:
	g.kho.them_xu(40 + 30 * b)
	g.nang.add("vl", "mai", 1 + b / 2)
	g.nang.add("vl", "dava", 1 + b / 3)
	g.nang.add("da", g.nang.DA.keys().pick_random() + ("1" if b < 3 else "2"), 1)

func _mon_moc(i: int) -> void:
	g.nhap_do(g.rot.chon([2, 2, 3, 3, 3, 3, 4, 4, 4, 4][i]))
	g.nang.add("vl", "loi", 1)

func _leo(tang: int, moc_: Array) -> void:
	phut += PHUT["leo"]
	for i in tang:
		if i % 2 == 1: _boss(5)
		else: _chang(5)
	for i in moc_: _mon_moc(9)

func _mot(hat: int) -> void:
	seed(hat)
	g.kho.r.seed = hat
	phut = 0.0
	moc = {}
	boss = 0
	g.st = g._new_state()
	var st: Dictionary = g.st
	st["stage"] = 53
	st["exp_gd"] = 53
	st["che"] = "pl"
	st["vo"] = ["hoa", "moc", "thuy", "kim", "tho"]
	st["mon"] = "hoa"
	st["exp"] = g.capdo.tong(52)
	st["xu"] = 3000
	phut = PHUT["truyen"] + PHUT["ben_le"]
	var c = g.cr
	var ds: Array = c.ds.keys()
	var no := 0.0
	for i in ds.size():
		var id: String = ds[i]
		var bay: Array = g.maps[c.nha(id)]["packs"]
		for h in c.HOI:
			st["cr"][id] = [h, 1, 0]
			match h:
				0:
					var n: int = c.can(id)
					while n > 0:
						var w: Array = bay.pick_random()["waves"]
						_tran(w, "bay")
						for x in w: n -= x.size()
				1:
					for j in 2: _tran(c._dot(id, [4, 4, 5]), "truyen")
				2: _tran(c._dot(id, [3, 4, 4, 5, 5]), "truyen")
				3:
					for j in c.DAN: _tran(c._dot(id, [4, 5, 3]), "truyen")
				4: _tran(c._dot(id, [4, 5, 2]), "truyen")
			st["cr"][id] = [h + 1, 0, 0]
			g.kho.them_xu(120 + 4 * c.so_hoi())      # như chuyen._tra
			g.nang.add("vl", "hon", 1)
			g.nang.add("vl", "mai", 1)
			phut += PHUT["hoi"]
			no += BOSS_MOI_HOI
			if no >= 1.0:
				no -= 1.0
				phut += PHUT["boss"]
				_boss(mini(5, i / 9))
		g.nang.add("vl", "manh", 1)
		g.nang.add("vl", "keo", 1)
		g.nhap_do(g.DO.goc.keys().filter(func(k: String) -> bool: return g.DO.goc[k]["cap"] == 4 and g.DO.goc[k]["o"] != "an").pick_random())      # món Thần làm kỷ niệm
		_don()
		if co_pb and i % 6 == 5 and i / 6 < 10:      # mười phó bản rải đều trong lúc làm chuyện, mỗi cái qua một lần
			_pho_ban(i / 6, true)
	if co_pb:                        # năm lượt Leo Dốc, mỗi lượt thêm một mốc
		for k in 5: _leo(3 * (k + 1), [k])
	_moc("het chuyen")
	xu_luc.append([g.kho.xu(), moc.keys()])
	while not moc.has("du bo") and phut < TRAN_GIO * 60.0:
		if randf() * (PHUT["pb"] * (1.0 - phan_pb) + PHUT["boss"] * phan_pb) < PHUT["boss"] * phan_pb:      # chia theo giờ, không theo số lượt
			phut += PHUT["pb"] * PHUT["tui"]
			_pho_ban(9, false)
		else:
			phut += PHUT["boss"] * (1.0 + PHUT["tui"])
			_boss(5)
		_don()
	if not moc.has("du bo"): moc["du bo"] = TRAN_GIO

func _don() -> void:                 # một lượt dọn gùi: đeo, ghép, khảm, nâng võ, bán, đập
	var st: Dictionary = g.st
	for lan in 6:                    # mảnh: lấy ô còn trống trước
		if g.nang.n("vl", "manh") < g.cr.GHEP: break
		var thieu: Array = g.cr.thieu().filter(func(k: String) -> bool: return _can_o(g.DO.goc[k]["o"]))
		if thieu.is_empty(): break
		g.nang.add("vl", "manh", -g.cr.GHEP)
		g.nhap_do(thieu[0])
	_deo()
	for m in st["vo"]: g.nang.len_bac(m)
	if st["vo"].all(func(m: String) -> bool: return g.nang.bac(m) == 3): _moc("vo Thong Than")
	for b in ["1", "2"]:
		for m in g.nang.DA:
			while g.nang.ghep(m + b) != "": pass
	var lo := 0                      # 5 món x 3 lỗ, trong một món không trùng màu
	for m in g.nang.DA: lo += mini(5, int(st["da"].get(m + "3", 0)))
	if lo >= 15: _moc("15 da Troi")
	for cap in [1, 2, 3, 4]:
		for id in st["items"].keys():
			var d: Dictionary = g.DO.all[id]
			if d["cap"] != cap or d["o"] == "an" or id in g.bht.KHONG_BAN: continue
			var n: int = int(st["items"][id]) - 1      # giữ một món mỗi loại
			if n > 0:
				g.kho.them_xu(g.bht.gia_ban("do", id) * n, false)
				st["items"][id] = 1
	var tt: Array = O.map(func(o: String) -> String: return st["wear"][o]).filter(func(i: String) -> bool: return i != "" and g.DO.all[i]["cap"] == 5)
	if tt.size() >= 1: _moc("mon TT dau")
	if tt.size() == 5: _moc("5 mon TT")
	for lan in 400:
		var ds: Array = tt.filter(func(i: String) -> bool: return g.kho.cap_dap(i) < 10)
		if ds.is_empty(): break
		ds.sort_custom(func(a: String, b: String) -> bool: return g.kho.cap_dap(a) < g.kho.cap_dap(b))
		if not _dap(ds[0]): break
	if tt.size() == 5 and tt.all(func(i: String) -> bool: return g.kho.cap_dap(i) >= 10):
		_moc("5 mon +10")
		if lo >= 15 and moc.has("vo Thong Than"): _moc("du bo")

func _dap(id: String) -> bool:
	var n: int = g.kho.cap_dap(id)
	var gia: Array = g.kho.gia_dap(id)
	if g.kho.nut(id) or g.kho.khac_duoc(id):
		for x in g.kho.VA_NUT:
			if g.kho.nut(id) and g.nang.n("vl", x[0]) < x[1]:
				if not g.kho.tra((x[1] - g.nang.n("vl", x[0])) * g.bht.gia_mua("vl", x[0])): return false
				g.nang.add("vl", x[0], x[1] - g.nang.n("vl", x[0]), false)
		return g.kho.va_nut(id) or g.kho.khac_an(id)
	var can := {"mai": gia[1], "giu": g.kho.can_giu(id), "may": int(n >= 4)}
	var tien: int = gia[0]
	for k in can: tien += maxi(0, can[k] - g.nang.n("vl", k)) * g.bht.gia_mua("vl", k)
	if g.kho.xu() < tien: return false
	for k in can:
		var t: int = can[k] - g.nang.n("vl", k)
		if t > 0:
			g.kho.tra(t * g.bht.gia_mua("vl", k))
			g.nang.add("vl", k, t, false)
	return g.kho.dap(id, can["giu"] > 0, n >= 4) != ""

func _can_o(o: String) -> bool:
	var n: int = g.st["items"].keys().filter(func(k: String) -> bool: return g.DO.all[k]["cap"] == 5 and g.DO.all[k]["o"] == o).size()
	return n < (2 if o == "nhan" else 1)

func _deo() -> void:
	for id in g.st["items"]:
		var d: Dictionary = g.DO.all[id]
		if d["cap"] != 5 or g.st["wear"].values().has(id): continue
		for o in (["nhan", "nhan2"] if d["o"] == "nhan" else [d["o"]]):
			var cu: String = g.st["wear"].get(o, "")
			if cu == "" or g.DO.all[cu]["cap"] < 5:
				g.st["wear"][o] = id
				break

func _diem_do() -> void:
	var he := {"cong": 0.6, "mau": 0.35, "do": 0.6}      # như pl.suc()
	for cap in range(1, 6):
		for o in ["vu", "ao", "bua", "nhan"]:
			var ds: Array = []
			for id in g.DO.goc:
				var d: Dictionary = g.DO.goc[id]
				if d["cap"] != cap or d["o"] != o: continue
				var t := 0.0
				for k in d["so"]: t += d["so"][k] * float(he.get(k, 0.3))
				ds.append([snappedf(t, 0.1), id])
			ds.sort()
			ds.reverse()
			print("DO cap %d %s: %s" % [cap, o, ", ".join(ds.map(func(x: Array) -> String: return "%s %s" % [x[1], x[0]]))])
			if cap >= 3: dat(ds[-1][0] >= ds[0][0] * 0.55, "cap %d %s: mon yeu nhat khong qua nua mon manh nhat" % [cap, o])
