extends RefCounted
# Hieu ung rieng: s_<mon><so> = chieu, g_<mon><so> = dung the, f_<ban> = the cua ban dong hanh,
# i_<mon do> = do Quy va Than khi kich hoat, a_<mon do> = anh sang luon co cua do Than.
# Chi ve, khong tinh sat thuong. Moi ham nhan e (pos, dir, r, n) va k = 0..1.

const CHIEU := {
	"hoa0": "hai vuốt cựa lửa bắt chéo", "hoa1": "lông gà đỏ rơi theo vệt lướt", "hoa2": "đôi cánh gà xòe đập xuống", "hoa3": "chùm tia lửa và lông bắn ra ở mỗi cú đá",
	"moc0": "hai đường roi song song như đôi đũa", "moc1": "lá tre cuộn vòng ra ngoài", "moc2": "hai roi bắt chéo, trả đòn thì xoáy ngược", "moc3": "bốn cổng tre dựng lên ở bốn phía",
	"thuy0": "gợn nước và giọt bắn dọc đường trượt", "thuy1": "xoáy nước cuốn vào trong", "thuy2": "bong bóng nước, trả đòn thì vỡ tung", "thuy3": "hàng ngọn sóng tràn tới",
	"tho0": "đất nứt và đá văng chỗ quái rơi", "tho1": "vệt bụi quét sát đất", "tho2": "vòng sới vật và đốm vàng bay lên", "tho3": "sới vật nứt toác, đá dựng quanh",
	"kim0": "đầu rồng cuốn theo nhát chém", "kim1": "đầu lân lao tới, tua vàng theo sau", "kim2": "mai rùa úp lên người, trả đòn thì mảnh mai bật ra", "kim3": "rồng, lân, rùa, phượng lần lượt hiện ra"}
const DO_VAT := {
	"riu3": "mặt trời trống đồng in ở nhát chém", "gay3": "vệt dầu đen bóng, giọt dầu văng", "dao3": "vầng trăng khuyết bạc", "riu4": "tia điện chạy theo lưỡi rìu", "gay4": "lá tre vàng và tàn lửa", "dao4": "gợn nước hồ và mảnh gươm xanh",
	"ao3": "lưới mây đan hiện quanh người", "to3": "đôi sừng trâu và bụi đất", "kho3": "lông vịt xanh rơi lả tả", "ao4": "lông ngỗng trắng rải thành đường", "to4": "vảy rùa sáu cạnh vàng", "kho4": "đôi cánh hạc trắng dang ra",
	"da3": "năm viên đá năm màu xoáy ra", "lac3": "đàn chim Lạc bay vòng", "dao3b": "bùa gỗ hiện chữ, cánh đào bay", "ngoc4": "ngọc trai và bọt nước nổi lên", "rua4": "loạt tên nỏ thần tỏa ra", "dui4": "mặt trống đồng ngân dưới chân",
	"dua3": "nước dưa đỏ và hạt đen bắn ra", "can3": "bọt rượu và hai cần tre cong", "nieu4": "khói cơm và hạt gạo trắng trào lên", "dao4b": "cột sáng hồng, hoa đào xoay"}

var c: CanvasItem
var art

func setup(canvas: CanvasItem, a) -> void:
	c = canvas
	art = a

const VO := preload("res://vo.gd")
const HE_HAT := {"hoa": "lua", "moc": "la", "thuy": "giot", "tho": "da", "kim": "sao"}      # manh nho theo mon
const SANG := {"hoa": Color("#ffb03a"), "moc": Color("#b8f07a"), "thuy": Color("#8fdcff"), "tho": Color("#ffd86a"), "kim": Color("#eef2ff")}
const PHONG := [1.0, 1.0, 1.15, 1.3]      # do phong cua hinh, bang dung tam danh that
var goc := Transform2D.IDENTITY           # phep phong dang ap len moi net ve

func ve(fn: String, e: Dictionary, k: float) -> void:
	if not has_method(fn):
		return
	var b := int(e.get("bac", 1))
	if b < 2 or not fn[1] == "_" or not fn[0] in ["s", "g"]:
		call(fn, e, k)
		return
	var m := fn.substr(2, fn.length() - 3)
	var i := int(fn.right(1))
	if fn[0] == "s":
		_duoi(m, i, e, k, b)
	var q := e.duplicate()
	q["r"] = float(e["r"]) / PHONG[b]
	goc = Transform2D(0.0, Vector2.ONE * PHONG[b], 0.0, Vector2(e["pos"]) * (1.0 - PHONG[b]))
	c.draw_set_transform_matrix(goc)
	call(fn, q, k)
	goc = Transform2D.IDENTITY
	c.draw_set_transform_matrix(goc)
	if fn[0] == "s":
		_tren(m, i, e, k, b)
	else:
		for j in b * 3:
			spr(HE_HAT[m], e["pos"] + u(k * 4.0 + TAU * j / (b * 3.0)) * (27.0 + 4.0 * b), k * 4.0, 1.2, SANG[m])

# ---------- lop them theo bac ----------
# linh thu bac Thong Than: hien len sau lung Khoi roi tan
func linh(m: String, p: Vector2, trai: bool, k: float, to: float) -> void:
	var hien := clampf(k * 6.0, 0.0, 1.0) * clampf((1.0 - k) * 1.7, 0.0, 1.0)
	spr("mattroi", p + Vector2(0, -8), k * 1.2, to * 2.5, Color(SANG[m], 0.4 * hien))
	var t: Texture2D = art.spr["hu_linh_" + m]["tex"]
	c.draw_set_transform_matrix(goc * Transform2D(0.0, Vector2(-to if trai else to, to), 0.0, p + Vector2(0, -10.0 - 10.0 * k)))
	c.draw_texture(t, -t.get_size() / 2.0, Color(1, 1, 1, 0.92 * hien))
	c.draw_set_transform_matrix(goc)

func _duoi(m: String, i: int, e: Dictionary, k: float, b: int) -> void:
	var p: Vector2 = e["pos"]
	var kd: String = VO.MON[m]["sk"][i]["kind"]
	var r: float = e["r"]
	var col: Color = SANG[m]
	if kd in ["vong", "hut", "ho", "the", "quat"]:      # vanh hoa van trong dong duoi dat
		var rr := r * (0.55 + 0.45 * minf(1.0, k * 2.5))
		c.draw_circle(p, rr, Color(fade(col, k), 0.13 * (1.0 - k)))
		ring(p, rr, fade(col, k), 1.5 + b * 0.5)
		for j in 12 * b:
			var a := TAU * j / (12.0 * b) + k * (0.9 if i % 2 else -0.9)
			c.draw_line(p + u(a) * rr * 0.84, p + u(a) * rr * (0.93 if j % 2 else 0.97), fade(col, k), 2.0)
		if b == 3:
			ring(p, rr * 0.8, fade(Color.WHITE, k), 1.2)

func linh_hien(e: Dictionary, k: float) -> void:
	var d: Vector2 = e["dir"]
	linh(e["mon"], Vector2(e["pos"]) - d * 12.0 + Vector2(0, -16.0 - 12.0 * float(e["to"])), d.x < 0.0, k, e["to"])

func _tren(m: String, i: int, e: Dictionary, k: float, b: int) -> void:
	var p: Vector2 = e["pos"]
	var d: Vector2 = e["dir"]
	var o := d.orthogonal()
	var a := d.angle()
	var r: float = e["r"]
	var col: Color = SANG[m]
	var hat: String = HE_HAT[m]
	match String(VO.MON[m]["sk"][i]["kind"]):
		"non":                      # luoi kiem khi bay ra truoc
			for j in b:
				moon(p + d * (10.0 + 34.0 * k + j * 11.0), a, 1.05 - j * 0.12, r * (0.72 + 0.1 * j), 9.0 - j * 2.0, Color(fade(col if j % 2 == 0 else Color.WHITE, k), 0.75 * (1.0 - k)))
			for j in 4 * b:
				spr(hat, p + u(a - 1.0 + 2.0 * h(j)) * r * (0.5 + 0.7 * k * (0.6 + h(j, 2.0))), a, 1.1, fade(col, k))
		"vong":
			for j in b:
				ring(p, r * clampf(k * 1.5 - j * 0.16, 0.02, 1.0), fade(Color.WHITE if j else col, k), 3.5 - j)
			burst(hat, p, 7 * b, r * 1.02, k, col, 1.0 + 0.25 * b, 2.0)
		"dai":                      # hai dai sang xoan quanh duong danh
			var far := r * minf(1.0, 0.4 + k * 2.0)
			for s in ([-1.0, 1.0] if b == 3 else [1.0]):
				var pts := PackedVector2Array()
				for j in 19:
					pts.append(p + d * far * j / 18.0 + o * sin(j * 0.75 + k * 16.0) * (9.0 + 4.0 * b) * s)
				c.draw_polyline(pts, fade(col, k), 1.5 + b * 0.5)
			for j in 5 * b:
				spr(hat, p + d * far * h(j) + o * (h(j, 1.0) - 0.5) * 50.0 * (0.4 + k), a, 1.2, fade(col, k))
			spr("sao", p + d * far, k * 5.0, 1.5 + b, fade(Color.WHITE, k))
		"luot":
			for j in range(-b, b + 1):
				var s := p + o * j * 7.0 + d * 12.0 * h(j)
				c.draw_line(s + d * r * k * 0.7, s + d * r, fade(col if j % 2 else Color.WHITE, k), 2.0)
			for j in b:
				ring(p + d * r * j / maxf(1.0, b - 1.0), 9.0 + 20.0 * k, fade(col, k), 2.0, 0.6)
			for j in 6 * b:
				spr(hat, p + d * r * h(j) + o * (h(j, 1.0) - 0.5) * 44.0 * k, k * 5.0 + j, 1.2, fade(col, k))
		"hut":
			for j in b + 1:
				spiral(p, r * (1.0 - 0.7 * k), 5.6, k * 11.0 + TAU * j / (b + 1.0), fade(Color.WHITE if j % 2 else col, k), 1.6)
			c.draw_circle(p, 12.0 * (1.0 - k), Color(col, 0.6 * (1.0 - k)))
		"quat":
			crack(p, 5 * b, r * 0.9, k, Color("#5a3a1c"))
			for j in 4 * b:           # cot dat dung len
				var q := p + u(TAU * j / (4.0 * b) + 0.3) * r * 0.75
				var cao := (18.0 + 9.0 * b) * sin(PI * minf(1.0, k * 1.4)) * (0.6 + 0.4 * h(j))
				c.draw_line(q, q - Vector2(0, cao), fade(Color("#8a5c2c"), k), 6.0)
				c.draw_line(q, q - Vector2(0, cao), fade(col, k), 2.5)
		"the":
			for j in b:
				hexa(p, r * clampf(k * 1.6 - j * 0.2, 0.05, 1.0), Color(fade(col, k), 0.8 * (1.0 - k)))
			burst(hat, p, 6 * b, r, k, col, 1.4, 4.0)
		"ho":                       # cot sang
			for j in b:
				var w := (15.0 - j * 4.0) * (1.0 + 0.2 * b) * (1.0 - k * 0.6)
				c.draw_rect(Rect2(p + Vector2(-w, -96.0 - 10.0 * b), Vector2(w * 2.0, 104.0 + 10.0 * b)), Color(col if j == 0 else Color.WHITE, 0.26 * (1.0 - k)))
			up("sao", p, 8 * b, 50.0, 78.0, k, col, 1.2)
		"lien":
			for j in 2 * b:
				var v := u(PI * j / (2.0 * b) + float(e["n"]) * 0.7)
				c.draw_line(p - v * (16.0 + 26.0 * k) * (0.7 + 0.2 * b), p + v * (16.0 + 26.0 * k) * (0.7 + 0.2 * b), fade(Color.WHITE if j % 2 else col, k), 3.0 * (1.0 - k) + 0.5)
			burst(hat, p, 4 * b, 38.0, k, col, 1.5, e["n"])

# du chan cua bac Thong Than
func vang(e: Dictionary, k: float) -> void:
	var m: String = e["mon"]
	for j in 3:
		ring(e["pos"], float(e["r"]) * clampf(k * 1.5 - j * 0.14, 0.02, 1.0), fade(SANG[m] if j != 1 else Color.WHITE, k), 4.0 - j, 0.75)
	burst(HE_HAT[m], e["pos"], 14, e["r"], k, SANG[m], 1.4, 6.0)

# luc len bac: linh thu dung day giua cot sang
func len_bac(e: Dictionary, k: float) -> void:
	var p: Vector2 = e["pos"]
	for j in 3:
		var w := (26.0 - j * 7.0) * (1.0 - k * 0.5)
		c.draw_rect(Rect2(p + Vector2(-w, -190), Vector2(w * 2.0, 200)), Color(SANG[e["mon"]], 0.2 * (1.0 - k)))
	for j in 3:
		ring(p + Vector2(0, 8), 70.0 * fposmod(k * 2.0 + j * 0.33, 1.0), fade(SANG[e["mon"]], k), 2.5, 0.5)
	linh(e["mon"], p + Vector2(0, -36), false, k, 1.6 if int(e["bac"]) == 3 else 1.1)
	up(HE_HAT[e["mon"]], p, 20, 90.0, 90.0, k, SANG[e["mon"]], 1.4)

# khi vo quanh chan Khoi khi danh nhau
func khi_vo(m: String, b: int, p: Vector2, t: float) -> void:
	if b < 2:
		return
	ring(p + Vector2(0, 9), 13.0 + sin(t * 4.0), Color(SANG[m], 0.45), 1.5, 0.5)
	if b == 3:
		ring(p + Vector2(0, 9), 18.0 + sin(t * 4.0 + 1.0), Color(SANG[m], 0.3), 1.2, 0.5)
		for j in 3:
			var q := u(t * 2.4 + TAU * j / 3.0)
			spr(HE_HAT[m], p + Vector2(q.x * 19.0, 6.0 + q.y * 8.0), t * 2.0, 0.9, Color(SANG[m], 0.85))

# ---------- do nghe ----------
func h(i: float, s := 0.0) -> float:
	return fposmod(sin(i * 12.9898 + s * 78.233) * 43758.5453, 1.0)

func u(a: float) -> Vector2:
	return Vector2.from_angle(a)

func spr(n: String, p: Vector2, rot: float, k: float, col := Color.WHITE, flip := false) -> void:
	var t: Texture2D = art.spr["hu_" + n]["tex"]
	c.draw_set_transform_matrix(goc * Transform2D(rot, Vector2(k, -k if flip else k), 0.0, p))
	c.draw_texture(t, -t.get_size() / 2.0, col)
	c.draw_set_transform_matrix(goc)

