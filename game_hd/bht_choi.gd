extends RefCounted
# Sau tro giai tri o Bao Hoang Thien: vong quay, cau ca, choi de, dap nieu, o an quan, Thap Chin Tang May.
# Moi tro la mot lop Tro ben duoi, ve len mot tam San 448x210 trong khung chung. game.bht_choi.mo("vongquay") la mo.
# Xu thuong lay tu "quy" co han moi ngay, nen choi hoai cung khong cay ra tien; phan mot lan (loai ca moi, doi thu moi, tang moi) thi co dinh.
var game
var san: San
var tro: Tro

const RONG := 448.0
const CAO := 210.0
const QUY := 300                 # xu thuong toi da moi ngay cua de, nieu, o an quan cong lai
const DOI_NGAY := 300.0          # hai lan lam moi cach nhau it nhat chung nay giay that, khoi nam ngu lien tuc lay luot
const NIEU := 3                  # so van dap nieu moi ngay
const VANG := Color("#ffe9a8")
const TRANG := Color("#f4ead0")
const LUC := Color("#8fe08f")
const DO_ := Color("#ff9a7a")
const DEN := Color("#1d1a26")

const TEN := {"vongquay": "Vòng Quay Trăng Sao", "aocau": "Ao Vạn Giới", "choide": "Sới Chọi Dế", "dapnieu": "Sân Đập Niêu", "oanquan": "Chiếu Ô Ăn Quan", "thap": "Tháp Chín Tầng Mây", "duathu": "Trường Đua Mây"}
const LUAT := {
	"vongquay": "Mỗi ngày quay miễn phí một lượt, lượt sau 100 xu.\nTỉ lệ từng ô ghi ngay bên cạnh, không giấu.\nÔ quý nhất là Kỳ Lân. Quay 150 lượt chưa gặp thì lượt kế chắc chắn gặp.",
	"aocau": "Chọn mồi rồi quăng câu. Phao CHÌM HẲN thì chạm ngay, phao mới nhấp nháy thì đừng vội.\nLúc kéo: GIỮ tay để ô xanh đi lên, THẢ ra thì đi xuống. Giữ cá nằm trong ô xanh tới khi đầy thanh.\nĐủ 12 loài được Rùa Vàng. Trọn 24 loài có quà lớn.",
	"choide": "Nhìn dáng con dế bên kia rồi chọn đòn khắc nó trước khi hết giờ:\nDựng râu là sắp CẮN: mình NÉ.\nCúi đầu là sắp HÚC: mình CẮN.\nLùi chân là sắp NÉ: mình HÚC.\nDế giỏi biết giả vờ, đổi dáng giữa chừng. Cho dế ăn rau thì lên cấp.",
	"dapnieu": "Nhìn kỹ niêu nào đựng gì, rồi khăn sẽ bịt mắt lại.\nBấm Trái, Phải để dò từng bước, nghe bà con mách. Tới dưới niêu thì Đập!\nMỗi ván ba gậy, mỗi ngày ba ván. Có người mách thật, có người trêu.",
	"oanquan": "Chọn một ô bên mình, rải sỏi sang trái hoặc phải, mỗi ô một viên.\nHết sỏi mà ô kế còn sỏi thì bốc lên rải tiếp. Gặp một ô trống thì ĂN ô sau nó.\nGặp ô quan hoặc hai ô trống liền thì mất lượt. Mỗi quan tính 10.\nHết quan, tàn dân, thu quân, kéo về: ai nhiều hơn thì thắng.",
	"duathu": "Ba con thú khác chạy cùng. Về nhất mới thắng.\nBấm nửa trên, nửa dưới đường đua (hoặc nút Lên, Xuống) để đổi làn, tránh rào.\nNhặt mật ong rồi bấm Phi! để chạy vọt. Vấp rào thì chậm hẳn lại.\nThú nhanh, cấp cao thì chạy khỏe hơn, nhưng lái khéo thì trâu cũng thắng ngựa.",
	"thap": "Ba mươi tầng, đánh ngay ở sân dưới chân tháp. Thắng tầng nào thì lên tầng trên.\nCứ năm tầng có một boss giữ cửa. Càng cao càng khó, không theo cốt truyện mà theo số tầng.\nThua thì đứng lại chân tháp, không mất gì. Tầng đã qua đánh lại vẫn rơi đồ, nhưng quà lên tầng chỉ có một lần."}

# ---------- so tay trong file luu ----------
func so() -> Dictionary:
	if typeof(game.st.get("bht")) != TYPE_DICTIONARY:
		game.st["bht"] = {}
	var b: Dictionary = game.st["bht"]
	if typeof(b.get("choi")) != TYPE_DICTIONARY:
		b["choi"] = {}
	var c: Dictionary = b["choi"]
	c.merge({"ngay": -1, "luc": 0.0, "quy": QUY, "quay": 1, "nieu": NIEU, "xui": 0, "luat": [], "de_cap": 1, "de_no": 0, "de_ha": 0, "oq": [], "tron": false, "hoi": [], "phieu": 0, "dua": 0})
	var nay := int(game.st.get("ngay", 1))
	var luc := Time.get_unix_time_from_system()
	if int(c["ngay"]) != nay and (int(c["ngay"]) < 0 or luc - float(c["luc"]) >= DOI_NGAY or luc < float(c["luc"])):
		c.merge({"ngay": nay, "luc": luc, "quy": QUY, "quay": 1, "nieu": NIEU, "hoi": []}, true)
	return c

# ---------- hoi hom nay: ba viec moi ngay, tra bang phieu ----------
const HOI := {"cau": ["Câu 4 con cá ở Ao Vạn Giới", 4, "vl_ca"], "de": ["Thắng 2 trận chọi dế", 2, "bh_de"], "nieu": ["Đập trúng 2 niêu có quà", 2, "bh_nieu"], "oq": ["Thắng 1 ván Ô Ăn Quan", 1, "bh_oan"],
	"thap": ["Thắng 2 trận ở Tháp Chín Tầng Mây", 2, "bh_thap"], "quay": ["Quay 2 lượt Vòng Quay Trăng Sao", 2, "bh_quay"], "nau": ["Nấu 3 nồi ở bếp Ông Táo", 3, "vl_thit"], "nuoi": ["Cho thú cưỡi ăn 20 phần", 20, "vl_rau"], "dua": ["Thắng 1 cuộc Đua Thú", 1, "c_ngua"]}
const DOI_PHIEU := [["dava", 2, 1], ["mai", 2, 2], ["keo", 1, 3], ["may", 1, 3], ["giu", 1, 6], ["loi", 1, 12]]      # vat, so, phieu
var thu_dua := ""                # con dang dem di dua

func hoi() -> Array:             # [[ma, da lam]...]
	var c := so()
	if typeof(c["hoi"]) != TYPE_ARRAY or c["hoi"].size() != 3 or not c["hoi"].all(func(x) -> bool: return typeof(x) == TYPE_ARRAY and x.size() == 2 and HOI.has(x[0])):
		var r := RandomNumberGenerator.new()
		r.seed = hash(int(c["ngay"]) * 7919 + 13)
		var ds: Array = HOI.keys().filter(func(k: String) -> bool: return not game.st["thu"].is_empty() or not k in ["nuoi", "dua"])
		c["hoi"] = []
		for i in 3:
			c["hoi"].append([ds.pop_at(r.randi() % ds.size()), 0])
	return c["hoi"]

func viec(k: String, n := 1) -> void:        # cac tro goi khi lam xong mot viec
	var h := hoi()
	for x in h:
		if x[0] != k or int(x[1]) >= HOI[k][1]:
			continue
		x[1] = mini(HOI[k][1], int(x[1]) + n)
		if x[1] >= HOI[k][1]:
			var du: bool = h.all(func(y: Array) -> bool: return int(y[1]) >= HOI[y[0]][1])
			so()["phieu"] = int(so()["phieu"]) + (3 if du else 1)
			game.tu.bao("Xong ba việc hội hôm nay! +3 phiếu." if du else "Xong một việc hội: +1 phiếu.", 3.0)

func doi_phieu(q: Array) -> bool:
	if int(so()["phieu"]) < q[2]:
		return false
	so()["phieu"] = int(so()["phieu"]) - q[2]
	them_vl(q[0], q[1])
	game._save()
	return true

func tu_quy(k: int) -> int:                  # lay xu tu quy ngay, tra ve so that su duoc
	var c := so()
	k = clampi(k, 0, int(c["quy"]))
	c["quy"] = int(c["quy"]) - k
	if k > 0:
		game.kho.them_xu(k)
	return k

func them_vl(id: String, n: int) -> void:
	game.nang.add("vl", id, n)

func do_cap(cap: int) -> String:             # cho mot mon, tra ve ten
	var id: String = game.rot.chon(cap)
	game.give(id)
	return game.DO.all[id]["ten"]

func thu_moi(id: String) -> bool:            # them thu cuoi, bao len man
	if not game.cuoi.them(id):
		return false
	game.lop.bang(game.cuoi.DS[id]["ten"], "Thú cưỡi mới, vào chuồng thú hoặc bấm nút cưỡi mà lên lưng", Color("#ffb03a"), 3.2)
	return true

func rd(a: float, b: float) -> float:
	return game.kho.r.randf_range(a, b)

func ri(n: int) -> int:
	return game.kho.r.randi() % n

# ---------- mo khung ----------
func mo(id: String) -> void:
	if game.overlay != null:
		game._close_overlay()
		return
	if not TEN.has(id) or game.dlg.visible or game.room == "" or game.arena.fighting or game.training:
		return
	game.hud.release_all()
	tro = {"vongquay": VongQuay, "aocau": AoCau, "choide": ChoiDe, "dapnieu": DapNieu, "oanquan": OAnQuan, "thap": Thap, "duathu": DuaThu}[id].new()
	tro.m = self
	tro.g = game
	tro.id = id
	game._window()
	var v: VBoxContainer = game.overlay.get_child(0)
	for c in v.get_children():
		v.remove_child(c)
		c.queue_free()
	v.add_theme_constant_override("separation", 3)
	tro.phu = game._label("", 10, VANG)
	var bl: Button = game.gdn.nut(game._button("Luật chơi", func() -> void: _luat()), "go")
	bl.custom_minimum_size.x = 66
	game.gdn.dau(v, TEN[id], "", [tro.phu, bl])
	san = San.new()
	san.t = tro
	san.custom_minimum_size = Vector2(RONG, CAO)
	san.clip_contents = true
	v.add_child(san)
	tro.san = san
	tro.vao()
	tro.dung()
	var c := so()
	if not c["luat"].has(id):
		c["luat"].append(id)
		_luat()

func _luat() -> void:                        # to luat che len san, bam la tat
	if tro.luat != null:
		tro.luat.queue_free()
		tro.luat = null
		tro.dung()
		return
	san.don()
	var p := Panel.new()
	p.size = Vector2(RONG, CAO)
	var nen: StyleBoxFlat = game._style(Color(0.1, 0.07, 0.14, 0.95))
	p.add_theme_stylebox_override("panel", nen)
	var l: Label = game._label(LUAT[tro.id], 10, TRANG)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.position = Vector2(26, 14)
	l.size = Vector2(RONG - 52, 140)
	l.add_theme_constant_override("line_spacing", 4)
	p.add_child(l)
	var b: Button = game.gdn.nut(game._button("Hiểu rồi, chơi!", func() -> void: _luat()), "luc")
	b.position = Vector2(RONG / 2 - 70, 172)
	b.size = Vector2(140, 26)
	p.add_child(b)
	san.add_child(p)
	tro.luat = p

# ==================== khung ve chung ====================
class San extends Control:
	var t                        # Tro dang choi
	func _process(dt: float) -> void:
		if t.luat == null and is_visible_in_tree():
			t.buoc(minf(dt, 0.1))
		queue_redraw()
	func _draw() -> void:
		t.ve(self)
	func _gui_input(e: InputEvent) -> void:
		if t.luat == null and e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			t.cham(e.position, e.pressed)
			accept_event()
	func don() -> void:
		for c in get_children():
			remove_child(c)
			c.queue_free()
	func _exit_tree() -> void:
		t.dong()

