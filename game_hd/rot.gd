extends RefCounted
# Do roi ra dat. Do duoc ghi vao gui ngay luc roi (thoat game, doi vung, chay tran deu khong mat);
# phan bay, nay, cot sang, hut ve nguoi chi la hinh. Tran nao roi gi thi chia san cho tung con luc vao tran.
var game

# ---------- bang roi ----------
# o do ma tung ho quai hay danh roi (nhan 2.5 lan)
const O_QUEN := {"go": ["vu", "bua", "nhan"], "dong": ["vu", "ao", "nhan"], "da": ["ao", "bua"], "nep": ["an", "bua"]}
const ROI_TA := [0, 76, 22, 2]           # quai tinh anh: ti le Thuong, Tot, Quy, Than
const CO_TA := 0.025                     # moi con trong bai co chung nay co hoi la tinh anh, moi tran toi da mot con
const DA_BAY := 0.26                     # bay quai: co hoi roi mot vien da
const BOSS_ROI := [[0, 72, 27, 1], [0, 55, 41, 4], [0, 28, 62, 10], [0, 14, 68, 18], [0, 5, 67, 28], [0, 0, 60, 40]]
const BOSS_MON := [2, 2, 3, 3, 3, 4]     # so mon do moi lan ha boss, theo bac
const BOSS_DA := [[2, 0.1], [2, 0.2], [2, 0.35], [2, 0.5], [3, 0.6], [3, 0.7]]     # so da, phan da bac cao
const XUI_THAN := 12                     # chung nay boss bac 2 tro len khong ra do Than thi lan sau chac chan ra
const CHUOI_LAU := 16.0                  # khong ha them con nao trong chung nay giay thi dut chuoi
const HUT := 42.0                        # lai gan chung nay thi vat bay vao nguoi

var ds: Array = []                       # vat dang nam ngoai dat
var chia: Array = []                     # phan cua tran dang danh: {"kind", "mon": [...]}
var kieu := ""
var cuoi := Vector2.INF                  # cho con quai cuoi cung nga
var chuoi := 0
var chuoi_t := 0.0
var con_ta := false                      # tran nay da co tinh anh chua
var bat_ta := true
var dem := {"roi": 0, "nhat": 0, "ta": 0, "mua": 0}
var _vung := ""
var _yen := 0.0                          # het tran bao lau roi
var _quy_t := 0.0
var _r := RandomNumberGenerator.new()    # chi dung cho hinh, khong dong toi hat giong cua tran danh

func _init() -> void:
	_r.seed = 4711

# ---------- tinh phan thuong ----------
func ho(k: String) -> String:            # ho vat lieu cua con quai
	for v in game.nang.TU:
		if game.nang.TU[v].has(k):
			return v
	return "da"

func da_he(he: String) -> String:
	for m in game.nang.DA:
		if game.nang.DA[m]["he"] == he:
			return m
	return "kim"

# kieu: bay | truyen | boss. Tra ve moi con quai mot phan
func tinh(waves: Array, k: String, co_do := true) -> Array:
	var out: Array = []
	var nhom := {}
	for i in waves.size():
		for q in waves[i]:
			out.append({"kind": q, "mon": [], "cuoi": i == waves.size() - 1})
	if out.is_empty():                   # viec khong co quai (hai co, dua thu) van co phan
		out.append({"kind": "gianhan", "mon": [], "cuoi": true})
	for p in out:
		var v := ho(p["kind"])
		if not nhom.has(v):
			nhom[v] = []
		nhom[v].append(p)
	for v in nhom:
		for i in ceili(nhom[v].size() * (4.0 if k == "boss" else 0.7)):
			nhom[v].pick_random()["mon"].append({"loai": "vl", "id": v, "n": 1})
	var sau: Array = out.filter(func(p: Dictionary) -> bool: return p["cuoi"])
	if co_do:
		(sau if randf() < 0.6 else out).pick_random()["mon"].append({"loai": "do", "kieu": k})
		if k == "bay" and game.kho.r.randf() < 0.45:      # va do can muoi mon nen do roi day hon truoc
			out[game.kho.r.randi() % out.size()]["mon"].append({"loai": "do", "kieu": k})
	if k == "boss" or randf() < (DA_BAY if k == "bay" else 0.75):
		var p: Dictionary = out.pick_random()
		var m: String = da_he(game.arena.FOES[p["kind"]]["he"]) if randf() < 0.7 else game.nang.DA.keys().pick_random()
		p["mon"].append({"loai": "da", "id": m + ("2" if k == "boss" or randf() < 0.1 else "1"), "n": 2 if k == "boss" else 1})
	if k == "boss":
		sau[0]["mon"].append({"loai": "vl", "id": "hon", "n": 2})
	if not game.st["vo"].is_empty() and (k != "bay" or randf() < 0.5):
		var t := trang({"bay": 1, "truyen": 2, "boss": 4}[k])
		if not t.is_empty():
			out.pick_random()["mon"].append(t)
	return out

