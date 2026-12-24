extends RefCounted
# Cap do nhan vat (game.capdo). Kinh nghiem (st["exp"]) la so goc duy nhat, cap luon tinh lai tu no: sau nay may chu chi can
# giu mot so. Moi diem kinh nghiem deu di qua nhan(), khong noi nao khac duoc cong thang vao st.
# Quai manh them dung bang phan mot nguoi dung cap duoc cong, nen danh o noi vua cap thi van "muc binh thuong".
var game

const MAX := 60
const HE_QUAI := 0.005                    # moi cap cua quai: mau va don them chung nay
const TRAN := 30                          # mot dong tiem nang toi da chung nay diem
const DS_TIEM := {                        # tiem nang: [ten, chi so, moi diem, chu, mau]
	"suc": ["Sức đánh", "cong", 0.5, "sát thương +%s%%", Color("#ff9a6a")],
	"ben": ["Sức bền", "mau", 2.0, "máu +%s", Color("#6fd16a")],
	"kheo": ["Khéo tay", "chi", 0.3, "%s%% đánh đau gấp rưỡi", Color("#ffd23f")],
	"hoi": ["Hơi dài", "khi", 0.4, "khí đầy nhanh +%s%%", Color("#6ab8ff")]}
# cap thap nhat cua quai tung vung; cot truyen di xa thi quai cu cung lon theo (xem cap_vung)
const VUNG := {"nui": 1, "rung": 1, "dong": 3, "troi": 3, "lang": 7, "dam": 8, "dao": 10, "loa": 12, "doi": 15, "xom": 16, "goc": 17, "hang": 18, "duong": 21,
	"songto": 22, "dongco": 23, "coso": 24, "muong": 25, "sapden": 26, "aobaom": 27, "chudong": 28, "congmay": 30, "dongnang": 31, "bienbac": 32, "batchu": 33,
	"benngan": 35, "chanthanh": 36, "bentrang": 37, "tayho": 38, "chuadem": 40, "truongthi": 41, "nuilao": 42, "trangvuong": 43, "benden": 45, "damsen": 46,
	"nuida": 47, "vuondao": 48, "dinhvo": 50}
const VUNG_SAN := [6, 14, 23, 32, 42, 50]   # sau vung Cong San Than
const QUA := 5                            # may cap thi co qua mot lan

var _tong: Array = []                     # _tong[L] = kinh nghiem can co de dat cap L
var _tran_nay := 0                        # so quai da tinh kinh nghiem trong tran nay

func fresh() -> Dictionary:
	# ban: khuon file luu; ma: ma rieng cua nhan vat (ngau nhien, khong lay gi tu may), de sau nay nhan ra khi len mang
	return {"ban": 11, "ma": Crypto.new().generate_random_bytes(8).hex_encode(), "exp": 0, "exp_gd": 0, "diem": {"suc": 0, "ben": 0, "kheo": 0, "hoi": 0}, "diem_tu": true}

# ---------- phep tinh thuan (khong dung toi man hinh, may chu dung lai duoc) ----------
static func exp_quai(c: int) -> int:      # mot con quai thuong cap c
	return 8 + 3 * c

static func can(c: int) -> int:           # tu cap c len c + 1
	return roundi(exp_quai(c) * (6.0 + 0.55 * c))

func tong(c: int) -> int:
	if _tong.is_empty():
		_tong = [0, 0]
		for i in range(1, MAX):
			_tong.append(_tong[-1] + can(i))
	return _tong[clampi(c, 1, MAX)]

func cap_tu(x: int) -> int:
	var c := 1
	while c < MAX and x >= tong(c + 1):
		c += 1
	return c

static func cap_gd(s: int) -> int:        # di toi giai doan s cua cot truyen thi thuong o cap nay
	return clampi(1 + floori(s * 0.93), 1, MAX)

# danh quai thap hon minh nhieu thi duoc it dan; danh quai cao hon thi duoc them chut
static func lech(minh: int, quai: int) -> float:
	var d := minh - quai
	if d > 5:
		return maxf(0.1, 1.0 - 0.15 * (d - 5))
	return 1.0 + 0.04 * clampi(-d, 0, 5)

