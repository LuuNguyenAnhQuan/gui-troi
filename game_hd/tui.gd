extends RefCounted
# Tui do, kham da, che tao: mot man ve rieng (hinh nen o ve_hinh/ve_tui.py).
# Trai: Khoi va bon mon dang deo. Giua: luoi o. Phai: the chi tiet tren giay do.
var game

const NGUOI := Rect2(6, 32, 120, 232)
const GIUA := Rect2(130, 32, 188, 232)
const THE := Rect2(322, 32, 152, 232)
const MUC := [Color("#5a4030"), Color("#5c4a3c"), Color("#23702c"), Color("#6a2fa8"), Color("#96590a"), Color("#b01e14")]      # mau cap viet tren giay
const DAM := Color("#3a241a")                # chu tren giay
const NHAT := Color("#7a5c3e")
const TREN := Color("#1f7a2c")               # hon
const DUOI := Color("#b0281e")               # kem
const LOC := [["", "Tất cả", "i_gui"], ["vu", "Vũ khí", "vp_riu2"], ["ao", "Áo", "vp_ao3"], ["bua", "Bùa", "vp_da3"], ["nhan", "Nhẫn", "vp_dong3n"], ["an", "Đồ ăn", "vp_com1"], ["da", "Đá khảm", "da_hoa2"], ["vl", "Nguyên liệu", "vl_go"]]
const XEP := ["Cấp", "Mạnh", "Loại", "Tên"]
const SO := {"cong": ["Sát thương", "%"], "mau": ["Máu", ""], "do": ["Giảm đòn", "%"], "toc": ["Chạy nhanh", "%"], "hoi": ["Hồi chiêu", "%"], "khi": ["Nạp Khí", "%"], "chi": ["Chí mạng", "%"], "goi": ["Gọi bạn", "%"], "an": ["Ăn hồi máu", ""], "lan": ["Số phần", ""]}
const CHO_O := {"vu": Vector2(13, 88), "ao": Vector2(13, 120), "an": Vector2(13, 152), "bua": Vector2(95, 88), "nhan": Vector2(95, 120), "nhan2": Vector2(95, 152)}

var kieu := "do"            # do | kham | che | bo
var loc := ""
var xep := 0
var chon := {"loai": "do", "id": "riu1"}
var da := ""                # vien da dang chon o the kham
var sure := 0               # dang hoi lai truoc khi va do cap nay
var moi := {}               # mon vua co, chua xem
var cuon := {}              # cho dang cuon cua tung the
var man: Man
var luoi: Luoi
var keo: Keo                # khung chu cuon duoc trong the
var _kieu_nut := {}
var _cu := 0                # suc truoc khi doi do, de so nhay
var _nhay := 0.0

func hinh_chinh() -> String:             # ten hinh nhan vat dang choi
	var nv = game.get("nv")
	return nv.hinh() if nv != null and nv.has_method("hinh") else "khoi"

# ---------- so sanh ----------
func so_cua(id: String) -> Dictionary:   # chi so mot mon, tinh ca da dang kham
	var s: Dictionary = game.kho.so(id)
	for x in game.st["kham"].get(id, []):
		var d: Dictionary = game.nang.DA[String(x).left(-1)]
		s[d["so"]] = s.get(d["so"], 0.0) + float(d["v"][int(String(x).right(1))])
	return s

func diem(id: String) -> float:          # cung he so voi pl.suc()
	if id == "":
		return 0.0
	var s := so_cua(id)
	var t := 0.0
	for k in s:
		t += s[k] * float({"cong": 0.6, "mau": 0.35, "do": 0.6, "an": 0.25, "lan": 2.0}.get(k, 0.3))
	return t + 5.0 * game.DO.phep(id).size() + 2.0 * game.DO.all[id]["he"].size()

func manh_nhat() -> Dictionary:          # o -> mon manh nhat dang co
	var out := {}
	for o in ["vu", "ao", "bua", "an"]:
		var tot: String = game.st["wear"][o]
		for id in game.st["items"]:
			if game.DO.all[id]["o"] == o and diem(id) > diem(tot) + 0.01:
				tot = id
		if tot != game.st["wear"][o]:
			out[o] = tot
	var nh: Array = game.st["items"].keys().filter(func(k: String) -> bool: return game.DO.all[k]["o"] == "nhan")
	nh.sort_custom(func(a: String, b: String) -> bool: return diem(a) > diem(b) if absf(diem(a) - diem(b)) > 0.01 else a < b)
	nh = nh.slice(0, 2)                      # hai chiec nhan manh nhat, moi chiec mot tay
	var w: Dictionary = game.st["wear"]
	for o in ["nhan", "nhan2"]:
		if nh.has(w[o]):
			nh.erase(w[o])
	for o in ["nhan", "nhan2"]:
		if not nh.is_empty() and diem(nh[0]) > diem(w[o]) + 0.01:
			out[o] = nh.pop_front()
	return out

func deo_manh_nhat() -> int:
	var m := manh_nhat()
	_cu = game.pl.suc()
	for o in m:
		game.tien.deo(m[o])
	if not m.is_empty():
		_nhay = 1.6
		game.sfx("goi")
		chon = {"loai": "do", "id": m.values()[0]}
	dung()
	return m.size()

# ---------- mo, dong ----------
func mo() -> void:
	man = Man.new()
	man.tui = self
	man.size = Vector2(480, 270)
	man.mouse_filter = Control.MOUSE_FILTER_STOP
	man.modulate.a = 0.0
	game.overlay = man
	game.ui.add_child(man)
	loc = ""
	_nhay = 0.0
	game.create_tween().tween_property(man, "modulate:a", 1.0, 0.12)

func xem_do(id: String, hoi: int) -> void:
	kieu = "do"
	chon = {"loai": "do", "id": id if id != "" else game.st["wear"]["vu"]}
	if loc in ["da", "vl"] or loc != "" and id != "" and game.DO.all[id]["o"] != loc:
		loc = ""
	sure = hoi
	dung()

func xem_kham(id: String, s: String) -> void:
	kieu = "kham"
	chon = {"loai": "do", "id": id if id != "" else game.st["wear"]["vu"]}
	da = s
	dung()

func xem_che(id: String) -> void:
	kieu = "che"
	var ids := _ds_che()
	if id == "":
		id = ids[0]
		for k in ids:
			if game.nang.du(k):
				id = k
	chon = {"loai": "do", "id": id}
	dung()

# ---------- danh sach ----------
func _ds_che() -> Array:
	var ids: Array = game.DO.goc.keys().filter(func(k: String) -> bool: return game.DO.all[k]["cap"] in [2, 3, 4] and game.DO.all[k]["o"] != "an")
	ids.sort_custom(func(a: String, b: String) -> bool:
		var x: Dictionary = game.DO.all[a]
		var y: Dictionary = game.DO.all[b]
		return x["cap"] < y["cap"] if x["cap"] != y["cap"] else game.DO.O.find(x["o"]) < game.DO.O.find(y["o"]))
	return ids

