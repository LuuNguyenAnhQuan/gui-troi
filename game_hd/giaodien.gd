extends Node
# Bo da giao dien (game.gdn): khung ve tay 9 manh, nut co phan hoi, khung thoai co chan dung va chu chay, man chuyen canh hinh mat trong.
# Dung: gdn.khung("gd_go") cho bang, gdn.khung("gd_nut_do") cho nut; gdn.nut(b, "go") doi mau mot nut; gdn.to_nut(b) nut to man dau.

const TOC := 62.0             # chu chay: chu / giay
const CHE := """shader_type canvas_item;
uniform float k = 0.0;
uniform vec2 tam = vec2(240.0, 135.0);
void fragment() {
	vec2 p = floor(UV * vec2(480.0, 270.0)) - tam;
	float g = atan(p.y, p.x) + k * 0.9;
	float r = length(p) / 300.0;
	float mo = (1.0 - k) * 1.18;
	float d = r - mo * (1.0 + 0.10 * abs(cos(g * 7.0)) - 0.05);
	vec3 nen = vec3(0.090, 0.075, 0.130);
	float vong = step(0.0, sin((r - mo) * 95.0)) * step(d, 0.36) * step(0.05, d) * 0.06;
	vec3 c = nen + vec3(0.88, 0.62, 0.25) * vong;
	c = mix(c, vec3(0.95, 0.74, 0.34), step(d, 0.018));
	COLOR = vec4(c, k <= 0.001 ? 0.0 : (k >= 0.999 ? 1.0 : step(0.0, d)));
}"""
var game
var che: ColorRect
var ve: Control               # ve chan dung, bien ten, dau cho
var chay := 0.0
var dai := 0
var mat := ""
var mat_ten := "\u0001"
var kho := {}
var hinh_ten := {}
var len_t := 0.0
var nhanh := false            # bai thu, robot: chu hien het ngay, bang mo tuc thi

func khung(n: String, le := 0.0, noi := 5.0, no := 0.0) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = game.art.spr[n]["tex"]
	if le <= 0.0:
		le = {"gd_go": 15.0, "gd_toi": 15.0, "gd_giay": 6.0, "gd_den": 6.0, "gd_mat": 8.0}.get(n, 21.0 if n.begins_with("gd_to") else 7.0)
	s.set_texture_margin_all(le)
	if n.begins_with("gd_to_") or n == "gd_to":
		s.texture_margin_top = 8
		s.texture_margin_bottom = 8
	s.set_content_margin_all(noi)
	s.set_expand_margin_all(no)
	return s

func nut(b: Button, mau := "xanh") -> Button:
	b.add_theme_stylebox_override("normal", khung("gd_nut_" + mau))
	b.add_theme_stylebox_override("hover", khung("gd_nut_sang"))
	b.add_theme_stylebox_override("focus", khung("gd_nut_sang"))
	b.add_theme_stylebox_override("pressed", khung("gd_nut_bam"))
	b.add_theme_stylebox_override("hover_pressed", khung("gd_nut_bam"))
	b.add_theme_stylebox_override("disabled", khung("gd_nut_tat"))
	b.add_theme_color_override("font_color", Color("#f4ead0"))
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_focus_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", Color("#ffe9a8"))
	b.add_theme_color_override("font_disabled_color", Color("#a8a0b0"))
	b.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.14, 0.75))
	b.add_theme_constant_override("outline_size", 3)
	if not b.has_meta("gd"):
		b.set_meta("gd", true)
		b.mouse_entered.connect(func() -> void: _nay(b, 1.03))
		b.mouse_exited.connect(func() -> void: _nay(b, 1.0))
		b.button_down.connect(func() -> void: _nay(b, 0.95))
		b.button_up.connect(func() -> void: _nay(b, 1.0))
		b.pressed.connect(func() -> void: game.nhac.keu())
	return b