class Tro extends RefCounted:
	var m
	var g
	var id := ""
	var san: Control
	var phu: Label               # chu nho canh ten bang
	var luat: Control = null
	var loi := ""                # dong thong bao lon tren san
	var loi_t := 0.0
	var loi_mau := VANG
	func vao() -> void: pass
	func dung() -> void: pass                      # dat lai cac nut
	func buoc(_dt: float) -> void: pass
	func ve(_c: Control) -> void: pass
	func cham(_p: Vector2, _nhan: bool) -> void: pass
	func dong() -> void: pass
	func nut(s: String, r: Rect2, cb: Callable, mau := "go", tat := false) -> Button:
		var b: Button = g.gdn.nut(g._button(s, cb), mau)
		b.position = r.position
		b.custom_minimum_size = r.size
		b.size = r.size
		b.disabled = tat
		san.add_child(b)
		return b
	func noi(s: String, mau := VANG, lau := 2.0) -> void:
		loi = s
		loi_mau = mau
		loi_t = lau
	func chu(c: Control, s: String, p: Vector2, w: float, co: int, col: Color, giua := 1, vien := 4) -> void:      # p = goc tren trai
		s = g.nv.ten_vao(g.tien.theo_may(s))
		var q := p + Vector2(0, g.font.get_ascent(co))
		var a: HorizontalAlignment = [HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_RIGHT][giua]
		if vien > 0:
			c.draw_string_outline(g.font, q, s, a, w, co, vien, DEN)
		c.draw_string(g.font, q, s, a, w, co, col)
	func ve_loi(c: Control, y: float) -> void:
		if loi != "":
			var w: float = minf(g.font.get_string_size(loi, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 24.0, 440.0)
			c.draw_rect(Rect2(224 - w / 2, y, w, 20), Color(0.08, 0.05, 0.12, 0.72))
			chu(c, loi, Vector2(4, y + 2), 440, 12, loi_mau)
	func hinh(c: Control, n: String, p: Vector2, f := 0, flip := false, k := 1.0, tint := Color.WHITE) -> void:
		g.art.draw(c, n, p, f, 0, flip, false, k, tint)
	func giua(c: Control, n: String, p: Vector2, k := 1.0, tint := Color.WHITE) -> void:      # p la tam hinh
		g.art.draw(c, n, p + Vector2(0, g.art.spr[n]["h"] * k / 2.0), 0, 0, false, false, k, tint)
	func thanh(c: Control, r: Rect2, k: float, col: Color) -> void:
		c.draw_rect(r.grow(1), DEN)
		c.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(k, 0.0, 1.0), r.size.y)), col)
		c.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(k, 0.0, 1.0), 2)), Color(1, 1, 1, 0.3))
	func con_quy() -> String:
		return "Quỹ thưởng hôm nay còn %d xu" % int(m.so()["quy"])

# ==================== vong quay ====================
# [ten, icon, ti le %, mau]
const O_QUAY := [
	["Kỳ Lân", "c_lan", 0.6, "#ffcf3a"], ["Rổ đồ bếp", "vl_thit", 22.0, "#4a9a5a"], ["50 xu", "vl_xu", 18.4, "#3a78b8"], ["Đá Vá x2", "vl_dava", 15.0, "#7a5aa8"], ["120 xu", "vl_xu", 9.0, "#c8642a"],
	["Đồ Thần", "vl_qua", 0.7, "#d83a5a"], ["Đá Mài x2", "vl_mai", 17.0, "#3a8a8a"], ["Bùa May x1", "vl_may", 8.5, "#a84a8a"], ["300 xu", "vl_xu", 3.0, "#d8923a"], ["Đồ Quý", "vl_qua", 5.8, "#6a4ac8"]]
const GIA_QUAY := 100
const CHAC_LAN := 150            # quay chung nay luot chua ra Ky Lan thi luot sau chac chan ra

func quay_gieo(x := -1.0) -> int:            # chon o; x 0..100 de thu
	if x < 0.0:
		if int(so()["xui"]) >= CHAC_LAN and not game.cuoi.co("lan"):
			return 0
		x = game.kho.r.randf() * 100.0
	for i in O_QUAY.size():
		x -= O_QUAY[i][2]
		if x < 0.0:
			return i
	return 1

func quay_tra() -> bool:                     # tru luot mien phi hoac 100 xu
	var c := so()
	if int(c["quay"]) > 0:
		c["quay"] = int(c["quay"]) - 1
		return true
	return game.kho.tra(GIA_QUAY)

func quay_thuong(i: int) -> String:          # cap thuong ngay, tra ve loi bao
	viec("quay")
	var c := so()
	c["xui"] = 0 if i == 0 else int(c["xui"]) + 1
	var s := ""
	match i:
		0:
			if thu_moi("lan"):
				s = "KỲ LÂN hiện ra! Nó chịu đi theo rồi."
			else:
				game.kho.them_xu(1500)
				s = "Kỳ Lân đã ở nhà, nên nhận 1.500 xu!"
		1:
			for v in ["thit", "rau", "nam"]:
				them_vl(v, 1)
			s = "Một rổ thịt, rau và nấm."
		2, 4, 8:
			var k: int = {2: 50, 4: 120, 8: 300}[i]
			game.kho.them_xu(k)
			s = "Được %d xu!" % k
		3:
			them_vl("dava", 2)
			s = "Hai viên Đá Vá."
		5, 9:
			s = "Trúng %s!" % do_cap(4 if i == 5 else 3)
		6:
			them_vl("mai", 2)
			s = "Hai viên Đá Mài Thiêng."
		7:
			them_vl("may", 1)
			s = "Một lá Bùa May Mắn."
	game._save()
	return s

class VongQuay extends Tro:
	var goc := 0.0
	var tu := 0.0
	var toi := 0.0
	var t := -1.0                # dang quay: 0..1
	var trung := -1
	var cho := ""
	var nac := 0
	const TAM := Vector2(106, 105)
	const R := 92.0
	func dung() -> void:
		san.don()
		var c: Dictionary = m.so()
		phu.text = "Có %d xu" % g.kho.xu()
		var free := int(c["quay"]) > 0
		nut("Quay miễn phí!" if free else "Quay · %d xu" % m.GIA_QUAY, Rect2(222, 178, 216, 28), quay, "luc" if free else "go", t >= 0.0 or not free and g.kho.xu() < m.GIA_QUAY)
	func quay() -> void:
		if t >= 0.0 or not m.quay_tra():
			return
		trung = m.quay_gieo()
		cho = m.quay_thuong(trung)      # cap thuong ngay, dong bang giua chung cung khong mat
		g.nang.drops.clear()            # dung de dong "+..." o canh man noi truoc ket qua
		tu = fposmod(goc, TAU)
		var o: float = TAU / m.O_QUAY.size()
		toi = TAU * 6.0 - (trung + 0.5 + m.rd(-0.3, 0.3)) * o
		t = 0.0
		loi = ""
		dung()
	func buoc(dt: float) -> void:
		if t < 0.0:
			goc += dt * 0.08
			return
		t += dt / 4.2
		goc = lerpf(tu, toi, 1.0 - pow(1.0 - minf(t, 1.0), 3.2))
		var n := int(goc / (TAU / m.O_QUAY.size()))
		if n != nac:
			nac = n
			g.am("nhat", false, 1.3)
		if t >= 1.0:
			t = -1.0
			noi(cho, VANG, 5.0)
			cho = ""
			g.sfx("goi")
			g.loe(Color(m.O_QUAY[trung][3]))
			dung()
	func dong() -> void:
		if cho != "":
			g.tu.bao(cho, 4.0)
	func ve(c: Control) -> void:
		c.draw_rect(Rect2(0, 0, 448, 210), Color("#241a38"))
		for i in 40:
			c.draw_rect(Rect2(fmod(i * 73.0, 448.0), fmod(i * 41.0, 210.0), 1 + i % 2, 1 + i % 2), Color(1, 0.95, 0.7, 0.35 + 0.3 * sin(g.clock * 2.0 + i)))
		var n: int = m.O_QUAY.size()
		var o := TAU / n
		c.draw_circle(TAM + Vector2(2, 4), R + 8, Color(0, 0, 0, 0.4))
		c.draw_circle(TAM, R + 8, Color("#7a4a1c"))
		c.draw_circle(TAM, R + 6, Color("#e0a83a"))
		c.draw_circle(TAM, R + 2, Color("#7a4a1c"))
		for i in n:
			var a := goc - PI / 2 + i * o
			var ps := PackedVector2Array([TAM])
			for k in 9:
				ps.append(TAM + Vector2.from_angle(a + o * k / 8.0) * R)
			var col := Color(m.O_QUAY[i][3])
			c.draw_colored_polygon(ps, col.lightened(0.25) if i == trung and t < 0.0 and fmod(g.clock, 0.5) < 0.25 else col)
			c.draw_line(TAM, TAM + Vector2.from_angle(a) * R, Color("#fff0c0"), 1.5)
			var p := TAM + Vector2.from_angle(a + o / 2) * 66.0
			c.draw_circle(p, 13, Color(0.1, 0.07, 0.15, 0.45))
			giua(c, m.O_QUAY[i][1], p, 0.5 if i == 0 else 1.0)
		for i in 20:
			c.draw_circle(TAM + Vector2.from_angle(i * TAU / 20) * (R + 5), 2.0, Color("#fff4c0") if (i + int(g.clock * 6.0)) % 2 == 0 else Color("#c84a2a"))
		c.draw_circle(TAM, 17, Color("#7a4a1c"))
		c.draw_circle(TAM, 15, Color("#ffd86a"))
		c.draw_circle(TAM + Vector2(5, -3), 11, Color("#e0a83a"))
		c.draw_colored_polygon(PackedVector2Array([TAM + Vector2(-9, -R - 11), TAM + Vector2(9, -R - 11), TAM + Vector2(0, -R + 9)]), Color("#e8342a"))
		c.draw_polyline(PackedVector2Array([TAM + Vector2(-9, -R - 11), TAM + Vector2(0, -R + 9), TAM + Vector2(9, -R - 11)]), DEN, 1.5)
		c.draw_rect(Rect2(218, 4, 224, 140), Color(0.06, 0.04, 0.1, 0.6))
		var xep: Array = range(n)
		xep.sort_custom(func(x: int, y: int) -> bool: return m.O_QUAY[x][2] < m.O_QUAY[y][2])
		for j in n:
			var i: int = xep[j]
			var y := 7.0 + j * 13.4
			c.draw_rect(Rect2(224, y + 2, 9, 9), Color(m.O_QUAY[i][3]))
			chu(c, m.O_QUAY[i][0] + (" (có rồi: 1.500 xu)" if i == 0 and g.cuoi.co("lan") else ""), Vector2(238, y), 150, 9, VANG if i in [0, 5] else TRANG, 0, 3)
			chu(c, ("%.1f%%" % m.O_QUAY[i][2]).replace(".", ","), Vector2(386, y), 50, 9, TRANG, 2, 3)
		if loi != "":
			chu(c, loi, Vector2(214, 154), 232, 10 if loi.length() < 40 else 9, VANG)
		elif not g.cuoi.co("lan"):
			chu(c, "Còn %d lượt nữa là chắc chắn gặp Kỳ Lân" % maxi(1, m.CHAC_LAN + 1 - int(m.so()["xui"])), Vector2(214, 156), 232, 9, Color("#c8b8e8"))

# ==================== cau ca ====================
# id: [ten, bac, loi]
const CA := {
	"ro": ["Cá Rô Đồng", 0, "Mưa rào đầu mùa là nó rạch ngược lên bờ."], "giec": ["Cá Giếc", 0, "Nấu cháo cho người ốm thì nhất."], "tre": ["Cá Trê", 0, "Trơn tuột. Coi chừng cái ngạnh."],
	"loc": ["Cá Lóc", 0, "Nướng trui rơm vàng, chấm mắm me."], "bong": ["Cá Bống", 0, "Bé tí, kho tiêu thì hết cả nồi cơm."], "me": ["Cá Mè", 0, "Mè hoa hay mè trắng thì cũng lắm xương."],
	"tep": ["Tép Riu", 0, "Không phải cá, nhưng cứ ghi vào sổ."], "chach": ["Cá Chạch", 0, "Chạch chui bùn, lươn ngắn chê chạch dài."], "linh": ["Cá Linh", 0, "Nước nổi tràn đồng là nó về từng đàn."],
	"chep": ["Cá Chép", 1, "Con nào cũng nuôi mộng hóa rồng."], "lang": ["Cá Lăng", 1, "Sông Đà nước xiết mới có con to."], "thatlat": ["Cá Thát Lát", 1, "Lưng gù, quết chả dẻo quẹo."],
	"luon": ["Lươn Vàng", 1, "Chê chạch dài, còn mình thì ngắn."], "chim": ["Cá Chim", 1, "Chim, thu, nhụ, đé: đứng đầu mâm."], "anhvu": ["Cá Anh Vũ", 1, "Môi dày như ngậm sụn. Ngày xưa để tiến vua."],
	"bongtam": ["Bống Của Tấm", 2, "Bống bống bang bang, ăn cơm vàng cơm bạc nhà ta."], "trecoc": ["Trê Đi Kiện", 2, "Kiện cóc giành con, thua, đầu còn quấn khăn."], "ongtao": ["Chép Ông Táo", 2, "Hăm ba tháng Chạp bận lắm, còn lại thì rảnh."],
	"trang": ["Cá Ánh Trăng", 2, "Đớp bóng trăng nhiều quá nên sáng cả mình."], "thonbon": ["Cá Thờn Bơn", 2, "Chê người ta méo miệng, trời phạt méo miệng luôn."],
	"vumon": ["Chép Vượt Vũ Môn", 3, "Nhảy qua ba đợt sóng, mọc được đôi sừng."], "kinh": ["Kình Ngư Con", 3, "Cháu của Ngư Tinh. Chưa hư như ông nó."], "caong": ["Cá Ông Bé", 3, "Đỡ thuyền qua bão. Vuốt lưng rồi thả về."], "ngoclong": ["Ngọc Long Ngư", 3, "Vảy ngọc nhà Long Vương. Cả đời gặp một lần."]}
