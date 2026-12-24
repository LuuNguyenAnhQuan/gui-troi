extends RefCounted
# Bang ban do: mot to the gioi lon keo duoc, ben canh la bang noi dang xem. Hinh va vi tri vung do ve_hinh/ve_bando.py lam ra.
var game

const KHUNG := Vector2(302, 190)          # cua so nhin vao to ban do
const O := Rect2(-42, -34, 84, 56)        # khoang bam va ghi ten cua mot vung, tinh tu cho cua no
var to: To = null                         # to ban do dang mo
var ben: VBoxContainer = null             # noi dung bang ben phai
var dang := ""                            # vung dang xem

func mo() -> void:
	var v: VBoxContainer = game._window()
	var st: Dictionary = game.st
	var troi = game.troi
	var giua: Array = []
	if game.arena.v9.duoc_mo():
		giua.append(game._button("Cổng Săn Thần", func() -> void:
			game._close_overlay()
			game.arena.v9.mo_bang()))
	if game.bht.duoc_mo():
		giua.append(game._button("Về chỗ cũ" if game.bht.o() else "Phố Chợ Mây", func() -> void:
			game._close_overlay()
			if game.bht.o():
				game.bht.ve()
			else:
				game.bht.vao()))
	if troi.on:
		giua.append(game._button("Nghỉ tới sáng" if troi.is_night() or troi.gio() > 16.5 else "Nghỉ tới tối", func() -> void:
			game._close_overlay()
			game._rest()))
	v.add_theme_constant_override("separation", 2)
	game.gdn.dau(v, "Bản đồ", "M", giua)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	v.add_child(h)
	to = To.new()
	to.bd = self
	to.game = game
	to.custom_minimum_size = KHUNG
	to.clip_contents = true
	h.add_child(to)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", game.gdn.khung("gd_toi", 0.0, 9.0))
	p.custom_minimum_size = Vector2(142, KHUNG.y)
	h.add_child(p)
	ben = VBoxContainer.new()
	ben.add_theme_constant_override("separation", 2)
	p.add_child(ben)
	to.dung()
	var d := dich()
	var dau: String = game.room if game.NODES.has(game.room) else (d if d != "" else "nui")
	to.toi(dau, true)
	chon(d if d != "" and st["seen"].has(d) and d != game.room else dau)
	v.add_child(game._label(("Ngày %d · %s · %s. %s" % [int(st["ngay"]), troi.phase(), troi.TIET[troi.id()]["ten"], troi.TIET[troi.id()]["luat"]]) if troi.on else "Kéo để xem, chạm vào một nơi để biết ở đó có gì.", 8, Color("#9fe8c8")))

func dich() -> String:                    # vung nhiem vu dang can toi
	var d: Array = game.nang.dich(game.nang.dan if game.nang.dan != "" else "chinh")
	return d[0] if not d.is_empty() and game.NODES.has(d[0]) else ""

func biet(r: String) -> bool:
	return game.st["seen"].has(r)

