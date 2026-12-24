extends Control
# Che do Phieu Luu: loi noi hien tren dau nhan vat, Khoi van di va danh binh thuong.
# Loi dan (khong co nguoi noi) hien o khung nho goc duoi ben trai.

const RONG := 164.0
var game
var cho: Array = []          # bong thoai doi luot: {ten, loi, at, vung, t, max}
var dan: Array = []          # loi dan doi luot

func xoa() -> void:
	cho.clear()

func noi(ten: String, loi: String) -> void:
	loi = game.nv.doi(loi, ten)
	var t := clampf(1.3 + loi.length() * 0.048, 1.8, 6.5)
	var m := {"ten": ten, "loi": loi, "t": t, "max": t, "vung": game.room, "at": Vector2.INF}
	if ten == "":
		if dan.size() > 2:
			dan.remove_at(1)
		dan.append(m)
		return
	m["at"] = tim(ten)
	if not cho.is_empty() and cho[0]["ten"] != ten:       # nguoi khac noi thi cau dang doi nhanh len
		cho[0]["t"] = minf(cho[0]["t"], 1.6)
	cho.append(m)

# giu cau cuoi tren man hinh trong luc doi nguoi choi chon
func giu() -> void:
	if cho.size() > 1:
		cho = [cho[-1]]
	if not cho.is_empty():
		cho[0]["t"] = maxf(cho[0]["t"], 1.0)

func tim(ten: String) -> Vector2:
	var a = game.arena
	if ten == "KHÔI":
		return a.hero["pos"]
	for t in game.things:
		if String(t["name"]).to_upper() == ten or game.TEN_KHAC.get(ten, "") == t["id"]:
			return Vector2(t["pos"]) - Vector2(0, maxf(0.0, game.art.spr[t["look"]]["h"] - 34.0) if t["look"] != "" else 0.0)
	for f in a.foes:
		if String(f["name"]).to_upper() == ten or game.HOI.get(f["kind"], {}).get("ai", "") == ten:
			return f["pos"]
	for b in a.allies:
		if String(a.FRIENDS[b["id"]]["name"]).to_upper() == ten:
			return b["pos"]
	if ten == "MỎ VÀNG":
		return a.hero["pos"]
	return Vector2.INF

func _process(dt: float) -> void:
	if game.st.get("che", "") != "pl" or game.room == "":
		cho.clear()
		dan.clear()
	visible = game.overlay == null and not (cho.is_empty() and dan.is_empty())
	if game.overlay == null:
		var doi: bool = game.choice_box.get_child_count() > 0
		if not cho.is_empty() and not (doi and cho.size() == 1):
			cho[0]["t"] -= dt
			if cho[0]["t"] <= 0.0:
				cho.pop_front()
		if not dan.is_empty() and not doi:
			dan[0]["t"] -= dt * (1.6 if dan.size() > 1 else 1.0)
			if dan[0]["t"] <= 0.0:
				dan.pop_front()
	queue_redraw()

func _khung(r: Rect2, nen: Color, vien: Color, al: float) -> void:
	var s: StyleBoxTexture = game.gdn.khung_san("gd_giay" if nen.v > 0.6 else "gd_den")
	s.modulate_color = Color(1, 1, 1, al)
	draw_style_box(s, r.grow(3.0))
	s.modulate_color = Color.WHITE

func _chu(p: Vector2, s: String, w: float, co: int, mau: Color) -> void:
	draw_multiline_string(game.font, p + Vector2(0, game.font.get_ascent(co)), s, HORIZONTAL_ALIGNMENT_LEFT, w, co, -1, mau)

func do(s: String, w: float, co: int) -> Vector2:
	return game.font.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, w, co)

# khung bong thoai tren man hinh; ngoai tam nhin thi keo vao mep
func bong(m: Dictionary) -> Rect2:
	var sz := do(m["loi"], RONG, 9)
	sz.x = maxf(sz.x, game.font.get_string_size(game.nv.ten_vao(m["ten"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x)
	var r := Rect2(Vector2.ZERO, sz + Vector2(12, 20))
	var p := noi_dung(m)
	r.position = Vector2(clampf(p.x - r.size.x / 2.0, 5, 475 - r.size.x), clampf(p.y - 30.0 - r.size.y, 34, 205 - r.size.y))
	return r

func noi_dung(m: Dictionary) -> Vector2:      # cho dung cua nguoi noi, theo toa do man hinh
	var q := tim(m["ten"])
	if q != Vector2.INF:
		m["at"] = q
	return Vector2(m["at"]) + game.position if m["at"] != Vector2.INF and m["vung"] == game.room else Vector2.INF

func _draw() -> void:
	if not cho.is_empty():
		var m: Dictionary = cho[0]
		var al := clampf(minf(m["t"] * 4.0, (m["max"] - m["t"]) * 8.0 + 0.2), 0.0, 1.0)
		var p := noi_dung(m)
		if p == Vector2.INF:            # nguoi noi khong co o day: bao thanh loi dan
			var w := do("%s: %s" % [game.nv.ten_vao(m["ten"]), m["loi"]], 270, 9)
			var r := Rect2(Vector2(105, 74), Vector2(270, w.y) + Vector2(12, 7))
			_khung(r, Color("#1d1a26"), Color("#e0b04a"), al)
			_chu(r.position + Vector2(6, 3), "%s: %s" % [game.nv.ten_vao(m["ten"]), m["loi"]], 270, 9, Color(Color("#ffe9a8"), al))
		else:
			var r := bong(m)
			_khung(r, Color("#fff6de"), Color("#3a2a1c"), al)
			if p.x > r.position.x and p.x < r.end.x and p.y - 24.0 > r.end.y - 4.0:
				var x := clampf(p.x, r.position.x + 8, r.end.x - 8)
				draw_colored_polygon(PackedVector2Array([Vector2(x - 6, r.end.y + 1.5), Vector2(x + 6, r.end.y + 1.5), Vector2(x, r.end.y + 9)]), Color(Color("#3a2a1c"), al))
				draw_colored_polygon(PackedVector2Array([Vector2(x - 4, r.end.y - 0.5), Vector2(x + 4, r.end.y - 0.5), Vector2(x, r.end.y + 5.5)]), Color(Color("#fff6de"), al))
			_chu(r.position + Vector2(6, 2), game.nv.ten_vao(m["ten"]), -1, 8, Color(Color("#a8521e"), al))
			_chu(r.position + Vector2(6, 13), m["loi"], RONG, 9, Color(Color("#2a2030"), al))
	if not dan.is_empty():
		var m: Dictionary = dan[0]
		var al := clampf(minf(m["t"] * 3.0, (m["max"] - m["t"]) * 6.0 + 0.2), 0.0, 1.0)
		var w := do(m["loi"], 236, 9)
		var r := Rect2(Vector2(6, 262 - w.y - 8), Vector2(248, w.y + 8))
		if game.hud.pad_on:
			r.position = Vector2(100, 262 - w.y - 8)
		_khung(r, Color("#1d1a26"), Color("#e0b04a"), al * 0.9)
		_chu(r.position + Vector2(6, 3), m["loi"], 236, 9, Color(Color("#ffe9a8"), al))
