extends RefCounted
# Bang cac quan trong pho Bao Hoang Thien: mot khung chung (bien hieu, cau chao, danh sach ben trai, to giay ben phai). b = bht.gd.
# Moi quan la mot ham _q_<id>; bam gi thi doi bien roi goi dung() ve lai ca bang.
var game
var b

const TUI := preload("res://tui.gd")
const TRAI := Rect2(13, 76, 287, 183)
const GIAY := Rect2(304, 53, 163, 206)
const DAM := Color("#3a241a")
const NHAT := Color("#7a5c3e")
const LUC := Color("#1f7a2c")
const DO_ := Color("#b0281e")
const TIM := Color("#6a2fa8")
const NHIP := ["Thêm củi!", "Quạt lửa!", "Nhấc niêu!"]

var quan := ""
var the := ""                # the dang mo trong quan
var chon := {}               # {loai, id} dang xem
var sl := 1
var tu := ""                 # chuyen cap: mon nguon; doi he: he dang chon doi
var sang := ""
var giu := false              # lan dap nay co dung bua khong
var may := false
var tay := 0                  # tay bua: 0 vua, 1 nhe, 2 manh
var muon_giu := true         # nguoi choi co bat o bua khong; tu +4 co bua la dung
var muon_may := true
var hoi := {}                # {chu, nut, lam}: dang hoi lai
var cau := 0
var cuon := {}
var man: Man
var ds: Ds
var tren: Tren               # lop ve de len tren: tia lua, chu bay
var bep: Bep

# ---------- mo, dong ----------
func mo(id: String) -> void:
	if game.overlay != null:
		game._close_overlay()
		return
	if game.dlg.visible or game.room == "" or game.arena.fighting:
		return
	game.hud.release_all()
	quan = id
	the = {"loren": "dap", "tiemda": "mua", "nhabuon": "ban", "daubep": "nau", "thaythuoc": "mach"}.get(id, "")
	_quen()
	cuon.clear()
	muon_giu = true
	muon_may = true
	cau = game.kho.r.randi()
	man = Man.new()
	man.g = self
	man.size = Vector2(480, 270)
	man.mouse_filter = Control.MOUSE_FILTER_STOP
	game.overlay = man
	game.ui.add_child(man)
	game.gdn.mo_bang(man)
	dung()

func _quen() -> void:
	chon = {}
	sl = 1
	tu = ""
	sang = ""
	hoi = {}

func dung() -> void:
	if man == null or not is_instance_valid(man) or game.overlay != man:
		return
	for c in man.get_children():
		man.remove_child(c)
		c.queue_free()
	bep = null
	man.gia = []
	man.thanh = []
	man.hai = []
	man.thu = ""
	man.keo = null
	man.giay = true
	man.hinh = true
	man.r_giay = GIAY
	nut("Đóng", Rect2(413, 9, 54, 20), "do", func() -> void: game._close_overlay(), true, 10)
	if quan == "ds":
		chu("Phố Chợ Mây", Vector2(15, 9), 0, 13, Color("#ffd86a"))
	else:
		chu(b.NOI[quan][0], Vector2(15, 9), 0, 13, Color("#ffd86a"))
		nut("Quán khác", Rect2(352, 9, 58, 20), "go", func() -> void:
			quan = "ds"
			_quen()
			dung(), true, 9)
	ds = Ds.new()
	ds.g = self
	ds.position = TRAI.position
	ds.size = TRAI.size
	man.add_child(ds)
	call("_q_" + quan)
	ds.y = clampf(cuon.get(_ma(), 0.0), 0.0, ds.het())
	tren = Tren.new()
	tren.g = self
	tren.size = Vector2(480, 270)
	tren.mouse_filter = Control.MOUSE_FILTER_IGNORE
	man.add_child(tren)

func _ma() -> String:
	return quan + "/" + the

# ---------- do nghe ----------
func nut(t: String, r: Rect2, loai: String, cb: Callable, duoc := true, co := 9) -> Button:
	return game.tui.nut(man, t, r, loai, cb, duoc, co)

func chu(t: String, p: Vector2, rong: float, co: int, col: Color, giua := false) -> Label:
	return game.tui.nhan(man, t, p, rong, co, col, giua)

func _the(ds_the: Array) -> void:              # hang the con
	for i in ds_the.size():
		var k: String = ds_the[i][0]
		nut(ds_the[i][1], Rect2(13 + i * 74, 53, 72, 20), "tabon" if the == k else "tab", func() -> void:
			the = k
			_quen()
			dung())

func _doi_cho(r: Rect2) -> void:
	ds.position = r.position
	ds.size = r.size

func _dat(muc: Array, cot := 2, cao := 38.0) -> void:      # [{x, hinh, ten, phu, phai, mo, col}]
	ds.muc = muc
	ds.cot = cot
	ds.cao = cao
	if chon.is_empty() and not muc.is_empty() and muc[0].has("x"):
		chon = muc[0]["x"].duplicate()

func bam(i: int) -> void:                      # bam mot the ben trai
	var m: Dictionary = ds.muc[i]
	game.sfx("nhat_vl")
	hoi = {}
	if m.has("lam"):
		m["lam"].call()
		return
	sl = 1
	chon = m["x"].duplicate()
	dung()

func _mau(x: Dictionary) -> Color:
	return game.DO.MAU[game.DO.all[x["id"]]["cap"]] if x["loai"] == "do" else Color("#f0dcb0")

func _dau(ten: String, phu: String, col: Color) -> void:      # dau to giay, canh hinh mon
	chu(ten, Vector2(352, 59), 110, 10, col).add_theme_constant_override("line_spacing", -3)
	chu(phu, Vector2(352, 85), 0, 8, NHAT)

func _doan_cuon(y0: float, y1: float) -> VBoxContainer:       # phan chu dai tren giay, keo duoc
	var c := TUI.Keo.new()
	c.position = Vector2(312, y0)
	c.size = Vector2(148, y1 - y0)
	c.custom_minimum_size = c.size
	c.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	c.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.custom_minimum_size.x = 146
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(v)
	man.add_child(c)
	man.keo = c
	return v

func _doan(v: Control, t: String, col := DAM, co := 8) -> void:
	game.tui.nhan(v, t, Vector2.ZERO, 146, co, col)

func _gia(y: float, icon: String, ten: String, can: int, co: int) -> void:      # dong "co / can"
	man.gia.append([y, icon, ten, "%s/%s" % [b.cham(co), b.cham(can)], LUC if co >= can else DO_])

func _so_luong(y: float, het: int) -> void:    # nut bot them so luong
	sl = clampi(sl, 1, maxi(1, het))
	for q in [["-10", 312, -10], ["-1", 340, -1], ["+1", 406, 1], ["+10", 434, 10]]:
		var d: int = q[2]
		nut(q[0], Rect2(q[1], y, 26, 19), "go", func() -> void:
			sl = clampi((0 if sl == 1 and d == 10 else sl) + d, 1, maxi(1, het))
			dung(), het > 1)
	chu(str(sl), Vector2(368, y + 2), 36, 12, DAM, true)

func _hoi_lai(t: String, nut_: String, lam: Callable) -> void:
	hoi = {"chu": t, "nut": nut_, "lam": lam}
	dung()

func _ve_hoi() -> bool:                        # dang hoi lai: to giay chi con cau hoi va hai nut
	if hoi.is_empty():
		return false
	man.hinh = false
	chu("Khoan đã!", Vector2(312, 64), 148, 14, DO_, true)
	chu(hoi["chu"], Vector2(312, 88), 148, 10, DAM, true)
	nut(hoi["nut"], Rect2(312, 206, 148, 22), "do", func() -> void:
		var lam: Callable = hoi["lam"]
		hoi = {}
		lam.call(), true, 10)
	nut("Thôi, để đấy", Rect2(312, 231, 148, 22), "go", func() -> void:
		hoi = {}
		dung(), true, 10)
	return true

func _xong(t: String, col: Color, tieng := "nhat") -> void:      # lam xong mot viec: keu, chu bay, ve lai
	game.sfx(tieng)
	man.bay = {"chu": t, "col": col, "t": 1.4}
	dung()

func _trong(t: String) -> void:                # khong co gi de chon
	man.hinh = false
	chu(t, Vector2(312, 120), 148, 10, NHAT, true)

# ---------- bang chi duong ----------
func _q_ds() -> void:
	if the == "":
		the = "duong"
	_the([["duong", "Chỉ đường"], ["hoi", "Hội hôm nay"]])
	man.giay = false
	if the == "hoi":
		_hoi_lang()
		return
	_doi_cho(Rect2(13, 76, 454, 182))
	var muc: Array = []
	for k in b.NOI:
		if not b.ban["spots"].has("bht_" + k):
			continue
		var id: String = k
		muc.append({"hinh": _hinh_noi(id), "ten": b.NOI[k][0], "phu": b.NOI[k][2], "lam": func() -> void:
			game._close_overlay()
			if id == "ve":
				b.ve()
			else:
				b.chay_toi(id)})
	_dat(muc, 3, 38.0)

func _hoi_lang() -> void:                    # ba viec moi ngay, tra bang phieu, phieu doi qua
	var c = game.bht_choi
	_doi_cho(Rect2(13, 76, 454, 84))
	ds.muc = c.hoi().map(func(x: Array) -> Dictionary: return {"hinh": c.HOI[x[0]][2], "ten": "%s   %s" % [c.HOI[x[0]][0], "✔ xong" if int(x[1]) >= c.HOI[x[0]][1] else "%d/%d" % [int(x[1]), c.HOI[x[0]][1]]], "tinh": true, "mo": int(x[1]) >= c.HOI[x[0]][1]})
	ds.cot = 1
	ds.cao = 27.0
	chu("Xong một việc được 1 phiếu, đủ ba việc thêm 2. Sang ngày mới có việc mới.", Vector2(13, 164), 454, 9, Color("#d8bc90"), true)
	chu("Đang có %d phiếu hội" % int(c.so()["phieu"]), Vector2(13, 178), 454, 12, Color("#ffe14d"), true)
	for i in c.DOI_PHIEU.size():
		var q: Array = c.DOI_PHIEU[i]
		nut("%s x%d\n%d phiếu" % [game.nang.VL[q[0]], q[1], q[2]], Rect2(13 + (i % 3) * 153, 197 + (i / 3) * 31, 148, 28), "go", func() -> void:
			if c.doi_phieu(q):
				_xong("+%d %s" % [q[1], game.nang.VL[q[0]]], Color("#ffe14d"), "goi"), int(c.so()["phieu"]) >= q[2], 8)