const BAC_CA := [["Thường", "#e8e4da"], ["Khá", "#6fd16a"], ["Hiếm", "#c58bff"], ["Thần", "#ffd23f"]]
# moi: [ten, vat lieu, ti le bon bac]
const MOI := [["Giun đất", "", [64, 27, 8, 1]], ["Thóc nếp", "nep", [45, 38, 14, 3]], ["Mật ong", "mat", [24, 42, 26, 8]]]
const XU_CA := [10, 25, 80, 250]     # lan dau gap loai do
const DU_RUA := 12

func loai_ca() -> int:
	return CA.keys().filter(func(k: String) -> bool: return int(game.st["ca"].get(k, 0)) > 0).size()

func ca_gieo(moi: int) -> String:
	var x := ri(100)
	var bac := 0
	for i in 4:
		x -= MOI[moi][2][i]
		if x < 0:
			bac = i
			break
	var ds: Array = CA.keys().filter(func(k: String) -> bool: return CA[k][1] == bac)
	var chua: Array = ds.filter(func(k: String) -> bool: return int(game.st["ca"].get(k, 0)) < 1)
	if not chua.is_empty() and ri(100) < 15:        # hoi nghieng ve loai chua co, so ca do bi
		ds = chua
	return ds[ri(ds.size())]

func ca_duoc(k: String) -> Array:            # ghi so, cap thuong; tra ve cac dong bao
	viec("cau")
	var ca: Dictionary = game.st["ca"]
	var dau := int(ca.get(k, 0)) < 1
	ca[k] = int(ca.get(k, 0)) + 1
	var bac: int = CA[k][1]
	var out: Array = []
	var n: int = [1, 2, 2, 3][bac]
	them_vl("ca", n)
	var s := "+%d Cá Tươi" % n
	if bac >= 2 or bac == 1 and ri(100) < 30:
		var h: int = maxi(1, bac)
		them_vl("sen", h)
		s += ", +%d Hạt Sen" % h
	out.append(s)
	if dau:
		game.kho.them_xu(XU_CA[bac])
		out.append("Loài mới! +%d xu" % XU_CA[bac])
		var c := loai_ca()
		if c >= DU_RUA and thu_moi("rua"):
			out.append("Đủ 12 loài: RÙA VÀNG nổi lên theo về!")
		if c >= CA.size() and not so()["tron"]:
			so()["tron"] = true
			game.kho.them_xu(1500)
			out.append("Trọn sổ cá! +1.500 xu và %s" % do_cap(4))
	game._save()
	return out

class AoCau extends Tro:
	var buoc_ := "nghi"          # nghi, quang, doi, can, keo, duoc
	var t := 0.0
	var moi := 0
	var con := ""                # ca dang can
	var nhap := 0.0              # phao nhap nhay gia
	var giu := false
	var o := 0.3                 # day o xanh 0..1
	var ov := 0.0
	var cv := 0.5                # ca o dau tren thanh
	var cd := 0.5
	var ct := 0.0
	var day := 0.35
	var tin: Array = []
	var so_mo := false
	var chon := ""
	const PHAO := Vector2(238, 142)
	func dung() -> void:
		san.don()
		phu.text = "Sổ cá %d/%d loài" % [m.loai_ca(), m.CA.size()]
		if so_mo:
			nut("Về ao câu", Rect2(340, 176, 98, 26), func() -> void:
				so_mo = false
				dung())
			return
		if buoc_ in ["nghi", "duoc"]:
			nut("Sổ cá", Rect2(378, 6, 64, 24), func() -> void:
				so_mo = true
				chon = ""
				dung())
			for i in 3:
				var d: Array = m.MOI[i]
				var co: int = 99 if d[1] == "" else g.nang.n("vl", d[1])
				nut(d[0] + ("" if d[1] == "" else " (%d)" % co), Rect2(6 + i * 110, 180, 106, 26), chon_moi.bind(i), "luc" if i == moi else "go", co < 1)
			nut("Quăng câu!", Rect2(338, 180, 104, 26), quang, "xanh")
	func chon_moi(i: int) -> void:
		moi = i
		dung()
	func quang() -> void:
		var v: String = m.MOI[moi][1]
		if v != "" and g.nang.n("vl", v) < 1:
			moi = 0
			v = ""
		if v != "":
			g.nang.add("vl", v, -1)
		buoc_ = "quang"
		t = 0.0
		loi = ""
		giu = false
		con = m.ca_gieo(moi)
		g.sfx("vung")
		dung()
	func cham(p: Vector2, nhan: bool) -> void:
		if so_mo:
			if nhan:
				var k := Vector2i(int((p.x - 6) / 54.5), int((p.y - 4) / 44.0))
				var i := k.y * 8 + k.x
				if k.x >= 0 and k.x < 8 and k.y >= 0 and i < m.CA.size():
					chon = m.CA.keys()[i]
			return
		giu = nhan
		if not nhan:
			return
		if buoc_ == "doi":
			buoc_ = "nghi"
			noi("Giật sớm quá! Phao chìm hẳn mới giật.", DO_)
			g.sfx("ne")
			dung()
		elif buoc_ == "can":
			buoc_ = "keo"
			t = 0.0
			o = 0.25
			ov = 0.0
			cv = 0.4
			cd = 0.5
			ct = 0.0
			day = 0.35
			g.sfx("trung")
	func bac() -> int:
		return m.CA[con][1]
	func cao_o() -> float:       # o xanh hep dan theo do hiem
		return [0.36, 0.32, 0.27, 0.24][bac()]
	func buoc(dt: float) -> void:
		t += dt
		loi_t -= dt
		if loi_t <= 0.0:
			loi = ""
		match buoc_:
			"quang":
				if t > 0.5:
					buoc_ = "doi"
					t = -m.rd(1.8, 5.0)
					nhap = 0.0
					g.sfx("dau")
			"doi":
				nhap -= dt
				if nhap < -0.9 and t < -0.6 and m.ri(100) < 2:
					nhap = 0.35
				if t >= 0.0:
					buoc_ = "can"
					t = 0.0
					g.sfx("goi")
			"can":
				if t > [1.3, 1.1, 0.95, 0.85][bac()]:
					buoc_ = "nghi"
					noi("Nó ăn hết mồi rồi đi mất…", DO_)
					dung()
			"keo":
				keo(dt)
	func keo(dt: float) -> void:
		var h := cao_o()
		ov = clampf(ov + (2.6 if giu else -2.2) * dt, -0.9, 0.9)
		o += ov * dt
		if o < 0.0 or o > 1.0 - h:
			o = clampf(o, 0.0, 1.0 - h)
			ov = 0.0
		ct -= dt
		if ct <= 0.0:
			ct = m.rd(0.5, 1.3) * [1.25, 1.0, 0.8, 0.7][bac()]
			cd = m.rd(0.06, 0.94)
		cv = move_toward(cv, cd, dt * [0.3, 0.42, 0.55, 0.66][bac()])
		var trong := cv >= o and cv <= o + h
		day += dt * (0.24 if trong else -0.17)
		if day >= 1.0:
			buoc_ = "duoc"
			tin = m.ca_duoc(con)
			g.sfx("goi")
			g.loe(Color(m.BAC_CA[bac()][1]))
			dung()
		elif day <= 0.0:
			buoc_ = "nghi"
			noi("Đứt cước! Con này khỏe thật.", DO_)
			g.sfx("ne")
			dung()
	func ve(c: Control) -> void:
		if so_mo:
			ve_so(c)
			return
		hinh(c, "ch_ao", Vector2(224, 212))
		var lac: float = sin(g.clock * 2.0) * 1.5
		for i in 3:              # bong ca bơi
			var x := fmod(g.clock * (9.0 + i * 4.0) + i * 170.0, 520.0) - 36.0
			c.draw_set_transform(Vector2(x, 128 + i * 17), 0.0, Vector2(1, 0.4))
			c.draw_circle(Vector2.ZERO, 9 + i * 2, Color(0.08, 0.12, 0.3, 0.28))
			c.draw_set_transform(Vector2.ZERO)
		var tay := Vector2(178, 152)
		g.art.draw(c, g.nv.hinh(), Vector2(160, 196), int(g.clock * 1.5) % 2, 1, false, false, 2.0)
		var dau := Vector2(214, 96) + Vector2(0, 8.0 * sin(g.clock * 14.0) if buoc_ == "keo" else 0.0)
		c.draw_line(tay, dau, Color("#4a2e1c"), 3.0)
		c.draw_line(tay, dau, Color("#c89a5a"), 1.5)
		var p := PHAO + Vector2(0, lac)
		if buoc_ == "quang":
			p = dau.lerp(PHAO, minf(1.0, t * 2.0)) - Vector2(0, 40.0 * sin(PI * minf(1.0, t * 2.0)))
		elif buoc_ == "doi" and nhap > 0.0:
			p.y += 4.0
		elif buoc_ in ["can", "keo"]:
			p.y += 13.0
		if not buoc_ in ["nghi", "duoc"]:
			c.draw_polyline(PackedVector2Array([dau, (dau + p) / 2 + Vector2(0, 6), p + Vector2(0, -10)]), Color(1, 1, 1, 0.7), 1.0)
			if buoc_ != "quang":
				for k in 2:
					var r := fmod(g.clock * (9.0 if buoc_ == "doi" else 26.0) + k * 9.0, 18.0) + 4.0
					c.draw_set_transform(PHAO + Vector2(0, 4), 0.0, Vector2(1, 0.35))
					c.draw_arc(Vector2.ZERO, r, 0, TAU, 20, Color(1, 1, 1, 0.6 * (1.0 - r / 23.0)), 1.5)
					c.draw_set_transform(Vector2.ZERO)
			if buoc_ in ["can", "keo"]:
				c.draw_rect(Rect2(p.x - 1, p.y - 14, 2, 6), Color("#e8382a"))
			else:
				hinh(c, "ch_phao", p + Vector2(0, 6))
		match buoc_:
			"nghi":
				if loi == "":
					chu(c, "Chọn mồi rồi quăng câu", Vector2(0, 8), 370, 11, VANG)
			"doi":
				chu(c, "Suỵt… chờ phao chìm hẳn", Vector2(0, 8), 448, 11, TRANG)
			"can":
				chu(c, "GIẬT!", PHAO + Vector2(-60, -56), 120, 22, Color("#ffe14d"), 1, 6)
				chu(c, "Chạm ngay vào màn hình", Vector2(0, 8), 448, 11, VANG)
			"keo":
				var T := Rect2(396, 14, 22, 176)
				c.draw_rect(T.grow(4), Color("#5a3a24"))
				c.draw_rect(T.grow(2), Color("#c89a5a"))
				c.draw_rect(T, Color("#1e3a6a"))
				var h := cao_o() * T.size.y
				var y0 := T.end.y - o * T.size.y - h
				c.draw_rect(Rect2(T.position.x, y0, T.size.x, h), Color("#4ac05a") if cv >= o and cv <= o + cao_o() else Color("#8a9a4a"))
				c.draw_rect(Rect2(T.position.x, y0, T.size.x, 2), Color("#c8ffb0"))
				giua(c, "ca_ro", Vector2(T.get_center().x, T.end.y - cv * T.size.y), 0.5, Color(0.1, 0.08, 0.2))
				var D := Rect2(426, 14, 9, 176)
				c.draw_rect(D.grow(2), DEN)
				c.draw_rect(Rect2(D.position.x, D.end.y - D.size.y * day, D.size.x, D.size.y * day), Color("#ff6a4a").lerp(Color("#8fe08f"), day))
				chu(c, "GIỮ tay: ô xanh lên · THẢ: ô xuống", Vector2(0, 8), 390, 11, VANG)
				chu(c, "Đừng để cá lọt ra ngoài", Vector2(0, 24), 390, 9, TRANG)
			"duoc":
				var B: Array = m.BAC_CA[bac()]
				var K := Rect2(94, 14, 260, 156)
				c.draw_rect(K, Color(0.07, 0.05, 0.13, 0.93))
				c.draw_rect(K, Color(B[1]), false, 2.0)
				for i in 10:
					var a: float = i * TAU / 10 + g.clock * 0.4
					c.draw_colored_polygon(PackedVector2Array([Vector2(224, 58), Vector2(224, 58) + Vector2.from_angle(a) * 42.0, Vector2(224, 58) + Vector2.from_angle(a + 0.25) * 42.0]), Color(Color(B[1]), 0.16))
				giua(c, "ca_" + con, Vector2(224, 58), 2.0)
				chu(c, m.CA[con][0], Vector2(98, 96), 252, 13, Color(B[1]))
				chu(c, m.CA[con][2], Vector2(98, 114), 252, 8, TRANG, 1, 2)
				for i in tin.size():
					chu(c, tin[i], Vector2(98, 128 + i * (13 if tin.size() < 4 else 10)), 252, 10 if tin.size() < 4 else 8, VANG if i else LUC, 1, 3)
		if buoc_ == "nghi":
			ve_loi(c, 8)
	func ve_so(c: Control) -> void:
		c.draw_rect(Rect2(0, 0, 448, 210), Color("#e8d4a4"))
		c.draw_rect(Rect2(2, 2, 444, 206), Color("#a87a44"), false, 1.0)
		var i := 0
		for k in m.CA:
			var o_ := Rect2(6 + (i % 8) * 54.5, 4 + (i / 8) * 44.0, 52, 42)
			var n := int(g.st["ca"].get(k, 0))
			var col := Color(m.BAC_CA[m.CA[k][1]][1])
			c.draw_rect(o_, Color("#2a3a5a") if n > 0 else Color("#8a7a5a"))
			c.draw_rect(o_, Color.WHITE if k == chon else col.darkened(0.15), false, 2.0 if k == chon else 1.0)
			giua(c, "ca_" + k, o_.get_center() + Vector2(0, -1), 0.8, Color.WHITE if n > 0 else Color(0.2, 0.17, 0.15, 0.7))
			if n > 1:
				chu(c, "x%d" % n, o_.position + Vector2(2, 28), 48, 8, VANG, 2, 3)
			i += 1
		if chon != "":
			var co := int(g.st["ca"].get(chon, 0)) > 0
			var B: Array = m.BAC_CA[m.CA[chon][1]]
			chu(c, "%s · %s" % [m.CA[chon][0] if co else "Chưa gặp loài này", B[0]], Vector2(8, 138), 432, 12, Color("#5a2a1c"), 0, 0)
			chu(c, m.CA[chon][2] if co else ("Mồi mật ong dễ gặp loài hiếm hơn." if m.CA[chon][1] >= 2 else "Cứ câu đều tay rồi sẽ gặp."), Vector2(8, 156), 432, 10, Color("#3a241a"), 0, 0)
		else:
			chu(c, "Bấm vào một con để xem chuyện của nó", Vector2(8, 142), 432, 11, Color("#5a2a1c"), 0, 0)
		chu(c, "12 loài: Rùa Vàng%s   ·   24 loài: 1.500 xu và một món Thần" % (" (đã nhận)" if g.cuoi.co("rua") else ""), Vector2(8, 186), 326, 9, Color("#7a4a2c"), 0, 0)

