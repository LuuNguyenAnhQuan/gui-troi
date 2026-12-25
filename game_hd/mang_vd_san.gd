extends Control
# Man choi Vung Du: ve va dieu khien. Toan bo ket qua danh nhau do may chu bao ve (mang_vd.gd).

var game
var v                              # mang_vd.gd
var cam := Vector2.ZERO
var nen: Texture2D
var ban: Dictionary
var t := 0.0
var _gui_t := 0.0
var _cu := []
var _yen := 0.0
var h := Vector2.DOWN              # huong nhin
var di := false
var luot := 0.0
var cd := {"danh": 0.0, "ne": 0.0, "chieu": 0.0, "an": 0.0}
var held := {}                     # ngon tay -> nut
var stick_id := -1
var stick_at := Vector2.ZERO
var stick := Vector2.ZERO
var chuot := false                 # chuot trai dang giu
var so_bay: Array = []             # so sat thuong bay len
var vong: Array = []               # canh bao don quai, vet chem
var dong: Array = []               # loi nhan
var bot := Vector2.ZERO            # bai thu lai
var hieu = preload("res://mang_vd_hieu.gd").new()      # chieu boss
var cam_ve := Vector2.ZERO         # cam cong rung man
var _nhin: Array = []              # cho can nhin ro
var troi := 0.0                    # bi troi chan

func _ready() -> void:
	size = Vector2(480, 270)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hieu.san = self
	var r: String = v.vung().get("map", v.vung()["id"])
	ban = game.maps[r]
	if not game.grounds.has(r):
		game.grounds[r] = ImageTexture.create_from_image(game.art.image("map_" + r))
	nen = game.grounds[r]
	if v.pho != null:
		noi("Phó bản: dọn quái từng chặng, rồi hạ boss. Ngã vẫn còn mạng.", Color("#ffd86a"))
		return
	noi("Map PK: ra khỏi vòng sáng là có thể bị đánh." if v.vung()["pk"] else "Map thường: không ai đánh được ai, chết không mất gì.", Color("#ff9a7a") if v.vung()["pk"] else Color("#9ff0a8"))

func noi(s: String, col: Color) -> void:
	dong.append({"s": s, "c": col, "t": 6.0})
	if dong.size() > 4:
		dong.pop_front()

func chan(p: Vector2) -> bool:     # giong index.js:vdDac
	var g: Array = ban["solid"]
	var y := int(floor((p.y + 7.0) / 8.0))
	var x := int(floor(p.x / 8.0))
	return y < 0 or y >= g.size() or x < 0 or x >= g[0].length() or g[y][x] == "1"

func yen() -> bool:
	return v.toi["p"].distance_to(Vector2(ban["start"][0], ban["start"][1])) < v.lanh

# ---------- nut ----------
func nut() -> Array:
	var ds := [
		{"id": "danh", "pos": Vector2(438, 226), "r": 28.0, "icon": "i_danh", "key": "J", "cd": 0.0},
		{"id": "ne", "pos": Vector2(383, 241), "r": 20.0, "icon": "i_ne", "key": "K", "cd": cd["ne"] / 1.3},
		{"id": "chieu", "pos": Vector2(392, 196), "r": 20.0, "icon": "i_quat_tho", "key": "U", "cd": cd["chieu"] / 6.0},
		{"id": "an", "pos": Vector2(336, 246), "r": 18.0, "icon": "vp_com1", "key": "H", "cd": cd["an"] / 8.0, "n": str(int(v.minh.get("com", 3)))},
		{"id": "ve", "pos": Vector2(458, 20), "r": 16.0, "icon": "i_ve", "key": "B", "cd": 0.0, "ten": "Về phố", "mo": not yen()}]
	return ds

func trung(p: Vector2) -> String:
	for b in nut():
		if p.distance_to(b["pos"]) < b["r"] + 3.0:
			return b["id"]
	return ""

