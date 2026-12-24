extends RefCounted
# Ve don danh, boss vung san va vat tren ban do san. s = san_boss.gd, c = arena.

func _mau(s) -> Color:
	return s.a.MAU_HE[s.bo(s.a.job["id"])["he"]]

func _quat(c: CanvasItem, p: Vector2, g: float, mo: float, r: float, col: Color) -> void:
	var ds: PackedVector2Array = [p]
	for i in 15:
		ds.append(p + Vector2.from_angle(g - mo + mo * 2.0 * i / 14.0) * r)
	c.draw_colored_polygon(ds, col)

func _dai(c: CanvasItem, p: Vector2, q: Vector2, w: float, col: Color) -> void:
	c.draw_line(p, q, col, w * 2.0)
	c.draw_circle(p, w, col)
	c.draw_circle(q, w, col)

# phan nam duoi dat: vung bao, vung lua, tuong song
func duoi(s) -> void:
	var c: CanvasItem = s.a
	var he := _mau(s)
	for v in s.ds:
		if v["cho"] > 0.0:
			continue
		var bao: bool = v["bao"] > 0.0
		var k: float = 1.0 - v["bao"] / v["bao0"] if v["bao0"] > 0.0 else 1.0
		var do_ := Color(s.DO_BAO, 0.20)
		var day := Color(s.DO_BAO, 0.22 + 0.2 * k)
		var chop: float = 0.55 if bao and v["bao"] < 0.18 else 0.0
		var no := Color(he.lightened(0.3), 0.75)
		match v["k"]:
			"vach":
				if bao:
					_dai(c, v["a"], v["b"], v["w"], Color(do_, 0.24 + chop))
					var n: Vector2 = (Vector2(v["b"]) - Vector2(v["a"])).normalized().orthogonal() * v["w"]
					c.draw_line(v["a"] + n, v["b"] + n, s.DO_BAO, 1.2)
					c.draw_line(v["a"] - n, v["b"] - n, s.DO_BAO, 1.2)
					_dai(c, v["a"], Vector2(v["a"]).lerp(v["b"], k), v["w"] * 0.5, day)
				elif v["dmg"] > 0.0:
					_vach_no(s, v, no)
			"tron":
				if bao:
					c.draw_circle(v["p"], v["r"], Color(do_, 0.22 + chop))
					c.draw_circle(v["p"], v["r"] * k, day)
					c.draw_arc(v["p"], v["r"], 0, TAU, 32, s.DO_BAO, 1.6)
				elif v["t0"] > 0.5:
					_vung(s, v)
				else:
					c.draw_circle(v["p"], v["r"], no)
			"vanh":
				var col := Color(do_, 0.24 + chop) if bao else no
				c.draw_arc(v["p"], (v["r0"] + v["r1"]) / 2.0, 0, TAU, 48, col, v["r1"] - v["r0"])
				c.draw_arc(v["p"], v["r1"], 0, TAU, 48, s.DO_BAO, 1.6)
				c.draw_arc(v["p"], v["r0"], 0, TAU, 32, s.DO_BAO, 1.6)
			"quat":
				_quat(c, v["p"], v["g"], v["goc"], v["r"], Color(do_, 0.26 + chop) if bao else no)
				if bao:
					_quat(c, v["p"], v["g"], v["goc"], v["r"] * k, day)
					c.draw_arc(v["p"], v["r"], v["g"] - v["goc"], v["g"] + v["goc"], 20, s.DO_BAO, 1.6)
				else:
					for i in 3:
						c.draw_arc(v["p"], v["r"] * (0.5 + 0.2 * i), v["g"] - v["goc"] * 0.9, v["g"] + v["goc"] * 0.9, 16, Color.WHITE, 2.5)
			"khe":
				_quat(c, v["p"], v["g"], v["mo"], 230.0, Color(0.5, 1, 0.6, 0.16))
			"san":
				var r: Rect2 = c.ROOM
				if bao:
					c.draw_rect(r, Color(s.DO_BAO, 0.10 + 0.14 * k + chop * 0.4))
				else:
					c.draw_rect(r, Color(he, 0.5))
				for q in v["an"]:
					c.draw_circle(q, v["r"], Color(0.35, 0.85, 0.45, 0.55))
					c.draw_arc(q, v["r"], 0, TAU, 30, Color("#a8ffb0"), 2.2)
					c.draw_arc(q, v["r"] + 5.0 + 3.0 * sin(s.a.clock * 8.0), 0, TAU, 30, Color("#a8ffb0", 0.5), 1.2)
				if not bao or v["bao"] < 0.12:
					_gai(s, v)
			"o":
				var r: Rect2 = c.ROOM
				for y in int(r.size.y / 54.5) + 1:
					for x in int(r.size.x / 57.0) + 1:
						if (x + y) % 2 == v["le"]:
							var q := Rect2(r.position + Vector2(x * 57.0, y * 54.5), Vector2(57, 54.5)).intersection(r)
							if q.size.x > 4.0 and q.size.y > 4.0:
								c.draw_rect(q.grow(-1.0), Color(do_, 0.2 + 0.14 * k + chop) if bao else Color(1, 1, 0.7, 0.55))
								c.draw_rect(q.grow(-1.0), s.DO_BAO if bao else Color.WHITE, false, 1.2)
			"song": _song(s, v)
			"vong": _vong(s, v)
			"hut":
				for i in 5:
					var r: float = v["r"] * (1.0 - fposmod(s.a.clock * 0.7 + i * 0.2, 1.0))
					c.draw_arc(v["p"], r, s.a.clock * 5.0 + i, s.a.clock * 5.0 + i + 4.2, 26, Color(0.7, 0.95, 1.0, 0.55), 2.5)
			"bay":
				if v.has("tam") and (bao or v["t"] > 0.0):
					c.draw_arc(v["tam"], v["rv"], 0, TAU, 44, Color(s.DO_BAO, 0.35 if bao else 0.18), v["r"] * 1.6)
			"tia":
				var d := Vector2.from_angle(v["g"])
				if bao:
					c.draw_line(v["p"], v["p"] + d * v["L"], Color(s.DO_BAO, 0.35), v["w"] * 2.0)
					var m := Vector2.from_angle(v["g"] + signf(v["v"]) * 0.25)      # mui ten chi chieu quay
					c.draw_line(v["p"] + d * 80.0, v["p"] + m * 80.0, Color("#ffe14d"), 2.0)
					c.draw_circle(v["p"] + m * 80.0, 3.5, Color("#ffe14d"))

