extends RefCounted
# Suc song cua pho Bao Hoang Thien: khach di dao noi vai cau, den long dung dua, may troi duoi mep dao.
# main goi nhip() moi khung hinh va vat() luc ve do vat; arena goi xep() (chen vao thu tu truoc sau) va ve_loi().
# Chi de nhin, khong chan duong ai; khong goi randf() toan cuc.

const TOC := 21.0
const LAN := 125.0               # gan chung nay thi moi nghe duoc
# hinh, vong (di het thi quay ve dau) hay di toi di lui, cac moc duong, cac cau noi
const KHACH := [
	{"h": "kd_tien", "vong": false, "d": [Vector2(310, 604), Vector2(600, 598), Vector2(1035, 604)], "noi": ["Lụa mây hôm nay dệt mỏng quá, mặc vào cứ muốn bay.", "Chị Hằng nhờ mua hộ hộp phấn, mà quên dặn màu.", "Sương sớm ba xu một chén. Đắt hơn hôm qua rồi."]},
	{"h": "kd_ganh", "vong": false, "d": [Vector2(1890, 604), Vector2(1500, 598), Vector2(1165, 604)], "noi": ["Ai mây nếp, mây tẻ đây!", "Đào rụng bán rẻ. Rụng thật, không phải hái trộm!", "Gánh lên tận đây, đòn gánh cũng thành tiên."]},
	{"h": "kd_be", "vong": true, "d": [Vector2(966, 790), Vector2(1008, 872), Vector2(1100, 908), Vector2(1192, 872), Vector2(1234, 790), Vector2(1190, 700), Vector2(1100, 668), Vector2(1010, 700)], "noi": ["Chong chóng của em quay nhanh hơn vòng quay kia!", "Đố bắt được em!", "Mẹ bảo rơi khỏi mây là phải tự leo lên."]},
	{"h": "kd_do", "vong": false, "d": [Vector2(1290, 784), Vector2(1420, 784), Vector2(1420, 896), Vector2(1420, 784), Vector2(1720, 784)], "noi": ["Chữ viết trên mây, gió thổi là bay. Học trò ta cũng thế.", "Câu cá thì được, câu chữ thì khó.", "Hỏi giá ba hàng rồi hẵng mua, con ạ."]},
	{"h": "kd_linh", "vong": false, "d": [Vector2(1078, 960), Vector2(1078, 1130), Vector2(1120, 1280)], "noi": ["Đi sát mép mây thì nhìn chân!", "Hôm nay cấm cưỡi rồng qua phố. Trâu thì được.", "Canh cổng trời trăm năm, chưa ai trả lời đúng mật khẩu."]},
	{"h": "kd_tieu", "vong": false, "d": [Vector2(650, 1136), Vector2(1025, 1136)], "noi": ["Quét mãi không hết. Mây mà lại.", "Sư phụ dặn đi mua muối, con mua nhầm tuyết.", "Thí chủ ơi, rụng mất cái dép xuống trần rồi."]},
	{"h": "kd_say", "vong": false, "d": [Vector2(590, 784), Vector2(905, 784)], "noi": ["Chọi dế hả? Tui đặt con bên trái. Bên trái nào cũng được.", "Tháp ba chục tầng, tui leo tới tầng hai thì ngủ quên.", "Rượu trời nhẹ lắm. Nhẹ đầu, nặng chân."]},
]
const MEP := [      # chan vach da hai ben cong, may troi doc theo
	[Vector2(70, 1000), Vector2(120, 1130), Vector2(250, 1262), Vector2(420, 1318), Vector2(640, 1372), Vector2(960, 1366)],
	[Vector2(1240, 1346), Vector2(1500, 1376), Vector2(1800, 1312), Vector2(2010, 1200), Vector2(2100, 1040), Vector2(2140, 860)],
]
const DEN_DAY := [[2, 0], [5, 1], [8, 0], [11, 2], [14, 0], [17, 1]]      # moc tren day, khung hinh long den (nhu day() trong ve_bht.py)

var game
var tg := 0.0
var ng: Array = []               # khach: p, i (moc dang toi), chieu, nghi, huong
var noi := {}                    # {"k", "loi", "t"}: moi luc mot nguoi noi
var cho_noi := 2.5
var luot := 0