func trang(n: int) -> Dictionary:
	var m: String = game.st["mon"] if randf() < 0.7 else game.st["vo"].pick_random()
	if game.nang.bac(m) == 3:            # mon da toi dinh thi trang roi sang mon con hoc duoc
		var con: Array = game.st["vo"].filter(func(x: String) -> bool: return game.nang.bac(x) < 3)
		if con.is_empty():
			return {}
		m = con.pick_random()
	return {"loai": "trang", "id": m, "n": n}

func _cap(bang: Array) -> int:
	var r := randf() * 100.0
	for i in 4:
		r -= bang[i]
		if r < 0.0:
			return i + 1
	return 4

# chon mon: 7 phan 10 la mon chua co, mon hop voi con quai thi hay ra hon
func chon(cap: int, quai := "") -> String:
	var all: Dictionary = game.DO.all
	var pool: Array = game.DO.goc.keys().filter(func(k: String) -> bool: return all[k]["cap"] == cap)
	var moi: Array = pool.filter(func(k: String) -> bool: return not game.st["items"].has(k))
	if not moi.is_empty() and randf() < 0.7:
		pool = moi
	var quen: Array = O_QUEN[ho(quai)] if quai != "" else []
	var tong := 0.0
	for k in pool:
		tong += 2.5 if quen.has(all[k]["o"]) else 1.0
	tong *= randf()
	for k in pool:
		tong -= 2.5 if quen.has(all[k]["o"]) else 1.0
		if tong <= 0.0:
			return k
	return pool[-1]

func _mo(x: Dictionary, quai: String) -> Dictionary:      # phan "do" chua biet mon nao: gio moi gieo
	if x["loai"] != "do" or x.has("id"):
		return x
	var xui := int(game.st["xui"])
	var cap: int = _cap(ROI_TA) if x["kieu"] == "ta" else game.DO.roll_cap(x["kieu"], xui)
	if xui >= game.DO.XUI:
		cap = maxi(cap, 3)
	if cap == 1 and randf() < minf(chuoi, 25.0) * 0.004:      # chuoi ha quai cang dai, do Thuong cang de hoa Tot
		cap = 2
	return {"loai": "do", "id": game.DO.gieo_he(chon(cap, quai), game.kho.r), "n": 1}

# ---------- goi tu tran danh ----------
func vao(waves: Array, k: String, co_do: bool) -> void:   # truoc arena.begin
	kieu = k
	con_ta = false
	cuoi = Vector2.INF
	chia = [] if game.training else tinh(waves, k, co_do)

# mot con vua hien ra: co the thanh tinh anh
func sinh(f: Dictionary) -> void:
	if con_ta or not bat_ta or kieu != "bay" or game.training or f["ai"] in game.arena.BOSS + ["truy"] or randf() >= CO_TA:
		return
	thanh_ta(f)

func thanh_ta(f: Dictionary) -> void:
	con_ta = true
	dem["ta"] += 1
	f["ta"] = 1.3
	f["name"] += " Tinh Anh"
	f["max"] = roundf(f["max"] * 2.2)
	f["hp"] = f["max"]
	f["dmg"] = roundf(f["dmg"] * 1.15)
	f["r"] *= 1.2
	game.am("goi")
	game.lop.hien("noi_gian", f["pos"], 0.9, {"r": f["r"], "he": f["he"], "col": Color("#ffd23f")})
	game.lop.bang(f["name"], "Khó đánh hơn, rơi đồ hơn hẳn", Color("#ffd23f"), 2.0)