func bam(id: String) -> void:
	match id:
		"ne", "chieu", "an":
			if cd[id] > 0.0:
				return
			if id == "an" and (v.toi["hp"] >= v.toi["max"] or int(v.minh.get("com", 0)) < 1):
				return
			cd[id] = {"ne": 1.3, "chieu": 6.0, "an": 8.0}[id]
			if id == "ne":
				luot = 0.25
			v.gui(2, {"a": id, "g": h.angle()})
		"ve":
			if yen():
				v.gui(7, {})
			else:
				noi("Về vòng sáng quanh cổng mới ra được.", Color("#ff9a7a"))

func danh(huong: Vector2) -> void:
	if cd["danh"] > 0.0:
		return
	cd["danh"] = 0.42
	if huong == Vector2.ZERO:      # tu nham ke gan nhat
		var gan := 78.0
		huong = h
		for ds in [v.q, v.ng]:
			for k in ds:
				var d: Vector2 = ds[k]["p"] - v.toi["p"]
				if d.length() < gan:
					gan = d.length()
					huong = d
	h = huong.normalized() if huong != Vector2.ZERO else h
	v.gui(2, {"a": "danh", "g": h.angle()})

func _input(e: InputEvent) -> void:
	if game.overlay != self:
		return
	if e is InputEventKey:
		if e.pressed and not e.echo:
			match e.keycode:
				KEY_K, KEY_SPACE: bam("ne")
				KEY_U: bam("chieu")
				KEY_H: bam("an")
				KEY_B, KEY_ESCAPE: bam("ve")
		get_viewport().set_input_as_handled()
	elif e is InputEventScreenTouch:
		if e.pressed:
			var id := trung(e.position)
			if id != "":
				held[e.index] = id
				bam(id)
			elif game.hud.pad_on and e.position.x < 230.0 and stick_id < 0:
				stick_id = e.index
				stick_at = e.position
		else:
			held.erase(e.index)
			if e.index == stick_id:
				stick_id = -1
				stick = Vector2.ZERO
		get_viewport().set_input_as_handled()
	elif e is InputEventScreenDrag and e.index == stick_id:
		var d: Vector2 = (e.position - stick_at) / 34.0
		stick = Vector2.ZERO if d.length() < 0.16 else d.limit_length(1.0)
	elif e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			chuot = e.pressed and trung(e.position) == "" and not game.hud.pad_on
		elif e.button_index == MOUSE_BUTTON_RIGHT and e.pressed:
			bam("ne")
		get_viewport().set_input_as_handled()

# ---------- nhip ----------
func _process(dt0: float) -> void:
	if v.toi.is_empty() or game.overlay != self:
		return
	var dt := minf(dt0 / maxf(Engine.time_scale, 0.01), 0.1)
	t += dt
	for k in cd:
		cd[k] = maxf(0.0, cd[k] - dt)
	luot = maxf(0.0, luot - dt)
	troi = maxf(0.0, troi - dt)
	hieu.nhip(dt)
	if v.pho != null and not v.pho.get("xong", false):
		v.pho["het"] = maxf(0.0, float(v.pho["het"]) - dt)
	for x in v.hang:
		x["con"] = maxf(0.0, float(x["con"]) - dt)
	var go := Vector2(game._down(KEY_D, KEY_RIGHT) - game._down(KEY_A, KEY_LEFT), game._down(KEY_S, KEY_DOWN) - game._down(KEY_W, KEY_UP)) + stick + bot
	go = Vector2.ZERO if troi > 0.0 else go.limit_length(1.0)
	var a: Dictionary = v.toi
	di = go != Vector2.ZERO
	if di and cd["danh"] < 0.2:
		h = go.normalized()
	if luot > 0.0 and not di:
		go = h
	var toc: float = 112.0 * float(v.minh.get("toc", 1.0)) * (2.4 if luot > 0.0 else 1.0)
	var d := go * toc * dt
	if v.ma != "" and not chan(a["p"] + d):
		a["p"] += d
	elif v.ma != "" and not chan(a["p"] + Vector2(d.x, 0)):
		a["p"].x += d.x
	elif v.ma != "" and not chan(a["p"] + Vector2(0, d.y)):
		a["p"].y += d.y
	a["di"] = di
	a["h"] = _huong(h)
	if chuot:
		danh(get_viewport().get_mouse_position() + cam - a["p"])
	elif Input.is_physical_key_pressed(KEY_J) or held.values().has("danh"):
		danh(Vector2.ZERO)
	_gui_t += dt
	_yen += dt
	var x := [roundi(a["p"].x), roundi(a["p"].y), a["h"], 1 if di else 0]
	if _gui_t >= 0.1 and (x != _cu or _yen > 1.0):
		_gui_t = 0.0
		_yen = 0.0
		_cu = x
		v.gui(1, x)
	for ds in [v.ng, v.q]:
		for k in ds:
			var b: Dictionary = ds[k]
			var xa: float = b["p"].distance_to(b["toi"])
			if absf(b["toi"].x - b["p"].x) > 2.0:
				b["trai"] = b["toi"].x < b["p"].x
			b["p"] = b["toi"] if xa > 200.0 else b["p"].move_toward(b["toi"], maxf(30.0, xa * 9.0) * dt)
			b["chay"] = xa > 1.5
			b["ch"] = maxf(0.0, b["ch"] - dt)
	a["ch"] = maxf(0.0, a["ch"] - dt)
	for ds in [so_bay, vong, dong]:
		for y in ds.duplicate():
			y["t"] -= dt
			if y["t"] <= 0.0:
				ds.erase(y)
	var toi_da := Vector2(maxf(0.0, ban["w"] - 480.0), maxf(0.0, ban["h"] - 270.0))
	cam = (a["p"] - Vector2(240, 140)).clamp(Vector2.ZERO, toi_da).round()
	cam_ve = cam + hieu.lech()
	queue_redraw()