func _nay(b: Button, k: float) -> void:
	if nhanh or b.disabled:
		return
	b.pivot_offset = b.size / 2.0
	b.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(b, "scale", Vector2(k, k), 0.12)

func to_nut(b: Button, co := 11) -> void:
	b.add_theme_stylebox_override("normal", khung("gd_to", 0.0, 4.0))
	for t in ["hover", "focus"]:
		b.add_theme_stylebox_override(t, khung("gd_to_sang", 0.0, 4.0))
	b.add_theme_stylebox_override("pressed", khung("gd_to_bam", 0.0, 4.0))
	b.add_theme_font_size_override("font_size", co)

func dau(v: Control, ten: String, phim: String, giua: Array = []) -> void:      # dau bang: ten ben trai, nut dong do ben phai
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	v.add_child(h)
	h.add_child(game._label(ten, 12, Color("#ffd86a")))
	for x in giua:
		h.add_child(x)
	var trong := Control.new()
	trong.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(trong)
	var b: Button = nut(game._button("Đóng" + (" (%s)" % phim if phim != "" else ""), func() -> void: game._close_overlay()), "do")
	b.custom_minimum_size.x = 64
	h.add_child(b)

func ds(l: ItemList) -> void:                                    # danh sach dai: nen toi, dong chon mau go
	l.add_theme_stylebox_override("panel", game._style(Color("#1c1420")))
	l.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for k in ["selected", "selected_focus", "hovered_selected", "hovered_selected_focus"]:
		var s := StyleBoxFlat.new()
		s.bg_color = Color("#8a5426")
		l.add_theme_stylebox_override(k, s)
	l.add_theme_color_override("font_color", Color("#d8ccb4"))
	l.add_theme_color_override("font_selected_color", Color("#fff2c8"))
	l.add_theme_color_override("guide_color", Color(1, 0.85, 0.6, 0.1))