func _ds_do(o: String) -> Array:
	var ids: Array = game.st["items"].keys().filter(func(k: String) -> bool: return (o == "" or game.DO.all[k]["o"] == o) and not (kieu == "kham" and game.DO.all[k]["o"] == "an"))
	ids.sort_custom(func(a: String, b: String) -> bool:
		var x: Dictionary = game.DO.all[a]
		var y: Dictionary = game.DO.all[b]
		var ox: int = game.DO.O.find(x["o"])
		var oy: int = game.DO.O.find(y["o"])
		if kieu == "kham" and game.nang.deo(a) != game.nang.deo(b):
			return game.nang.deo(a)
		if xep == 1 and absf(diem(a) - diem(b)) > 0.01:
			return diem(a) > diem(b)
		if xep == 2 and ox != oy:
			return ox < oy
		if xep == 3:
			return x["ten"].naturalnocasecmp_to(y["ten"]) < 0
		if x["cap"] != y["cap"]:
			return x["cap"] > y["cap"]
		return ox < oy if ox != oy else a < b)
	return ids

func ds_o() -> Array:
	var out: Array = []
	if kieu == "che":
		for id in _ds_che():
			out.append({"loai": "do", "id": id})
		return out
	if kieu == "kham" or not loc in ["da", "vl"]:
		for id in _ds_do("" if kieu == "kham" else loc):
			out.append({"loai": "do", "id": id})
	if kieu == "do" and loc in ["", "da"]:
		for b in [3, 2, 1]:
			for m in game.nang.DA:
				if game.nang.n("da", m + str(b)) > 0:
					out.append({"loai": "da", "id": m + str(b)})
	if kieu == "do" and loc in ["", "vl"]:
		for k in game.nang.VL:
			if game.nang.n("vl", k) > 0:
				out.append({"loai": "vl", "id": k})
		for m in game.VO.ORDER:
			if game.nang.n("trang", m) > 0:
				out.append({"loai": "trang", "id": m})
	return out

# ---------- dung man ----------
func _hop(n: String) -> StyleBoxTexture:
	if not _kieu_nut.has(n):
		var s := StyleBoxTexture.new()
		s.texture = game.art.spr["tui_n_" + n]["tex"]
		for k in 4:
			s.set_texture_margin(k, 6.0)
			s.set_content_margin(k, 2.0)
		_kieu_nut[n] = s
	return _kieu_nut[n]

func nut(cha: Node, chu: String, r: Rect2, loai: String, cb: Callable, duoc := true, co := 9) -> Button:
	var b := Button.new()
	b.text = chu
	b.position = r.position
	b.custom_minimum_size = r.size
	b.focus_mode = Control.FOCUS_NONE
	b.disabled = not duoc
	b.add_theme_font_size_override("font_size", co)
	var nhan: String = {"do": "doan", "go": "goan", "tab": "tabon", "tabon": "tabon"}[loai]
	b.add_theme_stylebox_override("normal", _hop(loai))
	b.add_theme_stylebox_override("hover", _hop(loai))
	b.add_theme_stylebox_override("pressed", _hop(nhan))
	b.add_theme_stylebox_override("disabled", _hop("mo"))
	var c := Color("#3a1c0c") if loai == "tabon" else (Color("#d8bc90") if loai == "tab" else Color("#fff0cc"))
	for k in ["font_color", "font_hover_color"]:
		b.add_theme_color_override(k, c)
	b.add_theme_color_override("font_pressed_color", Color("#ffe9a8") if loai != "tab" else Color("#3a1c0c"))
	b.add_theme_color_override("font_disabled_color", Color("#8a786a"))
	if loai != "tabon":
		b.add_theme_color_override("font_outline_color", Color("#1c0f0c"))
		b.add_theme_constant_override("outline_size", 2)
	b.pressed.connect(cb)
	cha.add_child(b)
	b.size = r.size
	return b

func nhan(cha: Node, chu: String, p: Vector2, rong: float, co: int, col: Color, giua := false) -> Label:
	var l := Label.new()
	l.text = chu
	l.position = p
	l.add_theme_font_size_override("font_size", co)
	l.add_theme_color_override("font_color", col)
	l.add_theme_constant_override("line_spacing", -1)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if rong > 0.0:
		l.custom_minimum_size.x = rong
		l.size.x = rong
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if giua:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cha.add_child(l)
	if rong > 0.0:
		l.size = Vector2(rong, 0)
	return l

func dung() -> void:
	if man == null or not is_instance_valid(man) or game.overlay != man:
		return
	for c in man.get_children():
		man.remove_child(c)
		c.queue_free()
	if chon["loai"] == "do":
		moi.erase(chon["id"])
	var x := 7.0
	for t in [["do", "Túi đồ"], ["bo", "Bộ đồ"], ["kham", "Khảm đá"], ["che", "Chế tạo"]]:
		var k: String = t[0]
		nut(man, t[1], Rect2(x, 4, 55, 21), "tabon" if kieu == k else "tab", func() -> void: _sang(k), true, 9)
		x += 57.0
	nut(man, "Trợ Thủ", Rect2(x, 4, 55, 21), "tab", func() -> void:
		game._close_overlay()
		game._open_book(), true, 9)
	nut(man, "Đóng", Rect2(424, 4, 48, 21), "do", func() -> void: game._close_overlay(), true, 10)
	for o in game.DO.O:                      # sau o dang deo
		var id: String = game.st["wear"][o]
		var b := O.new()
		b.tui = self
		b.x = {"loai": "do", "id": id} if id != "" else {}
		b.position = CHO_O[o]
		b.size = Vector2(24, 24)
		b.deo = true
		b.bam = func() -> void:
			if id != "":
				chon = {"loai": "do", "id": id}
				sure = 0
				if kieu in ["che", "bo"]:
					kieu = "do"
				dung()
		man.add_child(b)
	luoi = Luoi.new()
	luoi.tui = self
	luoi.ds = ds_o()
	man.add_child(luoi)
	match kieu:
		"do": _giua_do()
		"kham":
			_dat_luoi(56.0, 258.0)
		"che": _giua_che()
		"bo": _giua_bo()
	luoi.y = clampf(cuon.get(kieu + loc, 0.0), 0.0, luoi.het())
	match kieu:
		"do":
			if sure > 0:
				_the_va()
			elif chon["loai"] == "do":
				_the_do()
			else:
				_the_vat()
		"kham": _the_kham()
		"che": _the_che()
		"bo": _the_bo()
	nut(man, "Đeo đồ mạnh nhất", Rect2(13, 235, 106, 22), "do", func() -> void: deo_manh_nhat(), not manh_nhat().is_empty())

func _sang(k: String) -> void:
	sure = 0
	match k:
		"do": xem_do(chon["id"] if chon["loai"] == "do" and game.st["items"].has(chon["id"]) else "", 0)
		"kham": xem_kham(chon["id"] if chon["loai"] == "do" and game.st["items"].has(chon["id"]) else "", chon["id"] if chon["loai"] == "da" else "")
		"che": xem_che("")
		"bo":
			kieu = "bo"
			dung()

func _dat_luoi(tu: float, toi: float) -> void:
	luoi.position = Vector2(137, tu)
	luoi.size = Vector2(176, toi - tu)

func cham_o(x: Dictionary) -> void:          # bam mot o trong luoi
	game.sfx("nhat_vl")
	match kieu:
		"kham": xem_kham(x["id"], da)
		"che": xem_che(x["id"])
		_:
			chon = x.duplicate()
			sure = 0
			dung()