# ==================== choi de ====================
# ten, mau, mau song, giay cho, ti le gia vo %, loi
const DE := [
	["Dế Nhũi", "moc", 3, 2.6, 0, "Suốt ngày đào hang, ra sáng là chói mắt."], ["Dế Cơm", "vang", 4, 2.3, 0, "To xác, ăn khỏe, đánh thì ngại."], ["Dế Mọi", "than", 4, 2.0, 10, "Nhỏ mà lì, đuổi mãi không đi."],
	["Dế Than", "than", 5, 1.8, 18, "Đen từ đầu tới chân, cắn không nhả."], ["Dế Lửa", "lua", 5, 1.6, 25, "Chưa đánh đã đỏ cả mặt."], ["Dế Gáy Chuông", "vang", 6, 1.5, 32, "Gáy một tiếng, cả sới nín thở."],
	["Dế Tía", "lua", 6, 1.35, 40, "Vô địch ba mùa hội làng."], ["Dế Trời", "troi", 8, 1.2, 45, "Ở vườn nhà Ngọc Hoàng xuống. Hình như trốn đi chơi."]]
const DE_TOI_DA := 10
const KHAC_DE := {"can": "ne", "huc": "can", "ne": "huc"}      # don cua dich -> don khac no

func de_an() -> bool:                        # cho de an rau: du so bua thi len cap
	var c := so()
	if int(c["de_cap"]) >= DE_TOI_DA or game.nang.n("vl", "rau") < 1:
		return false
	game.nang.add("vl", "rau", -1)
	c["de_no"] = int(c["de_no"]) + 1
	if int(c["de_no"]) >= de_can():
		c["de_no"] = 0
		c["de_cap"] = int(c["de_cap"]) + 1
	game._save()
	return true

func de_can() -> int:
	return 1 + int(so()["de_cap"])

func de_mau() -> int:
	return 4 + int(so()["de_cap"]) / 2

func de_thang(i: int) -> String:             # thuong khi ha doi thu thu i
	viec("de")
	var c := so()
	var s := ""
	if i >= int(c["de_ha"]):
		c["de_ha"] = i + 1
		var k := 40 + 35 * i
		game.kho.them_xu(k)
		s = "Lần đầu hạ %s: +%d xu" % [DE[i][0], k]
		if i == DE.size() - 1:
			them_vl("keo", 3)
			s += ", 3 Keo và %s" % do_cap(3)
		elif i >= 3:
			them_vl("mai", 2)
			s += ", 2 Đá Mài"
	else:
		var k := tu_quy(15 + 5 * i)
		s = "Thắng! +%d xu" % k if k > 0 else "Thắng! Quỹ hôm nay hết xu rồi, đánh cho vui."
	game._save()
	return s

class ChoiDe extends Tro:
	var buoc_ := "chon"          # chon, nhin, doi_, don, xong
	var i := 0
	var t := 0.0
	var han := 1.0
	var don := ""                # don that cua dich
	var gia := ""                # dang dang gia vo
	var ta := ""
	var mau := [4, 4]
	var dia := [0.0, 0.0]        # rung khi trung don
	var kq := 0
	const DANG := {"can": 1, "huc": 2, "ne": 3}
	const TEN_DON := {"can": "Cắn", "huc": "Húc", "ne": "Né"}
	func vao() -> void:
		i = mini(int(m.so()["de_ha"]), m.DE.size() - 1)
	func dung() -> void:
		san.don()
		var c: Dictionary = m.so()
		phu.text = "Quỹ hôm nay: %d xu" % int(c["quy"])
		if buoc_ == "chon":
			nut("Con trước", Rect2(232, 150, 66, 24), doi_thu.bind(-1), "go", i == 0)
			nut("Con sau", Rect2(376, 150, 66, 24), doi_thu.bind(1), "go", i >= mini(int(c["de_ha"]), m.DE.size() - 1))
			nut("Vào sới!", Rect2(232, 180, 210, 26), bat_dau, "luc")
			var rau: int = g.nang.n("vl", "rau")
			var day: bool = int(c["de_cap"]) >= m.DE_TOI_DA
			nut("Dế đã lớn hết cỡ" if day else "Cho ăn rau (có %d)" % rau, Rect2(6, 180, 200, 26), cho_an, "go", day or rau < 1)
		elif buoc_ == "xong":
			nut("Đấu nữa", Rect2(114, 178, 104, 26), bat_dau, "luc")
			nut("Chọn đối thủ", Rect2(230, 178, 104, 26), func() -> void:
				buoc_ = "chon"
				vao()
				dung())
		else:
			for k in 3:
				var d: String = ["can", "huc", "ne"][k]
				nut(TEN_DON[d], Rect2(62 + k * 110, 178, 104, 26), danh.bind(d), ["do", "go", "xanh"][k])
	func doi_thu(k: int) -> void:
		i = clampi(i + k, 0, mini(int(m.so()["de_ha"]), m.DE.size() - 1))
		dung()
	func cho_an() -> void:
		var cu := int(m.so()["de_cap"])
		if m.de_an():
			g.sfx("goi" if int(m.so()["de_cap"]) > cu else "nhat")
			dung()
	func bat_dau() -> void:
		mau = [m.de_mau(), m.DE[i][2]]
		buoc_ = "doi_"
		t = 0.9
		ta = ""
		don = ""
		loi = ""
		dung()
	func hiep() -> void:
		don = ["can", "huc", "ne"][m.ri(3)]
		gia = don
		if m.ri(100) < m.DE[i][4]:
			gia = ["can", "huc", "ne"].filter(func(x: String) -> bool: return x != don)[m.ri(2)]
		han = m.DE[i][3] * (1.0 + 0.04 * (int(m.so()["de_cap"]) - 1))
		t = han
		ta = ""
		buoc_ = "nhin"
	func danh(d: String) -> void:
		if buoc_ != "nhin":
			return
		ta = d
		xu_don()
	func xu_don() -> void:
		gia = don
		buoc_ = "don"
		t = 1.0
		if ta == m.KHAC_DE[don]:
			mau[1] -= 1
			dia[1] = 0.4
			kq = 1
			noi("%s khắc %s! Trúng rồi!" % [TEN_DON[ta], TEN_DON[don]], LUC, 1.0)
			g.sfx("trung")
		elif ta == don:
			kq = 0
			noi("Cùng %s, chẳng ai hơn ai." % TEN_DON[ta].to_lower(), TRANG, 1.0)
			g.sfx("ne")
		else:
			mau[0] -= 1
			dia[0] = 0.4
			kq = -1
			noi("Chậm quá, dính đòn rồi!" if ta == "" else "%s thua %s. Đau!" % [TEN_DON[ta], TEN_DON[don]], DO_, 1.0)
			g.sfx("dau")
	func buoc(dt: float) -> void:
		dia[0] = maxf(0.0, dia[0] - dt)
		dia[1] = maxf(0.0, dia[1] - dt)
		if buoc_ in ["chon", "xong"]:
			return
		t -= dt
		if buoc_ == "nhin":
			if gia != don and t < han * 0.62:
				gia = don
				g.sfx("ne")
			if t <= 0.0:
				xu_don()
		elif t <= 0.0:
			if buoc_ == "don" and (mau[0] <= 0 or mau[1] <= 0):
				buoc_ = "xong"
				if mau[1] <= 0:
					noi(m.de_thang(i), VANG)
					g.sfx("goi")
				else:
					noi("Dế mình thua. Cho nó ăn thêm rau rồi quay lại.", DO_)
				dung()
			else:
				hiep()
				loi = ""
	func ve(c: Control) -> void:
		hinh(c, "ch_soi", Vector2(224, 212))
		var D: Array = m.DE[i]
		if buoc_ == "chon":
			var C: Dictionary = m.so()
			for k in 2:
				var o := Rect2(6 + k * 226, 6, 210, 138 if k else 168)
				c.draw_rect(o, Color(0.09, 0.05, 0.1, 0.88))
				c.draw_rect(o, Color("#e0a83a"), false, 1.0)
			chu(c, "Dế của mình · cấp %d" % int(C["de_cap"]), Vector2(8, 10), 206, 12, VANG)
			hinh(c, "de_vang", Vector2(112, 116), 0, false, 1.5)
			chu(c, "Máu %d · mắt nhanh +%d%%" % [m.de_mau(), 4 * (int(C["de_cap"]) - 1)], Vector2(8, 120), 206, 10, TRANG)
			if int(C["de_cap"]) < m.DE_TOI_DA:
				thanh(c, Rect2(36, 138, 150, 6), float(C["de_no"]) / m.de_can(), LUC)
				chu(c, "Ăn %d/%d bữa nữa thì lên cấp" % [int(C["de_no"]), m.de_can()], Vector2(8, 150), 206, 9, TRANG)
			chu(c, "%d/%d · %s" % [i + 1, m.DE.size(), D[0]], Vector2(234, 10), 206, 12, DO_)
			hinh(c, "de_" + D[1], Vector2(338, 96), 0, true, 1.5)
			chu(c, D[5], Vector2(234, 99), 206, 8, TRANG, 1, 3)
			chu(c, "Máu %d · chờ %s giây" % [D[2], ("%.1f" % D[3]).replace(".", ",")] + (" · hay giả vờ" if D[4] else ""), Vector2(234, 112), 206, 9, TRANG)
			chu(c, "Đã hạ. " + con_quy() if i < int(C["de_ha"]) else "Hạ lần đầu: %d xu" % (40 + 35 * i), Vector2(234, 127), 206, 8, LUC, 1, 3)
			return
		for k in 2:
			var ten: String = D[0] if k else "Dế của mình"
			chu(c, ten, Vector2(8 + k * 226, 50), 206, 11, DO_ if k else LUC, 2 if k else 0)
			for q in (int(D[2]) if k else m.de_mau()):
				var x: float = 440.0 - q * 13.0 if k else 14.0 + q * 13.0
				c.draw_circle(Vector2(x - (6 if k else 0), 72), 5.5, DEN)
				c.draw_circle(Vector2(x - (6 if k else 0), 72), 4.0, Color("#ff5a4a") if q < mau[k] else Color("#5a4a4a"))
		var lao := sin(PI * clampf(1.0 - t, 0.0, 1.0)) * 26.0 if buoc_ == "don" else 0.0
		var f0: int = DANG.get(ta, 0)
		var f1: int = DANG.get(gia, 0) if buoc_ in ["nhin", "don"] else 0
		if mau[0] <= 0: f0 = 4
		if mau[1] <= 0: f1 = 4
		var r0: float = sin(g.clock * 60.0) * dia[0] * 8.0
		var r1: float = sin(g.clock * 60.0) * dia[1] * 8.0
		hinh(c, "de_vang", Vector2(134 + (lao if kq >= 0 else lao * 0.3) + r0, 178), f0, false, 2.0, Color(1, 0.6, 0.6) if dia[0] > 0.0 else Color.WHITE)
		hinh(c, "de_" + D[1], Vector2(314 - (lao if kq <= 0 else lao * 0.3) + r1, 178), f1, true, 2.0, Color(1, 0.6, 0.6) if dia[1] > 0.0 else Color.WHITE)
		if buoc_ == "nhin":
			thanh(c, Rect2(154, 54, 140, 8), t / han, Color("#ff6a4a").lerp(Color("#ffe14d"), t / han))
			if i < 2:
				chu(c, {"can": "Nó dựng râu, sắp cắn!", "huc": "Nó cúi đầu, sắp húc!", "ne": "Nó lùi chân, sắp né!"}[gia], Vector2(120, 66), 208, 9, VANG)
		ve_loi(c, 82)

