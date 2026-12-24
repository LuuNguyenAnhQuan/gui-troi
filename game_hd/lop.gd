extends Control
# Lop hieu ung ngoai chieu thuc: quai hien/tan, boss ra san, ruong, manh troi, ket ban, bi mat, di map moi...
# Chi de nhin, khong dung toi luat danh. Khong goi randf() de cac bai thu co hat giong khong bi lech.

const HAT := {"Hỏa": "lua", "Mộc": "la", "Thủy": "giot", "Thổ": "da", "Kim": "sao"}
const TOI_DA := 70
# hat bay lo lung cua tung vung khi troi quang
const KHI := {"nui": ["la", Color("#b8f07a")], "rung": ["la", Color("#9fd86a")], "lang": ["la", Color("#e8d86a")], "dong": ["bui", Color("#e8c890")], "troi": ["sao", Color("#fff2b0")],
	"dao": ["giot", Color("#bfeaff")], "loa": ["bui", Color("#e8d0a0")], "doi": ["la", Color("#e0b04a")], "xom": ["lua", Color("#ffb03a")], "goc": ["la", Color("#ffe14d")], "hang": ["bui", Color("#b8a8d8")],
	"dongco": ["sao", Color("#ffd86a")], "muong": ["lua", Color("#ffb03a")], "sapden": ["bui", Color("#8a7a9a")], "chudong": ["la", Color("#e0803a")], "congmay": ["sao", Color("#ffffff")], "dongnang": ["lua", Color("#ffcf5a")],
	"bienbac": ["giot", Color("#bfeaff")], "batchu": ["da", Color("#c8a070")], "benngan": ["sao", Color("#cfe0ff")], "chanthanh": ["bui", Color("#e0d8c8")], "bentrang": ["sao", Color("#fff2c8")], "tayho": ["la", Color("#ffb8d0")],
	"chuadem": ["lua", Color("#7fe8d8")], "truongthi": ["bui", Color("#d8d0b0")], "nuilao": ["la", Color("#b8e08a")], "trangvuong": ["la", Color("#ff9ab0")],
	"benden": ["giot", Color("#bfeaff")], "damsen": ["la", Color("#ffb8d0")], "nuida": ["bui", Color("#e8d0a0")], "vuondao": ["la", Color("#ff9ac0")], "dinhvo": ["sao", Color("#9ffce8")]}

var game
var hu
var ds: Array = []          # hieu ung tren mat dat
var man: Array = []         # hieu ung tren man hinh
var bien: Array = []        # bien chu giua man, hien lan luot
var dem := {}               # dem so lan, cho bai thu
var tg := 0.0
var do_t := 0.0             # vien do luc trung don
var buoc_t := 0.0
var cho := Vector2.ZERO

var cham := 0.0             # con quai cuoi nga: ca tran cham lai mot nhip
# hieu ung nao co tieng rieng thi keu luon o day: [tieng, tieng to]
const TIENG := {"mo_ruong": ["ruong", true], "nhat_manh": ["quy", true], "ket_ban": ["ketban", true], "lo_bimat": ["bimat", true], "xong_viec": ["xong", true], "thang": ["thang", false],
	"nga": ["nga", true], "quy": ["b_quy", true], "hoa_giai": ["b_xong", true], "tan": ["tan", false], "no_dat": ["no", false], "ne": ["ne", false], "het_chuong": ["xong", true], "do_quy": ["quy", true]}

func _keu(fn: String) -> void:
	if TIENG.has(fn):
		game.am(TIENG[fn][0], TIENG[fn][1])

func hien(fn: String, p: Vector2, t: float, more := {}) -> void:
	_keu(fn)
	dem[fn] = dem.get(fn, 0) + 1
	var e := {"fn": fn, "pos": p, "t": t, "max": t}
	e.merge(more)
	ds.append(e)
	if ds.size() > TOI_DA:
		ds.pop_front()

func hien_man() -> Array:      # dang mo bang: cot sang, chu lon khong ve de len bang
	return man if game.overlay == null else man.filter(func(e: Dictionary) -> bool: return e["fn"] == "loe")

func tren_man(fn: String, t: float, more := {}) -> void:
	_keu(fn)
	dem[fn] = dem.get(fn, 0) + 1
	var e := {"fn": fn, "t": t, "max": t}
	e.merge(more)
	man.append(e)

