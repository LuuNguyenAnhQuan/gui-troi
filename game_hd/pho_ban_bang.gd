extends RefCounted
# Bang chon pho ban choi mot minh: trai la 10 pho ban, phai la ba boss, net rieng, thuong. g = main, b = pho_ban.gd
var g
var b
var chon := 0

func mo() -> void:
	if g.overlay != null:
		g._close_overlay()
		return
	if g.dlg.visible or g.room == "" or g.arena.fighting or not b.duoc_mo():
		return
	g.hud.release_all()
	g._window()
	chon = b.p if b.o() else clampi(int(b.so()["mo"]), 0, 9)
	if b.khoa(chon) != "":
		chon = maxi(0, chon - 1)
	_ve()

func _ve() -> void:
	var x = b.s.bang if b.s.bang != null else load("res://san_bang.gd").new()      # muon cach ve the cua bang san than
	x.g = g
	x.s = b.s
	var v: VBoxContainer = x._khung()
	var suc: int = g.pl.suc()
	var giua: Array = [g._label("Sổ boss %d/30" % b.tong(), 10, Color("#ffd23f")), g._label("Sức mạnh %d" % suc, 10, g.cb.moc(suc)["col"])]
	if b.o():
		giua.append(g._button("Về chỗ cũ", func() -> void:
			g._close_overlay()
			b.ve()))
	g.gdn.dau(v, "Phó bản", "", giua)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	v.add_child(h)
	var trai := VBoxContainer.new()
	trai.add_theme_constant_override("separation", 2)
	h.add_child(trai)
	for i in 10:
		var j: int = i
		var khoa: String = b.khoa(i)
		var o := Button.new()
		o.name = "pb%d" % i
		o.custom_minimum_size = Vector2(150, 19)
		var nen := Color("#3a2f55") if i == chon else Color("#1f1b2a")
		for k in ["normal", "hover", "pressed", "focus"]:
			o.add_theme_stylebox_override(k, x._hop(Color("#ffd23f") if i == chon else Color("#6a5f88") if khoa == "" else Color("#3a3446"), nen if k != "hover" else nen.lightened(0.12)))
		o.pressed.connect(func() -> void:
			chon = j
			_ve())
		trai.add_child(o)
		x._chu(o, "%d. %s" % [i + 1, b.DS[i]["ten"]], Vector2(5, 3), 122, 8, Color("#ffe9a8") if khoa == "" else Color("#8a849a"))
		x._chu(o, "xong" if int(b.so()["mo"]) > i else ("khóa" if khoa != "" else "mới"), Vector2(120, 3), 26, 8, Color("#8fe08f") if int(b.so()["mo"]) > i else (Color("#8a849a") if khoa != "" else Color("#ff9a6a")), 2)
	var p := Panel.new()
	p.custom_minimum_size = Vector2(288, 208)
	p.add_theme_stylebox_override("panel", x._hop(Color("#e0a83a"), Color("#1f1b2a")))
	h.add_child(p)
	var ok: bool = b.khoa(chon) == ""
	x._chu(p, b.DS[chon]["ten"], Vector2(8, 4), 170, 13, Color("#ffd23f"))
	x._chu(p, "Nên có %d" % b.SUC[chon], Vector2(180, 6), 100, 9, Color("#8fe08f") if suc >= b.SUC[chon] else Color("#ff9a7a"), 2)
	for j in 3:
		var k: String = b.ma(chon, j)
		var B: Dictionary = b.B[k]
		var n: int = b.lan(k)
		var y := 24.0 + j * 47.0
		p.add_child(x._anh(B["hinh"], Rect2(6, y, 54, 42), n > 0 or ok))
		x._chu(p, B["name"], Vector2(66, y), 150, 10, Color("#ffe9a8"))
		x._chu(p, "%s · hạ %d" % [B["he"], n] if n > 0 else B["he"], Vector2(200, y + 1), 80, 8, B["col"], 2)
		var l: Label = g._wrap(b.LUAT[B["luat"]] + ". " + (B["tich"] if n > 0 else ""), Color("#d8e8ff"))
		l.add_theme_font_size_override("font_size", 8)
		l.position = Vector2(66, y + 14)
		l.custom_minimum_size = Vector2(216, 0)
		l.size = Vector2(216, 28)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(l)
	var tg := int(b.so()["tg"].get(str(chon), 0))
	x._chu(p, "Nhanh nhất %d phút %02d giây. Thua không mất đồ" % [tg / 60, tg % 60] if tg > 0 else "Lần đầu qua: thêm một món đồ và Lõi Thần", Vector2(6, 166), 276, 8, Color("#ffe9a8"), 1)
	var nut: Button = g._button("Vào phó bản" if ok else b.khoa(chon), func() -> void:
		g._close_overlay()
		b.vao(chon))
	nut.name = "vao"
	nut.disabled = not ok or b.o() and b.p == chon
	nut.position = Vector2(64, 181)
	nut.custom_minimum_size = Vector2(160, 22)
	p.add_child(nut)