func _vung(s, v: Dictionary) -> void:            # vung con lai tren dat
	var c: CanvasItem = s.a
	var al: float = minf(1.0, v["t"] * 2.0)
	var h: String = v.get("hinh", "")
	if h == "khoi":
		for i in 9:
			var a: float = i * 2.4 + s.a.clock * 0.6
			c.draw_circle(Vector2(v["p"]) + Vector2.from_angle(a) * v["r"] * (0.25 + 0.08 * i), 10.0, Color(0.42, 0.62, 0.36, 0.28 * al))
		c.draw_arc(v["p"], v["r"], 0, TAU, 28, Color(0.7, 1.0, 0.5, 0.7 * al), 1.4)
	elif h == "lua":
		c.draw_circle(v["p"], v["r"], Color(1, 0.35, 0.1, 0.35 * al))
		for i in 7:
			s.a.hu.spr("lua", Vector2(v["p"]) + Vector2.from_angle(i * 0.9) * v["r"] * 0.6 + Vector2(0, -fmod(s.a.clock * 24.0 + i * 5.0, 12.0)), 0.0, 1.5, Color(1, 1, 1, al))
	else:
		c.draw_circle(v["p"], v["r"], Color(0.2, 0.55, 0.65, 0.5 * al))
		for i in 2:
			c.draw_arc(v["p"], v["r"] * fposmod(s.a.clock * 0.8 + i * 0.5, 1.0), 0, TAU, 24, Color(0.75, 1, 1, 0.6 * al), 1.4)

