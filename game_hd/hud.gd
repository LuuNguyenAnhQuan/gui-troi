extends Control
# Thanh mau, nut bam va can ao. Bam bang ngon tay hoac chuot deu duoc.

const STICK_R := 34.0
var game
var held := {}              # ngon tay -> nut
var stick_id := -1
var stick_at := Vector2.ZERO
var stick := Vector2.ZERO
var pad_on := false         # hien can ao

func active() -> bool:
	return visible and game.overlay == null and not game.dlg.visible and (game.arena.fighting or not game.busy)

func buttons() -> Array:
	var a = game.arena
	var out: Array = []
	var talk: bool = not a.fighting and not game._near().is_empty()
	if a.cuoi():             # tren ngua chi can nut ne, de to cho de bam
		return [{"id": "ne", "pos": Vector2(426, 222), "r": 30.0, "icon": "i_ne", "key": "K", "cd": a.hero["cd"] / 0.6}, {"id": "cai", "pos": Vector2(462, 18), "r": 16.0, "icon": "i_cai", "key": "O"}]
	out.append({"id": "noi" if talk else "danh", "pos": Vector2(438, 226), "r": 28.0, "icon": "i_noi" if talk else "i_danh", "key": "E" if talk else "J"})
	out.append({"id": "ne", "pos": Vector2(383, 241), "r": 20.0, "icon": "i_ne", "key": "K", "cd": a.hero["cd"] / 0.6})
	if a.fighting:
		if not a.can_tell().is_empty() or a.hero["state"] == "noi" or a.trong_duoc():
			out.append({"id": "kenot", "pos": Vector2(296, 226), "r": 20.0, "icon": "trongda" if a.trong_duoc() else "i_noi", "key": "E", "hot": true})
		if game.st["wear"]["an"] != "":
			out.append({"id": "com", "pos": Vector2(336, 246), "r": 18.0, "icon": "vp_" + game.st["wear"]["an"], "key": "H", "n": str(a.rice), "off": a.rice == 0})
		var m: Dictionary = a.mon()
		if not m.is_empty() and not a.cuoi():
			var sat := [Vector2(387, 198), Vector2(420, 171), Vector2(460, 165), Vector2(345, 206)]
			for i in 4:
				var sk: Dictionary = a.sk_of(i)
				var left: float = a.scd.get(i, 0.0)
				out.append({"id": "chieu%d" % i, "pos": sat[i], "r": 19.0 if i < 3 else 18.0, "icon": "i_%s_%s" % [sk["icon"], game.st["mon"]], "key": ["U", "I", "L", "R"][i],
					"cd": left / sk["cd"] if i < 3 else 1.0 - a.khi / 100.0, "n": str(ceili(left)) if left > 0.0 else "", "hot": i == 3 and a.khi >= 100.0})
		var at := [Vector2(463, 55), Vector2(463, 90), Vector2(463, 125)]
		for i in (0 if a.cuoi() else mini(3, game.st["call"].size())):
			var id: String = game.st["call"][i]
			var cd: float = a.cds.get(id, 0.0)
			out.append({"id": "goi%d" % i, "pos": at[i], "r": 16.0, "icon": id, "key": str(i + 1), "cd": cd / a.CALL_CD, "n": str(ceili(cd)) if cd > 0.0 else ""})
	if game.bht.o() and not a.fighting:
		out.append({"id": "bht_ds", "pos": Vector2(24, 113), "r": 17.0, "icon": "i_viec", "key": "B", "ten": "Quán xá", "hot": game.tu.chay})
	elif not game.training and (not a.fighting or game.tu.duoc()):
		out.append({"id": "tu", "pos": Vector2(24, 124), "r": 17.0, "icon": "i_tu", "key": "F", "hot": game.tu.danh, "ten": ("Đang săn" if game.tu.san else "Tự đánh") if game.tu.danh else "Tự săn"})
	out.append_array(game.tien.nut())
	if not a.fighting and not game.training:
		if not game.st["thu"].is_empty():
			out.append({"id": "cuoithu", "pos": Vector2(24, 172), "r": 15.0, "icon": "c_" + (game.st["cuoi"] if game.st["cuoi"] != "" else game.st.get("cuoi_cu", game.st["thu"][-1])), "key": "Y", "hot": game.st["cuoi"] != "", "ten": "Thú cưỡi"})
		if game.gon.co_viec():         # co viec lam duoc ngay thi moi hien
			out.append({"id": "manh", "pos": Vector2(68, 172) if not game.st["thu"].is_empty() else Vector2(24, 172), "r": 15.0, "icon": "vl_mai", "key": "", "ten": "Mạnh lên"})
	if not a.fighting and game.bht.o():
		out.append({"id": "bht_ve", "pos": Vector2(68, 113), "r": 17.0, "icon": "i_ve", "key": "", "ten": "Trở về"})
	elif not a.fighting and a.v9.pb.o():
		out.append({"id": "pbve", "pos": Vector2(68, 124), "r": 17.0, "icon": "i_ve", "key": "", "ten": "Trở về"})
	elif not a.fighting and a.v9.o():
		out.append({"id": "sanve", "pos": Vector2(68, 124), "r": 17.0, "icon": "i_ve", "key": "", "ten": "Trở về"})
	elif not a.fighting and a.v9.duoc_mo():
		out.append({"id": "san", "pos": Vector2(68, 124), "r": 17.0, "icon": "i_san", "key": "B", "ten": "Săn thần"})
	if a.fighting:              # dang danh: nut tam dung, vao do de roi tran hoac ve man dau
		out.append({"id": "doi", "pos": Vector2(462, 18), "r": 16.0, "icon": "i_doi", "key": "T"})
		if not a.allies.is_empty():
			out.append({"id": "lenh", "pos": Vector2(424, 18), "r": 16.0, "icon": "i_lenh", "key": "G"})
		out.append({"id": "cai", "pos": Vector2(386, 18), "r": 16.0, "icon": "i_cai", "key": "O"})
	else:                       # luc di lai chi ba nut, con lai nam trong Menu
		out.append({"id": "menu", "pos": Vector2(460, 18), "r": 16.0, "icon": "i_viec", "key": "Q", "nhan": "Menu"})
		out.append({"id": "gui", "pos": Vector2(418, 18), "r": 16.0, "icon": "i_gui", "key": "Tab", "nhan": "Túi đồ"})
		out.append({"id": "bando", "pos": Vector2(376, 18), "r": 16.0, "icon": "i_bando", "key": "M", "nhan": "Bản đồ"})
		if game.mang.on:
			var cd: int = game.mang.so_chua_doc()
			out.append({"id": "chat", "pos": Vector2(334, 18), "r": 16.0, "icon": "i_noi", "key": "/", "nhan": "Chat", "n": str(mini(cd, 99)) if cd > 0 else ""})
	return out

