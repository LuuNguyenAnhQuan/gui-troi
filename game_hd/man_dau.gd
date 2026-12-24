extends Control
# Man hinh dau (game.dau): rang dong tren ruong bac thang, nhieu lop troi cham, mat trong xoay, ten game co anh quet, doan mo dau ngan bo qua duoc.
# main goi xep() moi khi bay mot danh sach chon luc chua vao game.

const QUET := """shader_type canvas_item;
uniform float t = 0.0;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float x = UV.x + UV.y * 0.25 - fract(t / 4.6) * 3.2 + 0.4;
	float s = (smoothstep(0.10, 0.0, abs(x)) * 0.75 + smoothstep(0.03, 0.0, abs(x - 0.15)) * 0.5) * step(0.35, c.r);
	c.rgb += vec3(1.0, 0.95, 0.8) * s * c.a;
	COLOR = c;
}"""
static var da_mo := false     # doan mo dau chi chieu mot lan moi lan bat game

var game
var tg := 0.0
var trong: Control            # mat trong, loc min
var ten: TextureRect
var mo: Control               # doan mo dau
var mo_t := -1.0
var vao_t := 0.0              # man dau hien dan
var nut_t := 0.0
var duoi: Label
const LOI := ["Trời vỡ chín mảnh, rơi xuống chín miền truyện cũ.", "Có người đeo gùi lên đường, nhặt lại từng mảnh."]
const MO_DAI := 7.4

func _ready() -> void:
	size = Vector2(480, 270)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	trong = Control.new()
	trong.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	trong.mouse_filter = Control.MOUSE_FILTER_IGNORE
	trong.draw.connect(_ve_trong)
	add_child(trong)
	var canh := Control.new()
	canh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canh.draw.connect(_ve_gan.bind(canh))
	canh.name = "Gan"
	add_child(canh)
	ten = TextureRect.new()
	ten.texture = game.art.spr["gd_ten"]["tex"]
	ten.position = Vector2(109, 6)
	ten.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = QUET
	var m := ShaderMaterial.new()
	m.shader = sh
	ten.material = m
	add_child(ten)
	duoi = game._label("Truyền thuyết Việt Nam", 9, Color("#ffeec0"))
	duoi.add_theme_color_override("font_outline_color", Color(0.16, 0.07, 0.2, 0.9))
	duoi.add_theme_constant_override("outline_size", 4)
	duoi.position = Vector2(140, 85)
	duoi.custom_minimum_size.x = 200
	duoi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(duoi)
	if not da_mo and not game.gdn.nhanh and not game.auto and not Array(OS.get_cmdline_user_args()).any(func(a: String) -> bool: return a.begins_with("--auto=")):
		bat_mo()
	da_mo = true

func bat_mo() -> void:
	mo = Control.new()
	mo.size = Vector2(480, 270)
	mo.z_index = 20
	mo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	mo.mouse_filter = Control.MOUSE_FILTER_STOP
	mo.draw.connect(_ve_mo)
	game.ui.add_child(mo)
	mo_t = 0.0

func _input(e: InputEvent) -> void:            # cham hoac phim bat ky: bo qua doan mo dau
	if mo_t < 0.0:
		return
	if (e is InputEventKey or e is InputEventMouseButton or e is InputEventScreenTouch) and e.is_pressed():
		get_viewport().set_input_as_handled()
		if mo_t > 0.25 and mo_t < MO_DAI - 0.7:
			mo_t = MO_DAI - 0.7

func _process(dt: float) -> void:
	visible = game.room == ""
	if not visible:
		return
	dt = minf(dt, 0.05)
	if mo_t >= 0.0:
		mo_t += dt
		mo.queue_redraw()
		if mo_t > MO_DAI:
			mo_t = -1.0
			mo.queue_free()
	if mo_t < 0.0 or mo_t > MO_DAI - 0.7:
		vao_t += dt
		tg += dt
	var chinh: bool = game.choice_box.get_child_count() == 0 or game.choice_box.position.y > 90.0
	ten.visible = game.overlay == null and chinh
	duoi.visible = ten.visible and chinh
	var k := minf(1.0, vao_t * 1.6)
	ten.position.y = 6.0 - 34.0 * pow(1.0 - k, 3.0) + sin(tg * 1.1) * 1.2
	ten.modulate.a = k
	duoi.modulate.a = clampf(vao_t * 1.6 - 0.8, 0.0, 1.0)
	ten.material.set_shader_parameter("t", tg)
	nut_t += dt
	queue_redraw()
	trong.queue_redraw()
	get_node("Gan").queue_redraw()

