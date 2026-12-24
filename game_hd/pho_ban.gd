extends RefCounted
# Pho ban choi mot minh: 10 pho ban, moi pho ban 3 chang, moi chang don quai roi gap boss. Danh bang san dau thuong, di cung ba ban.
# s = san_boss.gd (muon bo vat don danh, cach ve va may ne cua no), a = arena, g = main. So lieu boss: pho_ban_so.gd (chung nguon voi ban online).
# Ban do la ban sao cua mot vung co san, khong co nguoi ke chuyen, khong tinh la vung cot truyen; thoat game giua chung thi ve cho cu.

const DS: Array = preload("res://pho_ban_so.gd").DS
const PHONG := "phoban"
const HE := {"kim": "Kim", "moc": "Mộc", "thuy": "Thủy", "hoa": "Hỏa", "tho": "Thổ"}
const HE_NGUOC := {"Kim": "kim", "Mộc": "moc", "Thủy": "thuy", "Hỏa": "hoa", "Thổ": "tho"}
# ---------- so de can bang: moi cot mot pho ban ----------
const MO_TU := [10, 14, 18, 24, 30, 35, 40, 44, 48, 51]            # giai doan truyen bat dau mo
const SUC := [25, 45, 70, 100, 125, 145, 170, 190, 220, 250]       # suc manh nen co
const BAC := [0, 0, 1, 2, 2, 2, 3, 3, 4, 5]                        # phan thuong ngang boss san than bac nay
const CAP := [7, 12, 17, 23, 28, 32, 37, 41, 46, 50]
const MAU := [3000, 3700, 4400, 5400, 6600, 7800, 9200, 10600, 12400, 14500]      # mau boss chang mot, khi di du ba ban
const DON := [22, 27, 33, 40, 47, 54, 62, 70, 82, 96]
const CHANG := [[1.0, 1.0], [1.2, 1.06], [1.5, 1.14]]              # nhan mau, don theo chang
const RIENG := {"pb6_2": [0.82, 0.74], "pb7_0": [0.92, 0.88], "pb7_2": [0.68, 0.74], "pb8_2": [0.72, 0.72], "pb9_2": [0.82, 0.8]}      # con nao net rieng kho qua thi bot rieng, do bang bai kiem pbd
const QUAI := [80.0, 480.0, 1.0, 5.0]                              # quai nho: mau dau, mau cuoi, don dau, don cuoi
const MANG := 3
const AM := {"pb0_2": "bamuoi", "pb1_2": "nhaptrang", "pb2_1": "mada", "pb2_2": "namcheo", "pb3_2": "ke", "pb4_1": "dbang", "pb4_2": "chan", "pb5_1": "babi", "pb5_2": "moctinh", "pb6_2": "han",
	"pb7_0": "ngutinh", "pb7_1": "quybien", "pb7_2": "congcong", "pb8_0": "hoabi", "pb8_2": "hotinh", "pb9_1": "thienloi", "pb9_2": "quychua"}      # 13 con kia co tieng rieng trong am.py
const LUAT := {"giap": "Giáp dày: nó ra chiêu xong là HỞ, đánh lúc đó", "cuong": "Càng mất máu càng hung", "bay": "Đàn đi cùng che cho nó: dọn đàn trước", "khien": "Có khiên: chém vỡ khiên trước khi nổ",
	"ne": "Hay lách: đánh lúc nó đang ra chiêu", "songlai": "Ngã rồi còn dậy một lần", "hutmau": "Trúng đòn là nó hút máu", "hoi": "Không bị đánh thì nó tự lành", "bayluon": "Bay cao khó trúng: ra chiêu xong nó đậu xuống",
	"chia": "Mất máu thì tách bóng", "tui": "Trúng đòn là mất cơm", "cam": "Mọc rễ một chỗ, đứng xa vẫn bị vươn tới", "nong": "Đứng sát là bỏng", "doihe": "Lúc nó ĐỎ RỰC thì ngưng tay, đòn bị dội lại", "neu": "Chỗ trốn mỗi lần một ít đi"}

class V extends RefCounted:
	var q := {}
	var toi := {"p": Vector2.ZERO}
class San extends RefCounted:         # hieu.gd can mot "san" de ve; o day chi muon phan hat bay
	var v := V.new()
	var vong: Array = []

var s
var a:
	get: return s.a
var g:
	get: return s.g
var B := {}                           # ma boss -> so lieu kieu san_so.BOSS
var hieu = preload("res://mang_vd_hieu.gd").new()
var bang
var leo = preload("res://leo_doc.gd").new()      # Leo Doc, dung chung san va luat boss
var p := -1                           # dang o pho ban nao
var chang := 0
var mang := 0
var t0 := 0.0
var goc: Array = []                   # [vung, x, y] de ve
var _dang := false                    # dang danh mot chang

func _init() -> void:
	hieu.san = San.new()
	leo.b = self
	for i in DS.size():
		for j in 3:
			var x: Dictionary = DS[i]["boss"][j]
			B[ma(i, j)] = {"name": x["ten"], "ai": "sanb", "he": HE[x["he"]], "hp": MAU[i] * CHANG[j][0], "dmg": DON[i] * CHANG[j][1], "r": float(x["r"]), "spd": 0.0 if x["luat"] == "cam" else 52.0,
				"col": s_mau(HE[x["he"]]), "gan": 52.0, "hinh": x["hinh"], "to": float(x["to"]), "bongma": x.get("bong", false), "luat": x["luat"], "chieu": x["chieu"], "phu": x.get("phu", DS[i]["quai"][0]), "tich": x["tich"]}