func _vach_no(s, v: Dictionary, no: Color) -> void:
	var c: CanvasItem = s.a
	var p: Vector2 = v["a"]
	var q: Vector2 = v["b"]
	var h: String = v.get("hinh", "")
	var n := int(p.distance_to(q) / 18.0) + 1
	match h:
		"toc":
			for j in 5:
				var ds: PackedVector2Array = []
				for i in 16:
					var u := i / 15.0
					ds.append(p.lerp(q, u) + (q - p).normalized().orthogonal() * sin(u * 9.0 + j * 1.3 + s.a.clock * 20.0) * (3.0 + j))
				c.draw_polyline(ds, Color("#14202a") if j % 2 == 0 else Color("#3f6a78"), 3.0)
		"duoi":
			_dai(c, p, q, v["w"], Color("#ffd8b0", 0.95))
			_dai(c, p.lerp(q, 0.7), q, v["w"] * 0.8, Color("#ff9a5a"))
		"re", "mong":
			for i in n:
				var x := p.lerp(q, float(i) / maxf(1.0, n - 1.0))
				var cao := 20.0 if h == "re" else 16.0
				c.draw_colored_polygon([x + Vector2(-7, 4), x + Vector2(7, 4), x + Vector2(2, -cao)], Color("#1d1a26"))
				c.draw_colored_polygon([x + Vector2(-5, 3), x + Vector2(5, 3), x + Vector2(2, -cao + 3)], Color("#8a6040") if h == "re" else Color("#ff6a3a"))
		"kiem":
			_dai(c, p, q, v["w"] * 0.7, Color("#e8d0ff", 0.8))
			c.draw_line(p, q, Color.WHITE, 3.0)
		_:
			_dai(c, p, q, v["w"], no)

func _gai(s, v: Dictionary) -> void:             # gai nhon hoac lua dat moc khap san, tru cho an toan
	var r: Rect2 = s.a.ROOM
	for y in 10:
		for x in 19:
			var p := r.position + Vector2(12 + x * 24.0 + (y % 2) * 12.0, 14 + y * 22.0)
			if v["an"].any(func(q: Vector2) -> bool: return p.distance_to(q) < v["r"] + 6.0) or not r.has_point(p):
				continue
			if v["neu"]:
				s.a.hu.spr("lua", p, 0.0, 1.9)
			else:
				s.a.draw_colored_polygon([p + Vector2(-6, 6), p + Vector2(6, 6), p + Vector2(1, -15)], Color("#2c1c18"))
				s.a.draw_colored_polygon([p + Vector2(-4, 5), p + Vector2(4, 5), p + Vector2(1, -11)], Color("#8a6040"))

func _song(s, v: Dictionary) -> void:
	var c: CanvasItem = s.a
	var r: Rect2 = c.ROOM
	var n: Vector2 = Vector2(v["v"]).normalized()
	var doc: bool = absf(n.x) > absf(n.y)
	var t0: float = r.position.y if doc else r.position.x
	var t1: float = r.end.y if doc else r.end.x
	var x := t0
	while x < t1:
		var ho: bool = v["lo"].any(func(l: Array) -> bool: return absf(x + 5.0 - l[0]) < l[1])
		if not ho and (v["bao"] <= 0.0 or fmod(v["bao"], 0.2) > 0.08):      # sap chay: song nhap nhay tai cho
			var p := Vector2(v["p"].x, x + 5.0) if doc else Vector2(x + 5.0, v["p"].y)
			if r.grow(8.0).has_point(p):
				var l := sin(s.a.clock * 9.0 + x * 0.2) * 2.0
				c.draw_circle(p - n * 8.0, 9.0, Color("#1c4f7a", 0.75))
				c.draw_circle(p - n * 2.0, 8.0, Color("#3f98d8", 0.95))
				c.draw_circle(p + n * (4.0 + l), 4.5, Color("#e8fbff"))
		x += 10.0
	for l in v["lo"]:                            # hai mep khe sang len cho de thay
		for e in [-1.0, 1.0]:
			var p := Vector2(v["p"].x, l[0] + e * l[1]) if doc else Vector2(l[0] + e * l[1], v["p"].y)
			if r.has_point(p):
				c.draw_circle(p, 4.0, Color("#a8ffb0"))