# bay cac nut chon: man dau thi nut to o giua, danh sach dai (phong tap) thi rong va kin hon
func xep(o: VBoxContainer, opts: Array) -> void:
	var chinh: bool = opts.has("Chơi mới")
	var rong := 168.0 if chinh else 300.0
	var tren := 101.0 if chinh or opts.size() < 5 else 20.0
	var con := 264.0 - tren
	var cach := 2.0
	var cao := minf(25.0, floorf(con / opts.size()) - cach)
	o.add_theme_constant_override("separation", int(cach))
	o.custom_minimum_size = Vector2(rong, 0)
	o.size = Vector2(rong, 0)
	o.position = Vector2(240.0 - rong / 2.0, tren + maxf(0.0, (con - opts.size() * (cao + cach)) * 0.4))
	nut_t = 0.0
	for i in o.get_child_count():
		var b := o.get_child(i) as Button
		if b == null or b.is_queued_for_deletion():
			continue
		game.gdn.to_nut(b, 12 if chinh and cao > 23.0 else 10)
		if cao < 24.0:                       # nhieu nut (co van luu, co ban thu): bop le tren duoi cho nut cuoi van trong man
			for k in ["normal", "hover", "focus", "pressed", "hover_pressed", "disabled"]:
				var h: StyleBox = b.get_theme_stylebox(k).duplicate()
				h.content_margin_top = 1.0
				h.content_margin_bottom = 1.0
				b.add_theme_stylebox_override(k, h)
		b.custom_minimum_size.y = cao
		if not game.gdn.nhanh:
			b.modulate.a = 0.0
			var t := b.create_tween()
			t.tween_interval(0.04 * i + (0.35 if vao_t < 0.4 else 0.0))
			t.tween_property(b, "modulate:a", 1.0, 0.18)

func _lop(n: String, y: float, troi: float, mau := Color.WHITE) -> void:       # lop canh trai dai vo tan
	var t: Texture2D = game.art.spr[n]["tex"]
	var w := float(t.get_width())
	var x := -fposmod(troi, w)
	while x < 480.0:
		draw_texture(t, Vector2(x, y).round(), mau)
		x += w

func h(i: float, s := 0.0) -> float:
	return fposmod(sin(i * 12.9898 + s * 78.233) * 43758.5453, 1.0)