static func s_mau(he: String) -> Color:
	return {"Kim": Color("#e6ebf7"), "Mộc": Color("#86d65a"), "Thủy": Color("#5ab8ff"), "Hỏa": Color("#ff7a3a"), "Thổ": Color("#e0b04a")}[he]

static func ma(i: int, j: int) -> String:
	return "pb%d_%d" % [i, j]

func la(k: String) -> bool:
	return B.has(k)

func o() -> bool:
	return p >= 0 and g != null and g.room == PHONG

# ---------- so ghi ----------
func so() -> Dictionary:              # {"mo": so pho ban da qua, "lan": {ma boss: so lan ha}, "tg": {pho ban: giay nhanh nhat}}
	if typeof(g.st.get("pb")) != TYPE_DICTIONARY:
		g.st["pb"] = {}
	var d: Dictionary = g.st["pb"]
	d.merge({"mo": 0, "lan": {}, "tg": {}})
	return d

func lan(k: String) -> int:
	return int(so()["lan"].get(k, 0))

func tong() -> int:
	return B.keys().filter(func(k: String) -> bool: return lan(k) > 0).size()

func duoc_mo() -> bool:
	return int(g.st["stage"]) >= MO_TU[0] and not g.training

func khoa(i: int) -> String:          # "" la vao duoc
	if int(g.st["stage"]) < MO_TU[i]:
		return "Còn %d đoạn truyện nữa" % (MO_TU[i] - int(g.st["stage"]))
	if i > int(so()["mo"]):
		return "Qua %s trước đã" % DS[i - 1]["ten"]
	return ""

# ---------- vao, ra ----------
func dung_phong(i: int) -> void:
	p = i
	var m: Dictionary = g.maps[DS[i]["map"]]
	g.maps[PHONG] = {"name": DS[i]["ten"], "w": m["w"], "h": m["h"], "solid": m["solid"], "props": m["props"], "start": m["start"], "spots": {}, "packs": [], "exits": [], "ten_nuoc": DS[i]["map"]}
	for k in m:
		if not g.maps[PHONG].has(k) and not k in ["spots", "packs", "exits"]:
			g.maps[PHONG][k] = m[k]
	var r: String = DS[i]["map"]
	if not g.grounds.has(r):
		g.grounds[r] = ImageTexture.create_from_image(g.art.image("map_" + r))
	g.grounds[PHONG] = g.grounds[r]
	g.canh.ts.erase(PHONG)

func muc() -> int:                    # muc suc cua noi dang danh
	return leo.m if leo.dang() else p

func vao(i: int, leo_ := false) -> void:
	if g.busy or a.fighting or khoa(i) != "" or not duoc_mo():
		return
	g.busy = true
	g.tu.dung()
	if o():                           # dang o pho ban khac: ra han roi moi vao, de nen va nuoc doi theo
		await _ve()
	if not o():
		goc = [g.room, a.hero["pos"].x, a.hero["pos"].y]
		if s.o() and typeof(g.st.get("san_ve")) == TYPE_ARRAY and g.st["san_ve"].size() == 3:
			goc = g.st["san_ve"].duplicate()
	leo.tat()
	if leo_:
		leo.bat_dau()
	dung_phong(i)
	chang = 0
	mang = leo.MANG if leo_ else MANG
	t0 = g.clock
	var d: Array = DS[i]["cho"][0]
	await g.travel(PHONG, _cho_vao(Vector2(d[0], d[1])))
	g.busy = false

func _cho_vao(d: Vector2) -> Vector2:      # vao ngay gan chang mot, khoi phai di bo ca ban do
	for l in [130.0, 110.0, 90.0, 150.0]:
		for i in 16:
			var q: Vector2 = d + Vector2.from_angle(PI / 2.0 + TAU * i / 16.0) * l
			if not s._tuong(PHONG, q):
				return q
	return Vector2(g.maps[PHONG]["start"][0], g.maps[PHONG]["start"][1])

func ve() -> void:
	if g.busy or not o():
		return
	g.busy = true
	g.tu.dung()
	await _ve()
	g.busy = false

func _ve() -> void:
	var r := str(goc[0]) if goc.size() == 3 else "nui"
	g.bht.nap(r)                      # vao tu pho cho thi ve lai pho cho
	if not g.maps.has(r) or r == PHONG:
		r = "nui"
	var q := Vector2(float(goc[1]), float(goc[2])) if goc.size() == 3 else Vector2.ZERO
	if s._tuong(r, q):
		q = Vector2(g.maps[r]["start"][0], g.maps[r]["start"][1])
	p = -1
	leo.tat()
	g._sum()
	await g.travel(r, q)
	don()

func cho_goc() -> Array:              # cho dang dung tinh theo cot truyen, de san than va pho cho nho duong ve
	if not o():
		return [g.room, a.hero["pos"].x, a.hero["pos"].y]
	if goc.size() == 3 and goc[0] == g.bht.PHONG and typeof(g.bht.du().get("ve")) == TYPE_ARRAY:
		return g.bht.du()["ve"].duplicate()
	return goc.duplicate()

func nap(r: String) -> void:          # sap vao vung r: khong phai pho ban thi bo ban do muon
	if r != PHONG and g.maps.has(PHONG):
		p = -1
		leo.tat()
		g.maps.erase(PHONG)
		g.grounds.erase(PHONG)

