extends RefCounted
# Nhan vat nguoi choi (game.nv): danh sach, hinh, ten, net rieng, doi ten "Khoi" trong moi cau chu, man chon.
# Hinh ve o ve_hinh/ve_nv.py: "nv_<id>" di lai (26x32, 4 khung x 3 hang), "mat_<id>" chan dung (64x80). Khoi giu hinh cu "khoi".

const DS := {
	"khoi": {"ten": "Khôi", "nghe": "Người đeo gùi", "nu": false, "col": Color("#6f9be0"), "so": ["an", 6], "net": "Gùi đầy cơm: ăn hồi thêm 6 máu", "vo": "hoa",
		"gt": "Lớn lên bên bếp lửa bà Lả, đi đâu cũng đeo cái gùi và hỏi: rồi sao nữa?"},
	"can": {"ten": "Cẩn", "nghe": "Thợ rèn", "nu": false, "col": Color("#e8784a"), "so": ["cong", 5], "net": "Tay búa: sát thương +5%", "vo": "kim",
		"gt": "Quai búa giỏi, ít nói. Sắt nguội thì nung lại, việc khó thì làm tiếp."},
	"vinh": {"ten": "Vịnh", "nghe": "Dân chài lưới", "nu": false, "col": Color("#4cc4b8"), "so": ["toc", 6], "net": "Quen chạy bãi: chạy nhanh +6%", "vo": "thuy",
		"gt": "Nghe gió là biết cá về. Chân trần chạy trên bãi cát nhanh hơn người đi giày."},
	"bach": {"ten": "Bách", "nghe": "Võ sinh", "nu": false, "col": Color("#f0e4c8"), "so": ["chi", 8], "net": "Mắt tinh: 8% đánh đau gấp rưỡi", "vo": "moc",
		"gt": "Ba năm quét sân võ đường mới được cầm roi. Giờ xuống núi xem roi mình tới đâu."},
	"rang": {"ten": "Rạng", "nghe": "Thầy mo trẻ", "nu": false, "col": Color("#a88cf0"), "so": ["hoi", 5], "net": "Thuộc lời mo: chờ chiêu -5%", "vo": "tho",
		"gt": "Thuộc nửa quyển mo Mường. Đi tìm nửa còn lại ở những người còn nhớ."},
	"lua": {"ten": "Lụa", "nghe": "Thợ dệt vải", "nu": true, "col": Color("#ff94ac"), "so": ["lan", 1], "net": "Tay nải rộng: mang thêm 1 phần ăn", "vo": "moc",
		"gt": "Dệt được cả con đường lên mặt vải, chỉ chưa đi hết nó. Lần này đi cho biết."},
	"thao": {"ten": "Thảo", "nghe": "Người hái thuốc", "nu": true, "col": Color("#8fdc6a"), "so": ["mau", 10], "net": "Uống lá từ bé: máu +10", "vo": "tho",
		"gt": "Biết lá nào cầm máu, lá nào ngủ ngon. Lên rừng một mình đã quen chân."},
	"thuc": {"ten": "Thục", "nghe": "Nữ tướng cưỡi voi", "nu": true, "col": Color("#ffc84a"), "so": ["do", 6], "net": "Giáp đồng: giảm đòn 6%", "vo": "kim",
		"gt": "Từng cưỡi voi giữ ải. Voi về rừng rồi, người thì vẫn chưa chịu nghỉ."},
	"sen": {"ten": "Sen", "nghe": "Cô lái đò", "nu": true, "col": Color("#8fd4f4"), "so": ["goi", 9], "net": "Quen gọi đò: chờ gọi bạn -9%", "vo": "thuy",
		"gt": "Chở khách qua sông, nghe đủ thứ chuyện trên đời mà toàn là chuyện dở dang."},
	"yen": {"ten": "Yến", "nghe": "Ca nương", "nu": true, "col": Color("#d89cf4"), "so": ["khi", 8], "net": "Hơi dài: khí đầy nhanh +8%", "vo": "hoa",
		"gt": "Hát một câu, cả đình im. Lần này bỏ phách, cầm lấy chuyện của chính mình."}}

var game
var cho_moi := "khoi"            # nguoi se dung cho van moi (man chon dat)
var man: Control = null          # man chon dang mo

# ---------- hoi ----------
func id() -> String:
	var i := String(game.st.get("nv", "khoi"))
	return i if DS.has(i) else "khoi"

func ds(nu: bool) -> Array:
	return DS.keys().filter(func(i: String) -> bool: return DS[i]["nu"] == nu)