func _bay() -> void:
	for k in KHACH:
		ng.append({"k": k, "p": k["d"][0], "i": 1, "chieu": 1, "nghi": 0.0, "h": Vector2.DOWN, "di": false})
	for j in ng.size():          # rai ra, khong dung o dau duong ca luot
		for _i in 60 + 47 * j:
			_di(ng[j], 0.1)

func _di(a: Dictionary, dt: float) -> void:
	a["di"] = false
	if a["nghi"] > 0.0:
		a["nghi"] -= dt
		return
	var d: Array = a["k"]["d"]
	var toi: Vector2 = d[a["i"]]
	var v: Vector2 = toi - a["p"]
	if v.length() <= TOC * dt + 0.5:
		a["p"] = toi
		var n: int = a["i"] + a["chieu"]
		if n < 0 or n >= d.size():
			if a["k"]["vong"]:
				n = 0
			else:
				a["chieu"] = -a["chieu"]
				n = a["i"] + a["chieu"]
			a["nghi"] = 2.0 + 3.0 * game.lop.h(tg, toi.x)
		a["i"] = n
		return
	a["h"] = v.normalized()
	a["p"] += a["h"] * TOC * dt
	a["di"] = true

func nhip(dt: float) -> void:
	tg += dt
	if ng.is_empty():
		_bay()
	if game.arena.fighting:
		noi = {}
		return
	var hp: Vector2 = game.arena.hero["pos"]
	for a in ng:
		if (not noi.is_empty() and noi["a"] == a) or hp.distance_to(a["p"]) < 17.0:      # dang noi, hay nguoi choi dung chan truoc mat: dung lai nhin
			a["di"] = false
			a["h"] = hp - a["p"]
		else:
			_di(a, dt)
	if not noi.is_empty():
		noi["t"] -= dt
		if noi["t"] <= 0.0 or hp.distance_to(noi["a"]["p"]) > LAN + 50.0:
			noi = {}
			cho_noi = 5.0
		return
	cho_noi -= dt
	if cho_noi > 0.0 or game.busy:
		return
	cho_noi = 0.5
	var gan: Dictionary = {}
	for a in ng:
		var x := hp.distance_to(a["p"])
		if x < LAN and (gan.is_empty() or x < hp.distance_to(gan["p"])) and not game.things.any(func(t: Dictionary) -> bool: return absf(t["pos"].x - a["p"].x) < 80.0 and a["p"].y - t["pos"].y > -10.0 and a["p"].y - t["pos"].y < 75.0):      # khong de len ten chu quan
			gan = a
	if not gan.is_empty():
		var ds: Array = gan["k"]["noi"]
		noi = {"a": gan, "loi": ds[luot % ds.size()], "t": 4.2}
		luot += 1

func xep(order: Array) -> void:
	order.append([-1e6, "bht", _ve_may])
	if game.arena.fighting:
		return
	var v := Rect2(game.cam, Vector2(480, 270)).grow(30)
	for a in ng:
		if v.has_point(a["p"]):
			order.append([a["p"].y + 9.0, "bht", _ve_nguoi.bind(a)])

func _ve_nguoi(c: CanvasItem, a: Dictionary) -> void:
	var h: Vector2 = a["h"]
	var p: Vector2 = a["p"]
	var row := 1 if absf(h.x) > absf(h.y) else (2 if h.y < 0.0 else 0)
	var lat := h.x < 0.0 and row == 1
	game.shadow(c, p + Vector2(0, 9), 0.9)
	if a["di"]:
		game.art.draw(c, a["k"]["h"], p + Vector2(0, 11), int(tg * 6.0), row, lat)
	else:
		game.canh.tho(c, a["k"]["h"], p + Vector2(0, 11), row, lat)