func fade(col: Color, k: float) -> Color:
	return Color(col, clampf((1.0 - k) * 1.8, 0.0, 1.0))

func ring(p: Vector2, r: float, col: Color, w := 2.0, flat := 1.0) -> void:
	c.draw_set_transform_matrix(goc * Transform2D(0.0, Vector2(1.0, flat), 0.0, p))
	c.draw_arc(Vector2.ZERO, r, 0, TAU, 40, col, w)
	c.draw_set_transform_matrix(goc)

func moon(p: Vector2, a: float, half: float, r: float, thick: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 13:
		pts.append(p + u(a - half + 2.0 * half * i / 12.0) * r)
	for i in range(11, 0, -1):
		pts.append(p + u(a - half + 2.0 * half * i / 12.0) * (r - thick * sin(PI * i / 12.0)))
	c.draw_colored_polygon(pts, col)

func burst(n: String, p: Vector2, num: int, r: float, k: float, col: Color, size := 1.0, seed := 0.0) -> void:
	for i in num:
		var a := TAU * (i + h(i, seed) * 0.7) / num
		var q := p + u(a) * r * (0.3 + 0.7 * sqrt(k)) * (0.6 + 0.4 * h(i, seed + 3.0))
		spr(n, q, a + k * 3.0 * (h(i, 5.0) - 0.5), size * (0.8 + 0.4 * h(i, 7.0)), fade(col, k))

func up(n: String, p: Vector2, num: int, wide: float, high: float, k: float, col: Color, size := 1.0) -> void:
	for i in num:
		var t := clampf(k * 1.4 - h(i, 2.0) * 0.4, 0.0, 1.0)
		spr(n, p + Vector2((h(i) - 0.5) * wide + sin(t * 6.0 + i) * 3.0, 10.0 - high * t), 0.0, size * (0.7 + 0.5 * h(i, 4.0)), Color(col, sin(PI * t)))

func crack(p: Vector2, num: int, r: float, k: float, col: Color) -> void:
	for i in num:
		var a := TAU * i / num + h(i) * 0.5
		var q := p
		for j in 4:
			var z := p + u(a + (h(i, j) - 0.5) * 0.5) * r * minf(1.0, k * 4.0) * (j + 1) / 4.0
			c.draw_line(q, z, fade(col, k), 3.5 - j * 0.7)
			q = z

func hexa(p: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 7:
		pts.append(p + u(TAU * i / 6.0) * r)
	c.draw_colored_polygon(pts.slice(0, 6), Color(col, col.a * 0.35))
	c.draw_polyline(pts, col, 1.5)

func spiral(p: Vector2, r: float, turn: float, spin: float, col: Color, w: float) -> void:
	var pts := PackedVector2Array()
	for i in 30:
		pts.append(p + u(spin + turn * i / 29.0) * r * i / 29.0)
	c.draw_polyline(pts, col, w)

# ---------- Ga Choi ----------
func s_hoa0(e: Dictionary, k: float) -> void:
	var s := 1.0 if int(e["n"]) % 2 else -1.0
	var a: float = Vector2(e["dir"]).angle()
	for i in 4:
		var t := clampf(k * 1.7 - i * 0.09, 0.0, 1.0)
		spr("cua", e["pos"] + u(a + (1.0 - 2.0 * t) * s) * (26.0 + 14.0 * sin(PI * t)), a + s * (0.9 - 2.0 * t), 1.7 - i * 0.25, fade(Color("#ffd27a") if i == 0 else Color("#ff6a2a"), k + i * 0.17), s < 0.0)
	burst("sao", e["pos"] + u(a) * 36.0, 6, 22.0, k, Color("#ffcf4a"), 0.8, e["n"])

func s_hoa1(e: Dictionary, k: float) -> void:
	var d: Vector2 = e["dir"]
	for i in 12:
		var p: Vector2 = e["pos"] + d * float(e["r"]) * i / 11.0 + d.orthogonal() * (h(i) - 0.5) * 26.0 + Vector2(sin(k * 6.0 + i) * 4.0, k * 14.0)
		spr("long", p, h(i, 1.0) * TAU + k * 2.0, 1.0 + 0.4 * h(i, 2.0), fade([Color("#ff5a2a"), Color("#ffb03a"), Color("#c8332a")][i % 3], k))

func s_hoa2(e: Dictionary, k: float) -> void:
	var flap := sin(minf(1.0, k * 2.2) * PI * 0.75)
	for s in [-1.0, 1.0]:
		for i in 7:
			var a: float = -PI / 2 + s * (0.35 + i * 0.27 + flap * 0.75)
			spr("long", e["pos"] + Vector2(s * 5.0, -4) + u(a) * (24.0 + i * 3.0), a, 3.0 - i * 0.2, fade(Color("#ff7a2a") if i % 2 else Color("#ffd05a"), k))
	burst("bui", e["pos"] + Vector2(0, 8), 10, e["r"], k, Color("#ffe0b0"), 1.0)

func s_hoa3(e: Dictionary, k: float) -> void:
	var p: Vector2 = e["pos"]
	for i in 8:
		var a: float = TAU * i / 8.0 + float(e["n"]) * 0.4
		c.draw_line(p + u(a) * 26.0 * k, p + u(a) * (12.0 + 26.0 * sqrt(k)), fade(Color("#ffe27a") if i % 2 else Color("#ff4a20"), k), 3.0)
	spr("cua", p, float(e["n"]) * 1.1, 2.2 * (1.0 - k * 0.4), fade(Color.WHITE, k))
	burst("long", p, 5, 40.0, k, Color("#ff5a2a"), 1.2, e["n"])

# ---------- Roi Tran ----------
func s_moc0(e: Dictionary, k: float) -> void:
	var d: Vector2 = e["dir"]
	var o := d.orthogonal()
	var far: float = float(e["r"]) * minf(1.0, 0.35 + k * 2.2)
	for s in [-1.0, 1.0]:
		var p: Vector2 = e["pos"] + o * (5.0 * s + (float(e["n"]) - 2.0) * 3.0)
		c.draw_line(p + d * (far - 62.0 * (1.0 - k * 0.5)), p + d * far, fade(Color("#5d7a2a"), k), 4.5)
		c.draw_line(p + d * (far - 58.0 * (1.0 - k * 0.5)), p + d * far, fade(Color("#d8f08a"), k), 2.0)
		spr("la", p + d * (far + 3.0) + o * s * k * 10.0, d.angle() + s * 0.6, 1.3, fade(Color("#8fdc5a"), k))

func s_moc1(e: Dictionary, k: float) -> void:
	for i in 22:
		var a := TAU * i / 22.0 + k * 5.0 + h(i) * 0.3
		var r: float = float(e["r"]) * (0.3 + 0.75 * sqrt(k)) * (0.75 + 0.25 * h(i, 1.0))
		spr("la", e["pos"] + u(a) * r, a + PI / 2, 1.2 + 0.5 * h(i, 2.0), fade([Color("#9fdc6a"), Color("#5aa83a"), Color("#e2f0a0")][i % 3], k))

func g_moc2(e: Dictionary, k: float) -> void:
	for s in [-1.0, 1.0]:
		var v := u(PI / 2 + s * (0.75 + 0.12 * sin(k * 9.0)))
		c.draw_line(e["pos"] - v * 26.0, e["pos"] + v * 22.0, Color("#4d6a22"), 5.0)
		c.draw_line(e["pos"] - v * 25.0, e["pos"] + v * 21.0, Color("#d8f08a"), 2.0)

func s_moc2(e: Dictionary, k: float) -> void:
	for i in 3:
		spiral(e["pos"], float(e["r"]) * minf(1.0, k * 2.0 + 0.2), -5.0, -k * 7.0 + TAU * i / 3.0, fade(Color("#b8f07a"), k), 3.0)
	burst("la", e["pos"], 10, e["r"], k, Color("#8fdc5a"), 1.5)

func s_moc3(e: Dictionary, k: float) -> void:
	# moi nhip dung mot cong tre o mot phia
	for i in int(e["n"]):
		var p: Vector2 = e["pos"] + [Vector2(70, 6), Vector2(0, 66), Vector2(-70, 6), Vector2(0, -50)][i]
		var tall := 34.0 * minf(1.0, k * 5.0) if i == int(e["n"]) - 1 else 34.0
		var g := fade(Color("#8fc84a"), k)
		for x in [-15.0, 15.0]:
			c.draw_line(p + Vector2(x, 10), p + Vector2(x, 10 - tall), fade(Color("#3f6a24"), k), 6.0)
			c.draw_line(p + Vector2(x, 10), p + Vector2(x, 10 - tall), g, 3.0)
		c.draw_line(p + Vector2(-20, 13 - tall), p + Vector2(20, 13 - tall), fade(Color("#3f6a24"), k), 6.0)
		c.draw_line(p + Vector2(-20, 13 - tall), p + Vector2(20, 13 - tall), g, 3.0)
		spr("la", p + Vector2(-20, 8 - tall), 2.6, 1.3, g)
		spr("la", p + Vector2(20, 8 - tall), 0.5, 1.3, g)
	moon(e["pos"], float(e["n"]) * PI / 2 - PI / 2 + k, 0.9, float(e["r"]) * 0.95, 12.0, Color(fade(Color("#d8f08a"), k), 0.6 * (1.0 - k)))

# ---------- Nuoc Lach ----------
func s_thuy0(e: Dictionary, k: float) -> void:
	var d: Vector2 = e["dir"]
	for i in 6:
		ring(e["pos"] + d * float(e["r"]) * i / 5.0 + Vector2(0, 9), 5.0 + 14.0 * k + i, fade(Color("#bfeaff"), k), 1.8, 0.45)
	for i in 12:
		spr("giot", e["pos"] + d * float(e["r"]) * h(i) + d.orthogonal() * (h(i, 1.0) - 0.5) * 36.0 * k + Vector2(0, 6.0 - 26.0 * sin(PI * k) * h(i, 2.0)), 0.0, 1.0 + 0.5 * h(i, 3.0), fade(Color("#7fd0ff"), k))

func s_thuy1(e: Dictionary, k: float) -> void:
	var r: float = float(e["r"]) * (1.0 - 0.65 * k)
	for i in 4:
		spiral(e["pos"], r, 4.4, k * 9.0 + TAU * i / 4.0, fade(Color("#4aa8e8") if i % 2 else Color("#e0f6ff"), k), 4.0 - i % 2 * 2.0)
	for i in 10:
		spr("giot", e["pos"] + u(TAU * i / 10.0 + k * 7.0) * r * 1.05, 0.0, 1.3, fade(Color("#9fe0ff"), k))

func g_thuy2(e: Dictionary, k: float) -> void:
	var r := 22.0 + sin(k * 14.0) * 1.5
	c.draw_circle(e["pos"], r, Color(0.45, 0.8, 1, 0.3))
	ring(e["pos"], r, Color("#d8f4ff"), 2.0)
	c.draw_arc(e["pos"], r - 5.0, 3.6, 4.6, 8, Color.WHITE, 2.5)
	c.draw_circle(e["pos"] + Vector2(9, 10), 2.0, Color(1, 1, 1, 0.8))

func s_thuy2(e: Dictionary, k: float) -> void:
	for i in 14:
		var a := TAU * i / 14.0
		var p: Vector2 = e["pos"] + u(a) * float(e["r"]) * sqrt(k) + Vector2(0, -30.0 * sin(PI * k))
		c.draw_line(p, p - u(a) * 12.0 * (1.0 - k), fade(Color("#bfeaff"), k), 3.0)
		spr("giot", p, a - PI / 2, 1.6, fade(Color("#5ab8f0"), k))
	ring(e["pos"] + Vector2(0, 8), float(e["r"]) * k, fade(Color("#e0f6ff"), k), 3.0, 0.5)

func s_thuy3(e: Dictionary, k: float) -> void:
	var d: Vector2 = e["dir"]
	var o := d.orthogonal()
	for i in range(-2, 3):
		var p: Vector2 = e["pos"] + d * float(e["r"]) * (0.12 + 0.85 * minf(1.0, k * 1.3)) + o * i * 15.0 - d * absf(i) * 7.0
		c.draw_line(p - d * 46.0 * (1.0 - k * 0.4), p, Color(0.35, 0.7, 0.95, 0.4 * (1.0 - k)), 13.0)
		spr("song", p + Vector2(0, sin(k * 12.0 + i) * 3.0), 0.0, 1.5, fade(Color.WHITE, k * 0.8), false) if d.x >= 0.0 else spr("song", p + Vector2(0, sin(k * 12.0 + i) * 3.0), PI, 1.5, fade(Color.WHITE, k * 0.8), true)
	burst("giot", e["pos"] + d * float(e["r"]) * minf(1.0, k * 1.2), 8, 34.0, k, Color("#bfeaff"), 1.3, e["n"])

# ---------- Vat ----------
func s_tho0(e: Dictionary, k: float) -> void:
	crack(e["pos"] + Vector2(0, 8), 6, 30.0, k, Color("#4a3424"))
	for i in 8:
		spr("da", e["pos"] + Vector2((h(i) - 0.5) * 70.0 * sqrt(k), 6.0 - 40.0 * sin(PI * k) * (0.4 + h(i, 1.0))), k * 6.0 * h(i, 2.0), 1.0 + h(i, 3.0) * 0.8, fade(Color.WHITE, k))

func s_tho1(e: Dictionary, k: float) -> void:
	var a: float = Vector2(e["dir"]).angle()
	for i in 11:
		var t := i / 10.0
		if t > k * 2.2:
			continue
		spr("bui", e["pos"] + Vector2(0, 9) + u(a - 1.3 + 2.6 * t) * float(e["r"]) * 0.85 - Vector2(0, 7.0 * k), 0.0, 1.0 + 1.1 * k, fade(Color("#e0c08a"), k))
	moon(e["pos"] + Vector2(0, 9), a, 1.3, float(e["r"]) * 0.8, 7.0, Color(0.55, 0.38, 0.2, 0.7 * (1.0 - k)))

func s_tho2(e: Dictionary, k: float) -> void:
	var p: Vector2 = e["pos"] + Vector2(0, 9)
	ring(p, 34.0, fade(Color("#c8413c"), k), 4.0, 0.5)
	ring(p, 28.0, fade(Color("#ffd86a"), k), 2.5, 0.5)
	for s in [0.0, PI]:       # hai canh tay mua vong
		c.draw_arc(e["pos"], 20.0, k * 8.0 + s, k * 8.0 + s + 1.6, 12, fade(Color("#ffe9a8"), k), 5.0)
	up("sao", e["pos"], 12, 46.0, 44.0, k, Color("#ffd86a"), 1.0)

func s_tho3(e: Dictionary, k: float) -> void:
	var p: Vector2 = e["pos"] + Vector2(0, 8)
	ring(p, 76.0 * minf(1.0, k * 4.0), fade(Color("#c8413c"), k), 6.0, 0.7)
	ring(p, 66.0 * minf(1.0, k * 4.0), fade(Color("#ffd86a"), k), 3.0, 0.7)
	crack(p, 11, 74.0, k, Color("#3a2618"))
	for i in 12:
		var q := p + u(TAU * i / 12.0) * Vector2(66, 46)
		var y := 26.0 * sin(PI * minf(1.0, k * 1.5)) * (0.6 + 0.4 * h(i))
		spr("da", q - Vector2(0, y), h(i) * 3.0, 2.2, fade(Color.WHITE, k))
		spr("bui", q, 0.0, 1.2 + k, fade(Color("#e0c08a"), k + 0.2))

# ---------- Dao Tu Linh ----------
func s_kim0(e: Dictionary, k: float) -> void:
	var a: float = Vector2(e["dir"]).angle()
	var t := minf(1.0, k * 1.7)
	for i in range(11, -1, -1):
		var b := a - 1.5 + 3.0 * maxf(0.0, t - i * 0.055)
		var p: Vector2 = e["pos"] + u(b) * (46.0 + sin(i * 1.1 + k * 8.0) * 4.0)
		if i == 0:
			spr("rong", p, b + PI / 2, 1.5, fade(Color.WHITE, k), cos(b + PI / 2) < 0.0)
		else:
			c.draw_circle(p, 7.5 - i * 0.5, fade(Color("#2a6a8a"), k))
			c.draw_circle(p, 5.8 - i * 0.45, fade(Color("#7fe0d8") if i % 2 else Color("#d8fff4"), k))

func s_kim1(e: Dictionary, k: float) -> void:
	var d: Vector2 = e["dir"]
	var o := d.orthogonal()
	var p: Vector2 = e["pos"] + d * (float(e["r"]) + 10.0)
	for i in 5:
		var pts := PackedVector2Array()
		for j in 9:
			pts.append(p - d * (float(e["r"]) * 0.9 * j / 8.0) + o * ((i - 2) * 5.0 + sin(j * 1.2 + k * 14.0 + i) * 4.0))
		c.draw_polyline(pts, fade([Color("#ffd23f"), Color("#e8483a"), Color("#fff0b0")][i % 3], k), 2.5)
	spr("lan", p, 0.12 * sin(k * 16.0), 1.5 + 0.3 * sin(PI * k), fade(Color.WHITE, k * 0.8))

func g_kim2(e: Dictionary, k: float) -> void:
	spr("rua", e["pos"] + Vector2(0, 1), 0.0, 1.9 + 0.08 * sin(k * 12.0), Color(1, 1, 1, 0.72))

func s_kim2(e: Dictionary, k: float) -> void:
	for i in 10:
		var a := TAU * i / 10.0
		hexa(e["pos"] + u(a) * float(e["r"]) * sqrt(k), 9.0 * (1.0 - k * 0.5), fade(Color("#9fe0b0") if i % 2 else Color("#f0fff0"), k))
	spr("rua", e["pos"], 0.0, 1.8 + k, fade(Color(1, 1, 1), 0.35 + k))

func s_kim3(e: Dictionary, k: float) -> void:
	var n := clampi(int(e["n"]) - 1, 0, 3)
	var tone: Color = [Color("#7fe0d8"), Color("#ffd23f"), Color("#8fd89a"), Color("#ff8a5a")][n]
	var p: Vector2 = e["pos"] + [Vector2(46, -8), Vector2(-46, -8), Vector2(0, 44), Vector2(0, -52)][n]
	ring(e["pos"], float(e["r"]) * minf(1.0, 0.3 + k * 1.4), fade(tone, k), 4.0)
	moon(e["pos"], [0.0, PI, PI / 2, -PI / 2][n], 1.0, float(e["r"]) * 0.9, 16.0, Color(tone, 0.55 * (1.0 - k)))
	spr(["rong", "lan", "rua", "phuong"][n], p, 0.0, (1.5 if n else 1.8) + 0.4 * sin(PI * k), fade(Color.WHITE, k * 0.9))
	burst("sao", p, 6, 34.0, k, tone, 1.0, n)

# ---------- the cua ban dong hanh ----------
func f_coc(e: Dictionary, k: float) -> void:
	for i in 3:
		ring(e["pos"] + Vector2(0, 8), 34.0 * clampf(k * 1.5 - i * 0.2, 0.0, 1.0), fade(Color("#a8f0a0"), k), 2.5, 0.5)
	burst("giot", e["pos"], 9, 36.0, k, Color("#7fd8c0"), 1.3)

func f_cua(e: Dictionary, k: float) -> void:
	var g := 0.9 * (1.0 - minf(1.0, k * 3.0))
	for s in [-1.0, 1.0]:
		moon(e["pos"] + Vector2(s * (3.0 + g * 14.0), 0), 0.0 if s > 0.0 else PI, 1.7, 19.0, 9.0, fade(Color("#ff6a4a"), k))
		c.draw_arc(e["pos"] + Vector2(s * (3.0 + g * 14.0), 0), 19.0, (0.0 if s > 0.0 else PI) - 1.7, (0.0 if s > 0.0 else PI) + 1.7, 14, fade(Color("#5a1a14"), k), 1.5)

func f_ong(e: Dictionary, k: float) -> void:
	var d: Vector2 = e["dir"]
	for i in 7:
		var p: Vector2 = e["pos"] + d.orthogonal() * (i - 3) * 5.0 - d * (40.0 * (1.0 - minf(1.0, k * 2.5)) + h(i) * 10.0)
		c.draw_line(p - d * 13.0, p, fade(Color("#3a2a10"), k), 3.5)
		c.draw_line(p - d * 12.0, p, fade(Color("#ffe14d"), k), 1.8)

func f_gau(e: Dictionary, k: float) -> void:
	crack(e["pos"] + Vector2(0, 9), 5, 26.0, k, Color("#4a3424"))
	burst("bui", e["pos"] + Vector2(0, 6), 8, 34.0, k, Color("#d8b888"), 1.6)

func f_cop(e: Dictionary, k: float) -> void:
	var d: Vector2 = e["dir"]
	for i in range(-1, 2):
		var p: Vector2 = e["pos"] + d.orthogonal() * i * 9.0
		var v := (d + d.orthogonal() * 0.8).normalized() * 22.0
		var t := minf(1.0, k * 3.5)
		c.draw_line(p - v, p - v + v * 2.0 * t, fade(Color("#7a2a10"), k), 5.0)
		c.draw_line(p - v, p - v + v * 2.0 * t, fade(Color("#ffb04a"), k), 2.5)

# ---------- ban dong hanh chuong 2 ----------
func f_son(e: Dictionary, k: float) -> void:
	for i in 7:
		var p: Vector2 = e["pos"] + u(TAU * i / 7.0 + 0.3) * Vector2(1.0, 0.7) * maxf(34.0, float(e["r"]) * 0.7)
		var y := 26.0 * sin(PI * minf(1.0, k * 1.2)) * (0.7 + 0.5 * h(i))
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(-13, 6), p + Vector2(0, 6 - y), p + Vector2(13, 6)]), fade(Color("#4a5a38"), k))
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(-9, 6), p + Vector2(0, 8 - y), p + Vector2(2, 6)]), fade(Color("#a8b878"), k))

