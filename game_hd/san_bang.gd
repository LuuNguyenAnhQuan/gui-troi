extends RefCounted
# Bang Cong San Than: 6 the bac, va so san than. g = main, s = san_boss.gd

var g
var s
var so_mo := false

func mo() -> void:
	if g.overlay != null:
		g._close_overlay()
		return
	if g.dlg.visible or g.room == "" or g.arena.fighting or not s.duoc_mo():
		return
	g.hud.release_all()
	g._window()
	so_mo = false
	_the()

func _khung() -> VBoxContainer:
	var v: VBoxContainer = g.overlay.get_child(0)
	for c in v.get_children():
		v.remove_child(c)
		c.queue_free()
	v.add_theme_constant_override("separation", 4)
	return v

func _dau(v: VBoxContainer, ten: String, nut: String, cb: Callable) -> void:
	var suc: int = g.pl.suc()
	var m: Dictionary = g.cb.moc(suc)
	var giua: Array = [g._label("Sức mạnh %d · %s" % [suc, m["ten"]], 10, m["col"])]
	if s.o():
		giua.append(g._button("Về chỗ cũ", func() -> void:
			g._close_overlay()
			s.ve()))
	giua.append(g._button(nut, cb))
	g.gdn.dau(v, ten, "", giua)

func _hop(col: Color, nen: Color) -> StyleBoxFlat:
	var b: StyleBoxFlat = g._style(nen)
	b.border_color = col
	b.set_border_width_all(2)
	b.set_content_margin_all(0)
	return b

func _anh(id: String, r: Rect2, sang: bool) -> TextureRect:
	var d: Dictionary = g.art.spr[id]
	var t := AtlasTexture.new()
	t.atlas = d["tex"]
	t.region = Rect2(0, 0, d["w"], d["h"])
	var x := TextureRect.new()
	x.texture = t
	x.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	x.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	x.position = r.position
	x.size = r.size
	x.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not sang:
		x.modulate = Color(0.12, 0.1, 0.18)
	return x

func _chu(cha: Control, t: String, p: Vector2, w: float, co: int, col: Color, giua := 0) -> void:
	var l: Label = g._label(t, co, col)
	l.clip_text = true
	l.position = p
	l.custom_minimum_size = Vector2(w, co + 4)
	l.size = Vector2(w, co + 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_color_override("font_outline_color", Color("#1d1a26"))
	l.add_theme_constant_override("outline_size", 3)
	l.horizontal_alignment = [HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_RIGHT][giua]
	cha.add_child(l)

func _the() -> void:
	var v := _khung()
	_dau(v, "Cổng Săn Thần", "Sổ săn thần", func() -> void: _so())
	var luoi := GridContainer.new()
	luoi.columns = 3
	luoi.add_theme_constant_override("h_separation", 5)
	luoi.add_theme_constant_override("v_separation", 5)
	if s.du_mo():
		v.add_child(_hang_du())
	v.add_child(luoi)
	var minh: int = g.cb.bac(g.pl.suc())
	for b in 6:
		var M: Dictionary = g.cb.MOC[b]
		var V: Dictionary = s.SO.VUNG[b]
		var mo_: bool = s.vao_duoc(b)
		var day: bool = s.o() and s.bac() == b
		var c := Button.new()
		c.custom_minimum_size = Vector2(145, 98 if not s.du_mo() else 92)
		var nen: Color = Color(M["col"]).darkened(0.74) if mo_ else Color("#1a1722")
		c.add_theme_stylebox_override("normal", _hop(M["col"] if mo_ else Color("#4a4458"), nen))
		c.add_theme_stylebox_override("hover", _hop(Color.WHITE, nen.lightened(0.12)))
		c.add_theme_stylebox_override("focus", _hop(Color.WHITE, nen.lightened(0.08)))
		c.add_theme_stylebox_override("pressed", _hop(Color("#ffd23f"), nen.lightened(0.2)))
		c.add_theme_stylebox_override("disabled", _hop(Color("#4a4458") if not mo_ else M["col"], nen))
		c.disabled = not mo_ or day
		var bac: int = b
		c.pressed.connect(func() -> void: _bam(bac))
		luoi.add_child(c)
		_chu(c, M["ten"], Vector2(6, 2), 90, 11, M["col"] if mo_ else Color("#8a849a"))
		_chu(c, s.khoang(b) if s.du() < 1 else "độ dữ %d" % s.du(), Vector2(82, 4), 57, 8, Color("#efe3c6") if mo_ else Color("#8a849a"), 2)
		_chu(c, g.art.san[V["id"]]["name"], Vector2(6, 16), 134, 8, Color("#d8e8ff") if mo_ else Color("#8a849a"))
		for i in 2:
			var id: String = V["boss"][i]
			var o := Rect2(6 + i * 68, 27, 64, 40)
			c.add_child(_anh(id, o, mo_))
			var n: int = s.lan(id)
			if n > 0:
				_chu(c, "x%d" % n if s.hung(id) < 1 else "dữ %d" % s.hung(id), Vector2(o.position.x + (44 if s.hung(id) < 1 else 38), 56), 30, 8, Color("#ffd23f") if s.hung(id) < 1 else Color("#ff9a6a"))
		_chu(c, V["roi"] if s.du() < 1 else "%s · %d Lõi Thần" % [s.SO.VUNG[-1]["roi"].get_slice(" ·", 0), s.du_loi(s.du())], Vector2(4, 67), 137, 8, Color("#ffe9a8") if mo_ else Color("#8a849a"), 1)
		var tt := ""
		var mau := Color("#8fe08f")
		if day:
			tt = "Đang ở đây"
		elif not mo_:
			tt = "Khóa: cần %d sức mạnh" % g.cb.MOC[b - 1]["tu"]
			mau = Color("#ff9a7a")
		elif b > minh or s.du() > 0 and g.pl.suc() < s.du_suc(s.du()):
			tt = "Hơi quá sức! Vào thử"
			mau = Color("#ffb27a")
		else:
			tt = "Vào săn"
		_chu(c, tt, Vector2(4, 82 if not s.du_mo() else 77), 137, 9, mau, 1)

func _hang_du() -> HBoxContainer:            # chon do du: chi hien sau khi ket truyen
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 5)
	var l: int = s.du()
	var cao: int = s.du_cao()
	for x in [-1, 1]:
		var k: int = l + x
		var b: Button = g._button("–" if x < 0 else "+", func() -> void:
			s.chon_du(k)
			_the())
		b.custom_minimum_size = Vector2(30, 20)
		b.disabled = k < 0 or k > cao
		h.add_child(b)
		if x < 0:
			var t: Label = g._label("Boss thường" if l < 1 else "Độ dữ %d" % l, 11, Color("#ffe9a8") if l < 1 else Color("#ff9a6a"))
			t.custom_minimum_size = Vector2(74, 0)
			t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			h.add_child(t)
	var suc: int = g.pl.suc()
	var tt := "Bấm + để boss dữ hơn, rơi Lõi Thần nung đá Thánh"
	if l > 0:
		tt = "Nên có %d sức mạnh" % s.du_suc(l)
		if l == cao and cao < s.SO.DU_MAX:
			tt += " · hạ %d/%d boss để mở độ %d" % [s.so_da(l), s.SO.DU_LEN, l + 1]
		else:
			tt += " · đã hạ %d/%d boss" % [s.so_da(l), s.SO.BOSS.size()]
	h.add_child(g._label(tt, 9, Color("#d8e8ff") if l < 1 else (Color("#8fe08f") if suc >= s.du_suc(l) else Color("#ffb27a"))))
	return h