# ==================== dap nieu ====================
# ten, icon, xu hoac vat lieu
const TRONG_NIEU := [["60 xu", "vl_xu", 60, ""], ["30 xu", "vl_xu", 30, ""], ["Mật Ong", "vl_mat", 2, "mat"], ["Đá Mài", "vl_mai", 1, "mai"], ["Nước", "", 0, ""], ["Tro bếp", "", 0, ""]]
const BUOC_CHAN := 17.0

func nieu_mo(k: int) -> String:              # vo nieu dung thu thu k
	var d: Array = TRONG_NIEU[k]
	if d[2] > 0:
		viec("nieu")
	if d[3] != "":
		them_vl(d[3], d[2])
		game._save()
		return "Trúng %s x%d!" % [d[0], d[2]]
	if d[2] > 0:
		var x := tu_quy(d[2])
		game._save()
		return "Lì xì rơi xuống: +%d xu!" % x if x > 0 else "Lì xì rỗng, quỹ hôm nay hết xu rồi."
	return "Ào! Ướt như chuột lột." if d[0] == "Nước" else "Phụt! Tro bay đen cả mặt."

class DapNieu extends Tro:
	var buoc_ := "nghi"          # nghi, nhin, mu, xong
	var t := 0.0
	var trong: Array = [0, 1, 2, 3, 4, 5]
	var vo := [false, false, false, false, false, false]
	var x := 224.0
	var gay := 3
	var vung := 0.0
	var sang := 0.0              # he khan sau khi dap trung
	var mach := ""
	var mach_t := 0.0
	var mach_x := 224.0
	var duoc: Array = []
	func vt(i: int) -> float:
		return 52.0 + i * 68.8
	func dung() -> void:
		san.don()
		var con := int(m.so()["nieu"])
		phu.text = "Còn %d ván hôm nay" % con
		if buoc_ in ["nghi", "xong"]:
			nut("Hết niêu, mai quay lại" if con < 1 else "Bịt mắt, vào ván!", Rect2(144, 180, 160, 27), bat_dau, "luc", con < 1)
		elif buoc_ == "mu":
			nut("Trái", Rect2(8, 180, 96, 27), di.bind(-1), "xanh")
			nut("Phải", Rect2(110, 180, 96, 27), di.bind(1), "xanh")
			nut("Đập! (còn %d gậy)" % gay, Rect2(296, 180, 144, 27), dap, "do")
	func bat_dau() -> void:
		var c: Dictionary = m.so()
		if int(c["nieu"]) < 1:
			return
		c["nieu"] = int(c["nieu"]) - 1
		g._save()
		for i in 6:              # xao nieu
			var j: int = i + m.ri(6 - i)
			var y: int = trong[i]
			trong[i] = trong[j]
			trong[j] = y
		vo = [false, false, false, false, false, false]
		x = m.rd(150.0, 298.0)
		gay = 3
		duoc = []
		mach = ""
		loi = ""
		buoc_ = "nhin"
		t = 4.0
		dung()
	func gan() -> int:           # nieu con nguyen gan nhat
		var b := -1
		for i in 6:
			if not vo[i] and (b < 0 or absf(vt(i) - x) < absf(vt(b) - x)):
				b = i
		return b
	func di(k: int) -> void:
		x = clampf(x + k * m.BUOC_CHAN * m.rd(0.7, 1.3), 24.0, 424.0)
		g.sfx("ne")
		var d := vt(gan()) - x
		var that: bool = m.ri(100) < 80
		if not that:
			d = -d
		if absf(d) < 12.0 and that:
			mach = ["Đấy đấy, đập đi!", "Ngay trên đầu kìa!", "Chuẩn rồi!"][m.ri(3)]
		else:
			var ben := "trái" if d < 0.0 else "phải"
			mach = ["Sang %s!", "Nhích %s tí nữa!", "%s cơ mà!"][m.ri(3)] % ben
			mach = mach.left(1).to_upper() + mach.substr(1)
		mach_t = 1.6
		mach_x = m.rd(70.0, 378.0)
	func dap() -> void:
		if gay < 1 or vung > 0.0 or sang > 0.0:
			return
		gay -= 1
		vung = 0.35
		var i := gan()
		if i >= 0 and absf(vt(i) - x) <= 14.0:
			vo[i] = true
			var s: String = m.nieu_mo(trong[i])
			duoc.append(s)
			noi(s, VANG if m.TRONG_NIEU[trong[i]][2] > 0 else DO_, 1.7)
			sang = 1.7
			g.sfx("trung")
		else:
			noi("Vút! Trúng mỗi không khí.", DO_, 1.3)
			sang = 0.0
			g.sfx("vung")
		if gay < 1:
			buoc_ = "xong"
		dung()
	func buoc(dt: float) -> void:
		vung = maxf(0.0, vung - dt)
		sang = maxf(0.0, sang - dt)
		mach_t -= dt
		loi_t -= dt
		if loi_t <= 0.0:
			loi = ""
		if buoc_ == "nhin":
			t -= dt
			if t <= 0.0:
				buoc_ = "mu"
				dung()
	func ve(c: Control) -> void:
		hinh(c, "ch_san", Vector2(224, 212))
		for i in 6:
			var X := vt(i)
			var lac: float = sin(g.clock * 1.4 + i) * 1.5
			c.draw_line(Vector2(X, 33), Vector2(X + lac, 84), Color("#8a6232"), 2.5)
			hinh(c, "ch_nieu", Vector2(X + lac, 124), 1 if vo[i] else 0)
			if buoc_ == "nhin" or buoc_ == "xong":
				var d: Array = m.TRONG_NIEU[trong[i]]
				c.draw_rect(Rect2(X - 29, 43, 58, 36), Color(0.08, 0.05, 0.12, 0.85))
				if d[1] != "":
					giua(c, d[1], Vector2(X, 55))
				else:
					var mv := Color("#5ab8ff") if d[0] == "Nước" else Color("#8a8a92")
					if d[0] == "Nước":
						c.draw_circle(Vector2(X, 57), 6, mv)
						c.draw_colored_polygon(PackedVector2Array([Vector2(X - 5, 54), Vector2(X, 45), Vector2(X + 5, 54)]), mv)
						c.draw_circle(Vector2(X - 2, 58), 1.5, Color.WHITE)
					else:
						c.draw_colored_polygon(PackedVector2Array([Vector2(X - 11, 62), Vector2(X - 4, 52), Vector2(X + 1, 49), Vector2(X + 5, 54), Vector2(X + 11, 62)]), mv)
						c.draw_line(Vector2(X - 4, 54), Vector2(X + 1, 51), Color("#c8c8d0"), 2.0)
				chu(c, d[0], Vector2(X - 30, 66), 60, 8, VANG if d[2] else Color("#b8b0c0"), 1, 3)
		var a := -0.9 + (1.5 * sin(PI * (1.0 - vung / 0.35)) if vung > 0.0 else 0.0)
		g.art.draw(c, g.nv.hinh(), Vector2(x, 178), 0, 0, false, false, 1.6)
		if buoc_ != "nghi":
			c.draw_rect(Rect2(x - 10, 143, 20, 5), Color("#e8382a"))
			c.draw_line(Vector2(x + 9, 145), Vector2(x + 15, 151), Color("#e8382a"), 2.0)
		var tay := Vector2(x + 9, 162)
		c.draw_line(tay, tay + Vector2(-9, -34).rotated(a + 0.9), DEN, 6.0)
		c.draw_line(tay, tay + Vector2(-9, -34).rotated(a + 0.9), Color("#d8a860"), 4.0)
		if buoc_ == "mu" and sang <= 0.0:
			c.draw_rect(Rect2(0, 0, 448, 210), Color(0.03, 0.02, 0.06, 0.985))
			for k in 30:
				c.draw_line(Vector2(k * 16.0, 0), Vector2(k * 16.0 - 30.0, 210), Color(0.5, 0.1, 0.1, 0.06), 5.0)
			chu(c, "Tối om… nghe bà con mách mà dò", Vector2(0, 10), 448, 10, Color("#8a80a0"))
		if buoc_ == "mu" and mach_t > 0.0:
			var w: float = g.font.get_string_size(mach, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 18.0
			var p := Vector2(clampf(mach_x - w / 2, 4.0, 444.0 - w), 112)
			c.draw_rect(Rect2(p, Vector2(w, 21)), Color("#fff4d8"))
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(w / 2 - 5, 21), p + Vector2(w / 2 + 5, 21), p + Vector2(w / 2, 28)]), Color("#fff4d8"))
			chu(c, mach, p + Vector2(0, 3), w, 12, Color("#5a2a1c"), 1, 0)
		match buoc_:
			"nghi":
				ve_bang(c, "Sáu niêu, ba gậy, một cái khăn bịt mắt", con_quy())
			"nhin":
				chu(c, "Nhớ kỹ chỗ đứng! Bịt mắt sau %d…" % ceili(t), Vector2(0, 6), 448, 13, VANG)
			"xong":
				if loi == "":
					ve_bang(c, "Hết gậy! Trúng %d niêu" % duoc.size(), con_quy())
		ve_loi(c, 86)
	func ve_bang(c: Control, a: String, b: String) -> void:
		c.draw_rect(Rect2(84, 134, 280, 38), Color(0.08, 0.05, 0.12, 0.85))
		chu(c, a, Vector2(84, 137), 280, 11, VANG)
		chu(c, b, Vector2(84, 154), 280, 9, TRANG)

# ==================== o an quan ====================
# ten, hinh nguoi, xu, loi
const BAN_OQ := [["Cô Tấm", "tam", 20, "Em nhặt thóc quen tay rồi."], ["Chú Cuội", "cuoi", 40, "Ta chưa nói dối ai bao giờ."], ["Ông Đồ", "tiembua", 60, "Đi một nước, nhìn ba nước."]]

# ban co: d[0..4] dan ben minh (trai sang phai), 5 o quan phai, 6..10 dan ben kia (phai sang trai), 11 o quan trai; q[0] quan phai, q[1] quan trai; a = so da an
static func oq_moi() -> Dictionary:
	return {"d": [5, 5, 5, 5, 5, 0, 5, 5, 5, 5, 5, 0], "q": [true, true], "a": [0, 0]}

