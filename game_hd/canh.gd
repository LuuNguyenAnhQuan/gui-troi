extends Node2D
# Canh vat biet dong (game.canh): nuoc chay, co lay, cay rung, khoi bep, chim bay, bong may, nguoi dung tho.
# Chi de nhin; chi ve thu nam trong khung nhin; khong goi randf() toan cuc.

const NUOC := """shader_type canvas_item;
uniform float t = 0.0;
uniform vec2 kt = vec2(100.0);
void fragment() {
	float d = texture(TEXTURE, UV).r * 15.94;
	if (d < 0.5) { COLOR = vec4(0.0); }
	else {
		vec2 p = floor(UV * kt);
		float a = sin(p.x * 0.17 + t * 0.9 + 1.7 * sin(p.y * 0.23 + t * 0.6)) + sin(p.y * 0.52 - t * 1.25 + 1.3 * sin(p.x * 0.11 - t * 0.4));
		float b = sin(p.x * 0.41 - t * 1.7 + p.y * 0.9) * sin(p.y * 0.33 + t * 0.8 + p.x * 0.07);
		vec4 c = vec4(0.80, 0.95, 1.0, 0.0);
		c.a = step(1.68, a) * 0.42 + step(0.93, b) * step(0.6, a) * 0.5;
		c = mix(c, vec4(0.10, 0.22, 0.42, 0.20), step(a, -1.45));
		float bo = 2.1 + 1.3 * sin(t * 1.4 + p.x * 0.07 + p.y * 0.05);
		float bot = step(abs(d - bo), 0.55) * step(-0.35, sin(p.x * 0.6 + p.y * 0.45 + t * 0.5));
		COLOR = mix(c, vec4(0.94, 0.99, 1.0, 0.5), bot);
	}
}"""
const CAY := {"tre1": 1.5, "tre2": 1.5, "tre3": 1.5, "cay1": 1.0, "cay2": 1.0, "lieuho": 1.7, "lieudem": 1.7, "cdao": 1.2, "momoi": 0.8, "co": 2.2, "bui": 1.0, "bui2": 1.0, "senho": 1.6, "dua": 1.3, "caychu": 0.35, "cayda": 0.3, "tcau": 1.1, "bialang": 0.0, "daotien": 0.7}
const BEP := {"nha1": Vector2(10, -4), "nha2": Vector2(-8, -4), "nhasan": Vector2(12, -2), "quan": Vector2(10, -2), "quannuoc": Vector2(8, -2), "nharong": Vector2(0, 14), "nhanui": Vector2(10, -4), "loren": Vector2(8, 0), "nharen": Vector2(8, 0), "bh_ren": Vector2(43, -6), "bh_bep": Vector2(41, -6)}
const TRONG := ["hang", "sapden", "chuadem", "truongthi", "troi", "congmay", "dongnang", "benngan", "trangvuong", "benden", "dinhvo", "baohoang"]      # trong hang, tren may, trong nha: khong chim, khong bong may

var game
var nuoc: Sprite2D
var tren: Node2D
var may: Node2D
var tg := 0.0
var vung := ""
var co: Array = []
var cot := 0.0
var ms := 0.0                 # thoi gian ve trung binh, cho bai thu
var gio_ := 1.0
var ts := {}

func dung() -> void:           # main goi sau khi co arena, troi
	game.add_child(self)
	game.move_child(self, 0)
	nuoc = Sprite2D.new()
	nuoc.centered = false
	var sh := Shader.new()
	sh.code = NUOC
	var m := ShaderMaterial.new()
	m.shader = sh
	nuoc.material = m
	add_child(nuoc)
	may = Node2D.new()
	may.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	may.draw.connect(_ve_may)
	tren = Node2D.new()
	tren.draw.connect(_ve_tren)
	game.add_child(tren)
	game.add_child(may)
	game.move_child(tren, game.arena.get_index() + 1)
	game.move_child(may, tren.get_index() + 1)