# ---------- hoi ----------
func cap() -> int:
	return cap_tu(int(game.st.get("exp", 0)))

func phan() -> float:                     # da di duoc may phan cua cap nay, 0..1
	var c := cap()
	return 1.0 if c >= MAX else float(int(game.st["exp"]) - tong(c)) / can(c)

func so_diem() -> int:
	return cap() - 1

func con_diem() -> int:
	var n := so_diem()
	for k in game.st["diem"]:
		n -= int(game.st["diem"][k])
	return maxi(0, n)

func cong() -> Dictionary:                # chi so co duoc nho cap va tiem nang
	var n := so_diem()
	var g := {"mau": float(n), "cong": 0.3 * n}
	for k in DS_TIEM:
		var t: Array = DS_TIEM[k]
		g[t[1]] = g.get(t[1], 0.0) + int(game.st["diem"].get(k, 0)) * float(t[2])
	return g

func cong_vao(gear: Dictionary) -> void:
	var g := cong()
	for k in g:
		if g[k] > 0.0:
			gear[k] = gear.get(k, 0.0) + g[k]

func cap_vung(r: String) -> int:
	var v9 = game.arena.v9
	for i in v9.SO.VUNG.size():
		if v9.SO.VUNG[i]["id"] == r:
			return VUNG_SAN[mini(i, VUNG_SAN.size() - 1)]
	if v9.pb.o():
		return v9.pb.CAP[v9.pb.muc()]
	if not VUNG.has(r):
		return cap()
	return maxi(VUNG[r], cap_gd(int(game.st["stage"])) - 4)

func he_quai(c: int) -> float:
	return 1.0 + HE_QUAI * (c - 1)

func mau_cap(c: int) -> Color:            # xanh: de; trang: vua; cam: kho; do: chua nen vao
	var d := c - cap()
	return Color("#8fe08f") if d < -3 else (Color("#fff2d0") if d <= 2 else (Color("#ffb060") if d <= 5 else Color("#ff7b6b")))

# ---------- cong kinh nghiem ----------
func nhan(x: int, cho := Vector2.INF) -> void:
	if x <= 0 or game.training or cap() >= MAX:
		return
	var c0 := cap()
	game.st["exp"] = mini(int(game.st["exp"]) + x, tong(MAX))
	if cho != Vector2.INF:
		game.arena.pop(cho, "+%d EXP" % x, Color("#cdb4ff"), 1.0, 9)
	if cap() > c0:
		_len(c0)

func _len(c0: int) -> void:
	var c := cap()
	if game.st["diem_tu"]:
		tu_chia()
	game._sum()
	var h: Dictionary = game.arena.hero
	h["hp"] = minf(h["max"], h["hp"] + h["max"] * 0.3)
	game.am("goi")
	game.lop.hien("xong_viec", h["pos"], 1.1)
	game.arena.pop(Vector2(h["pos"]) + Vector2(0, -44), "LÊN CẤP %d!" % c, Color("#ffe14d"), 2.0, 14)
	var qua := 0
	for i in range(c0 + 1, c + 1):
		if i % QUA == 0:
			qua += 40 * i
			game.nang.add("da", game.nang.DA.keys().pick_random() + "2", 1)
	if qua > 0:
		game.kho.them_xu(qua)
		game.lop.bang("Cấp %d" % c, "Quà mốc: %d xu và đá khảm" % qua, Color("#ffe14d"), 2.4)
	elif not game.st["diem_tu"]:
		game.arena.pop(Vector2(h["pos"]) + Vector2(0, -58), "Có điểm tiềm năng để chia", Color("#d8e8ff"), 2.0, 9)

func vao_tran() -> void:
	_tran_nay = 0
	xet_truyen()

func ha(f: Dictionary) -> void:           # mot con quai bi ha, goi tu rot.ha
	if game.training or not f.has("cap") or _tran_nay >= 40:      # viec co quai ra mai: chi tinh 40 con dau
		return
	_tran_nay += 1
	var x: float = exp_quai(f["cap"]) * lech(cap(), f["cap"]) * (3.0 if f.has("ta") else 1.0)
	nhan(maxi(1, roundi(x)), Vector2(f["pos"]) + Vector2(0, -40))