func bang(chu: String, phu := "", col := Color("#ffe9a8"), t := 2.0) -> void:
	dem["bang"] = dem.get("bang", 0) + 1
	if bien.size() < 3:
		bien.append({"chu": game.nv.ten_vao(chu), "phu": game.nv.ten_vao(phu), "col": col, "t": t, "max": t})

func don() -> void:
	ds.clear()

func hat(c: CanvasItem, n: String, p: Vector2, rot: float, k: float, col: Color) -> void:
	var t: Texture2D = game.art.spr["hu_" + n]["tex"]
	c.draw_set_transform(p, rot, Vector2(k, k))
	c.draw_texture(t, -t.get_size() / 2.0, col)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func h(i: float, s := 0.0) -> float:
	return fposmod(sin(i * 12.9898 + s * 78.233) * 43758.5453, 1.0)

func _process(dt: float) -> void:
	tg += dt
	do_t = maxf(0.0, do_t - dt)
	cham = maxf(0.0, cham - dt)
	if game.overlay == null:          # dang tam dung thi hieu ung cung dung
		for e in ds.duplicate():
			e["t"] -= dt
			if e["t"] <= 0.0:
				ds.erase(e)
		if game.hud.visible and not bien.is_empty():
			bien[0]["t"] -= dt
			if bien[0]["t"] <= 0.0:
				bien.pop_front()
		_buoc(dt)
	for e in man.duplicate():
		e["t"] -= dt
		if e["t"] <= 0.0:
			man.erase(e)
	queue_redraw()

# bui duoi chan khi chay; troi mua thi nuoc ban
func _buoc(dt: float) -> void:
	if game.room == "":
		return
	var p: Vector2 = game.arena.hero["pos"]
	buoc_t -= dt
	if p.distance_to(cho) > 9.0 and buoc_t <= 0.0:
		if p.distance_to(cho) < 60.0 and not game.arena.cuoi():
			hien("buoc", p + Vector2(0, 9), 0.4, {"mua": game.troi.on and game.troi.id() in ["mua", "dong"], "k": tg})
		cho = p
		buoc_t = 0.14

# ---------- tren mat dat (arena goi trong _draw) ----------
func ve_dat(tren: bool) -> void:
	for e in ds:
		if (e["fn"] in ["buoc", "ne", "hien_quai", "boss_den", "no_dat"]) != tren:
			call(e["fn"], e, 1.0 - e["t"] / e["max"])

func buoc(e: Dictionary, k: float) -> void:
	var p: Vector2 = e["pos"]
	if e["mua"]:
		hu.ring(p, 2.0 + 8.0 * k, Color(0.8, 0.92, 1, 0.6 * (1.0 - k)), 1.0, 0.5)
		return
	for i in 3:
		hu.c.draw_circle(p + Vector2((h(i, e["k"]) - 0.5) * 12.0, -5.0 * k), 1.2 + 2.0 * k, Color(0.9, 0.82, 0.66, 0.4 * (1.0 - k)))

func hien_quai(e: Dictionary, k: float) -> void:
	var p: Vector2 = Vector2(e["pos"]) + Vector2(0, 6)
	hu.ring(p, e["r"] * (0.4 + 1.3 * k), hu.fade(e["col"], k), 2.0, 0.5)
	hu.burst("bui", p, 7, e["r"] * 1.7, k, Color("#d8d0e0"), 1.2)

func boss_den(e: Dictionary, k: float) -> void:
	var p: Vector2 = Vector2(e["pos"]) + Vector2(0, 8)
	for i in 3:
		hu.ring(p, e["r"] * (4.2 - 3.0 * fposmod(k * 1.6 + i * 0.33, 1.0)), hu.fade(e["col"], k), 3.0, 0.5)
	hu.crack(p, 9, e["r"] * 3.4, k, Color("#2a1a20"))
	hu.up(HAT[e["he"]], p, 22, e["r"] * 5.0, 90.0, k, e["col"], 1.5)

func tan(e: Dictionary, k: float) -> void:
	var p: Vector2 = e["pos"]
	if game.art.spr.has(e["kind"]):
		game.art.draw(hu.c, e["kind"], p + Vector2(sin(k * 9.0) * 3.0, 9.0 - 20.0 * k), 0, 0, false, true, 1.0 - 0.35 * k, Color(e["col"], 0.8 * (1.0 - k)))
	hu.burst(HAT[e["he"]], p, 9, e["r"] * 2.6, k, e["col"], 1.1)
	hu.ring(p, e["r"] * (0.5 + 2.0 * k), hu.fade(e["col"], k), 2.5 * (1.0 - k) + 0.5, 0.7)