func _doi(r: String) -> void:
	vung = r
	var m: Dictionary = game.maps[r]
	co = m.get("gdco", [])
	nuoc.visible = m.has("nuoc")
	if nuoc.visible:
		if not ts.has(r):
			ts[r] = ImageTexture.create_from_image(game.art.image("nuoc_" + str(m.get("ten_nuoc", r))))
		nuoc.texture = ts[r]
		nuoc.material.set_shader_parameter("kt", Vector2(m["w"], m["h"]))

func _process(dt: float) -> void:
	var hien: bool = game.room != ""
	visible = hien
	tren.visible = hien
	may.visible = hien and not game.hinh_nhe
	if not hien:
		return
	if game.overlay == null:
		tg += dt
	if game.room != vung:
		_doi(game.room)
	nuoc.visible = not game.hinh_nhe and game.maps[game.room].has("nuoc")      # tat nuoc chay thi van con nuoc ve san tren nen
	gio_ = lerpf(gio_, 2.6 if game.troi.on and game.troi.id() in ["gio", "dong"] else 1.0, minf(1.0, dt))
	if nuoc.visible:
		nuoc.material.set_shader_parameter("t", fmod(tg, 6283.0))
	queue_redraw()
	tren.queue_redraw()
	may.queue_redraw()

func ngoai_troi() -> bool:
	return not game.room in TRONG and not game.training

func sang() -> float:          # 1 giua ngay, 0 ban dem
	return 1.0 - game.troi.night() if game.troi.on else 1.0

func _draw() -> void:
	if game.room == "":
		return
	var t0 := Time.get_ticks_usec()
	var v := Rect2(game.cam - Vector2(12, 4), Vector2(504, 290))
	var t: Texture2D = game.art.spr["gd_co"]["tex"]
	var hp: Vector2 = game.arena.hero["pos"] + Vector2(0, 9)
	for q in co:
		if q[0] < v.position.x or q[0] > v.end.x or q[1] < v.position.y or q[1] > v.end.y:
			continue
		var k := int(tg * 2.4 * gio_ + q[0] * 0.045 + q[1] * 0.02)
		if absf(q[0] - hp.x) < 12.0 and absf(q[1] - hp.y) < 9.0:
			k = int(tg * 11.0) + int(q[0])
		var c = q[2]
		if c is String:
			c = Color(c)
			q[2] = c
		draw_texture_rect_region(t, Rect2(q[0] - 6, q[1] - 10, 13, 11), Rect2(13 * (k % 4), 0, 13, 11), c)
	ms = lerpf(ms, (Time.get_ticks_usec() - t0) / 1000.0, 0.05)

func _ve_tren() -> void:
	if game.room == "" or game.hinh_nhe:
		return
	var t0 := Time.get_ticks_usec()
	var v := Rect2(game.cam - Vector2(60, 40), Vector2(600, 400))
	var k: Dictionary = game.art.spr["gd_khoibep"]
	var dem := 0
	for q in game.maps[game.room]["props"]:
		if BEP.has(q[0]) and dem < 5 and v.has_point(Vector2(q[1], q[2])):
			dem += 1
			var s: Dictionary = game.art.spr[q[0]]
			var g: Vector2 = Vector2(q[1], q[2] - s["h"]) + BEP[q[0]] + Vector2(0, 8)
			for j in 5:
				var u := fposmod(tg * 0.17 + j / 5.0 + q[1] * 0.013, 1.0)
				var r: float = 9.0 + 9.0 * u
				var p: Vector2 = g + Vector2(16.0 * u * u * gio_ + 3.0 * sin(u * 8.0 + q[1]), -40.0 * u)
				tren.draw_texture_rect_region(k["tex"], Rect2((p - Vector2(r, r) / 2.0).round(), Vector2(r, r)), Rect2(16 * mini(3, int(u * 4.0)), 0, 16, 16), Color(1, 1, 1, 0.55 * (1.0 - u) * minf(1.0, u * 6.0)))
	# dan co trang bay ngang, bong chay duoi dat
	if ngoai_troi() and sang() > 0.5 and not (game.troi.on and game.troi.id() in ["mua", "dong", "suong"]):
		var ky := 24.0
		var i0 := floorf(tg / ky)
		var u := (tg / ky - i0) * ky
		if u < 11.0:
			var tr: bool = game.lop.h(i0, 3.0) > 0.5
			var c: Dictionary = game.art.spr["gd_cotrang"]
			for i in 3 + int(3.0 * game.lop.h(i0, 1.0)):
				var hang := ceilf(i / 2.0) * (1.0 if i % 2 else -1.0)
				var x := -40.0 + u * 58.0 - absf(hang) * 16.0 + 6.0 * sin(tg * 0.7 + i)
				var y: float = 40.0 + 130.0 * game.lop.h(i0, 2.0) + hang * 13.0 - u * 3.0
				if not tr:
					x = 480.0 - x
				var p: Vector2 = game.cam.round() + Vector2(x, y).round()
				var f := int(tg * 7.0 + i * 1.3) % 4
				tren.draw_texture_rect_region(c["tex"], Rect2(p + Vector2(8, 62), Vector2(22, 10)), Rect2(22 * f, 0, 22, 16), Color(0, 0, 0.1, 0.22))
				if tr:
					tren.draw_texture_rect_region(c["tex"], Rect2(p, Vector2(22, 16)), Rect2(22 * f, 0, 22, 16))
				else:
					tren.draw_texture_rect_region(c["flip"], Rect2(p, Vector2(22, 16)), Rect2(22 * (3 - f), 0, 22, 16))
	ms = lerpf(ms, ms + (Time.get_ticks_usec() - t0) / 1000.0, 0.05)