# mot con bi ha (hoac nghe ke xong ma tan)
func ha(f: Dictionary) -> void:
	cuoi = f["pos"]
	if game.training or not game.arena.fighting:
		return
	game.capdo.ha(f)
	chuoi += 1
	chuoi_t = CHUOI_LAU
	if chuoi >= 5 and chuoi % 5 == 0:
		game.arena.pop(Vector2(game.arena.hero["pos"]) + Vector2(0, -30), "Chuỗi %d! Dễ rơi đồ hơn" % chuoi, Color("#ffd86a"), 1.5, 10)
	var mon: Array = []
	for p in chia:
		if p["kind"] == f["kind"]:
			mon = p["mon"]
			chia.erase(p)
			break
	if f.has("ta"):
		mon = mon + [{"loai": "do", "kieu": "ta"}, {"loai": "vl", "id": ho(f["kind"]), "n": 2}]
		if randf() < 0.7:
			mon.append({"loai": "da", "id": da_he(f["he"]) + ("2" if randf() < 0.25 else "1"), "n": 1})
	elif kieu == "bay" and randf() < minf(chuoi, 20.0) * 0.006:
		mon = mon + [{"loai": "vl", "id": ho(f["kind"]), "n": 1}]
	mon = mon + game.kho.roi(f, kieu)
	if not mon.is_empty():
		_tha(f["pos"], mon, f["kind"])

# het tran. Thang thi phan con lai do ra not; thua thi chi giu nhung gi da roi
func ket(won: bool, them := []) -> void:
	var mon: Array = []
	for p in chia:
		mon += p["mon"]
	chia = []
	if won and not (mon + them).is_empty():
		var p: Vector2 = cuoi if cuoi != Vector2.INF else Vector2(game.arena.hero["pos"])
		if kieu == "boss":
			dem["mua"] += 1
			game.lop.hien("no_dat", p, 0.5, {"r": 40.0, "col": Color("#ffd23f")})
		_tha(p, mon + them, "")
	kieu = ""

# ---------- cho nguoi khac goi ----------
# ds: [{"loai": "do"|"da"|"vl"|"trang", "id": ..., "n": ...}]
func tha(pos: Vector2, mon: Array) -> void:
	_tha(pos, mon, "")
	game._save()

# mua do cua boss; bac 0..5 = bac vung san. Tra ve danh sach da roi
func boss(pos: Vector2, bac: int) -> Array:
	bac = clampi(bac, 0, 5)
	game.capdo.ha_boss(game.capdo.VUNG_SAN[bac], 0.3)
	var mon: Array = []
	var co_than := false
	for i in BOSS_MON[bac]:
		var cap := _cap(BOSS_ROI[bac])
		if i == 0 and bac >= 2 and int(game.st.get("xui_than", 0)) >= XUI_THAN:
			cap = 4
		if i == 0 and int(game.st["xui"]) >= game.DO.XUI:
			cap = maxi(cap, 3)
		co_than = co_than or cap == 4
		mon.append({"loai": "do", "id": game.DO.gieo_he(chon(cap), game.kho.r, 1.5), "n": 1})
	var than_thoai: String = game.kho.gieo_do(bac)
	if than_thoai != "":
		mon.append({"loai": "do", "id": than_thoai, "n": 1})
	if bac >= 4 and not game.mang.on and game.kho.r.randf() * 100.0 < game.kho.CO_MANH:      # chuyen rieng chi co khi choi mot minh
		mon.append({"loai": "vl", "id": "manh", "n": 1})
	game.kho.them_xu(100 * (bac + 1))
	mon += [{"loai": "vl", "id": "mai", "n": 2 + bac}, {"loai": "vl", "id": "dava", "n": 2 + bac / 2}, {"loai": "vl", "id": "keo", "n": 1 + bac / 3}]
	if bac >= 4 and not game.cuoi.co("phuong") and game.kho.r.randf() < 0.06:
		game.cuoi.them("phuong")
		game.lop.bang("Phượng Hoàng Lửa", "Thú cưỡi mới", Color("#ffb03a"), 3.0)
	if bac >= 2:
		game.st["xui_than"] = 0 if co_than else int(game.st.get("xui_than", 0)) + 1
	for i in BOSS_DA[bac][0]:
		var cao: bool = randf() < BOSS_DA[bac][1]
		mon.append({"loai": "da", "id": game.nang.DA.keys().pick_random() + (("3" if bac >= 4 and randf() < 0.25 else "2") if cao else "1"), "n": 1})
	for i in 3:
		mon.append({"loai": "vl", "id": ["go", "dong", "da", "nep"].pick_random(), "n": 2 + bac})
	mon.append({"loai": "vl", "id": "hon", "n": 1 + bac / 2})
	if not game.st["vo"].is_empty():
		var t := trang(2 + bac)
		if not t.is_empty():
			mon.append(t)
	dem["mua"] += 1
	game.lop.hien("no_dat", pos, 0.5, {"r": 40.0, "col": Color("#ffd23f")})
	_tha(pos, mon, "")
	game._save()
	return mon