func _giua_do() -> void:
	for i in LOC.size():
		var k: String = LOC[i][0]
		var b := nut(man, "", Rect2(136 + i * 22.3, 37, 21, 23), "tabon" if loc == k else "tab", func() -> void:
			loc = k
			dung())
		var t := TextureRect.new()
		t.texture = game.art.spr[LOC[i][2]]["tex"]
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.position = Vector2(2, 3)
		t.size = Vector2(17, 17)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(t)
	var ten: String = LOC.filter(func(x: Array) -> bool: return x[0] == loc)[0][1]
	nhan(man, "%s (%d)" % [ten, luoi.ds.size()], Vector2(139, 64), 0, 9, Color("#f0cf82"))
	nut(man, "Xếp: " + XEP[xep], Rect2(248, 62, 64, 17), "go", func() -> void:
		xep = (xep + 1) % XEP.size()
		cuon.clear()
		dung(), true, 8)
	if loc in ["da", "vl"]:
		_dat_luoi(82.0, 258.0)
		return
	_dat_luoi(82.0, 235.0)
	for cap in [1, 2, 3]:                    # va do: muoi mon cung cap va nguyen lieu lay mot mon cap tren
		var k: int = cap
		var n: int = game.spare(k).size()
		var b := nut(man, "Vá ra %s" % game.DO.CAP[k + 1], Rect2(136 + (cap - 1) * 59.5, 239, 57, 20), "go", func() -> void:
			sure = k
			dung(), n >= 1, 9)
		b.add_theme_color_override("font_color", game.DO.MAU[k + 1])

func _giua_che() -> void:
	var i := 0
	for k in game.nang.VL_CHE:
		var b := O.new()
		b.tui = self
		b.x = {"loai": "vl", "id": k}
		b.position = Vector2(137 + i * 35.4, 38)
		b.size = Vector2(32, 32)
		b.luon = true
		b.bam = func() -> void:
			kieu = "do"
			loc = "vl"
			chon = {"loai": "vl", "id": k}
			dung()
		man.add_child(b)
		i += 1
	_dat_luoi(76.0, 234.0)
	var n: int = game.nang.cau_con()
	nut(man, "%d Câu Kể → 1 Hồn Chuyện (có %d)" % [game.nang.DOI_CAU, n], Rect2(137, 238, 174, 21), "go", func() -> void:
		game.nang.doi_cau()
		dung(), n >= game.nang.DOI_CAU, 9)