func _ve_may(c: CanvasItem) -> void:
	var v := Rect2(game.cam - Vector2(60, 50), Vector2(600, 370))
	if v.end.y < 850.0:
		return
	for j in 2:
		var d: Array = MEP[j]
		var dai := 0.0
		for i in d.size() - 1:
			dai += d[i].distance_to(d[i + 1])
		for m in 9:
			var u := fposmod(tg * (5.0 + m % 3) / dai + m / 9.0, 1.0)
			var con := u * dai
			var p: Vector2 = d[-1]
			for i in d.size() - 1:
				var l: float = d[i].distance_to(d[i + 1])
				if con <= l:
					p = d[i].lerp(d[i + 1], con / l)
					break
				con -= l
			p += Vector2(0, 14.0 * (m % 3) + 2.0 * sin(tg * 0.6 + m))
			if v.has_point(p):
				game.art.draw(c, "bh_may", p, 0, 0, m % 2 == 1, false, 1.0, Color(1, 1, 1, 0.85 * minf(1.0, minf(u, 1.0 - u) * 10.0)))

# do vat cu dong duoc: true neu da ve
func vat(c: CanvasItem, n: String, p: Vector2, mau: Color) -> bool:
	match n:
		"bh_may":
			game.art.draw(c, n, p + Vector2(11.0 * sin(tg * 0.21 + p.x), 2.0 * sin(tg * 0.7 + p.y)), 0, 0, false, false, 1.0, mau)
		"bh_day":
			game.art.draw(c, "bh_day0", p, 0, 0, false, false, 1.0, mau)
			for q in DEN_DAY:
				var z: float = (q[0] - 9.6) / 9.6
				var y: float = 14.0 + 16.0 * (1.0 - z * z)
				_den(c, _goc(n, p) + Vector2(8 + q[0] * 8, int(y)), q[1], mau)
		"bh_cong":
			game.art.draw(c, "bh_cong0", p, 0, 0, false, false, 1.0, mau)
			for x in [52, 98, 140, 186]:
				_den(c, _goc(n, p) + Vector2(x, 73), 3, mau)
		_:
			return false
	return true

func _goc(n: String, p: Vector2) -> Vector2:
	var s: Dictionary = game.art.spr[n]
	return (p - Vector2(s["w"] / 2.0, s["h"])).round()

func _den(c: CanvasItem, p: Vector2, khung: int, mau: Color) -> void:      # p = moc treo; than den nghieng theo gio, moc dung yen
	var s := 0.17 * sin(tg * 1.7 + p.x * 0.035) + 0.06 * sin(tg * 3.9 + p.x * 0.11)
	c.draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(s, 1), p))
	c.draw_texture_rect_region(game.art.spr["bh_ld"]["tex"], Rect2(-9, -2, 18, 30), Rect2(18 * khung, 0, 18, 30), mau)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)

func ve_loi(c: CanvasItem) -> void:
	if noi.is_empty() or game.arena.fighting:
		return
	var f: Font = game.font
	var dong: Array = [""]
	for w in String(noi["loi"]).split(" "):      # ngat dong cho vua 150 diem
		if f.get_string_size(dong[-1] + w, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x > 150.0:
			dong.append("")
		dong[-1] += w + " "
	var rong := 0.0
	for x in dong:
		rong = maxf(rong, f.get_string_size(x.strip_edges(), HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x)
	var o := Vector2(rong + 12.0, 11.0 * dong.size() + 6.0)
	var g: Vector2 = noi["a"]["p"] + Vector2(-o.x / 2.0, -26.0 - o.y)
	g.x = clampf(g.x, game.cam.x + 4.0, game.cam.x + 476.0 - o.x)
	g.y = maxf(g.y, game.cam.y + (72.0 if g.x < game.cam.x + 228.0 else 30.0))      # khong chui duoi bang viec dang lam
	g = g.round()
	var al: float = minf(1.0, minf(4.2 - noi["t"], noi["t"]) * 5.0)
	var x0: float = noi["a"]["p"].x
	c.draw_rect(Rect2(g - Vector2.ONE, o + Vector2(2, 2)), Color(0.16, 0.12, 0.18, al))
	c.draw_colored_polygon(PackedVector2Array([Vector2(x0 - 4, g.y + o.y), Vector2(x0 + 4, g.y + o.y), Vector2(x0, g.y + o.y + 5)]), Color(0.16, 0.12, 0.18, al))
	c.draw_rect(Rect2(g, o), Color(1.0, 0.97, 0.88, al))
	for i in dong.size():
		c.draw_string(f, g + Vector2(6, 11 + 11 * i), dong[i].strip_edges(), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.2, 0.14, 0.18, al))