func hinh_cua(i: String) -> String:
	return "khoi" if i == "khoi" else "nv_" + i

func hinh() -> String:           # ten sprite dang dung
	var n := hinh_cua(id())
	if not game.art.spr[n].has("white"):
		game.art.trang(n)
	return n

func mat() -> String:            # chan dung 64x80
	return "mat_" + id()

func ten() -> String:
	return DS[id()]["ten"]

func la_nu() -> bool:
	return DS[id()]["nu"]

func cao() -> float:             # hinh moi cao hon Khoi bao nhieu diem (cho mu, long chim)
	return float(game.art.spr[hinh_cua(id())]["h"]) - 28.0

# mat tron nho tren HUD: lay phan dau, ke ca non mu
func vung_mat() -> Rect2:
	return Rect2(2, 0, 18, 18) if id() == "khoi" else Rect2(2, 0, 22, 22)

func cong_vao(gear: Dictionary) -> void:
	var s: Array = DS[id()]["so"]
	gear[s[0]] = gear.get(s[0], 0.0) + float(s[1])

func doc_luu() -> String:        # nguoi trong file luu, de man dau ve dung nguoi
	if FileAccess.file_exists(game.save_path):
		var d = JSON.parse_string(FileAccess.get_file_as_string(game.save_path))
		if typeof(d) == TYPE_DICTIONARY and DS.has(String(d.get("nv", "khoi"))):
			return String(d.get("nv", "khoi"))
	return "khoi"

# ---------- doi ten, doi cach goi ----------
# Loi thoai viet cho Khoi. Moi cho hien chu deu qua day: "Khoi" thanh ten da chon; nguoi khac goi "cau" thi nhan vat nu nghe la "co".
const RIENG_NU := [["Công tử đi đâu", "Cô nương đi đâu"], ["Chú em khỏe thế", "Cô em khỏe thế"], ["Chú canh hộ", "Cô em canh hộ"], ["Ơ, chú chưa đi", "Ơ, cô em chưa đi"], ["Hai chú trốn đi", "Hai em trốn đi"],
	["Anh đi vá trời à", "Chị đi vá trời à"], ["Các anh đi tìm của quý", "Các bạn đi tìm của quý"], ["Bà cậu", "Bà của cô"], ["bà cậu", "bà của cô"]]
const GIU := ["KHÔI", "THÁNH GIÓNG"]      # loi cua chinh minh; Giong xung "to", goi "cau" voi ai cung vay
var re_ten := RegEx.create_from_string("(?<!\\p{L})(Khôi|KHÔI)(?!\\p{L})")
var re_cau := RegEx.create_from_string("(?<!\\p{L})([Cc])ậu(?! ta(?!\\p{L}))(?!\\p{L})")

func ten_vao(s: String) -> String:
	if id() == "khoi" or not s.containsn("khôi"):
		return s
	var out := ""
	var tu := 0
	for m in re_ten.search_all(s):
		out += s.substr(tu, m.get_start() - tu) + (ten() if m.get_string() == "Khôi" else ten().to_upper())
		tu = m.get_end()
	return out + s.substr(tu)

func doi(s: String, ai := "") -> String:
	if la_nu() and not ai in GIU:
		for c in RIENG_NU:
			s = s.replace(c[0], c[1])
		s = re_cau.sub(s, "$1ô", true)
	return ten_vao(s)

# ---------- man chon ----------
func chon() -> bool:             # false = quay lai
	if game.auto:
		return true
	man = Man.new()
	man.nv = self
	man.game = game
	man.dang = cho_moi
	game.ui.add_child(man)
	var i: String = await man.xong
	man.queue_free()
	man = null
	if i == "":
		return false
	cho_moi = i
	game.am("xong")
	return true