# ---------- the ben phai ----------
func _dau_the(ten: String, phu: String, col: Color) -> void:
	var l := nhan(man, ten, Vector2(375, 40), 92, 11, col)
	l.add_theme_constant_override("line_spacing", -3)
	var hai: bool = game.font.get_string_size(ten, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x > 92.0
	nhan(man, phu, Vector2(375, 67 if hai else 55), 0, 8, NHAT)

func _cuon_the(tu: float, toi: float) -> VBoxContainer:
	var c := Keo.new()
	c.position = Vector2(330, tu)
	c.size = Vector2(139, toi - tu)
	c.custom_minimum_size = c.size
	c.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	c.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.custom_minimum_size.x = 136
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(v)
	man.add_child(c)
	keo = c
	return v

func _doan(v: Control, s: String, col := DAM, co := 8) -> Label:
	return nhan(v, s, Vector2.ZERO, 136, co, col)

func _the_do() -> void:
	var id: String = chon["id"]
	var d: Dictionary = game.DO.all[id]
	var cho: String = game.kho.cho_deo(id)
	var cur: String = game.st["wear"][cho]
	var an: bool = d["o"] == "an"
	_dau_the(_ten(id), "%s · %s" % [game.DO.CAP[d["cap"]], game.DO.TEN_O[d["o"]]], MUC[d["cap"]])
	var v := _cuon_the(86, 226)
	var a := so_cua(id)
	var b: Dictionary = so_cua(cur) if cur != "" else {}
	var h := Hang.new()                      # suc manh ca mon
	h.dat(self, "Sức mạnh", str(roundi(diem(id))), roundi(diem(id)) - roundi(diem(cur)) if cur != id else 0, true)
	v.add_child(h)
	for k in SO:
		if a.has(k) or b.has(k):
			var r := Hang.new()
			r.dat(self, SO[k][0], ("+%d%s" if k != "an" and k != "lan" else "%d%s") % [int(a[k]), SO[k][1]] if a.has(k) else "không", int(a.get(k, 0.0)) - int(b.get(k, 0.0)) if cur != id else 0, false)
			v.add_child(r)
	if cur != id and cur != "":
		_doan(v, "So với %s đang đeo" % game.DO.all[cur]["ten"], NHAT)
	_loi_rieng(v, id)
	if game.nang.tich(id) != "":
		_doan(v, "◆ " + game.nang.tich(id) + ".", Color("#a03c18"))
	elif game.arena.hu.DO_VAT.has(d["gid"]):
		_doan(v, "◆ " + game.arena.hu.DO_VAT[d["gid"]] + ".", Color("#a03c18"))
	var lo: int = game.nang.LO[d["cap"]]
	var co: Array = game.st["kham"].get(id, [])
	if an:
		_doan(v, "Đồ tiêu hao: còn %d phần. Ăn một miếng là mất một phần. Nấu thêm ở Bảo Hoàng Thiên." % int(game.st["items"].get(id, 0)), NHAT)
	else:
		_doan(v, "Lỗ khảm: %d/%d%s" % [co.size(), lo, "" if co.is_empty() else " (" + ", ".join(co.map(func(x: String) -> String: return game.nang.ten_cua("da", x))) + ")"], NHAT)
	_doan(v, "“" + d["goc"] + ".”", NHAT)
	var co_do: bool = int(game.st["items"].get(id, 0)) > 0
	if cur == id:
		nut(man, "Đang đeo", Rect2(330, 236, 52, 21), "do", func() -> void: pass, false)
	else:
		nut(man, "Đeo", Rect2(330, 236, 52, 21), "do", func() -> void:
			_cu = game.pl.suc()
			game.tien.deo(id)      # da kham theo sang mon moi
			_nhay = 1.6
			game.sfx("nhat")
			dung(), co_do, 11)
	nut(man, "Khảm", Rect2(384, 236, 40, 21), "go", func() -> void: xem_kham(id, ""), co_do and not an)
	nut(man, "Vá", Rect2(426, 236, 40, 21), "go", func() -> void:
		sure = d["cap"]
		dung(), d["cap"] < 4 and not an)

func _the_vat() -> void:                     # da, vat lieu, bi kip
	var id: String = chon["id"]
	var n: int = game.nang.n(chon["loai"], id)
	var ten: String = game.nang.ten_cua(chon["loai"], id)
	match chon["loai"]:
		"da":
			var d: Dictionary = game.nang.DA[id.left(-1)]
			_dau_the(ten, "Hệ %s · có %d viên" % [d["he"], n], DAM)
			var v := _cuon_the(86, 226)
			_doan(v, game.nang.loi_da(id), TREN, 10)
			for b in [1, 2, 3, 4]:
				_doan(v, "%s %s: %s" % ["▸" if str(b) == id.right(1) else "  ", game.nang.BAC_DA[b], game.DO.CHI_SO[d["so"]] % d["v"][b]], DAM if str(b) == id.right(1) else NHAT)
			_doan(v, "Mỗi món nhận một viên mỗi màu. Gỡ ra không mất đá. Đeo đủ năm màu: sát thương +8%, máu +15.", NHAT)
			_doan(v, "Quái hệ %s hay rơi đá này." % d["he"], NHAT)
			if id.right(1) != "4":
				_doan(v, game.nang.ghep_loi(id) + ("\nĐang có %d lõi. Ghép chắc ở Tiệm Đá." % game.nang.n("vl", "loi") if id.right(1) == "3" else "\nGhép chắc ở Tiệm Đá."), NHAT)
			nut(man, "Khảm vào đồ", Rect2(330, 236, 66, 21), "do", func() -> void: xem_kham("", id), n > 0)
			nut(man, "Bậc cao nhất" if id.right(1) == "4" else "Ghép liều %d%%" % game.nang.co_ghep(id), Rect2(399, 236, 67, 21), "go", func() -> void:
				var got: String = game.nang.ghep(id)
				if got == "vo":
					game.tu.bao("Đá vỡ mất rồi, còn lại một viên.", 3.0)
				elif got != "":
					chon = {"loai": "da", "id": got}
				dung(), game.nang.ghep_duoc(id) > 0)
		"vl":
			_dau_the(ten, "Nguyên liệu · có %d" % n, DAM)
			var v := _cuon_the(86, 226)
			var dung_: Array = ["vu", "ao", "bua", "nhan"].filter(func(o: String) -> bool: return game.nang.CAN[o].has(id)).map(func(o: String) -> String: return String(game.DO.TEN_O[o]).to_lower())
			if game.kho.NL.has(id):
				_doan(v, game.kho.LOI_NL[id], DAM, 9)
				return
			_doan(v, "Dùng chế đồ Quý và đồ Thần." if id == "hon" else "Dùng chế %s." % ", ".join(dung_), DAM, 9)
			if id == "hon":
				_doan(v, "Rơi từ boss và việc săn. Đổi được bằng Câu Kể ở thẻ Chế tạo.", NHAT)
			else:
				var quai: Array = game.nang.TU.get(id, []).filter(func(k: String) -> bool: return game.arena.FOES.has(k)).slice(0, 5).map(func(k: String) -> String: return game.arena.FOES[k]["name"])
				_doan(v, "Hay rơi từ: %s…" % ", ".join(quai) if not quai.is_empty() else "Hay rơi từ thú rừng và chim.", NHAT)
			nut(man, "Đi chế đồ", Rect2(330, 236, 136, 21), "do", func() -> void: xem_che(""))
		"trang":
			_dau_the(ten, "Bí kíp · có %d trang" % n, DAM)
			var v := _cuon_the(86, 226)
			var b: int = game.nang.bac(id)
			_doan(v, "Đang ở bậc %s." % game.nang.BAC[b], DAM, 9)
			_doan(v, "Lên %s cần %d trang." % [game.nang.BAC[b + 1], game.nang.TRANG[b]] if b < 3 else "Đã tới bậc cao nhất.", NHAT)
			nut(man, "Mở bảng võ", Rect2(330, 236, 136, 21), "do", func() -> void:
				game._close_overlay()
				game._open_vo())

func _ten(id: String) -> String:             # ten mon goc kem cap dap
	var n: int = game.kho.cap_dap(id)
	return game.DO.goc[game.DO.gid(id)]["ten"] + (" +%d" % n if n > 0 else "")

func _so_goc() -> int:                       # da tung co bao nhieu mon khac nhau trong gui
	var s := {}
	for k in game.st["items"]:
		s[game.DO.gid(k)] = true
	return s.size()

func _loi_rieng(v: Control, id: String) -> void:      # loai vu khi, he, phep rieng
	var d: Dictionary = game.DO.all[id]
	var kv: String = game.phep.KIEU.get(d["hinh"], {}).get("loi", "")
	if kv != "":
		_doan(v, kv + ".", NHAT)
	for h in d["he"]:
		_doan(v, "● Hệ %s: đánh quái hệ %s đau thêm %d%%." % [game.DO.HE[h], game.DO.HE[game.kho.KHAC[h]], int(game.kho.PHAN_HE[d["cap"]])], Color(game.DO.HE_MAU[h]).darkened(0.55))
	for p in game.DO.phep(id):
		_doan(v, "★ " + game.DO.RIENG[p] + ".", MUC[maxi(4, d["cap"])])

func _the_va() -> void:                      # hoi lai truoc khi mat muoi mon
	var du: Array = game.spare(sure)
	var ds: Array = du.slice(0, game.kho.VA_CAN)
	nhan(man, "Vá ra đồ %s" % game.DO.CAP[sure + 1], Vector2(330, 41), 136, 12, MUC[sure + 1], true)
	nhan(man, "Cần %d món %s, đang dư %d. Các món này sẽ mất:" % [game.kho.VA_CAN, game.DO.CAP[sure], du.size()], Vector2(330, 58), 136, 8, NHAT, true)
	for i in game.kho.VA_CAN:
		var b := O.new()
		b.tui = self
		b.x = {"loai": "do", "id": ds[i]} if i < ds.size() else {}
		b.position = Vector2(332 + (i % 5) * 27, 82 + i / 5 * 27)
		b.size = Vector2(26, 26)
		man.add_child(b)
	var y := 140.0
	for x in game.kho.GIA_VA[sure]:
		var h := Hang.new()
		var co: int = game.nang.n("vl", x[0])
		h.dat(self, game.nang.VL[x[0]], "%d/%d" % [co, x[1]], 0, false, "vl_" + x[0], TREN if co >= x[1] else DUOI)
		h.position = Vector2(332, y)
		h.size = Vector2(136, 18)
		man.add_child(h)
		y += 20.0
	nhan(man, "Món có hệ, đã đập hoặc nằm trong Bộ đồ được giữ lại. Đá khảm trên món mất đi trở về gùi.", Vector2(330, 184), 136, 8, NHAT, true)
	nut(man, "Vá luôn", Rect2(330, 236, 80, 21), "do", func() -> void:
		var got: String = game.merge_up(sure)
		sure = 0
		if got != "":
			chon = {"loai": "do", "id": got}
		dung(), game.kho.du_va(sure), 10)
	nut(man, "Thôi", Rect2(414, 236, 52, 21), "go", func() -> void:
		sure = 0
		dung())

# ---------- the Bo do: nam bo luu san, bam mot cai doi het ----------
var bo_chon := 0

func _giua_bo() -> void:
	luoi.visible = false
	luoi.ds = []
	for i in game.kho.SO_BO:
		var k: int = i
		var b: Dictionary = game.kho.bo(i)
		var y: float = 38.0 + i * 43.0
		var co: bool = not b.is_empty() and not b["wear"].is_empty()
		nut(man, (b["ten"] if not b.is_empty() else "Bộ %d (trống)" % (i + 1)), Rect2(136, y, 118, 16), "tabon" if bo_chon == i else "tab", func() -> void:
			bo_chon = k
			dung(), true, 8)
		nut(man, "Đang mặc" if game.kho.dang_mac(i) else "Mặc", Rect2(257, y, 56, 16), "do", func() -> void:
			_mac_bo(k), co and not game.kho.dang_mac(i), 8)
		var j := 0
		for o in game.DO.O_HE:
			var q := O.new()
			q.tui = self
			q.x = {"loai": "do", "id": b["wear"][o]} if co and b["wear"].get(o, "") != "" else {}
			q.position = Vector2(138 + j * 25, y + 17)
			q.size = Vector2(23, 23)
			q.bam = func() -> void:
				bo_chon = k
				dung()
			man.add_child(q)
			j += 1

func _mac_bo(i: int) -> void:
	_cu = game.pl.suc()
	if game.kho.mac_bo(i) >= 0:
		_nhay = 1.6
	bo_chon = i
	dung()

func _the_bo() -> void:
	var i := bo_chon
	var b: Dictionary = game.kho.bo(i)
	var co: bool = not b.is_empty() and not b["wear"].is_empty()
	nhan(man, b["ten"] if not b.is_empty() else "Bộ %d" % (i + 1), Vector2(330, 40), 136, 12, DAM, true)
	if not b.is_empty():
		var e := LineEdit.new()              # dat ten bo do
		e.text = b["ten"]
		e.max_length = 16
		e.position = Vector2(330, 58)
		e.custom_minimum_size = Vector2(136, 18)
		e.add_theme_font_size_override("font_size", 9)
		e.placeholder_text = "Đặt tên bộ đồ"
		e.text_changed.connect(func(s: String) -> void:
			if s.strip_edges() != "":
				b["ten"] = s.strip_edges())
		e.text_submitted.connect(func(_s: String) -> void:
			game._save()
			dung())
		e.focus_exited.connect(func() -> void: game._save())
		man.add_child(e)
		e.size = Vector2(136, 18)
	var v := _cuon_the(82, 230)
	if not co:
		_doan(v, "Bộ này còn trống. Đeo đồ vừa ý rồi bấm Lưu bộ đang mặc.", DAM, 9)
		_doan(v, "Ví dụ: một bộ đánh boss Hỏa, một bộ đi săn cho nhanh, một bộ đứng đỡ đòn. Đồ ăn không tính vào bộ.", NHAT)
	else:
		for o in game.DO.O_HE:
			var id: String = b["wear"].get(o, "")
			var mat: bool = id != "" and not game.st["items"].has(id)
			_doan(v, "%s: %s%s" % [game.DO.TEN_O[o], _ten(id) if id != "" else "trống", " (không còn)" if mat else ""], DUOI if mat else (MUC[game.DO.all[id]["cap"]] if id != "" else NHAT), 8)
		var d: Dictionary = game.kho.dem_he(b["wear"])
		for h in d:
			_doan(v, "● Hệ %s: %d/5 món%s" % [game.DO.HE[h], d[h], ". " + game.kho.LOI_BO[h] + "." if d[h] >= 5 else ""], Color(game.DO.HE_MAU[h]).darkened(0.55))
		if not d.values().any(func(n: int) -> bool: return n >= 5):
			_doan(v, "Đủ năm món cùng một hệ thì có hào quang quanh người.", NHAT)
	nut(man, "Lưu bộ đang mặc", Rect2(330, 236, 136, 21), "do", func() -> void:
		game.kho.luu_bo(i)
		dung())

func _the_kham() -> void:
	var id: String = chon["id"]
	var d: Dictionary = game.DO.all[id]
	var nang = game.nang
	nhan(man, "Chọn món để khảm", Vector2(139, 38), 0, 9, Color("#f0cf82"))
	nhan(man, "Đủ năm màu: %d/5" % nang.du_mau(), Vector2(229, 38), 0, 9, Color("#8fe08f") if nang.du_mau() == 5 else Color("#c8a878"))
	_dau_the(_ten(id), "%d lỗ khảm" % nang.LO[d["cap"]], MUC[d["cap"]])
	var lo: Array = game.st["kham"].get(id, [])
	for i in nang.LO[d["cap"]]:              # cac lo tren mon do; bam vien da de go
		var j: int = i
		var b := O.new()
		b.tui = self
		b.x = {"loai": "da", "id": lo[i]} if i < lo.size() else {}
		b.lo = true
		b.position = Vector2(332 + i * 34, 85)
		b.size = Vector2(30, 30)
		b.bam = func() -> void:
			if j < lo.size():
				nang.go(id, j)
				xem_kham(id, da)
		man.add_child(b)
	if not lo.is_empty():
		nhan(man, "Bấm đá\nđể gỡ", Vector2(434, 88), 0, 8, NHAT)
	var k := 0
	for b in [1, 2, 3]:                      # bang da: nam mau, ba bac
		for m in nang.DA:
			var x: String = m + str(b)
			var o := O.new()
			o.tui = self
			o.x = {"loai": "da", "id": x}
			o.luon = true
			o.chon = x == da
			o.position = Vector2(331 + (k % 5) * 27.4, 120 + k / 5 * 27)
			o.size = Vector2(26, 26)
			o.bam = func() -> void: xem_kham(id, x)
			man.add_child(o)
			k += 1
	if da == "":
		nhan(man, "Chọn một viên đá. Mỗi món nhận một viên mỗi màu, gỡ ra không mất đá.", Vector2(330, 203), 137, 8, NHAT)
		return
	var no: String = nang.sao_khong(id, da)
	nhan(man, "%s: %s" % [nang.ten_cua("da", da), nang.loi_da(da)], Vector2(330, 202), 137, 8, DAM)
	if no != "":
		nhan(man, no + ".", Vector2(330, 222), 137, 8, DUOI)
	nut(man, "Khảm vào", Rect2(330, 236, 62, 21), "do", func() -> void:
		nang.kham(id, da)
		xem_kham(id, da), no == "")
	var cao: bool = da.right(1) == "4"
	nut(man, "Bậc cao nhất" if cao else "Ghép liều %d%%" % nang.co_ghep(da), Rect2(394, 236, 73, 21), "go", func() -> void:
		var got: String = nang.ghep(da)
		xem_kham(id, da if got in ["", "vo"] else got), nang.ghep_duoc(da) > 0, 8)

func _the_che() -> void:
	var id: String = chon["id"]
	var d: Dictionary = game.DO.all[id]
	_dau_the(d["ten"], "%s · %s · có %d" % [game.DO.CAP[d["cap"]], game.DO.TEN_O[d["o"]], int(game.st["items"].get(id, 0))], MUC[d["cap"]])
	var v := _cuon_the(86, 226)
	for x in game.nang.gia(id):
		var h := Hang.new()
		var co: int = game.nang.n("vl", x[0])
		h.dat(self, game.nang.VL[x[0]], "%d/%d" % [co, x[1]], 0, false, "vl_" + x[0], TREN if co >= x[1] else DUOI)
		v.add_child(h)
	if d["cap"] == 4:
		var p: String = game.nang.phoi(id)
		_doan(v, "Phôi: " + (game.DO.all[p]["ten"] if p != "" else "cần một món Quý cùng loại, không đang đeo") + ".", TREN if p != "" else DUOI)
	_doan(v, " · ".join(game.DO.lines(id)), DAM)
	_loi_rieng(v, id)
	if game.nang.tich(id) != "":
		_doan(v, "◆ " + game.nang.tich(id) + ".", Color("#a03c18"))
	_doan(v, "“" + d["goc"] + ".”", NHAT)
	nut(man, "Chế tạo", Rect2(330, 236, 136, 21), "do", func() -> void:
		game.nang.che(id)
		dung(), game.nang.du(id), 11)

# cho bai thu: chu nao tran khoi o hoac de len nhau; "" la on
func loi_bo_cuc() -> String:
	var ds: Array = []
	for c in man.get_children():
		if c.is_queued_for_deletion() or c is Luoi or not c.visible:
			continue
		var r := Rect2(c.position, c.size)
		if c is Label and c.autowrap_mode == TextServer.AUTOWRAP_OFF:
			r.size = c.get_minimum_size()
		var ten: String = c.text if c is Label or c is Button else c.get_class()
		if c is Button and c.get_minimum_size().x > c.custom_minimum_size.x + 0.5 or not (Rect2(0, 0, 480, 270).encloses(r) and (r.position.y < 30.0 or [NGUOI, GIUA, THE].any(func(q: Rect2) -> bool: return q.grow(-3).encloses(r)))):
			return "tran: %s %s" % [ten, r]
		for x in ds:
			if x[0].grow(-1.5).intersects(r.grow(-1.5)):
				return "de nhau: %s | %s" % [x[1], ten]
		ds.append([r, ten])
	return ""

# ---------- ve ----------
func hinh(x: Dictionary) -> String:
	return "vp_" + x["id"] if x["loai"] == "do" else game.nang.hinh(x["loai"], x["id"])

func chu(c: CanvasItem, p: Vector2, s: String, co: int, col: Color, giua := false, vien := 3) -> void:
	if giua:
		p.x -= game.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, co).x / 2.0
	p = p.round()
	if vien > 0:
		c.draw_string_outline(game.font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, co, vien, Color("#1a0e0c"))
	c.draw_string(game.font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, co, col)

