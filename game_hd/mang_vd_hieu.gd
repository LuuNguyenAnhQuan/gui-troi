extends RefCounted
# Ve chieu cua boss Vung Du va pho ban: vong bao duoi dat, no khi trung, vung chay lai, hao quang quanh boss.
# May chu chi gui hinh dang va gio (index.js: vdHien); mau, hat bay va rung man deu tinh o day.

const DO_BAO := Color("#ff4a34")
const MAU := {"kim": Color("#ffe27a"), "moc": Color("#8fd45a"), "thuy": Color("#62c8f0"), "hoa": Color("#ff8a3c"), "tho": Color("#d0a068")}
const HAT_TOI_DA := 280
static var nhe := false             # muc hinh nhe: con mot phan ba so hat, vong bao don van du
var san                            # mang_vd_san.gd
var vung: Array = []               # vung sap no
var chay: Array = []               # vung con chay duoi dat
var hat: Array = []
var ten_chieu: Array = []          # ten chieu hien tren dau boss
var rung := 0.0
var t := 0.0

func he_gan(p: Vector2) -> String:            # mot luc chi mot boss gan do: lay he cua no
	var he := "hoa"
	var gan := 1e9
	for k in san.v.q:
		var a: Dictionary = san.v.q[k]
		if a["he"] != "" and a["p"].distance_to(p) < gan:
			gan = a["p"].distance_to(p)
			he = a["he"]
	return he

func them(e: Array) -> bool:       # tra ve true neu la su kien cua boss
	var kd := str(e[0])
	if kd in ["v", "o", "t", "k", "z", "p"]:
		var p := Vector2(float(e[1]), float(e[2]))
		var x := {"kd": kd, "p": p, "he": he_gan(p)}
		match kd:
			"v": x.merge({"r": float(e[3]), "t": float(e[4])})
			"o": x.merge({"r1": float(e[3]), "r": float(e[4]), "t": float(e[5])})
			"t": x.merge({"g": float(e[3]), "dai": float(e[4]), "rong": float(e[5]), "t": float(e[6])})
			"k": x.merge({"r": float(e[3]), "g": float(e[4]), "nua": float(e[5]), "t": float(e[6])})
			"z": x.merge({"r": float(e[3]), "an": e[4].map(func(a: Array) -> Array: return [Vector2(float(a[0]), float(a[1])), float(a[2])]), "t": float(e[5])})
			"p": x.merge({"r": float(e[3]), "t": float(e[4])})
		x["max"] = x["t"]
		(chay if kd == "p" else vung).append(x)
		return true
	var a: Dictionary = san.v.q.get(int(e[1]), {}) if e.size() > 1 and typeof(e[1]) == TYPE_FLOAT else {}
	match kd:
		"f":
			if not a.is_empty():
				ten_chieu = ten_chieu.filter(func(x: Dictionary) -> bool: return x["a"] != a)
				ten_chieu.append({"a": a, "s": str(e[2]), "t": 1.6})
			return true
		"y":
			if not a.is_empty():
				_trang_thai(a, str(e[2]), float(e[3]))
			return true
		"i":
			if not a.is_empty():
				a["k"] = "phamnhan"
				_no_tron(a["p"], 60.0, a["he"], 40)
				rung = 0.5
			return true
	return false

func _trang_thai(a: Dictionary, k: String, giay: float) -> void:
	var loi := {"ne": "Né!", "ho": "HỞ! Đánh mau!", "khien": "Phá khiên!", "vo": "Khiên nổ!", "hoi": "Đang hồi máu, ngắt đi!", "song": "Nó dậy lại!", "doi": "Dội đòn, ngưng tay!", "hut": "Chạy ngược ra!"}
	if loi.has(k):
		san.so_bay.append({"p": a["p"] + Vector2(0, -float(san.cao_quai(a)) - 14.0), "s": loi[k], "c": Color("#9ff0a8") if k in ["ho", "hoi", "khien"] else Color("#ffd86a"), "t": 1.3})
	if k == "vo" or k == "ho":
		a["tt"].erase("khien")
	if k == "ho":
		a["tt"].erase("hoi")
	if giay > 0.0:
		a["tt"][k] = t + giay
	if k in ["bien", "vo", "song"]:
		_no_tron(a["p"], 30.0, a["he"], 16)