# ---------- roi ----------
static func sang(x: Dictionary) -> int:          # vat sang co nao: 1 thuong .. 4 than
	match x["loai"]:
		"do": return x["cap"]
		"da": return int(String(x["id"]).right(1))
		"vl": return 2 if x["id"] == "hon" else (4 if x["id"] in ["loi", "manh"] else 1)
	return 1

func _tha(p: Vector2, mon: Array, quai: String) -> void:
	var manh: Array = []
	for y in mon:
		var x: Dictionary = _mo(y, quai)
		var n := maxi(1, int(x.get("n", 1)))
		if x["loai"] == "do":
			for i in n:
				game.nhap_do(x["id"])
				manh.append({"loai": "do", "id": x["id"], "n": 1, "cap": game.DO.all[x["id"]]["cap"]})
		else:
			game.nang.add(x["loai"], x["id"], n, false)
			var k := mini(n, 4)                  # nhieu thi tung ra vai manh, moi manh mang mot phan
			for i in k:
				manh.append({"loai": x["loai"], "id": x["id"], "n": n / k + int(i < n % k), "cap": 1})
	manh.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return sang(a) < sang(b))      # mon quy ra sau cung
	var to := manh.size() > 6
	var i := 0
	for x in manh:
		var s := sang(x)
		dem["roi"] += 1
		x.merge({"tu": p, "den": _cho(p, 26.0 + (minf(70.0, manh.size() * 4.0) if to else 10.0)), "p": p, "z": 6.0, "t": -i * (0.07 if to else 0.05), "bay": 0.5 + 0.05 * s, "cao": 26.0 + 6.0 * s, "nam": false, "hut": false, "v": 40.0, "g": _r.randf() * 9.0, "sang": s, "giu": (0.6 + (manh.size() - i) * 0.07 if to else (0.9 if s >= 3 else 0.4))})
		ds.append(x)
		i += 1
	_vung = game.room
	_yen = 0.0

func _cho(p: Vector2, r: float) -> Vector2:      # cho nam: di toi duoc va khong de len vat khac
	var tot := p
	var xa := -1.0
	for i in 14:
		var q := p + Vector2.from_angle(_r.randf() * TAU) * _r.randf_range(14.0, r) * Vector2(1.0, 0.75)
		if game.blocked(q) or not game.arena.ROOM.grow(-6).has_point(q):
			continue
		var d := 60.0
		for x in ds:
			d = minf(d, (Vector2(x["den"]) - q).length() if not x["hut"] else 60.0)
		if d > xa:
			xa = d
			tot = q
		if d > 24.0:
			break
	return tot

func buoc(dt: float) -> void:
	if chuoi > 0 and not game.arena.fighting:
		chuoi_t -= dt
		if chuoi_t <= 0.0:
			chuoi = 0
	_quy_t = maxf(0.0, _quy_t - dt)
	if ds.is_empty():
		return
	if game.room != _vung or not game.arena.visible:      # sang vung khac: vao gui het, khong rot lai mon nao
		for x in ds:
			_nhat(x, false)
		ds.clear()
		return
	_yen = 0.0 if game.arena.fighting else _yen + dt
	var me: Vector2 = Vector2(game.arena.hero["pos"]) + Vector2(0, 2)
	var i := 0
	for x in ds.duplicate():
		x["t"] += dt
		var t: float = x["t"]
		i += 1
		if t < 0.0:
			continue
		if not x["nam"]:
			_bay(x, t)
			continue
		var d: float = me.distance_to(x["p"])
		if not x["hut"]:
			# mon quy nam lai lau hon mot chut cho kip nhin
			if t > x["bay"] + x["giu"] and d < HUT or _yen > (2.0 if ds.size() > 8 else 1.0) + 0.3 * x["sang"] + i * 0.04:
				x["hut"] = true
				x["t0"] = t
			continue
		x["v"] += 900.0 * dt
		x["p"] = Vector2(x["p"]).move_toward(me, maxf(x["v"], d * 3.0) * dt)
		x["z"] = lerpf(x["z"], 8.0, minf(1.0, dt * 9.0))
		if me.distance_to(x["p"]) < 7.0 or t - x["t0"] > 1.5:
			ds.erase(x)
			_nhat(x, true)