# mot o vat; r nho hon 32 thi thu ca khung
func ve_o(c: CanvasItem, r: Rect2, x: Dictionary, dang := false, mo := false) -> void:
	var cap := 0
	if not x.is_empty():
		cap = game.DO.all[x["id"]]["cap"] if x["loai"] == "do" else (int(String(x["id"]).right(1)) + 1 if x["loai"] == "da" else (3 if x["id"] == "hon" else 1))
	var al := 0.4 if mo else 1.0
	c.draw_texture_rect_region(game.art.spr["tui_o"]["tex"], r, Rect2(32 * mini(cap, game.art.spr["tui_o"]["tex"].get_width() / 32 - 1), 0, 32, 32), Color(al, al, al) if mo else Color.WHITE)
	if x.is_empty():
		return
	var t: Texture2D = game.art.spr[hinh(x)]["tex"]
	var k := minf(1.0, (r.size.x - 4.0) / 22.0)
	var o := t.get_size() * k
	c.draw_texture_rect(t, Rect2((r.get_center() - o / 2.0).round() + Vector2(1, 1), o), false, Color(0, 0, 0, 0.45 * al))
	c.draw_texture_rect(t, Rect2((r.get_center() - o / 2.0).round(), o), false, Color(1, 1, 1, al))
	if cap >= 4 and not mo:                  # do Than: mot dom sang chay quanh vien
		var u := fposmod(game.clock * 0.35 + r.position.x * 0.013 + r.position.y * 0.021, 1.0) * 4.0
		var q: Vector2 = [Vector2(u, 0), Vector2(1, u - 1.0), Vector2(3.0 - u, 1), Vector2(0, 4.0 - u)][mini(3, int(u))]
		var p := r.position + Vector2(1, 1) + q * (r.size - Vector2(2, 2))
		c.draw_circle(p, 2.5, Color(1, 0.95, 0.6, 0.5))
		c.draw_circle(p, 1.2, Color(1, 1, 0.92))
	if dang:
		var g := 1.0 + sin(game.clock * 6.0) * 0.8
		var e := r.grow(g)
		for s in [[e.position, 1, 1], [Vector2(e.end.x, e.position.y), -1, 1], [Vector2(e.position.x, e.end.y), 1, -1], [e.end, -1, -1]]:
			c.draw_line(s[0], s[0] + Vector2(9 * s[1], 0), Color("#fffbe0"), 2.0)
			c.draw_line(s[0], s[0] + Vector2(0, 9 * s[2]), Color("#fffbe0"), 2.0)