func nhip(dt: float) -> void:
	t += dt
	rung = maxf(0.0, rung - dt * 1.6)
	for x in vung.duplicate():
		x["t"] -= dt
		if x["t"] <= 0.0:
			vung.erase(x)
			_no(x)
	for x in chay.duplicate():
		x["t"] -= dt
		if x["t"] <= 0.0:
			chay.erase(x)
		elif randf() < dt * 14.0:
			_hat(x["p"] + Vector2.from_angle(randf() * TAU) * sqrt(randf()) * x["r"], x["he"], 0.7)
	for x in ten_chieu.duplicate():
		x["t"] -= dt
		if x["t"] <= 0.0:
			ten_chieu.erase(x)
	for k in san.v.q:
		var a: Dictionary = san.v.q[k]
		for s in a["tt"].keys():
			if a["tt"][s] < t:
				a["tt"].erase(s)
		if a["tt"].has("hut"):
			var g := randf() * TAU
			hat.append({"p": a["p"] + Vector2.from_angle(g) * 120.0, "v": -Vector2.from_angle(g + 0.5) * 150.0, "t": 0.7, "max": 0.7, "he": a["he"], "s": 1.0})
		if a["bong"] and randf() < dt * 12.0:
			hat.append({"p": a["p"] + Vector2(randf_range(-14, 14), randf_range(-30, 8)), "v": Vector2(0, -22), "t": 0.7, "max": 0.7, "he": "bong", "s": 1.4})
	for x in hat:
		x["t"] -= dt
		x["p"] += x["v"] * dt
		x["v"] *= 1.0 - minf(1.0, dt * 2.5)
	hat = hat.filter(func(x: Dictionary) -> bool: return x["t"] > 0.0)

func _hat(p: Vector2, he: String, s := 1.0) -> void:
	if hat.size() >= (HAT_TOI_DA / 3 if nhe else HAT_TOI_DA):
		return
	var len := randf_range(0.35, 0.8)
	var d := Vector2.from_angle(randf() * TAU) * randf_range(10.0, 60.0)
	match he:
		"hoa": d = Vector2(d.x * 0.4, -randf_range(20.0, 70.0))
		"thuy": d = Vector2(d.x * 0.7, -randf_range(10.0, 45.0))
		"tho": d *= 1.3
	hat.append({"p": p, "v": d, "t": len, "max": len, "he": he, "s": s * randf_range(0.7, 1.3)})

func _no_tron(p: Vector2, r: float, he: String, n: int) -> void:
	for i in n:
		_hat(p + Vector2.from_angle(randf() * TAU) * sqrt(randf()) * r, he)

func _no(x: Dictionary) -> void:
	var p: Vector2 = x["p"]
	match x["kd"]:
		"v": _no_tron(p, x["r"], x["he"], int(x["r"] * 0.5))
		"o":
			for i in 34:
				_hat(p + Vector2.from_angle(randf() * TAU) * randf_range(x["r1"], x["r"]), x["he"])
		"t":
			for i in int(x["dai"] / 9.0):
				_hat(p + Vector2.from_angle(x["g"]) * randf() * x["dai"] + Vector2.from_angle(x["g"] + PI / 2.0) * randf_range(-1, 1) * x["rong"], x["he"])
		"k":
			for i in 26:
				_hat(p + Vector2.from_angle(x["g"] + randf_range(-1, 1) * x["nua"]) * sqrt(randf()) * x["r"], x["he"])
		"z": _no_tron(p, x["r"], x["he"], 90)
	x["no"] = 0.22
	san.vong.append({"k": "chop", "x": x, "t": 0.22, "max": 0.22, "p": p})
	if san.v.toi["p"].distance_to(p) < 260.0:
		rung = maxf(rung, 0.6 if x["kd"] == "z" else 0.28)

func lech() -> Vector2:            # rung man hinh
	return Vector2(sin(t * 71.0), cos(t * 93.0)) * rung * 5.0 if rung > 0.0 else Vector2.ZERO

# ---------- hinh ----------
func _quat(c: CanvasItem, p: Vector2, g: float, nua: float, r: float, col: Color) -> void:
	var ds := PackedVector2Array([p])
	for i in 17:
		ds.append(p + Vector2.from_angle(g - nua + nua * 2.0 * i / 16.0) * r)
	c.draw_colored_polygon(ds, col)