func trung(e: Dictionary, k: float) -> void:
	var p: Vector2 = e["pos"]
	for i in 4:
		var v := Vector2.from_angle(e["g"] + TAU * i / 4.0) * (12.0 if i % 2 == 0 else 7.0)
		hu.c.draw_line(p + v * k, p + v * (0.4 + k), hu.fade(e["col"], k), 2.0 * (1.0 - k) + 0.6)

func no_dat(e: Dictionary, k: float) -> void:
	hu.ring(e["pos"], e["r"] * (0.5 + 0.7 * k), hu.fade(e["col"], k), 3.0 * (1.0 - k) + 0.6)
	hu.burst("bui", e["pos"], 7, e["r"] * 1.2, k, e["col"], 1.3)

func ne(e: Dictionary, k: float) -> void:
	var d: Vector2 = e["dir"]
	for i in 6:
		var s := (h(i, e["k"]) - 0.5) * 16.0
		hu.c.draw_circle(Vector2(e["pos"]) + Vector2(0, 8) - d * (4.0 + 20.0 * k * h(i, 2.0)) + d.orthogonal() * s, 3.2 * (1.0 - k), Color(0.92, 0.9, 1, 0.5 * (1.0 - k)))

func an(e: Dictionary, k: float) -> void:          # hoi com nong
	var p: Vector2 = game.arena.hero["pos"]
	for i in 5:
		var t := fposmod(k * 1.5 + i * 0.2, 1.0)
		hu.c.draw_circle(p + Vector2((i - 2) * 6.0 + sin(t * 7.0 + i) * 3.0, -8.0 - 28.0 * t), 1.5 + 3.0 * t, Color(1, 1, 1, 0.4 * (1.0 - t) * (1.0 - k)))
	hu.up("sao", p, 9, 34.0, 36.0, k, Color("#8fe08f"), 0.9)

func noi_gian(e: Dictionary, k: float) -> void:
	var p: Vector2 = e["pos"]
	for i in 4:
		hu.ring(p, e["r"] * (1.0 + 4.0 * clampf(k * 1.4 - i * 0.12, 0.0, 1.0)), hu.fade(Color("#ff5a3a") if i % 2 == 0 else e["col"], k), 4.0 - i * 0.7, 0.8)
	for i in 12:
		var v := Vector2.from_angle(TAU * i / 12.0 + 0.2)
		hu.c.draw_line(p + v * e["r"] * (1.0 + 2.0 * k), p + v * e["r"] * (1.5 + 3.2 * k), hu.fade(Color("#ffb27a"), k), 3.0 * (1.0 - k) + 0.5)
	hu.burst(HAT[e["he"]], p, 14, e["r"] * 4.0, k, e["col"], 1.5)

func quy(e: Dictionary, k: float) -> void:        # boss het mau: anh sang ro ra tu nguoi
	var p: Vector2 = e["pos"]
	for i in 9:
		var a := TAU * i / 9.0 + tg * 0.25
		var v := Vector2.from_angle(a)
		var o := v.orthogonal() * (3.0 + 8.0 * k)
		var xa: Vector2 = p + v * (30.0 + 70.0 * sqrt(k))
		hu.c.draw_colored_polygon(PackedVector2Array([p, xa + o, xa - o]), Color(1, 0.95, 0.7, 0.6 * (1.0 - k)))
	hu.ring(p, 22.0 + 60.0 * k, hu.fade(Color("#ffe9a8"), k), 3.0)

func hoa_giai(e: Dictionary, k: float) -> void:    # ke tron chuyen: boss hoa thanh hat sang bay len
	var p: Vector2 = e["pos"]
	var w := 34.0 * sin(PI * minf(1.0, k * 1.2))
	if w > 0.5:
		hu.c.draw_rect(Rect2(p + Vector2(-w, -220), Vector2(w * 2.0, 232)), Color(1, 0.95, 0.7, 0.18))
		hu.c.draw_rect(Rect2(p + Vector2(-w * 0.45, -220), Vector2(w * 0.9, 232)), Color(1, 1, 0.9, 0.3))
	if game.art.spr.has(e["kind"]) and k < 0.7:
		game.art.draw(hu.c, e["kind"], p + Vector2(0, 14.0 - 46.0 * k), 0, 0, false, true, 1.0, Color(1, 0.95, 0.75, 0.85 * (1.0 - k / 0.7)))
	hu.up("sao", p, 26, 90.0, 130.0, k, Color("#fff2b0"), 1.5)
	for i in 3:
		hu.ring(p + Vector2(0, 10), 100.0 * clampf(k * 1.5 - i * 0.18, 0.02, 1.0), hu.fade(Color("#ffd86a"), k), 3.0, 0.5)