func ve_dau(c: CanvasItem, r: Rect2, x: Dictionary) -> void:      # so luong, mui ten, da kham, dang deo, mon moi
	var n: int = int(game.st["items"].get(x["id"], 0)) if x["loai"] == "do" else game.nang.n(x["loai"], x["id"])
	if n > 1 or x["loai"] != "do":
		var s := str(n)
		chu(c, Vector2(r.end.x - 3.0 - game.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x, r.end.y - 3.0), s, 8, Color.WHITE if n > 0 else Color("#8a7a70"), false, 4)
	if x["loai"] != "do":
		return
	var i := 0
	for s in game.st["kham"].get(x["id"], []):
		var p := Vector2(r.position.x + 6.0 + i * 6.0, r.end.y - 6.0)
		c.draw_circle(p, 3.0, Color("#1a0e0c"))
		c.draw_circle(p, 2.1, game.arena.MAU_HE[game.nang.DA[String(s).left(-1)]["he"]])
		c.draw_circle(p + Vector2(-0.6, -0.7), 0.7, Color.WHITE)
		i += 1
	var dap: int = game.kho.cap_dap(x["id"])
	if dap > 0:
		chu(c, Vector2(r.end.x - 3.0 - game.font.get_string_size("+%d" % dap, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x, r.position.y + 9.0), "+%d" % dap, 8, Color("#ffe14d"), false, 4)
	var hj := 0
	for he in game.DO.all[x["id"]]["he"]:    # cham mau he o mep trai
		var p := Vector2(r.position.x + 5.0, r.get_center().y - 2.0 + hj * 7.0)
		c.draw_circle(p, 3.2, Color("#1a0e0c"))
		c.draw_circle(p, 2.4, game.DO.HE_MAU[he])
		hj += 1
	var cur: String = game.st["wear"][game.kho.cho_deo(x["id"])]
	if game.st["wear"].values().has(x["id"]):                       # dang deo: dau tich vang
		var p := r.position + Vector2(7, 7)
		c.draw_circle(p, 5.0, Color("#1a0e0c"))
		c.draw_circle(p, 4.0, Color("#e0a83c"))
		c.draw_polyline(PackedVector2Array([p + Vector2(-2, 0), p + Vector2(-0.4, 1.8), p + Vector2(2.2, -1.8)]), Color("#2a1408"), 1.4)
	elif dap == 0 and diem(x["id"]) > diem(cur) + 0.01:   # manh hon mon dang deo
		var p := Vector2(r.end.x - 8.0, r.position.y + 8.0 + sin(game.clock * 5.0) * 0.8)
		for k in 2:
			var g := 1.4 if k == 0 else 0.0
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -5.5 - g), p + Vector2(4.5 + g, 0.4), p + Vector2(1.8 + g * 0.6, 0.4), p + Vector2(1.8 + g * 0.6, 4.4 + g), p + Vector2(-1.8 - g * 0.6, 4.4 + g), p + Vector2(-1.8 - g * 0.6, 0.4), p + Vector2(-4.5 - g, 0.4)]), Color("#10240f") if k == 0 else Color("#6cf062"))
	if moi.has(x["id"]):
		c.draw_circle(r.position + Vector2(5, 5), 3.4, Color("#1a0e0c"))
		c.draw_circle(r.position + Vector2(5, 5), 2.4, Color("#ff4a3a"))