static func oq_co(b: Dictionary, i: int) -> int:      # diem trong o
	return int(b["d"][i]) + (10 if i == 5 and b["q"][0] or i == 11 and b["q"][1] else 0)

# di mot nuoc, ghi lai tung buoc de ve: [kieu, o, so]
static func oq_di(b: Dictionary, ai: int, o: int, huong: int) -> Array:
	var out: Array = []
	var d: Array = b["d"]
	var i := o
	for _v in 60:
		var n := int(d[i])
		d[i] = 0
		out.append(["boc", i, n])
		for _k in n:
			i = posmod(i + huong, 12)
			d[i] += 1
			out.append(["rai", i, 1])
		var j := posmod(i + huong, 12)
		if oq_co(b, j) > 0:
			if j == 5 or j == 11:
				return out
			i = j
			continue
		while oq_co(b, j) == 0:                     # an, co the an lien nhieu o
			var k := posmod(j + huong, 12)
			var x := oq_co(b, k)
			if x == 0:
				return out
			d[k] = 0
			if k == 5:
				b["q"][0] = false
			elif k == 11:
				b["q"][1] = false
			b["a"][ai] += x
			out.append(["an", k, x])
			j = posmod(k + huong, 12)
		return out
	return out

static func oq_het(b: Dictionary) -> bool:
	return oq_co(b, 5) == 0 and oq_co(b, 11) == 0

static func oq_nuoc(b: Dictionary, ai: int) -> Array:      # cac nuoc di duoc
	var out: Array = []
	for i in range(ai * 6, ai * 6 + 5):
		if b["d"][i] > 0:
			out.append([i, 1])
			out.append([i, -1])
	return out

static func oq_rai(b: Dictionary, ai: int) -> bool:        # ben minh sach dan: bo nam quan ra rai (thieu thi vay)
	for i in range(ai * 6, ai * 6 + 5):
		if b["d"][i] > 0:
			return false
	for i in range(ai * 6, ai * 6 + 5):
		b["d"][i] = 1
	b["a"][ai] -= 5
	return true

static func oq_thu(b: Dictionary) -> void:                 # het quan tan dan: ben nao thu dan ben ay
	for i in 5:
		b["a"][0] += b["d"][i]
		b["a"][1] += b["d"][6 + i]
		b["d"][i] = 0
		b["d"][6 + i] = 0

static func oq_tinh(b: Dictionary, ai: int, sau: int) -> int:      # hon thua sau vai nuoc, nhin tu ben `ai` sap di
	if oq_het(b) or sau <= 0:
		var c: Dictionary = b.duplicate(true)
		if oq_het(b):
			oq_thu(c)
		return c["a"][ai] - c["a"][1 - ai]
	oq_rai(b, ai)
	var tot := -999
	for x in oq_nuoc(b, ai):
		var c: Dictionary = b.duplicate(true)
		oq_di(c, ai, x[0], x[1])
		tot = maxi(tot, -oq_tinh(c, 1 - ai, sau - 1))
	return tot

func oq_may(b: Dictionary, kho_: int) -> Array:            # may chon nuoc
	var ds := oq_nuoc(b, 1)
	if ds.is_empty() or kho_ == 0 and ri(100) < 60:
		return [] if ds.is_empty() else ds[ri(ds.size())]
	var tot: Array = []
	var diem := -9999
	for x in ds:
		var c: Dictionary = b.duplicate(true)
		oq_di(c, 1, x[0], x[1])
		var s := -oq_tinh(c, 0, [0, 1, 2][kho_])
		if s > diem:
			diem = s
			tot = []
		if s == diem:
			tot.append(x)
	return tot[ri(tot.size())]

func oq_thuong(k: int) -> String:            # thang ban choi thu k
	viec("oq")
	var c := so()
	var s := ""
	var dau: bool = not c["oq"].any(func(v) -> bool: return int(v) == k)      # so doc tu file luu la float
	if dau:
		c["oq"].append(k)
		game.kho.them_xu(50 + 70 * k)
		s = "Lần đầu thắng %s: +%d xu" % [BAN_OQ[k][0], 50 + 70 * k]
		if k == 2:
			s += " và %s" % do_cap(3)
	else:
		var x := tu_quy(BAN_OQ[k][2])
		s = "Thắng! +%d xu" % x if x > 0 else "Thắng! Quỹ hôm nay hết xu, coi như được tiếng."
	game._save()
	return s

class OAnQuan extends Tro:
	var buoc_ := "chon"          # chon, minh, may, rai, xong
	var ban := {}                # ban co that
	var hien := {}               # ban co dang ve (dang rai tung vien)
	var viec: Array = []
	var luot := 0
	var chon := -1
	var k := 0
	var t := 0.0
	var tay := -1                # o dang co ban tay
	var nuoc := 0
	func vao() -> void:
		k = mini(m.so()["oq"].size(), 2)
	func o(i: int) -> Rect2:
		if i == 5:
			return Rect2(355, 50, 50, 100)
		if i == 11:
			return Rect2(43, 50, 50, 100)
		return Rect2(94 + i * 52, 100, 52, 50) if i < 5 else Rect2(94 + (10 - i) * 52, 50, 52, 50)
	func dung() -> void:
		san.don()
		phu.text = "Quỹ hôm nay: %d xu" % int(m.so()["quy"])
		if buoc_ == "chon":
			for i in 3:
				nut("Mời %s" % m.BAN_OQ[i][0], Rect2(22 + i * 138, 168, 128, 26), bat_dau.bind(i), "luc" if i == k else "go")
		elif buoc_ == "xong":
			nut("Ván nữa", Rect2(114, 178, 104, 26), bat_dau.bind(k), "luc")
			nut("Đổi bạn chơi", Rect2(230, 178, 104, 26), func() -> void:
				buoc_ = "chon"
				dung())
		elif buoc_ == "minh":
			nut("Rải sang trái", Rect2(110, 180, 110, 26), di.bind(-1), "xanh", chon < 0)
			nut("Rải sang phải", Rect2(228, 180, 110, 26), di.bind(1), "xanh", chon < 0)
	func bat_dau(i: int) -> void:
		k = i
		ban = m.oq_moi()
		hien = ban.duplicate(true)
		chon = -1
		nuoc = 0
		loi = ""
		toi_luot(0)
	func toi_luot(ai: int) -> void:
		luot = ai
		tay = -1
		if m.oq_het(ban) or nuoc >= 160:
			m.oq_thu(ban)
			hien = ban.duplicate(true)
			buoc_ = "xong"
			var a: Array = ban["a"]
			if a[0] > a[1]:
				noi(m.oq_thuong(k), VANG)
				g.sfx("goi")
			elif a[0] == a[1]:
				noi("Hòa! Hai bên đều %d." % a[0], TRANG)
			else:
				noi("Thua %d viên. Ván sau gỡ." % (a[1] - a[0]), DO_)
			dung()
			return
		if m.oq_rai(ban, ai):
			noi("%s hết dân, bỏ 5 viên ra rải." % ("Mình" if ai == 0 else m.BAN_OQ[k][0]), TRANG, 1.6)
		hien = ban.duplicate(true)
		buoc_ = "minh" if ai == 0 else "may"
		t = 0.8
		chon = -1
		dung()
	func cham(p: Vector2, nhan: bool) -> void:
		if not nhan or buoc_ != "minh":
			return
		for i in 5:
			if o(i).has_point(p) and ban["d"][i] > 0:
				chon = i
				g.sfx("nhat")
				dung()
	func di(h: int) -> void:
		if chon >= 0 and buoc_ == "minh":
			chay(chon, h)
	func chay(i: int, h: int) -> void:
		nuoc += 1
		viec = m.oq_di(ban, luot, i, h)
		buoc_ = "rai"
		t = 0.0
		dung()
	func buoc(dt: float) -> void:
		loi_t -= dt
		if loi_t <= 0.0 and buoc_ != "xong":
			loi = ""
		t -= dt
		if t > 0.0:
			return
		if buoc_ == "may":
			var x: Array = m.oq_may(ban, k)
			chay(x[0], x[1])
		elif buoc_ == "rai":
			if viec.is_empty():
				toi_luot(1 - luot)
				return
			var v: Array = viec.pop_front()
			tay = v[1]
			t = 0.16
			match v[0]:
				"boc":
					hien["d"][v[1]] = 0
					t = 0.28
				"rai":
					hien["d"][v[1]] += 1
					g.am("nhat", false, 1.2)
				"an":
					hien["d"][v[1]] = 0
					if v[1] == 5:
						hien["q"][0] = false
					elif v[1] == 11:
						hien["q"][1] = false
					hien["a"][luot] += v[2]
					noi("%s ăn %d!" % ["Mình" if luot == 0 else m.BAN_OQ[k][0], v[2]], LUC if luot == 0 else DO_, 1.2)
					g.sfx("trung")
					t = 0.6
	func ve(c: Control) -> void:
		hinh(c, "ch_chieu", Vector2(224, 212))
		if buoc_ == "chon":
			for i in 3:
				var O := Rect2(22 + i * 138, 16, 128, 148)
				c.draw_rect(O, Color(0.16, 0.09, 0.08, 0.9))
				c.draw_rect(O, Color("#e0a83a"), false, 1.0)
				var B: Array = m.BAN_OQ[i]
				g.art.draw(c, B[1], Vector2(O.get_center().x, 96), int(g.clock * 2.0) % 2, 0, false, false, 2.0)
				chu(c, B[0], O.position + Vector2(0, 84), 128, 12, VANG)
				chu(c, ["Dễ", "Vừa", "Khó"][i], O.position + Vector2(0, 100), 128, 10, [LUC, VANG, DO_][i])
				chu(c, B[3], O.position + Vector2(0, 115), 128, 7, TRANG, 1, 2)
				var dau: bool = not m.so()["oq"].any(func(v) -> bool: return int(v) == i)
				chu(c, "Thắng lần đầu: %d xu" % (50 + 70 * i) if dau else "Thắng: %d xu từ quỹ" % B[2], O.position + Vector2(0, 130), 128, 8, TRANG, 1, 2)
			return
		# ban co ve phan tren chieu
		var net := Color("#7a2a1c")
		var giua_ := Vector2(224, 100)
		for s in [-1, 1]:
			var ps := PackedVector2Array()
			for q in 17:
				ps.append(giua_ + Vector2(s * (130 + 50 * sin(PI * q / 16.0)), -50 + 100 * q / 16.0))
			c.draw_colored_polygon(ps, Color("#f4dca0"))
			c.draw_polyline(ps, net, 2.0)
		c.draw_rect(Rect2(94, 50, 260, 100), Color("#f8e6b4"))
		for i in 5:
			if buoc_ == "minh" and ban["d"][i] > 0:
				c.draw_rect(o(i).grow(-2), Color("#ffd86a") if i == chon else Color(1, 0.85, 0.35, 0.22 + 0.14 * sin(g.clock * 4.0)))
		if tay >= 0 and buoc_ == "rai":
			c.draw_rect(o(tay).grow(-2), Color(0.5, 0.85, 0.5, 0.45) if luot == 0 else Color(1.0, 0.55, 0.4, 0.45))
		c.draw_rect(Rect2(94, 50, 260, 100), net, false, 2.0)
		c.draw_line(Vector2(94, 100), Vector2(354, 100), net, 2.0)
		for i in range(1, 5):
			c.draw_line(Vector2(94 + i * 52, 50), Vector2(94 + i * 52, 150), net, 2.0)
		for i in 12:
			var O := o(i)
			var tam := O.get_center() + Vector2(0, -3)
			if i == 5 and hien["q"][0] or i == 11 and hien["q"][1]:
				giua(c, "ch_quan", tam + Vector2(0, -20))
				tam.y += 16
			var n := int(hien["d"][i])
			for q in mini(n, 16):
				var r := 3.4 * sqrt(q + 0.3)
				hinh(c, "ch_dan", tam + Vector2.from_angle(q * 2.4 + i) * Vector2(r * 1.25, r) + Vector2(0, 5), (q + i) % 4)
			if i == 5 or i == 11:
				chu(c, str(n), O.position + Vector2(5 if i == 5 else 0, 70), 45, 9, Color("#fff4d8"), 0 if i == 5 else 2, 4)
			else:
				chu(c, str(n), O.position + Vector2(2, O.size.y - 13), O.size.x - 5, 9, Color("#fff4d8"), 2, 4)
		for ai in 2:
			var y := 156 if ai == 0 else 14
			var ten: String = "Mình" if ai == 0 else m.BAN_OQ[k][0]
			g.art.draw(c, g.nv.hinh() if ai == 0 else m.BAN_OQ[k][1], Vector2(30 if ai == 0 else 416, y + (44 if ai == 0 else 32)), 0, 0, false, false, 1.5)
			chu(c, "%s: %d" % [ten, hien["a"][ai]], Vector2(48, y - 1) if ai == 0 else Vector2(270, y), 130, 12, LUC if ai == 0 else DO_, 0 if ai == 0 else 2)
		if loi != "":
			ve_loi(c, 24 if buoc_ != "xong" else 90)
		elif buoc_ == "minh":
			chu(c, "Chọn một ô bên dưới" if chon < 0 else "Rải sang bên nào?", Vector2(150, 157), 190, 11, VANG)
		elif buoc_ == "may":
			chu(c, "%s đang nghĩ…" % m.BAN_OQ[k][0], Vector2(30, 28), 230, 11, VANG)