func f_giong(e: Dictionary, k: float) -> void:
	var r: float = maxf(58.0, e["r"])
	var a := -2.0 + k * 7.0
	for i in 7:
		var q := u(a - i * 0.16)
		c.draw_line(e["pos"] + q * 12.0, e["pos"] + q * r, Color(fade(Color("#f0d050"), k), (1.0 - k) * (1.0 - i * 0.13)), 5.0 - i * 0.5)
		spr("la", e["pos"] + q * r, a - i * 0.16 + 0.7, 1.7, fade(Color("#d8e86a"), k + i * 0.1))

func f_lieu(e: Dictionary, k: float) -> void:
	for s in [-1.0, 1.0]:
		var y := absf(sin(k * PI * 2.0 + (0.0 if s < 0.0 else PI / 2))) * 16.0
		var p: Vector2 = e["pos"] + Vector2(s * 15.0, -6.0 - y)
		if s < 0.0:
			c.draw_rect(Rect2(p - Vector2(10, 10), Vector2(20, 20)), fade(Color("#3f7a34"), k))
			for i in 3:
				c.draw_line(p + Vector2(-10, -5 + i * 5), p + Vector2(10, -5 + i * 5), fade(Color("#a8d87a"), k), 1.0)
			c.draw_line(p + Vector2(0, -10), p + Vector2(0, 10), fade(Color("#f0e6c0"), k), 1.5)
		else:
			c.draw_circle(p, 11.0, fade(Color("#d8d0b8"), k))
			c.draw_circle(p - Vector2(1, 1), 9.5, fade(Color("#ffffff"), k))
	burst("bui", e["pos"] + Vector2(0, 8), 6, 28.0, k, Color("#f4ecd8"), 1.0)

func f_tiem(e: Dictionary, k: float) -> void:
	for i in 5:
		var a := TAU * i / 5.0 + k * 3.0
		var p: Vector2 = e["pos"] + u(a) * (12.0 + 26.0 * k)
		moon(p, a, 1.5, 11.0, 12.0, fade(Color("#3f9a4a"), k))
		moon(p, a, 1.4, 8.5, 9.0, fade(Color("#ff5a55"), k))

func f_chu(e: Dictionary, k: float) -> void:
	var p: Vector2 = e["pos"] + Vector2(0, -18.0 + 6.0 * k)
	var w := 30.0 * minf(1.0, 0.4 + k * 3.0)
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(-w, 10), p + Vector2(0, -14), p + Vector2(w, 10)]), fade(Color("#c8b478"), k))
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(-w * 0.85, 8), p + Vector2(0, -12), p + Vector2(w * 0.3, 8)]), fade(Color("#fff4c8"), k))
	c.draw_line(e["pos"] + Vector2(-30, 14), e["pos"] + Vector2(-30, 14) + Vector2(60, -8) * minf(1.0, k * 3.0), fade(Color("#8a6232"), k), 3.5)

func f_tan(e: Dictionary, k: float) -> void:
	var pts: Array = []
	for i in 3:
		pts.append(e["pos"] + u(-PI / 2 + TAU * i / 3.0 + k * 1.5) * (30.0 - 12.0 * k))
	for i in 3:
		c.draw_line(pts[i], pts[(i + 1) % 3], fade(Color("#d8f0b0"), k), 2.0)
	c.draw_circle(pts[0], 7.0, fade(Color("#d8d8e4"), k))
	c.draw_circle(pts[1], 6.0, fade(Color("#e8923a"), k))
	spr("la", pts[2], k * 2.0, 2.4, fade(Color("#5ab048"), k))

func f_su(e: Dictionary, k: float) -> void:
	for i in 4:
		var d := Vector2(1 if i % 2 else -1, 0)
		var p: Vector2 = e["pos"] + Vector2(-46.0 + 92.0 * k, -22.0 + i * 12.0) * Vector2(d.x, 1.0)
		spr("long", p, 0.0 if d.x > 0.0 else PI, 1.8, fade(Color.WHITE, k))
		c.draw_line(p - d * 26.0, p - d * 8.0, fade(Color("#d88ac8"), k), 1.5)
	var f := PackedVector2Array()
	for i in 7:
		f.append(e["pos"] + Vector2(i * 5.0, -36.0 + sin(k * 14.0 + i) * 3.0))
	for i in range(6, -1, -1):
		f.append(e["pos"] + Vector2(i * 5.0, -22.0 + sin(k * 14.0 + i) * 3.0))
	c.draw_colored_polygon(f, fade(Color("#a04a8a"), k))

func f_ly(e: Dictionary, k: float) -> void:
	var a := -PI / 2 + minf(1.0, k * 2.5) * 2.2
	moon(e["pos"], a, 1.1, 48.0, 20.0, fade(Color("#7a90b4"), k))
	moon(e["pos"], a, 0.95, 46.0, 9.0, fade(Color("#eef4ff"), k))
	crack(e["pos"] + Vector2(0, 10), 7, 38.0, k, Color("#3a3444"))

func f_vua(e: Dictionary, k: float) -> void:
	spiral(e["pos"], 44.0 * minf(1.0, 0.3 + k * 1.6), 13.0, k * 5.0, fade(Color("#7a4a1a"), k), 5.0)
	spiral(e["pos"], 44.0 * minf(1.0, 0.3 + k * 1.6), 13.0, k * 5.0, fade(Color("#ffd86a"), k), 2.5)
	for i in 3:
		var d := u(float(Vector2(e["dir"]).angle()) + (i - 1) * 0.5)
		c.draw_line(e["pos"] + d * (20.0 + 60.0 * k), e["pos"] + d * (38.0 + 60.0 * k), fade(Color("#fff0b0"), k), 2.5)

func f_my(e: Dictionary, k: float) -> void:
	for i in 14:
		var a := TAU * i / 14.0 + k * 1.2
		spr("long", e["pos"] + u(a) * Vector2(1.0, 0.75) * (14.0 + 24.0 * k), a + PI / 2, 1.5, fade(Color.WHITE, k))
	c.draw_circle(e["pos"] + Vector2(0, -26), 6.0, fade(Color("#d8e4f4"), k))
	c.draw_circle(e["pos"] + Vector2(-1, -27), 3.5, fade(Color.WHITE, k))

# chuong 3
func f_so(e: Dictionary, k: float) -> void:
	for i in 3:
		var q := fmod(k * 1.6 + i * 0.3, 1.0)
		ring(e["pos"], 12.0 + float(e["r"]) * 0.8 * q, fade(Color("#d9c26a"), maxf(k, q)), 2.0, 0.7)
	for i in 6:                      # not nhac
		var a := TAU * i / 6.0 + k * 2.0
		var p: Vector2 = e["pos"] + u(a) * (16.0 + 34.0 * k) + Vector2(0, sin(k * 12.0 + i) * 5.0)
		c.draw_circle(p, 3.0, fade(Color("#fff0b0"), k))
		c.draw_line(p + Vector2(2.5, 0), p + Vector2(2.5, -10), fade(Color("#fff0b0"), k), 1.5)