func _huong(d: Vector2) -> int:
	return (1 if d.x >= 0.0 else 3) if absf(d.x) > absf(d.y) * 0.8 else (0 if d.y > 0.0 else 2)

func su_kien(e: Array) -> void:
	if hieu.them(e):
		return
	match str(e[0]):
		"e":
			if int(e[1]) == v.toi["so"]:
				troi = float(e[2])
				so_bay.append({"p": v.toi["p"] + Vector2(0, -26), "s": "Bị trói!", "c": Color("#ff9a7a"), "t": 1.2})
		"r":
			if v.pho != null:
				v.pho.merge({"chang": int(e[1]), "con": int(e[2]), "het": float(e[3]), "xong": bool(e[4])}, true)
		"g": v.hang = e[1]
		"u":
			var a: Dictionary = v.ai(int(e[1]))
			if not a.is_empty():
				a["gui"] = bool(e[2])
		"m":
			if int(e[1]) == v.toi["so"]:
				game.sfx("goi")
				so_bay.append({"p": v.toi["p"] + Vector2(0, -34), "s": "Rương: " + game.DO.all[e[2]]["ten"], "c": game.DO.MAU[game.DO.all[e[2]]["cap"]], "t": 2.4})
		"q": v.q[int(e[1]["i"])] = v._quai(e[1])
		"mm":                      # co nguoi vao hay roi phong: mau boss doi theo so nguoi
			if v.q.has(int(e[1])):
				v.q[int(e[1])]["max"] = float(e[2])
		"d":
			var a: Dictionary = v.q.get(int(e[2]), {}) if e[1] == "q" else v.ai(int(e[2]))
			if a.is_empty():
				return
			if int(e[3]) == 0:
				return
			a["ch"] = 0.12
			var ta: bool = e[1] == "p" and int(e[2]) == v.toi["so"]
			if ta or int(e[5]) == v.toi["so"] or e[1] == "p":
				so_bay.append({"p": a["p"] + Vector2(randf_range(-6, 6), -18), "s": str(int(e[3])) + ("!" if int(e[4]) else ""), "c": Color("#ff6a5a") if ta else Color("#ffe14d") if int(e[4]) else Color.WHITE, "t": 0.8})
			if ta or int(e[5]) == v.toi["so"]:
				game.sfx("trung")
		"c":
			if v.q.has(int(e[1])):
				vong.append({"k": "no", "p": v.q[int(e[1])]["p"], "r": 20.0, "t": 0.3, "max": 0.3})
				v.q.erase(int(e[1]))
		"b": v.dat[int(e[1]["i"])] = e[1]
		"x":
			if v.dat.has(int(e[1])):
				if int(e[2]) == v.toi["so"]:
					var x: Dictionary = v.dat[int(e[1])]
					game.sfx("nhat")
					so_bay.append({"p": v.toi["p"] + Vector2(0, -26), "s": "Gùi Báu! Gánh về cổng!" if x["gui"] else "+%d xu" % int(x["xu"]) if x["id"] == "" else v._ten_mon(x), "c": Color("#ffd86a") if x["id"] == "" else game.DO.MAU[game.DO.all[x["id"]]["cap"]], "t": 1.4})
				v.dat.erase(int(e[1]))
		"w":
			if v.q.has(int(e[1])):
				vong.append({"k": "bao", "p": v.q[int(e[1])]["p"], "r": float(e[2]), "t": float(e[3]), "max": float(e[3])})
		"a":
			var a: Dictionary = v.ai(int(e[1]))
			if not a.is_empty():
				vong.append({"k": "quet" if int(e[3]) else "chem", "p": a["p"], "g": float(e[2]), "r": 84.0 if int(e[3]) else 46.0, "t": 0.18, "max": 0.18})
				if int(e[1]) == v.toi["so"]:
					game.sfx("chem")
		"n":
			var a: Dictionary = v.ai(int(e[1]))
			if not a.is_empty():
				a["ne"] = t + 0.4
		"h":
			var a: Dictionary = v.ai(int(e[1]))
			if not a.is_empty():
				so_bay.append({"p": a["p"] + Vector2(0, -22), "s": "Ăn cơm", "c": Color("#9ff0a8"), "t": 0.9})
		"l":
			var a: Dictionary = v.ai(int(e[1]))
			if not a.is_empty():
				a["cap"] = int(e[2])
				a["max"] = float(e[3])
				so_bay.append({"p": a["p"] + Vector2(0, -32), "s": "Lên cấp %d" % int(e[2]), "c": Color("#ffe14d"), "t": 1.5})