func don() -> void:                   # ra khoi roi thi tra lai ban do muon
	p = -1
	if g.room != PHONG:
		g.maps.erase(PHONG)
		g.grounds.erase(PHONG)

func ghi(d: Dictionary) -> Dictionary:      # file luu khong bao gio ghi la dang o pho ban
	if d.get("room", "") != PHONG or goc.size() != 3:
		return d
	var r := d.duplicate()
	r["room"] = goc[0]
	r["x"] = goc[1]
	r["y"] = goc[2]
	if typeof(r.get("dang")) == TYPE_DICTIONARY:
		r["dang"] = r["dang"].duplicate()
		r["dang"]["vung"] = ""
	return r

func cho_chang() -> Vector2:
	var d: Array = DS[p]["cho"][chang]
	return Vector2(d[0], d[1])

func bay() -> void:                   # goi trong enter()
	if o() and chang < 3:
		g._thing("pbcho", leo.ten() if leo.dang() else "Chặng %d: %s" % [chang + 1, DS[p]["boss"][chang]["ten"]], cho_chang(), "")

func muc_tieu() -> String:
	if leo.dang():
		return leo.muc_tieu()
	return "%s: chặng %d/3, tới vòng sáng · còn %d mạng" % [DS[p]["ten"], chang + 1, mang]

func nhip() -> void:                  # moi khung hinh
	if not o() or a.fighting or _dang or g.busy or g.overlay != null or g.dlg.visible or chang > 2:
		return
	g.goal = muc_tieu()
	if a.hero["pos"].distance_to(cho_chang()) < 34.0:
		danh()

func danh() -> bool:                  # danh mot chang: quai roi boss. Thua thi mat mot mang, danh lai chang do
	if not o() or a.fighting or _dang:
		return false
	_dang = true
	g.busy = true
	g.tu.dung()
	g._chot()
	var i := p
	var j := chang
	var c := cho_chang()
	var k := ma(i, j)
	var q: Array = DS[i]["quai"]
	var cu: String = g.loot_kind
	g.loot_kind = "bay"
	g.chot_song = true
	a.hero["pos"] = _dat(c + Vector2(0, 60))
	var won := false
	if leo.dang():
		g.loot_kind = cu
		won = await leo.danh(c)
	else:
		won = await g.fight([[q[0], q[0], q[1]], [q[1], q[0], q[1], q[0]]], {"mid": c})
	g.loot_kind = cu
	if won and not leo.dang():
		if lan(k) == 0 and not g.auto:
			await g.noi(B[k]["name"].to_upper(), B[k]["tich"])
			await g.noi(B[k]["name"].to_upper(), LUAT[B[k]["luat"]] + ".")
		a.hero["pos"] = _dat(c + Vector2(0, 74))
		won = await g.fight([[k]], {"kind": "sanb", "id": k, "mid": c + Vector2(0, -16), "ra": c + Vector2(0, -12)})
		s.ds.clear()
	if won:
		if not leo.dang():
			_thuong(i, j, c)
			chang += 1
	else:
		mang -= 1
		a.hero["pos"] = _cho_vao(c)
		if mang > 0:
			g.tu.bao("Ngã rồi! Còn %d mạng, đánh lại %s này." % [mang, "tầng" if leo.dang() else "chặng"], 3.0)
	if chang > 2 or mang < 1:
		if mang < 1 and leo.dang():
			leo.ket()
		elif mang < 1:
			g.lop.bang("Hết mạng", "Về kiếm thêm đồ rồi quay lại nhé", Color("#ff9a6a"), 2.4)
		if not g.auto:
			await g.get_tree().create_timer(3.0 if won else 1.2).timeout
		await _ve()
	else:
		g.enter(PHONG, a.hero["pos"])
	g.busy = false
	g._tha()
	_dang = false
	return won

func _dat(q: Vector2) -> Vector2:
	for l in [0.0, 14.0, 28.0, 42.0, 56.0]:
		for i in 12:
			var x: Vector2 = q + Vector2.from_angle(TAU * i / 12.0) * l
			if not g.blocked(x):
				return x
	return q

func _thuong(i: int, j: int, c: Vector2) -> void:
	var k := ma(i, j)
	var dau := lan(k) == 0
	so()["lan"][k] = lan(k) + 1
	var b: int = BAC[i]
	if j < 2:                         # hai chang dau: vat lieu va xu; do xin nam o boss cuoi
		g.capdo.ha_boss(CAP[i], 0.2)
		g.kho.them_xu(roundi((40 + 30 * b) * (2.0 if dau else 1.0)))
		g.rot.tha(c, [{"loai": "vl", "id": "mai", "n": 1 + b / 2}, {"loai": "vl", "id": "dava", "n": 1 + b / 3}, {"loai": "da", "id": g.rot.da_he(B[k]["he"]) + ("1" if b < 3 else "2"), "n": 1}])
		if dau:
			g.lop.bang("Hạ được %s!" % B[k]["name"], "Ghi vào sổ phó bản: %d/30" % tong(), Color("#ffd23f"), 2.4)
		return
	g.rot.boss(c, b)
	var tg := roundi(g.clock - t0)
	var cu := int(so()["tg"].get(str(i), 0))
	if cu < 1 or tg < cu:
		so()["tg"][str(i)] = tg
	var loi := "Xong trong %d phút %02d giây" % [tg / 60, tg % 60] + (", nhanh nhất từ trước tới nay!" if cu > 0 and tg < cu else "")
	if int(so()["mo"]) <= i:          # lan dau qua pho ban nay
		so()["mo"] = i + 1
		g.rot.tha(c + Vector2(0, 20), [{"loai": "do", "id": g.rot.chon([2, 2, 3, 3, 3, 3, 4, 4, 4, 4][i]), "n": 1}, {"loai": "vl", "id": "loi", "n": 1 + i / 5}])
		loi += " · lần đầu: thưởng thêm"
	g.lop.bang("Phá xong %s!" % DS[i]["ten"], loi, Color("#ffd23f"), 3.0)
	g._save()