func ha_boss(c: int, he := 0.4) -> void:  # thang boss: gan nua cap neu vua suc
	nhan(roundi(can(mini(c, MAX)) * he * lech(cap(), c)), Vector2(game.arena.hero["pos"]) + Vector2(0, -30))

func viec(he: float) -> void:             # viec san do, bi mat: tinh theo cap dang co
	nhan(roundi(can(cap()) * he), Vector2(game.arena.hero["pos"]) + Vector2(0, -30))

# cot truyen tien mot buoc thi duoc nua cap. File luu cu, hoac nhay nhieu buoc: bu cho kip cap thuong co o doan do
func xet_truyen() -> void:
	var s := int(game.st["stage"])
	var cu := int(game.st["exp_gd"])
	if s == cu or game.training:
		return
	game.st["exp_gd"] = s
	if s < cu:
		return
	if s - cu > 2:
		_bu(cap_gd(s))
	else:
		for i in range(cu, s):
			nhan(roundi(can(cap_gd(i)) * 0.5))
		_bu(cap_gd(s) - 4)

func _bu(c: int) -> void:
	if cap() >= c:
		return
	game.st["exp"] = tong(c)
	if game.st["diem_tu"]:
		tu_chia()
	game._sum()
	if not game.arena.fighting:
		game.arena.pop(Vector2(game.arena.hero["pos"]) + Vector2(0, -44), "Cấp %d" % c, Color("#ffe14d"), 2.0, 13)

# ---------- tiem nang ----------
func tu_chia() -> void:                   # chia deu: dong nao it nhat thi them truoc
	var d: Dictionary = game.st["diem"]
	for i in con_diem():
		var k: String = DS_TIEM.keys().reduce(func(x: String, y: String) -> String: return y if int(d[y]) < int(d[x]) else x)
		if int(d[k]) >= TRAN:
			return
		d[k] = int(d[k]) + 1

func them(k: String) -> bool:
	if con_diem() < 1 or int(game.st["diem"][k]) >= TRAN:
		return false
	game.st["diem"][k] = int(game.st["diem"][k]) + 1
	game._sum()
	return true

func gia_lai() -> int:                    # duoi cap 10 chia lai khong mat gi
	return 0 if cap() < 10 else 20 * cap()

func chia_lai() -> bool:
	if con_diem() == so_diem() or game.kho.xu() < gia_lai():
		return false
	game.kho.them_xu(-gia_lai(), false)
	for k in game.st["diem"]:
		game.st["diem"][k] = 0
	game.st["diem_tu"] = false
	game._sum()
	game._save()
	return true

# ---------- file luu ----------
func don() -> void:                       # file hong hay bi sua tay: dua ve khoang hop le
	var st: Dictionary = game.st
	st["exp"] = clampi(int(st["exp"]), 0, tong(MAX))
	st["exp_gd"] = maxi(0, int(st["exp_gd"]))
	var d := {}
	var con := so_diem()
	for k in DS_TIEM:
		var x: Variant = st["diem"].get(k, 0)
		d[k] = clampi(int(x) if typeof(x) in [TYPE_INT, TYPE_FLOAT] else 0, 0, mini(TRAN, con))
		con -= d[k]
	st["diem"] = d

# ---------- bang ----------
func mo_bang() -> void:
	if game.overlay != null:
		game._close_overlay()
		return
	if not game.gon.duoc():
		return
	game.hud.release_all()
	xet_truyen()
	_ve(game._window())