func _bay(x: Dictionary, t: float) -> void:      # vong cung, roi nay hai cai
	var b: float = x["bay"]
	var c: float = x["cao"]
	var s: int = x["sang"]
	x["p"] = Vector2(x["tu"]).lerp(x["den"], minf(1.0, t / (b + 0.22)))
	if t < b:
		x["z"] = 6.0 * (1.0 - t / b) + 4.0 * c * (t / b) * (1.0 - t / b)
	elif t < b + 0.22:
		var k := (t - b) / 0.22
		if not x.has("cham"):
			x["cham"] = true
			game.am("roi%d" % mini(s, 4), s >= 3)
			if s >= 4:
				game.arena.shake = maxf(game.arena.shake, 0.16)
		x["z"] = 4.0 * c * 0.28 * k * (1.0 - k)
	elif t < b + 0.34:
		var k := (t - b - 0.22) / 0.12
		x["z"] = 4.0 * c * 0.08 * k * (1.0 - k)
	else:
		x["z"] = 0.0
		x["p"] = x["den"]
		x["nam"] = true

func _nhat(x: Dictionary, keu: bool) -> void:    # toi tay Khoi: hien ten, keu mot tieng
	dem["nhat"] += 1
	if x["loai"] == "do":
		var lon: bool = keu and x["cap"] >= 4 and _quy_t <= 0.0 and not game.arena.fighting
		if lon:
			_quy_t = 1.6
		game.bao_do(x["id"], lon)
		if keu and not lon:
			game.am("nhat")
	else:
		game.nang.bao(x["loai"], x["id"], x["n"])
		if keu:
			game.am("nhat_da" if x["loai"] == "da" else "nhat_vl")
	if keu:
		game.lop.hien("nhat_len", Vector2(game.arena.hero["pos"]), 0.35, {"col": mau(x)})

# ---------- ve ----------
func mau(x: Dictionary) -> Color:
	match x["loai"]:
		"do": return game.DO.MAU[x["cap"]]
		"da": return game.arena.MAU_HE[game.nang.DA[String(x["id"]).left(-1)]["he"]]
		"vl": return Color("#ffd86a") if x["id"] == "hon" else Color("#e8e4da")
	return Color("#ffe9a8")

func hinh(x: Dictionary) -> String:
	return "vp_" + x["id"] if x["loai"] == "do" else game.nang.hinh(x["loai"], x["id"])

func ten(x: Dictionary) -> String:
	return game.DO.all[x["id"]]["ten"] if x["loai"] == "do" else game.nang.ten_cua(x["loai"], x["id"])

func xep(order: Array) -> void:                  # dua vat vao hang ve cua tran, theo chieu sau
	for x in ds:
		if x["t"] >= 0.0:
			order.append([x["p"].y + 4.0, "roi", x])

func _tam(c: CanvasItem, a: Vector2, w: float, h: float, col: Color, day: float) -> void:      # mot dai sang mo dan len tren va ra hai ben
	var m := Color(col, day)
	var o := Color(col, 0.0)
	for s in [-1.0, 1.0]:
		var g := a + Vector2(0, -h * 0.55)          # nua duoi dam, nua tren tan dan
		var n := Color(col, day * 0.62)
		c.draw_polygon(PackedVector2Array([a, a + Vector2(w * s, 0), g + Vector2(w * s * 0.9, 0), g]), PackedColorArray([m, o, o, n]))
		c.draw_polygon(PackedVector2Array([g, g + Vector2(w * s * 0.9, 0), a + Vector2(w * s * 0.8, -h), a + Vector2(0, -h)]), PackedColorArray([n, o, o, o]))