# ---------- he so khi quai sinh ra ----------
func he_so(k: String) -> Array:       # san_boss.lv goi: [nhan mau, nhan don]
	if p < 0:
		return []
	if la(k):
		var x: Array = s.SO.IT_BAN[clampi(g.st["party"].size(), 0, 3)]
		var R: Array = RIENG.get(k, [1.0, 1.0])
		if leo.dang():
			var L: Array = leo.he_so(k)
			return [x[0] * R[0] * L[0], x[1] * R[1] * L[1]]
		return [x[0] * R[0], x[1] * R[1]]
	var u := muc() / 9.0
	var F: Dictionary = a.FOES[k]
	return [lerpf(QUAI[0], QUAI[1], u) / F["hp"], lerpf(QUAI[2], QUAI[3], u) * 9.0 / F["dmg"]]

# ---------- bo nao boss ----------
func _bay_gio(f: Dictionary) -> float:
	return f.get("gio", 0.0)

func _hen(f: Dictionary, sau: float, viec: Callable) -> void:
	f["viec"].append([_bay_gio(f) + sau, viec])

func noi(f: Dictionary, chu: String, c := "#ffd86a", t := 1.2) -> void:
	var q := Vector2(f["pos"]) + Vector2(0, -cao(f) - 6.0)
	q.y = maxf(q.y, g.cam.y + 112.0)      # dung chui vao thanh mau boss
	a.pop(q, chu, Color(c), t, 12)

func cao(f: Dictionary) -> float:
	return g.art.spr[B[f["kind"]]["hinh"]]["h"] * B[f["kind"]]["to"] * 0.9

func boss(f: Dictionary, dt: float) -> void:
	var d: Dictionary = B[f["kind"]]
	if not f.has("viec"):
		f.merge({"viec": [], "gio": 0.0, "ho": 0.0, "bien": 0.0, "kh": 0.0, "kh_t": 0.0, "hoi": 0.0, "ngat": 0.0, "do_": 0.0, "dh": 4.0, "chia": 0, "dau_luc": -9.0, "nong": 0.0, "i": -1, "ten": "", "an_con": 3})
		f["t"] = 1.4
	f["gio"] += dt
	for k in ["ho", "bien", "choang"]:
		f[k] = maxf(0.0, f.get(k, 0.0) - dt)
	for x in f["viec"].duplicate():
		if f["gio"] >= x[0]:
			f["viec"].erase(x)
			x[1].call()
	_luat(f, d, dt)
	var to: Vector2 = s.h() - Vector2(f["pos"])
	f["di"] = false
	match f["state"]:
		"rest":
			f["qua"] = to.x < 0.0
			if f["spd"] > 0.0 and to.length() > d["gan"] + 8.0 and f["t"] > 0.15 and f["hoi"] <= 0.0:
				f["di"] = true
				f["pos"] = a.slide(f["pos"], to.normalized() * f["spd"] * dt)
			if f["t"] <= 0.0:
				_ra(f, d, to)
		"bao":
			if f["t"] <= 0.0:
				f["state"] = "rest"
				f["t"] = (1.5 if f["phase"] == 1 else 1.05) * ((0.55 + 0.45 * f["hp"] / f["max"]) if d["luat"] == "cuong" else 1.0)
				if d["luat"] in ["giap", "bayluon"]:
					f["ho"] = 2.2
					f["stun"] = maxf(f["stun"], 0.9)
					noi(f, "HỞ! Đánh mau!", "#9ff0a8")

func _ra(f: Dictionary, d: Dictionary, to: Vector2) -> void:
	var ds: Array = d["chieu"]
	var i := randi() % ds.size()
	if i == int(f["i"]):
		i = (i + 1) % ds.size()
	f["i"] = i
	f["ten"] = ds[i][1]
	a.vs.ra = [ds[i][1], ""]
	f["move"] = "pb"
	f["state"] = "bao"
	f["dir"] = to.normalized()
	s.dem["don"] += 1
	if not ds[i][0] in ["khien", "hoi", "hut"]:      # ba chieu nay tu noi cach pha
		noi(f, ds[i][1] + "!", "#fff0c0", 1.5)
	f["t"] = _chieu(f, ds[i][0], int(ds[i][2].get("n", 0)), f["dmg"])

func _san(q: Vector2, le := 24.0) -> Vector2:      # trong san, khong nam trong tuong
	q = s.trong_san(q, le)
	return q if not g.blocked(q) else a.grid.get_point_position(a._cell(q))

func _nhay(f: Dictionary, q: Vector2) -> Callable:
	return func() -> void:
		f["pos"] = q
		f["bien"] = 0.0