func thang(e: Dictionary, k: float) -> void:
	var p: Vector2 = game.arena.hero["pos"]
	hu.ring(p + Vector2(0, 8), 12.0 + 46.0 * k, hu.fade(Color("#ffd86a"), k), 3.0 * (1.0 - k) + 0.8, 0.5)
	hu.up("sao", p, 12 if e["to"] else 7, 60.0, 56.0, k, Color("#ffe14d"), 1.3 if e["to"] else 0.9)

func nga(e: Dictionary, k: float) -> void:
	var p: Vector2 = e["pos"]
	hu.ring(p + Vector2(0, 9), 8.0 + 34.0 * k, hu.fade(Color("#b8b0c8"), k), 2.0, 0.5)
	for i in 9:
		var t := clampf(k * 1.3 - h(i) * 0.3, 0.0, 1.0)
		hu.spr("la", p + Vector2((h(i, 3.0) - 0.5) * 70.0 + sin(t * 6.0 + i) * 6.0, -50.0 + 60.0 * t), t * 5.0 + i, 1.0, Color(0.75, 0.7, 0.8, sin(PI * t)))

func mo_ruong(e: Dictionary, k: float) -> void:
	var p: Vector2 = Vector2(e["pos"]) + Vector2(0, 2)
	var col: Color = e["col"]
	for i in 7:
		var v := Vector2.from_angle(-PI / 2 + (i - 3) * 0.34)
		var o := v.orthogonal() * 5.0
		var xa: Vector2 = p + v * 62.0 * minf(1.0, k * 4.0)
		hu.c.draw_colored_polygon(PackedVector2Array([p, xa + o, xa - o]), Color(col, 0.36 * (1.0 - k)))
	hu.up("sao", p, 16, 50.0, 60.0, k, col, 1.2)
	var q := p + Vector2(0, -34.0 * minf(1.0, k * 3.0) - 6.0 + sin(tg * 5.0) * 1.5)
	var al := clampf((1.0 - k) * 4.0, 0.0, 1.0)
	hu.c.draw_circle(q, 13.0, Color(col, 0.35 * al))
	hu.ring(q, 13.0, Color(col, al), 1.5)
	if game.art.spr.has("vp_" + e["mon"]):
		var s: Dictionary = game.art.spr["vp_" + e["mon"]]
		hu.c.draw_texture_rect(s["tex"], Rect2(q - Vector2(9, 9), Vector2(18, 18)), false, Color(1, 1, 1, al))

func nhat_manh(e: Dictionary, k: float) -> void:   # manh troi roi xuong roi thu vao gui
	var p: Vector2 = game.arena.hero["pos"]
	var w := 16.0 * sin(PI * k)
	if w > 0.5:
		hu.c.draw_rect(Rect2(p + Vector2(-w, -230), Vector2(w * 2.0, 240)), Color(0.6, 1, 0.88, 0.22))
		hu.c.draw_rect(Rect2(p + Vector2(-w * 0.4, -230), Vector2(w * 0.8, 240)), Color(0.9, 1, 0.97, 0.4))
	for i in 12:
		var r := 64.0 * (1.0 - k)
		hu.spr("sao", p + Vector2(0, -8) + Vector2.from_angle(TAU * i / 12.0 + k * 9.0) * r * Vector2(1, 0.6), k * 6.0, 1.2, Color(0.7, 1, 0.9, sin(PI * k)))
	if k < 0.75:
		game.art.draw(hu.c, "manh", p + Vector2(0, -90.0 + 90.0 * minf(1.0, k * 1.4)), 0, 0, false, false, 1.3, Color(1, 1, 1, minf(1.0, k * 5.0)))
	else:
		hu.ring(p, 70.0 * (k - 0.75) * 4.0, Color(0.7, 1, 0.9, (1.0 - k) * 3.0), 3.0)

func ket_ban(e: Dictionary, k: float) -> void:
	var p: Vector2 = game.arena.hero["pos"]
	var q: Vector2 = e["pos"]
	for i in 14:                       # soi chi noi hai nguoi
		var t := i / 13.0
		if t < k * 2.0:
			hu.c.draw_circle(q.lerp(p, t) + Vector2(0, -6.0 - 22.0 * sin(PI * t) + sin(tg * 6.0 + i) * 1.5), 1.8, hu.fade(e["col"], k))
	for x in [p, q]:
		hu.ring(x + Vector2(0, 8), 8.0 + 30.0 * k, hu.fade(e["col"], k), 2.5, 0.5)
	hu.up("sao", q, 14, 44.0, 50.0, k, e["col"], 1.2)