func _dong(s: String, co: int, col: Color) -> Label:
	var l: Label = game._label(s, co, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 122
	l.add_theme_constant_override("line_spacing", -1)
	ben.add_child(l)
	return l

func quai(r: String) -> Array:            # cac loai quai dang o vung do, moi loai mot lan
	var out: Array = []
	for p in game.maps[r]["packs"]:
		if int(game.st["stage"]) >= int(p.get("min", 0)):
			for w in p["waves"]:
				for k in w:
					if not out.has(k):
						out.append(k)
	return out

func chon(r: String) -> void:
	dang = r
	for c in ben.get_children():
		ben.remove_child(c)
		c.queue_free()
	var can := dich() == r
	if not biet(r):
		_dong("Chưa ai kể tới", 11, Color("#b4bacd"))
		_dong("Nhiệm vụ đang cần tới đây. Bấm Dẫn đường để đi." if can else "Mây còn che kín. Đi tiếp câu chuyện thì mây tan.", 9, Color("#ffb27a") if can else Color("#d8e8ff"))
		if can:
			_dan()
		return
	_dong(game.maps[r]["name"], 12, Color("#ffd86a"))
	var q := quai(r)
	if q.is_empty():
		_dong("Nơi yên lành, không có quái", 9, Color("#8fe08f"))
	else:
		var c: int = game.capdo.cap_vung(r)
		_dong("Quái cấp %d" % c, 10, game.capdo.mau_cap(c))
		var o := Quai.new()
		o.game = game
		o.ds = q.slice(0, 5)
		o.custom_minimum_size = Vector2(122, 24)
		ben.add_child(o)
	if can:
		_dong("Nhiệm vụ đang cần tới đây", 9, Color("#ff9a7a"))
	if game.pl.bat() and game.pl.BIMAT.has(r):
		if game.st["bimat"].has(r):
			_dong("Đã tìm ra bí mật", 9, Color("#8fe0c8"))
		elif game.pl.mo_chua(r):
			_dong("Còn một bí mật ở %s" % game.pl.huong(r), 9, Color("#bfffe9"))
	var trong := Control.new()
	trong.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ben.add_child(trong)
	if r == game.room:
		_dong("Mình đang đứng ở đây", 9, Color("#d8e8ff"))
		return
	var w: Array = game.nang.qua(r)
	if w.size() > 1:
		_dong("Cách %d vùng" % (w.size() - 1), 9, Color("#d8e8ff"))
		_nut("Tự chạy tới", func() -> void: game.tien.chay_toi(r))
	_nut("Đi nhanh", func() -> void:
		game._close_overlay()
		game._jump(r))

func _nut(s: String, lam: Callable) -> void:
	var b: Button = game._button(s, lam)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ben.add_child(b)

func _dan() -> void:
	var trong := Control.new()
	trong.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ben.add_child(trong)
	_nut("Dẫn đường", func() -> void:
		game._close_overlay()
		if game.nang.dan == "":
			game.nang.dan = "chinh"
		game.nang._line_t = -1.0
		game.tu.bat_chay())

# mat cac loai quai, xep hang
class Quai extends Control:
	var game
	var ds: Array = []
	func _draw() -> void:
		for i in ds.size():
			if not game.art.spr.has(ds[i]):
				continue
			var s: Dictionary = game.art.spr[ds[i]]
			var c := Vector2(s["w"], s["h"])
			var k := minf(1.0, 22.0 / maxf(c.x, c.y))
			var o := Rect2(i * 25, 0, 23, 24)
			draw_rect(o, Color("#0d0a14"))
			draw_texture_rect_region(s["tex"], Rect2((o.get_center() - c * k / 2.0).round(), c * k), Rect2(Vector2.ZERO, c))

# to ban do: ve tay, tu lo keo va cham
class To extends Control:
	var bd
	var game
	var mep := Vector2.ZERO               # goc tren trai dang nhin
	var den := Vector2.INF                # dang truot toi day
	var co := Vector2.ZERO
	var nen: Texture2D
	var pins := {}
	var noi := {}                         # "a-b" -> do cong cua duong
	var _giu := false
	var _keo := false
	var _dau := Vector2.ZERO
	var _nho := false                     # dang keo tren hinh thu nho
	var _t := 0.0
	var tren: Tren

	func dung() -> void:
		nen = game.art.spr["bando"]["tex"]
		co = nen.get_size()
		for x in game.art.bando["noi"]:
			noi[x[0] + "-" + x[1]] = float(x[2])
		for k in game.NODES:              # nut trong suot, chi de ghi ten; cham do _gui_input lo nen keo tren ten van duoc
			var b := Button.new()
			b.name = "v_" + k
			b.text = game.maps[k]["name"] if bd.biet(k) else "?"
			b.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.focus_mode = Control.FOCUS_NONE
			var e := StyleBoxEmpty.new()
			e.content_margin_top = 43
			for o in ["normal", "disabled", "hover", "pressed", "focus"]:
				b.add_theme_stylebox_override(o, e)
			b.add_theme_font_size_override("font_size", 8)
			b.add_theme_color_override("font_color", Color("#ffd86a") if k == game.room else Color("#fff6dc"))
			b.add_theme_color_override("font_outline_color", Color("#1d1a26"))
			b.add_theme_constant_override("outline_size", 4)
			b.size = O.size
			add_child(b)
			pins[k] = b
		tren = Tren.new()                 # hinh thu nho, nut tron, vien: nam tren ten vung
		tren.to = self
		tren.size = KHUNG
		tren.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(tren)
		_xep()

	func _han(p: Vector2) -> Vector2:
		return p.clamp(Vector2.ZERO, co - KHUNG)

	func toi(r: String, ngay := false) -> void:
		den = _han(Vector2(game.NODES[r]) - KHUNG / 2.0)
		if ngay:
			mep = den
			den = Vector2.INF
			_xep()

	func _xep() -> void:
		for k in pins:
			pins[k].size = O.size         # nut tung no theo co chu mac dinh luc moi tao
			pins[k].position = (Vector2(game.NODES[k]) + O.position - mep).round()
			pins[k].visible = Rect2(-O.size, KHUNG + O.size).has_point(pins[k].position)
		queue_redraw()
		tren.queue_redraw()

	func _process(dt: float) -> void:
		_t += dt
		var d := Vector2(game._down(KEY_D, KEY_RIGHT) - game._down(KEY_A, KEY_LEFT), game._down(KEY_S, KEY_DOWN) - game._down(KEY_W, KEY_UP))
		if d != Vector2.ZERO:
			den = Vector2.INF
			mep = _han(mep + d * 260.0 * dt)
		if den != Vector2.INF:
			mep = mep.lerp(den, 1.0 - exp(-12.0 * dt))
			if mep.distance_to(den) < 0.6:
				mep = den
				den = Vector2.INF
		_xep()

	func _o_nho() -> Rect2:               # hinh thu nho goc duoi trai
		return Rect2(4, KHUNG.y - 48, 73, 44)

	func _nut(i: int) -> Rect2:           # hai nut tron goc duoi phai: cho minh, nhiem vu
		return Rect2(KHUNG.x - 28 - i * 28, KHUNG.y - 28, 24, 24)

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				_giu = true
				_keo = false
				_dau = e.position
				_nho = _o_nho().has_point(e.position)
				if _nho:
					_toi_nho(e.position)
			elif _giu:
				_giu = false
				if not _keo and not _nho:
					_cham(e.position)
			accept_event()
		elif e is InputEventMouseMotion and _giu:
			if _nho:
				_toi_nho(e.position)
			elif _keo or _dau.distance_to(e.position) > 5.0:
				_keo = true
				den = Vector2.INF
				mep = _han(mep - e.relative)
				_xep()
			accept_event()

	func _toi_nho(p: Vector2) -> void:
		var o := _o_nho()
		den = _han((p - o.position) / o.size * co - KHUNG / 2.0)

	func _cham(p: Vector2) -> void:
		if game.NODES.has(game.room) and _nut(0).has_point(p):
			toi(game.room)
			bd.chon(game.room)
			return
		if bd.dich() != "" and _nut(1).has_point(p):
			toi(bd.dich())
			bd.chon(bd.dich())
			return
		for k in pins:
			if Rect2(Vector2(game.NODES[k]) + O.position - mep, O.size).has_point(p):
				game.gdn.keu_bang(1.1)
				bd.chon(k)
				return

	func _cong(a: String, b: String) -> PackedVector2Array:      # diem tren duong a -> b, dung net da ve trong hinh
		var k := 0.0
		if noi.has(a + "-" + b):
			k = noi[a + "-" + b]
		elif noi.has(b + "-" + a):
			k = -noi[b + "-" + a]
		else:
			return PackedVector2Array()
		var p: Vector2 = game.NODES[a]
		var q: Vector2 = game.NODES[b]
		var c := (p + q) / 2.0 + Vector2(-(q - p).y, (q - p).x) * k
		var out := PackedVector2Array()
		for i in 13:
			out.append(p.lerp(c, i / 12.0).lerp(c.lerp(q, i / 12.0), i / 12.0) - mep)
		return out

	func _draw() -> void:
		var dem: bool = game.troi.on and game.troi.is_night()
		draw_texture(nen, -mep.round(), Color(0.62, 0.66, 0.92) if dem else Color.WHITE)
		var can: String = bd.dich()
		var w: Array = game.nang.qua(bd.dang) if bd.dang != "" and bd.dang != game.room else []
		for i in range(1, w.size()):      # duong se di: cham vang chay
			var l := _cong(w[i - 1], w[i])
			for j in range(1, l.size()):
				draw_line(l[j - 1], l[j], Color("#c8413c"), 3.0)
				if (j + int(_t * 7.0) + 100 - 100) % 4 == 0:
					draw_circle((l[j - 1] + l[j]) / 2.0, 2.0, Color("#ffe14d"))
		var may: Texture2D = game.art.spr["bando_may"]["tex"]
		for k in game.NODES:
			var p := (Vector2(game.NODES[k]) - mep).round()
			if not Rect2(-60, -60, KHUNG.x + 120, KHUNG.y + 120).has_point(p):
				continue
			var ten: String = pins[k].text
			if not bd.biet(k):
				for i in 3:
					draw_texture(may, p + Vector2([-50, -14, -32][i] + 2.0 * sin(_t * 0.9 + i * 2.0 + p.x), [-32, -36, -22][i]))
			else:
				var r: float = game.font.get_string_size(ten, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x + 8.0
				var o := Rect2(p.x - r / 2.0, p.y + 9, r, 12)
				draw_rect(o, Color("#1d1a26d0"))
				draw_rect(o, Color("#c8413c") if k == can else Color("#b27c2c"), false, 1.0)
			if k == bd.dang:              # vien quanh noi dang xem
				var n := 2.0 * sin(_t * 5.0)
				var a := Rect2(p + Vector2(-37 - n, -34 - n), Vector2(74 + 2 * n, 42 + 2 * n))
				for g in [[a.position, 1, 1], [Vector2(a.end.x, a.position.y), -1, 1], [Vector2(a.position.x, a.end.y), 1, -1], [a.end, -1, -1]]:
					draw_line(g[0], g[0] + Vector2(9 * g[1], 0), Color("#ffe14d"), 2.0)
					draw_line(g[0], g[0] + Vector2(0, 9 * g[2]), Color("#ffe14d"), 2.0)
			if k == can:                  # co do: nhiem vu
				var y := p.y - 34.0 - absf(sin(_t * 4.0)) * 4.0
				_ghim(Vector2(p.x + (12.0 if k == game.room else 0.0), y), Color("#d9433a"))
				draw_string(game.font, Vector2(p.x + (12.0 if k == game.room else 0.0) - 2, y + 4), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color.WHITE)
			if k == game.room:            # minh dang o day
				var c := Vector2(p.x - (12.0 if k == can else 0.0), p.y - 34.0 - absf(sin(_t * 4.0 + 1.0)) * 4.0)
				_ghim(c, Color("#3a78d8"))
				_mat(self, Rect2(c - Vector2(7, 7), Vector2(14, 14)))

	func _ghim(p: Vector2, c: Color) -> void:
		draw_colored_polygon(PackedVector2Array([p + Vector2(-7, 5), p + Vector2(7, 5), p + Vector2(0, 17)]), Color("#1d1a26"))
		draw_circle(p, 10.0, Color("#1d1a26"))
		draw_circle(p, 9.0, c)
		draw_colored_polygon(PackedVector2Array([p + Vector2(-5, 6), p + Vector2(5, 6), p + Vector2(0, 14)]), c)

	func _mat(c: CanvasItem, r: Rect2) -> void:
		c.draw_texture_rect_region(game.art.spr[game.nv.hinh()]["tex"], r, game.nv.vung_mat())

class Tren extends Control:
	var to
	func _draw() -> void:
		var can: String = to.bd.dich()
		var o: Rect2 = to._o_nho()
		draw_rect(o.grow(2), Color("#1d1a26"))
		draw_texture_rect(to.game.art.spr["bando_nho"]["tex"], o, false)
		var s: Vector2 = o.size / to.co
		for k in to.game.NODES:
			if not to.bd.biet(k):
				draw_circle(o.position + Vector2(to.game.NODES[k]) * s, 3.0, Color("#9aa0b4c0"))
		if can != "":
			draw_circle(o.position + Vector2(to.game.NODES[can]) * s, 2.0, Color("#ff4a3a"))
		if to.game.NODES.has(to.game.room):
			draw_circle(o.position + Vector2(to.game.NODES[to.game.room]) * s, 2.0, Color("#4ab0ff"))
		draw_rect(Rect2(o.position + to.mep * s, KHUNG * s), Color.WHITE, false, 1.0)
		draw_rect(o.grow(1), Color("#b27c2c"), false, 1.0)
		if to.game.NODES.has(to.game.room):
			_tron(to._nut(0), Color("#3a78d8"))
			to._mat(self, to._nut(0).grow(-5))
		if can != "":
			_tron(to._nut(1), Color("#d9433a"))
			draw_string(to.game.font, to._nut(1).get_center() + Vector2(-2, 5), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
		draw_rect(Rect2(Vector2.ZERO, KHUNG), Color("#7a4a24"), false, 3.0)

	func _tron(r: Rect2, c: Color) -> void:
		draw_circle(r.get_center(), 12.0, Color("#1d1a26"))
		draw_circle(r.get_center(), 11.0, Color("#e2ac4a"))
		draw_circle(r.get_center(), 9.0, c)