func _trai(m: Dictionary, x: Dictionary) -> Dictionary:
	return m.merged(x, true)

# tra ve so giay boss ban ra chieu
func _chieu(f: Dictionary, k: String, n: int, D: float) -> float:
	var q: Vector2 = f["pos"]
	var h: Vector2 = s.h()
	var g0 := (h - q).angle()
	var he: String = f["he"]
	var m := {"pb": he}
	match k:
		"giam":                       # nhay len roi giam xuong dung cho nguoi dung, n lan
			for i in maxi(1, n):
				_hen(f, i * 1.15, func() -> void:
					var c := _san(s.h())
					s.tron(c, 42.0, 0.95, D * 1.15, _trai(m, {"xong": _nhay(f, c)}))
					f["nhay"] = [f["pos"], c, f["gio"], 0.95])
			return maxi(1, n) * 1.15 + 0.3
		"quet":
			s.quat(q, g0, 1.1, f["r"] + 60.0, 0.75, D * 1.15, m)
			return 1.1
		"lao":
			for i in maxi(1, n):
				_hen(f, i * 1.15, func() -> void:
					var u: Vector2 = f["pos"]
					var w := _san(u + (s.h() - u).normalized() * minf(230.0, u.distance_to(s.h()) + 60.0), 14.0)
					s.vach(u, w, f["r"] + 4.0, 0.78, D * 1.2, _trai(m, {"xong": _nhay(f, w)})))
			return maxi(1, n) * 1.15 + 0.3
		"bien":
			for i in maxi(1, n):
				_hen(f, i * 1.4, func() -> void:
					var c := _san(s.h() + Vector2.from_angle(randf() * TAU) * 34.0)
					f["bien"] = 1.3
					_bui(f["pos"], he, 14)
					s.tron(c, 38.0, 0.9, D * 1.2, _trai(m, {"cho": 0.3, "xong": _nhay(f, c)})))
			return maxi(1, n) * 1.4 + 0.3
		"vong":                       # ba vanh lan ra, chen vao giua
			for i in 3:
				s.them("vanh", 0.9, 0.16, D, _trai(m, {"cho": i * 0.6, "p": q, "r0": 20.0 + i * 52.0, "r1": 58.0 + i * 52.0}))
			return 2.4
		"hut":
			s.them("hut", 0.3, 1.3, 0.0, {"p": q, "v": 60.0, "r": 150.0})
			s.tron(q, f["r"] + 40.0, 1.6, D * 1.5, m)
			noi(f, "Chạy ngược ra!", "#9ff0a8")
			return 1.9
		"day":
			s.tron(q, 118.0, 1.0, D * 0.7, _trai(m, {"day": 90.0}))
			return 1.4
		"mua":
			for i in 2:
				_hen(f, i * 0.9, func() -> void:
					for j in 4:
						s.tron(_san(s.h() + (Vector2.ZERO if j == 0 else Vector2.from_angle(randf() * TAU) * randf_range(30.0, 90.0)), 12.0), 27.0, 0.9, D * 0.9, _trai(m, {"cho": 0.12 * j})))
			return 1.7
		"nem":
			var lech := minf(0.34, 5.6 / n)
			for i in n:
				var u := Vector2.from_angle(g0 + (i - (n - 1) / 2.0) * lech)
				s.vach(q + u * 10.0, q + u * 230.0, 8.0, 0.9, D, m)
			return 1.3
		"set":
			for i in 3:
				_hen(f, i * 0.7, func() -> void:
					var u: Vector2 = (s.h() - Vector2(f["pos"])).normalized()
					s.vach(f["pos"], Vector2(f["pos"]) + u * 210.0, 15.0, 0.85, D * 1.05, m))
			return 2.5
		"luoi":                       # ngang truoc, doc sau
			for i in 5:
				var y := h.y - 120.0 + i * 60.0
				var x := h.x - 120.0 + i * 60.0
				s.vach(Vector2(h.x - 160.0, y), Vector2(h.x + 160.0, y), 13.0, 1.2, D, m)
				s.vach(Vector2(x, h.y - 120.0), Vector2(x, h.y + 120.0), 13.0, 1.1, D, _trai(m, {"cho": 1.3}))
			return 2.7
		"xoay":                       # hai luoi quay: chay theo chieu quay
			for i in 2:
				s.them("tia", 0.8, 2.4, D * 0.9, {"p": q, "g": g0 + 0.9 + PI * i, "v": 1.35, "L": 105.0, "w": 11.0})
			return 3.3
		"vung":
			for i in n:
				var c := _san(h if i == 0 else q + Vector2(randf_range(-120, 120), randf_range(-95, 95)), 14.0)
				s.tron(c, 25.0, 0.9, D * 0.5, _trai(m, {"cho": 0.1 * i, "t": 5.0, "t0": 5.0, "hinh": {"Hỏa": "lua", "Mộc": "khoi", "Thổ": "khoi"}.get(he, "")}))
			return 1.4
		"troi":
			s.tron(h, 23.0, 0.8, D * 0.5, _trai(m, {"choang": 0.9}))
			_hen(f, 1.3, func() -> void: s.tron(s.h(), 33.0, 1.1, D * 1.15, m))
			return 2.0
		"goi":
			_goi(f, n)
			return 0.8
		"phan":
			_phan(f, n)
			return 1.0
		"khien":
			f["kh"] = 12.0
			f["kh_t"] = 6.0
			noi(f, "Phá khiên!", "#9fdcff")
			return 0.5
		"hoi":
			f["hoi"] = 4.0
			f["ngat"] = 7.0
			noi(f, "Đang hồi máu, chém cho ngắt!", "#9ff0a8", 2.0)
			return 4.0
		"no":                         # ca san no, chi vai cho an toan
			var an: Array = []
			var so_an: int = maxi(1, f["an_con"])
			for i in 80:
				var c := _san(h + Vector2.from_angle(randf() * TAU) * randf_range(20.0, 80.0 if an.is_empty() else 190.0), 34.0)
				if c.distance_to(q) > f["r"] + 30.0 and an.all(func(x: Vector2) -> bool: return x.distance_to(c) > 80.0):
					an.append(c)
				if an.size() >= so_an:
					break
			if an.is_empty():
				an.append(_san(h, 34.0))
			if B[f["kind"]]["luat"] == "neu":
				f["an_con"] = maxi(1, int(f["an_con"]) - 1)
			s.them("san", 2.0, 0.25, D * 1.6, _trai(m, {"an": an, "r": 32.0, "neu": false}))
			return 2.4
	return 1.0