# ---------- ve ----------
func chu(p: Vector2, s: String, co: int, col: Color, giua := false) -> void:
	if giua:
		p.x -= game.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, co).x / 2.0
	draw_string_outline(game.font, p.round(), s, HORIZONTAL_ALIGNMENT_LEFT, -1, co, 4, Color(0.09, 0.07, 0.13, col.a))
	draw_string(game.font, p.round(), s, HORIZONTAL_ALIGNMENT_LEFT, -1, co, col)

func thanh(p: Vector2, w: float, x: float, col: Color, cao := 3.0) -> void:
	draw_rect(Rect2(p - Vector2.ONE, Vector2(w + 2, cao + 2)), Color(0.09, 0.07, 0.13, 0.8))
	draw_rect(Rect2(p, Vector2(w * clampf(x, 0.0, 1.0), cao)), col)

func _draw() -> void:
	if v.toi.is_empty():
		return
	var cong := Vector2(ban["start"][0], ban["start"][1])
	draw_set_transform(-cam_ve)
	draw_texture(nen, Vector2.ZERO)
	draw_circle(cong, v.lanh, Color(1.0, 0.95, 0.6, 0.10 + 0.03 * sin(t * 2.0)))
	draw_arc(cong, v.lanh, 0, TAU, 64, Color(1.0, 0.92, 0.55, 0.75), 1.5)
	for x in vong:
		if x["k"] == "bao":
			draw_circle(x["p"], x["r"], Color(1, 0.25, 0.15, 0.16))
			draw_circle(x["p"], x["r"] * (1.0 - x["t"] / x["max"]), Color(1, 0.25, 0.15, 0.28))
			draw_arc(x["p"], x["r"], 0, TAU, 32, Color(1, 0.4, 0.3, 0.9), 1.0)
	hieu.duoi(self)
	_nhin = hieu.vung.map(func(x: Dictionary) -> Vector2: return x["p"])
	for k in v.q:
		if v.q[k]["b"]:
			_nhin.append(v.q[k]["p"] + Vector2(0, -14))
	var khung := Rect2(cam, size).grow(50)
	var ds: Array = []
	for p in ban["props"]:
		var s: Dictionary = game.art.spr[p[0]]
		if khung.intersects(Rect2(p[1] - s["w"] / 2.0, p[2] - s["h"], s["w"], s["h"])):
			ds.append([float(p[2]), _ve_canh.bind(p)])
	for k in v.dat:
		if khung.has_point(Vector2(v.dat[k]["x"], v.dat[k]["y"])):
			ds.append([float(v.dat[k]["y"]) - 4.0, _ve_dat.bind(v.dat[k])])
	for k in v.q:
		if khung.has_point(v.q[k]["p"]):
			ds.append([v.q[k]["p"].y + 9.0, _ve_quai.bind(v.q[k])])
	for k in v.ng:
		if khung.has_point(v.ng[k]["p"]):
			ds.append([v.ng[k]["p"].y + 9.0, _ve_nguoi.bind(v.ng[k])])
	ds.append([v.toi["p"].y + 9.0, _ve_nguoi.bind(v.toi)])
	ds.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for x in ds:
		x[1].call()
	for x in vong:
		var al: float = x["t"] / x["max"]
		if x["k"] == "chem":
			draw_arc(x["p"], x["r"] * (1.05 - 0.35 * al), x["g"] - 1.05, x["g"] + 1.05, 16, Color(1, 1, 0.9, al), 4.0)
		elif x["k"] in ["quet", "no"]:
			draw_arc(x["p"], x["r"] * (1.1 - 0.7 * al), 0, TAU, 40, Color(1, 0.85, 0.45, al), 4.0)
	hieu.tren(self)
	for k in v.ng:
		_ten(v.ng[k])
	for k in v.q:
		var a: Dictionary = v.q[k]
		if a["b"] == 2 and v.pho != null:
			continue                       # boss pho ban: thanh mau to o tren man
		if a["b"] or a["hp"] < a["max"]:
			var w := 60.0 if a["b"] else 22.0
			var y: float = a["p"].y - cao_quai(a) + 2.0
			thanh(Vector2(a["p"].x - w / 2.0, y), w, a["hp"] / a["max"], Color("#e0573f"))
			chu(Vector2(a["p"].x, y - 4.0), "%s  C%d" % [a["ten"], a["cap"]] if a["b"] else "C%d" % a["cap"], 8, Color("#ffb08a") if a["b"] else Color("#e8dcc8"), true)
	for x in so_bay:
		var al2: float = minf(1.0, x["t"] * 3.0)
		chu(duoi_bang(x["p"] - Vector2(0, (1.0 - x["t"]) * 16.0), 76.0), x["s"], 9, Color(x["c"], al2), true)
	draw_set_transform(Vector2.ZERO)
	_ve_giao_dien(cong)