func _ve_may() -> void:
	if game.room == "" or not ngoai_troi():
		return
	var al := 0.15 * clampf(sang() * 1.4 - 0.4, 0.0, 1.0)
	if game.troi.on and game.troi.id() in ["mua", "dong", "suong", "ret"]:
		al *= 0.25
	if al < 0.01:
		return
	var t: Texture2D = game.art.spr["gd_bongmay"]["tex"]
	for i in 3:                                     # bong may troi theo mat dat, vong lai trong o 900 x 620
		var g: Vector2 = Vector2(tg * (9.0 + 3.0 * i) * gio_ + i * 310.0, i * 223.0 + tg * 2.0) - game.cam
		var p := Vector2(fposmod(g.x, 960.0) - 400.0, fposmod(g.y, 640.0) - 230.0)
		if p.x < 480.0 and p.y < 270.0:
			may.draw_texture_rect(t, Rect2(game.cam + p, Vector2(380, 215)), false, Color(1, 1, 1, al))

# cay dung giua gio: nghieng theo song gio, goc dung yen. true neu da ve
func cay(c: CanvasItem, n: String, p: Vector2, mau: Color) -> bool:
	var k: float = CAY.get(n, 0.0)
	if k <= 0.0:
		return false
	var g := (sin(tg * 1.15 - p.x * 0.012 - p.y * 0.007) + 0.4 * sin(tg * 2.7 + p.x * 0.05)) * 0.017 * k * gio_
	c.draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(-g, 1), p))
	game.art.draw(c, n, Vector2.ZERO, 0, 0, false, false, 1.0, mau)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)
	return true

# nguoi dung yen ma tho: vai va dau nhich mot diem anh
func tho(c: CanvasItem, n: String, p: Vector2, hang: int, lat: bool) -> void:
	var s: Dictionary = game.art.spr[n]
	var w: float = s["w"]
	var h: float = s["h"]
	var cot := float(int(s["n"]) - 1) * w if lat else 0.0
	var t: Texture2D = s["flip"] if lat else s["tex"]
	var g := (p - Vector2(w / 2.0, h)).round()
	var chia := roundf(h * 0.62)
	var y := 1.0 if sin(tg * 2.3 + p.x * 0.37) > 0.15 else 0.0
	c.draw_texture_rect_region(t, Rect2(g + Vector2(0, chia), Vector2(w, h - chia)), Rect2(cot, hang * h + chia, w, h - chia))
	c.draw_texture_rect_region(t, Rect2(g + Vector2(0, y), Vector2(w, chia)), Rect2(cot, hang * h, w, chia))