func _vong(s, v: Dictionary) -> void:
	var c: CanvasItem = s.a
	var h: String = v.get("hinh", "")
	var col: Color = {"gam": Color("#ffd8a0"), "la": Color("#8fe05a"), "sam": Color("#ffe14d")}.get(h, _mau(s))
	if v["bao"] > 0.0:                           # sap no ra: nhap nhay quanh boss
		col.a = 0.35 + 0.65 * float(fmod(v["bao"], 0.12) > 0.05)
	var g0: float = v["khe"] + v["mo"] if v.has("khe") else 0.0
	var g1: float = v["khe"] - v["mo"] + TAU if v.has("khe") else TAU
	c.draw_arc(v["p"], v["r"], g0, g1, 60, Color("#1d1a26", 0.6), 9.0)
	c.draw_arc(v["p"], v["r"], g0, g1, 60, col, 5.0)
	c.draw_arc(v["p"], v["r"] - 5.0, g0, g1, 60, Color(col, 0.35), 6.0)
	if h == "la":
		var n := int(v["r"] * (g1 - g0) / 16.0)
		for i in n:
			var g := lerpf(g0, g1, (i + 0.5) / n)
			s.a.hu.spr("la", Vector2(v["p"]) + Vector2.from_angle(g) * v["r"], g + s.a.clock * 6.0, 1.3)
		for e in [g0, g1]:
			c.draw_circle(Vector2(v["p"]) + Vector2.from_angle(e) * v["r"], 4.0, Color("#e8ffb0"))
	elif h == "sam":
		for i in 10:
			var g: float = TAU * i / 10.0 + s.a.clock * 7.0
			c.draw_line(Vector2(v["p"]) + Vector2.from_angle(g) * (v["r"] - 7.0), Vector2(v["p"]) + Vector2.from_angle(g + 0.09) * (v["r"] + 7.0), Color.WHITE, 1.5)

# phan bay tren dau: bi nem, dinh ba, bua, dau bay, lua ma, cay neu
func tren(s) -> void:
	var c: CanvasItem = s.a
	s.pb.ve_tren(c)
	var art = s.g.art
	for v in s.ds:
		if v["cho"] > 0.0:
			continue
		var k: float = 1.0 - v["bao"] / v["bao0"] if v["bao0"] > 0.0 else 1.0
		var h: String = v.get("hinh", "")
		if h == "bi" and v["bao"] > 0.0 and v["bao"] < 0.85:
			var u: float = 1.0 - v["bao"] / 0.85
			var p := Vector2(v["tu"]).lerp(v["p"], u) - Vector2(0, 60.0 * sin(PI * u))
			c.draw_circle(p, 9.0, Color("#1d1a26"))
			c.draw_circle(p, 8.0, Color("#a8804a"))
			c.draw_circle(p + Vector2(0, -8), 3.5, Color("#d8b45a"))
			for q in [Vector2(-3, -1), Vector2(3, 1)]:
				c.draw_circle(p + q, 2.0, Color("#fff6d0"))
				c.draw_circle(p + q, 0.9, Color("#a8202a"))
		elif h == "tay" and (v["bao"] <= 0.0 or v["bao"] < 0.25):
			var p: Vector2 = v["p"]
			var cao: float = 26.0 if v["bao"] <= 0.0 else 10.0
			c.draw_line(p + Vector2(0, 6), p + Vector2(0, -cao), Color("#1d1a26"), 9.0)
			c.draw_line(p + Vector2(0, 6), p + Vector2(0, -cao), Color("#a8d8c4"), 6.0)
			for i in 4:
				c.draw_line(p + Vector2(0, -cao), p + Vector2((i - 1.5) * 5.0, -cao - 9.0), Color("#a8d8c4"), 2.5)
		elif h == "set" and v["bao"] <= 0.0:
			_tia_set(c, v["p"], s.a.clock)
		elif v["k"] == "o" and v["bao"] <= 0.0:
			var r: Rect2 = c.ROOM
			for y in 4:
				for x in 8:
					if (x + y) % 2 == v["le"]:
						_tia_set(c, r.position + Vector2(x * 57.0 + 28.0, y * 54.5 + 34.0), s.a.clock + x * 1.7 + y)
		elif v["k"] == "dom":
			var p: Vector2 = s.dom(v)
			s.a.hu.spr("lua", p, 0.0, 1.8, Color("#a8f0ff"))
			c.draw_circle(p, 3.0, Color.WHITE)
		elif v["k"] == "san" and v["neu"]:
			for q in v["an"]:
				art.draw(c, "cayneu", Vector2(q) + Vector2(-14, 12))
		elif v["k"] == "tia" and v["bao"] <= 0.0:
			var d := Vector2.from_angle(v["g"])
			c.draw_line(v["p"], v["p"] + d * v["L"], Color("#ff4a1a", 0.45), v["w"] * 2.6)
			c.draw_line(v["p"], v["p"] + d * v["L"], Color("#ffd86a", 0.7), v["w"])
			for i in 12:
				s.a.hu.spr("lua", Vector2(v["p"]) + d * (18.0 + i * 18.0) + Vector2(0, sin(s.a.clock * 14.0 + i) * 3.0), 0.0, 1.8)
		elif v["k"] == "bay" and v["bao"] <= 0.0:
			var p: Vector2 = v["p"]
			match h:
				"dinhba":
					var d: Vector2 = (Vector2(v["b"]) - Vector2(v["a"])).normalized()
					var n := d.orthogonal()
					c.draw_line(p - d * 26.0, p + d * 6.0, Color("#1d1a26"), 6.0)
					c.draw_line(p - d * 26.0, p + d * 6.0, Color("#8a6a4a"), 3.5)
					c.draw_line(p + n * 7.0 + d * 4.0, p - n * 7.0 + d * 4.0, Color("#d8b45a"), 3.0)
					for i in [-1.0, 0.0, 1.0]:
						c.draw_line(p + n * 7.0 * i + d * 4.0, p + n * 7.0 * i + d * 17.0, Color("#1d1a26"), 5.0)
						c.draw_line(p + n * 7.0 * i + d * 4.0, p + n * 7.0 * i + d * 16.0, Color("#e8f0f8"), 3.0)
				"bua":
					var g: float = s.a.clock * 22.0
					var d := Vector2.from_angle(g)
					c.draw_line(p - d * 13.0, p + d * 11.0, Color("#6a4a34"), 4.0)
					c.draw_colored_polygon([p + d * 4.0, p + d * 14.0, p + d * 12.0 + d.orthogonal() * 14.0, p + d * 2.0 + d.orthogonal() * 12.0], Color("#d8ecff"))
					c.draw_arc(p, 15.0, g - 2.2, g, 12, Color(0.8, 0.95, 1.0, 0.6), 2.5)
				"dau":
					art.draw(c, "daunhan", p + Vector2(0, 24), int(s.a.clock * 8.0), 0, s.h().x < p.x)