func ve(c: CanvasItem, x: Dictionary) -> void:
	var p: Vector2 = x["p"]
	var z: float = x["z"]
	var s: int = x["sang"]
	var col := mau(x)
	var t: float = x["t"] - x["bay"]
	var la_do: bool = x["loai"] == "do"
	var g: float = game.clock * 2.4 + x["g"]
	c.draw_set_transform(p + Vector2(0, 2), 0.0, Vector2(1.0, 0.45))
	c.draw_circle(Vector2.ZERO, clampf(8.0 - z * 0.12, 3.0, 8.0) * (1.0 if la_do else 0.7), Color(0.05, 0.03, 0.1, 0.4))
	c.draw_set_transform(Vector2.ZERO)
	if t > 0.0 and not x["hut"] and s >= 2:
		var len_ := clampf(t * 5.0, 0.0, 1.0)
		var tho := 0.85 + 0.15 * sin(g * 1.7)
		if la_do or s >= 3:
			var cao: float = [0.0, 0.0, 30.0, 84.0, 190.0, 230.0][s] * len_
			var w: float = [0.0, 0.0, 6.0, 10.0, 14.0, 20.0][s]
			_tam(c, p, w * 2.4, cao, col.darkened(0.25), 0.5 * tho)
			_tam(c, p, w * 1.1, cao * 0.95, col, 0.85 * tho)
			_tam(c, p, w * 0.45, cao * 0.88, Color(1, 1, 0.94), 1.0 * tho)
		c.draw_set_transform(p + Vector2(0, 2), 0.0, Vector2(1.0, 0.45))
		if s >= 4:                               # do Than: tia nang xoay tren dat
			for i in 8:
				var a := g * 0.35 + TAU * i / 8.0
				var r := 26.0 + 5.0 * sin(g * 2.0 + i * 2.0)
				c.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2.from_angle(a - 0.13) * r, Vector2.from_angle(a + 0.13) * r]), PackedColorArray([Color(col.lightened(0.3), 0.95 * len_), Color(col, 0.1), Color(col, 0.1)]))
		c.draw_arc(Vector2.ZERO, 10.0 + s + sin(g * 2.0), 0, TAU, 28, Color(col, 0.8 * len_), 1.5)
		var k := fposmod(g * 0.32, 1.0)
		c.draw_arc(Vector2.ZERO, 9.0 + 14.0 * k, 0, TAU, 28, Color(col, 0.55 * (1.0 - k) * len_), 1.2)
		c.draw_set_transform(Vector2.ZERO)
		for i in s * 2 - 2:                      # bui sang bay len doc theo cot
			var u := fposmod(g * 0.22 + i * 0.37, 1.0)
			game.lop.hat(c, "sao", p + Vector2(sin(i * 2.4 + g * 0.6) * 9.0, -u * [0, 0, 26, 60, 110, 130][s]), g + i, 0.5 + 0.3 * (i % 2), Color(col.lightened(0.4), sin(PI * u) * len_))
	if t > 0.0 and t < 0.3:                      # cham dat: vong bui
		c.draw_arc(p + Vector2(0, 2), 4.0 + 40.0 * t, 0, TAU, 20, Color(col, 0.8 - t * 2.6), 2.0)
	var k2 := 1.0 if la_do else 0.72
	if x["hut"]:
		k2 *= 0.8
		c.draw_line(p - Vector2(0, z + 5), p - Vector2(0, z + 5) - (Vector2(game.arena.hero["pos"]) - p).normalized() * minf(26.0, x["v"] * 0.06), Color(col, 0.6), 3.0)
	elif not x["nam"] and int(x["t"] * 24.0) % 2 == 0:
		k2 *= 1.06
	var nhun := sin(g * 1.3) * 1.2 if x["nam"] and s >= 2 else 0.0
	var tam := (p - Vector2(0, z + 7.0 * k2 + 1.0 + nhun)).round()
	var tex: Texture2D = game.art.spr[hinh(x)]["tex"]
	var o := tex.get_size() * k2
	if s >= 2:                                   # vien mau cap quanh mon do cho noi khoi nen co
		var tr: Texture2D = trang_hoa(hinh(x), tex)
		for v in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			c.draw_texture_rect(tr, Rect2(tam - o / 2.0 + v, o), false, Color(col, 0.95))
	c.draw_texture_rect(tex, Rect2(tam - o / 2.0, o), false)
	var l := fposmod(g * 0.45, 2.2)              # lap lanh thinh thoang mot cai
	if l < 0.4 and x["nam"]:
		var u := sin(PI * l / 0.4) * (4.0 if s < 3 else 6.0)
		var q := tam + Vector2(4, -4)
		c.draw_line(q - Vector2(u, 0), q + Vector2(u, 0), Color(1, 1, 0.95, 0.9), 1.0)
		c.draw_line(q - Vector2(0, u), q + Vector2(0, u), Color(1, 1, 0.95, 0.9), 1.0)