func lo_bimat(e: Dictionary, k: float) -> void:
	var p: Vector2 = e["pos"]
	var mo := sin(PI * minf(1.0, k * 1.1))
	hu.spiral(p, 46.0 * mo + 2.0, 11.0, -tg * 3.0, Color(0.75, 1, 0.92, 0.8 * (1.0 - k)), 2.0)
	for i in 2:
		hu.ring(p, 64.0 * clampf(k * 1.5 - i * 0.2, 0.02, 1.0), hu.fade(Color("#9fe8c8"), k), 2.5, 0.7)
	hu.up("sao", p, 18, 60.0, 70.0, k, Color("#bfffe9"), 1.1)

func xong_viec(e: Dictionary, k: float) -> void:
	var p: Vector2 = game.arena.hero["pos"]
	for i in 2:
		hu.ring(p + Vector2(0, 9 - 44.0 * clampf(k * 1.3 - i * 0.2, 0.0, 1.0)), 15.0, hu.fade(Color("#ffe9a8"), k), 2.0, 0.4)
	hu.up("sao", p, 10, 34.0, 50.0, k, Color("#ffe9a8"), 1.0)

# hat lo lung trong khong khi, ve sau cung
func khong_khi() -> void:
	if not KHI.has(game.room) or game.training or (game.troi.on and game.troi.id() in ["mua", "dong", "suong"]):
		return
	var x: Array = KHI[game.room]
	var al := 0.3 if game.arena.fighting else 0.6
	for i in 13:
		var toc := 9.0 + 12.0 * h(i)
		var q := Vector2(fposmod(h(i, 1.0) * 520.0 + tg * toc - game.cam.x * 1.1, 500.0) - 10.0, fposmod(h(i, 2.0) * 300.0 + tg * toc * (0.6 if x[0] in ["la", "bui"] else -0.5) - game.cam.y * 1.1, 290.0) - 10.0)
		hu.spr(x[0], game.cam + q + Vector2(sin(tg + i) * 8.0, 0), tg * (h(i, 4.0) - 0.5) * 2.0, 0.55 + 0.5 * h(i, 5.0), Color(x[1], al * (0.55 + 0.45 * sin(tg * 1.3 + i * 2.0))))

# ---------- tren man hinh ----------
func _vien(col: Color, day := 46.0) -> void:
	var o := Color(col, 0.0)
	var a := [Vector2.ZERO, Vector2(480, 0), Vector2(480, 270), Vector2(0, 270)]
	var b := [Vector2(day, day), Vector2(480 - day, day), Vector2(480 - day, 270 - day), Vector2(day, 270 - day)]
	for i in 4:
		var j := (i + 1) % 4
		draw_polygon(PackedVector2Array([a[i], a[j], b[j], b[i]]), PackedColorArray([col, col, o, o]))

