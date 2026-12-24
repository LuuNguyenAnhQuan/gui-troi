extends RefCounted
# The "Tro Thu": danh sach nguoi trong truyen; bam mot nguoi thi hien hinh lon, chi so, ky nang.
var game
var chon := 0
var chi_quen := false        # chi hien nguoi da gap
var bang: Control
var _hinh := {}              # ten nguoi -> ten sprite

func hinh_cua(ten: String) -> String:
	if _hinh.is_empty():
		for k in game.LOOK:
			if game.LOOK[k][1] != "" and game.art.spr.has(game.LOOK[k][1]):
				_hinh[game.LOOK[k][0]] = game.LOOK[k][1]
		for k in game.arena.FRIENDS:
			if game.art.spr.has(k):
				_hinh[game.arena.FRIENDS[k]["name"]] = k
		for r in game.roster:
			if not _hinh.has(r["nhanvat"]) and game.art.spr.has("tt_" + r["id"]):
				_hinh[r["nhanvat"]] = "tt_" + r["id"]
	return _hinh.get(ten, "")

func ban_id(ten: String) -> String:          # id ban dong hanh trong tran; "" neu chua danh cung duoc
	for k in game.arena.FRIENDS:
		if game.arena.FRIENDS[k]["name"] == ten:
			return k
	return ""

func quen(ten: String) -> bool:
	return game.st["met"].has(ten)

func trang_thai(ten: String) -> String:
	var id := ban_id(ten)
	if id != "" and game.st["party"].has(id):
		return "Đang đi theo"
	if id != "" and game.st["call"].has(id):
		return "Gọi được trong trận"
	return "Đã quen" if quen(ten) else "Chưa gặp"

func mo() -> void:
	var p := PanelContainer.new()
	p.name = "Book"
	p.add_theme_stylebox_override("panel", game.gdn.khung("gd_go", 0.0, 6.0, 4.0))
	p.position = Vector2(10, 10)
	p.custom_minimum_size = Vector2(460, 250)
	var v := VBoxContainer.new()
	p.add_child(v)
	game.gdn.dau(v, "Trợ Thủ: đã quen %d/%d người" % [game.roster.filter(func(r: Dictionary) -> bool: return quen(r["nhanvat"])).size(), game.roster.size()], "Tab")
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	v.add_child(h)
	var ds := ItemList.new()
	ds.custom_minimum_size = Vector2(142, 215)
	ds.add_theme_font_size_override("font_size", 9)
	ds.fixed_icon_size = Vector2i(16, 20)
	var thu: Array = range(game.roster.size())      # nguoi da quen len dau
	thu.sort_custom(func(a: int, b: int) -> bool:
		var x := quen(game.roster[a]["nhanvat"])
		return x if x != quen(game.roster[b]["nhanvat"]) else a < b)
	for i in thu:
		var ten: String = game.roster[i]["nhanvat"]
		var k := ds.add_item(ten, _nho(hinh_cua(ten)))
		if not quen(ten):
			ds.set_item_custom_fg_color(k, Color("#8f8494"))
			ds.set_item_icon_modulate(k, Color(0.35, 0.33, 0.42))
	game.gdn.ds(ds)
	h.add_child(ds)
	var phai := VBoxContainer.new()
	phai.add_theme_constant_override("separation", 3)
	h.add_child(phai)
	var anh := Anh.new()
	anh.tt = self
	anh.custom_minimum_size = Vector2(296, 124)
	phai.add_child(anh)
	var keo := ScrollContainer.new()
	keo.custom_minimum_size = Vector2(296, 88)
	keo.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	phai.add_child(keo)
	var chu: Label = game._label("", 9)
	chu.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	chu.custom_minimum_size.x = 284
	keo.add_child(chu)
	var xem := func(k: int) -> void:
		chon = thu[k]
		chu.text = loi(game.roster[chon])
		keo.scroll_vertical = 0
		anh.t = 0.0
	ds.item_selected.connect(xem)
	bang = p
	game.overlay = p
	game.ui.add_child(p)
	game.gdn.mo_bang(p)
	ds.grab_focus()
	var dau := maxi(0, thu.find(chon)) if quen(game.roster[chon]["nhanvat"]) else 0
	ds.select(dau)
	ds.ensure_current_is_visible()
	xem.call(dau)

func _nho(n: String) -> Texture2D:           # hinh nho dau dong: khung dau tien cua sprite
	if n == "":
		return null
	var s: Dictionary = game.art.spr[n]
	var a := AtlasTexture.new()
	a.atlas = s["tex"]
	a.region = Rect2(0, 0, s["w"], s["h"])
	return a