var _trang := {}
func trang_hoa(n: String, tex: Texture2D) -> Texture2D:      # bong trang cua hinh, de nhuom mau lam vien
	if not _trang.has(n):
		var im := tex.get_image()
		for y in im.get_height():
			for q in im.get_width():
				im.set_pixel(q, y, Color(1, 1, 1, im.get_pixel(q, y).a))
		_trang[n] = ImageTexture.create_from_image(im)
	return _trang[n]

func ve_ten(c: CanvasItem) -> void:              # ten mon, tranh de len nhau
	var da: Array = []
	for i in range(ds.size() - 1, -1, -1):
		var x: Dictionary = ds[i]
		if not x["nam"] or x["hut"] or (x["sang"] < 2 if x["loai"] == "do" else x["sang"] < 3):
			continue
		var s := ten(x)
		var w: float = game.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
		var r := Rect2(Vector2(x["p"]) + Vector2(-w / 2.0 - 3.0, -30.0), Vector2(w + 6.0, 11.0))
		r.position.x = clampf(r.position.x, game.cam.x + 2.0, game.cam.x + 478.0 - r.size.x)
		for lan in 12:
			var vuong := false
			for q in da:
				if q.intersects(r):
					vuong = true
					r.position.y = q.position.y - 11.5
			if not vuong:
				break
		da.append(r)
		var col := mau(x)
		c.draw_rect(r, Color(0.08, 0.06, 0.12, 0.78))
		c.draw_rect(Rect2(r.position + Vector2(0, 10), Vector2(r.size.x, 1)), Color(col, 0.9))
		c.draw_string(game.font, (r.position + Vector2(3, 8.5)).round(), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, col.lightened(0.2))

# vien vang va ten cua quai tinh anh
func ve_vien(c: CanvasItem, f: Dictionary, n: String, p: Vector2, khung: int, row: int, flip: bool) -> void:
	var tex: Texture2D = game.art.spr[n]["flip"] if flip else game.art.spr[n]["tex"]
	var s: Dictionary = game.art.spr[n]
	var tr := trang_hoa(n + str(int(flip)), tex)
	var k: float = f["ta"]
	var col := khung % int(s["n"])
	if flip:
		col = int(s["n"]) - 1 - col
	var o := Vector2(s["w"], s["h"]) * k
	var m := Color("#ffd23f").lerp(Color("#fff0a0"), 0.35 + 0.35 * sin(game.clock * 6.0))
	for v in [Vector2(1.6, 0), Vector2(-1.6, 0), Vector2(0, 1.6), Vector2(0, -1.6), Vector2(1.1, 1.1), Vector2(-1.1, 1.1), Vector2(1.1, -1.1), Vector2(-1.1, -1.1)]:
		c.draw_texture_rect_region(tr, Rect2((p - Vector2(o.x / 2.0, o.y)).round() + v, o), Rect2(col * s["w"], row * s["h"], s["w"], s["h"]), m)
	for i in 4:
		var u := fposmod(game.clock * 0.7 + i * 0.25, 1.0)
		game.lop.hat(c, "sao", p + Vector2(sin(i * 2.6 + game.clock) * o.x * 0.5, -u * (o.y + 8.0)), game.clock * 2.0 + i, 0.6, Color("#ffe98a", sin(PI * u)))
	var w: float = game.font.get_string_size(f["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x / 2.0
	c.draw_string_outline(game.font, p + Vector2(-w, -o.y - 5.0), f["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 4, Color("#1d1a26"))
	c.draw_string(game.font, p + Vector2(-w, -o.y - 5.0), f["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#ffd23f"))