class Man extends Control:
	signal xong(id: String)
	const VANG := Color("#e0b04a")
	const TOI := Color("#1d1a26")
	const SAN := Vector2(415, 204)       # cho nhan vat to dung
	var nv
	var game
	var dang := "khoi"
	var t := 0.0
	var tu_doi := 9.0                    # tu luc doi nguoi, de chop sang va nay len
	var the := {}
	var nut_nam: Button
	var nut_nu: Button
	var nut_chon: Button

	func _ready() -> void:
		size = Vector2(480, 270)
		z_index = 4
		mouse_filter = MOUSE_FILTER_STOP
		texture_filter = TEXTURE_FILTER_NEAREST
		nut_nam = _nut("Nam", Rect2(196, 6, 74, 24), func() -> void: _ben(false))
		nut_nu = _nut("Nữ", Rect2(276, 6, 74, 24), func() -> void: _ben(true))
		_nut("Quay lại", Rect2(8, 236, 96, 28), func() -> void: xong.emit(""))
		nut_chon = _nut("Chọn", Rect2(180, 236, 170, 28), func() -> void: xong.emit(dang))
		nut_chon.add_theme_font_size_override("font_size", 12)
		for i in 5:
			var b := Button.new()
			b.flat = true
			b.focus_mode = FOCUS_NONE
			for k in ["normal", "hover", "pressed", "focus"]:
				b.add_theme_stylebox_override(k, StyleBoxEmpty.new())
			b.position = o_the(i).position
			b.size = o_the(i).size
			b.name = "The%d" % i
			b.pressed.connect(func() -> void: _doi(nv.ds(nv.DS[dang]["nu"])[i]))
			add_child(b)
		_doi(dang)

	func _nut(chu: String, r: Rect2, cb: Callable) -> Button:
		var b: Button = game._button("", cb)
		b.text = chu
		b.focus_mode = FOCUS_NONE
		b.custom_minimum_size = r.size
		add_child(b)
		b.position = r.position
		b.size = r.size
		return b

	func o_the(i: int) -> Rect2:
		return Rect2(8 + 69 * i, 36, 66, 96)

	func _ben(nu: bool) -> void:
		if nv.DS[dang]["nu"] != nu:
			var i: int = nv.ds(not nu).find(dang)
			_doi(nv.ds(nu)[i])

	func _doi(i: String) -> void:
		if i != dang:
			game.am("nhat")
		dang = i
		tu_doi = 0.0
		t = 0.0
		nut_chon.text = "Chọn " + nv.DS[i]["ten"]
		var nu: bool = nv.DS[i]["nu"]
		nut_nam.modulate = Color.WHITE if not nu else Color(0.6, 0.6, 0.68)
		nut_nu.modulate = Color.WHITE if nu else Color(0.6, 0.6, 0.68)

	func _input(e: InputEvent) -> void:
		if not e is InputEventKey or not e.pressed or game.overlay != null:
			return
		var l: Array = nv.ds(nv.DS[dang]["nu"])
		var i := l.find(dang)
		match e.keycode:
			KEY_LEFT, KEY_A: _doi(l[posmod(i - 1, 5)])
			KEY_RIGHT, KEY_D: _doi(l[posmod(i + 1, 5)])
			KEY_UP, KEY_DOWN, KEY_W, KEY_S, KEY_TAB: _ben(not nv.DS[dang]["nu"])
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_E, KEY_J:
				if not e.echo and t > 0.15:
					xong.emit(dang)
			KEY_ESCAPE:
				if not e.echo:
					xong.emit("")
			_: return
		get_viewport().set_input_as_handled()

	func _process(dt: float) -> void:
		t += dt
		tu_doi += dt
		queue_redraw()

	func _khung(r: Rect2, nen: Color, vien := Color("#a8702c")) -> void:
		draw_rect(r.grow(2), TOI)
		draw_rect(r.grow(1), vien)
		draw_rect(r, TOI)
		draw_rect(r.grow(-1), nen)
		for p in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:      # dinh dong bon goc
			draw_rect(Rect2(p - Vector2(2, 2), Vector2(4, 4)), TOI)
			draw_rect(Rect2(p - Vector2(1, 1), Vector2(2, 2)), Color("#ffe08a"))

	func _chu(p: Vector2, s: String, co: int, c: Color, giua := 0.0) -> void:
		if giua > 0.0:
			p.x += (giua - game.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, co).x) / 2.0
		draw_string_outline(game.font, p.round(), s, HORIZONTAL_ALIGNMENT_LEFT, -1, co, 4, TOI)
		draw_string(game.font, p.round(), s, HORIZONTAL_ALIGNMENT_LEFT, -1, co, c)

	func _draw() -> void:
		var d: Dictionary = nv.DS[dang]
		var col: Color = d["col"]
		draw_rect(Rect2(0, 0, 480, 270), Color("#1a1626"))
		draw_texture_rect(game.art.spr["thegioi"]["tex"], Rect2(-60 - 8.0 * sin(game.clock * 0.1), -20, 600, 310), false, Color(0.15, 0.13, 0.26))
		for i in 9:
			draw_rect(Rect2(0, 30 * i, 480, 30), Color(0.06, 0.04, 0.12, 0.05 * i))
		_chu(Vector2(10, 25), "CHỌN NHÂN VẬT", 17, VANG)
		_san(d, col)
		_the_bai()
		# bang gioi thieu
		_khung(Rect2(9, 139, 340, 90), Color("#2a2233"))
		draw_rect(Rect2(10, 140, 3, 88), col)
		_chu(Vector2(20, 156), d["ten"], 15, col.lightened(0.25))
		var w: float = game.font.get_string_size(d["ten"], HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		_chu(Vector2(27 + w, 156), d["nghe"], 10, Color("#d8c8a4"))
		draw_multiline_string(game.font, Vector2(20, 172), d["gt"], HORIZONTAL_ALIGNMENT_LEFT, 322, 10, 2, Color("#efe3c6"))
		draw_rect(Rect2(20, 193, 320, 1), Color("#5a4a5c"))
		_sao(Vector2(25, 204), 4.5, Color("#ffd86a"))
		_chu(Vector2(34, 208), d["net"], 10, Color("#8fe08f"))
		var m: Dictionary = game.VO.MON[d["vo"]]
		draw_circle(Vector2(25, 219), 4.5, TOI)
		draw_circle(Vector2(25, 219), 3.5, m["col"])
		_chu(Vector2(34, 223), "Hợp môn %s, hệ %s" % [m["ten"], m["he"]], 10, m["col"].lightened(0.2))

	func _the_bai() -> void:
		var l: Array = nv.ds(nv.DS[dang]["nu"])
		for i in 5:
			var x: Dictionary = nv.DS[l[i]]
			var o := o_the(i)
			var on: bool = l[i] == dang
			if on:
				o.position.y -= 2.0
				draw_rect(o.grow(4.0 + sin(game.clock * 4.0)), Color(x["col"], 0.28))
			_khung(o, Color("#2a2233"), Color("#ffe08a") if on else Color("#7a5530"))
			draw_texture(game.art.spr["mat_" + l[i]]["tex"], o.position + Vector2(1, 1), Color.WHITE if on else Color(0.62, 0.6, 0.7))
			draw_rect(Rect2(o.position + Vector2(1, 81), Vector2(64, 14)), Color(x["col"]).darkened(0.62 if on else 0.75))
			draw_rect(Rect2(o.position + Vector2(1, 81), Vector2(64, 1)), Color("#ffe08a") if on else Color("#7a5530"))
			_chu(o.position + Vector2(0, 92), x["ten"], 10, Color.WHITE if on else Color("#b8aac0"), 66.0)
			if on and tu_doi < 0.25:
				draw_rect(o, Color(1, 1, 0.9, 0.55 * (1.0 - tu_doi / 0.25)))

	func _sao(p: Vector2, r: float, c: Color) -> void:
		var v := PackedVector2Array()
		for i in 10:
			v.append(p + Vector2.from_angle(-PI / 2 + PI * i / 5.0) * (r if i % 2 == 0 else r * 0.45))
		draw_colored_polygon(v, c)

	# san ben phai: mat trong dong quay cham, nhan vat di bon huong roi danh
	func _san(d: Dictionary, col: Color) -> void:
		_khung(Rect2(359, 9, 112, 254), Color(col.darkened(0.72), 1.0))
		var g := Vector2(415, 124)
		for i in 14:
			var a: float = TAU * i / 14.0 + game.clock * 0.12
			draw_colored_polygon(PackedVector2Array([g + Vector2.from_angle(a - 0.05) * 14.0, g + Vector2.from_angle(a - 0.1) * 50.0, g + Vector2.from_angle(a + 0.1) * 50.0, g + Vector2.from_angle(a + 0.05) * 14.0]), Color(col, 0.13))
		for r in [52.0, 48.0, 34.0]:
			draw_arc(g, r, 0, TAU, 48, Color(col, 0.3), 1.0)
		for i in 3:                          # luong sang tu tren roi xuong
			draw_colored_polygon(PackedVector2Array([Vector2(415 - 10 - 4 * i, 11), Vector2(415 + 10 + 4 * i, 11), Vector2(415 + 26 + 9 * i, 200), Vector2(415 - 26 - 9 * i, 200)]), Color(1, 0.94, 0.75, 0.045))
		for i in 14:                         # bui sang bay len
			var z := fposmod(game.clock * (0.06 + 0.01 * (i % 5)) + i * 0.37, 1.0)
			draw_circle(Vector2(367 + fposmod(i * 37.0, 96.0) + sin(game.clock * 0.8 + i) * 4.0, 222 - z * 205.0).clamp(Vector2(364, 14), Vector2(466, 230)), 0.8 + (i % 3) * 0.5, Color(col.lightened(0.5), 0.6 * sin(PI * z)))
		draw_set_transform(SAN, 0.0, Vector2(1.0, 0.3))      # be dung
		draw_circle(Vector2.ZERO, 47.0, TOI)
		draw_circle(Vector2(0, -8), 46.0, Color("#8a5a28"))
		draw_circle(Vector2(0, -12), 43.0, Color("#c8943c"))
		for r in [36.0, 26.0, 14.0]:
			draw_arc(Vector2(0, -12), r, 0, TAU, 40, Color("#8a5a28"), 2.0)
		draw_circle(Vector2(0, -6), 27.0, Color(0, 0, 0, 0.35))
		draw_set_transform(Vector2.ZERO)
		var k := fposmod(t, 8.4)             # xoay: truoc, ngang, sau, ngang trai, roi ba nhat danh
		var danh: bool = k >= 6.4
		var row: int = 1 if danh else [0, 1, 2, 1][int(k / 1.6)]
		var trai: bool = not danh and int(k / 1.6) == 3
		var f := int(t * 7.0) % 4
		var nay := 1.0 + 0.12 * sin(PI * clampf(tu_doi / 0.22, 0.0, 1.0))
		var chan := SAN + Vector2(0, 4)
		if danh:
			var u := fposmod(k - 6.4, 0.66) / 0.66
			var lan := int((k - 6.4) / 0.66)
			f = 1 if u < 0.6 else 0
			game.art.draw(self, nv.hinh_cua(dang), chan, f, row, trai, false, 4.0 * nay)
			_vung(d, chan, u, lan)
		else:
			game.art.draw(self, nv.hinh_cua(dang), chan, f, row, trai, false, 4.0 * nay)
		if tu_doi < 0.45:                    # tan sang bay len luc doi nguoi
			var q := tu_doi / 0.45
			for i in 12:
				var a := TAU * i / 12.0
				draw_circle(SAN + Vector2(cos(a) * 46.0 * q, sin(a) * 12.0 * q - 60.0 * q * (0.5 + 0.5 * absf(sin(i * 2.4)))), 2.2 * (1.0 - q) + 0.4, Color(col.lightened(0.4), 1.0 - q))
		if not game.touch_only:
			_chu(Vector2(359, 241), "A D: đổi người", 8, Color("#b8aac0"), 112.0)
			_chu(Vector2(359, 253), "W S: Nam / Nữ · Enter", 8, Color("#b8aac0"), 112.0)
		else:
			_chu(Vector2(359, 248), "Chạm thẻ để xem", 8, Color("#b8aac0"), 112.0)

	# mot nhat danh bang vu khi cua mon hop
	func _vung(d: Dictionary, chan: Vector2, u: float, lan: int) -> void:
		var m: Dictionary = game.VO.MON[d["vo"]]
		var tam: Vector2 = chan + Vector2(6, -44)
		var nguoc: float = -1.0 if lan % 2 == 1 else 1.0
		var a: float = (-1.5 + 3.0 * clampf(u / 0.45, 0.0, 1.0)) * nguoc
		if u < 0.7:
			var mo := 1.0 - maxf(0.0, u - 0.4) / 0.3
			var a0 := -1.5 * nguoc
			if absf(a - a0) > 0.05:
				draw_arc(tam, 44.0, minf(a0, a), maxf(a0, a), 18, Color(m["col"], 0.5 * mo), 9.0)
				draw_arc(tam, 47.0, minf(a0, a), maxf(a0, a), 18, Color(1, 0.96, 0.8, 0.9 * mo), 3.0)
		if m["arm"] == "":
			var q := tam + Vector2.from_angle(a) * 30.0
			draw_circle(q, 7.0, TOI)
			draw_circle(q, 5.5, Color("#e8b98a"))
		else:
			var x: Dictionary = game.art.spr[m["arm"]]
			var dai := {"dao": Vector2(-6, -28), "roi": Vector2(-4, -42)}
			draw_set_transform(tam + Vector2.from_angle(a) * 8.0, a + PI / 2.0, Vector2.ONE * (1.7 if m["arm"] == "dao" else 1.2))
			draw_texture(x["tex"], dai[m["arm"]])
			draw_set_transform(Vector2.ZERO)