func _bam(b: int) -> void:
	if b <= g.cb.bac(g.pl.suc()):
		g._close_overlay()
		s.vao(b)
		return
	var v := _khung()                    # cao hon minh mot bac: hoi lai
	v.add_child(g._label(g.cb.MOC[b]["ten"] + " · " + g.art.san[s.SO.VUNG[b]["id"]]["name"], 14, g.cb.MOC[b]["col"]))
	v.add_child(g._label("Vùng này dành cho sức mạnh %s, bạn mới có %d." % [s.khoang(b), g.pl.suc()], 10))
	v.add_child(g._label("Boss đánh đau hơn sức chịu của mình. Thua thì về cổng, không mất đồ.", 10, Color("#ffb27a")))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in 2:
		var x := Control.new()
		x.custom_minimum_size = Vector2(110, 100)
		x.add_child(_anh(s.SO.VUNG[b]["boss"][i], Rect2(0, 0, 110, 86), true))
		_chu(x, s.SO.BOSS[s.SO.VUNG[b]["boss"][i]]["name"], Vector2(0, 86), 110, 9, Color("#ffe9a8"), 1)
		h.add_child(x)
	v.add_child(h)
	v.add_child(g._button("Vẫn vào, liều một phen", func() -> void:
		g._close_overlay()
		s.vao(b)))
	v.add_child(g._button("Chọn chỗ khác", func() -> void: _the()))

func _so() -> void:
	so_mo = true
	var v := _khung()
	_dau(v, "Sổ săn thần · %d/36 sao" % s.tong_sao() if not s.du_mo() else "Sổ săn · %d/36 sao · %d/%d dấu" % [s.tong_sao(), s.tong_dau(), s.SO.BOSS.size() * s.SO.DU_MAX], "Sáu cổng", func() -> void: _the())
	var cuon := ScrollContainer.new()
	cuon.custom_minimum_size = Vector2(448, 208)
	cuon.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(cuon)
	var ds := VBoxContainer.new()
	ds.add_theme_constant_override("separation", 3)
	cuon.add_child(ds)
	for id in s.SO.BOSS:
		var n: int = s.lan(id)
		var B: Dictionary = s.SO.BOSS[id]
		var b: int = s.bac_cua(id)
		var o := Panel.new()
		o.custom_minimum_size = Vector2(436, 44)
		o.add_theme_stylebox_override("panel", _hop(g.cb.MOC[b]["col"] if n > 0 else Color("#4a4458"), Color("#1f1b2a")))
		o.mouse_filter = Control.MOUSE_FILTER_PASS
		ds.add_child(o)
		o.add_child(_anh(id, Rect2(4, 3, 52, 38), n > 0))
		_chu(o, B["name"] if n > 0 else "???", Vector2(62, 3), 150, 11, Color("#ffe9a8"))
		_chu(o, "%s · hệ %s" % [g.cb.MOC[b]["ten"], B["he"]], Vector2(214, 4), 130, 8, g.cb.MOC[b]["col"])
		_chu(o, (("%d lần · đủ 3 sao" % n) if s.sao(id) >= 3 and s.hung(id) < 1 else ("%d lần · đã qua độ dữ %d" % [n, s.hung(id)]) if s.hung(id) > 0 else "%d/%d lần · %d sao" % [n, s.SO.SAO[s.sao(id)], s.sao(id)]) if n > 0 else "Chưa hạ: có thưởng thêm", Vector2(316, 4), 114, 8, Color("#8fe08f") if n > 0 else Color("#ffb27a"), 2)
		var l: Label = g._wrap(B["tich"], Color("#d8e8ff") if n > 0 else Color("#8a849a"))
		l.position = Vector2(62, 18)
		l.custom_minimum_size = Vector2(366, 0)
		l.size = Vector2(366, 24)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		o.add_child(l)