func _hinh_noi(id: String) -> String:
	var h: String = id if b.NOI[id][1] != "" else {"ve": "i_ve", "thap": "bh_thap", "vongquay": "bh_quay", "aocau": "vl_ca", "choide": "bh_de", "dapnieu": "bh_nieu", "oanquan": "bh_oan"}[id]
	return h if game.art.spr.has(h) else "gd_sao"

# ---------- lo ren ----------
func _q_loren() -> void:
	_the([["dap", "Đập đồ"], ["chuyen", "Chuyển cấp"], ["he", "Đổi hệ"]])
	call("_ren_" + the)

func _ds_do(loc: Callable) -> Array:           # do trong gui (khong tinh do an), dang deo len truoc
	var ids: Array = game.st["items"].keys().filter(func(k: String) -> bool: return game.DO.all[k]["o"] != "an" and loc.call(k))
	ids.sort_custom(func(x: String, y: String) -> bool:
		if b.deo(x) != b.deo(y):
			return b.deo(x)
		var cx: int = game.DO.all[x]["cap"]
		var cy: int = game.DO.all[y]["cap"]
		if cx != cy:
			return cx > cy
		return game.kho.cap_dap(x) > game.kho.cap_dap(y) if game.kho.cap_dap(x) != game.kho.cap_dap(y) else x < y)
	return ids

func _the_do(id: String, phai := "", mo := false) -> Dictionary:
	var d: Dictionary = game.DO.all[id]
	return {"x": {"loai": "do", "id": id}, "ten": game.kho.ten(id), "col": game.DO.MAU[d["cap"]], "phu": ("Đang đeo · " if b.deo(id) else "") + game.DO.TEN_O[d["o"]], "phai": phai, "mo": mo}

func _ren_dap() -> void:
	var kho = game.kho
	_dat(_ds_do(func(_k: String) -> bool: return true).map(func(k: String) -> Dictionary: return _the_do(k, "+%d" % kho.cap_dap(k))))
	if _ve_hoi():
		return
	var id: String = chon["id"]
	var d: Dictionary = game.DO.all[id]
	var n: int = kho.cap_dap(id)
	_dau(d["ten"], "%s · %s" % [game.DO.CAP[d["cap"]], game.DO.TEN_O[d["o"]]], TUI.MUC[d["cap"]])
	if n >= kho.DAP_MAX:
		chu("+%d" % n, Vector2(312, 118), 148, 26, Color("#c0501a"), true)
		chu("Đã tới cấp cao nhất. Lửa lò này hết cỡ rồi.", Vector2(312, 158), 148, 9, NHAT, true)
		return
	var g: Array = kho.gia_dap(id)
	var chac: bool = kho.CO_DAP[n] >= 100
	if chac:
		tay = 0
	g = kho.gia_dap(id, tay)
	var bua: int = kho.can_giu(id, tay)
	giu = muon_giu and bua > 0 and b.co("vl", "giu") >= bua
	may = muon_may and b.co("vl", "may") > 0 and not chac
	var co: int = kho.co_dap(id, may, tay)
	chu("+%d  →  +%d" % [n, n + 1], Vector2(312, 99), 148, 13, Color("#c0501a"), true)
	man.thanh = [co, 118.0]
	var v := _doan_cuon(131, 145)
	var a: Dictionary = kho.so(id)
	var nn: Dictionary = game.st["dap"].duplicate()
	game.st["dap"][id] = n + 1
	var c: Dictionary = kho.so(id)
	game.st["dap"] = nn
	for k in a:
		var h := TUI.Hang.new()
		h.dat(game.tui, TUI.SO[k][0], "%d%s" % [int(a[k]), TUI.SO[k][1]], int(c[k]) - int(a[k]), false)
		v.add_child(h)
	nut(kho.TAY[tay][0], Rect2(311, 146, 74, 18), "tabon" if tay > 0 else "go", func() -> void:
		tay = (tay + 1) % 3
		dung(), not chac and not kho.nut(id), 8)
	var moc: int = kho.san_cap(id)
	if kho.nut(id):
		nut("Vá Nứt", Rect2(387, 146, 74, 18), "do", func() -> void: _hoi_vat(id, true), true, 8)
	else:
		nut("Đã khắc +%d" % moc if moc > 0 and not (kho.MOC_KHAC.has(n) and moc < n) else "Khắc Ấn", Rect2(387, 146, 74, 18), "go", func() -> void: _hoi_vat(id, false), kho.MOC_KHAC.has(n) and moc < n, 8)
	_gia(166, "vl_xu", "Xu Trời", g[0], kho.xu())
	_gia(180, "vl_mai", "Đá Mài", g[1], b.co("vl", "mai"))
	_nut_bua("giu", "Giữ Cấp", 311, giu, bua == 0, func() -> void: muon_giu = not giu)
	_nut_bua("may", "May Mắn", 387, may, chac, func() -> void: muon_may = not may)
	chu(loi_dap(n, id), Vector2(312, 215), 148, 8, LUC if not kho.nut(id) and (chac or giu or tay == 1 or n < kho.VE_GIU) else DO_, true)
	var du: bool = not kho.nut(id) and kho.xu() >= g[0] and b.co("vl", "mai") >= g[1]
	var toi := moc_toi(n)
	nut("Đập!", Rect2(312, 229, 66, 24), "do", func() -> void: _dap(id), du, 12)
	nut("Tới +%d" % toi, Rect2(381, 229, 80, 24), "do", func() -> void: _hoi_toi(id, toi), du and toi > n + 1, 11)

# Khac An va Va Nut: noi ro mat gi roi moi lam
func _hoi_vat(id: String, va: bool) -> void:
	var kho = game.kho
	var can: Array = kho.VA_NUT if va else kho.MOC_KHAC[kho.cap_dap(id)]
	var ke := ", ".join(can.map(func(x: Array) -> String: return "%d %s (có %d)" % [x[1], b.ten("vl", x[0]), b.co("vl", x[0])]))
	var s: String = "Món này bị nứt: phần cộng thêm nhờ đập còn một nửa, chưa đập tiếp được.\n\nVá lại cần %s." % ke if va else "Khắc Ấn ở +%d: từ nay đập hỏng không bao giờ tụt dưới mốc này.\n\nCần %s." % [kho.cap_dap(id), ke]
	_hoi_lai(s, "Vá Nứt" if va else "Khắc Ấn", func() -> void:
		if kho.va_nut(id) if va else kho.khac_an(id):
			_xong("Lành rồi!" if va else "Đã khắc +%d" % kho.cap_dap(id), Color("#ffe14d"), "goi")
		else:
			_xong("Chưa đủ vật liệu", Color("#ff7a5a"), "do"))

# o bua: dang co thi bat tat, het thi bam la mua mot la
func _nut_bua(k: String, ten: String, x: float, bat: bool, chac: bool, doi: Callable) -> void:
	var co: int = b.co("vl", k)
	if co >= (maxi(1, game.kho.can_giu(chon["id"], tay)) if k == "giu" else 1) or chac:
		nut("%s %s (%d)" % ["☑" if bat else "☐", ten, co], Rect2(x, 195, 74, 18), "tabon" if bat else "go", func() -> void:
			doi.call()
			dung(), not chac, 8)
		return
	var gia: int = b.gia_mua("vl", k)
	nut("Mua %s %d" % [ten, gia], Rect2(x, 195, 74, 18), "go", func() -> void:
		if b.mua("vl", k, 1):
			if k == "giu":
				muon_giu = true
			else:
				muon_may = true
			_xong("+1 Bùa " + ten, Color("#ffe14d")), game.kho.xu() >= gia, 7)

# ---------- dap lien tay toi mot moc ----------
func moc_toi(n: int) -> int:
	return 4 if n < 4 else (7 if n < 7 else game.kho.DAP_MAX)

func _hoi_toi(id: String, toi: int) -> void:
	if toi <= 4:                       # toi +4 hong cung khong tut, khoi hoi
		_dap_toi(id, toi)
		return
	var s: String = "Đập liên tục tới khi lên +%d.\n\n" % toi
	s += "Tự dừng khi hết xu, hết Đá Mài hoặc hết Bùa Giữ Cấp." if giu else "Nhẹ tay: hỏng không tụt, nhưng lâu lên." if tay == 1 else "Không có Bùa Giữ Cấp: hỏng là tụt, từ +7 còn có thể nứt món. Nứt thì tự dừng."
	if may:
		s += "\nCó Bùa May Mắn thì dùng kèm."
	_hoi_lai(s + "\n\nĐang có %s xu." % b.cham(game.kho.xu()), "Đập tới +%d" % toi, func() -> void: _dap_toi(id, toi))

# tra ve {lan, xu, len, vi}: vi la ly do dung som, "" la da toi noi
func dap_toi(id: String, toi: int, dung_giu: bool, dung_may: bool, t := 0) -> Dictionary:
	var kho = game.kho
	var xu0: int = kho.xu()
	var kq := {"lan": 0, "tu": kho.cap_dap(id), "vi": ""}
	while kho.cap_dap(id) < toi:
		var chac: bool = kho.CO_DAP[kho.cap_dap(id)] >= 100
		var g: Array = kho.gia_dap(id, t)
		if kho.nut(id):
			kq["vi"] = "món bị nứt"
		elif kho.xu() < g[0]:
			kq["vi"] = "hết xu"
		elif b.co("vl", "mai") < g[1]:
			kq["vi"] = "hết Đá Mài"
		elif dung_giu and b.co("vl", "giu") < kho.can_giu(id, t):
			kq["vi"] = "hết Bùa Giữ Cấp"
		elif kho.dap(id, dung_giu, dung_may and not chac and b.co("vl", "may") > 0, -1.0, t) == "":
			kq["vi"] = "không đập được"
		if kq["vi"] != "":
			break
		kq["lan"] += 1
	kq["xu"] = xu0 - kho.xu()
	kq["len"] = kho.cap_dap(id)
	return kq