func _ve_canh(p: Array) -> void:
	var s: Dictionary = game.art.spr[p[0]]
	var a: Vector2 = v.toi["p"]
	var o := Rect2(p[1] - s["w"] / 2.0, p[2] - s["h"], s["w"], s["h"])
	var che: bool = s["h"] > 30 and a.y + 9.0 < p[2] and o.grow(10).has_point(a)
	if s["h"] > 30 and not che:                # canh che boss, che vong bao thi cung mo di
		for b in _nhin:
			if b.y + 9.0 < p[2] and o.grow(26).has_point(b):
				che = true
				break
	var col := Color(1, 1, 1, 0.32 if che else 1.0)
	var dua: bool = game.canh.cay(self, p[0], Vector2(p[1], p[2]) - cam_ve, col)
	draw_set_transform(-cam_ve)            # canh.cay tra goc ve 0: dat lai theo camera
	if not dua:
		game.art.draw(self, p[0], Vector2(p[1], p[2]), 0, 0, false, false, 1.0, col)

func _ve_dat(x: Dictionary) -> void:
	var p := Vector2(x["x"], x["y"])
	var n: String = "i_gui" if x["gui"] else "vl_xu" if x["id"] == "" else "vp_" + x["id"]
	var col: Color = Color("#ffd86a") if x["id"] == "" else game.DO.MAU[game.DO.all[x["id"]]["cap"]]
	draw_circle(p, 9.0, Color(col, 0.25 + 0.12 * sin(t * 4.0)))
	game.art.draw(self, n, p + Vector2(0, 7.0 + sin(t * 3.0 + p.x)), 0, 0, false, false, 1.0 if x["gui"] else 0.75)