func _vach(p: Vector2, g: float, dai: float, rong: float) -> PackedVector2Array:
	var d := Vector2.from_angle(g)
	var n := d.orthogonal() * rong
	return PackedVector2Array([p + n, p + d * dai + n, p + d * dai - n, p - n])

func _hinh(c: CanvasItem, x: Dictionary, k: float, col: Color) -> void:      # to kin hinh, k: phan da day 0..1
	match x["kd"]:
		"v": c.draw_circle(x["p"], x["r"] * k, col)
		"o": c.draw_arc(x["p"], (x["r1"] + x["r"]) / 2.0, 0, TAU, 56, col, (x["r"] - x["r1"]) * k)
		"t": c.draw_colored_polygon(_vach(x["p"], x["g"], maxf(1.0, x["dai"] * k), x["rong"]), col)
		"k": _quat(c, x["p"], x["g"], x["nua"], maxf(1.0, x["r"] * k), col)
		"z": c.draw_circle(x["p"], x["r"], Color(col, col.a * k))

func _vien(c: CanvasItem, x: Dictionary, col: Color) -> void:
	match x["kd"]:
		"v", "z": c.draw_arc(x["p"], x["r"], 0, TAU, 48, col, 1.6)
		"o":
			c.draw_arc(x["p"], x["r1"], 0, TAU, 40, col, 1.4)
			c.draw_arc(x["p"], x["r"], 0, TAU, 56, col, 1.4)
		"t":
			var ds := _vach(x["p"], x["g"], x["dai"], x["rong"])
			c.draw_line(ds[0], ds[1], col, 1.3)
			c.draw_line(ds[3], ds[2], col, 1.3)
			c.draw_line(ds[1], ds[2], col, 1.3)
		"k":
			c.draw_arc(x["p"], x["r"], x["g"] - x["nua"], x["g"] + x["nua"], 24, col, 1.6)
			for s in [-1, 1]:
				c.draw_line(x["p"], x["p"] + Vector2.from_angle(x["g"] + s * x["nua"]) * x["r"], col, 1.3)

func duoi(c: CanvasItem) -> void:             # truoc khi ve nguoi
	for x in chay:
		var he: Color = MAU.get(x["he"], DO_BAO)
		var al: float = minf(1.0, x["t"])
		c.draw_circle(x["p"], x["r"], Color(he.darkened(0.25), 0.34 * al))
		c.draw_circle(x["p"], x["r"] * (0.62 + 0.08 * sin(t * 6.0 + x["p"].x)), Color(he, 0.28 * al))
		c.draw_arc(x["p"], x["r"], 0, TAU, 32, Color(DO_BAO, 0.85 * al), 1.3)
	for x in vung:
		var k: float = clampf(1.0 - x["t"] / x["max"], 0.0, 1.0)
		var he: Color = MAU.get(x["he"], DO_BAO)
		_hinh(c, x, 1.0, Color(DO_BAO, 0.17 + (0.25 if x["t"] < 0.15 else 0.0)))
		_hinh(c, x, k, Color(DO_BAO.lerp(he, 0.45), 0.30))
		_vien(c, x, Color(DO_BAO.lerp(he, 0.25), 0.95))
		if x["kd"] == "z":
			for q in x["an"]:
				c.draw_circle(q[0], q[1], Color(0.3, 0.85, 0.45, 0.6))
				c.draw_arc(q[0], q[1], 0, TAU, 30, Color("#b4ffbc"), 2.2)
				c.draw_arc(q[0], q[1] + 4.0 + 3.0 * sin(t * 8.0), 0, TAU, 30, Color("#b4ffbc", 0.6), 1.2)
	for x in san.vong:
		if x["k"] == "chop":
			var al: float = x["t"] / x["max"]
			_hinh(c, x["x"], 1.0, Color(Color(MAU.get(x["x"]["he"], DO_BAO)).lightened(0.45), 0.75 * al))
	for k in san.v.q:
		_quanh(c, san.v.q[k])