func _dap_toi(id: String, toi: int) -> void:
	var kq := dap_toi(id, toi, giu or muon_giu and tay == 0, may, tay)
	man.bua = 0.9
	man.kq = "len" if kq["len"] > kq["tu"] else "giu"
	if kq["vi"] == "":
		_xong("Lên +%d sau %d lần!" % [kq["len"], kq["lan"]], Color("#ffe14d"), "goi")
	else:
		_xong("Dừng ở +%d: %s" % [kq["len"], kq["vi"]], Color("#9fe8ff"), "do")
	game.tu.bao("Đập %d lần, tốn %s xu, đang ở +%d." % [kq["lan"], b.cham(kq["xu"]), kq["len"]], 4.0)

const NHAC_TU := 4            # tu cap nay dap khong bua ton gap may lan, nen nhac bat Bua Giu Cap

func loi_dap(n: int, id := "") -> String:                # mot dong ngay tren nut Dap
	if id != "" and game.kho.nut(id):
		return "Món đang nứt, phải vá mới đập được."
	if game.kho.CO_DAP[n] >= 100:
		return "Cấp này chắc chắn lên."
	if giu:
		return "Hỏng vẫn giữ +%d, mất %d lá bùa." % [n, game.kho.BUA_GIU[n]]
	if n < NHAC_TU:
		return "Hỏng không tụt, chỉ tốn đồ."
	if tay == 1:
		return "Nhẹ tay: hỏng không tụt."
	if id != "" and game.kho.san_cap(id) >= n:
		return "Có Ấn +%d: không tụt%s." % [n, ", nhưng dễ nứt" if tay == 2 or n >= game.kho.DE_VO else ""]
	if tay == 2:
		return "Mạnh tay: hỏng là tụt nặng và nứt!"
	if muon_giu and id != "" and game.kho.can_giu(id, tay) > b.co("vl", "giu"):
		return "Cấp này cần %d Bùa Giữ Cấp, mới có %d." % [game.kho.can_giu(id, tay), b.co("vl", "giu")]
	return "Hỏng có thể tụt hai cấp, nứt món!" if n >= game.kho.DE_VO else "Hỏng tụt về +%d. Nên dùng Giữ Cấp!" % (n - 1)

func _dap(id: String) -> void:
	var cu: int = game.kho.cap_dap(id)
	var kq: String = game.kho.dap(id, giu, may, -1.0, tay)
	if kq == "":
		return
	man.bua = 0.9
	man.kq = kq
	match kq:
		"len": _xong("Lên +%d!" % (cu + 1), Color("#ffe14d"), "goi")
		"giu", "truot": _xong("Hỏng, còn +%d" % cu, Color("#9fe8ff"), "do")
		"tut": _xong("Hỏng, tụt về +%d" % game.kho.cap_dap(id), Color("#ff7a5a"), "do")
		"nut": _xong("Nứt rồi! Còn +%d" % game.kho.cap_dap(id), Color("#ff7a5a"), "do")

func _ren_chuyen() -> void:
	var kho = game.kho
	if tu == "" or kho.cap_dap(tu) < 2:
		tu = ""
		_dat(_ds_do(func(k: String) -> bool: return kho.cap_dap(k) >= 2 and not kho.nut(k)).map(func(k: String) -> Dictionary:
			var m := _the_do(k, "+%d" % kho.cap_dap(k))
			m["lam"] = func() -> void:
				tu = k
				sang = ""
				dung()
			return m))
		_trong("Chưa có món nào đập tới +2 để chuyển." if ds.muc.is_empty() else "Chọn món cũ đã đập trước.\n\nCấp đập chuyển sang món cùng loại, hao một cấp.")
		return
	var o: String = game.DO.all[tu]["o"]
	var len: int = kho.cap_dap(tu) - 1
	_dat(_ds_do(func(k: String) -> bool: return k != tu and game.DO.all[k]["o"] == o and kho.cap_dap(k) < len and not kho.nut(k)).map(func(k: String) -> Dictionary:
		var m := _the_do(k, "+%d" % kho.cap_dap(k))
		m["lam"] = func() -> void:
			sang = k
			dung()
		m["sang"] = k == sang
		return m))
	man.hinh = false
	man.hai = [tu, sang]
	chu("Từ món", Vector2(312, 58), 66, 8, NHAT, true)
	chu("Sang món", Vector2(394, 58), 66, 8, NHAT, true)
	chu(kho.ten(tu), Vector2(309, 107), 73, 8, DAM, true)
	chu("Chọn món\nbên trái" if sang == "" else game.DO.all[sang]["ten"], Vector2(390, 107), 73, 8, DAM, true)
	if sang != "":
		chu("+%d  →  +%d" % [kho.cap_dap(sang), len], Vector2(312, 142), 148, 12, Color("#c0501a"), true)
		chu("Món cũ về +0.", Vector2(312, 162), 148, 8, DO_, true)
	elif ds.muc.is_empty():
		chu("Không có món %s nào khác thấp hơn +%d." % [String(game.DO.TEN_O[o]).to_lower(), len], Vector2(312, 142), 148, 8, NHAT, true)
	_gia(180, "vl_xu", "Xu Trời", kho.gia_chuyen(tu, sang), kho.xu())
	nut("Chuyển cấp", Rect2(312, 204, 148, 23), "do", func() -> void:
		var x := sang
		if kho.chuyen(tu, sang):
			_quen()
			man.bua = 0.9
			man.kq = "len"
			_xong("%s +%d" % [game.DO.all[x]["ten"], kho.cap_dap(x)], Color("#ffe14d"), "goi"), sang != "" and kho.xu() >= kho.gia_chuyen(tu, sang), 11)
	nut("Chọn món cũ khác", Rect2(312, 231, 148, 22), "go", func() -> void:
		tu = ""
		sang = ""
		dung())

func _ren_he() -> void:
	var kho = game.kho
	_dat(_ds_do(func(k: String) -> bool: return not game.DO.all[k]["he"].is_empty()).map(func(k: String) -> Dictionary: return _the_do(k)))
	if ds.muc.is_empty():
		_trong("Chưa có món nào mang hệ.\n\nĐồ từ cấp Quý trở lên có khi mang một hoặc hai hệ.")
		return
	var id: String = chon["id"]
	var d: Dictionary = game.DO.all[id]
	var hs: Array = d["he"]
	if not hs.has(tu):
		tu = hs[0]
	if sang in hs:
		sang = ""
	_dau(game.DO.goc[d["gid"]]["ten"], "%s · %s" % [game.DO.CAP[d["cap"]], game.DO.TEN_O[d["o"]]], TUI.MUC[d["cap"]])
	chu("Đổi hệ này", Vector2(312, 100), 0, 8, NHAT)
	for i in hs.size():
		var h: String = hs[i]
		var x := nut(("● " if tu == h else "") + game.DO.HE[h], Rect2(368 + i * 47, 97, 45, 18), "tabon" if tu == h else "go", func() -> void:
			tu = h
			dung())
		if tu != h:
			x.add_theme_color_override("font_color", game.DO.HE_MAU[h])
	chu("thành", Vector2(312, 121), 0, 8, NHAT)
	var i := 0
	for h in game.DO.HE:
		var m: String = h
		var x := nut(game.DO.HE[m], Rect2(311 + i * 30, 134, 28, 19), "tabon" if sang == m else "go", func() -> void:
			sang = m
			dung(), not hs.has(m), 8)
		if sang != m and not hs.has(m):
			x.add_theme_color_override("font_color", game.DO.HE_MAU[m])
		i += 1
	var g: Array = kho.gia_he(id)
	if sang == "":
		chu("Khắc hệ quái thì đánh đau hơn. Đủ năm món cùng hệ thì có hào quang.", Vector2(312, 158), 148, 8, NHAT, true)
	else:
		chu("Khắc quái hệ %s. Đủ năm món: %s." % [game.DO.HE[kho.KHAC[sang]], String(kho.LOI_BO[sang]).get_slice(",", 0).to_lower()], Vector2(312, 158), 148, 8, DAM, true)
		_gia(203, "da_" + sang + "3", "%s Trời" % game.nang.DA[sang]["ten"], g[1], b.co("da", sang + "3"))
	_gia(188, "vl_xu", "Xu Trời", g[0], kho.xu())
	nut("Nung lại, đổi hệ", Rect2(312, 229, 148, 24), "do", func() -> void:
		var to: String = kho.doi_he(id, tu, sang)
		if to != "":
			_quen()
			chon = {"loai": "do", "id": to}
			man.bua = 0.9
			man.kq = "len"
			_xong("Thành %s" % game.DO.all[to]["ten"].get_slice(" · ", 1), Color("#ffe14d"), "goi"), sang != "" and kho.xu() >= g[0] and b.co("da", sang + "3") >= g[1], 10)

# ---------- quay hang chung: ben trai la hang, ben phai chon so luong ----------
func _quay(hang: Array, loi: Callable) -> void:      # hang = [[loai, id]]
	_dat(hang.map(func(x: Array) -> Dictionary: return {"x": {"loai": x[0], "id": x[1]}, "ten": b.ten(x[0], x[1]), "phu": "Đang có %d" % b.co(x[0], x[1]), "xu": b.gia_mua(x[0], x[1]), "mo": game.kho.xu() < b.gia_mua(x[0], x[1])}))
	var l: String = chon["loai"]
	var id: String = chon["id"]
	var g: int = b.gia_mua(l, id)
	_dau(b.ten(l, id), "Đang có %d" % b.co(l, id), DAM)
	var v := _doan_cuon(102, 176)
	loi.call(v, l, id)
	var het: int = clampi(game.kho.xu() / g, 1, 99)
	_so_luong(180, het)
	_gia(207, "vl_xu", "Xu Trời", g * sl, game.kho.xu())
	nut("Mua %d" % sl, Rect2(312, 229, 148, 24), "do", func() -> void:
		var n := sl
		if b.mua(l, id, n):
			_xong("+%d %s" % [n, b.ten(l, id)], Color("#ffe9a8")), game.kho.xu() >= g * sl, 12)