func theo(f: Dictionary) -> Array:    # dan di cung, khong ke bong
	return a.foes.filter(func(x: Dictionary) -> bool: return x != f and not x.has("pbg"))

func _goi(f: Dictionary, n: int) -> void:
	for i in mini(n, 6 - theo(f).size()):
		a._spawn(B[f["kind"]]["phu"], _san(Vector2(f["pos"]) + Vector2.from_angle(TAU * i / n) * 46.0))
		var x: Dictionary = a.foes[-1]
		x["max"] = maxf(8.0, roundf(x["max"] * 0.5))
		x["hp"] = x["max"]

func _tan_bong() -> void:
	for x in a.foes.duplicate():
		if x.has("pbg"):
			_bui(x["pos"], "bong", 8)
			a.foes.erase(x)

func _phan(f: Dictionary, n: int) -> void:      # hoa ra n bong giong het, danh vai nhat la tan; than that doi cho
	_tan_bong()
	var g1 := randf() * TAU
	for i in n:
		a._spawn("matranh", _san(Vector2(f["pos"]) + Vector2.from_angle(g1 + TAU * (i + 1) / (n + 1)) * 64.0))
		var x: Dictionary = a.foes[-1]
		x["pbg"] = f["kind"]
		x["name"] = f["name"]
		x["he"] = f["he"]
		x["r"] = f["r"]
		x["spd"] = 46.0
		x["max"] = maxf(20.0, roundf(f["max"] * 0.02))
		x["hp"] = x["max"]
	f["pos"] = _san(Vector2(f["pos"]) + Vector2.from_angle(g1) * 64.0)
	_bui(f["pos"], "bong", 14)

func _luat(f: Dictionary, d: Dictionary, dt: float) -> void:
	var ti: float = f["hp"] / f["max"]
	match d["luat"]:
		"chia":
			if int(f["chia"]) < (2 if ti < 0.3 else (1 if ti < 0.6 else 0)):
				f["chia"] = int(f["chia"]) + 1
				_phan(f, 2)
		"hoi":
			if f["gio"] - f["dau_luc"] > 2.5:
				f["hp"] = minf(f["max"], f["hp"] + f["max"] * 0.01 * dt)
		"nong":
			f["nong"] -= dt
			if f["nong"] <= 0.0 and s.h().distance_to(f["pos"]) < f["r"] + 30.0:
				f["nong"] = 1.2
				a.vs.sap("hơi nóng quanh mình nó", "nong")
				a.hit_hero(roundf(f["dmg"] * 0.12), s.h() - Vector2(f["pos"]), f["kind"])
		"doihe":
			f["do_"] = maxf(0.0, f["do_"] - dt)
			f["dh"] -= dt
			if f["dh"] <= 0.0:
				f["dh"] = 10.0
				f["do_"] = 3.0
				noi(f, "Dội đòn, ngưng tay!", "#ff7a5a", 1.6)
	if f["hoi"] > 0.0:
		f["hoi"] -= dt
		f["hp"] = minf(f["max"], f["hp"] + f["max"] * 0.018 * dt)
	if f["kh"] > 0.0:
		f["kh_t"] -= dt
		if f["kh_t"] <= 0.0:
			f["kh"] = 0.0
			noi(f, "Khiên nổ!", "#ff7a5a")
			s.tron(f["pos"], 125.0, 0.9, f["dmg"] * 1.5, {"pb": f["he"]})