# ==================== Thap Chin Tang May ====================
const TANG := 30
const BOSS_THAP := ["babi", "mada", "hotinh", "ngutinh", "phamnhan", "quychua"]
const QUAI_THAP := [["dacon", "nang", "song", "chuot", "ran"], ["matroi", "linhan", "ambinh", "tom", "haiau"], ["ho", "khi", "bdao", "blua", "quyhang"], ["bua", "loan", "marung", "horung", "cungky"], ["saoroi", "caithanh", "thuytoc", "hondoi", "quytrao"], ["magio", "cuatuong", "khilong", "thienbinh", "dodang"]]
const BOSS_HE := [[1.0, 1.0], [1.0, 1.0], [1.0, 1.15], [1.0, 1.0], [1.15, 1.25], [1.3, 1.35]]      # nhan mau, don
const THU_THAP := {10: "ho", 20: "sat", 30: "rong"}
const SUC_THAP := [30, 70, 115, 165, 205, 245]      # suc manh nen co cho moi nam tang
var dang_leo := 0                # tang dang danh, 0 la khong

func thap_cao() -> int:
	return clampi(int(game.st.get("thap", 0)), 0, TANG)

func thap_dot(t: int) -> Array:              # cac dot quai cua mot tang, tang nao cung co dinh
	var b := (t - 1) / 5
	if t % 5 == 0:
		return [[BOSS_THAP[b]]]
	var q: Array = QUAI_THAP[b]
	var k := t % 5
	var out: Array = []
	for d in 2 + int(k == 4):
		var w: Array = []
		for i in 3 + d + int(b >= 3 and k >= 3):
			w.append(q[(k * 2 + d + i % (2 + d)) % q.size()])
		out.append(w)
	return out

func thap_he(t: int) -> Array:               # he so mau, don cua quai thuong
	var x := (t - 1) / float(TANG - 1)
	var ds: Array = thap_dot(t).reduce(func(o: Array, w: Array) -> Array: return o + w, [])      # moi tang quai trau mong khac nhau: dua ve cung mot muc roi moi nhan len
	var tb: float = ds.reduce(func(s: float, k: String) -> float: return s + game.arena.FOES[k]["hp"], 0.0) / ds.size()
	return [lerpf(80.0, 520.0, x) / tb, lerpf(1.0, 5.4, x)]

func thap_xu(t: int) -> int:
	return 40 + 15 * t if t % 5 else 100 + 25 * t

func thap_qua(t: int) -> String:             # dong gioi thieu qua lan dau
	var s := "%d xu" % thap_xu(t)
	if t % 5 == 0:
		s += ", %d Đá Mài, %d Keo" % [2 + t / 10, 1 + t / 10]
	elif t % 2 == 0:
		s += ", 2 Đá Vá"
	if THU_THAP.has(t):
		s += " và " + game.cuoi.DS[THU_THAP[t]]["ten"]
	elif t % 5 == 0:
		s += ", một món đồ"
	return s

func thap_thuong(t: int) -> void:            # goi sau khi thang tang t
	viec("thap")
	var tam: Vector2 = game.arena.hero["pos"]
	if t > thap_cao():
		game.st["thap"] = t
		game.kho.them_xu(thap_xu(t))
		if t % 5 == 0:
			them_vl("mai", 2 + t / 10)
			them_vl("keo", 1 + t / 10)
		elif t % 2 == 0:
			them_vl("dava", 2)
		if THU_THAP.has(t):
			thu_moi(THU_THAP[t])
		elif t % 5 == 0:
			game.rot.tha(tam, [{"loai": "do", "id": game.rot.chon(3 if t < 25 else 4), "n": 1}])
	elif t % 5 == 0:
		them_vl("mai", 1)
	if t == TANG:                            # dinh thap: lan nao len toi cung co co hoi ra do Than Thoai
		var id: String = game.kho.gieo_do(9)
		if id != "":
			game.rot.tha(tam, [{"loai": "do", "id": id, "n": 1}])
	game._save()

func _nhip_thap() -> void:                   # quai vua hien ra: tinh lai suc theo tang chu khong theo cot truyen
	var a = game.arena
	if dang_leo < 1 or not a.fighting:
		return
	var h := thap_he(dang_leo)
	for f in a.foes:
		if f.has("thap"):
			continue
		f["thap"] = true
		if f["ai"] == "sanb":                # boss gan dinh thap du hon con o vung san
			var B: Array = BOSS_HE[(dang_leo - 1) / 5]
			f["max"] = roundf(f["max"] * B[0])
			f["hp"] = f["max"]
			f["dmg"] = roundf(f["dmg"] * B[1])
			continue
		var G: Dictionary = a.FOES[f["kind"]]
		var ta := 2.2 if f.has("ta") else 1.0      # con tinh anh van day hon
		var con: float = f["hp"] / maxf(f["max"], 1.0)
		f["max"] = roundf(G["hp"] * h[0] * ta)
		f["hp"] = roundf(f["max"] * con)
		f["dmg"] = roundf(G["dmg"] * h[1] * (1.15 if f.has("ta") else 1.0))

func leo(t: int) -> bool:                    # danh mot tang, ngay truoc cua thap
	var a = game.arena
	if game.busy or a.fighting or t < 1 or t > mini(TANG, thap_cao() + 1):
		return false
	game.busy = true
	game.tu.dung()
	game._chot()
	var cho: Vector2 = a.hero["pos"]
	for k in ["bht_thap", "thap"]:
		if game.maps[game.room]["spots"].has(k):
			cho = game.spot(k) + Vector2(0, 50)
	if not game.auto:
		var tw: Tween = game.create_tween()
		tw.tween_method(func(q: Vector2) -> void: a.hero["pos"] = q, a.hero["pos"], cho, 0.35)
		await tw.finished
	a.hero["pos"] = cho
	var dot := thap_dot(t)
	var boss: bool = t % 5 == 0
	game.lop.bang("Tầng %d" % t, a.FOES[dot[0][0]]["name"] + " giữ cửa" if boss else "%d đợt quái" % dot.size(), VANG, 1.8)
	var job := {"mid": cho + Vector2(0, -34)}      # khung nhin nam gon trong san thap, it dinh cau
	if boss:
		job.merge({"kind": "sanb", "id": dot[0][0], "ra": cho + Vector2(0, -60)})
	dang_leo = t
	if not game.get_tree().process_frame.is_connected(_nhip_thap):
		game.get_tree().process_frame.connect(_nhip_thap)
	var cu: String = game.loot_kind
	game.loot_kind = "bay"
	game.chot_song = true
	var won: bool = await game.fight(dot, job)
	game.loot_kind = cu
	game.get_tree().process_frame.disconnect(_nhip_thap)
	dang_leo = 0
	a.v9.ds.clear()
	a.hero["pos"] = cho
	if won:
		var moi := t > thap_cao()
		thap_thuong(t)
		if moi:
			game.lop.bang("Qua tầng %d!" % t, "Đứng trên đỉnh Tháp Chín Tầng Mây!" if t == TANG else "Quà: " + thap_qua(t), Color("#ffd23f"), 2.6)
	game.busy = false
	game._tha()
	return won

class Thap extends Tro:
	var t := 1
	func vao() -> void:
		t = mini(m.thap_cao() + 1, m.TANG)
	func dung() -> void:
		san.don()
		phu.text = "Cao nhất: tầng %d/%d" % [m.thap_cao(), m.TANG]
		nut("Xuống", Rect2(134, 180, 62, 26), doi.bind(-1), "go", t <= 1)
		nut("Lên", Rect2(200, 180, 62, 26), doi.bind(1), "go", t >= mini(m.thap_cao() + 1, m.TANG))
		nut("Đánh tầng %d" % t if t > m.thap_cao() else "Đánh lại tầng %d" % t, Rect2(292, 180, 150, 26), danh, "do")
	func doi(k: int) -> void:
		t = clampi(t + k, 1, mini(m.thap_cao() + 1, m.TANG))
		dung()
	func danh() -> void:
		g._close_overlay()
		m.leo(t)
	func ve(c: Control) -> void:
		for y in 21:
			c.draw_rect(Rect2(0, y * 10, 448, 10), Color("#1c1840").lerp(Color("#b86a8a"), y / 21.0))
		for i in 30:
			c.draw_rect(Rect2(fmod(i * 97.0, 448.0), fmod(i * 31.0, 120.0), 1, 1), Color(1, 1, 0.8, 0.5 + 0.4 * sin(g.clock * 2.0 + i)))
		# thap ben trai: ba muoi bac, sang toi dau la da qua toi do
		for i in m.TANG:
			var w: float = 88.0 - i * 1.9
			var y: float = 196.0 - i * 6.1
			var qua: bool = i < m.thap_cao()
			var col := Color("#d8583a") if qua else Color("#4a4468")
			if (i + 1) % 5 == 0:
				c.draw_colored_polygon(PackedVector2Array([Vector2(62 - w / 2 - 9, y + 4), Vector2(62 - w / 2, y - 1), Vector2(62 + w / 2, y - 1), Vector2(62 + w / 2 + 9, y + 4)]), Color("#ffd23f") if qua else Color("#7a7298"))
			else:
				c.draw_rect(Rect2(62 - w / 2, y - 1, w, 5), col)
				for q in 3:
					c.draw_rect(Rect2(62 - w / 4 + q * w / 4 - 2, y, 4, 3), Color("#ffe07a") if qua else Color("#2c2848"))
			if i + 1 == t:
				c.draw_rect(Rect2(62 - w / 2 - 3, y - 2, w + 6, 7), Color.WHITE, false, 1.0)
				c.draw_colored_polygon(PackedVector2Array([Vector2(118, y + 1), Vector2(128, y - 4), Vector2(128, y + 6)]), VANG)
		c.draw_colored_polygon(PackedVector2Array([Vector2(44, 18), Vector2(62, 4), Vector2(80, 18)]), Color("#ffd23f") if m.thap_cao() >= m.TANG else Color("#7a7298"))
		for q in 6:
			c.draw_circle(Vector2(6 + q * 23, 206), 12, Color("#f0d8e0"))
		var dot: Array = m.thap_dot(t)
		var boss := t % 5 == 0
		c.draw_rect(Rect2(134, 4, 308, 170), Color(0.06, 0.04, 0.12, 0.78))
		c.draw_rect(Rect2(134, 4, 308, 170), Color("#e0a83a"), false, 1.0)
		chu(c, "Tầng %d" % t + (" · Boss giữ cửa" if boss else " · %d đợt" % dot.size()), Vector2(142, 8), 200, 13, DO_ if boss else VANG, 0)
		var can: int = m.SUC_THAP[(t - 1) / 5] + (15 if boss else 3 * ((t - 1) % 5))
		var suc: int = g.pl.suc()
		chu(c, "Nên có %d · mình %d" % [can, suc], Vector2(300, 10), 136, 9, LUC if suc >= can else DO_, 2, 3)
		var ds: Array = []
		for w in dot:
			for q in w:
				if not ds.has(q):
					ds.append(q)
		for i in ds.size():
			var X := 288.0 + (i - (ds.size() - 1) / 2.0) * 58.0
			var s: Dictionary = g.art.spr[ds[i]]
			var kk: float = minf(1.0, minf(64.0 / s["h"], (120.0 if boss else 56.0) / s["w"]))
			hinh(c, ds[i], Vector2(X, 94), int(g.clock * 3.0) % 2, false, kk)
			chu(c, g.arena.FOES[ds[i]]["name"], Vector2(X - (70 if boss else 30), 97), 140 if boss else 60, 9 if boss else 7, TRANG, 1, 3)
		var moi: bool = t > m.thap_cao()
		chu(c, ("Quà lên tầng: " + m.thap_qua(t)) if moi else "Đã qua. Đánh lại vẫn rơi đồ" + (", đỉnh tháp có thể ra đồ Thần Thoại" if t == m.TANG else ""), Vector2(138, 113), 300, 9 if m.thap_qua(t).length() < 46 or not moi else 8, VANG if moi else TRANG)
		var j := 0
		for x in m.THU_THAP:
			var X := 188.0 + j * 100.0
			var co: bool = g.cuoi.co(m.THU_THAP[x])
			giua(c, "c_" + m.THU_THAP[x], Vector2(X, 142), 0.5, Color.WHITE if co else Color(0.25, 0.2, 0.35))
			chu(c, "Tầng %d%s" % [x, ": đã có" if co else ""], Vector2(X - 48, 160), 96, 8, LUC if co else TRANG, 1, 3)
			j += 1