func _q_tiemda() -> void:
	_the([["mua", "Mua"], ["ghep", "Ghép đá"], ["ban", "Bán đá"]])
	if the == "mua":
		var h: Array = [["vl", "mai"], ["vl", "dava"], ["vl", "keo"]]
		for c in ["1", "2", "3"]:
			for m in game.nang.DA:
				h.append(["da", m + c])
		_quay(h, func(v: Control, l: String, id: String) -> void:
			if l == "vl":
				_doan(v, game.kho.LOI_NL[id], DAM, 9)
			else:
				_loi_da(v, id))
		return
	var co: Array = []
	for c in ["1", "2", "3", "4"]:
		for m in game.nang.DA:
			var n: int = b.co("da", m + c)
			if n >= 1 and (the != "ghep" or game.nang.ghep_duoc(m + c) > 0):
				co.append({"x": {"loai": "da", "id": m + c}, "ten": b.ten("da", m + c), "phu": "Đang có %d" % n, "phai": "→ %d" % game.nang.ghep_duoc(m + c) if the == "ghep" else "", "xu": b.gia_ban("da", m + c) if the == "ban" else 0})
	if not chon.is_empty() and not co.any(func(m: Dictionary) -> bool: return m["x"] == chon):
		chon = {}
	_dat(co)
	if co.is_empty():
		_trong("Chưa có đủ đá giống nhau để ghép." if the == "ghep" else "Trong gùi chưa có viên đá khảm nào.")
		return
	var id: String = chon["id"]
	var n: int = b.co("da", id)
	_dau(b.ten("da", id), "Đang có %d viên" % n, DAM)
	var v := _doan_cuon(102, 176)
	if the == "ghep":
		var to: String = id.left(-1) + str(int(id.right(1)) + 1)
		_doan(v, "Lên %s." % b.ten("da", to), DAM, 9)
		_doan(v, game.nang.ghep_loi(id), DAM)
		_doan(v, "Bây giờ: " + game.nang.loi_da(id), NHAT)
		_doan(v, "Ghép xong: " + game.nang.loi_da(to), LUC, 9)
		_so_luong(180, game.nang.ghep_duoc(id))
		for q in [["Ghép liều", 312, false], ["Ghép chắc", 387, true]]:
			nut("%s ×%d" % [q[0], mini(sl, maxi(1, game.nang.ghep_duoc(id, q[2])))], Rect2(q[1], 229, 73, 24), "do" if not q[2] else "go", func() -> void:
				var k := 0
				var vo := 0
				for i in sl:
					var ra: String = game.nang.ghep(id, q[2])
					if ra == "": break
					k += int(ra != "vo")
					vo += int(ra == "vo")
				_xong("+%d %s%s" % [k, b.ten("da", to), ", vỡ %d lần" % vo if vo > 0 else ""], Color("#ffe14d") if k > 0 else Color("#ff7a5a")), game.nang.ghep_duoc(id, q[2]) > 0, 9)
		return
	_loi_da(v, id)
	_so_luong(180, n)
	_ban_nut("da", id)

func _loi_da(v: Control, id: String) -> void:
	_doan(v, game.nang.loi_da(id), LUC, 10)
	_doan(v, "Đá hệ %s. Khảm vào lỗ trên đồ, gỡ ra không mất." % game.nang.DA[id.left(-1)]["he"], DAM)
	_doan(v, "Đeo đủ năm màu đá: sát thương +8%, máu +15.", NHAT)

func _ban_nut(l: String, id: String) -> void:
	chu("Được %s xu" % b.cham(b.gia_ban(l, id) * sl), Vector2(312, 207), 148, 11, Color("#96590a"), true)
	nut("Bán %d" % sl, Rect2(312, 229, 148, 24), "do", func() -> void:
		var n := sl
		var nhac: String = b.can_hoi(l, id, n)
		var lam := func() -> void:
			var x: int = b.ban_di(l, id, n)
			if b.ban_duoc(l, id) < 1:
				chon = {}
			sl = 1
			_xong("+%s xu" % b.cham(x), Color("#ffd23f"), "nhat")
		if nhac != "":
			_hoi_lai("%s\n\nBán %s lấy %s xu?" % [nhac, game.kho.ten(id), b.cham(b.gia_ban(l, id) * n)], "Bán", lam)
		else:
			lam.call(), true, 12)

func _q_tiembua() -> void:
	_doi_cho(Rect2(13, 54, 287, 204))
	_quay(b.BUA.map(func(k: String) -> Array: return ["vl", k]), func(v: Control, _l: String, id: String) -> void:
		_doan(v, game.kho.LOI_NL[id], DAM, 9)
		_doan(v, {"giu": "Dùng ở Lò Rèn Trời, khi đập từ +4 trở lên.", "may": "Dùng ở Lò Rèn Trời. Dùng chung với Bùa Giữ Cấp được.", "ho": "Mỗi trận boss dùng một lá, đánh quái thường không tốn.", "luc": "Mỗi trận boss dùng một lá. Dùng chung với Bùa Hộ Mệnh được."}[id], NHAT)
		_doan(v, "Bùa đã bán thì tiệm không mua lại.", NHAT))

# ---------- phu ong ----------
func _q_nhabuon() -> void:
	_the([["ban", "Bán đồ"], ["hiem", "Hàng hiếm"], ["doi", "Đổi vật"]])
	call("_buon_" + the)

func _buon_ban() -> void:
	var muc: Array = []
	for id in _ds_do(func(k: String) -> bool: return b.ban_duoc("do", k) > 0):
		var m := _the_do(id)
		m["xu"] = b.gia_ban("do", id)
		m["phu"] = "x%d%s" % [b.co("do", id), " · đang đeo 1" if b.deo(id) else ""]
		muc.append(m)
	for id in game.st["items"]:
		if game.DO.all[id]["o"] == "an" and b.ban_duoc("do", id) > 0:
			var m := _the_do(id)
			m["phu"] = "Còn %d phần" % b.co("do", id)
			m["xu"] = b.gia_ban("do", id)
			muc.append(m)
	for id in game.nang.VL:
		if b.ban_duoc("vl", id) > 0:
			muc.append({"x": {"loai": "vl", "id": id}, "ten": game.nang.VL[id], "phu": "Đang có %d" % b.co("vl", id), "xu": b.gia_ban("vl", id)})
	if not chon.is_empty() and not muc.any(func(m: Dictionary) -> bool: return m["x"] == chon):
		chon = {}
	_doi_cho(Rect2(13, 76, 287, 158))
	_dat(muc)
	for cap in [1, 2, 3]:                       # ban ca loat do du
		var k: int = cap
		var n: int = b.du_ban(k).size()
		var x := nut("Bán %d món %s dư" % [n, game.DO.CAP[k]], Rect2(13 + (k - 1) * 96, 238, 94, 20), "go", func() -> void:
			var ten := {}
			for i in b.du_ban(k):
				ten[i] = int(ten.get(i, 0)) + 1
			var ke: Array = ten.keys().slice(0, 5).map(func(i: String) -> String: return game.DO.all[i]["ten"] + (" x%d" % ten[i] if ten[i] > 1 else ""))
			_hoi_lai("Bán %d món %s dư lấy %s xu?\n%s%s\nChừa lại đồ đang đeo, đã đập, có hệ, hoặc tốt hơn đồ đang mang." % [n, game.DO.CAP[k], b.cham(b.gia_loat(k)), ", ".join(ke), "…" if ten.size() > 5 else "."], "Bán hết", func() -> void:
				var xu: int = b.ban_loat(k)
				chon = {}
				_xong("+%s xu" % b.cham(xu), Color("#ffd23f"), "nhat")), n > 0, 8)
		if n > 0:
			x.add_theme_color_override("font_color", game.DO.MAU[k])
	if _ve_hoi():
		return
	if muc.is_empty():
		_trong("Trong gùi không còn gì thừa để bán.")
		return
	var l: String = chon["loai"]
	var id: String = chon["id"]
	_dau(b.ten(l, id), "Đang có %d" % b.co(l, id), TUI.MUC[game.DO.all[id]["cap"]] if l == "do" else DAM)
	var v := _doan_cuon(102, 176)
	if l == "do":
		_loi_do(v, id)
	else:
		_doan(v, game.kho.LOI_NL.get(id, "Dùng để chế đồ ở thẻ Chế tạo trong túi."), DAM, 9)
	_so_luong(180, b.ban_duoc(l, id))
	_ban_nut(l, id)

func _loi_do(v: Control, id: String) -> void:
	_doan(v, " · ".join(game.DO.lines(id)), DAM, 9)
	if game.DO.all[id]["rieng"] != "":
		_doan(v, "★ " + game.DO.loi_phep(id) + ".", Color("#96590a"))
	_doan(v, "“" + game.DO.all[id]["goc"] + ".”", NHAT)

func _buon_hiem() -> void:
	var h: Array = b.hang()
	var muc: Array = []
	for i in h.size():
		var x: Dictionary = h[i]
		var k: int = i
		muc.append({"x": {"loai": x["loai"], "id": x["id"], "i": k}, "ten": b.ten(x["loai"], x["id"]) if x["loai"] != "do" else game.DO.all[x["id"]]["ten"], "col": _mau(x), "phu": "Hết hàng" if x["het"] else ("Còn một món" if x["loai"] == "do" else "Gói %d" % int(x["n"])), "xu": 0 if x["het"] else int(x["gia"]), "mo": x["het"]})
	_doi_cho(Rect2(13, 76, 287, 166))
	_dat(muc)
	chu("Sáng mai Phú Ông bày hàng khác. Hôm nay là ngày %d." % b.ngay(), Vector2(16, 245), 0, 8, Color("#d8bc90"))
	var i: int = int(chon["i"])
	var x: Dictionary = h[i]
	var id: String = x["id"]
	var d: Dictionary = game.DO.all[id] if x["loai"] == "do" else {}
	_dau(d["ten"] if not d.is_empty() else b.ten(x["loai"], id), "%s · %s" % [game.DO.CAP[d["cap"]], game.DO.TEN_O[d["o"]]] if not d.is_empty() else "Gói %d · đang có %d" % [int(x["n"]), b.co(x["loai"], id)], TUI.MUC[d["cap"]] if not d.is_empty() else DAM)
	var v := _doan_cuon(102, 202)
	match String(x["loai"]):
		"do":
			_loi_do(v, id)
			if not d["he"].is_empty():
				_doan(v, "Mang hệ %s." % " và ".join(d["he"].map(func(k: String) -> String: return game.DO.HE[k])), TIM)
			if b.co("do", id) > 0:
				_doan(v, "Trong gùi đã có món này.", DO_)
		"da": _loi_da(v, id)
		"trang": _doan(v, "Bí kíp chép tay. Đủ trang thì môn võ lên bậc.", DAM, 9)
		_: _doan(v, game.kho.LOI_NL.get(id, "Nguyên liệu quý để chế đồ. Boss hay rơi."), DAM, 9)
	if x["het"]:
		chu("Đã mua rồi.", Vector2(312, 207), 148, 10, NHAT, true)
	else:
		_gia(207, "vl_xu", "Xu Trời", int(x["gia"]), game.kho.xu())
	nut("Hết hàng" if x["het"] else "Mua", Rect2(312, 229, 148, 24), "do", func() -> void:
		if b.mua_hiem(i):
			_xong("Đã mua!", Color("#ffe14d"), "goi"), not x["het"] and game.kho.xu() >= int(x["gia"]), 12)