func nhan(f: Dictionary) -> float:    # nhan vao sat thuong; -1 la khong trung
	var d: Dictionary = B[f["kind"]]
	if not f.has("viec") or f["bien"] > 0.35:
		return -1.0
	f["dau_luc"] = f["gio"]
	if f["kh"] > 0.0:
		f["kh"] -= 1.0
		f["flash"] = 0.08
		if f["kh"] <= 0.0:
			f["kh"] = 0.0
			_choang(f, 2.0, 3.0)
			noi(f, "VỠ KHIÊN! Đánh mau!", "#9ff0a8")
		return -1.0
	if f["hoi"] > 0.0:
		f["ngat"] -= 1.0
		if f["ngat"] <= 0.0:
			f["hoi"] = 0.0
			f["t"] = 0.0
			_choang(f, 1.5, 1.5)
			noi(f, "Ngắt được rồi!", "#9ff0a8")
	var ho: bool = f["ho"] > 0.0
	var k := 1.25 if ho else 1.0
	match d["luat"]:
		"giap": k = 1.25 if ho else 0.65
		"bayluon": k = 1.25 if ho else 0.6
		"ne":
			if f["state"] != "bao" and not ho and randf() < 0.22:
				a.pop(Vector2(f["pos"]) + Vector2(0, -cao(f) * 0.6), "Né!", Color("#d8e8ff"), 0.6, 10)
				return -1.0
		"bay": k *= 1.0 - minf(0.6, theo(f).size() * 0.15)
		"doihe":
			if f["do_"] > 0.0:
				k *= 0.5
				if not a.in_ally and f["nong"] <= f["gio"]:
					f["nong"] = f["gio"] + 0.8
					a.vs.sap("đòn dội lại", "doi")
					a.hit_hero(roundf(f["dmg"] * 0.16), s.h() - Vector2(f["pos"]), f["kind"])
	return k

func _choang(f: Dictionary, t: float, ho: float) -> void:
	f["ho"] = ho
	f["stun"] = maxf(f["stun"], t)
	f["viec"].clear()
	f["state"] = "rest"
	f["t"] = 0.6

func trung(v: Dictionary) -> void:    # don cua boss vua lam nguoi choi mat mau
	var f: Dictionary = s.con_boss()
	if f.is_empty() or not la(f["kind"]):
		return
	if v.has("day"):
		s.keo = 0.4
		s.keo_ve = s.h() + (s.h() - Vector2(v["p"]) + Vector2(0.1, 0.1)).normalized() * (float(v["day"]) + 30.0)
	match B[f["kind"]]["luat"]:
		"hutmau": f["hp"] = minf(f["max"], f["hp"] + f["max"] * 0.012)
		"tui":
			if a.rice > 0 and randf() < 0.4:
				a.rice -= 1
				a.pop(s.h() + Vector2(0, -26), "Bị móc mất cơm!", Color("#ff9a7a"), 1.2, 10)

func ha(f: Dictionary) -> bool:       # tra ve true neu no con day lai
	if B[f["kind"]]["luat"] == "songlai" and not f.has("day_roi"):
		f["day_roi"] = true
		f["hp"] = roundf(f["max"] * 0.3)
		s.ds.clear()
		_choang(f, 1.6, 1.6)
		noi(f, "Nó dậy lại!", "#ff9a7a", 1.8)
		_bui(f["pos"], f["he"], 24)
		return true
	return false

func chu_viec() -> Array:
	var f: Dictionary = s.con_boss()
	var d: Dictionary = B[f["kind"]]
	if f.get("ho", 0.0) > 0.0 or f["stun"] > 0.3:
		return ["", "HỞ: chém đi!", "#8fe08f", -1.0, ""]
	if f.get("kh", 0.0) > 0.0:
		return ["", "Khiên còn %d nhát, %d giây nữa nổ" % [f["kh"], ceili(f["kh_t"])], "#9fdcff", -1.0, ""]
	if f.get("hoi", 0.0) > 0.0:
		return ["", "Nó đang hồi máu: chém %d nhát nữa là ngắt" % ceili(f["ngat"]), "#9ff0a8", -1.0, ""]
	if f.get("do_", 0.0) > 0.0:
		return ["", "Nó ĐỎ RỰC: ngưng tay, đòn bị dội lại", "#ff9a7a", -1.0, ""]
	return ["", "%s! Ra khỏi vùng đỏ" % f["ten"] if f["state"] == "bao" and f.get("ten", "") != "" else LUAT[d["luat"]], "#ffd86a" if f["state"] == "bao" else "#d8e8ff", -1.0, ""]

# ---------- hinh ----------
func _bui(q: Vector2, he: String, n: int) -> void:
	hieu._no_tron(q, 26.0, HE_NGUOC.get(he, he), n)

func no(v: Dictionary) -> void:       # don vua giang: hat bay theo he
	if not v.has("pb"):
		return
	var x := {"kd": "v", "p": v.get("p", s.h()), "he": HE_NGUOC[v["pb"]], "r": v.get("r", 40.0)}
	match v["k"]:
		"vach": x.merge({"kd": "t", "p": v["a"], "g": (Vector2(v["b"]) - Vector2(v["a"])).angle(), "dai": Vector2(v["a"]).distance_to(v["b"]), "rong": v["w"]}, true)
		"vanh": x.merge({"kd": "o", "r1": v["r0"], "r": v["r1"]}, true)
		"quat": x.merge({"kd": "k", "g": v["g"], "nua": v["goc"]}, true)
		"san": x.merge({"kd": "z", "p": a.ROOM.get_center(), "r": 200.0}, true)
	hieu._no(x)
	hieu.san.vong.clear()

func buoc(dt: float) -> void:
	hieu.nhip(dt)

func ve_tren(c: CanvasItem) -> void:
	hieu.tren(c)