func cao_quai(a: Dictionary) -> float:
	return float(game.art.spr[a["k"]]["h"]) * a["to"]

func sao(p: Vector2, r: float, col: Color) -> void:
	draw_line(p - Vector2(r, 0), p + Vector2(r, 0), col, 1.6)
	draw_line(p - Vector2(0, r), p + Vector2(0, r), col, 1.6)

func _ve_quai(a: Dictionary) -> void:
	var k: float = a["to"]
	var p: Vector2 = a["p"].round()
	game.shadow(self, p + Vector2(0, 8), k * maxf(1.0, float(game.art.spr[a["k"]]["w"]) / 34.0))
	var mau := Color(0.42, 0.30, 0.72, 0.94) if a["bong"] else Color.WHITE
	if a["tt"].has("bien"):
		mau.a = 0.12
	elif a["tt"].has("doi"):
		mau = Color(1.0, 0.5, 0.45)
	var hang := 1 if int(game.art.spr[a["k"]].get("r", 1)) > 1 else 0
	game.art.draw(self, a["k"], p + Vector2(0, 10), int(t * (8.0 if a["chay"] else 3.0)) if a.has("chay") else 0, hang, a["trai"], a["ch"] > 0.0, k, mau)

func _ve_nguoi(a: Dictionary) -> void:
	var p: Vector2 = a["p"].round()
	var hd: int = a["h"]
	game.shadow(self, p + Vector2(0, 9), 0.9)
	if a == v.toi:
		draw_arc(p + Vector2(0, 9), 11.0, 0, TAU, 24, Color(0.6, 1, 0.65, 0.7), 1.0)
	elif v.dong_doi(a):
		draw_arc(p + Vector2(0, 9), 11.0, 0, TAU, 24, Color(v.m.to.NUOC, 0.6), 1.0)
	var mau := Color(1, 1, 1, 0.5) if a["ne"] > t else (Color(1, 0.55, 0.5) if a["ch"] > 0.0 else Color.WHITE)
	game.art.draw(self, game.nv.hinh_cua(a["nv"]), p + Vector2(0, 11), int(t * 9.0) % 4 if a["di"] or a.get("chay", false) else 0, 0 if hd == 0 else (2 if hd == 2 else 1), hd == 3, false, 1.0, mau)

func duoi_bang(p: Vector2, cach := 64.0) -> Vector2:      # chu bay tren dau boss dung sat mep tren thi ha xuong duoi bang giua man
	if v.pho != null and absf(p.x - cam.x - 240.0) < 130.0:
		p.y = maxf(p.y, cam.y + cach)
	return p

func _ten(a: Dictionary) -> void:
	if a["gui"]:
		game.art.draw(self, "i_gui", a["p"] + Vector2(0, -24.0 + sin(t * 5.0)), 0)
	var p: Vector2 = a["p"] + Vector2(0, -20.0 - (float(game.art.spr[game.nv.hinh_cua(a["nv"])]["h"]) - 28.0))
	thanh(p - Vector2(14, 0), 28.0, a["hp"] / maxf(1.0, a["max"]), Color("#e0573f"))
	chu(p - Vector2(0, 4), "%s%s  C%d%s" % ["[%s] " % a["tl"] if a["tl"] != "" else "", a["ten"], a["cap"], "  hạ %d" % a["chuoi"] if a["chuoi"] >= 3 else ""], 8, Color("#ff7a5a") if a["chuoi"] >= 3 else v.m.to.NUOC if v.dong_doi(a) else Color("#9ff0a8") if a["tl"] != "" and a["tl"] == v.toi["tl"] else Color.WHITE, true)