func _buon_doi() -> void:
	var co: Array = b.DOI.filter(func(k: String) -> bool: return b.co("vl", k) > 0)
	_doi_cho(Rect2(13, 76, 142, 183))
	if co.is_empty():
		_dat([], 1)
		_trong("Không có nguyên liệu nào để đổi.")
		return
	if tu == "" or not co.has(tu):
		tu = co[0]
		sl = 1
	if sang == "" or sang == tu:
		sang = b.DOI.filter(func(k: String) -> bool: return k != tu)[0]
	_dat(co.map(func(k: String) -> Dictionary: return {"hinh": "vl_" + k, "ten": game.nang.VL[k], "phu": "Đang có %d" % b.co("vl", k), "sang": k == tu, "lam": func() -> void:
		tu = k
		sl = 1
		dung()}), 1)
	var d2 := Ds.new()                           # cot thu hai: muon lay gi
	d2.g = self
	d2.phu = true
	d2.position = Vector2(158, 76)
	d2.size = Vector2(142, 183)
	d2.cot = 1
	d2.cao = 38.0
	d2.muc = b.DOI.filter(func(k: String) -> bool: return k != tu).map(func(k: String) -> Dictionary:
		var t: Array = b.ti_le(tu, k)
		return {"hinh": "vl_" + k, "ten": game.nang.VL[k], "phu": "Đưa %d lấy %d" % t, "mo": b.co("vl", tu) < t[0], "sang": k == sang, "lam": func() -> void:
			sang = k
			sl = 1
			dung()})
	d2.y = clampf(cuon.get("doi2", 0.0), 0.0, d2.het())
	man.add_child(d2)
	man.hinh = false
	man.hai = ["vl_" + tu, "vl_" + sang]
	var t: Array = b.ti_le(tu, sang)
	var het: int = b.co("vl", tu) / int(t[0])
	_so_luong(146, het)
	chu("Đưa", Vector2(312, 58), 66, 8, NHAT, true)
	chu("Lấy", Vector2(394, 58), 66, 8, NHAT, true)
	chu("%d %s" % [t[0] * sl, game.nang.VL[tu]], Vector2(309, 107), 73, 9, DAM if het > 0 else DO_, true)
	chu("%d %s" % [t[1] * sl, game.nang.VL[sang]], Vector2(390, 107), 73, 9, DAM, true)
	chu("Phú Ông ăn lời một ít, gọi là công gánh." if het > 0 else "Chưa đủ để đổi một lần.", Vector2(312, 174), 148, 8, NHAT, true)
	nut("Đổi", Rect2(312, 229, 148, 24), "do", func() -> void:
		var n: int = t[1] * sl
		if b.doi(tu, sang, sl):
			_xong("+%d %s" % [n, game.nang.VL[sang]], Color("#ffe9a8")), het > 0, 12)

# ---------- bep ong Tao ----------
func _q_daubep() -> void:
	_the([["nau", "Nấu ăn"], ["cho", "Mua rau cỏ"]])
	if the == "cho":
		_quay(game.kho.NAU.map(func(k: String) -> Array: return ["vl", k]), func(v: Control, _l: String, id: String) -> void:
			_doan(v, game.kho.LOI_NL.get(id, "Nếp cái hoa vàng, thơm từ ngoài ngõ. Nấu ăn hay chế đồ đều dùng."), DAM, 9)
			_doan(v, "Nấu: " + ", ".join(b.CONG_THUC.keys().filter(func(k: String) -> bool: return b.CONG_THUC[k].any(func(x: Array) -> bool: return x[0] == id)).map(func(k: String) -> String: return game.DO.all[k]["ten"])) + ".", NHAT))
		return
	if the == "lua":
		_canh_lua()
		return
	_dat(b.CONG_THUC.keys().map(func(k: String) -> Dictionary: return {"x": {"loai": "do", "id": k}, "ten": game.DO.all[k]["ten"], "col": game.DO.MAU[game.DO.all[k]["cap"]], "phu": "Hồi %d · có %d phần" % [int(game.DO.all[k]["so"]["an"]), b.co("do", k)], "phai": "x%d" % b.noi_duoc(k) if b.noi_duoc(k) > 0 else "", "mo": b.noi_duoc(k) < 1}))
	var id: String = chon["id"]
	var d: Dictionary = game.DO.all[id]
	_dau(d["ten"], "%s · đang có %d phần" % [game.DO.CAP[d["cap"]], b.co("do", id)], TUI.MUC[d["cap"]])
	var v := _doan_cuon(100, 131)
	_doan(v, " · ".join(game.DO.lines(id)), DAM)
	if d["rieng"] != "":
		_doan(v, "★ " + game.DO.loi_phep(id) + ".", Color("#96590a"))
	_doan(v, "“" + d["goc"] + ".”", NHAT)
	var y := 134.0
	for x in b.CONG_THUC[id]:
		_gia(y, "vl_" + x[0], game.nang.VL[x[0]], int(x[1]) * maxi(1, mini(sl, maxi(1, b.noi_duoc(id)))), b.co("vl", x[0]))
		y += 13.0
	_so_luong(187, b.noi_duoc(id))
	chu("%d nồi ra %d phần, canh lửa khéo thì thêm" % [sl, sl * b.MOI_NOI], Vector2(309, 208), 154, 8, NHAT, true)
	nut("Canh lửa", Rect2(312, 229, 84, 24), "do", func() -> void:
		var n := sl
		if b.nau(id, n) > 0:
			the = "lua"
			tu = id
			sl = n
			dung(), b.noi_duoc(id) > 0, 11)
	nut("Nấu ngay", Rect2(399, 229, 61, 24), "go", func() -> void:
		var n: int = b.nau(id, sl)
		if n > 0:
			_xong("+%d phần %s" % [n, d["ten"]], Color("#ffe9a8")), b.noi_duoc(id) > 0, 10)

func _canh_lua() -> void:
	var id := tu
	ds.visible = false
	bep = Bep.new()
	bep.g = self
	bep.id = id
	bep.position = Vector2(13, 76)
	bep.size = Vector2(287, 183)
	man.add_child(bep)
	man.hinh = true
	chon = {"loai": "do", "id": id}
	_dau(game.DO.all[id]["ten"], "%d nồi trên bếp" % sl, TUI.MUC[game.DO.all[id]["cap"]])
	chu("%d phần đã vào gùi, trượt nhịp cũng không mất." % (sl * b.MOI_NOI), Vector2(312, 104), 148, 9, DAM, true)
	chu("Chờ lửa vào vạch vàng thì bấm.\nTrúng hai nhịp: mỗi nồi thêm một phần.\nTrúng cả ba: mỗi nồi thêm hai phần.", Vector2(312, 134), 148, 8, NHAT, true)
	nut(NHIP[0], Rect2(312, 196, 148, 34), "do", func() -> void: bep.bam(), true, 13).name = "Nhip"
	nut("Bỏ, nhấc luôn", Rect2(312, 233, 148, 20), "go", func() -> void: _het_lua())

func _het_lua() -> void:
	var n: int = b.thuong_lua(tu, sl, bep.trung)
	var id := tu
	var k: int = bep.trung
	the = "nau"
	_quen()
	chon = {"loai": "do", "id": id}
	_xong("Thơm nức! +%d phần" % n if k == 3 else ("Vừa lửa, +%d phần" % n if n > 0 else "Hơi khét, vẫn ăn được"), Color("#ffe14d") if n > 0 else Color("#ffb27a"), "goi" if n > 0 else "do")

# ---------- thay lang ----------
func _q_thaythuoc() -> void:
	_the([["mach", "Bắt mạch"], ["thuoc", "Thang thuốc"]])
	if the == "mach":
		man.giay = false
		_doi_cho(Rect2(13, 76, 454, 156))
		ds.muc = b.bat_mach().map(func(x: Array) -> Dictionary: return {"hinh": "vl_sen" if x[0] else "vl_rau", "ten": x[1], "tinh": true})
		ds.cot = 1
		ds.cao = 25.0
		nut("Nhận bùa phát hôm nay" if b.phat_duoc() else b.cho_phat(), Rect2(13, 236, 180, 23), "do", func() -> void:
			if b.phat():
				_xong("+1 Bùa Hộ Mệnh", Color("#ffe14d"), "goi"), b.phat_duoc(), 10)
		chu("Mỗi ngày một lá, đánh ít nhất %d trận rồi hãy quay lại." % b.PHAT_TRAN, Vector2(200, 241), 0, 9, Color("#d8bc90"))
		return
	var dang: Array = b.ds_thuoc()
	_dat(b.THUOC.keys().map(func(k: String) -> Dictionary:
		var t: Array = dang.filter(func(x: Dictionary) -> bool: return x["id"] == k)
		var m := {"x": {"loai": "thuoc", "id": k}, "hinh": b.THUOC[k]["hinh"], "ten": b.THUOC[k]["ten"], "phu": "Còn %d trận" % int(t[0]["con"]) if not t.is_empty() else _so_thuoc(k), "mo": not b.du_thuoc(k)}
		if b.THUOC[k].has("gia"):
			m["xu"] = b.THUOC[k]["gia"]
		return m))
	var id: String = chon["id"]
	var t: Dictionary = b.THUOC[id]
	_dau(t["ten"], "Ngấm %d trận" % b.TRAN_THUOC, DAM)
	var v := _doan_cuon(102, 178)
	_doan(v, _so_thuoc(id), LUC, 10)
	_doan(v, "Vị " + b.TEN_VI[b.VI[id]], Color("#96590a"))
	for x in dang:
		if x["id"] != id:
			_doan(v, "%s (còn %d trận): %s" % [b.THUOC[x["id"]]["ten"], int(x["con"]), {1: "HỢP vị, uống cùng thì cả hai mạnh thêm một phần tư.", 0: "uống cùng được.", -1: "KỴ nhau, cả hai chỉ còn một nửa!"}[b.hop(id, x["id"])]], {1: LUC, 0: NHAT, -1: DO_}[b.hop(id, x["id"])])
	_doan(v, t["loi"], DAM)
	_doan(v, "Ngấm được hai thang một lúc. Uống thang thứ ba thì thang sắp hết bị thay.", NHAT)
	var y := 181.0
	for x in b.gia_thuoc(id):
		_gia(y, "vl_" + x[1], "Xu Trời" if x[0] == "xu" else game.nang.VL[x[1]], x[2], game.kho.xu() if x[0] == "xu" else b.co("vl", x[1]))
		y += 13.0
	var lam := func(dac: bool) -> void:
		if b.uong(id, dac):
			_xong("Đắng, nhưng khỏe!", Color("#9fe88f"), "goi")
	nut("Uống", Rect2(312, 229, 60, 24), "do", lam.bind(false), b.du_thuoc(id), 11)
	nut("Sắc đặc: tốn x3", Rect2(376, 229, 84, 24), "go", lam.bind(true), b.du_thuoc(id, true), 9)