func _draw() -> void:
	var sp: Dictionary = game.art.spr
	draw_texture(sp["gd_troi"]["tex"], Vector2.ZERO)
	for i in range(1, 42):                                    # sao sap tan
		var p := Vector2(h(i) * 480.0, h(i, 1.0) * h(i, 1.0) * 92.0)
		var a := (0.35 + 0.65 * absf(sin(tg * (0.6 + h(i, 2.0)) + i))) * (1.0 - p.y / 100.0)
		draw_rect(Rect2(p.round(), Vector2(1, 1) * (2.0 if i % 9 == 0 else 1.0)), Color(1, 0.96, 0.85, a))
	for i in 2:                                     # manh troi roi
		var t := fposmod(tg / 6.0 + i * 0.47, 1.0)
		if t < 0.22:
			var k := t / 0.22
			var s := floorf(tg / 6.0 + i * 0.47)
			var q := Vector2(60.0 + 260.0 * h(s, i), 4.0) + Vector2(120, 64) * k
			for j in 7:
				draw_rect(Rect2((q - Vector2(5, 2.7) * j).round(), Vector2(2, 1)), Color(0.75, 1, 0.92, sin(PI * k) * (1.0 - j / 7.0)))
			draw_circle(q, 2.0, Color(0.9, 1, 0.97, sin(PI * k)))
	var mt := Vector2(318, 150.0 - 7.0 * minf(1.0, tg / 9.0))        # mat troi va tia nang xoay cham
	for i in 12:
		var g := TAU * i / 12.0 + tg * 0.035
		var v := Vector2.from_angle(g)
		var o := v.orthogonal() * (15.0 + 6.0 * sin(tg * 0.7 + i * 2.1))
		draw_polygon(PackedVector2Array([mt, mt + v * 330.0 + o, mt + v * 330.0 - o]), PackedColorArray([Color(1, 0.92, 0.65, 0.2), Color(1, 0.8, 0.5, 0.0), Color(1, 0.8, 0.5, 0.0)]))
	for i in 4:
		draw_circle(mt, 58.0 - 11.0 * i + sin(tg * 1.3) * 1.5, Color(1, 0.9, 0.6, 0.10))
	draw_circle(mt, 24.0, Color("#fff4cc"))
	draw_circle(mt, 21.0, Color("#fffdf0"))
	for i in 3:                                     # may xa
		var x := fposmod(h(i, 7.0) * 700.0 + tg * (2.2 + i * 0.9), 700.0) - 200.0
		draw_texture(sp["gd_may%d" % i]["tex"], Vector2(x, 44.0 + 24.0 * h(i, 3.0) + i * 9.0).round(), Color(1, 1, 1, 0.62))
	_lop("gd_nui1", 78, tg * 1.1, Color(1, 1, 1, 0.92))
	_suong(150.0, 40.0, Color(1.0, 0.86, 0.66), 0.5)
	for f in 2:                                     # hai dan chim lac
		var t := fposmod(tg / (23.0 + 7.0 * f) + f * 0.55 + 0.12, 1.0)
		for i in 4 - f:
			var p := Vector2(-70.0 + 620.0 * t - i * 26.0 - absf(i - 1.0) * 6.0, 54.0 + f * 26.0 + (i % 2) * 13.0 + 7.0 * sin(tg * 0.8 + i + f * 2.0) - 20.0 * t)
			var c: Dictionary = sp["gd_lac"]
			var kk := 0.8 - 0.25 * f
			draw_texture_rect_region(c["tex"], Rect2(p.round(), Vector2(44, 30) * kk), Rect2(44 * (int(tg * 6.0 + i * 1.7) % 4), 0, 44, 30), Color(1, 1, 1, 0.95 - 0.3 * f))
	_lop("gd_nui2", 88, tg * 2.3 + 90.0)
	_suong(186.0, 44.0, Color(0.98, 0.74, 0.62), 0.62)
	var x2 := fposmod(300.0 + tg * 5.0, 760.0) - 220.0
	draw_texture(sp["gd_may2"]["tex"], Vector2(x2, 134).round(), Color(1, 0.94, 0.9, 0.72))
	draw_texture(sp["gd_may0"]["tex"], Vector2(fposmod(x2 + 610.0, 760.0) - 220.0, 146).round(), Color(1, 0.94, 0.9, 0.6))
	_lop("gd_ruong", 170, 80.0 + 10.0 * sin(tg * 0.05))
	for i in 20:                                    # nuoc ruong lap lanh
		var a := sin(tg * 1.6 + i * 2.4)
		if a > 0.2:
			draw_rect(Rect2(Vector2(150.0 + h(i, 4.0) * 230.0, 204.0 + h(i, 5.0) * 34.0).round(), Vector2(2 + i % 3, 1)), Color(1, 0.97, 0.8, a * 0.8))
	for i in 2:                                     # khoi bep nha san
		for j in 5:
			var t := fposmod(tg * 0.16 + j / 5.0 + i * 0.13, 1.0)
			var g: Vector2 = [Vector2(48, 164), Vector2(425, 172)][i] + Vector2(-10.0 * sin(tg * 0.05), 0)
			draw_circle(g + Vector2(13.0 * t * t + 2.0 * sin(t * 9.0 + j), -30.0 * t), 1.4 + 4.0 * t, Color(1, 0.93, 0.9, 0.42 * (1.0 - t)))

func _suong(y: float, cao: float, col: Color, al: float) -> void:              # dai suong
	draw_polygon(PackedVector2Array([Vector2(0, y - cao * 0.5), Vector2(480, y - cao * 0.5), Vector2(480, y + cao * 0.5), Vector2(0, y + cao * 0.5)]), PackedColorArray([Color(col, 0), Color(col, 0), Color(col, al), Color(col, al)]))

func _ve_trong() -> void:
	var k := minf(1.0, vao_t)
	trong.draw_set_transform(Vector2(240, 118), tg * 0.045, Vector2(1, 1) * (0.92 + 0.08 * k))
	trong.draw_texture_rect(game.art.spr["gd_trong"]["tex"], Rect2(-170, -170, 340, 340), false, Color(1, 0.86, 0.55, 0.13 * k))
	trong.draw_set_transform(Vector2.ZERO)