func _chu(p: Vector2, s: String, co: int, col: Color) -> void:
	var w: float = game.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, co).x
	draw_string_outline(game.font, p - Vector2(w / 2.0, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, co, 5, Color(0.08, 0.06, 0.12, col.a))
	draw_string(game.font, p - Vector2(w / 2.0, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, co, col)

func _draw() -> void:
	if game.room != "" and game.hud.visible:
		var hp: float = game.arena.hero["hp"] / game.arena.hero["max"]
		if game.arena.fighting and hp < 0.3:
			_vien(Color(0.85, 0.1, 0.1, 0.3 + 0.14 * sin(tg * 6.0)))
		_ve_lien()
		if do_t > 0.0:
			_vien(Color(0.95, 0.2, 0.12, do_t * 1.6), 34.0)
		if not bien.is_empty():
			var e: Dictionary = bien[0]
			var k: float = 1.0 - e["t"] / e["max"]
			var al := clampf(k * 7.0, 0.0, 1.0) * clampf((1.0 - k) * 4.0, 0.0, 1.0)
			var y := 122.0
			var w := 170.0 * clampf(k * 5.0, 0.0, 1.0)
			draw_polygon(PackedVector2Array([Vector2(240 - w, y - 5), Vector2(240, y - 21), Vector2(240 + w, y - 5), Vector2(240, y + (22 if e["phu"] != "" else 9))]),
				PackedColorArray([Color(0, 0, 0, 0), Color(0.06, 0.04, 0.1, 0.75 * al), Color(0, 0, 0, 0), Color(0.06, 0.04, 0.1, 0.75 * al)]))
			for s in [-1.0, 1.0]:
				draw_line(Vector2(240, y + 5), Vector2(240 + s * w * 0.8, y + 5), Color(e["col"], 0.7 * al), 1.0)
			_chu(Vector2(240, y), e["chu"], 17, Color(e["col"], al))
			if e["phu"] != "":
				_chu(Vector2(240, y + 16), e["phu"], 9, Color(1, 1, 1, 0.9 * al))
	for e in hien_man():
		call(e["fn"], e, 1.0 - e["t"] / e["max"])

# danh trung lien tiep: con so nay len o mep phai, cang dai cang ruc
func _ve_lien() -> void:
	var n: int = game.arena.lien
	if n < 5 or not game.arena.fighting:
		return
	var b := mini(3, n / 15)
	var col: Color = [Color("#ffffff"), Color("#9fe8ff"), Color("#ffd86a"), Color("#ff8a5a")][b]
	var nay: float = clampf((game.arena.lien_t - 2.0) * 5.0, 0.0, 1.0)
	var al := clampf(game.arena.lien_t * 2.0, 0.0, 1.0)
	var p := Vector2(404, 104)
	if b > 0:
		draw_circle(p + Vector2(0, -6), 17.0 + 3.0 * b + 4.0 * nay, Color(col, 0.13 * al))
	for i in b * 3:
		var g := TAU * i / (b * 3.0) + tg * 2.0
		hat(self, "sao", p + Vector2(0, -6) + Vector2.from_angle(g) * (22.0 + 2.0 * b), tg * 4.0, 0.7, Color(col, al))
	_chu(p, str(n), 16 + 2 * b + int(4.0 * nay), Color(col, al))
	_chu(p + Vector2(0, 11), "liên hoàn", 8, Color(1, 1, 1, 0.85 * al))

func tuyet(e: Dictionary, k: float) -> void:        # tung tuyet chieu: man toi lai, vach sang do ve Khoi
	var al := sin(PI * minf(1.0, k + 0.12))
	draw_rect(Rect2(0, 0, 480, 270), Color(0.03, 0.02, 0.08, 0.38 * al))
	var c: Vector2 = Vector2(game.arena.hero["pos"]) - game.cam
	for i in 26:
		var v := Vector2.from_angle(TAU * (i + h(i)) / 26.0)
		var r := 95.0 + 190.0 * h(i, 3.0) * (1.0 - k)
		var o := v.orthogonal() * (1.5 + 2.5 * h(i, 5.0))
		draw_colored_polygon(PackedVector2Array([c + v * r, c + v * (r + 210.0) + o, c + v * (r + 210.0) - o]), Color(e["col"], 0.42 * al))
	draw_arc(c, 14.0 + 120.0 * sqrt(k), 0, TAU, 40, Color(e["col"], 1.0 - k), 5.0 * (1.0 - k) + 0.6)

func ha_xong(e: Dictionary, k: float) -> void:      # con cuoi nga: chop trang mot cai
	draw_rect(Rect2(0, 0, 480, 270), Color(1, 1, 0.92, 0.3 * (1.0 - k) * (1.0 - k)))

func do_quy(e: Dictionary, k: float) -> void:       # nhan do Quy, Than: cot sang dung len giua man
	var al := clampf(k * 6.0, 0.0, 1.0) * clampf((1.0 - k) * 3.0, 0.0, 1.0)
	var p := Vector2(240, 150)
	var w: float = 26.0 * minf(1.0, k * 5.0) * (1.0 + 0.08 * sin(tg * 14.0))
	draw_rect(Rect2(p.x - w, -4, w * 2.0, p.y + 4.0), Color(e["col"], 0.2 * al))
	draw_rect(Rect2(p.x - w * 0.5, -4, w, p.y + 4.0), Color(e["col"], 0.28 * al))
	draw_rect(Rect2(p.x - w * 0.16, -4, w * 0.32, p.y + 4.0), Color(1, 1, 0.92, 0.5 * al))
	for i in 18:
		var t := fposmod(k * 1.5 + h(i), 1.0)
		hat(self, "sao", p + Vector2((h(i, 1.0) - 0.5) * 90.0 * (1.0 - t * 0.5), -125.0 * t), tg * 3.0 + i, 0.6 + 0.6 * h(i, 2.0), Color(e["col"], sin(PI * t) * al))
	draw_texture_rect(game.art.spr["vp_" + e["id"]]["tex"], Rect2(p + Vector2(-20, -44.0 - 4.0 * sin(tg * 3.0)), Vector2(40, 40)), false, Color(1, 1, 1, al))

func toi_lai(_e: Dictionary, k: float) -> void:     # Khoi nga: bon phia toi lai
	_vien(Color(0.05, 0.03, 0.1, 0.85 * sin(PI * minf(1.0, k + 0.15))), 110.0)

func khung_phim(_e: Dictionary, k: float) -> void:  # boss ra san: hai vach den khep lai roi mo
	var d := 13.0 * clampf(sin(PI * k) * 2.2, 0.0, 1.0)
	draw_rect(Rect2(0, 0, 480, d), Color(0.04, 0.03, 0.07))
	draw_rect(Rect2(0, 270 - d, 480, d), Color(0.04, 0.03, 0.07))

func loe(e: Dictionary, k: float) -> void:          # deo do quy, kham da, che do: toe sang ngay cho bam
	var p: Vector2 = e["pos"]
	draw_arc(p, 6.0 + 30.0 * k, 0, TAU, 32, Color(e["col"], 1.0 - k), 3.0 * (1.0 - k) + 0.6)
	for i in 14:
		var v := Vector2.from_angle(TAU * i / 14.0 + h(i) * 0.4)
		hat(self, "sao", p + v * (8.0 + 38.0 * sqrt(k) * (0.6 + 0.4 * h(i, 2.0))) + Vector2(0, 14.0 * k * k), k * 5.0, 1.0 - 0.4 * k, Color(e["col"], (1.0 - k) * 1.4))

func het_chuong(e: Dictionary, k: float) -> void:    # du so manh troi quay quanh, phao hoa sao
	var al := clampf(k * 6.0, 0.0, 1.0) * clampf((1.0 - k) * 4.0, 0.0, 1.0)
	var g := Vector2(240, 96)
	draw_rect(Rect2(0, 0, 480, 270), Color(0.05, 0.04, 0.12, 0.45 * al))
	for i in 9:
		var q := g + Vector2.from_angle(TAU * i / 9.0 - PI / 2 + k * 1.2) * Vector2(92, 56) * minf(1.0, k * 4.0)
		if i < int(e["so"]):
			draw_circle(q, 12.0 + sin(tg * 5.0 + i) * 2.0, Color(0.6, 1, 0.88, 0.25 * al))
			game.art.draw(self, "manh", q + Vector2(0, 8), 0, 0, false, false, 1.1, Color(1, 1, 1, al))
		else:
			draw_arc(q, 6.0, 0, TAU, 18, Color(1, 1, 1, 0.3 * al), 1.0)
	for j in 4:
		var t := fposmod(k * 2.2 + j * 0.27, 1.0)
		var o := Vector2(70 + 113 * j, 44 + 34 * (j % 2))
		for i in 12:
			hat(self, "sao", o + Vector2.from_angle(TAU * i / 12.0) * 36.0 * sqrt(t) + Vector2(0, 14.0 * t * t), t * 4.0, 0.9, Color([Color("#ffd86a"), Color("#ff9a7a"), Color("#9fe8ff"), Color("#c58bff")][j], (1.0 - t) * al))
	_chu(g + Vector2(0, 2), "HẾT CHƯƠNG %d" % int(e["so"]), 20, Color(1, 0.88, 0.55, al))
	_chu(g + Vector2(0, 18), "Mảnh trời: %d/9" % int(e["so"]), 10, Color(0.75, 1, 0.92, al))

# ba canh ket: tram ban tay do troi / hon da bay len lam sao / quay ve bep lua dau truyen
func ket_truyen(e: Dictionary, k: float) -> void:
	var al := clampf(k * 5.0, 0.0, 1.0) * clampf((1.0 - k) * 4.0, 0.0, 1.0)
	var g := Vector2(240, 84)
	draw_rect(Rect2(0, 0, 480, 270), Color(0.05, 0.04, 0.12, 0.62 * al))
	match String(e["loai"]):
		"tram":
			var n: int = mini(int(e["so"]), 130)
			for i in n:                     # moi chuyen da ke la mot dom sang, bay len xep thanh vom troi
				var t := clampf(k * 3.2 - 1.2 * h(i), 0.0, 1.0)
				var u := (i + 0.5) / n
				var dich := Vector2(240.0 - 205.0 * cos(PI * u), 150.0 - (78.0 + 26.0 * (i % 3)) * sin(PI * u))
				var q := Vector2(240.0 + 150.0 * (h(i, 2.0) - 0.5), 262.0).lerp(dich, t * t * (3.0 - 2.0 * t))
				hat(self, "sao", q, tg + i, 0.9 + 0.3 * sin(tg * 4.0 + i), Color([Color("#ffd86a"), Color("#ff9a7a"), Color("#9fe8ff"), Color("#9fe08a"), Color("#e0b8ff")][i % 5], al))
			_chu(Vector2(240, 128), "TRĂM NGƯỜI GIỮ TRỜI", 20, Color(1, 0.88, 0.55, al))
			_chu(Vector2(240, 146), "%d chuyện đã kể tới nơi" % int(e["so"]), 10, Color(0.75, 1, 0.92, al))
		"da":
			var t := clampf(k * 1.9, 0.0, 1.0)
			var q := Vector2(240, 232).lerp(g + Vector2(0, -34), t * t * (3.0 - 2.0 * t))
			for i in 9:
				var o := q + Vector2.from_angle(TAU * i / 9.0 + k * 5.0) * 34.0 * (1.0 - 0.75 * t)
				draw_circle(o, 6.0, Color(0.6, 1, 0.88, 0.22 * al))
				draw_circle(o, 2.6, Color(0.8, 1, 0.94, al))
			draw_line(q, Vector2(240, 250), Color(1, 0.95, 0.7, 0.25 * al), 3.0)
			for i in 8:
				draw_line(q, q + Vector2.from_angle(TAU * i / 8.0 + k) * (16.0 + 5.0 * sin(tg * 5.0 + i)), Color(1, 0.96, 0.78, 0.8 * al), 1.6)
			draw_circle(q, 7.0, Color(1, 0.98, 0.86, al))
			_chu(Vector2(240, 128), "ĐÁ VÁ TRỜI", 20, Color(1, 0.88, 0.55, al))
			_chu(Vector2(240, 146), "Đi rồi về", 10, Color(0.75, 1, 0.92, al))
		_:
			for i in 26:
				var t := fposmod(h(i) + tg * 0.35, 1.0)
				hat(self, "lua", Vector2(240.0 + (h(i, 2.0) - 0.5) * 44.0 * (1.0 - 0.6 * t), 108.0 - 62.0 * t), tg, 1.5 * (1.0 - t), Color(1, 0.72, 0.35, al * (1.0 - t)))
			_chu(Vector2(240, 130), "CHUYỆN CÒN DỞ", 20, Color(0.86, 0.82, 1.0, al))
			_chu(Vector2(240, 148), "Rồi sao nữa bà?", 10, Color(1, 0.9, 0.7, al))

# man hinh dau: chin manh troi roi va than bay len (main ve, nam duoi cac nut)
func ve_dau(c: CanvasItem) -> void:
	for i in 3:
		var t := fposmod(tg / 5.0 + i * 0.37, 1.0)
		if t < 0.35:
			var k := t / 0.35
			var q := Vector2(130 + 150 * h(floorf(tg / 5.0 + i * 0.37), i) + 150.0 * k, 8.0 + 90.0 * k)
			c.draw_line(q - Vector2(34, 20) * sin(PI * k), q, Color(0.7, 1, 0.9, 0.6 * sin(PI * k)), 2.0)
			c.draw_circle(q, 2.5, Color(0.9, 1, 0.97, sin(PI * k)))
	for i in 22:
		var t := fposmod(h(i) + tg * (0.05 + 0.05 * h(i, 1.0)), 1.0)
		hat(c, "lua" if i % 3 else "sao", Vector2(480.0 * h(i, 2.0) + sin(tg + i) * 10.0, 280.0 - 260.0 * t), sin(tg + i) * 0.5, 0.6 + 0.5 * h(i, 3.0), Color(1, 0.8, 0.45, 0.55 * sin(PI * t)))

func nhat_len(e: Dictionary, k: float) -> void:      # vat roi vua vao gui: vai hat sang bay len vai
	for i in 5:
		var a: float = TAU * i / 5.0 + e["pos"].x
		hat(game.arena, "sao", Vector2(game.arena.hero["pos"]) + Vector2(cos(a) * 9.0 * (1.0 - k), -4.0 - 20.0 * k + sin(a) * 4.0), a + k * 4.0, 0.9 * (1.0 - k), Color(e["col"], 1.0 - k))