func ve_man(c: Control) -> void:
	c.draw_rect(Rect2(-200, -200, 880, 670), Color(0, 0, 0, 0.55))
	c.draw_texture(game.art.spr["tui_nen"]["tex"], Vector2.ZERO)
	chu(c, Vector2(298, 13), "%d/%d món" % [_so_goc(), game.DO.goc.size()], 8, Color("#f0cf82"))
	chu(c, Vector2(298, 24), "%d Xu" % game.kho.xu(), 8, Color("#ffe14d"))
	var xui := int(game.st["xui"])
	if xui >= 4:
		chu(c, Vector2(352, 18), "Sắp ra đồ Quý!" if xui >= game.DO.XUI - 1 else "May dần: %d/%d" % [xui, game.DO.XUI], 8, Color("#c58bff"))
	# nguoi
	var suc: int = game.pl.suc()
	var hien := suc
	if _nhay > 0.0:                          # so suc manh chay tu cu len moi
		hien = roundi(lerpf(_cu, suc, clampf((1.6 - _nhay) * 2.0, 0.0, 1.0)))
	var m: Dictionary = game.cb.moc(suc)
	var sau: int = game.cb.moc_sau(suc)
	chu(c, Vector2(66, 50), m["ten"], 12, m["col"], true, 4)
	chu(c, Vector2(66, 63), "Sức mạnh %d" % hien, 10, Color("#fff0cc"), true)
	if _nhay > 0.0 and suc != _cu:
		chu(c, Vector2(108, 63 - (1.6 - _nhay) * 5.0), "%+d" % (suc - _cu), 10, Color(Color("#7cf06a") if suc > _cu else Color("#ff7a6a"), minf(1.0, _nhay)), true)
	var r := Rect2(16, 68, 100, 7)
	c.draw_rect(r.grow(1), Color("#f0cf82", 0.8))
	c.draw_rect(r, Color("#160a0e"))
	var tu: int = m["tu"]
	var k := 1.0 if sau < 0 else clampf(float(suc - tu) / (sau - tu), 0.0, 1.0)
	c.draw_rect(Rect2(r.position, Vector2(100.0 * k, 7)), Color(m["col"]).darkened(0.25))
	c.draw_rect(Rect2(r.position, Vector2(100.0 * k, 3)), Color(m["col"]).lightened(0.2))
	chu(c, Vector2(66, 86), "Bậc cao nhất" if sau < 0 else "%d nữa là %s" % [sau - suc, game.cb.moc(sau)["ten"]], 8, Color("#d8bc90"), true, 2)
	var t: float = game.clock
	c.draw_set_transform(Vector2(66, 118))   # hao quang theo bac suc manh
	for i in 10:
		var a := t * 0.25 + TAU * i / 10.0
		c.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2.from_angle(a - 0.12) * 44.0, Vector2.from_angle(a + 0.12) * 44.0]), PackedColorArray([Color(m["col"], 0.42), Color(m["col"], 0.0), Color(m["col"], 0.0)]))
	c.draw_set_transform(Vector2.ZERO)
	var h := hinh_chinh()
	game.phep.ve_hao(c, Vector2(66, 129), t, false, 1.6)
	game.art.draw(c, h, Vector2(66, 149), int(t * 3.0) % 2 if h == "khoi" else int(t * 3.0), 0, false, false, 2.0)
	game.phep.ve_hao(c, Vector2(66, 129), t, true, 1.6)
	for o in CHO_O:
		chu(c, CHO_O[o] + Vector2(12, 31), game.DO.TEN_O[o], 8, Color("#d8bc90"), true, 2)
	var i := 0
	c.draw_rect(Rect2(11, 185, 110, 47), Color(0.08, 0.03, 0.05, 0.62))
	c.draw_line(Vector2(14, 184), Vector2(118, 184), Color("#a87634", 0.7), 1.0)
	for q in ["cong", "mau", "do", "chi", "toc", "hoi", "khi", "goi"]:
		var p := Vector2(13 + 48 * (i % 2), 196 + 11 * (i / 2))
		chu(c, p, {"cong": "Công", "mau": "Máu", "do": "Thủ", "chi": "Chí mạng", "toc": "Tốc", "hoi": "Hồi chiêu", "khi": "Khí", "goi": "Gọi bạn"}[q], 8, Color("#c8a878"), false, 0)
		var s := "%d%s" % [int(game.g(q)) + (100 if q == "mau" else 0), SO[q][1]]
		chu(c, Vector2(p.x + (42.0 if i % 2 == 0 else 58.0) - game.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x, p.y), s, 8, Color("#fff0cc") if game.g(q) > 0.0 or q == "mau" else Color("#7a625a"), false, 0)
		i += 1
	# the: mon dang xem
	if kieu != "bo" and (kieu != "do" or sure == 0):
		ve_o(c, Rect2(330, 40, 40, 40), {})
		var cap: int = game.DO.all[chon["id"]]["cap"] if chon["loai"] == "do" else (int(String(chon["id"]).right(1)) + 1 if chon["loai"] == "da" else 1)
		if cap > 0:
			c.draw_texture_rect_region(game.art.spr["tui_o"]["tex"], Rect2(330, 40, 40, 40), Rect2(32 * mini(cap, game.art.spr["tui_o"]["tex"].get_width() / 32 - 1), 0, 32, 32))
		if cap >= 3:
			for j in 8:
				var a := t * 0.5 + TAU * j / 8.0
				c.draw_polygon(PackedVector2Array([Vector2(350, 60), Vector2(350, 60) + Vector2.from_angle(a - 0.16) * 17.0, Vector2(350, 60) + Vector2.from_angle(a + 0.16) * 17.0]), PackedColorArray([Color(1, 1, 0.9, 0.6), Color(1, 1, 0.9, 0.0), Color(1, 1, 0.9, 0.0)]))
		var tex: Texture2D = game.art.spr[hinh(chon)]["tex"]
		c.draw_texture_rect(tex, Rect2(334, 44.0 + roundf(sin(t * 2.5)), 33, 33), false)
		c.draw_line(Vector2(330, 83), Vector2(466, 83), Color("#a8763a", 0.8), 1.0)
	if is_instance_valid(keo) and keo.is_inside_tree() and keo.con():
		var p := Vector2(460, 229.0 + sin(t * 5.0))
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(-5, -3), p + Vector2(5, -3), p + Vector2(0, 3)]), Color("#a03c18"))

class Man extends Control:
	var tui
	func _process(dt: float) -> void:
		tui._nhay = maxf(0.0, tui._nhay - dt)
		queue_redraw()
	func _draw() -> void:
		tui.ve_man(self)