func _quanh(c: CanvasItem, a: Dictionary) -> void:      # hao quang duoi chan boss
	if a["b"] < 1:
		return
	var col: Color = MAU.get(a["he"], Color("#e0573f"))
	var r: float = 13.0 + 7.0 * a["b"]
	var p: Vector2 = a["p"] + Vector2(0, 8)
	c.draw_set_transform(p - san.cam_ve, 0.0, Vector2(1.0, 0.5))
	c.draw_circle(Vector2.ZERO, r, Color(col, 0.16))
	for i in 3:
		c.draw_arc(Vector2.ZERO, r, t * 1.3 + i * TAU / 3.0, t * 1.3 + i * TAU / 3.0 + 1.3, 12, Color(col, 0.85), 2.0)
	if a["tt"].has("doi"):
		c.draw_circle(Vector2.ZERO, r + 6.0, Color(1, 0.15, 0.1, 0.35 + 0.2 * sin(t * 14.0)))
	c.draw_set_transform(-san.cam_ve)

func tren(c: CanvasItem) -> void:             # sau khi ve nguoi
	for k in san.v.q:
		var a: Dictionary = san.v.q[k]
		var cao: float = san.cao_quai(a)
		var giua: Vector2 = a["p"] + Vector2(0, 8.0 - cao * 0.45)
		if a["tt"].has("khien"):
			var r := cao * 0.62
			c.draw_circle(giua, r, Color(0.55, 0.8, 1.0, 0.20 + 0.06 * sin(t * 7.0)))
			c.draw_arc(giua, r, 0, TAU, 40, Color("#c8ecff"), 2.0)
			c.draw_arc(giua, r + 4.0, -PI / 2.0, -PI / 2.0 + TAU * clampf((a["tt"]["khien"] - t) / 6.0, 0.0, 1.0), 40, DO_BAO, 2.0)
		if a["tt"].has("hoi"):
			for i in 4:
				var y := fmod(t * 26.0 + i * 13.0, 52.0)
				var q: Vector2 = a["p"] + Vector2(-20.0 + i * 13.0, 6.0 - y)
				c.draw_rect(Rect2(q - Vector2(1, 4), Vector2(3, 9)), Color(0.45, 1, 0.5, 1.0 - y / 52.0))
				c.draw_rect(Rect2(q - Vector2(4, 1), Vector2(9, 3)), Color(0.45, 1, 0.5, 1.0 - y / 52.0))
		if a["tt"].has("ho"):
			for i in 3:
				var g := t * 4.0 + i * TAU / 3.0
				san.sao(a["p"] + Vector2(cos(g) * 16.0, -cao + 6.0 + sin(g) * 4.0), 4.0, Color("#ffe14d"))
	for x in hat:
		var al: float = clampf(x["t"] / x["max"] * 1.6, 0.0, 1.0)
		var p: Vector2 = x["p"]
		var s: float = x["s"]
		match x["he"]:
			"hoa":
				var w := 4.0 * s * al + 1.0
				c.draw_colored_polygon(PackedVector2Array([p + Vector2(-w, w), p + Vector2(0, -w * 2.0), p + Vector2(w, w)]), Color("#ff6a2a", al))
				c.draw_rect(Rect2(p - Vector2(1, 1), Vector2(2, 3)), Color("#fff0a0", al))
			"thuy":
				c.draw_circle(p, 2.2 * s, Color("#8fe0ff", al))
				c.draw_rect(Rect2(p - Vector2(1, 2), Vector2(1, 1)), Color(1, 1, 1, al))
			"moc":
				var d := Vector2.from_angle(p.x * 0.3 + t * 5.0) * 4.0 * s
				c.draw_colored_polygon(PackedVector2Array([p - d, p + d.orthogonal() * 0.45, p + d, p - d.orthogonal() * 0.45]), Color("#9be060", al))
			"kim":
				c.draw_line(p, p + x["v"].normalized() * 7.0 * s, Color("#fff2b0", al), 1.4)
			"bong":
				c.draw_circle(p, 3.0 * s, Color(0.42, 0.24, 0.7, 0.55 * al))
			_:
				var w := 3.0 * s
				c.draw_rect(Rect2(p - Vector2(w, w) / 2.0, Vector2(w, w)), Color("#c89a62", al))
				c.draw_rect(Rect2(p - Vector2(w, w) / 2.0, Vector2(w, 1)), Color("#f0d0a0", al))
	for x in ten_chieu:
		var a: Dictionary = x["a"]
		var al: float = minf(1.0, x["t"] * 2.0)
		san.chu(san.duoi_bang(a["p"] + Vector2(0, -san.cao_quai(a) - 28.0)), x["s"], 10, Color(Color(MAU.get(a["he"], Color.WHITE)).lightened(0.35), al), true)