func mo_bang(p: Control) -> void:
	if nhanh:
		return
	keu_bang(1.25)
	p.pivot_offset = p.custom_minimum_size / 2.0
	p.scale = Vector2(0.93, 0.93)
	p.modulate.a = 0.0
	var t := p.create_tween().set_parallel()
	t.tween_property(p, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(p, "modulate:a", 1.0, 0.09)

func keu_bang(cao: float) -> void:
	game.nhac.keu(cao)

# bang dong: mo dan roi moi bo; trong luc do khong bam duoc nua
func dong_bang(p: Control) -> void:
	for b in p.find_children("*", "BaseButton", true, false):      # ke ca khi bo ngay: phim thu hai trong cung khung hinh khong con nut de bam
		b.disabled = true
		b.focus_mode = Control.FOCUS_NONE
	if nhanh:
		p.queue_free()
		return
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.set_process(false)
	p.pivot_offset = p.size / 2.0
	var t := p.create_tween().set_parallel()
	t.tween_property(p, "scale", Vector2(0.96, 0.96), 0.08)
	t.tween_property(p, "modulate:a", 0.0, 0.08)
	t.chain().tween_callback(p.queue_free)

func dung() -> void:           # main goi cuoi _build_ui
	nhanh = game.auto and not game.part.begins_with("gd") or not Array(OS.get_cmdline_user_args()).filter(func(a: String) -> bool: return a.begins_with("--choi=")).is_empty()
	var sh := Shader.new()
	sh.code = CHE
	var m := ShaderMaterial.new()
	m.shader = sh
	che = ColorRect.new()
	che.size = Vector2(480, 270)
	che.material = m
	che.mouse_filter = Control.MOUSE_FILTER_IGNORE
	che.visible = false
	game.ui.add_child(che)
	game.ui.move_child(che, game.fade.get_index() + 1)
	game.fade.self_modulate.a = 0.0
	ve = Control.new()
	ve.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ve.draw.connect(_ve_thoai)
	game.dlg.add_child(ve)
	game.dlg.move_child(ve, 0)
	game.dlg_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING

# ---------- khung thoai ----------
# hinh cua nguoi dang noi, "" la loi ke
func chan_dung(ten: String) -> String:
	if ten == "":
		return ""
	if ten == "KHÔI" or ten == game.nv.ten().to_upper():
		return game.nv.hinh()
	if hinh_ten.is_empty():
		for k in game.arena.FOES:
			var h: String = game.arena.FOES[k].get("hinh", k)
			if game.art.spr.has(h):
				hinh_ten[String(game.arena.FOES[k]["name"]).to_upper()] = h
		for k in game.arena.FRIENDS:
			hinh_ten[String(game.arena.FRIENDS[k]["name"]).to_upper()] = k
		for k in game.LOOK:
			if game.LOOK[k][1] != "":
				hinh_ten[String(game.LOOK[k][0]).to_upper()] = game.LOOK[k][1]
		hinh_ten.merge({"BÀ OM": "om", "BÀ HÀNG NƯỚC": "bahang", "PHÁP HẢI": "phaphai", "HỌA BÌ": "hoabi", "LÃO DỞ": "laodo", "THẠCH SANH": "sanh", "MẸ CÔ GÁI": "me", "MẸ TRẦM HƯƠNG": "me", "“BÀ LẢ”": "ba", "GIÓNG": "me"}, true)
	for t in game.things:
		if String(t["name"]).to_upper() == ten and t["look"] != "" and game.art.spr.has(t["look"]):
			return t["look"]
	var h: String = hinh_ten.get(ten, "")
	if h == "":
		h = game.TEN_KHAC.get(ten, "")
		if game.LOOK.has(h):
			h = game.LOOK[h][1]
	return h if game.art.spr.has(h) else ""

func bat_dau() -> void:        # say() goi: cau moi
	chay = 0.0
	dai = game.dlg_text.text.length()
	len_t = 0.0
	game.dlg_text.visible_characters = -1 if nhanh else 0
	_xep()

func het_chu() -> bool:
	return game.dlg_text.visible_characters < 0

func hien_het() -> void:
	game.dlg_text.visible_characters = -1

func _xep() -> void:
	mat_ten = game.dlg_name.text
	mat = chan_dung(mat_ten)
	var trai := 80.0 if mat != "" else 14.0
	var s := khung("gd_toi", 0.0, 8.0)
	s.content_margin_left = trai
	s.content_margin_right = 22.0
	s.content_margin_top = 9.0 if mat_ten != "" else 10.0
	s.content_margin_bottom = 9.0
	game.dlg.add_theme_stylebox_override("panel", s)
	game.dlg_name.visible = mat_ten != ""
	game.dlg_text.custom_minimum_size = Vector2(440.0 - trai - 22.0, 34)

func _process(dt: float) -> void:
	var k: float = game.fade.modulate.a
	che.visible = k > 0.001
	if che.visible:
		var c := Vector2(240, 135)
		if game.room != "":
			c = (Vector2(game.arena.hero["pos"]) - game.cam).clamp(Vector2(60, 50), Vector2(420, 220))
		che.material.set_shader_parameter("k", k)
		che.material.set_shader_parameter("tam", c)
	if game.dlg.visible:
		if game.dlg_name.text != mat_ten:
			_xep()
		len_t += dt
		if not het_chu():
			chay += TOC * dt
			if chay >= dai:
				hien_het()
			else:
				game.dlg_text.visible_characters = int(chay)
		game.dlg.size = Vector2(440, 0)
		game.dlg.position = Vector2(20, minf(194.0, 264.0 - game.dlg.size.y) + (0.0 if nhanh else 10.0 * pow(1.0 - minf(1.0, len_t * 7.0), 2.0) * float(chay < 12.0)))
		ve.queue_redraw()

func _ve_thoai() -> void:
	var o: Vector2 = -ve.position
	var sz: Vector2 = game.dlg.size
	if mat_ten != "":
		var w: float = game.font.get_string_size(mat_ten, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		ve.draw_style_box(khung_san("gd_nut_do"), Rect2(o + game.dlg_name.global_position - game.dlg.global_position + Vector2(-8, -2), Vector2(w + 16.0, 18)))
	if mat != "":
		var r := Rect2(o + Vector2(10, sz.y - 72.0), Vector2(64, 64))
		ve.draw_style_box(khung_san("gd_mat"), r)
		if mat == game.nv.hinh():         # nhan vat chinh co chan dung rieng 64x80
			var o2 := roundf(maxf(0.0, sin(game.clock * (9.0 if not het_chu() else 2.2))) * (0.8 if not het_chu() else 0.5))
			ve.draw_texture_rect_region(game.art.spr[game.nv.mat()]["tex"], Rect2(r.position + Vector2(5, 5 + o2), Vector2(54, 54 - o2)), Rect2(5, 6, 54, 54 - o2))
			_dau_cho(o + sz)
			return
		var s: Dictionary = game.art.spr[mat]
		var cao: float = minf(s["h"], 21.0 if s["rows"] > 1 else s["h"])
		var kk: float = clampf(floorf(minf(54.0 / cao, 54.0 / s["w"]) * 2.0) / 2.0, 0.5, 3.0) if s["rows"] == 1 else 2.5
		var z := Vector2(minf(54.0 / kk, s["w"]), minf(54.0 / kk, cao))
		var noi: float = sin(game.clock * (9.0 if not het_chu() else 2.2)) * (0.8 if not het_chu() else 0.5)
		var d := Rect2(r.position + Vector2(32.0 - z.x * kk / 2.0, 59.0 - z.y * kk + 0.0), z * kk)
		d.position.y += maxf(0.0, noi)
		d.size.y -= maxf(0.0, noi)
		ve.draw_texture_rect_region(s["tex"], d, Rect2(Vector2((s["w"] - z.x) / 2.0, 0), z))
	_dau_cho(o + sz)

func _dau_cho(goc: Vector2) -> void:           # mui ten nhun: cau da het, bam de tiep
	if het_chu() and game.overlay == null:
		var p := goc + Vector2(-17, -15.0 + 1.5 * sin(game.clock * 6.0))
		ve.draw_colored_polygon(PackedVector2Array([p + Vector2(-5, -1), p + Vector2(5, -1), p + Vector2(0, 5)]), Color("#1d1a26"))
		ve.draw_colored_polygon(PackedVector2Array([p + Vector2(-3.5, 0), p + Vector2(3.5, 0), p + Vector2(0, 3.5)]), Color("#ffd86a"))

func khung_san(n: String) -> StyleBoxTexture:      # ban dung chung de ve
	if not kho.has(n):
		kho[n] = khung(n)
	return kho[n]

# ---------- cai dat ----------
func keo(ten: String, gia: float, doi: Callable) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_theme_constant_override("separation", 5)
	var l: Label = game._label("%s %d%%" % [ten, roundi(gia * 100.0)], 9)
	l.custom_minimum_size.x = 74
	h.add_child(l)
	var s := HSlider.new()
	s.max_value = 1.0
	s.step = 0.05
	s.value = gia
	s.custom_minimum_size = Vector2(110, 18)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ranh := StyleBoxFlat.new()
	ranh.bg_color = Color("#120d18")
	ranh.border_color = Color("#a8783a")
	ranh.set_border_width_all(1)
	ranh.set_corner_radius_all(3)
	ranh.set_content_margin_all(4)
	s.add_theme_stylebox_override("slider", ranh)
	var day := ranh.duplicate()
	day.bg_color = Color("#d99a3a")
	s.add_theme_stylebox_override("grabber_area", day)
	s.add_theme_stylebox_override("grabber_area_highlight", day)
	for t in ["grabber", "grabber_highlight", "grabber_disabled"]:
		s.add_theme_icon_override(t, game.art.spr["gd_sao"]["tex"])
	s.value_changed.connect(func(v: float) -> void:
		doi.call(v)
		l.text = "%s %d%%" % [ten, roundi(v * 100.0)])
	s.drag_ended.connect(func(_x: bool) -> void:
		game._ghi_cai_dat()
		game.nhac.keu())
	h.add_child(s)
	return h

# bang nho o giua man (cai dat, tam dung)
func gon(rong := 340.0) -> void:
	var p: Control = game.overlay
	p.custom_minimum_size = Vector2(rong, 0)
	p.reset_size()
	p.set_deferred("size", Vector2(rong, 0))
	(func() -> void:
		if is_instance_valid(p):
			p.size = Vector2(rong, 0)
			p.position = ((Vector2(480, 270) - p.size) / 2.0).round()
			p.pivot_offset = p.size / 2.0).call_deferred()

func hang_am() -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	h.add_child(keo("Nhạc", game.nhac.to_nhac, func(v: float) -> void: game.nhac.to_nhac = v))
	h.add_child(keo("Tiếng", game.nhac.to_tieng, func(v: float) -> void:
		game.nhac.to_tieng = v
		game.nhac.dat_muc()))
	return h

const CACH := [["i_chay", "Đi", "WASD hoặc mũi tên", "Kéo ngón trái ở nửa trái màn hình"], ["i_danh", "Đánh", "J, chuột trái", "Nút to bên phải, giữ để đánh liền"], ["i_ne", "Né", "K, chuột phải", "Nút chiếc giày. Né xuyên qua đòn"], ["i_vong_hoa", "Chiêu", "U  I  L, tuyệt chiêu R", "Các nút tròn quanh nút đánh"],
	["i_noi", "Nói", "E", "Lại gần ai, nút đánh thành nút nói"], ["i_doi", "Bạn", "1 2 3 gọi giúp, T đội, G lệnh", "Bấm mặt bạn ở mép phải để gọi"], ["i_com", "Ăn", "H", "Nút đồ ăn: hồi máu"], ["i_gui", "Túi đồ, Menu", "Tab, Q (đủ mọi mục)", "Góc phải trên. Menu có đủ mọi mục"], ["i_bando", "Bản đồ", "M, nhiệm vụ N", "Bấm bản đồ để đi nhanh"], ["i_tu", "Tự động", "C tự chạy, F tự săn", "Bấm dòng mục tiêu để tự chạy"]]
func mo_cach_choi() -> void:
	var v: VBoxContainer = game._window()
	v.add_theme_constant_override("separation", 3)
	dau(v, "Cách chơi", "")
	var l := GridContainer.new()
	l.columns = 2
	l.add_theme_constant_override("h_separation", 10)
	l.add_theme_constant_override("v_separation", 1)
	v.add_child(l)
	for c in CACH:
		var h := HBoxContainer.new()
		h.custom_minimum_size = Vector2(217, 34)
		h.add_theme_constant_override("separation", 6)
		var o := TextureRect.new()
		o.texture = game.art.spr["gd_tron16"]["tex"]
		o.custom_minimum_size = Vector2(34, 34)
		o.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		var i := TextureRect.new()
		i.texture = game.art.spr[c[0]]["tex"]
		i.size = Vector2(20, 20)
		i.position = Vector2(7, 7)
		i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		o.add_child(i)
		h.add_child(o)
		var t := VBoxContainer.new()
		t.add_theme_constant_override("separation", -1)
		t.alignment = BoxContainer.ALIGNMENT_CENTER
		t.add_child(game._label(c[1], 10, Color("#ffd86a")))
		var m: Label = game._label(c[3] if game.touch_only else c[2], 9)
		t.add_child(m)
		h.add_child(t)
		l.add_child(h)
	v.add_child(game._label("Boss phải tự tay đánh. Thấy vệt đỏ dưới đất thì né ra ngay.", 9, Color("#ffb890")))