func at(p: Vector2) -> String:
	for b in buttons():
		if p.distance_to(b["pos"]) < b["r"] + 3.0:
			return b["id"]
	if game.tien.bam(p) != "":
		return game.tien.bam(p)
	if not game.arena.fighting and not game.training and Rect2(3, 3, 36, 36).has_point(p):      # cham vao mat minh: bang cap do
		return "cap"
	if not game.arena.fighting and viec_box().has_point(p):
		return "viec"
	if not game.arena.fighting and goal_box().has_point(p):
		return "chay"
	return ""

# dong muc tieu la nut: bam vao thi Khoi tu chay toi noi; o vuong ben canh mo bang nhiem vu
func goal_box() -> Rect2:
	return Rect2(4, 40, clampf(game.font.get_string_size(game.goal, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 30.0, 170.0, 410.0), 26)

func viec_box() -> Rect2:
	var r := goal_box()
	return Rect2(r.end.x + 4.0, 40, 28, 26)

func holding(id: String) -> bool:
	return held.values().has(id)

func release_all() -> void:
	held.clear()
	stick_id = -1
	stick = Vector2.ZERO

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if not e.pressed:
			var id: String = held.get(e.index, "")
			held.erase(e.index)
			if e.index == stick_id:
				stick_id = -1
				stick = Vector2.ZERO
			# nut menu va nut noi: tha tay moi chay, de cu bam khong lot xuong bang vua mo
			if id != "" and active() and at(e.position) == id:
				game.press(id, false)
			return
		if not active():
			return
		var hit := at(e.position)
		if hit != "":
			held[e.index] = hit
			game.press(hit, true)
		elif pad_on and e.position.x < 230 and e.position.y > 50 and stick_id < 0:
			stick_id = e.index
			stick_at = e.position
	elif e is InputEventScreenDrag and e.index == stick_id:
		var v: Vector2 = (e.position - stick_at) / STICK_R
		stick = Vector2.ZERO if v.length() < 0.16 else v.limit_length(1.0)

func _process(dt: float) -> void:
	if not active():
		release_all()
	for k in tut:                 # vach nhat phia sau thanh mau tut theo tu tu
		var q: Array = tut[k]
		q[2] -= dt
		if q[1] < q[0]:
			q[1] = q[0]
		elif q[2] <= 0.0:
			q[1] = move_toward(q[1], q[0], dt * maxf(0.25, (q[1] - q[0]) * 2.5))
	for k in xong:
		xong[k] += dt

var tut := {}                 # ten thanh -> [muc that, muc vach nhat, cho bao lau roi tut]
var xong := {}                # nut vua hoi xong -> giay da qua
var dang_hoi := {}

func _tut(k: String, v: float) -> float:
	if not tut.has(k):
		tut[k] = [v, v, 0.0]
	var q: Array = tut[k]
	if v < q[0] - 0.001:
		q[2] = 0.35
	q[0] = v
	return maxf(v, q[1])

# thanh co vien dong, vach tut, anh chay qua
func _thanh(r: Rect2, v: float, c: Color, k := "", vach := 0) -> void:
	v = clampf(v, 0.0, 1.0)
	draw_rect(r.grow(2), Color("#1d1a26"))
	draw_rect(r.grow(1), Color("#b27c2c"))
	draw_rect(Rect2(r.position - Vector2(1, 1), Vector2(r.size.x + 2, 1)), Color("#ffe9a8"))
	_long(r, v, c, k, vach)

func _long(r: Rect2, v: float, c: Color, k := "", vach := 0) -> void:
	draw_rect(r, Color("#2a1a26"))
	if k != "":
		draw_rect(Rect2(r.position, Vector2(r.size.x * _tut(k, v), r.size.y)), Color("#ffe2b0"))
	var w := r.size.x * v
	draw_rect(Rect2(r.position, Vector2(w, r.size.y)), c)
	draw_rect(Rect2(r.position, Vector2(w, ceilf(r.size.y * 0.3))), c.lightened(0.38))
	draw_rect(Rect2(r.position + Vector2(0, r.size.y - ceilf(r.size.y * 0.25)), Vector2(w, ceilf(r.size.y * 0.25))), c.darkened(0.25))
	var x := fposmod(game.clock * 70.0, r.size.x + 90.0) - 12.0
	if x > 0.0 and x < w - 4.0:
		draw_rect(Rect2(r.position + Vector2(x, 0), Vector2(4, r.size.y)), Color(1, 1, 1, 0.22))
	for i in range(1, vach):
		draw_rect(Rect2(r.position + Vector2(roundf(r.size.x * i / vach), 0), Vector2(1, r.size.y)), Color(0.08, 0.05, 0.1, 0.55))

# thanh boss: khung canh chim lac, hai mat trong hai dau, ten o tren
func _boss(f: Dictionary, c: Color) -> void:
	var s: Dictionary = game.art.spr["gd_boss"]
	var k := "b_" + String(f["name"])
	var v: float = clampf(f["hp"] / f["max"], 0.0, 1.0)
	if v > float(tut.get(k, [0.0])[0]) + 0.5:      # tran moi
		tut.erase(k)
	var g := Vector2(113, 47)
	_long(Rect2(g + Vector2(17, 11), Vector2(220, 6)), v, c, k, 4)
	if v < 0.35:
		draw_rect(Rect2(g + Vector2(17, 11), Vector2(220.0 * v, 6)), Color(1, 0.8, 0.4, 0.25 + 0.25 * sin(game.clock * 9.0)))
	draw_texture(s["tex"], g)
	_text(Vector2(240, 46), f["name"] + (" · Cấp %d" % f["cap"] if f.has("cap") else ""), 12, Color("#ffe2a0"), true)
	_text(Vector2(240, 80), "Hệ %s · sợ hệ %s · %d%%" % [f["he"], game.BEATS.find_key(f["he"]), ceili(v * 100.0)], 8, Color("#ffd0a8"), true)

# so cap tren mep khung mat, vach kinh nghiem chay het canh duoi man hinh
func _cap() -> void:
	var c: int = game.capdo.cap()
	var o := Rect2(8, 27, 26, 10)
	draw_rect(o.grow(1), Color("#1d1a26"))
	draw_rect(o, Color("#6a3ac8"))
	_text(Vector2(21, 35), "C%d" % c, 8, Color("#ffe14d"), true)
	draw_rect(Rect2(0, 267, 480, 3), Color("#0d0a14"))
	draw_rect(Rect2(0, 268, 480.0 * game.capdo.phan(), 2), Color("#a87af4"))

func _text(p: Vector2, s: String, size := 9, c := Color.WHITE, center := false) -> void:
	s = game.nv.ten_vao(game.tien.theo_may(s))
	if center:
		p.x -= game.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x / 2.0
	draw_string_outline(game.font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 4, Color("#1d1a26"))
	draw_string(game.font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, c)

# nut mo di khi co Khoi hoac quai dung ben duoi
func _covering(p: Vector2, r: float) -> bool:
	var a = game.arena
	if Vector2(a.hero["pos"] - game.cam).distance_to(p) < r + 14.0:
		return true
	for f in a.foes:
		if Vector2(f["pos"] - game.cam).distance_to(p) < r + f["r"]:
			return true
	return false

func _panel(r: Rect2) -> void:
	draw_style_box(game.gdn.khung_san("gd_den"), r.grow(1))

func _nen(r: Rect2, mau := Color.WHITE) -> void:
	var s: StyleBoxTexture = game.gdn.khung_san("gd_den")
	s.modulate_color = mau
	draw_style_box(s, r)
	s.modulate_color = Color.WHITE

func _face(n: String, r: Rect2) -> void:
	var s: Dictionary = game.art.spr[n]
	var side: float = minf(minf(s["w"], s["h"]), 18.0)
	draw_texture_rect_region(s["tex"], r, Rect2((s["w"] - side) / 2.0, 0, side, side))

func _bar(r: Rect2, v: float, c: Color) -> void:
	draw_rect(r.grow(1), Color("#1d1a26"))
	draw_rect(r, Color("#4a3a42"))
	var w := r.size.x * clampf(v, 0.0, 1.0)
	draw_rect(Rect2(r.position, Vector2(w, r.size.y)), c)
	draw_rect(Rect2(r.position, Vector2(w, 2)), c.lightened(0.35))

# dong ho, thoi tiet va cac trang thai xau dang mang
func _sky() -> void:
	var t = game.troi
	var h: Dictionary = game.arena.hero
	_panel(Rect2(145, 5, 108, 25))
	_icon("i_trang" if t.is_night() or game.room in t.DEM else "i_quang", Rect2(147, 8, 17, 17))
	_text(Vector2(166, 15), "Ngày %d · %s" % [int(game.st["ngay"]), t.phase()], 8, Color("#ffe9a8"))
	_text(Vector2(166, 24), t.TIET[t.id()]["ten"], 8, Color("#d8e8ff"))
	if t.id() != "quang":
		_icon("i_" + t.id(), Rect2(235, 9, 16, 16))
	if game.arena.fighting and t.phoi > 0.02 and t.id() in ["mua", "nang", "ret"]:
		_bar(Rect2(148, 27, 102, 2), t.phoi, Color("#ff9a4a") if t.phoi > 0.65 else Color("#ffd86a"))
	var x := 146.0
	for b in h["db"]:
		draw_circle(Vector2(x + 7, 41), 8.5, Color("#1d1a26"))
		draw_circle(Vector2(x + 7, 41), 7.5, Color(t.XAU[b]["col"]).darkened(0.5))
		_icon("i_d_" + b, Rect2(x + 1, 35, 12, 12))
		draw_arc(Vector2(x + 7, 41), 8.0, -PI / 2, -PI / 2 + TAU * minf(1.0, h["db"][b] / 7.0), 20, t.XAU[b]["col"], 1.5)
		x += 19.0
	if game.notice[1] > 0.0:
		var c := Color("#9fe8c8")
		c.a = minf(1.0, game.notice[1])
		var s: String = game.nv.ten_vao(game.tien.theo_may(game.notice[0]))
		var y := 78.0
		draw_multiline_string_outline(game.font, Vector2(7, y), s, HORIZONTAL_ALIGNMENT_LEFT, 250, 9, 3, 4, Color(Color("#1d1a26"), c.a))
		draw_multiline_string(game.font, Vector2(7, y), s, HORIZONTAL_ALIGNMENT_LEFT, 250, 9, 3, c)

func _icon(n: String, r: Rect2) -> void:
	var s: Dictionary = game.art.spr[n]
	draw_texture_rect(s["tex"], r, false)

func _draw() -> void:
	var a = game.arena
	# khung nhan vat
	var hp: float = a.hero["hp"] / a.hero["max"]
	draw_texture(game.art.spr["gd_mat"]["tex"], Vector2(3, 3))
	draw_texture_rect_region(game.art.spr[game.nv.hinh()]["tex"], Rect2(8, 8, 26, 26), game.nv.vung_mat())
	if hp < 0.35:
		draw_rect(Rect2(8, 8, 26, 26), Color(0.9, 0.15, 0.1, 0.2 + 0.16 * sin(game.clock * 7.0)))
	var bac: Dictionary = game.cb.moc(game.pl.suc())
	var tt: String = game.ten_hien()
	_text(Vector2(42, 12), tt, 8, Color("#fff4d8"))
	if not game.training:
		_cap()
	var xb: float = 45.0 + game.font.get_string_size(tt, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	draw_colored_polygon(PackedVector2Array([Vector2(xb + 3, 6), Vector2(xb + 6, 9), Vector2(xb + 3, 12), Vector2(xb, 9)]), Color("#1d1a26"))
	draw_colored_polygon(PackedVector2Array([Vector2(xb + 3, 7), Vector2(xb + 5, 9), Vector2(xb + 3, 11), Vector2(xb + 1, 9)]), bac["col"])
	_text(Vector2(xb + 8, 12), bac["ten"], 8, bac["col"])
	_thanh(Rect2(42, 15, 96, 7), hp, Color("#4fb84e") if hp > 0.35 else Color("#d9433a"), "toi")
	_text(Vector2(90, 22), "%d/%d" % [ceili(maxf(0.0, a.hero["hp"])), int(a.hero["max"])], 8, Color.WHITE, true)
	draw_rect(Rect2(40, 22, 100, 6), Color("#1d1a26"))
	draw_rect(Rect2(41, 22, 98, 5), Color("#b27c2c"))
	_long(Rect2(42, 23, 96, 3), a.khi / 100.0, Color("#4aa8f0") if a.khi < 100.0 else Color("#ffd23f"))
	for i in a.allies.size():
		var o := Rect2(41 + i * 14, 28, 12, 11)
		draw_rect(o, Color("#1d1a26"))
		draw_rect(o.grow(-0.5), Color("#b27c2c"))
		draw_rect(o.grow(-1), Color("#4a5a88"))
		_face(a.allies[i]["id"], Rect2(o.position + Vector2(1.5, 1), Vector2(9, 9)))
	if not a.allies.is_empty():
		_text(Vector2(43 + a.allies.size() * 14, 37), a.MODES[a.mode], 8, Color("#ffe9a8"))
	if game.troi.on and not game.training:
		_sky()
	if a.fighting:
		if game.training and game.tap_note != "":
			_text(Vector2(7, 262), game.tap_note, 8, Color("#ffe9a8"))
		var kind: String = a.job.get("kind", "")
		if kind == "ganh":
			_text(Vector2(7, 50), "%s: %d/%d" % [a.job.get("ten", "Gánh nước"), a.job["done"], a.job["need"]], 10, Color("#ffe9a8"))
			if a.job.has("trieu"):
				_text(Vector2(7, 64), "Nước RÚT: thả đi!" if a.low_tide() else "Nước lên: đợi đã", 10, Color("#8fe08f") if a.low_tide() else Color("#ff9a7a"))
			elif a.job.has("che"):
				_text(Vector2(7, 64), ["Trời lặng: chạy đi!", "Cây rạp xuống: nấp sau tảng đá!", "GIÓ GIẬT: ép sát tảng đá!"][a.gust()], 10, [Color("#8fe08f"), Color("#ffd86a"), Color("#ff9a7a")][a.gust()])
		elif kind == "hotong":
			_text(Vector2(7, 50), a.job["ten"], 10, Color("#ffe9a8"))
			_text(Vector2(7, 64), "Đang đi" if a.job.get("di", false) else "Đứng lại: đuổi quái ra xa, đứng lại gần", 9, Color("#d8e8ff"))
			if a.job.has("keo"):
				_text(Vector2(7, 77), "Dô ta! %d giây" % ceili(a.job["keo"]) if a.job["keo"] > 0.0 else "Nặng quá! Gọi bạn (1, 2, 3) kéo cùng cho nhanh", 9, Color("#8fe08f") if a.job["keo"] > 0.0 else Color("#ffd86a"))
		elif kind == "ngua":
			_text(Vector2(7, 50), "Phi về Cổ Sở: còn %d bước" % int((a.hero["pos"].x - a.job["b"].x) / 10.0), 10, Color("#ffe9a8"))
			_text(Vector2(7, 64), "Trời tối sau %d giây. Gặp rào thì bấm NÉ để nhảy" % ceili(a.job["con"]), 9, Color("#ff9a7a") if a.job["con"] < 10.0 else Color("#d8e8ff"))
		elif kind == "yem" and a.job.has("nho"):
			_text(Vector2(7, 76), "Nhổ cọc theo thứ tự sao: %d/7" % a.job["nho"], 10, Color("#ffe9a8"))
			_text(Vector2(7, 90), "Nước dâng! Đứng trên gò đất" if a.job["nho"] >= 5 else "Đánh cọc đang SÁNG, đừng chém nhầm", 9, Color("#9fe8ff") if a.job["nho"] >= 5 else Color("#d8e8ff"))
		elif kind == "lua":
			_text(Vector2(7, 50), "Giữ bếp tới sáng: còn %d giây" % ceili(a.job["con"]), 10, Color("#ffe9a8"))
			_text(Vector2(7, 74), "Đang ôm củi: chạy về bếp" if a.carrying else ("Bước vào đống củi để ôm về" if a.job["lua"] < 78.0 else "Đứng trong vùng sáng mà đánh"), 9, Color("#ff9a7a") if a.job["lua"] < 30.0 else Color("#d8e8ff"))
			_bar(Rect2(7, 56, 120, 6), a.job["lua"] / 100.0, Color("#ff9a3a"))
		elif kind == "den":
			var tat: int = a.job["dens"].filter(func(l: Dictionary) -> bool: return not l["sang"]).size()
			_text(Vector2(7, 50), "Giữ đèn trên ngọn cây", 10, Color("#ffe9a8"))
			_text(Vector2(7, 74), "Ba đèn cùng sáng: bên kia ngỡ sao Mai" if tat == 0 else "%d đèn tắt: tới gốc cây đứng một nhịp" % tat, 9, Color("#8fe08f") if tat == 0 else Color("#ff9a7a"))
			_bar(Rect2(7, 56, 120, 6), a.job["sao"] / 100.0, Color("#ffe14d"))
		elif kind == "sap":
			_text(Vector2(7, 50), "Ra khỏi rừng: còn %d bước" % maxi(0, int((a.job["b"].x - a.hero["pos"].x) / 10.0)), 10, Color("#ffe9a8"))
			_text(Vector2(7, 64), ["Mây che: chạy đi!", "Nắng sắp lên: nhảy lên rễ!", "NẮNG! Đứng yên trên rễ"][a.pha_nang()], 10, [Color("#8fe08f"), Color("#ffd86a"), Color("#ff9a7a")][a.pha_nang()])
		elif kind == "sau":
			_text(Vector2(7, 50), ["Qua suối trên lưng cá sấu: sang PHẢI", "Quay lại bờ TRÁI đón Thỏ", "Cõng Thỏ sang PHẢI"][a.job["luot"]], 10, Color("#ffe9a8"))
			_text(Vector2(7, 64), "Con nào chớp trắng là sắp lặn: nhảy sang con khác", 9, Color("#d8e8ff"))
		elif a.v6.co():
			var c: Array = a.v6.chu_viec()
			var y := 76.0 if kind == "cong" else (74.0 if c[3] >= 0.0 else 64.0)
			if c[0] != "":
				_text(Vector2(7, 50), c[0], 10, Color("#ffe9a8"))
			_text(Vector2(7, y), c[1], 9, Color(c[2]))
			if c[3] >= 0.0:
				_bar(Rect2(7, 56, 120, 6), c[3], Color(c[4]))
		elif a.v7.co():
			var c: Array = a.v7.chu_viec()
			var y := 76.0 if kind == "thap" else (74.0 if c[3] >= 0.0 else 64.0)
			if c[0] != "":
				_text(Vector2(7, 50), c[0], 10, Color("#ffe9a8"))
			_text(Vector2(7, y), c[1], 9, Color(c[2]))
			if c[3] >= 0.0:
				_bar(Rect2(7, 56, 120, 6), c[3], Color(c[4]))
		elif a.v8.co() or a.v10.co():
			var c: Array = a.v8.chu_viec() if a.v8.co() else a.v10.chu_viec()
			var y := 92.0 if kind == "laodo" else 76.0 if kind == "hoabi" else (74.0 if c[3] >= 0.0 else 64.0)
			if c[0] != "":
				_text(Vector2(7, 50), c[0], 10, Color("#ffe9a8"))
			_text(Vector2(7, y), c[1], 9, Color(c[2]))
			if c[3] >= 0.0:
				_bar(Rect2(7, 56, 120, 6), c[3], Color(c[4]))
		elif a.v9.co():
			var c: Array = a.v9.chu_viec()
			var rong: float = game.font.get_string_size(c[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 14.0
			draw_rect(Rect2(160.0 - rong / 2.0, 251, rong, 15), Color(0.09, 0.07, 0.13, 0.72))
			_text(Vector2(160, 262), c[1], 9, Color(c[2]), true)
		elif kind == "cay":
			var xanh: bool = a.foes.any(func(f: Dictionary) -> bool: return f["ai"] == "re" and f["state"] == "xanh")
			_text(Vector2(7, 76), "Rễ XANH đã kẹt: chém đi!" if xanh else "Rễ ĐỎ sắp quật: né ra", 9, Color("#8fe08f") if xanh else Color("#ff9a7a"))
		elif kind == "long":
			_text(Vector2(7, 50), "%s: %d/%d" % [a.job["ten"], a.job["done"], a.job["pts"].size()], 10, Color("#ffe9a8"))
			if a.job.has("ngam"):
				_text(Vector2(7, 64), "Theo vết chân. Đất gồ đỏ là có đá: tránh", 9, Color("#d8e8ff"))
			if a.job.has("dot"):
				_text(Vector2(7, 64), "Chạy tới chỗ sáng" if a.foes.is_empty() else "Đuổi hết bóng rồi mới gọi được", 9, Color("#d8e8ff"))
		elif kind == "" and a.job.has("phep"):
			_text(Vector2(7, 50), "Ải: " + a.job["ten"], 10, Color("#ffe9a8"))
		elif kind == "giu":
			_text(Vector2(7, 50), a.job.get("ten", "Giữ tổ ong"), 10, Color("#ffe9a8"))
			if a.job.has("chieng"):
				_text(Vector2(7, 64), "Quỷ há miệng (hiện dấu !) thì đứng cạnh chiêng bấm E", 9, Color("#ffd86a"))
			elif a.job.has("trong"):
				_text(Vector2(7, 64), "Trống còn %d hồi: đứng cạnh trống, bấm E" % a.job["trong"] if a.job["trong"] > 0 else "Hết hồi trống rồi!", 9, Color("#ffd86a"))
			if a.job.has("re"):
				var up: int = a.job["re"].filter(func(r: Dictionary) -> bool: return r["bat"]).size()
				_text(Vector2(7, 64), "Rễ bật: %d. Chạy tới giẫm xuống!" % up if up > 0 else "Rễ yên. Đuổi khỉ đi", 10, Color("#ff9a7a") if up > 0 else Color("#8fe08f"))
		for f in a.foes:
			if f.has("to"):
				_boss(f, Color("#e08a2e"))
			if f["ai"] in a.BOSS and f["ai"] != "re" and (f["ai"] != "yem" or a.dung_luot(f)):
				_boss(f, Color("#d9432f"))
	else:
		var r := goal_box()
		var on := holding("chay")
		var dang: bool = game.tu.chay
		_nen(r.grow(1), Color("#a8c8ff") if on else (Color("#98f0a8") if dang else Color.WHITE))
		_icon("i_chay", Rect2(r.position + Vector2(3, 3 + (absf(sin(game.clock * 9.0)) * -2.0 if dang else 0.0)), Vector2(20, 20)))
		if not game.training:
			var r2 := viec_box()
			_nen(r2.grow(1), Color("#a8c8ff") if holding("viec") else Color.WHITE)
			_icon("i_viec", Rect2(r2.position + Vector2(4, 3), Vector2(20, 20)))
		_text(Vector2(30, 51), game.goal, 9, Color("#ffe9a8"))
		var o: String = game.maps[game.room]["name"]
		var d: Array = game.nang.dich(game.nang.dan)
		if not d.is_empty():
			o += "  →  %s" % (game.nang.ten_dich(d) if d[0] == game.room else game.maps[d[0]]["name"])
		elif not game.training:
			o += "  (bấm để tự chạy tới)" if game.touch_only else "  (bấm hoặc C: tự chạy tới)"
		if a.v9.o():
			o = "%s  ·  bấm TRỞ VỀ để về chỗ cũ" % game.maps[game.room]["name"]
		if a.v9.pb.o():
			o = "Bấm TRỞ VỀ để bỏ dở, về chỗ cũ"
		if game.bht.o() and d.is_empty():
			o = "%s · chọn quán" % game.maps[game.room]["name"]
		if dang:
			o = "Đang chạy" + ".".repeat(1 + int(game.clock * 3.0) % 3) + o.trim_prefix(game.maps[game.room]["name"])
		_text(Vector2(30, 62), o, 8, Color("#ffd23f") if not d.is_empty() else Color("#d8e8ff"))
	# vat lieu, da, bi kip vua nhat
	for i in game.nang.drops.size():
		var t: Dictionary = game.nang.drops[i]
		var al := clampf(t["t"], 0.0, 1.0)
		var s := "+%d %s" % [t["n"], t["ten"]]
		var w: float = game.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 24.0
		var r := Rect2(476.0 - w, 48 + game.toasts.size() * 26 + i * 19, w, 17)
		draw_rect(r, Color(0.11, 0.1, 0.15, 0.8 * al))
		draw_texture_rect(game.art.spr[t["icon"]]["tex"], Rect2(r.position + Vector2(1, 0), Vector2(17, 17)), false, Color(1, 1, 1, al))
		draw_string(game.font, r.position + Vector2(20, 12), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(Color("#ffe9a8"), al))
	# do vua nhat
	for i in game.toasts.size():
		var t: Dictionary = game.toasts[i]
		var d: Dictionary = game.DO.all[t["id"]]
		var c: Color = game.DO.MAU[d["cap"]]
		var a1 := clampf(t["t"], 0.0, 1.0)
		var vao := 1.0 - clampf((t["t"] - 3.3) * 5.0, 0.0, 1.0)      # truot tu mep phai vao, khong che giua man
		var w: float = maxf(96.0, game.font.get_string_size(d["ten"], HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 34.0)
		var r := Rect2(476.0 - w + (1.0 - vao) * 60.0, 48 + i * 26, w, 23)
		draw_rect(r.grow(1), Color(c, a1))
		draw_rect(r, Color(game.DO.NEN[d["cap"]], a1))
		draw_rect(Rect2(r.position, Vector2(3, 23)), Color(c, a1))
		draw_texture_rect(game.art.spr["vp_" + t["id"]]["tex"], Rect2(r.position + Vector2(5, 1), Vector2(22, 22)), false, Color(1, 1, 1, a1))
		draw_string(game.font, r.position + Vector2(30, 11), d["ten"], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(c, a1))
		draw_string(game.font, r.position + Vector2(30, 20), "%s · %s" % [game.DO.CAP[d["cap"]], game.DO.TEN_O[d["o"]]], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1, 1, 1, a1))
	if a.fighting and not a.can_tell().is_empty() and int(game.st["cau"]) < 6 and not game.training:
		_text(Vector2(258, 200), "E: kể nốt    J: chém tiếp", 10, Color("#ffe9a8"), true)
	game.tien.ve(self)
	if pad_on:
		var c := stick_at if stick_id >= 0 else Vector2(58, 212)
		var k := 1.0 if stick_id >= 0 else 0.55
		draw_circle(c, STICK_R, Color(0.1, 0.08, 0.15, 0.4 * k))
		draw_arc(c, STICK_R, 0, TAU, 40, Color(0.88, 0.69, 0.29, k), 2.0, true)
		draw_circle(c + stick * STICK_R * 0.7, 15, Color(0.88, 0.69, 0.29, 0.9 * k))
		draw_circle(c + stick * STICK_R * 0.7, 11, Color(0.99, 0.88, 0.6, 0.9 * k))
	for b in buttons():
		var on := holding(b["id"])
		var p: Vector2 = b["pos"] + (Vector2(0, 1) if on else Vector2.ZERO)
		var r: float = b["r"]
		var veil := 0.35 if _covering(b["pos"], r) else 1.0
		var dim: bool = b.get("off", false) or b.get("cd", 0.0) > 0.0
		if on:
			p.y -= 1.0
		var nen := "gd_tron%d%s" % [int(r), "b" if on else ""]
		if not game.art.spr.has(nen):
			nen = "gd_tron16" + ("b" if on else "")
		var tn: Texture2D = game.art.spr[nen]["tex"]
		var kn := (2.0 * r + 5.0) / tn.get_width()
		draw_texture_rect(tn, Rect2(p - Vector2(r + 2.0, r + 2.0), tn.get_size() * kn), false, Color(1, 1, 1, veil))
		if on:
			p.y += 1.0
		var s: Dictionary = game.art.spr[b["icon"]]
		var side: float = r * (1.25 if not on else 1.15)
		var k: float = side / maxf(s["w"], s["h"])
		var sz := Vector2(s["w"], s["h"]) * k
		if b["id"] == "menu":
			for i in 3:
				draw_rect(Rect2(p + Vector2(-7, -7 + i * 5), Vector2(14, 3)), Color(1, 0.95, 0.75, maxf(veil, 0.6)))
		elif b.has("chu"):
			_text(p + Vector2(0, 4), b["chu"], 10, Color("#fff2b0"), true)
		else:
			draw_texture_rect_region(s["tex"], Rect2(p - sz / 2.0, sz), Rect2(0, 0, s["w"], s["h"]), Color(1, 1, 1, (0.4 if dim else 1.0) * maxf(veil, 0.6)))
		if b["id"] == "manh" or game.tien.cham(b["id"]):
			game.tien.ve_cham(self, p + Vector2(r * 0.72, -r * 0.72))
		if b.get("hot", false):
			draw_arc(p, r + 2.0 + sin(game.clock * 8.0) * 1.5, 0, TAU, 40, Color("#fff2b0"), 2.5)
		var cd: float = clampf(b.get("cd", 0.0), 0.0, 1.0)
		if cd > 0.0:                          # mieng toi quet vong, vien sang chay theo
			var qu := PackedVector2Array([p])
			var n := maxi(2, ceili(24.0 * cd))
			for i in n + 1:
				qu.append(p + Vector2.from_angle(-PI / 2 - TAU * cd * i / n) * (r - 5.0))
			if cd > 0.02 and cd < 0.995:
				draw_colored_polygon(qu, Color(0.04, 0.03, 0.09, 0.5 * veil))
			draw_arc(p, r - 2.5, -PI / 2, -PI / 2 + TAU * (1.0 - cd), 32, Color("#9fe8ff"), 2.5)
			dang_hoi[b["id"]] = true
		elif dang_hoi.has(b["id"]):
			dang_hoi.erase(b["id"])
			xong[b["id"]] = 0.0
		if xong.get(b["id"], 1.0) < 0.35:     # vua hoi xong: loe mot vong
			var kx: float = xong[b["id"]] / 0.35
			draw_arc(p, r + 9.0 * kx, 0, TAU, 32, Color(0.75, 0.95, 1, 1.0 - kx), 2.5 * (1.0 - kx) + 0.5)
			draw_circle(p, r - 5.0, Color(1, 1, 1, 0.35 * (1.0 - kx)))
		if b.has("nhan"):
			_text(p + Vector2(0, r + 8.0), b["nhan"], 8, Color("#ffe9a8"), true)
		if b.has("ten"):
			_text(p + Vector2(0, r + 9.0), b["ten"], 8, Color("#8fe08f") if game.tu.danh else Color("#d8e8ff"), true)
			if game.tu.danh:                   # hai cung xoay: dang tu dong
				for i in 2:
					draw_arc(p, r + 1.0, game.clock * 3.0 + PI * i, game.clock * 3.0 + PI * i + 1.9, 16, Color("#8fe08f"), 2.5)
		if b.get("n", "") != "":
			_text(p + (Vector2(0, 5) if b.get("cd", 0.0) > 0.0 else Vector2(r * 0.6, r * 0.75)), b["n"], 11, Color.WHITE, true)
		if not game.touch_only:
			_text(p + Vector2(-r * 0.72, -r * 0.55), b["key"], 7, Color("#ffe9a8"), true)