func ve_boss(f: Dictionary) -> void:
	var that := la(f["kind"])
	var d: Dictionary = B[f["kind"] if that else f["pbg"]]
	var q: Vector2 = f["pos"]
	var col: Color = a.MAU_HE[f["he"]]
	var chan := q + Vector2(0, f["r"] * 0.7 + 2.0)
	var len_ := 0.0
	if f.has("nhay") and f["gio"] - f["nhay"][2] < f["nhay"][3]:      # dang bay toi cho sap giam
		var u: float = (f["gio"] - f["nhay"][2]) / f["nhay"][3]
		chan = Vector2(f["nhay"][0]).lerp(f["nhay"][1], u) + Vector2(0, f["r"] * 0.7 + 2.0)
		len_ = 58.0 * sin(PI * u)
	elif d["luat"] == "bayluon" and f.get("ho", 0.0) <= 0.0:
		len_ = 12.0 + 3.0 * sin(a.clock * 3.0)
	g.shadow(a, chan - Vector2(0, 3), f["r"] / 8.0)
	if that:                          # hao quang duoi chan
		a.hu.ring(chan, f["r"] + 9.0, Color(col, 0.35), 3.0, 0.45)
		for i in 3:
			var x: float = a.clock * 1.6 + i * TAU / 3.0
			a.draw_circle(chan + Vector2(cos(x) * (f["r"] + 9.0), sin(x) * (f["r"] + 9.0) * 0.45), 2.4, col)
	var mau := Color(0.46, 0.34, 0.78, 0.94) if d["bongma"] else Color.WHITE
	if f.get("do_", 0.0) > 0.0:
		mau = Color(1.0, 0.45, 0.4)
	elif f["phase"] == 2:
		mau = mau * Color(1.0, 0.9 - 0.1 * sin(a.clock * 7.0), 0.88 - 0.1 * sin(a.clock * 7.0))
	if f.get("bien", 0.0) > 0.0:
		mau.a = 0.14
	var S: Dictionary = g.art.spr[d["hinh"]]
	var hang := 1 if int(S.get("rows", 1)) > 1 else 0
	var k := int(a.clock * (8.0 if f.get("di", false) else 3.0)) % mini(4, int(S["n"]))
	if int(S["n"]) >= 6 and hang == 0 and f["state"] == "bao":
		k = 4 if f["t"] > 0.35 else 5
	var rung := Vector2(sin(a.clock * 60.0), 0) if f["state"] == "bao" else Vector2.ZERO
	g.art.draw(a, d["hinh"], chan - Vector2(0, len_) + rung, k, hang, f.get("qua", s.h().x < q.x), f["flash"] > 0.0, d["to"], mau)
	if not that:
		return
	var c := cao(f)
	var giua := chan - Vector2(0, len_ + c * 0.5)
	if f.get("kh", 0.0) > 0.0:
		a.draw_circle(giua, c * 0.62, Color(0.55, 0.8, 1.0, 0.2 + 0.06 * sin(a.clock * 7.0)))
		a.draw_arc(giua, c * 0.62, 0, TAU, 40, Color("#c8ecff"), 2.0)
		a.draw_arc(giua, c * 0.62 + 4.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(f["kh_t"] / 6.0, 0.0, 1.0), 40, s.DO_BAO, 2.0)
	if f.get("hoi", 0.0) > 0.0:
		for i in 4:
			var y: float = fmod(a.clock * 26.0 + i * 13.0, 52.0)
			var w := chan + Vector2(-20.0 + i * 13.0, -y)
			a.draw_rect(Rect2(w - Vector2(1, 4), Vector2(3, 9)), Color(0.45, 1, 0.5, 1.0 - y / 52.0))
			a.draw_rect(Rect2(w - Vector2(4, 1), Vector2(9, 3)), Color(0.45, 1, 0.5, 1.0 - y / 52.0))
	if f.get("ho", 0.0) > 0.0 or f["stun"] > 0.0:
		for i in 3:
			a.draw_circle(chan + Vector2(cos(a.clock * 6.0 + i * 2.1) * f["r"], -c - len_ + sin(a.clock * 6.0 + i * 2.1) * 3), 2.4, Color("#ffe14d"))
	if d["luat"] == "nong" and randf() < 0.3:
		hieu._hat(chan + Vector2(randf_range(-30, 30), randf_range(-6, 6)), "hoa", 0.8)
	if f.get("dau_t", 0.0) > 0.0:
		a.dot(q + Vector2(-f["r"] - 8.0, -c * 0.6), f["dau"], 1.0)

func ve_cho(t: Dictionary) -> void:   # vong sang danh dau chang, kem mui ten quanh nguoi choi khi con xa
	if a.fighting:
		return
	var q: Vector2 = t["pos"]
	for i in 3:
		a.hu.ring(q, 12.0 + 9.0 * fposmod(a.clock * 0.8 + i / 3.0, 1.0) * 2.0, Color("#ffd23f", 0.8 - 0.25 * i), 2.0, 0.5)
	for i in 6:
		var y := fposmod(a.clock * 0.7 + i / 6.0, 1.0)
		a.draw_circle(q + Vector2((i - 2.5) * 7.0, -y * 46.0), 2.0 * (1.0 - y), Color("#ffe9a8", 1.0 - y))
	s.ve_san._ten(a, g, q + Vector2(0, 26), t["name"], Color("#ffe14d"))
	var d: Vector2 = q - s.h()
	if d.length() > 70.0:
		var u := d.normalized()
		var x: Vector2 = s.h() + u * 34.0
		a.draw_colored_polygon(PackedVector2Array([x + u * 11.0, x + u.orthogonal() * 6.0, x - u.orthogonal() * 6.0]), Color("#ffd23f"))

func mo_bang() -> void:
	if bang == null:
		bang = load("res://pho_ban_bang.gd").new()
		bang.g = g
		bang.b = self
	bang.mo()