func _tia_set(c: CanvasItem, p: Vector2, t: float) -> void:
	var ds: PackedVector2Array = []
	for i in 9:
		ds.append(p + Vector2(sin(t * 60.0 + i * 2.7) * 7.0 * (1.0 if i > 0 else 0.0), -i * 20.0))
	c.draw_polyline(ds, Color("#ffe14d", 0.7), 6.0)
	c.draw_polyline(ds, Color.WHITE, 2.5)

# ---------- than boss ----------
func boss(s, f: Dictionary) -> void:
	if s.pb.la(f["kind"]):
		s.pb.ve_boss(f)
		return
	var a = s.a
	var art = s.g.art
	var p: Vector2 = f["pos"]
	var n: String = f["kind"]
	var trai: bool = f.get("qua", false)
	var k := int(a.clock * (8.0 if f.get("di", false) else 4.0)) % 4
	if f["state"] == "bao":
		k = 4
		p.x += sin(a.clock * 60.0)
	elif f["state"] == "danh":
		k = 5
	var len_ := 0.0
	if f["kind"] == "nhaptrang":
		len_ = absf(sin(a.clock * 6.3)) * 7.0 if f.get("di", false) else sin(PI * f.get("air", 0.0) / 0.35) * 26.0
	if f["kind"] == "quybien" and f["state"] == "bao" and f["move"] == "giam":      # nhay len cao roi giang xuong
		len_ = 60.0 * sin(PI * clampf(1.0 - f["t"] / 0.8, 0.0, 1.0))
		p = p.lerp(f["den"], clampf(1.0 - f["t"] / 0.8, 0.0, 1.0))
	if f.get("an", false):                   # duoi nuoc hoac tang hinh: chi thay gon song
		for i in 3:
			a.draw_arc(p, 8.0 + 14.0 * fposmod(a.clock * 1.4 + i * 0.33, 1.0), 0, TAU, 24, Color(a.MAU_HE[f["he"]], 0.6), 1.8)
		return
	var chan := p + Vector2(0, f["r"] * 0.85 + 2.0)
	s.g.shadow(a, chan - Vector2(0, 3), f["r"] / 8.0)
	if n == "ngutinh":
		var kh := func(i: int) -> Vector2: return s.khuc(f, i) + Vector2(0, 15)
		art.draw(a, "nguduoi", kh.call(6), int(a.clock * 6.0), 0, kh.call(6).x > kh.call(5).x)
		for i in range(5, 0, -1):
			art.draw(a, "ngudot", kh.call(i) + Vector2(0, 5), int(a.clock * 9.0) + i, 0, trai, f["flash"] > 0.0, 1.0 - 0.06 * (i - 1))
	if n == "phamnhan" and f.get("mat_dau", 0.0) > 0.0:
		n = "phamnhan0"
	var mau := Color.WHITE
	if f["phase"] == 2:                      # noi gian: do nguoi va boc khi
		mau = Color(1.0, 0.86 - 0.1 * sin(a.clock * 7.0), 0.84 - 0.1 * sin(a.clock * 7.0))
		for i in 6:
			var t: float = fposmod(a.clock * 0.9 + i / 6.0, 1.0)
			a.draw_circle(chan + Vector2((i - 2.5) * f["r"] * 0.55, -t * s.cao(f)), 2.6 * (1.0 - t), Color(1, 0.35, 0.15, 0.75 * (1.0 - t)))
	art.draw(a, n, chan - Vector2(0, len_), k, 0, trai, f["flash"] > 0.0, 1.0, mau)
	if f["kind"] == "quybien" and f["phase"] == 2:
		var q: Vector2 = s.bong(f)
		art.draw(a, n, q + Vector2(0, f["r"] * 0.85 + 2.0), k, 0, not trai, false, 1.0, Color(0.5, 0.9, 1.0, 0.42))
	if f["kind"] == "nhaptrang" and s.theo_hau("linhmieu") > 0:
		a.draw_arc(p + Vector2(0, -16), 34.0, a.clock * 2.0, a.clock * 2.0 + 5.0, 30, Color("#c8b0ff", 0.8), 2.0)
	var dinh: float = s.cao(f) - f["r"] * 0.6
	if f["stun"] > 0.0:
		for i in 3:
			a.draw_circle(p + Vector2(cos(a.clock * 6.0 + i * 2.1) * f["r"], -dinh + sin(a.clock * 6.0 + i * 2.1) * 3), 2.2, Color("#ffe14d"))
	if f.get("dau_t", 0.0) > 0.0:
		a.dot(p + Vector2(-f["r"] - 8.0, -dinh * 0.6), f["dau"], 1.0)