func f_tam(e: Dictionary, k: float) -> void:
	for i in 5:                      # soi chi do dan qua dan lai
		var a := PI * i / 5.0 + k * 0.6
		c.draw_line(e["pos"] + u(a) * 34.0, e["pos"] - u(a) * 34.0, fade(Color("#e0506a"), k), 1.5)
	var s := sin(k * PI * 4.0)
	moon(e["pos"] + Vector2(34.0 * s, 0), 0.0 if s > 0.0 else PI, 1.3, 10.0, 9.0, fade(Color("#c8925a"), k))
	up("la", e["pos"], 8, 60.0, 44.0, k, Color("#f5b52e"), 1.2)

func f_sanh(e: Dictionary, k: float) -> void:
	var a := -PI / 2 + minf(1.0, k * 2.8) * 2.6
	moon(e["pos"], a, 1.0, 46.0, 22.0, fade(Color("#d8a860"), k))
	moon(e["pos"], a, 0.8, 43.0, 10.0, fade(Color("#fff6d8"), k))
	for i in 4:                      # day dan rung
		var y: float = -24.0 + i * 5.0
		var pts := PackedVector2Array()
		for j in 13:
			pts.append(e["pos"] + Vector2(-36.0 + j * 6.0, y + sin(j * 1.1 + k * 40.0 + i) * 3.0 * (1.0 - k)))
		c.draw_polyline(pts, fade(Color("#ffe08a"), k), 1.2)

func f_khoai(e: Dictionary, k: float) -> void:
	var d: Vector2 = Vector2(e.get("dir", Vector2.RIGHT))
	if d == Vector2.ZERO:
		d = Vector2.RIGHT
	var n := int(minf(1.0, k * 2.2) * 9.0)
	for i in n:                      # tung dot tre khop vao nhau
		var p: Vector2 = e["pos"] + d * (i * 11.0 - 44.0)
		c.draw_line(p, p + d * 10.0, fade(Color("#3f6a2a"), k), 9.0)
		c.draw_line(p + d, p + d * 9.0, fade(Color("#93c25a") if i % 2 else Color("#7fae4a"), k), 6.0)
		c.draw_line(p + d.orthogonal() * 4.5, p - d.orthogonal() * 4.5, fade(Color("#e8f0b0"), k), 2.0)

func f_vong(e: Dictionary, k: float) -> void:
	for i in 6:
		var a := TAU * i / 6.0 + 0.3
		spr("da", e["pos"] + u(a) * (40.0 - 24.0 * minf(1.0, k * 2.5)), a, 2.0, fade(Color("#b8b4c8"), k))
	crack(e["pos"] + Vector2(0, 10), 6, 32.0, k, Color("#4a4654"))
	ring(e["pos"], 26.0, fade(Color("#e8e4f4"), k), 3.0)

func f_cuoi(e: Dictionary, k: float) -> void:
	var a := k * 14.0
	var p: Vector2 = e["pos"] + u(-PI / 2 + k * TAU) * Vector2(40.0, 20.0)
	c.draw_line(p - u(a) * 8.0, p + u(a) * 8.0, fade(Color("#8a6242"), k), 3.0)
	moon(p + u(a) * 7.0, a, 1.2, 7.0, 6.0, fade(Color("#eef4ff"), k))
	c.draw_circle(e["pos"] + Vector2(0, -30), 13.0, fade(Color("#fff4c0"), k + 0.25))
	burst("la", e["pos"], 9, 40.0, k, Color("#6fc46f"), 1.8)

# chuong 4
func f_hanh(e: Dictionary, k: float) -> void:
	var mo := minf(1.0, k * 2.5)              # quat nga khep roi mo
	var o: Vector2 = e["pos"] + Vector2(0, 8)
	for i in 9:
		var a := -PI / 2 + (i - 4) * 0.26 * mo
		var b := -PI / 2 + (i - 3) * 0.26 * mo
		if i < 8:
			c.draw_colored_polygon(PackedVector2Array([o + u(a) * 12.0, o + u(a) * 40.0, o + u(b) * 40.0 + Vector2(0.1, 0.1), o + u(b) * 12.0 + Vector2(0.1, 0)]), fade(Color("#f8f0e0") if i % 2 else Color("#f0c0c8"), k))
		c.draw_line(o, o + u(a) * 42.0, fade(Color("#c8324a"), k), 1.5)
	burst("la", e["pos"], 8, 44.0, k, Color("#ff9ab0"), 1.3)

func f_tolich(e: Dictionary, k: float) -> void:
	var roi := minf(1.0, k * 3.0)
	for i in 3:
		var p: Vector2 = e["pos"] + Vector2((i - 1) * 24.0, 10.0 - absf(i - 1) * 6.0)
		var y := -60.0 * (1.0 - roi)
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(-4, y - 34), p + Vector2(4, y - 34), p + Vector2(4, y - 5), p + Vector2(0, y + 3), p + Vector2(-4, y - 5)]), fade(Color("#8a6242"), k))
		c.draw_rect(Rect2(p + Vector2(-5, y - 30), Vector2(10, 3)), fade(Color("#bfe8f4"), k))
	for i in 3:
		ring(e["pos"] + Vector2(0, 10), (14.0 + 14.0 * i) * (0.4 + k), fade(Color("#7fd0e8"), k), 2.0, 0.5)

func f_thandc(e: Dictionary, k: float) -> void:
	for i in 3:
		var q := clampf(k * 1.5 - i * 0.18, 0.0, 1.0)
		if q > 0.0:
			ring(e["pos"], 12.0 + float(e["r"]) * q, fade(Color("#ffd86a"), q), 3.5 - i, 0.72)
	c.draw_circle(e["pos"], 15.0, fade(Color("#b98a3a"), k))
	c.draw_circle(e["pos"], 12.0, fade(Color("#f0d080"), k))
	for i in 10:                     # ngoi sao giua mat trong
		c.draw_line(e["pos"], e["pos"] + u(TAU * i / 10.0) * 10.0, fade(Color("#8a5a1a"), k), 1.5)

func f_phuc(e: Dictionary, k: float) -> void:
	for i in 6:                      # sau nhat dao luan phien
		var q := clampf(k * 7.0 - i, 0.0, 1.0)
		if q > 0.0 and k * 7.0 - i < 3.0:
			var s := 1.0 if i % 2 else -1.0
			moon(e["pos"], s * (0.7 + i * 0.12) - PI / 2 + s * q * 0.6, 0.9, 34.0 + i * 1.5, 9.0, fade(Color("#f4f8ff") if i % 2 else Color("#c8d0e4"), k))
	c.draw_circle(e["pos"] + Vector2(2, -30), 7.0, fade(Color("#d0a078"), k))
	c.draw_rect(Rect2(e["pos"] + Vector2(-5, -36), Vector2(14, 3)), fade(Color("#e6ebf7"), k))

func f_nuong(e: Dictionary, k: float) -> void:
	var o: Vector2 = e["pos"] + Vector2(0, -36)
	for i in 5:                      # dam may
		c.draw_circle(o + Vector2((i - 2) * 11.0, absf(i - 2) * 2.5), 10.0 - absf(i - 2) * 1.5, fade(Color("#d8ccf0"), k))
	for i in 9:                      # mua
		var y := fmod(k * 90.0 + i * 17.0, 44.0)
		c.draw_line(o + Vector2((i - 4) * 6.0, 8.0 + y), o + Vector2((i - 4) * 6.0 - 1.5, 15.0 + y), fade(Color("#8fd0ff"), k), 1.5)
	if fmod(k * 6.0, 1.0) < 0.45:      # chop
		c.draw_polyline(PackedVector2Array([o + Vector2(4, 6), o + Vector2(-5, 20), o + Vector2(3, 22), o + Vector2(-6, 42)]), fade(Color("#fff2a0"), k), 2.5)

func f_mye(e: Dictionary, k: float) -> void:
	for s in 2:                      # dai khan cuon nhu song
		var pts := PackedVector2Array()
		for i in 22:
			var a := i * 0.42 + k * 7.0 + s * PI
			pts.append(e["pos"] + u(a) * Vector2(1.0, 0.6) * (44.0 - i * 1.7) * (1.1 - 0.4 * k) + Vector2(0, sin(i * 0.9 + k * 12.0) * 3.0))
		c.draw_polyline(pts, fade(Color("#7a4a9a"), k), 5.0)
		c.draw_polyline(pts, fade(Color("#f0e0ff") if s else Color("#f0c050"), k), 2.0)