class O extends Control:                     # mot o le: mon dang deo, lo kham, vien da
	var tui
	var x := {}
	var bam := Callable()
	var deo := false
	var lo := false
	var luon := false                        # hien ca khi khong co vien nao
	var chon := false
	func _process(_dt: float) -> void:
		queue_redraw()
	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var het: bool = luon and tui.game.nang.n(x["loai"], x["id"]) < 1
		tui.ve_o(self, r, x, chon or deo and not x.is_empty() and tui.chon == x, het)
		if luon and not het:
			tui.ve_dau(self, r, x)
		elif deo and not x.is_empty():
			var i := 0
			for s in tui.game.st["kham"].get(x["id"], []):
				draw_circle(Vector2(6.0 + i * 6.0, size.y - 6.0), 3.0, Color("#1a0e0c"))
				draw_circle(Vector2(6.0 + i * 6.0, size.y - 6.0), 2.1, tui.game.arena.MAU_HE[tui.game.nang.DA[String(s).left(-1)]["he"]])
				i += 1
		elif lo and x.is_empty():
			draw_arc(size / 2.0, 7.0, 0, TAU, 20, Color("#8a6434"), 1.5)
			draw_line(size / 2.0 - Vector2(3, 0), size / 2.0 + Vector2(3, 0), Color("#8a6434"), 1.5)
			draw_line(size / 2.0 - Vector2(0, 3), size / 2.0 + Vector2(0, 3), Color("#8a6434"), 1.5)
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed and bam.is_valid() and Rect2(Vector2.ZERO, size).has_point(e.position):
			accept_event()
			bam.call()

class Hang extends Control:                  # mot dong chi so: ten, so, hon kem
	var tui
	var a := ""
	var b := ""
	var c := 0
	var lon := false
	var icon := ""
	var col := Color.BLACK
	func dat(t, ten: String, so: String, hon: int, to: bool, hinh := "", mau := Color("#3a241a")) -> void:
		tui = t
		a = ten
		b = so
		c = hon
		lon = to
		icon = hinh
		col = mau
		custom_minimum_size = Vector2(136, 18 if hinh != "" else (13 if to else 11))
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var f: Font = tui.game.font
		var co := 10 if lon else 9
		var y := size.y - (5.0 if icon != "" else 2.5)
		if icon != "":
			draw_texture_rect(tui.game.art.spr[icon]["tex"], Rect2(0, 0, 18, 18), false)
		draw_string(f, Vector2(22 if icon != "" else 0, y), a, HORIZONTAL_ALIGNMENT_LEFT, -1, co, Color("#3a241a"))
		var w := f.get_string_size(b, HORIZONTAL_ALIGNMENT_LEFT, -1, co).x
		draw_string(f, Vector2(100 - w, y), b, HORIZONTAL_ALIGNMENT_LEFT, -1, co, col)
		if c != 0:
			var m := Color("#1f7a2c") if c > 0 else Color("#b0281e")
			var p := Vector2(108, y - 3.5)
			var s := -1.0 if c > 0 else 1.0
			draw_colored_polygon(PackedVector2Array([p + Vector2(-3, -1.8 * s), p + Vector2(3, -1.8 * s), p + Vector2(0, 2.6 * s)]), m)
			draw_string(f, Vector2(113, y), str(absi(c)), HORIZONTAL_ALIGNMENT_LEFT, -1, co, m)
		if lon:
			draw_line(Vector2(0, size.y - 0.5), Vector2(134, size.y - 0.5), Color("#a8763a", 0.5), 1.0)

class Keo extends ScrollContainer:           # the chu dai: keo bang chuot hay ngon tay deu cuon
	var _tu := -1.0
	var _goc := 0
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			_tu = e.position.y if e.pressed else -1.0
			_goc = scroll_vertical
		elif e is InputEventMouseMotion and _tu >= 0.0:
			scroll_vertical = _goc + int(_tu - e.position.y)
			accept_event()
		elif e is InputEventScreenDrag or e is InputEventScreenTouch:
			accept_event()                   # da co chuot gia lap tu cham, dung de cuon hai lan
	func con() -> bool:                      # con chu phia duoi
		return get_child(0).size.y - size.y - scroll_vertical > 3.0

class Luoi extends Control:                  # luoi o: tu ve, keo de cuon, bam de chon
	const COT := 5
	const BUOC := 34.4
	var tui
	var ds: Array = []
	var y := 0.0
	var v := 0.0
	var _tu := Vector2.INF
	var _y0 := 0.0
	var _keo := false
	var _luc := 0.0
	func _ready() -> void:
		clip_contents = true
	func het() -> float:
		return maxf(0.0, ceilf(maxf(1.0, ds.size()) / COT) * BUOC + 1.0 - size.y)
	func o_tai(p: Vector2) -> int:
		var c := int(p.x / BUOC)
		var i := int((p.y + y) / BUOC) * COT + c
		return i if c < COT and i >= 0 and i < ds.size() and p.y + y >= 0.0 else -1
	func cho_o(i: int) -> Rect2:
		return Rect2(Vector2(1.0 + (i % COT) * BUOC, 1.0 + (i / COT) * BUOC - y).round(), Vector2(32, 32))
	func _process(dt: float) -> void:
		if not _keo and absf(v) > 4.0:       # tha tay thi troi them mot doan
			y += v * dt
			v *= exp(-5.0 * dt)
		if _tu == Vector2.INF:
			var dich := clampf(y, 0.0, het())
			y = lerpf(y, dich, 1.0 - exp(-16.0 * dt)) if absf(y - dich) > 0.4 else dich
		tui.cuon[tui.kieu + tui.loc] = y
		queue_redraw()
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton:
			if e.button_index == MOUSE_BUTTON_LEFT:
				if e.pressed:
					_tu = e.position
					_y0 = y
					_keo = false
					v = 0.0
					_luc = tui.game.clock
				elif _tu != Vector2.INF:
					var i: int = o_tai(e.position)
					_tu = Vector2.INF
					if not _keo and i >= 0:
						tui.cham_o(ds[i])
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
				var t: float = maxf(0.008, tui.game.clock - _luc)
				_luc = tui.game.clock
				v = lerpf(v, clampf((m - y) / t, -900.0, 900.0), 0.5)
				y = m if m >= 0.0 and m <= het() else (m * 0.35 if m < 0.0 else het() + (m - het()) * 0.35)      # keo qua mep thi nang tay
			accept_event()
	func _draw() -> void:
		var hang := int(size.y / BUOC) + 2
		var so := maxi(ds.size(), COT * (hang - 1))
		for i in so:
			var r := cho_o(i)
			if r.end.y < 0.0 or r.position.y > size.y:
				continue
			if i >= ds.size():
				tui.ve_o(self, r, {})
				continue
			var x: Dictionary = ds[i]
			var mo: bool = tui.kieu == "che" and not tui.game.nang.du(x["id"])
			tui.ve_o(self, r, x, x == tui.chon, mo)
			if tui.kieu != "che":
				tui.ve_dau(self, r, x)
			elif not mo:
				draw_circle(r.position + Vector2(26, 6), 3.4, Color("#1a0e0c"))
				draw_circle(r.position + Vector2(26, 6), 2.4, Color("#6cf062"))
		if het() > 0.0:
			var h := maxf(18.0, size.y * size.y / (size.y + het()))
			draw_rect(Rect2(size.x - 3.0, 0, 3, size.y), Color(0, 0, 0, 0.5))
			draw_rect(Rect2(size.x - 3.0, clampf(y / het(), 0.0, 1.0) * (size.y - h), 3, h), Color("#d6a552"))