# ---------- cong va boss dung cho tren ban do ----------
func vat(s, t: Dictionary) -> void:
	if t["id"] == "pbcho":
		s.pb.ve_cho(t)
		return
	var a = s.a
	var g = s.g
	var p: Vector2 = t["pos"]
	var gan: bool = s.h().distance_to(p) < 30.0
	if t["id"] == "congsan":
		_ten(a, g, p + Vector2(0, 14), t["name"], Color("#ffe14d") if gan else Color.WHITE)
		return
	if a.fighting:
		return
	var id: String = s.SO.VUNG[s.bac()]["boss"][int(t["id"].right(1))]
	var con: float = s.con_hoi(id)
	if con > 0.0:
		for i in 3:
			a.draw_arc(p, 10.0 + 9.0 * i, a.clock * (1.0 + i * 0.4), a.clock * (1.0 + i * 0.4) + 3.6, 22, Color(a.MAU_HE[s.SO.BOSS[id]["he"]], 0.55), 2.0)
		_ten(a, g, p + Vector2(0, -6), "%s hồi sức: %d giây" % [t["name"], ceili(con)], Color("#d8e8ff"))
		return
	var r: float = s.SO.BOSS[id]["r"]
	var trai: bool = s.h().x < p.x
	g.shadow(a, p + Vector2(0, r * 0.85 - 1.0), r / 8.0)
	if id == "ngutinh":
		for i in range(5, 0, -1):
			g.art.draw(a, "ngudot", p + Vector2((26.0 + 15.0 * i) * (1.0 if trai else -1.0), 26.0 + sin(a.clock * 2.0 + i) * 4.0), int(a.clock * 5.0) + i, 0, trai)
	g.art.draw(a, id, p + Vector2(0, r * 0.85 + 2.0), int(a.clock * 3.0) % 4, 0, trai)
	var cao: float = g.art.spr[id]["h"] - r * 0.85 + 4.0
	_ten(a, g, p + Vector2(0, -cao), t["name"], Color("#ffe14d") if gan else Color("#ffd8a8"))
	if gan:
		_ten(a, g, p + Vector2(0, r + 16.0), "Bấm nói chuyện để THÁCH ĐẤU", Color("#8fe08f"))

func _ten(c: CanvasItem, g, p: Vector2, s: String, col: Color) -> void:
	var w: float = g.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
	c.draw_string_outline(g.font, p - Vector2(w / 2.0, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, 4, Color("#1d1a26"))
	c.draw_string(g.font, p - Vector2(w / 2.0, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, col)