# ==================== dua thu ====================
# [ten, toc doi thu, xu lan dau, xu cac lan sau]
const DUONG := [["Vòng Ao Sen", 134.0, 80, 20], ["Đường Đê", 146.0, 160, 30], ["Dốc Mây", 158.0, 260, 40], ["Cầu Vồng", 171.0, 400, 50], ["Cổng Nhà Trời", 184.0, 600, 60]]
const DAI_DUA := 4200.0

func dua_toc(id: String) -> float:           # toc chay thang, chua tinh phi va vap
	return 100.0 + game.cuoi.toc(id)

func dua_thang(k: int) -> String:
	viec("dua")
	var c := so()
	var s := ""
	if k >= int(c["dua"]):
		c["dua"] = k + 1
		game.kho.them_xu(DUONG[k][2])
		s = "Lần đầu thắng %s: +%d xu" % [DUONG[k][0], DUONG[k][2]]
		if k == DUONG.size() - 1:
			them_vl("loi", 1)
			s += ", 1 Lõi Thần"
	else:
		var x := tu_quy(DUONG[k][3])
		s = "Về nhất! +%d xu" % x if x > 0 else "Về nhất! Quỹ hôm nay hết xu, coi như được tiếng."
	game._save()
	return s

class DuaThu extends Tro:
	var buoc_ := "chon"          # chon, dem, chay, xong
	var k := 0
	var thu := ""
	var lan := 1
	var y := 0.0
	var x := 0.0
	var phi := 0.0               # con dang phi
	var vap := 0.0
	var mat := 1                 # so lan phi con lai
	var t := 0.0
	var vat: Array = []          # [x, lan, "rao" hay "mat"]
	var ban: Array = []          # doi thu: [ma, x, toc, pha]
	var hang := 0
	const LAN := [92.0, 126.0, 160.0]
	const TOI := 92.0            # cho dung cua minh tren man
	func vao() -> void:
		thu = m.thu_dua if g.cuoi.co(m.thu_dua) else g.cuoi.dang()
		if thu == "" and not g.st["thu"].is_empty():
			thu = g.st["thu"][0]
		k = mini(int(m.so()["dua"]), m.DUONG.size() - 1)
		y = LAN[1]
	func dung() -> void:
		san.don()
		phu.text = con_quy()
		if buoc_ in ["chon", "xong"]:
			for i in m.DUONG.size():
				var j: int = i
				var o := nut(m.DUONG[i][0], Rect2(8 + i * 87, 40, 84, 24), func() -> void:
					k = j
					dung(), "luc" if i == k else "go", i > int(m.so()["dua"]))
				o.add_theme_font_size_override("font_size", 9)
				o.size.x = 84
			nut("Đua lại" if buoc_ == "xong" else "Vào vạch!", Rect2(154, 178, 140, 26), bat, "luc", thu == "")
		else:
			nut("Lên", Rect2(8, 180, 62, 26), func() -> void: doi(-1))
			nut("Xuống", Rect2(76, 180, 62, 26), func() -> void: doi(1))
			nut("Phi! (%d)" % mat, Rect2(346, 180, 94, 26), phong, "luc", mat < 1)
	func bat() -> void:
		var r := RandomNumberGenerator.new()
		r.randomize()
		bat_dau(r)
	func bat_dau(r: RandomNumberGenerator) -> void:
		x = 0.0
		lan = 1
		phi = 0.0
		vap = 0.0
		mat = 1
		t = 3.0
		vat = []
		var cu := -1
		var p := 420.0
		while p < m.DAI_DUA - 200.0:         # luon chua it nhat mot lan trong
			var trong := r.randi() % 3
			var hai := r.randf() < 0.25 + 0.1 * k
			for l in 3:
				if l != trong and (hai or l == (trong + 1) % 3):
					vat.append([p, l, "rao"])
			if r.randf() < 0.42 and trong != cu:
				vat.append([p + 70.0, trong, "mat"])
			cu = trong
			p += r.randf_range(190.0, 260.0)
		var ds: Array = g.cuoi.DS.keys().filter(func(a: String) -> bool: return a != thu)
		ban = []
		for i in 3:
			ban.append([ds.pop_at(r.randi() % ds.size()), 0.0, m.DUONG[k][1] * [0.94, 0.97, 1.0][i] * r.randf_range(0.985, 1.015), r.randf() * TAU])
		buoc_ = "dem"
		loi = ""
		dung()
	func doi(d: int) -> void:
		if buoc_ == "chay":
			lan = clampi(lan + d, 0, 2)
	func phong() -> void:
		if buoc_ == "chay" and mat > 0 and phi <= 0.0 and vap <= 0.0:
			mat -= 1
			phi = 1.5
			g.sfx("ne")
			dung()
	func cham(p: Vector2, nhan: bool) -> void:
		if nhan and p.y > 60.0 and p.y < 176.0:
			doi(-1 if p.y < y else 1)
	func buoc(dt: float) -> void:
		loi_t = maxf(0.0, loi_t - dt)
		if buoc_ == "dem":
			var cu := ceili(t)
			t -= dt
			if ceili(t) != cu:
				g.sfx("nhat" if t > 0.0 else "goi")
			if t <= 0.0:
				buoc_ = "chay"
			return
		if buoc_ != "chay":
			return
		t += dt
		y = move_toward(y, LAN[lan], dt * 190.0)
		phi = maxf(0.0, phi - dt)
		vap = maxf(0.0, vap - dt)
		var v: float = m.dua_toc(thu) * (0.35 if vap > 0.0 else (1.65 if phi > 0.0 else 1.0))
		x += v * dt
		for q in vat.duplicate():
			if absf(q[0] - x) < 15.0 and absf(LAN[q[1]] - y) < 15.0:
				vat.erase(q)
				if q[2] == "mat":
					mat = mini(3, mat + 1)
					g.sfx("nhat_vl")
					dung()
				elif phi <= 0.0:             # dang phi thi hat tung rao
					vap = 0.9
					g.sfx("trung")
		for b in ban:
			b[1] += b[2] * (1.0 + 0.09 * sin(t * 0.9 + b[3])) * dt
		if x >= m.DAI_DUA:
			hang = 1 + ban.filter(func(b: Array) -> bool: return b[1] >= m.DAI_DUA).size()
			buoc_ = "xong"
			if hang == 1:
				g.nang.drops.clear()
				noi(m.dua_thang(k), VANG, 99.0)
				g.sfx("goi")
			else:
				noi("Về thứ %d. %s" % [hang, "Suýt nữa!" if hang == 2 else "Cho nó ăn thêm, hay né rào khéo hơn?"], TRANG, 99.0)
			dung()
	func con(c: Control, id: String, p: Vector2, chay: bool, kk := 0.62) -> void:
		var s: Dictionary = g.art.spr["c_" + id]
		c.draw_set_transform(p, 0.0, Vector2(1.0, 0.35))
		c.draw_circle(Vector2.ZERO, s["w"] * kk * 0.36, Color(0, 0, 0, 0.28))
		c.draw_set_transform(Vector2.ZERO)
		hinh(c, "c_" + id, p + Vector2(0, 2 - (absf(sin(t * 11.0 + p.y)) * 3.0 if chay else 0.0)), int((g.clock * 9.0 if chay else g.clock * 2.0) + p.y), false, kk)
	func ve(c: Control) -> void:
		var lech := x if buoc_ in ["chay", "xong", "dem"] else 0.0
		c.draw_rect(Rect2(0, 0, 448, 76), Color("#8ed0f0"))
		for i in 7:                          # may xa, may gan
			var a := fposmod(i * 90.0 - lech * 0.15, 560.0) - 60.0
			c.draw_circle(Vector2(a, 44 + i % 3 * 7), 17, Color(1, 1, 1, 0.75))
			c.draw_circle(Vector2(a + 17, 49 + i % 3 * 7), 13, Color(1, 1, 1, 0.75))
			c.draw_circle(Vector2(a - 16, 51 + i % 3 * 7), 11, Color(1, 1, 1, 0.75))
		c.draw_rect(Rect2(0, 70, 448, 108), Color("#c99a5c"))
		for i in 3:
			c.draw_rect(Rect2(0, 73 + i * 34, 448, 33), Color("#d8ad70") if i % 2 == 0 else Color("#d0a264"))
		for i in 16:                         # vet co chay lui
			var a := fposmod(i * 31.0 - lech, 480.0) - 16.0
			c.draw_rect(Rect2(a, 82 + (i * 37) % 90, 7, 1), Color("#b58548"))
			c.draw_rect(Rect2(a, 70, 14, 4), Color("#6db85a"))
			c.draw_rect(Rect2(a + 9, 175, 16, 4), Color("#6db85a"))
		c.draw_rect(Rect2(0, 178, 448, 32), Color("#4f8f46"))
		var dich: float = m.DAI_DUA - lech + TOI
		if buoc_ != "chon" and dich < 470.0:
			for i in 26:
				c.draw_rect(Rect2(dich + (i % 2) * 5, 74 + i * 4, 5, 4), Color.WHITE)
				c.draw_rect(Rect2(dich + 5 - (i % 2) * 5, 74 + i * 4, 5, 4), DEN)
		if buoc_ in ["chay", "dem", "xong"]:
			for l in 3:
				for q in vat:
					var a: float = q[0] - lech + TOI
					if q[1] == l and a > -30.0 and a < 480.0:
						if q[2] == "rao":
							hinh(c, "rao", Vector2(a, LAN[l] + 8.0))
						else:
							giua(c, "vl_mat", Vector2(a, LAN[l] - 6.0 + sin(g.clock * 5.0 + q[0]) * 2.0), 0.9)
				var b: Array = ban[l]
				var bx: float = b[1] - lech + TOI
				if bx > -60.0 and bx < 510.0:
					con(c, b[0], Vector2(bx, LAN[l] + 5.0), buoc_ == "chay", 0.5)
				if absf(y - LAN[l]) < 17.0:
					if phi > 0.0:
						for i in 5:
							c.draw_line(Vector2(TOI - 26 - i * 5, y - 18 + i * 6), Vector2(TOI - 58 - fmod(g.clock * 90.0 + i * 13, 26.0), y - 18 + i * 6), Color(1, 1, 1, 0.75), 1.5)
					con(c, thu, Vector2(TOI, y + 8.0), buoc_ == "chay" and vap <= 0.0, 0.66)
					if vap > 0.0:
						chu(c, "Oái!", Vector2(TOI - 30, y - 42), 60, 11, DO_)
			c.draw_rect(Rect2(12, 8, 424, 6), Color(0, 0, 0, 0.45))      # ban do nho
			for b in ban:
				c.draw_circle(Vector2(12 + 424.0 * minf(1.0, b[1] / m.DAI_DUA), 11), 3.0, Color("#ff8a5a"))
			c.draw_circle(Vector2(12 + 424.0 * minf(1.0, x / m.DAI_DUA), 11), 4.0, Color("#ffe14d"))
			if buoc_ == "chay":
				chu(c, "Đang thứ %d" % (1 + ban.filter(func(b: Array) -> bool: return b[1] > x).size()), Vector2(0, 17), 448, 11, VANG)
			if buoc_ == "dem":
				chu(c, str(ceili(t)), Vector2(0, 90), 448, 40, VANG)
		else:
			if thu == "":
				chu(c, "Chưa có thú cưỡi. Mua một con ở Chuồng Thú Trời đã.", Vector2(0, 110), 448, 11, TRANG)
			else:
				con(c, thu, Vector2(224, 150), false, 1.0)
				chu(c, "%s, cấp %d" % [g.cuoi.DS[thu]["ten"], g.cuoi.cap(thu)], Vector2(0, 74), 448, 11, VANG)
		if buoc_ in ["chon", "xong"]:
			var d: Array = m.DUONG[k]
			chu(c, "%s: đối thủ %d, thú mình %d. %s" % [d[0], d[1], m.dua_toc(thu) if thu != "" else 0, "Thắng lần đầu +%d xu." % d[2] if k >= int(m.so()["dua"]) else "Đã thắng đường này."], Vector2(0, 18), 448, 10, TRANG)
		if buoc_ == "xong":
			ve_loi(c, 110)