func _mui(noi_do: Vector2, s: String, col: Color) -> void:      # mui ten chi cho ngoai man hinh
	var d: Vector2 = noi_do - v.toi["p"]
	if Rect2(cam, size).grow(-24).has_point(noi_do):
		return
	var g := d.normalized()
	var p := Vector2(240, 135) + g * minf(195.0 / maxf(absf(g.x), 0.01), 82.0 / maxf(absf(g.y), 0.01))
	draw_colored_polygon(PackedVector2Array([p + g * 9.0, p + g.orthogonal() * 5.0, p - g.orthogonal() * 5.0]), col)
	chu(p - g * 10.0 + Vector2(0, 3), s, 8, col, true)

func _ve_pho() -> void:            # chang, mang, gio con lai, thanh mau boss
	var p: Dictionary = v.pho
	var s := "Phòng %s   Chặng %d/3   %d:%02d   Mạng %d" % [v.ma_phong, int(p["chang"]) + 1, int(p["het"]) / 60, int(p["het"]) % 60, int(v.minh.get("mang", 3))]
	chu(Vector2(240, 25), "Xong rồi! Sắp về phố..." if p["xong"] else s, 8, Color("#ffe9a8"), true)
	for k in v.q:
		var a: Dictionary = v.q[k]
		if a["bo"]:
			thanh(Vector2(165, 30), 150.0, a["hp"] / a["max"], Color("#ff9a3a") if a["tt"].has("ho") else Color("#d8402f"), 7.0)
			chu(Vector2(240, 47), "%s   %d%%" % [a["ten"], ceili(100.0 * a["hp"] / a["max"])], 9, Color.WHITE, true)
			return
	if not p["xong"]:
		chu(Vector2(240, 40), "Còn %d quái" % int(p["con"]) if int(p["con"]) > 0 else "Boss sắp ra!", 10, Color("#ffb08a"), true)
		var c: Array = p["cho"][int(p["chang"])]
		_mui(Vector2(float(c[0]), float(c[1])), "Đi hướng này", Color("#ff8a5a"))

func _ve_dong_doi() -> void:       # ten, thanh mau ben trai; ai o ngoai man thi co mui ten
	var ds: Array = v.ng.values().filter(v.dong_doi)
	if ds.is_empty():
		return
	var y := 124.0
	draw_rect(Rect2(4, y, 128, 13.0 * ds.size() + 3.0), Color(0.09, 0.07, 0.13, 0.55))
	for a in ds:
		var f: float = clampf(a["hp"] / maxf(1.0, a["max"]), 0.0, 1.0)
		var s: String = a["ten"]
		while s != "" and game.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x > 66.0:
			s = s.left(-1)
		chu(Vector2(8, y + 11), s, 8, v.m.to.NUOC if f > 0.3 else Color("#ff9a7a"))
		thanh(Vector2(78, y + 5), 50.0, f, Color("#7fd86a") if f > 0.3 else Color("#e0573f"), 5.0)
		y += 13.0
		if not a["gui"]:           # nguoi ganh Gui Bau da co mui ten rieng
			_mui(a["p"], s, v.m.to.NUOC)