# chuong 5
func f_thuta(e: Dictionary, k: float) -> void:
	var s := "đẻđấtđẻnước"                # loi mo bay thanh vong
	for i in s.length():
		var a := TAU * i / s.length() + k * 2.0
		var p: Vector2 = e["pos"] + u(a) * Vector2(34.0, 20.0) * (0.6 + 0.6 * k) + Vector2(0, -12)
		c.draw_string_outline(c.game.font, p, s[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 4, fade(Color("#3a2a1c"), k))
		c.draw_string(c.game.font, p, s[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, fade(Color("#ffd98a"), k))
	ring(e["pos"], 26.0 + 10.0 * k, fade(Color("#d9b070"), k), 2.0, 0.6)

func f_damsan(e: Dictionary, k: float) -> void:
	for i in 12:                       # mat troi moc sau nhat dao
		var d := u(TAU * i / 12.0 + k)
		c.draw_line(e["pos"] + d * (14.0 + 10.0 * k), e["pos"] + d * (22.0 + 26.0 * k), fade(Color("#ffd23f"), k), 3.0)
	c.draw_circle(e["pos"], 14.0 * (1.0 - k * 0.5), fade(Color("#ff8a3a"), k))
	moon(e["pos"], -1.2 + k * 2.4, 1.1, 38.0, 12.0, fade(Color("#fff0b0"), k))

func f_om(e: Dictionary, k: float) -> void:
	var o: Vector2 = e["pos"] + Vector2(0, -34.0 - 14.0 * k)       # sao Mai moc
	for i in 4:
		var d := u(PI / 2 * i)
		c.draw_colored_polygon(PackedVector2Array([o + d * 17.0, o + d.orthogonal() * 3.5, o - d.orthogonal() * 3.5]), fade(Color("#fff6c8"), k))
	c.draw_circle(o, 5.0, fade(Color.WHITE, k))
	burst("bui", e["pos"], 9, 40.0, k, Color("#8a6a4a"), 1.5)
	ring(e["pos"], 40.0 * k, fade(Color("#6fc8c0"), k), 2.5, 0.6)

func f_dit(e: Dictionary, k: float) -> void:
	for i in 3:                        # ba nhip riu dong
		var q := clampf(k * 4.0 - i, 0.0, 1.0)
		if q > 0.0:
			moon(e["pos"], -PI / 2 + (i - 1) * 1.0 + q * 0.5, 0.8, 24.0 + i * 8.0, 10.0, fade(Color("#e8a060") if i % 2 else Color("#ffd8a0"), k))
	burst("da", e["pos"], 7, 40.0, k, Color("#d8dce8"), 1.1)

func f_ailac(e: Dictionary, k: float) -> void:
	for s in 3:                        # luong cay lat dat
		var y := (s - 1) * 15.0
		c.draw_line(e["pos"] + Vector2(-52, y), e["pos"] + Vector2(-52.0 + 104.0 * minf(1.0, k * 1.6), y), fade(Color("#5a3a24"), k), 7.0)
		c.draw_line(e["pos"] + Vector2(-52, y - 3), e["pos"] + Vector2(-52.0 + 104.0 * minf(1.0, k * 1.6), y - 3), fade(Color("#c89a68"), k), 2.0)
	burst("da", e["pos"], 9, 54.0, k, Color("#a87a50"), 1.5)

func f_dnoi(e: Dictionary, k: float) -> void:
	for s in [-1.0, 1.0]:              # nha rong dung len
		c.draw_line(e["pos"] + Vector2(s * 30.0, 8), e["pos"] + Vector2(s * 9.0, 8.0 - 52.0 * minf(1.0, k * 2.0)), fade(Color("#d8b070"), k), 4.0)
	c.draw_line(e["pos"] + Vector2(-9, 8.0 - 52.0 * minf(1.0, k * 2.0)), e["pos"] + Vector2(9, 8.0 - 52.0 * minf(1.0, k * 2.0)), fade(Color("#ffe9a8"), k), 4.0)
	moon(e["pos"], PI * k, 0.9, 30.0, 8.0, fade(Color("#8fdf7a"), k))

func f_tho(e: Dictionary, k: float) -> void:
	for i in 4:                        # nhay bon nhip
		var q := clampf(k * 4.5 - i, 0.0, 1.0)
		var a: Vector2 = e["pos"] + Vector2(-36.0 + 24.0 * i, 8.0 - 10.0 * (i % 2))
		if q > 0.0:
			c.draw_arc(a + Vector2(12, 0), 12.0, PI, PI + PI * q, 12, fade(Color("#ffffff"), k), 2.5)
			ring(a, 7.0 * q, fade(Color("#f0a8b0"), k), 1.5, 0.5)

# chuong 6
const NAM_DA := [Color("#e6ebf7"), Color("#86d65a"), Color("#5ab8ff"), Color("#ff7a3a"), Color("#e0b04a")]
func f_nuoa(e: Dictionary, k: float) -> void:
	var o: Vector2 = e["pos"] + Vector2(0, -20)
	var va := minf(1.0, k * 1.7)           # nam vien da bay vao bit khe nut
	var ho := PackedVector2Array()
	for i in 9:
		ho.append(o + Vector2(-40.0 + 10.0 * i, 5.0 * (1 if i % 2 else -1)))
	c.draw_polyline(ho, fade(Color("#1d1a3a"), k), 7.0 * (1.0 - va) + 1.5)
	c.draw_polyline(ho, fade(Color("#fff6c8"), k), 1.5 + 2.0 * va)
	for i in 5:
		var q: Vector2 = (o + u(TAU * i / 5.0 - 1.57 + k * 2.0) * 50.0).lerp(o + Vector2(-32.0 + 16.0 * i, 0), va)
		c.draw_circle(q, 6.5, fade(Color("#1d1a26"), k))
		c.draw_circle(q, 5.5, fade(NAM_DA[i], k))
		c.draw_circle(q - Vector2(1.5, 1.5), 2.0, fade(Color.WHITE, k))
	ring(e["pos"], 48.0 * va, fade(Color("#9fe8c8"), k), 2.5, 0.6)

func f_khoaphu(e: Dictionary, k: float) -> void:
	var d := Vector2(e["dir"])
	var o: Vector2 = e["pos"] + d * (-40.0 + 96.0 * k) + Vector2(0, -14.0 - 14.0 * sin(PI * k))     # mat troi chay truoc
	for i in 10:
		var v := u(TAU * i / 10.0 + k * 5.0)
		c.draw_line(o + v * 11.0, o + v * 17.0, fade(Color("#ffb03a"), k), 2.5)
	c.draw_circle(o, 9.5, fade(Color("#ffd84a"), k))
	for i in 5:                        # vet gay duoi theo
		var q: Vector2 = o - d * (22.0 + 11.0 * i) + Vector2(0, 12)
		c.draw_line(q + d.orthogonal() * 13.0 - d * 6.0, q - d.orthogonal() * 13.0 + d * 6.0, fade(Color("#c8763a", 0.9 - 0.16 * i), k), 3.5)
	burst("bui", e["pos"] + Vector2(0, 8), 7, 40.0, k, Color("#e0ba76"), 1.4)

func f_tinhve(e: Dictionary, k: float) -> void:
	for i in 5:                        # mo lien tay
		var q := clampf(k * 6.0 - i, 0.0, 1.0)
		if q > 0.0 and q < 1.0 or i == 4 and q > 0.0:
			var a: Vector2 = e["pos"] + Vector2(-16.0 + 8.0 * i, -6.0 + 7.0 * (i % 2))
			c.draw_colored_polygon(PackedVector2Array([a, a + Vector2(-5, -26), a + Vector2(5, -26)]), fade(Color.WHITE, k * 0.6))
			ring(a, 9.0 * q, fade(Color("#8fdcff"), k), 2.0, 0.6)
	for i in 8:                        # soi roi tung vien
		var t := clampf(k * 1.9 - i * 0.1, 0.0, 1.0)
		var g: Vector2 = e["pos"] + Vector2(-35.0 + 10.0 * i, 8.0 - 58.0 * (1.0 - t * t) + 6.0 * (i % 3))
		c.draw_circle(g, 3.6, fade(Color("#1d1a26"), k))
		c.draw_circle(g, 2.8, fade(Color("#b4b6c4"), k))

func f_daivu(e: Dictionary, k: float) -> void:
	var d := Vector2(e["dir"])
	var n := d.orthogonal()
	var dai := 100.0 * minf(1.0, k * 1.8)
	var lo := PackedVector2Array()       # mot nhanh song mo ra
	for i in 14:
		var x := dai * i / 13.0
		lo.append(e["pos"] + d * (x - 38.0) + n * sin(x * 0.11) * 7.0)
	c.draw_polyline(lo, fade(Color("#6a5a44"), k), 19.0)
	c.draw_polyline(lo, fade(Color("#3f8ac8"), k), 13.0)
	for i in 6:
		var j := int(fmod(k * 26.0 + i * 2.3, 13.0))
		c.draw_line(lo[j], lo[j].lerp(lo[mini(j + 1, 13)], 0.9), fade(Color("#d8f4ff"), k), 2.0)
	burst("giot", lo[13], 7, 26.0, k, Color("#bfe8ff"), 1.3)
	for s in [-1.0, 1.0]:              # dat hat sang hai bo
		for i in 4:
			spr("da", e["pos"] + d * (-24.0 + 22.0 * i) + n * s * (12.0 + 16.0 * k), i, 1.1, fade(Color("#a88a60"), k))

func f_banco(e: Dictionary, k: float) -> void:
	var o: Vector2 = e["pos"]
	var mo := 26.0 * clampf(k * 2.2 - 0.4, 0.0, 1.0)      # tren la troi, duoi la dat
	for s in [-1.0, 1.0]:
		var nua := PackedVector2Array()
		for i in 13:
			nua.append(o + Vector2(0, s * mo) + Vector2(cos(PI * i / 12.0) * 44.0, s * sin(PI * i / 12.0) * 24.0))
		c.draw_colored_polygon(nua, fade(Color("#9fc8ff", 0.55) if s < 0.0 else Color("#a8794a", 0.75), k))
		c.draw_line(o + Vector2(-44, s * mo), o + Vector2(44, s * mo), fade(Color("#fff0b0"), k), 2.5)
	moon(o, -PI / 2 + PI * minf(1.0, k * 2.4), 0.8, 48.0, 13.0, fade(Color("#f4f0e0"), k))
	crack(o, 5, 40.0, k, Color("#fff6d8"))

func f_haunghe(e: Dictionary, k: float) -> void:
	for i in 9:                        # chin mat troi tat dan
		var d := u(PI + PI * i / 8.0)
		var o: Vector2 = e["pos"] + d * Vector2(52.0, 46.0) + Vector2(0, 6)
		var t := clampf(k * 3.4 - i * 0.22, 0.0, 1.0)
		if t < 1.0:
			c.draw_circle(o, 7.5, fade(Color("#ff9a3a"), k * 0.5))
			c.draw_circle(o, 5.0, fade(Color("#ffe88a"), k * 0.5))
			var q: Vector2 = e["pos"].lerp(o, t)
			c.draw_line(q - d * 13.0, q, fade(Color("#f8f0d8"), k * 0.4), 2.5)
			c.draw_colored_polygon(PackedVector2Array([q + d * 5.0, q + d.orthogonal() * 3.0, q - d.orthogonal() * 3.0]), fade(Color("#ff5a3a"), k * 0.4))
		else:
			c.draw_circle(o + Vector2(0, 10.0 * k), 4.5, fade(Color("#4a3038"), k))
			c.draw_arc(o, 7.0, 0, TAU, 14, fade(Color("#c8a08a"), k), 1.2)

func f_hinhthien(e: Dictionary, k: float) -> void:
	var a := k * TAU * 1.5               # riu mot ben, khien mot ben, xoay tron
	for i in 4:
		moon(e["pos"], a - i * 0.4, 0.55, 36.0, 10.0, fade(Color("#e8ecf4", 1.0 - i * 0.24), k))
	var q: Vector2 = e["pos"] + u(a + PI) * Vector2(25.0, 18.0)
	c.draw_circle(q, 11.0, fade(Color("#1d1a26"), k))
	c.draw_circle(q, 9.5, fade(Color("#a83a2a"), k))
	c.draw_circle(q, 4.0, fade(Color("#f0c850"), k))
	ring(e["pos"], 30.0 + 18.0 * k, fade(Color("#ffb27a"), k), 3.0, 0.6)
	burst("sao", e["pos"], 6, 44.0, k, Color("#ffe9b0"), 1.1)

func f_congc(e: Dictionary, k: float) -> void:
	var d := Vector2(e["dir"])
	var o: Vector2 = e["pos"] + d * 20.0
	var h := minf(1.0, k * 3.0)
	for i in 3:                        # vai huc toi
		moon(e["pos"] - d * (30.0 * (1.0 - h) + 9.0 * i), d.angle(), 0.95, 26.0, 9.0, fade(Color("#5ac8f0", 1.0 - i * 0.3), k))
	if h >= 1.0:                       # cot troi nut roi nga
		var ng := (k - 0.33) * 1.1
		var t := Vector2(0, -1).rotated(ng * (1.0 if d.x >= 0.0 else -1.0))
		var g := t.orthogonal() * 8.0
		c.draw_colored_polygon(PackedVector2Array([o - g, o + g, o + g + t * 46.0, o - g + t * 52.0]), fade(Color("#6a7088"), k))
		c.draw_colored_polygon(PackedVector2Array([o - g, o - g * 0.2, o - g * 0.2 + t * 49.0, o - g + t * 52.0]), fade(Color("#a0a6bc"), k))
		c.draw_polyline(PackedVector2Array([o + t * 8.0 - g, o + t * 16.0 + g * 0.3, o + t * 24.0 - g * 0.4, o + t * 34.0 + g]), fade(Color("#1d1a2c"), k), 2.0)
		burst("da", o, 9, 46.0, k, Color("#8a90a8"), 1.4)
		burst("giot", o, 6, 38.0, k, Color("#8fdcff"), 1.2)

# chuong 7
func f_nguulang(e: Dictionary, k: float) -> void:
	var d := Vector2(e["dir"])
	var g := sin(k * TAU * 1.5) * 0.5            # don ganh dua len dua xuong, hai dau hai thung con
	var o: Vector2 = e["pos"] + Vector2(0, -16) + d * (14.0 * sin(PI * k))
	var v := u(g) * 36.0
	c.draw_line(o - v, o + v, fade(Color("#5a3a1c"), k), 5.0)
	c.draw_line(o - v, o + v, fade(Color("#d8a860"), k), 2.5)
	for s in [-1.0, 1.0]:
		var q: Vector2 = o + v * s + Vector2(0, 17)
		for x in [-6.0, 6.0]:
			c.draw_line(o + v * s, q + Vector2(x, -4), fade(Color("#e8d8a8"), k), 1.2)
		c.draw_rect(Rect2(q - Vector2(9, 5), Vector2(18, 13)), fade(Color("#5a3a1c"), k))
		c.draw_rect(Rect2(q - Vector2(7.5, 3.5), Vector2(15, 10)), fade(Color("#a8743a"), k))
		c.draw_circle(q + Vector2(0, -7), 5.0, fade(Color("#1d1a26"), k))
		c.draw_circle(q + Vector2(0, -7), 4.0, fade(Color("#f4c8a0"), k))
		moon(o + v * s, g + (0.0 if s > 0.0 else PI), 0.6, 20.0 + 14.0 * k, 6.0, fade(Color("#9ae07a"), k))
	burst("la", e["pos"], 6, 44.0, k, Color("#b8f07a"), 1.1)

func f_manhkh(e: Dictionary, k: float) -> void:
	var o: Vector2 = e["pos"] + Vector2(-42, -8)
	var n := minf(1.0, k * 1.6) * 7.0             # mui chi luon len luon xuong qua lop ao bong
	c.draw_rect(Rect2(o + Vector2(-2, -9), Vector2(88, 20)), Color(fade(Color("#e8f0fa"), k), 0.35 * (1.0 - k)))
	for i in 7:
		if n < i:
			break
		var t := minf(1.0, n - i)
		var a := o + Vector2(12.0 * i, 6.0 if i % 2 == 0 else -6.0)
		var b := o + Vector2(12.0 * (i + 1), -6.0 if i % 2 == 0 else 6.0)
		c.draw_line(a, a.lerp(b, t), fade(Color("#d84a4a") if i % 2 == 0 else Color("#ff9a8a"), k), 2.2)
		if t < 1.0 or i == 6:                      # cay kim o dau chi
			var q := a.lerp(b, t)
			var h2 := (b - a).normalized()
			c.draw_line(q, q + h2 * 15.0, fade(Color("#1d1a26"), k), 3.5)
			c.draw_line(q, q + h2 * 14.0, fade(Color("#f4f8ff"), k), 1.8)
	for i in 6:                        # nuoc mat roi
		var t2 := fposmod(k * 1.5 + h(i), 1.0)
		spr("giot", e["pos"] + Vector2(-30.0 + 12.0 * i, -26.0 + 40.0 * t2), 0.0, 1.0, fade(Color("#9fd4ff"), k))

func f_banha(e: Dictionary, k: float) -> void:
	var o: Vector2 = e["pos"] + Vector2(0, -6)
	for i in 5:                        # nam day dan rung, day duoi rung manh nhat
		var pts := PackedVector2Array()
		var bien := (2.0 + 1.6 * i) * (1.0 - k)
		for j in 21:
			var x := j / 20.0
			pts.append(o + Vector2(-48.0 + 96.0 * x, -14.0 + 7.0 * i + sin(PI * x) * sin(k * 60.0 + i) * bien))
		c.draw_polyline(pts, fade(Color("#fff2c0") if i < 4 else Color("#ffb84a"), k), 1.0 + 0.4 * i)
	for s in [-1.0, 1.0]:              # song am day ra hai ben: nui mot ben, nuoc mot ben
		for i in 3:
			var r := 16.0 + 40.0 * clampf(k * 1.4 - i * 0.18, 0.0, 1.0)
			moon(o + Vector2(s * 12.0, 0), 0.0 if s > 0.0 else PI, 0.7, r, 4.0, fade(Color("#8fdcff", 0.8) if s > 0.0 else Color("#e0c078", 0.8), k))
	for i in 4:                        # not nhac bay len
		var q: Vector2 = o + Vector2(-30.0 + 20.0 * i, -12.0 - 30.0 * k - 5.0 * (i % 2))
		c.draw_circle(q, 2.8, fade(Color("#ffe9a8"), k))
		c.draw_line(q + Vector2(2.4, 0), q + Vector2(2.4, -9), fade(Color("#ffe9a8"), k), 1.3)
		c.draw_line(q + Vector2(2.4, -9), q + Vector2(6.5, -6), fade(Color("#ffe9a8"), k), 1.3)

func f_bachxa(e: Dictionary, k: float) -> void:
	var d := Vector2(e["dir"])
	var n := d.orthogonal()
	var dau := -46.0 + 112.0 * minf(1.0, k * 1.5)
	var cu := e["pos"] + Vector2(0, -4) as Vector2
	var tr: Vector2 = cu + d * dau + n * sin(dau * 0.12) * 11.0
	for i in 16:                       # than ran nuoc, nho dan ve duoi
		var x := dau - 5.0 * i
		var q := cu + d * x + n * sin(x * 0.12) * 11.0
		var r := 8.0 * (1.0 - i / 18.0)
		c.draw_circle(q, r + 1.5, fade(Color("#4a8ac0"), k))
		c.draw_circle(q, r, fade(Color("#f0f8ff") if i % 3 else Color("#a8dcf8"), k))
	c.draw_circle(tr + d * 4.0, 8.0, fade(Color("#f8fcff"), k))
	for s in [-1.0, 1.0]:
		c.draw_circle(tr + d * 6.0 + n * s * 3.5, 1.6, fade(Color("#c02a3a"), k))
		c.draw_line(tr + d * 11.0, tr + d * 18.0 + n * s * 3.0, fade(Color("#e84a5a"), k), 1.3)
	for i in 3:
		ring(cu + d * (-20.0 + 26.0 * i), 8.0 + 18.0 * k, fade(Color("#8fdcff"), k), 1.5, 0.45)

func f_truongchi(e: Dictionary, k: float) -> void:
	var o: Vector2 = e["pos"] + Vector2(0, 4)
	var g := lerpf(-2.5, 0.6, minf(1.0, k * 2.2))      # mai cheo quat mot vong nguoc dong
	for i in 3:
		var a := g - i * 0.3
		c.draw_line(o + Vector2(0, -12), o + Vector2(0, -12) + u(a) * 34.0, fade(Color("#c89858", 1.0 - 0.35 * i), k), 3.0)
		c.draw_set_transform_matrix(goc * Transform2D(a, Vector2.ONE, 0.0, o + Vector2(0, -12) + u(a) * 40.0))
		c.draw_rect(Rect2(-8, -4, 17, 8), fade(Color("#8a5c2c", 1.0 - 0.35 * i), k))
		c.draw_set_transform_matrix(goc)
	for i in 3:                        # ba lop song bac ap toi
		var pts := PackedVector2Array()
		for j in 15:
			pts.append(o + Vector2(-46.0 + 6.6 * j, 9.0 * i - 4.0 + 4.0 * sin(j * 0.9 - k * 14.0 + i)))
		c.draw_polyline(pts, fade([Color("#dff0ff"), Color("#8fb4e8"), Color("#5f7fc0")][i], k), 3.0 - 0.5 * i)
	var t := o + Vector2(0, 16)          # bong trang vo tren mat nuoc
	for i in 4:
		c.draw_line(t + Vector2(-14.0 + 3.0 * i + 5.0 * sin(k * 9.0 + i), 3.5 * i - 5.0), t + Vector2(14.0 - 3.0 * i + 5.0 * sin(k * 9.0 + i), 3.5 * i - 5.0), fade(Color("#fff4c0"), k), 1.8)
	burst("giot", o, 6, 42.0, k, Color("#bfe0ff"), 1.1)

func buom(p: Vector2, rot: float, to: float, dap: float, col: Color) -> void:      # mot con buom, dap = do mo canh
	var m := 0.3 + 0.7 * absf(dap)
	c.draw_set_transform_matrix(goc * Transform2D(rot, Vector2(m, 1.0) * to, 0.0, p))
	for s in [-1.0, 1.0]:
		c.draw_colored_polygon(PackedVector2Array([Vector2(0, -1), Vector2(s * 5, -9), Vector2(s * 12, -9), Vector2(s * 12, -2), Vector2(s * 5, 2)]), col)
		c.draw_colored_polygon(PackedVector2Array([Vector2(0, 1), Vector2(s * 7, 2), Vector2(s * 9, 7), Vector2(s * 4, 10)]), col.darkened(0.2))
		c.draw_circle(Vector2(s * 9, -6), 1.8, Color(1, 1, 1, col.a))
	c.draw_line(Vector2(0, -6), Vector2(0, 7), Color(Color("#3a2030"), col.a), 1.8)
	c.draw_set_transform_matrix(goc)

func f_chucanh(e: Dictionary, k: float) -> void:
	var o: Vector2 = e["pos"] + Vector2(0, -10)
	for s in [0.0, PI]:                # hai con quan lay nhau roi cung bay len
		var vet := PackedVector2Array()
		for i in 12:
			var t := maxf(0.0, k - i * 0.03)
			vet.append(o + u(s + t * 9.0) * Vector2(30.0, 17.0) * (1.0 - 0.45 * t) + Vector2(0, 10.0 - 34.0 * t))
		c.draw_polyline(vet, fade(Color("#ffd8f0", 0.7) if s == 0.0 else Color("#fff0b0", 0.7), k), 2.0)
		buom(vet[0], 0.35 * cos(s + k * 9.0), 1.25, cos(k * 34.0 + s), fade(Color("#f08ac8") if s == 0.0 else Color("#ffd45a"), k))
	for i in 9:                        # phan canh roi lap lanh
		var t := fposmod(k * 1.2 + h(i), 1.0)
		c.draw_circle(o + Vector2((h(i, 2.0) - 0.5) * 76.0, -26.0 + 46.0 * t), 1.5, fade(Color("#ffe6fa"), maxf(k, t)))
	ring(e["pos"], 22.0 + 20.0 * k, fade(Color("#e8a0d0"), k), 1.8, 0.55)

func f_moclan(e: Dictionary, k: float) -> void:
	var d := Vector2(e["dir"])
	var n := d.orthogonal()
	var x := -50.0 + 104.0 * minf(1.0, k * 2.4)
	var o: Vector2 = e["pos"] + d * x + Vector2(0, -8)      # mui thuong
	for i in 3:
		c.draw_line(o - d * (48.0 + 12.0 * i) + n * (i - 1) * 9.0, o - d * (12.0 + 8.0 * i) + n * (i - 1) * 4.0, fade(Color("#ffffff", 0.75), k), 1.6)
	c.draw_line(o - d * 52.0, o, fade(Color("#3a1c1c"), k), 4.5)
	c.draw_line(o - d * 52.0, o, fade(Color("#b06a3a"), k), 2.4)
	c.draw_colored_polygon(PackedVector2Array([o + d * 17.0, o + n * 5.0, o - d * 4.0, o - n * 5.0]), fade(Color("#eef2ff"), k))
	for i in 5:                        # tua do phat nguoc lai
		var t := o - d * 4.0
		c.draw_line(t, t - d * (10.0 + 4.0 * h(i)) + n * (i - 2) * 4.0 + n * sin(k * 30.0 + i) * 2.0, fade(Color("#e83a3a"), k), 2.0)
	for i in 4:                        # vet mong ngua in tren dat
		if k * 9.0 > i:
			var q: Vector2 = e["pos"] + d * (-44.0 + 24.0 * i) + n * (5.0 if i % 2 else -5.0) + Vector2(0, 9)
			c.draw_arc(q, 4.5, d.angle() - 2.2, d.angle() + 2.2, 10, fade(Color("#6a4a2c"), k), 2.2)
			spr("bui", q - d * 14.0 * k, i, 0.8 + k, fade(Color("#d8c09a", 0.8), k))
	if k > 0.35:
		burst("sao", e["pos"] + d * 40.0, 5, 30.0, k, Color("#ffe9b0"), 1.2)

# ---------- ke not va ngu hanh noi don ----------
# chuong 9
func f_mato(e: Dictionary, k: float) -> void:        # den long do troi tren ba lop song
	var o: Vector2 = e["pos"]
	for j in 3:
		var pts := PackedVector2Array()
		for i in 21:
			pts.append(o + Vector2(-50.0 + 5.0 * i, 4.0 + 8.0 * j + 5.0 * sin(i * 0.7 + k * 12.0 + j)))
		c.draw_polyline(pts, fade([Color("#8fd8ff"), Color("#5ab0e8"), Color("#3a78c0")][j], k), 3.0)
	var q := o + Vector2(0, -16.0 - 6.0 * sin(k * PI))
	for i in 10:
		c.draw_line(q + u(TAU * i / 10.0 + k) * 10.0, q + u(TAU * i / 10.0 + k) * (20.0 + 26.0 * k), fade(Color("#ffe9a8"), k), 2.0)
	c.draw_circle(q, 9.5, fade(Color("#8a2a1c"), k))
	c.draw_circle(q, 8.0, fade(Color("#ff7a4a"), k))
	c.draw_circle(q, 4.0, fade(Color("#fff4c8"), k))

func f_natra(e: Dictionary, k: float) -> void:       # vong vang bay vong ra roi ve, keo vet lua
	var d := Vector2(e["dir"])
	var o: Vector2 = e["pos"] + Vector2(0, -6)
	var q := o + d * 52.0 * sin(PI * minf(1.0, k * 1.2)) + d.orthogonal() * 16.0 * sin(TAU * k)
	for i in 6:
		c.draw_circle(q - d * 6.0 * i * cos(PI * k), 6.0 - i * 0.8, fade(Color("#ff8a3a", 0.6 - 0.09 * i), k))
	c.draw_arc(q, 13.0, 0, TAU, 28, fade(Color("#7a4a10"), k), 6.0)
	c.draw_arc(q, 13.0, 0, TAU, 28, fade(Color("#ffd84a"), k), 3.6)
	c.draw_arc(q, 13.0, k * 20.0, k * 20.0 + 1.2, 8, fade(Color("#fffbe0"), k), 3.6)
	burst("lua", o + d * 40.0, 7, 34.0, k, Color("#ff9a4a"), 1.3)

func f_ngokhong(e: Dictionary, k: float) -> void:    # con xoay thanh hoa ba lop, khi long nhay ra
	var o: Vector2 = e["pos"] + Vector2(0, -6)
	for i in 4:
		var g := k * 22.0 + PI * i / 4.0
		c.draw_line(o - u(g) * 34.0, o + u(g) * 34.0, fade(Color("#b8322a", 1.0 - 0.2 * i), k), 4.0)
		for s in [-1.0, 1.0]:
			c.draw_line(o + u(g) * 27.0 * s, o + u(g) * 35.0 * s, fade(Color("#ffd84a", 1.0 - 0.2 * i), k), 4.0)
	ring(o, 36.0 + 8.0 * k, fade(Color("#ffe9a8"), k), 2.0)
	for i in 3:
		var q := o + u(TAU * i / 3.0 - 0.6) * (16.0 + 40.0 * k) + Vector2(0, -16.0 * sin(PI * k))
		c.draw_circle(q, 6.5, fade(Color("#a8642c"), k))
		c.draw_circle(q + Vector2(0, 1), 4.2, fade(Color("#f4cc9c"), k))

func f_dongtan(e: Dictionary, k: float) -> void:     # hat ke vang bay vong, mot net kiem trang cat ngang
	var o: Vector2 = e["pos"] + Vector2(0, -6)
	for i in 22:
		var g := i * 0.62 + k * 5.0
		c.draw_circle(o + u(g) * (8.0 + i * 2.0) * (0.5 + 0.7 * k), 2.2, fade(Color("#ffd86a" if i % 3 else "#fff4c0"), k))
	var d := Vector2(e["dir"])
	var x := minf(1.0, k * 3.0)
	c.draw_line(o - d * 30.0, o - d * 30.0 + d * 84.0 * x, fade(Color("#8ab0e0"), k), 6.0)
	c.draw_line(o - d * 30.0, o - d * 30.0 + d * 84.0 * x, fade(Color("#ffffff"), k), 2.6)
	for i in 3:                        # hoi ngu
		c.draw_string(c.game.font, o + Vector2(12.0 + 9.0 * i, -14.0 - 10.0 * i - 14.0 * k), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 9 + 3 * i, fade(Color("#d8e8ff"), k))

func f_khuongtn(e: Dictionary, k: float) -> void:    # day cau vang ra, luoi thang lap lanh, giat ve
	var d := Vector2(e["dir"])
	var o: Vector2 = e["pos"] + Vector2(0, -10)
	var x := 74.0 * sin(PI * minf(1.0, 0.12 + k))
	var pts := PackedVector2Array()
	for i in 15:
		var t := i / 14.0
		pts.append(o + d * x * t + Vector2(0, -22.0 * sin(PI * t) * (1.0 - 0.6 * k)))
	c.draw_polyline(pts, fade(Color("#f4f0e0"), k), 1.6)
	c.draw_line(o - d * 14.0 + Vector2(0, 10), o + Vector2(0, -8), fade(Color("#a87a3a"), k), 3.0)
	var q := o + d * x
	c.draw_line(q, q + Vector2(0, 12), fade(Color("#ffe07a"), k), 2.4)
	for i in 3:
		ring(q + Vector2(0, 14), 6.0 + 9.0 * i * k + 8.0 * k, fade(Color("#8fd0ff"), k), 1.6, 0.4)

func f_tramhuong(e: Dictionary, k: float) -> void:   # riu bo xuong, dat nut mot duong
	var d := Vector2(e["dir"])
	var o: Vector2 = e["pos"]
	moon(o + Vector2(0, -8), d.angle() - 1.2 + 1.9 * minf(1.0, k * 2.6), 1.0, 44.0, 16.0, fade(Color("#d8f0e0"), k))
	if k > 0.25:
		var p := o + d * 14.0
		for i in 7:
			var q := p + d * 10.0 + d.orthogonal() * (5.0 if i % 2 else -5.0)
			c.draw_line(p, q, fade(Color("#2a1c18"), k), 4.5 - i * 0.4)
			c.draw_line(p, q, fade(Color("#8fe08a"), k), 1.6)
			p = q
		burst("da", o + d * 40.0, 8, 36.0, k, Color("#9a92a8"), 1.4)

func f_thietquai(e: Dictionary, k: float) -> void:   # ho lo mo nap, hut khoi vao; nang quet sat dat
	var o: Vector2 = e["pos"]
	moon(o + Vector2(0, 6), -PI + TAU * minf(1.0, k * 1.6), 1.3, 42.0, 9.0, fade(Color("#a8a8b8"), k))
	var q := o + Vector2(0, -22)
	spiral(q, 34.0 * (1.0 - k) + 6.0, 8.0, -k * 16.0, fade(Color("#ffe0a0"), k), 2.2)
	for r in [[Vector2(0, 5), 8.0], [Vector2(0, -5), 5.4]]:
		c.draw_circle(q + r[0], r[1] + 1.4, fade(Color("#5a3414"), k))
		c.draw_circle(q + r[0], r[1], fade(Color("#e8a848"), k))
	c.draw_line(q + Vector2(-5, 0), q + Vector2(5, 0), fade(Color("#c8322e"), k), 2.4)

# chuong 8
func f_chungquy(e: Dictionary, k: float) -> void:
	var d := Vector2(e["dir"])
	var o: Vector2 = e["pos"] + Vector2(0, -8)
	var x := -46.0 + 78.0 * minf(1.0, k * 2.6) - 40.0 * maxf(0.0, k - 0.5)      # ban tay to chop toi, tum co ao roi giat ve
	var t := o + d * x
	c.draw_line(o - d * 50.0, t, fade(Color("#3a1418"), k), 11.0)
	c.draw_line(o - d * 50.0, t, fade(Color("#c8322e"), k), 7.5)
	c.draw_line(o - d * 50.0, t - d * 4.0, fade(Color("#f0c050"), k), 1.6)
	c.draw_circle(t, 8.5, fade(Color("#3a1418"), k))
	c.draw_circle(t, 7.0, fade(Color("#b86a4e"), k))
	var mo := 0.9 * (1.0 - minf(1.0, k * 3.2)) + 0.15
	for i in 4:
		var g := d.angle() + (i - 1.5) * 0.42 * (0.4 + mo)
		c.draw_line(t + u(g) * 5.0, t + u(g) * 14.0, fade(Color("#3a1418"), k), 5.0)
		c.draw_line(t + u(g) * 5.0, t + u(g) * 13.0, fade(Color("#d88a68"), k), 3.0)
	burst("lua", e["pos"], 6, 40.0, k, Color("#ffb060"), 1.2)
	ring(t, 10.0 + 22.0 * k, fade(Color("#ffd86a"), k), 2.0)

func f_thien(e: Dictionary, k: float) -> void:
	var o: Vector2 = e["pos"] + Vector2(0, -6)
	for s in [-1.0, 1.0]:              # hai dai lua trang cuon lai roi keo ve
		var pts := PackedVector2Array()
		for i in 22:
			var x := i / 21.0
			var g: float = s * (1.4 + 2.2 * x) + k * 5.0 * s
			pts.append(o + u(g) * (50.0 * (1.0 - x) * (1.0 - 0.45 * k)) + Vector2(0, sin(x * 9.0 - k * 12.0) * 4.0))
		c.draw_polyline(pts, fade(Color("#6a8ac0"), k), 7.0)
		c.draw_polyline(pts, fade(Color("#f0f6ff"), k), 4.5)
	var q := o + Vector2(0, -20.0 - 8.0 * k)      # chiec den long lac nhe
	c.draw_circle(q, 13.0 + 3.0 * sin(k * 20.0), Color(fade(Color("#ffe08a"), k), 0.35 * (1.0 - k)))
	c.draw_circle(q, 6.0, fade(Color("#5a3a1c"), k))
	c.draw_circle(q, 4.8, fade(Color("#ffd86a"), k))
	c.draw_line(q + Vector2(0, -6), q + Vector2(0, -12), fade(Color("#5a3a1c"), k), 1.6)
	for i in 6:
		var t := fposmod(k * 1.1 + h(i), 1.0)
		c.draw_circle(o + Vector2((h(i, 3.0) - 0.5) * 80.0, 18.0 - 44.0 * t), 1.8, fade(Color("#a8dcff"), maxf(k, t)))

func f_vuongthat(e: Dictionary, k: float) -> void:
	var d := Vector2(e["dir"])
	var o: Vector2 = e["pos"]
	c.draw_set_transform_matrix(goc * Transform2D(0.0, o - d * 16.0))      # buc tuong gach, giua thung mot hinh nguoi
	for y in 5:
		for x in 4:
			var lech := 5.0 if y % 2 else 0.0
			var q := Vector2(-22.0 + 11.0 * x + lech, -34.0 + 8.0 * y)
			var trong: bool = absf(q.x + 4.0) < 9.0 and y > 0
			c.draw_rect(Rect2(q, Vector2(10, 7)), Color(fade(Color("#c89a7a"), k), (0.18 if trong else 0.85) * (1.0 - k)))
	c.draw_set_transform_matrix(goc)
	for i in 3:                        # bong nguoi luot qua
		var q := o - d * (44.0 - 70.0 * minf(1.0, k * 2.2) + 11.0 * i) + Vector2(0, -8)
		c.draw_circle(q + Vector2(0, -9), 5.0, fade(Color("#e8f4ff", 0.7 - 0.2 * i), k))
		c.draw_rect(Rect2(q + Vector2(-5, -5), Vector2(10, 14)), fade(Color("#9fc4d8", 0.7 - 0.2 * i), k))
	if k > 0.3:
		var t := o + d * 22.0 + Vector2(0, -8)
		c.draw_circle(t, 7.0, fade(Color("#3a2a24"), k))
		c.draw_circle(t, 5.6, fade(Color("#ecc49a"), k))
		burst("sao", t, 6, 30.0, k, Color("#ffffff"), 1.2)

func f_vuongsinh(e: Dictionary, k: float) -> void:
	var o: Vector2 = e["pos"] + Vector2(0, -6)
	var g := lerpf(-2.6, 0.5, minf(1.0, k * 2.4))      # ngon but quet mot net muc lon
	var pts := PackedVector2Array()
	for i in 16:
		var a := lerpf(-2.6, g, i / 15.0)
		pts.append(o + u(a) * (34.0 + 4.0 * sin(i * 0.8)))
	c.draw_polyline(pts, fade(Color("#17141f"), k), 9.0)
	c.draw_polyline(pts, fade(Color("#4a4664"), k), 2.5)
	var b := o + u(g) * 36.0
	c.draw_line(b, b + u(g - 0.7) * 26.0, fade(Color("#17141f"), k), 5.0)
	c.draw_line(b + u(g - 0.7) * 6.0, b + u(g - 0.7) * 25.0, fade(Color("#c88a4a"), k), 3.0)
	for i in 9:                        # giot muc van, roi xuong thanh vet
		var r := 20.0 + 38.0 * sqrt(k) * (0.5 + 0.5 * h(i))
		var q := o + u(TAU * h(i, 2.0)) * r + Vector2(0, 26.0 * k * k)
		c.draw_circle(q, 2.0 + 2.4 * h(i, 4.0), fade(Color("#17141f"), k))
	c.draw_arc(o, 15.0, 0, TAU, 26, fade(Color("#e8e0c8"), k), 2.0)      # trong bong muc hien ra mat that
	c.draw_line(o + Vector2(-5, -2), o + Vector2(-2, -2), fade(Color("#c8302a"), k), 2.0)
	c.draw_line(o + Vector2(2, -2), o + Vector2(5, -2), fade(Color("#c8302a"), k), 2.0)

func f_thanhdanh(e: Dictionary, k: float) -> void:
	var o: Vector2 = e["pos"] + Vector2(0, 2)
	for i in 3:                        # con de nhay da ba lan
		var t := clampf(k * 3.4 - i, 0.0, 1.0)
		if t <= 0.0:
			break
		var tu := o + u(2.4 + i * 2.1) * 40.0
		var den := o + u(2.4 + i * 2.1 + PI) * 14.0
		var vong := PackedVector2Array()
		for j in 10:
			var x := j / 9.0 * t
			vong.append(tu.lerp(den, x) + Vector2(0, -26.0 * sin(PI * x)))
		c.draw_polyline(vong, fade(Color("#b8e87a", 0.8), k), 1.8)
		var q := vong[-1]
		var s := 1.0 if den.x > tu.x else -1.0
		c.draw_circle(q, 5.5, fade(Color("#2a1a10"), k))
		c.draw_circle(q, 4.3, fade(Color("#8a5c2c"), k))
		c.draw_circle(q + Vector2(5.0 * s, -1), 3.4, fade(Color("#a8743a"), k))
		c.draw_line(q + Vector2(-2.0 * s, 1), q + Vector2(-8.0 * s, -8), fade(Color("#5a3a1c"), k), 2.2)
		c.draw_line(q + Vector2(-8.0 * s, -8), q + Vector2(-12.0 * s, 4), fade(Color("#5a3a1c"), k), 2.0)
		c.draw_line(q + Vector2(7.0 * s, -3), q + Vector2(13.0 * s, -12), fade(Color("#5a3a1c"), k), 1.2)
		if t >= 1.0:
			ring(q, 6.0 + 22.0 * k, fade(Color("#d8ff9a"), k), 2.0)
	for i in 3:                        # tieng gay rung thanh vong
		c.draw_arc(o + Vector2(0, -14), 14.0 + 9.0 * i + 20.0 * k, -2.4, -0.7, 14, fade(Color("#fff2b0", 0.8 - 0.2 * i), k), 1.6)

func f_duoinien(e: Dictionary, k: float) -> void:
	var o: Vector2 = e["pos"] + Vector2(0, 6)
	for i in 8:                        # bang phao no lan luot
		var q := o + Vector2(-42.0 + 12.0 * i, 5.0 * sin(i * 1.3))
		var n := k * 9.0 - i
		if n < 0.0:
			c.draw_rect(Rect2(q + Vector2(-3, -6), Vector2(6, 12)), Color("#8a1a1a"))
			c.draw_rect(Rect2(q + Vector2(-2, -5), Vector2(4, 10)), Color("#e8382a"))
			c.draw_line(q + Vector2(0, -6), q + Vector2(3, -11), Color("#ffe9a8"), 1.3)
		elif n < 2.6:
			var r := 6.0 + 7.0 * n
			c.draw_circle(q, r * 0.7, Color(1.0, 0.95, 0.6, 0.75 * (1.0 - n / 2.6)))
			for j in 7:
				var a := TAU * j / 7.0 + h(i) * 3.0
				c.draw_line(q + u(a) * r * 0.5, q + u(a) * r * 1.35, Color(1.0, 0.45, 0.2, 1.0 - n / 2.6), 2.4)
	for i in 14:                       # xac phao do bay la ta
		var t := clampf(k * 1.5 - h(i) * 0.4, 0.0, 1.0)
		var q := o + Vector2((h(i, 1.0) - 0.5) * 110.0 * sqrt(t), -34.0 * sin(PI * t) + 14.0 * t)
		if t > 0.0:
			c.draw_set_transform_matrix(goc * Transform2D(h(i) * 6.0 + k * 9.0, q))
			c.draw_rect(Rect2(-2.5, -1.5, 5, 3), fade(Color("#ff5a4a") if i % 3 else Color("#ffd86a"), k))
			c.draw_set_transform_matrix(goc)
	burst("khoi", o, 5, 34.0, k, Color("#f0e8e0", 0.6), 1.2)

func k_noi(e: Dictionary, k: float) -> void:
	var s := "chuyệnkểxong"
	for i in s.length():
		var a := TAU * i / s.length() + k * 1.5
		var p: Vector2 = e["pos"] + u(a) * float(e["r"]) * (0.3 + 0.7 * k) + Vector2(0, -34.0 * k)
		c.draw_string_outline(c.game.font, p, s[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 4, fade(Color("#5a3a1c"), k))
		c.draw_string(c.game.font, p, s[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, fade(Color("#ffe9a8"), k))
	ring(e["pos"], float(e["r"]) * (0.4 + k), fade(Color("#ffd86a"), k), 2.0)

func n_hoa(e: Dictionary, k: float) -> void:
	burst("lua", e["pos"], 10, 52.0, k, Color.WHITE, 1.7)
	ring(e["pos"], 50.0 * k, fade(Color("#ff7a3a"), k), 4.0)

func n_tho(e: Dictionary, k: float) -> void:
	burst("da", e["pos"], 7, 30.0, k, Color("#d8b070"), 1.4)
	burst("bui", e["pos"], 8, 40.0, k, Color("#e0c89a"), 1.4)

func n_kim(e: Dictionary, k: float) -> void:
	crack(e["pos"], 6, 34.0, k, Color("#f4f7ff"))
	for i in 5:
		var d := u(TAU * i / 5.0 + 0.4)
		c.draw_line(e["pos"] + d * 34.0 * k, e["pos"] + d * (34.0 * k + 9.0), fade(Color("#ffffff"), k), 2.5)

func n_thuy(e: Dictionary, k: float) -> void:
	for i in 6:
		var d := u(TAU * i / 6.0)
		var q: Vector2 = e["pos"] + d * (10.0 + 22.0 * k)
		c.draw_line(e["pos"] + d * 6.0, q, fade(Color("#bfe8ff"), k), 2.0)
		for s in [-0.6, 0.6]:
			c.draw_line(q - d * 6.0, q - d * 6.0 + d.rotated(s) * 7.0, fade(Color("#ffffff"), k), 1.5)

func n_moc(e: Dictionary, k: float) -> void:
	burst("la", e["pos"], 9, 36.0, k, Color("#a8e87a"), 1.6)
	for i in 3:
		var p: Vector2 = e["pos"] + Vector2((i - 1) * 11.0, 8)
		c.draw_line(p, p + Vector2((i - 1) * 3.0, -22.0 * minf(1.0, k * 2.5)), fade(Color("#5ab048"), k), 2.5)

func k_gay(e: Dictionary, k: float) -> void:
	for i in 5:
		ring(e["pos"], float(e["r"]) * clampf(k * 1.4 - i * 0.1, 0.02, 1.0), fade(Color("#ffe14d") if i % 2 else Color("#ff7a4a"), k), 4.0)

# ---------- vu khi Quy, Than: di theo nhat chem ----------
func i_riu3(e: Dictionary, k: float) -> void:
	var p: Vector2 = e["pos"] + Vector2(e["dir"]) * 32.0
	spr("mattroi", p, k * 1.5, 0.7 + k * 0.9, fade(Color("#f0b060"), k))
	burst("sao", p, 5, 20.0, k, Color("#ffd08a"), 0.7)

func i_gay3(e: Dictionary, k: float) -> void:
	var a: float = Vector2(e["dir"]).angle()
	for i in 3:
		moon(e["pos"], a + (k - 0.5) * 0.6, 1.2 - i * 0.15, 42.0 - i * 8.0, 5.0, fade(Color("#241812"), k))
		c.draw_arc(e["pos"], 41.0 - i * 8.0, a - 0.7, a + 0.2, 10, fade(Color("#e8a860"), k), 1.2)
	for i in 7:
		spr("giot", e["pos"] + u(a - 1.1 + 2.2 * h(i)) * (36.0 + 26.0 * k), 0.0, 0.9 + 0.5 * h(i, 1.0), fade(Color("#4a2c18"), k))

func i_dao3(e: Dictionary, k: float) -> void:
	var a: float = Vector2(e["dir"]).angle()
	moon(e["pos"] + Vector2(e["dir"]) * 26.0 * k, a, 1.35, 40.0, 17.0, fade(Color("#aebfe0"), k))
	moon(e["pos"] + Vector2(e["dir"]) * 26.0 * k, a, 1.2, 39.0, 10.0, fade(Color("#ffffff"), k))

func i_riu4(e: Dictionary, k: float) -> void:
	var a: float = Vector2(e["dir"]).angle()
	var step := floorf(k * 6.0)
	for j in 3:
		var pts := PackedVector2Array()
		for i in 10:
			pts.append(e["pos"] + u(a - 1.3 + 2.6 * i / 9.0) * (38.0 + j * 5.0 + (h(i, j * 9.0 + step) - 0.5) * 16.0))
		c.draw_polyline(pts, fade(Color("#ffd23f") if j != 1 else Color("#8fd0ff"), k), 3.0)
		c.draw_polyline(pts, fade(Color.WHITE, k), 1.0)

func i_gay4(e: Dictionary, k: float) -> void:
	var a: float = Vector2(e["dir"]).angle()
	for i in 9:
		var b := a - 1.3 + 2.6 * i / 8.0
		spr("la", e["pos"] + u(b) * (34.0 + 16.0 * k), b + PI / 2 + k, 1.6, fade(Color("#ffe14d") if i % 2 else Color("#f0a82a"), k))
		c.draw_circle(e["pos"] + u(b + 0.15) * (30.0 + 30.0 * k * h(i)) - Vector2(0, 12.0 * k), 2.6 * (1.0 - k), fade(Color("#ff6a2a"), k))

func i_dao4(e: Dictionary, k: float) -> void:
	var p: Vector2 = e["pos"] + Vector2(e["dir"]) * 30.0
	for i in 3:
		ring(p, 30.0 * clampf(k * 1.5 - i * 0.18, 0.02, 1.0), fade(Color("#a8f0d0"), k), 2.2, 0.55)
	for i in 6:
		var a: float = Vector2(e["dir"]).angle() - 1.0 + 0.4 * i
		var q: Vector2 = e["pos"] + u(a) * (24.0 + 34.0 * k)
		c.draw_colored_polygon(PackedVector2Array([q + u(a) * 8.0, q + u(a + 1.57) * 2.5, q - u(a) * 5.0, q - u(a + 1.57) * 2.5]), fade(Color("#4ad8a8") if i % 2 else Color("#e8fff6"), k))

# ---------- ao Quy, Than: khi ne hoac trung don ----------
func i_ao3(e: Dictionary, k: float) -> void:
	for i in range(-3, 4):
		var w := sqrt(maxf(0.0, 24.0 * 24.0 - i * i * 49.0))
		for s in [0.785, -0.785]:
			var m: Vector2 = e["pos"] + u(s + PI / 2) * i * 7.0
			c.draw_line(m - u(s) * w, m + u(s) * w, fade(Color("#7a4a1a"), k), 3.0)
			c.draw_line(m - u(s) * w, m + u(s) * w, fade(Color("#f0c070"), k), 1.4)

func i_to3(e: Dictionary, k: float) -> void:
	var p: Vector2 = e["pos"] + Vector2(0, -12.0 - 6.0 * minf(1.0, k * 3.0))
	for s in [-1.0, 1.0]:
		moon(p + Vector2(s * 12.0, -8), 0.9 if s > 0.0 else PI - 0.9, 1.3, 15.0, 7.0, fade(Color("#3a302c"), k))
		moon(p + Vector2(s * 12.0, -8), 0.9 if s > 0.0 else PI - 0.9, 1.0, 14.0, 2.5, fade(Color("#d8c8b0"), k))
	burst("bui", e["pos"] + Vector2(0, 9), 7, 30.0, k, Color("#a88a6a"), 1.2)

func i_kho3(e: Dictionary, k: float) -> void:
	for i in 9:
		spr("long", e["pos"] + Vector2((h(i) - 0.5) * 50.0 + sin(k * 7.0 + i) * 5.0, -26.0 + 40.0 * k + h(i, 1.0) * 14.0), sin(k * 6.0 + i) * 0.8, 1.2, fade([Color("#3fa88a"), Color("#8fd8c0"), Color("#4a6a8a")][i % 3], k))

func i_ao4(e: Dictionary, k: float) -> void:
	var d: Vector2 = e["dir"]
	for i in 11:
		var p: Vector2 = e["pos"] + d * (i * 7.0 - 14.0) + d.orthogonal() * (h(i) - 0.5) * 12.0 + Vector2(0, 9.0 - 10.0 * (1.0 - k) * h(i, 2.0))
		spr("long", p, h(i, 1.0) * TAU, 1.3, fade(Color.WHITE, k))

func i_to4(e: Dictionary, k: float) -> void:
	for i in 7:
		var q: Vector2 = e["pos"] + (u(TAU * i / 6.0 + 0.52) * (17.0 + 12.0 * k) if i < 6 else Vector2.ZERO)
		hexa(q, 9.0, fade(Color("#ffd23f") if i % 2 else Color("#fff0b0"), k))

func i_kho4(e: Dictionary, k: float) -> void:
	var o := sin(minf(1.0, k * 2.5) * PI / 2)
	for s in [-1.0, 1.0]:
		spr("canhhac", e["pos"] + Vector2(s * (10.0 + 12.0 * o), -8.0 - 6.0 * o), s * (0.9 - 1.1 * o) if s > 0.0 else PI + s * (0.9 - 1.1 * o), 1.6, fade(Color.WHITE, k), s < 0.0)

# ---------- bua Quy, Than: khi ra chieu ----------
func i_da3(e: Dictionary, k: float) -> void:
	for i in 5:
		var col: Color = [Color("#ff5a4a"), Color("#ffd23f"), Color("#5ad86a"), Color("#4aa8ff"), Color("#d88aff")][i]
		for j in 4:
			var t := maxf(0.0, k - j * 0.05)
			c.draw_circle(e["pos"] + u(TAU * i / 5.0 + t * 6.0) * (10.0 + 36.0 * t), 4.5 - j, fade(col, k + j * 0.2))

func i_lac3(e: Dictionary, k: float) -> void:
	for i in 5:
		var a := -TAU * i / 5.0 - k * 4.0
		var p: Vector2 = e["pos"] + u(a) * Vector2(44, 30) * (0.5 + 0.5 * minf(1.0, k * 3.0))
		spr("lac", p, 0.0 if sin(a) > 0.0 else PI, 1.0, fade(Color("#bfe0ff"), k), sin(a) <= 0.0)

func i_dao3b(e: Dictionary, k: float) -> void:
	var p: Vector2 = e["pos"] + Vector2(0, -34.0 - 6.0 * k)
	c.draw_rect(Rect2(p - Vector2(7, 13), Vector2(14, 26)), fade(Color("#5a2a1a"), k))
	c.draw_rect(Rect2(p - Vector2(5, 11), Vector2(10, 22)), fade(Color("#e09a70"), k))
	for l in [[-3, -7, 3, -7], [0, -9, 0, 7], [-3, -1, 3, -1], [-3, 7, 3, 4]]:
		c.draw_line(p + Vector2(l[0], l[1]), p + Vector2(l[2], l[3]), fade(Color("#c81e1e"), k), 1.6)
	burst("canh", e["pos"], 9, 36.0, k, Color("#ff9ab8"), 1.4)

func i_ngoc4(e: Dictionary, k: float) -> void:
	for i in 10:
		var t := clampf(k * 1.5 - h(i, 2.0) * 0.5, 0.0, 1.0)
		var p: Vector2 = e["pos"] + Vector2((h(i) - 0.5) * 56.0 + sin(t * 7.0 + i) * 3.0, 14.0 - 48.0 * t)
		var al := sin(PI * t)
		var r := 2.5 + 3.5 * h(i, 1.0)
		if i % 3 == 0:
			c.draw_circle(p, r + 1.0, Color(1, 1, 1, al))
			c.draw_circle(p + Vector2(1, 1), r * 0.7, Color(0.85, 0.78, 0.95, al))
		else:
			ring(p, r, Color(0.85, 0.96, 1, al), 1.3)

func i_rua4(e: Dictionary, k: float) -> void:
	var a: float = Vector2(e["dir"]).angle()
	for i in 7:
		var b := a + (i - 3) * 0.2
		var p: Vector2 = e["pos"] + u(b) * (18.0 + 74.0 * sqrt(k))
		c.draw_line(p - u(b) * 20.0, p, fade(Color("#8a5a10"), k), 3.0)
		c.draw_line(p - u(b) * 20.0, p, fade(Color("#ffe27a"), k), 1.4)
		c.draw_colored_polygon(PackedVector2Array([p + u(b) * 7.0, p + u(b + 1.57) * 4.0, p - u(b + 1.57) * 4.0]), fade(Color("#ffd23f"), k))

func i_dui4(e: Dictionary, k: float) -> void:
	var p: Vector2 = e["pos"] + Vector2(0, 9)
	c.draw_set_transform_matrix(goc * Transform2D(0.0, Vector2(1.0, 0.55), 0.0, p))
	for i in 4:
		c.draw_arc(Vector2.ZERO, 58.0 * clampf(k * 1.6 - i * 0.16, 0.02, 1.0), 0, TAU, 36, fade(Color("#e8b04a") if i % 2 == 0 else Color("#8a5a20"), k), 3.0)
	for i in 14:
		var r := 52.0 * minf(1.0, k * 1.6)
		c.draw_line(u(TAU * i / 14.0) * r * 0.75, u(TAU * i / 14.0) * r * 0.9, fade(Color("#ffe0a0"), k), 2.0)
	c.draw_set_transform_matrix(goc)

# ---------- do an Quy, Than ----------
func i_dua3(e: Dictionary, k: float) -> void:
	var p: Vector2 = e["pos"] + Vector2(0, -18)
	c.draw_arc(p, 13.0 + 8.0 * k, 0.2, PI - 0.2, 16, fade(Color("#3f9a4a"), k), 4.0)
	burst("giot", p, 8, 30.0, k, Color("#ff4a55"), 1.3)
	for i in 8:
		c.draw_circle(p + Vector2((h(i) - 0.5) * 60.0 * k, -22.0 * sin(PI * k) * h(i, 1.0) + 14.0 * k), 1.8, fade(Color("#1a1210"), k))

func i_can3(e: Dictionary, k: float) -> void:
	for s in [-1.0, 1.0]:
		c.draw_arc(e["pos"] + Vector2(s * 16.0, -14), 16.0, PI if s > 0.0 else -PI / 2, PI * 1.5 if s > 0.0 else 0.0, 12, fade(Color("#d8c070"), k), 3.0)
	for i in 11:
		var t := clampf(k * 1.4 - h(i, 2.0) * 0.4, 0.0, 1.0)
		c.draw_circle(e["pos"] + Vector2((h(i) - 0.5) * 36.0, 8.0 - 42.0 * t), 1.5 + 2.8 * h(i, 1.0), Color(0.95, 0.62, 0.2, sin(PI * t)))

func i_nieu4(e: Dictionary, k: float) -> void:
	up("bui", e["pos"] - Vector2(0, 10), 7, 34.0, 44.0, k, Color(1, 1, 1, 0.8), 1.7)
	ring(e["pos"] + Vector2(0, -4), 17.0, fade(Color("#ffd23f"), k), 3.5, 0.4)
	for i in 16:
		var x := (h(i) - 0.5) * 64.0
		spr("hat", e["pos"] + Vector2(x * k, -4.0 - 60.0 * k * (1.0 - k) * (0.7 + 0.6 * h(i, 1.0)) * 2.0 + 14.0 * k), h(i, 2.0) * 6.0 + k * 5.0, 1.5, fade(Color.WHITE, k))

func i_dao4b(e: Dictionary, k: float) -> void:
	var w := 20.0 * sin(PI * minf(1.0, k * 1.1 + 0.08))
	c.draw_rect(Rect2(e["pos"] + Vector2(-w, -90), Vector2(w * 2.0, 100)), Color(1, 0.7, 0.8, 0.3 * (1.0 - k)))
	c.draw_rect(Rect2(e["pos"] + Vector2(-w * 0.5, -90), Vector2(w, 100)), Color(1, 0.92, 0.95, 0.4 * (1.0 - k)))
	for i in 14:
		var t := fposmod(h(i) + k, 1.0)
		spr("canh", e["pos"] + Vector2(cos(t * 9.0 + i) * 24.0, 12.0 - 66.0 * t), t * 8.0, 1.5, Color(Color("#ff8ab0"), sin(PI * t) * (1.0 - k * k)))

# ---------- anh sang luon co cua do Than; k = dong ho giay ----------
func a_riu4(e: Dictionary, t: float) -> void:
	if fposmod(t, 1.1) < 0.18:
		var q: Vector2 = e["pos"] + u(h(floorf(t / 1.1)) * TAU) * 15.0
		for i in 3:
			var z := q + Vector2((h(i, floorf(t * 20.0)) - 0.5) * 12.0, 5.0)
			c.draw_line(q, z, Color("#ffe27a"), 1.6)
			q = z

func a_gay4(e: Dictionary, t: float) -> void:
	for i in 2:
		var k := fposmod(t * 0.5 + i * 0.5, 1.0)
		spr("la", e["pos"] + Vector2(sin(k * 6.0 + i * 2.0) * 14.0, -20.0 + 32.0 * k), k * 5.0, 0.9, Color(Color("#ffe14d"), sin(PI * k)))

func a_dao4(e: Dictionary, t: float) -> void:
	var k := fposmod(t * 0.6, 1.0)
	ring(e["pos"] + Vector2(0, 10), 8.0 + 12.0 * k, Color(Color("#7fe8c0"), 1.0 - k), 1.5, 0.45)

func a_ao4(e: Dictionary, t: float) -> void:
	var k := fposmod(t * 0.45, 1.0)
	spr("long", e["pos"] + Vector2((h(floorf(t * 0.45)) - 0.5) * 24.0 + sin(k * 7.0) * 5.0, -14.0 + 26.0 * k), sin(k * 7.0), 1.0, Color(1, 1, 1, sin(PI * k)))

func a_to4(e: Dictionary, t: float) -> void:
	for i in 3:
		hexa(e["pos"] + u(t * 1.2 + TAU * i / 3.0) * Vector2(18, 14), 4.0, Color(Color("#ffd23f"), 0.75))

func a_kho4(e: Dictionary, t: float) -> void:
	for s in [-1.0, 1.0]:
		var a := 0.75 + 0.12 * sin(t * 2.5)
		spr("canhhac", e["pos"] + Vector2(s * 11.0, -3), s * a if s > 0.0 else PI + s * a, 0.9, Color(1, 1, 1, 0.75), s < 0.0)

func a_ngoc4(e: Dictionary, t: float) -> void:
	for i in 2:
		var p: Vector2 = e["pos"] + Vector2(cos(t * 2.0 + i * PI) * 17.0, -4.0 + sin(t * 2.0 + i * PI) * 7.0)
		c.draw_circle(p, 5.0, Color(1, 1, 1, 0.25))
		c.draw_circle(p, 2.6, Color.WHITE)

func a_rua4(e: Dictionary, t: float) -> void:
	var a := -t * 1.6
	var p: Vector2 = e["pos"] + u(a) * 18.0
	c.draw_line(p + u(a + PI / 2) * 8.0, p, Color("#ffe27a"), 1.6)
	c.draw_colored_polygon(PackedVector2Array([p - u(a + PI / 2) * 4.0, p + u(a) * 3.0, p - u(a) * 3.0]), Color("#ffd23f"))

func a_dui4(e: Dictionary, t: float) -> void:
	for i in 2:
		var k := fposmod(t * 0.8 + i * 0.25, 1.0)
		ring(e["pos"] + Vector2(0, 10), 6.0 + 18.0 * k, Color(Color("#e8b04a"), (1.0 - k) * 0.9), 2.0, 0.5)