func _so_thuoc(k: String) -> String:
	return _so_gon(b.THUOC[k]["so"])

func _so_gon(so: Dictionary) -> String:        # "Máu +30, Chí mạng +4%"
	return ", ".join(so.keys().map(func(x: String) -> String: return "%s +%d%s" % [TUI.SO[x][0], int(so[x]), TUI.SO[x][1]]))

# ---------- chuong thu ----------
func _q_chuongthu() -> void:
	var c = game.cuoi
	if the == "":
		the = "thu"
	_the([["thu", "Thú cưỡi"], ["nuoi", "Cho ăn"]])
	_doi_cho(Rect2(13, 76, 182, 182))
	var nuoi: bool = the == "nuoi"
	if nuoi and game.st["thu"].is_empty():
		man.giay = false
		ds.muc = []
		_doi_cho(Rect2(13, 76, 2, 2))
		chu("Chưa có con nào trong chuồng.\nMua một con ở thẻ bên cạnh đã.", Vector2(20, 120), 170, 10, Color("#d8bc90"), true)
		return
	_dat(c.DS.keys().filter(func(k: String) -> bool: return not nuoi or c.co(k)).map(func(k: String) -> Dictionary: return {"x": {"loai": "thu", "id": k}, "hinh": "c_" + k, "ten": c.DS[k]["ten"], "phu": "%s · cấp %d" % ["Đang cưỡi" if c.dang() == k else "Trong chuồng", c.cap(k)] if c.co(k) else ("" if c.DS[k]["gia"] > 0 else "Không bán"), "xu": 0 if c.co(k) else c.DS[k]["gia"], "mo": not c.co(k)}), 1)
	if c.dang() != "" and not man.has_meta("mo_thu") and (chon["id"] == "trau" or nuoi):
		chon["id"] = c.dang()
	man.set_meta("mo_thu", true)
	if nuoi and not c.co(chon["id"]):
		chon["id"] = game.st["thu"][0]
	var id: String = chon["id"]
	var d: Dictionary = c.DS[id]
	man.r_giay = Rect2(199, 53, 268, 206)
	man.hinh = false
	if nuoi:
		_cho_an(id)
		return
	man.thu = id
	chu(d["ten"], Vector2(207, 58), 252, 13, TUI.MUC[4], true)
	chu("Ngoài trận: Chạy nhanh +%d%%" % c.toc(id), Vector2(207, 160), 180, 9, LUC)
	chu("Cả trong trận: " + _so_gon(c.chi_so(id)), Vector2(207, 172), 252, 9 if c.chi_so(id).size() < 4 else 8, LUC)
	chu("“" + d["loi"] + "”", Vector2(207, 187), 252, 8, NHAT)
	if c.co(id):
		if c.dang() == id:
			nut("Xuống đi bộ", Rect2(207, 232, 122, 22), "go", func() -> void:
				c.chon("")
				_xong("Cho nó nghỉ", Color("#ffe9a8")), true, 11)
		else:
			nut("Cưỡi con này", Rect2(207, 232, 122, 22), "do", func() -> void:
				c.chon(id)
				_xong("Lên đường!", Color("#ffe14d"), "goi"), true, 11)
		nut("Đua thú", Rect2(337, 232, 122, 22), "do", func() -> void:
			game._close_overlay()
			game.bht_choi.thu_dua = id
			game.bht_choi.mo("duathu"), true, 11)
	elif d["gia"] > 0:
		var g: int = d["gia"]
		nut("Mua · %s xu" % b.cham(g), Rect2(263, 232, 140, 22), "do", func() -> void:
			if b.mua_thu(id):
				_xong("%s theo về!" % d["ten"], Color("#ffe14d"), "goi"), game.kho.xu() >= g, 11)
	else:
		chu("Muốn có: " + d["o"], Vector2(207, 236), 252, 10, TIM, true)

func _cho_an(id: String) -> void:
	var c = game.cuoi
	var cap: int = c.cap(id)
	chu("%s · cấp %d" % [c.DS[id]["ten"], cap], Vector2(207, 57), 252, 12, TUI.MUC[4], true)
	chu("Đã lớn hết cỡ, dưới chân có vòng sáng." if cap >= c.TOI_DA else "No %d/%d thì lên cấp %d" % [c.no(id), c.can(id), cap + 1], Vector2(207, 76), 252, 9, NHAT, true)
	chu("Bây giờ: " + _so_gon(c.chi_so(id)), Vector2(207, 90), 252, 8, LUC)
	if cap < c.TOI_DA:
		chu("Cấp sau: " + _so_gon(c.chi_so(id, cap + 1)), Vector2(207, 101), 252, 8, DAM)
	var net: Array = c.NUOI[id]
	chu("Nết “%s”: %s%s" % [net[1], _so_gon(net[2]), " (mở ở cấp 5, cấp 10 gấp đôi)" if cap < 5 else (", cấp 10 gấp đôi" if cap < 10 else ", đã gấp đôi")], Vector2(207, 112), 252, 8, Color("#96590a"))
	var i := 0
	for vl in c.an_duoc(id):
		var k: String = vl
		var o := Vector2(207 + (i % 3) * 85, 128 + (i / 3) * 33)
		var n: int = b.co("vl", k)
		nut("%s%s\ncó %d" % ["♥ " if k == net[0] else "", game.nang.VL[k], n], Rect2(o, Vector2(82, 30)), "do" if k == net[0] else "go", func() -> void:
			var len: int = c.cho_an(id, k, 10)
			if len >= 0:
				_xong("Lên cấp %d!" % c.cap(id) if len > 0 else "Nhồm nhoàm…", Color("#ffe14d"), "goi" if len > 0 else "nhat"), n > 0 and cap < c.TOI_DA, 8)
		i += 1
	chu("Mỗi lần bấm cho ăn mười phần. Món có ♥ no hơn gấp đôi. Con đang cưỡi đánh trận cùng cũng khôn dần.", Vector2(207, 232), 252, 8, NHAT, true)