func _ve_hang() -> void:           # hang boss tren map PK: con nao dang o hang, con nao may giay nua
	var y := 52.0
	for x in v.hang:
		var ten: String = v.ten_quai(str(x["k"]))
		var ra: bool = float(x["con"]) <= 0.0
		chu(Vector2(476 - game.font.get_string_size(ten, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x - 32, y), ten, 8, Color("#ff9a7a") if ra else Color("#c8bca4"))
		chu(Vector2(448, y), "đang ở" if ra else "%d:%02d" % [int(x["con"]) / 60, int(x["con"]) % 60], 8, Color("#ff9a7a") if ra else Color.WHITE)
		y += 11.0

func _ve_giao_dien(cong: Vector2) -> void:
	var mi: Dictionary = v.minh
	draw_rect(Rect2(4, 4, 150, 40), Color(0.09, 0.07, 0.13, 0.7))
	thanh(Vector2(8, 8), 140.0, v.toi["hp"] / maxf(1.0, v.toi["max"]), Color("#e0573f"), 8.0)
	chu(Vector2(78, 16), "%d/%d" % [int(maxf(0.0, v.toi["hp"])), int(v.toi["max"])], 8, Color.WHITE, true)
	thanh(Vector2(8, 20), 140.0, float(mi.get("exp", 0)) / maxf(1.0, float(mi.get("can", 1))), Color("#6fb8f0"), 3.0)
	chu(Vector2(8, 38), "Cấp %d    %s xu    Túi %d/16" % [int(mi.get("cap", v.toi["cap"])), game.bht.cham(int(mi.get("xu", 0))), mi.get("tui", []).size()], 8, Color("#ffe9a8"))
	var i := 0
	for x in mi.get("tui", []).slice(-8):
		draw_texture_rect(game.art.spr["vp_" + x["id"]]["tex"], Rect2(5 + i * 18, 47, 16, 16), false)
		i += 1
	if v.pho != null:              # nen toi cho cum chu o giua tren: ten chieu, hinh boss khong lan vao
		draw_rect(Rect2(160, 3, 160, 48), Color(0.09, 0.07, 0.13, 0.62))
	chu(Vector2(240, 14), v.vung()["ten"] + ("  ·  PK" if v.vung()["pk"] else "") + "  ·  %d người" % (v.ng.size() + 1), 9, Color("#ff9a7a") if v.vung()["pk"] else Color("#ffd86a"), true)
	if yen() and v.vung()["pk"]:
		chu(Vector2(240, 26), "Chỗ yên", 8, Color("#9ff0a8"), true)
	if float(mi.get("ve", 0)) > 0.0:
		chu(Vector2(240, 100), "Đang về phố, đứng yên nhé...", 11, Color("#9ff0a8"), true)
	if v.ma == "" or not v.m.song:
		chu(Vector2(240, 120), "Mất mạng, đang nối lại...", 11, Color("#ff9a7a"), true)
	_mui(cong, "Cổng", Color("#ffe98a"))
	if v.pho != null:
		_ve_pho()
	_ve_hang()
	_ve_dong_doi()
	for k in v.ng:
		if v.ng[k]["gui"]:
			_mui(v.ng[k]["p"], "Gùi Báu", Color("#ffd86a"))
	for k in v.q:
		if v.q[k]["b"] and v.q[k]["b"] != 2 or v.q[k]["bo"]:
			_mui(v.q[k]["p"], "Boss", Color("#ff8a5a"))
	var y := 78.0
	for x in dong:
		chu(Vector2(8, y), x["s"], 9, Color(x["c"], minf(1.0, x["t"])))
		y += 12.0
	if stick_id >= 0:
		draw_circle(stick_at, 34.0, Color(1, 1, 1, 0.12))
		draw_circle(stick_at + stick * 34.0, 14.0, Color(1, 1, 1, 0.35))
	elif game.hud.pad_on:
		draw_arc(Vector2(70, 205), 34.0, 0, TAU, 32, Color(1, 1, 1, 0.25), 2.0)
	for b in nut():
		var mo: bool = b.get("mo", false)
		draw_circle(b["pos"], b["r"], Color(0.09, 0.07, 0.13, 0.4 if mo else 0.7))
		draw_arc(b["pos"], b["r"], 0, TAU, 32, Color(1, 0.9, 0.6, 0.3 if mo else 0.8), 1.5)
		draw_texture_rect(game.art.spr[b["icon"]]["tex"], Rect2(b["pos"] - Vector2(11, 11), Vector2(22, 22)), false, Color(1, 1, 1, 0.4 if mo or b["cd"] > 0.0 else 1.0))
		if b["cd"] > 0.0:
			draw_arc(b["pos"], b["r"] - 2.0, -PI / 2.0, -PI / 2.0 + TAU * b["cd"], 32, Color(1, 1, 1, 0.6), 3.0)
		if b.has("n"):
			chu(b["pos"] + Vector2(b["r"] * 0.5, b["r"]), b["n"], 9, Color.WHITE)
		if b.has("ten"):
			chu(b["pos"] + Vector2(0, b["r"] + 9.0), b["ten"], 8, Color(1, 0.92, 0.7, 0.5 if mo else 1.0), true)
		elif not game.hud.pad_on:
			chu(b["pos"] + Vector2(-b["r"], -b["r"] * 0.6), b["key"], 8, Color("#ffe9a8"))