func _ve(v: VBoxContainer) -> void:
	for c in v.get_children():
		v.remove_child(c)
		c.queue_free()
	var c := cap()
	v.add_theme_constant_override("separation", 3)
	game.gdn.dau(v, "Cấp độ", "P")
	var t := Thanh.new()
	t.c = self
	t.custom_minimum_size = Vector2(440, 46)
	v.add_child(t)
	var g := cong()
	v.add_child(game._label("Nhờ cấp: máu +%d · sát thương +%s%% · đánh đau gấp rưỡi +%s%% · khí +%s%%" % [int(g["mau"]), so(g["cong"]), so(g["chi"]), so(g["khi"])], 9, Color("#9fe8c8")))
	var con := con_diem()
	for k in DS_TIEM:
		var x: Array = DS_TIEM[k]
		var n := int(game.st["diem"][k])
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 6)
		v.add_child(h)
		var l: Label = game._label(x[0], 10, x[4])
		l.custom_minimum_size.x = 62
		h.add_child(l)
		var o := Vach.new()
		o.n = n
		o.mau = x[4]
		o.custom_minimum_size = Vector2(152, 12)
		o.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(o)
		var m: Label = game._label("%d" % n, 10)
		m.custom_minimum_size.x = 18
		h.add_child(m)
		var p: Label = game._label(x[3] % so(n * float(x[2])), 9, Color("#d8e8ff"))
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(p)
		var id: String = k
		var b: Button = game._button("+1", func() -> void:
			if them(id):
				game._save()
			_ve(v))
		b.name = "them_" + k
		b.custom_minimum_size.x = 36
		b.disabled = con < 1 or n >= TRAN
		h.add_child(b)
	var d := HBoxContainer.new()
	d.add_theme_constant_override("separation", 8)
	v.add_child(d)
	var cl: Label = game._label("Còn %d điểm chưa chia" % con if con > 0 else ("Mỗi cấp được 1 điểm" if c < MAX else "Đã tới cấp cao nhất"), 9, Color("#ffd86a") if con > 0 else Color("#b8aa90"))
	cl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d.add_child(cl)
	d.add_child(game._button("Tự chia: %s" % ("BẬT" if game.st["diem_tu"] else "TẮT"), func() -> void:
		game.st["diem_tu"] = not game.st["diem_tu"]
		if game.st["diem_tu"]:
			tu_chia()
			game._sum()
		game._save()
		_ve(v)))
	var gia := gia_lai()
	var lai: Button = game._button("Chia lại" + (" (%d xu)" % gia if gia > 0 else ""), func() -> void:
		chia_lai()
		_ve(v))
	lai.disabled = con == so_diem() or game.kho.xu() < gia
	d.add_child(lai)
	v.add_child(game._label("Lên cấp nhờ hạ quái, thắng boss, làm nhiệm vụ, tìm bí mật. Quái kém mình quá 5 cấp cho ít EXP dần.", 8, Color("#b8aa90")))

static func so(x: float) -> String:       # 3 -> "3", 2.4 -> "2,4"
	return str(int(x)) if is_equal_approx(x, roundf(x)) else ("%.1f" % x).replace(".", ",")

class Vach extends Control:
	var n := 0
	var mau := Color.WHITE
	func _draw() -> void:
		for i in 30:
			draw_rect(Rect2(i * 5, 2, 4, 8), mau if i < n else Color("#0d0a14"))

class Thanh extends Control:
	var c
	func _draw() -> void:
		var g = c.game
		var f: Font = g.font
		var L: int = c.cap()
		draw_texture_rect_region(g.art.spr[g.nv.mat()]["tex"], Rect2(2, 0, 44, 44), Rect2(8, 0, 48, 48))
		draw_rect(Rect2(2, 0, 44, 44), Color("#b27c2c"), false, 2.0)
		draw_string(f, Vector2(56, 17), "%s · Cấp %d" % [g.nv.ten(), L], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#ffe14d"))
		var b: Dictionary = g.cb.moc(g.pl.suc())
		draw_string(f, Vector2(300, 15), "Sức mạnh %d · %s" % [g.pl.suc(), b["ten"]], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, b["col"])
		draw_rect(Rect2(56, 23, 380, 9), Color("#0d0a14"))
		draw_rect(Rect2(57, 24, 378.0 * c.phan(), 7), Color("#9a6af0"))
		draw_rect(Rect2(57, 24, 378.0 * c.phan(), 2), Color("#cdb4ff"))
		var s := "Cấp cao nhất"
		if L < MAX:
			var moc: int = (L / QUA + 1) * QUA
			s = "%d / %d EXP lên cấp %d · quà mốc ở cấp %d" % [int(g.st["exp"]) - c.tong(L), c.can(L), L + 1, moc]
		draw_string(f, Vector2(56, 43), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#d8e8ff"))