func loi(r: Dictionary) -> String:
	var s := "Kỹ năng %s: %s.\nVõ (%s): %s, %s.\n" % [r["kynang"], r["tacdung"], r["binhkhi"], r["thevo"], r["cachdanh"]]
	var id := ban_id(r["nhanvat"])
	if id != "" and game.arena.FRIENDS[id].has("call"):
		s += "Khi được gọi: %s.\n" % game.arena.FRIENDS[id]["call"]
	s += "Thu phục: %s.\n“%s”\nTruyện %s: %s.\nNguồn: %s%s" % [r["thuphuc"], r["cauthoai"], r["truyen"], r["tomtat"], r["nguon"], "" if r["kiem"] == "✔" else " (chưa đối chiếu)"]
	return game.nv.ten_vao(s)

class Anh extends Control:                   # khung hinh lon
	var tt
	var t := 0.0
	func _process(dt: float) -> void:
		t += dt
		queue_redraw()
	func _draw() -> void:
		var g = tt.game
		var r: Dictionary = g.roster[tt.chon]
		var ten: String = r["nhanvat"]
		var he: Color = g.arena.MAU_HE.get(r["he"], Color.WHITE)
		var biet: bool = tt.quen(ten)
		draw_rect(Rect2(0, 0, 116, 124), Color("#1c1420"))
		draw_polygon(PackedVector2Array([Vector2(2, 2), Vector2(114, 2), Vector2(114, 122), Vector2(2, 122)]), PackedColorArray([Color(he, 0.12), Color(he, 0.12), Color(he, 0.5), Color(he, 0.5)]))
		draw_set_transform(Vector2(58, 58))
		for i in 12:
			var a := t * 0.2 + TAU * i / 12.0
			draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2.from_angle(a - 0.11) * 56.0, Vector2.from_angle(a + 0.11) * 56.0]), PackedColorArray([Color(he.lightened(0.4), 0.5), Color(he, 0.0), Color(he, 0.0)]))
		draw_set_transform(Vector2(58, 112), 0.0, Vector2(1, 0.28))
		draw_circle(Vector2.ZERO, 42.0, Color(0.05, 0.03, 0.08, 0.55))
		draw_arc(Vector2.ZERO, 42.0, 0, TAU, 40, Color(he, 0.9), 3.0)
		draw_set_transform(Vector2.ZERO)
		var n: String = tt.hinh_cua(ten)
		if n != "":
			var s: Dictionary = g.art.spr[n]
			var k: float = clampf(floorf(minf(100.0 / s["h"], 104.0 / s["w"]) * 2.0) / 2.0, 1.0, 4.0)
			var vao := 1.0 - clampf(t * 5.0, 0.0, 1.0)
			g.art.draw(self, n, Vector2(58, 114.0 + 8.0 * vao), int(t * 3.0), 0, false, false, k, Color.WHITE if biet else Color(0.42, 0.4, 0.5))
		draw_rect(Rect2(1, 1, 114, 122), Color("#d6a552"), false, 2.0)
		var f: Font = g.font
		draw_string(f, Vector2(124, 16), ten, HORIZONTAL_ALIGNMENT_LEFT, 170, 14, Color("#ffe9a8"))
		draw_string(f, Vector2(124, 30), "%s · hệ %s" % [r["vaitro"], r["he"]], HORIZONTAL_ALIGNMENT_LEFT, 170, 10, he.lightened(0.3))
		draw_string(f, Vector2(124, 43), tt.trang_thai(ten), HORIZONTAL_ALIGNMENT_LEFT, 170, 9, Color("#8fe08f") if biet else Color("#a89aa8"))
		var y := 60.0
		for x in [["Máu", "mau", 200.0, "#e8584a"], ["Công", "cong", 40.0, "#ffb03a"], ["Thủ", "thu", 25.0, "#7ab8ff"], ["Tốc", "toc", 25.0, "#8fe06a"]]:
			var so := float(r[x[1]])
			draw_string(f, Vector2(124, y), x[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#d8c8b0"))
			draw_rect(Rect2(152, y - 7, 100, 7), Color("#1c1420"))
			draw_rect(Rect2(152, y - 7, 100.0 * clampf(so / x[2], 0.04, 1.0) * clampf(t * 3.0, 0.0, 1.0), 7), Color(x[3]))
			draw_string(f, Vector2(257, y), str(int(so)), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#fff0cc"))
			y += 15.0