# tien canh: tre, co, Khoi va ban, dom dom
func _ve_gan(c: Control) -> void:
	var sp: Dictionary = game.art.spr
	c.draw_texture(sp["gd_truoc"]["tex"], Vector2(0, 174))
	var lac := sin(tg * 0.9) * 0.018
	c.draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(-lac, 1), Vector2(-6, 270)))
	c.draw_texture(sp["gd_tre"]["tex"], Vector2(0, -200))
	c.draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(-lac * 0.8, 1), Vector2(486, 270)))
	c.draw_texture(sp["gd_tre2"]["tex"], Vector2(-96, -200))
	c.draw_set_transform_matrix(Transform2D.IDENTITY)
	if game.overlay == null:
		_nguoi(c, game.nv.hinh(), Vector2(92, 256), 3.0, 1, false, 0.0)
		_nguoi(c, "coc", Vector2(352, 253), 2.0, 0, true, 0.8)
		_nguoi(c, "cop", Vector2(400, 258), 2.5, 0, true, 2.1)
	for i in 26:                                    # dom dom, hat sang bay len
		var t := fposmod(h(i) + tg * (0.03 + 0.04 * h(i, 1.0)), 1.0)
		var p := Vector2(480.0 * h(i, 2.0) + sin(tg * 0.7 + i) * 16.0, 276.0 - (90.0 if i % 3 else 230.0) * t)
		var a := sin(PI * t) * (0.45 + 0.55 * sin(tg * 2.2 + i * 1.9))
		if a > 0.05:
			c.draw_circle(p, 3.2, Color(1, 0.85, 0.4, 0.16 * a))
			c.draw_rect(Rect2(p.round(), Vector2(1.5, 1.5)), Color(1, 0.96, 0.7, a))

# nguoi dung tho: phan tren nhich xuong len, bong duoi chan
func _nguoi(c: Control, n: String, p: Vector2, k: float, hang: int, lat: bool, lech: float) -> void:
	var s: Dictionary = game.art.spr[n]
	var w: float = s["w"]
	var cao: float = s["h"]
	var hg := mini(hang, int(s["rows"]) - 1)
	c.draw_set_transform(p + Vector2(0, -2), 0.0, Vector2(1, 0.3))
	c.draw_circle(Vector2.ZERO, w * k * 0.46, Color(0.05, 0.03, 0.12, 0.5))
	c.draw_set_transform(Vector2.ZERO)
	var t: Texture2D = s["flip"] if lat else s["tex"]
	var cot := float(int(s["n"]) - 1) * w if lat else 0.0
	var tho := 0.5 + 0.5 * sin(tg * 2.1 + lech)
	var chia := floorf(cao * 0.62)
	c.draw_texture_rect_region(t, Rect2(p.x - w * k / 2.0, p.y - (cao - chia) * k, w * k, (cao - chia) * k), Rect2(cot, hg * cao + chia, w, cao - chia))
	c.draw_texture_rect_region(t, Rect2(p.x - w * k / 2.0, p.y - cao * k + tho * k * 0.5, w * k, chia * k), Rect2(cot, hg * cao, w, chia))

func _ve_mo() -> void:
	var al := clampf((MO_DAI - mo_t) / 0.7, 0.0, 1.0)
	mo.draw_rect(Rect2(0, 0, 480, 270), Color(0.05, 0.035, 0.09, al))
	var k := clampf(mo_t / 1.6, 0.0, 1.0)
	mo.draw_set_transform(Vector2(240, 124), 0.5 - 0.5 * k + mo_t * 0.06, Vector2.ONE * (1.25 - 0.25 * sin(k * PI / 2.0) + (1.0 - al) * 0.7))
	mo.draw_texture_rect(game.art.spr["gd_trong"]["tex"], Rect2(-118, -118, 236, 236), false, Color(1, 0.82, 0.48, 0.5 * k * al))
	mo.draw_set_transform(Vector2.ZERO)
	mo.draw_circle(Vector2(240, 124), 60.0, Color(1, 0.7, 0.3, 0.05 * k * al))
	for i in LOI.size():
		var t := mo_t - 0.7 - i * 2.7
		var a := clampf(t * 1.6, 0.0, 1.0) * clampf((2.75 - t) * 2.2, 0.0, 1.0) * al
		if a > 0.0:
			var w: float = game.font.get_string_size(LOI[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
			mo.draw_string_outline(game.font, Vector2(240.0 - w / 2.0, 129), LOI[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 8, Color(0.05, 0.035, 0.09, a))
			mo.draw_string(game.font, Vector2(240.0 - w / 2.0, 129), LOI[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1, 0.93, 0.74, a))
	var s := "Chạm để bỏ qua" if game.touch_only else "Bấm phím bất kỳ để bỏ qua"
	mo.draw_string(game.font, Vector2(474.0 - game.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x, 263), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1, 1, 1, 0.45 * k * al))