# ---------- cho bai thu ----------
func loi_bo_cuc() -> String:                   # chu tran khung hoac de len nhau; "" la on
	var ds_o: Array = []
	var khung := Rect2(9, 7, 462, 256)
	for c in man.get_children():
		if c.is_queued_for_deletion() or not c.visible or c is Tren:
			continue
		var r := Rect2(c.position, c.size)
		if c is Label and c.autowrap_mode == TextServer.AUTOWRAP_OFF:
			r.size = c.get_minimum_size()
		var t: String = c.text if c is Label or c is Button else ("keo" if c is ScrollContainer else "ds")
		if c is Button and c.get_minimum_size().x > c.custom_minimum_size.x + 0.5:
			return "nut chat: %s %s" % [t, c.get_minimum_size()]
		if c is Button and (r.size.x < 24.0 or r.size.y < 18.0):
			return "nut nho: %s %s" % [t, r]
		if not khung.encloses(r):
			return "tran: %s %s" % [t, r]
		for x in ds_o:
			if x[0].grow(-1.5).intersects(r.grow(-1.5)):
				return "de nhau: %s | %s" % [x[1], t]
		ds_o.append([r, t])
	for g in man.gia:
		var r := Rect2(312, g[0], 148, 13)
		for x in ds_o:
			if x[0].grow(-1.5).intersects(r.grow(-1.5)):
				return "gia de len: %s | %s" % [g[2], x[1]]
		if game.font.get_string_size(g[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + game.font.get_string_size(g[3], HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x > 130.0:
			return "gia dai: %s %s" % [g[2], g[3]]
	return ds.loi()

# ---------- ve ----------
class Man extends Control:
	var g
	var giay := true             # co to giay ben phai
	var r_giay := GIAY
	var hinh := true             # ve hinh mon dang chon o dau to giay
	var hai: Array = []          # hai o canh nhau: [tu, sang]
	var thu := ""                # con thu ve lon
	var gia: Array = []          # dong gia: [y, icon, ten, "co/can", mau]
	var thanh: Array = []        # thanh ti le: [phan tram, y]
	var keo = null
	var bay := {}
	var bua := 0.0
	var kq := ""
	func _process(dt: float) -> void:
		bua = maxf(0.0, bua - dt)
		if not bay.is_empty():
			bay["t"] -= dt
			if bay["t"] <= 0.0:
				bay = {}
		queue_redraw()
	func _draw() -> void:
		if g.man != self:            # bang cu dang mo dan, bang moi da thay cho
			return
		var game = g.game
		var f: Font = game.font
		draw_rect(Rect2(-200, -200, 880, 670), Color(0, 0, 0, 0.55))
		draw_style_box(game.gdn.khung_san("gd_go"), Rect2(4, 3, 472, 264))
		var xu: String = g.b.cham(game.kho.xu())                       # tui tien
		var w := f.get_string_size(xu, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		var x0 := (346.0 if g.quan != "ds" else 407.0) - w
		draw_texture_rect(game.art.spr["vl_xu"]["tex"], Rect2(x0 - 19.0, 10, 18, 18), false)
		game.tui.chu(self, Vector2(x0, 23), xu, 11, Color("#ffd23f"))
		draw_rect(Rect2(13, 32, 454, 18), Color(0, 0, 0, 0.35))
		var loi := "Bấm vào nơi muốn tới, Khôi tự chạy tới." if g.quan == "ds" else "%s: “%s”" % [g.b.NOI[g.quan][1], g.b.NOI[g.quan][3][g.cau % g.b.NOI[g.quan][3].size()]]
		draw_string(f, Vector2(18, 45), loi, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#ffe9c0"))
		if giay:
			draw_style_box(game.gdn.khung_san("gd_giay"), r_giay)
		if giay and hinh and not g.chon.is_empty():
			var x: Dictionary = g.chon
			if x["loai"] in ["do", "da", "vl", "trang"]:
				game.tui.ve_o(self, Rect2(312, 59, 36, 36), x)
			else:
				game.tui.ve_o(self, Rect2(312, 59, 36, 36), {})
				var h: String = g.b.THUOC[x["id"]]["hinh"]
				draw_texture_rect(game.art.spr[h]["tex"], Rect2(317, 64, 26, 26), false)
		for i in hai.size():
			var r := Rect2(327 + i * 82, 70, 34, 34)
			var t: String = hai[i]
			game.tui.ve_o(self, r, {} if t == "" else ({"loai": "vl", "id": t.substr(3)} if t.begins_with("vl_") else {"loai": "do", "id": t}))
		if hai.size() == 2:
			draw_colored_polygon(PackedVector2Array([Vector2(378, 82), Vector2(388, 82), Vector2(388, 77), Vector2(396, 87), Vector2(388, 97), Vector2(388, 92), Vector2(378, 92)]), Color("#c0801a"))
		for q in gia:
			draw_texture_rect(game.art.spr[q[1]]["tex"], Rect2(312, q[0] - 1.0, 14, 14), false)
			draw_string(f, Vector2(330, q[0] + 10.0), q[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, DAM)
			var wq := f.get_string_size(q[3], HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
			draw_string(f, Vector2(460.0 - wq, q[0] + 10.0), q[3], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, q[4])
		if thanh.size() == 2:
			var r := Rect2(313, thanh[1], 146, 10)
			var c: Color = Color("#4aa83a") if thanh[0] >= 80 else (Color("#d8962a") if thanh[0] >= 45 else Color("#c8402a"))
			draw_rect(r.grow(1), Color("#5a3a1a"))
			draw_rect(r, Color("#2a1810"))
			draw_rect(Rect2(r.position, Vector2(r.size.x * thanh[0] / 100.0, 10)), c)
			draw_rect(Rect2(r.position, Vector2(r.size.x * thanh[0] / 100.0, 3)), c.lightened(0.3))
			game.tui.chu(self, Vector2(386, thanh[1] + 8.5), "Thành công %d%%" % thanh[0], 8, Color.WHITE, true)
		if thu != "":
			_ve_thu()
		if is_instance_valid(keo) and keo.is_inside_tree() and keo.con():      # con chu phia duoi
			var p := Vector2(keo.position.x + keo.size.x - 4.0, keo.position.y + keo.size.y - 4.0 + sin(game.clock * 5.0))
			draw_colored_polygon(PackedVector2Array([p + Vector2(-5, -3), p + Vector2(5, -3), p + Vector2(0, 3)]), Color("#a03c18"))
	func _ve_thu() -> void:                                            # con thu chay tai cho tren bai co
		var game = g.game
		var r := Rect2(208, 76, 250, 80)
		draw_rect(r.grow(1), Color("#a8763a"))
		draw_rect(r, Color("#7ec0e8"))
		draw_rect(Rect2(r.position + Vector2(0, 26), Vector2(250, 20)), Color("#a8daf0"))
		var t: float = game.clock
		var toc := 40.0
		for i in 4:
			var u := fposmod(i * 71.0 - t * toc * 0.25, 290.0) - 40.0
			for j in 3:
				var q := Rect2(r.position + Vector2(u + j * 9.0, 12.0 + i % 2 * 12.0 - (3.0 if j == 1 else 0.0)), Vector2(16, 7)).intersection(r)
				if q.has_area():
					draw_rect(q, Color(1, 1, 1, 0.75))
		draw_rect(Rect2(r.position + Vector2(0, 58), Vector2(250, 22)), Color("#5aa84a"))
		draw_rect(Rect2(r.position + Vector2(0, 58), Vector2(250, 3)), Color("#8ad86a"))
		for i in 9:
			var u := fposmod(i * 31.0 - t * toc, 279.0) - 10.0
			if u > 0.0 and u < 244.0:
				draw_rect(Rect2(r.position + Vector2(u, 66.0 + (i * 7) % 11), Vector2(5, 1)), Color("#3a7a32"))
		var co: bool = game.cuoi.co(thu)
		var s: Dictionary = game.art.spr["c_" + thu]
		var k := minf(2.0, floorf(minf(76.0 / s["h"], 150.0 / s["w"]) * 2.0) / 2.0)
		var bay_: bool = game.cuoi.DS[thu].has("bay")
		var p := r.position + Vector2(125, 74.0 - (6.0 + sin(t * 4.0) * 3.0 if bay_ else absf(sin(t * 9.0)) * 2.0))
		draw_set_transform(r.position + Vector2(125, 73), 0.0, Vector2(1.0, 0.25))
		draw_circle(Vector2.ZERO, s["w"] * k * 0.38, Color(0, 0, 0, 0.3))
		draw_set_transform(Vector2.ZERO)
		game.art.draw(self, "c_" + thu, p, int(t * 7.0), 0, false, false, k, Color.WHITE if co or game.cuoi.DS[thu]["gia"] > 0 else Color(0.62, 0.62, 0.72))

class Tren extends Control:                      # tia lua lo ren, chu bay sau khi lam xong
	var g
	func _process(_dt: float) -> void:
		queue_redraw()
	func _draw() -> void:
		var m = g.man
		var game = g.game
		if m.bua > 0.0:
			var u: float = 1.0 - m.bua / 0.9
			var c := Vector2(330, 77)
			var tot: bool = m.kq == "len"
			for i in 14:
				var v := Vector2.from_angle(TAU * i / 14.0 + 0.3 * sin(i * 5.0))
				var d := (18.0 + 30.0 * sqrt(u)) * (0.7 + 0.3 * sin(i * 3.7))
				draw_line(c + v * d * 0.75, c + v * d, Color(Color("#ffd84a") if tot else Color("#a8b0c0"), 1.0 - u), 2.0)
			if u < 0.4:
				draw_circle(c, 20.0 * (1.0 - u * 2.0), Color(1, 1, 0.85, 0.8 * (1.0 - u * 2.5)))
			var goc := lerpf(-1.1, 0.25, minf(1.0, u * 5.0)) if u < 0.5 else lerpf(0.25, -0.6, (u - 0.5) * 2.0)
			draw_set_transform(c + Vector2(26, -2), goc)
			draw_rect(Rect2(-24, -3, 26, 5), Color("#8a5426"))
			draw_rect(Rect2(-32, -9, 12, 17), Color("#5a6070"))
			draw_rect(Rect2(-32, -9, 12, 4), Color("#a8b4c8"))
			draw_set_transform(Vector2.ZERO)
		if not m.bay.is_empty():
			var t: float = m.bay["t"]
			var al := clampf(t * 2.0, 0.0, 1.0)
			var s: String = m.bay["chu"]
			var co := 15
			while co > 9 and game.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, co).x > 280.0:
				co -= 1
			var w: float = game.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, co).x
			var p := Vector2(156.0 - w / 2.0, 150.0 - (1.4 - t) * 16.0).round()
			draw_rect(Rect2(p + Vector2(-12, -co - 4), Vector2(w + 24.0, co + 14)), Color(0.08, 0.04, 0.08, 0.72 * al))
			draw_string_outline(game.font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, co, 4, Color(0.1, 0.05, 0.05, al))
			draw_string(game.font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, co, Color(m.bay["col"], al))

class Bep extends Control:                       # canh lua: vach chay qua lai, bam luc vao khoang vang, ba nhip
	var g
	var id := ""
	var nhip := 0
	var trung := 0
	var x := 0.0
	var huong := 1.0
	var vung := Vector2(0.55, 0.75)              # khoang vang
	var ket: Array = []
	var nghi := 0.0
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_dat()
	func _dat() -> void:
		var rong: float = [0.26, 0.22, 0.18][nhip]
		var a: float = g.game.kho.r.randf_range(0.25, 0.95 - rong)
		vung = Vector2(a, a + rong)
		x = 0.0
		huong = 1.0
	func _process(dt: float) -> void:
		queue_redraw()
		if nghi > 0.0:
			nghi -= dt
			if nghi <= 0.0:
				if nhip >= 2:
					set_process(false)
					g._het_lua.call_deferred()
					return
				nhip += 1
				_dat()
				var n = g.man.get_node_or_null("Nhip")
				if n != null:
					n.text = NHIP[nhip]
			return
		x += huong * dt * [0.62, 0.78, 0.95][nhip]
		if x > 1.0 or x < 0.0:
			huong = -huong
			x = clampf(x, 0.0, 1.0)
	func bam() -> void:
		if nghi > 0.0 or ket.size() > nhip:
			return
		var ok := x >= vung.x and x <= vung.y
		ket.append(ok)
		trung += int(ok)
		nghi = 0.55
		g.game.sfx("goi" if ok else "do")
	func _draw() -> void:
		var game = g.game
		var t: float = game.clock
		draw_rect(Rect2(Vector2.ZERO, size), Color("#1c1216"))
		draw_rect(Rect2(0, 122, size.x, size.y - 122.0), Color("#3a2620"))
		var c := Vector2(size.x / 2.0, 104)
		var lua: float = 0.6 + x * 0.8 if nghi <= 0.0 else (1.1 if not ket.is_empty() and ket[-1] else 0.4)
		draw_circle(c + Vector2(0, 6), 62.0 + sin(t * 9.0) * 3.0, Color(1.0, 0.5, 0.15, 0.10 * lua))
		draw_circle(c + Vector2(0, 6), 42.0 + sin(t * 11.0) * 2.0, Color(1.0, 0.6, 0.2, 0.14 * lua))
		for i in 3:                               # ba ong dau rau
			draw_rect(Rect2(c.x - 40.0 + i * 33.0, 104, 14, 24), Color("#6a4a3a"))
			draw_rect(Rect2(c.x - 40.0 + i * 33.0, 104, 14, 4), Color("#8a6450"))
		for i in 11:
			var h := (14.0 + 9.0 * sin(t * 10.0 + i * 1.9)) * lua
			var q := Vector2(c.x - 34.0 + i * 6.8, 128)
			draw_colored_polygon(PackedVector2Array([q + Vector2(-5, 0), q + Vector2(5, 0), q + Vector2(sin(t * 7.0 + i) * 2.0, -h - 8.0)]), Color("#ff7a2a"))
			draw_colored_polygon(PackedVector2Array([q + Vector2(-3, 0), q + Vector2(3, 0), q + Vector2(sin(t * 7.0 + i), -h * 0.6 - 2.0)]), Color("#ffd84a"))
		var nap := absf(sin(t * 16.0)) * 2.0 * lua         # niêu va nap
		draw_circle(Vector2(c.x, 78), 27.0, Color("#5a2e1e"))
		draw_circle(Vector2(c.x, 76), 25.0, Color("#8a4a2c"))
		draw_circle(Vector2(c.x - 8.0, 70), 8.0, Color("#b06a40"))
		draw_rect(Rect2(c.x - 25.0, 52, 50, 6), Color("#5a2e1e"))
		draw_rect(Rect2(c.x - 22.0, 46.0 - nap, 44, 6), Color("#a05a34"))
		draw_rect(Rect2(c.x - 5.0, 41.0 - nap, 10, 6), Color("#6a3622"))
		for i in 5:
			var u := fposmod(t * 0.5 + i * 0.2, 1.0)
			draw_circle(Vector2(c.x - 14.0 + i * 7.0 + sin(t * 2.0 + i) * 4.0, 42.0 - u * 34.0), 3.0 + u * 4.0, Color(1, 1, 1, 0.22 * (1.0 - u)))
		var r := Rect2(18, 142, size.x - 36.0, 15)          # thanh lua
		draw_rect(r.grow(2), Color("#d8a24a"))
		draw_rect(r, Color("#241418"))
		draw_rect(Rect2(r.position.x + r.size.x * vung.x, r.position.y, r.size.x * (vung.y - vung.x), r.size.y), Color("#e8b02a"))
		draw_rect(Rect2(r.position.x + r.size.x * vung.x, r.position.y, r.size.x * (vung.y - vung.x), 5), Color("#ffe27a"))
		var px := r.position.x + r.size.x * x
		draw_rect(Rect2(px - 2.0, r.position.y - 4.0, 4, r.size.y + 8.0), Color.WHITE)
		draw_rect(Rect2(px - 1.0, r.position.y - 3.0, 2, r.size.y + 6.0), Color("#c8301a"))
		for i in 3:                               # ba nhip da qua
			var q := Vector2(c.x - 30.0 + i * 30.0, 173)
			draw_circle(q, 6.0, Color("#0e080c"))
			if i < ket.size():
				draw_circle(q, 4.6, Color("#6cd85a") if ket[i] else Color("#8a4a3a"))
			elif i == nhip:
				draw_circle(q, 3.0 + sin(t * 8.0), Color("#ffd84a"))

class Ds extends Control:                        # danh sach the: tu ve, keo de cuon, bam de chon
	var g
	var muc: Array = []
	var cot := 2
	var cao := 38.0
	var phu := false                             # cot thu hai cua the Doi vat
	var y := 0.0
	var v := 0.0
	var _tu := Vector2.INF
	var _y0 := 0.0
	var _keo := false
	var _luc := 0.0
	func _ready() -> void:
		clip_contents = true
	func rong() -> float:
		return (size.x - 5.0) / cot
	func het() -> float:
		return maxf(0.0, ceilf(float(muc.size()) / cot) * cao - 2.0 - size.y)
	func cho(i: int) -> Rect2:
		return Rect2(Vector2((i % cot) * rong(), (i / cot) * cao - y).round(), Vector2(rong() - 2.0, cao - 2.0))
	func o_tai(p: Vector2) -> int:
		for i in muc.size():
			if cho(i).has_point(p):
				return i
		return -1
	func dang(m: Dictionary) -> bool:
		return m["sang"] if m.has("sang") else m.has("x") and m["x"].get("id") == g.chon.get("id") and m["x"].get("loai") == g.chon.get("loai") and m["x"].get("i") == g.chon.get("i")
	func _cat(s: String, w: float, co: int) -> String:          # chu dai qua the thi cat, them dau ba cham
		var f: Font = g.game.font
		if f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, co).x <= w:
			return s
		while s.length() > 1 and f.get_string_size(s + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, co).x > w:
			s = s.left(-1)
		return s.strip_edges() + "…"
	func _hang(s: String, w: float, co: int) -> Array:          # chia ten thanh nhieu nhat hai dong
		var f: Font = g.game.font
		if f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, co).x <= w:
			return [s]
		var a := ""
		var tu_ := s.split(" ")
		var i := 0
		while i < tu_.size() and f.get_string_size((a + " " + tu_[i]).strip_edges(), HORIZONTAL_ALIGNMENT_LEFT, -1, co).x <= w:
			a = (a + " " + tu_[i]).strip_edges()
			i += 1
		return [a, _cat(" ".join(tu_.slice(i)), w, co)] if a != "" else [_cat(s, w, co)]
	func loi() -> String:                                       # bai thu: the nao bi cat ten
		if not visible:
			return ""
		for m in muc:
			if m.get("tinh", false):
				if g.game.font.get_string_size(m["ten"], HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x > size.x - 32.0:
					return "the dai: " + m["ten"]
				continue
			for q in _hang(m["ten"], rong() - 40.0, 9) + [_cat(m.get("phu", ""), _w_phu(m), 8)]:
				if q.ends_with("…"):
					return "the bi cat: %s / %s" % [m["ten"], m.get("phu", "")]
		return ""
	func _w_phu(m: Dictionary) -> float:
		var w := rong() - 40.0
		if int(m.get("xu", 0)) > 0:
			w -= g.game.font.get_string_size(g.b.cham(m["xu"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 14.0
		if m.get("phai", "") != "":
			w -= g.game.font.get_string_size(m["phai"], HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 5.0
		return w
	func _process(dt: float) -> void:
		if not _keo and absf(v) > 4.0:
			y += v * dt
			v *= exp(-5.0 * dt)
		if _tu == Vector2.INF:
			var dich := clampf(y, 0.0, het())
			y = lerpf(y, dich, 1.0 - exp(-16.0 * dt)) if absf(y - dich) > 0.4 else dich
		g.cuon["doi2" if phu else g._ma()] = y
		queue_redraw()
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton:
			if e.button_index == MOUSE_BUTTON_LEFT:
				if e.pressed:
					_tu = e.position
					_y0 = y
					_keo = false
					v = 0.0
					_luc = g.game.clock
				elif _tu != Vector2.INF:
					var i := o_tai(e.position)
					_tu = Vector2.INF
					if not _keo and i >= 0 and not muc[i].get("tinh", false):
						accept_event()
						if phu:
							g.game.sfx("nhat_vl")
							muc[i]["lam"].call()
						else:
							g.bam(i)
						return
					_keo = false
				accept_event()
			elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
				v = -260.0 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 260.0
				accept_event()
		elif e is InputEventMouseMotion and _tu != Vector2.INF:
			if not _keo and absf(e.position.y - _tu.y) > 6.0:
				_keo = true
			if _keo:
				var m: float = _y0 + _tu.y - e.position.y
				var t: float = maxf(0.008, g.game.clock - _luc)
				_luc = g.game.clock
				v = lerpf(v, clampf((m - y) / t, -900.0, 900.0), 0.5)
				y = m if m >= 0.0 and m <= het() else (m * 0.35 if m < 0.0 else het() + (m - het()) * 0.35)
			accept_event()
	func _draw() -> void:
		var game = g.game
		var f: Font = game.font
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.22))
		for i in muc.size():
			var r := cho(i)
			if r.end.y < 0.0 or r.position.y > size.y:
				continue
			var m: Dictionary = muc[i]
			var mo: bool = m.get("mo", false)
			var chon_ := dang(m)
			draw_style_box(game.tui._hop("goan" if chon_ else "tab"), r)
			if chon_:
				draw_rect(r.grow(-1), Color("#ffe27a"), false, 1.5)
			if m.get("tinh", false):
				draw_texture_rect(game.art.spr[m["hinh"]]["tex"], Rect2(r.position + Vector2(5, 3), Vector2(18, 18)), false)
				draw_string(f, r.position + Vector2(27, 15), m["ten"], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#fff0cc"))
				continue
			var o := Rect2(r.position + Vector2(4, (r.size.y - 28.0) / 2.0).round(), Vector2(28, 28))
			if m.has("x") and m["x"]["loai"] in ["do", "da", "vl", "trang"]:
				game.tui.ve_o(self, o, m["x"], false, mo)
			else:
				var s: Dictionary = game.art.spr[m["hinh"]]
				var k := minf(1.0, minf(30.0 / s["h"], 30.0 / s["w"]))
				var z := Vector2(s["w"], s["h"]) * k
				draw_texture_rect_region(s["tex"], Rect2((o.get_center() - z / 2.0).round(), z), Rect2(0, 0, s["w"], s["h"]), Color(1, 1, 1, 0.55) if mo and int(m.get("xu", 0)) <= 0 else Color.WHITE)
			var x0 := r.position.x + 36.0
			var hs := _hang(m["ten"], rong() - 40.0, 9)
			var col: Color = m.get("col", Color("#fff0cc"))
			var y0 := r.position.y + (12.0 if hs.size() > 1 else 15.0)
			for j in hs.size():
				draw_string(f, Vector2(x0, y0 + j * 9.0), hs[j], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, col.darkened(0.25) if mo else col)
			var yp := r.position.y + (31.0 if hs.size() > 1 else 28.0)
			draw_string(f, Vector2(x0, yp), _cat(m.get("phu", ""), _w_phu(m), 8), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#b89a70"))
			if int(m.get("xu", 0)) > 0:
				var s: String = g.b.cham(m["xu"])
				var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
				draw_string(f, Vector2(r.end.x - 5.0 - w, yp), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#ffd23f") if not mo else Color("#c87a5a"))
				draw_texture_rect(game.art.spr["vl_xu"]["tex"], Rect2(r.end.x - 17.0 - w, yp - 9.0, 11, 11), false)
			elif m.get("phai", "") != "":
				var w := f.get_string_size(m["phai"], HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
				draw_string(f, Vector2(r.end.x - 5.0 - w, yp), m["phai"], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#ffb84a"))
		if het() > 0.0:
			var h := maxf(18.0, size.y * size.y / (size.y + het()))
			draw_rect(Rect2(size.x - 3.0, 0, 3, size.y), Color(0, 0, 0, 0.5))
			draw_rect(Rect2(size.x - 3.0, clampf(y / het(), 0.0, 1.0) * (size.y - h), 3, h), Color("#d6a552"))
