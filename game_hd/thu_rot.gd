extends RefCounted
# Bai thu do roi ra dat (rot, rot2, rot3) va tui do (tui, tui2).
var g

func dat(ok: bool, s: String) -> void:
	g._check(ok, s)

func cho(t: float) -> void:
	await g.get_tree().create_timer(t).timeout

func chay(game, part: String) -> void:
	g = game
	g.st = g._new_state()
	g.st["vo"] = ["hoa", "moc"]
	g.st["mon"] = "hoa"
	g.st["stage"] = 12
	for r in g.maps:
		g.st["seen"].append(r)
	g.enter("nui", Vector2(300, 250))
	g.busy = false
	g.lop.bien.clear()
	match part:
		"rot": await _so()
		"rot2": await _hinh()
		"rot3": await _tran()
		"tui": await _tui()
		"tui2": await _tui_hinh()

func _dem() -> Dictionary:
	var d := {"do": 0, "da": 0, "vl": 0, "trang": 0, "diem": 0.0}
	for id in g.st["items"]:
		d["do"] += int(g.st["items"][id])
	for k in ["da", "vl", "trang"]:
		for x in g.st[k]:
			if g.kho.NL.has(x):      # nguyen lieu moi khong co trong cach cu
				continue
			d[k] += int(g.st[k][x])
	return d

func _sach() -> void:
	g.st["items"] = {"riu1": 1, "ao1": 1, "com1": 1}
	for k in ["da", "vl", "trang"]:
		g.st[k] = {}
	g.st["xui"] = 0
	g.toasts.clear()
	g.nang.drops.clear()
	g.rot.ds.clear()
	g.rot.chuoi = 0

# cach thuong truoc khi co do roi, giu lai de so
func _cu(waves: Array, kieu: String) -> void:
	g.nhap_do(g.DO.roll_item(g.DO.roll_cap(kieu, int(g.st["xui"])), g.st["items"]))
	var dem := {}
	var ds: Array = []
	for w in waves:
		ds += w
	for k in ds:
		var v: String = g.rot.ho(k)
		dem[v] = dem.get(v, 0.0) + 0.7
	for v in dem:
		g.nang.add("vl", v, ceili(dem[v]), false)
	if randf() < (0.45 if kieu == "bay" else 0.75):
		g.nang.add("da", "kim1", 1, false)
	if kieu != "bay" or randf() < 0.5:
		g.nang.add("trang", "hoa", {"bay": 1, "truyen": 2}[kieu], false)

func _so() -> void:
	var a = g.arena
	# giong het duong di cua fight(): vao, tung con hien ra, tung con nga, ket
	var w := [["nang", "qua", "nang"], ["qua", "qua", "nang", "dalan"]]
	for kieu in ["bay", "truyen"]:
		var so: Array = []
		for cach in 2:
			_sach()
			g.rot.bat_ta = true
			var ta0: int = g.rot.dem["ta"]
			for i in 3000:
				if cach == 0:
					_cu(w, kieu)
				else:
					a.fighting = true
					g.rot.vao(w, kieu, true)
					for x in w:
						for k in x:
							var f: Dictionary = a.FOES[k].duplicate()
							f.merge({"kind": k, "pos": Vector2(300, 250), "max": f["hp"]})
							g.rot.sinh(f)
							g.rot.ha(f)
					a.fighting = false
					g.rot.ket(true)
					g.rot.chuoi = mini(g.rot.chuoi, 12)      # san lien tay thi chuoi quanh muc nay
					g.rot.ds.clear()
					g.lop.ds.clear()
					g.lop.bien.clear()
					a.pops.clear()
			var d := _dem()
			var cap := [0, 0, 0, 0, 0, 0]
			for id in g.st["items"]:
				cap[g.DO.all[id]["cap"]] += int(g.st["items"][id])
			so.append(d)
			print("  %s %s, 3000 tran: do %.2f (cap %s) da %.2f vl %.2f trang %.2f, tinh anh %d" % ["cu " if cach == 0 else "moi", kieu, d["do"] / 3000.0, cap.slice(1), d["da"] / 3000.0, d["vl"] / 3000.0, d["trang"] / 3000.0, g.rot.dem["ta"] - ta0])
		for k in ["do", "da", "vl", "trang"]:
			var t: float = float(so[1][k]) / so[0][k]
			dat(t > 0.75 and t < (1.9 if k == "do" else 1.25), "%s %s: moi bang %d%% cu" % [kieu, k, int(t * 100.0)])
	g.rot.bat_ta = false
	# bang boss
	var than: Array = []
	for bac in 6:
		_sach()
		var c := [0, 0, 0, 0, 0, 0]
		for i in 400:
			for x in g.rot.boss(Vector2(300, 250), bac):
				if x["loai"] == "do":
					c[g.DO.all[x["id"]]["cap"]] += 1
			g.rot.ds.clear()
		than.append(c[4] / 400.0)
		var d := _dem()
		print("  boss bac %d: Tot %.2f Quy %.2f Than %.2f | da %.1f vl %.1f trang %.1f" % [bac, c[2] / 400.0, c[3] / 400.0, c[4] / 400.0, d["da"] / 400.0, d["vl"] / 400.0, d["trang"] / 400.0])
	dat(than[0] < 0.12 and than[5] > 1.2 and range(5).all(func(i: int) -> bool: return than[i] < than[i + 1]), "boss bac cao thi do Than nhieu dan")
	# bao hiem
	_sach()
	g.st["xui"] = g.DO.XUI
	dat(g.DO.all[g.rot._mo({"loai": "do", "kieu": "bay"}, "nang")["id"]]["cap"] >= 3, "xui du 8 lan thi mon roi chac chan tu Quy")
	g.st["xui"] = 0
	g.st["xui_than"] = g.rot.XUI_THAN
	var ds: Array = g.rot.boss(Vector2(300, 250), 2)
	dat(g.DO.all[ds[0]["id"]]["cap"] == 4 and g.st["xui_than"] == 0, "xui 12 boss thi ra do Than")
	# da theo he
	var cung := 0
	for i in 600:
		for p in g.rot.tinh([["nang"]], "truyen"):
			for x in p["mon"]:
				if x["loai"] == "da":
					cung += int(x["id"].begins_with(g.rot.da_he(a.FOES["nang"]["he"])))
	dat(cung > 600 * 0.75 * 0.62, "da roi theo he cua quai: %d%%" % int(cung / 4.5))
	# tha() ghi vao gui ngay
	_sach()
	g.rot.tha(Vector2(300, 220), [{"loai": "do", "id": "riu3"}, {"loai": "da", "id": "hoa2", "n": 2}, {"loai": "vl", "id": "go", "n": 7}, {"loai": "trang", "id": "hoa", "n": 3}])
	dat(g.st["items"].get("riu3", 0) == 1 and g.nang.n("da", "hoa2") == 2 and g.nang.n("vl", "go") == 7 and g.nang.n("trang", "hoa") == 3, "tha: ghi vao gui ngay")
	dat(g.toasts.is_empty() and g.nang.drops.is_empty() and g.rot.ds.size() == 1 + 2 + 4 + 3, "  con nam ngoai dat thi chua bao, %d manh" % g.rot.ds.size())
	await cho(3.2)
	dat(g.rot.ds.is_empty() and g.toasts.size() == 1, "  tu hut ve het va bao ten mon")
	var go := 0
	for t in g.nang.drops:
		if t["icon"] == "vl_go":
			go = t["n"]
	dat(go == 7, "  so bao dung bang so roi (%d)" % go)
	g.rot.tha(Vector2(300, 220), [{"loai": "do", "id": "ao3"}])
	g.travel("rung", Vector2(120, 200))
	await cho(1.2)
	dat(g.room == "rung" and g.rot.ds.is_empty() and g.st["items"].get("ao3", 0) == 1, "doi vung khi do con nam dat: khong mat")
	# lai gan thi hut som
	g.enter("nui", Vector2(300, 250))
	g.lop.bien.clear()

func _tran() -> void:            # tran that, tu danh va tinh anh
	var a = g.arena
	seed(3)
	g.st["stage"] = 4
	g.st["items"]["riu4"] = 1
	g.wear("riu4")
	_check_roi_khi_danh()
	g.rot.ds.clear()
	g.busy = true
	g.loot_kind = "bay"
	g.tu.danh = true
	var n0 := _dem()
	g.rot.dem = {"roi": 0, "nhat": 0, "ta": 0, "mua": 0}
	for i in 3:
		var t0: float = g.clock
		var won: bool = await g.fight([["nang", "nang"], ["nang", "qua", "nang"]])
		dat(won, "tu danh thang tran %d trong %.1f giay" % [i, g.clock - t0])
	var het: float = g.clock + 8.0
	while not g.rot.ds.is_empty() and g.clock < het:
		await g.get_tree().process_frame
	var n1 := _dem()
	dat(n1["do"] >= n0["do"] + 3 and n1["do"] <= n0["do"] + 18 and n1["vl"] > n0["vl"], "ba tran duoc %d mon, vat lieu %d" % [n1["do"] - n0["do"], n1["vl"] - n0["vl"]])
	dat(g.rot.ds.is_empty() and g.rot.dem["roi"] == g.rot.dem["nhat"], "roi %d, nhat %d" % [g.rot.dem["roi"], g.rot.dem["nhat"]])
	# tinh anh
	var ta: Array = []
	g.rot.vao([["dalan"]], "bay", true)
	a.begin([["dalan"]])
	var f: Dictionary = a.foes[0]
	var m0: float = f["max"]
	g.rot.thanh_ta(f)
	dat(f["max"] == roundf(m0 * 2.2) and f.has("ta") and not f.has("to") and g.tu.duoc(), "tinh anh: mau %d thanh %d, tu san van danh" % [int(m0), int(f["max"])])
	await cho(0.6)
	await g._shot("tinh_anh")
	n0 = _dem()
	var hp := 0
	while a.fighting and hp < 1500:
		hp += 1
		await g.get_tree().process_frame
	g.rot.ket(true)
	n1 = _dem()
	dat(not a.fighting and n1["do"] >= n0["do"] + 2 and n1["do"] <= n0["do"] + 9, "ha tinh anh: hai mon do tro len")
	g.tu.danh = false
	# thua giua chung: thu da roi thi giu, thu chua roi thi thoi
	n0 = _dem()
	g.rot.vao([["nang", "nang"]], "bay", true)
	a.begin([["nang", "nang"]])
	a._end(false)
	g.rot.ket(false)
	dat(_dem() == n0 and g.rot.chia.is_empty(), "thua khi chua ha con nao: khong duoc gi")
	g.busy = false

func _check_roi_khi_danh() -> void:
	var a = g.arena
	g.rot.vao([["nang"]], "bay", true)
	a.begin([["nang"]])
	a.foes[0]["khungroi"] = true
	a.foes[0]["pos"] = Vector2(a.hero["pos"]) + Vector2(60, 0)
	a.foes[0]["hp"] = 1.0
	a._hurt(a.foes[0], 50.0, "Kim", Vector2.ZERO)
	dat(g.rot.ds.size() >= 2, "quai nga la do bat ra ngay (%d vat)" % g.rot.ds.size())
	a._end(true)
	g.rot.ket(true)

func _hinh() -> void:
	var c := Vector2(300, 250)
	g.enter("nui", c)
	g.cam = g._cam_goal()
	g.lop.bien.clear()
	g.rot.tha(Vector2(300, 290), [{"loai": "do", "id": "dao1"}, {"loai": "do", "id": "gay2"}, {"loai": "do", "id": "riu3"}, {"loai": "do", "id": "ao4"}, {"loai": "da", "id": "hoa1"}, {"loai": "vl", "id": "go"}])
	await _cum(3, 0.3)
	await cho(1.7)
	await _cum(2, 0.4)
	await cho(3.0)
	g.enter("dong", Vector2(600, 330))
	g.cam = g._cam_goal()
	g.lop.bien.clear()
	g.st["items"] = {"riu1": 1}
	g.rot.boss(Vector2(600, 350), 5)
	await _cum(6, 0.5)
	dat(true, "chup")

func _cum(n: int, d: float) -> void:
	for i in n:
		for k in int(d * 60.0):
			await g.get_tree().process_frame
		await g._shot("roi")

# ---------- tui do ----------
func _day() -> void:
	g.st["items"] = {}
	var i := 0
	for id in g.DO.goc:
		if g.DO.all[id]["cap"] < 4 or i % 3 == 0:
			g.st["items"][id] = 1 + i % 3
		i += 1
	for id in ["riu1", "ao1", "com1", "riu4"]:
		g.st["items"][id] = 1
	g.st["wear"] = {"vu": "gay3", "ao": "ao2", "bua": "da3", "nhan": "", "nhan2": "", "an": "com1"}
	g.st["da"] = {"kim1": 5, "hoa2": 3, "moc3": 1, "thuy1": 12, "tho2": 2}
	g.st["vl"] = {"go": 30, "dong": 60, "da": 9, "nep": 3, "hon": 5, "dava": 9, "keo": 2}
	g.st["trang"] = {"hoa": 6, "moc": 3}
	g.st["kham"] = {"gay3": ["kim1", "moc1"], "riu4": ["hoa2", "kim1", "thuy1"], "ao2": ["tho1"]}
	g.st["cau"] = 20
	g.st["xui"] = 5
	g._sum()

func _nhip(n := 3) -> void:
	for i in n:
		await g.get_tree().process_frame

func _bam_o(i: int) -> void:
	await g._cham(g.tui.luoi.global_position + g.tui.luoi.cho_o(i).get_center())
	await _nhip()

func _tui() -> void:
	var t = g.tui
	_day()
	await g._tap(KEY_TAB)
	await _nhip()
	dat(g.overlay == t.man and t.kieu == "do", "Tab mo tui")
	for i in t.LOC.size():
		t.loc = t.LOC[i][0]
		t.dung()
		await _nhip()
		dat(not t.luoi.ds.is_empty() and t.loi_bo_cuc() == "", "loc %s: %d o %s" % [t.LOC[i][1], t.luoi.ds.size(), t.loi_bo_cuc()])
		if t.loc in ["da", "vl"]:
			for k in t.luoi.ds.size():
				await _bam_o(k)
				dat(t.chon == t.luoi.ds[k] and t.loi_bo_cuc() == "", "  xem %s %s" % [t.chon["id"], t.loi_bo_cuc()])
	t.loc = ""
	t.dung()
	await _nhip()
	await _bam_o(7)
	dat(t.chon == t.luoi.ds[7], "bam o trong luoi thi chon mon do")
	# keo de cuon, khong bi chon nham
	var truoc: Dictionary = t.chon
	var p: Vector2 = t.luoi.global_position + Vector2(60, 130)
	await _chuot(p, true)
	for i in 8:
		p.y -= 12.0
		var e := InputEventMouseMotion.new()
		e.position = g.get_viewport().get_screen_transform() * p
		e.global_position = e.position
		e.button_mask = MOUSE_BUTTON_MASK_LEFT
		Input.parse_input_event(e)
		await _nhip(1)
	await _chuot(p, false)
	await _nhip(70)
	dat(t.luoi.y > 60.0 and t.chon == truoc, "keo ngon tay thi luoi cuon %d, khong chon nham" % int(t.luoi.y))
	var y0: float = t.luoi.y
	await _bam_o(t.luoi.o_tai(Vector2(50, 60)))
	dat(absf(t.luoi.y - y0) < 1.0 and t.chon != truoc, "bam mon o duoi: giu nguyen cho dang cuon")
	# xep
	t.xep = 1
	var ds: Array = t._ds_do("vu")
	dat(t.diem(ds[0]) >= t.diem(ds[-1]), "xep theo manh")
	t.xep = 0
	# deo bang nut
	g._fill_bag("riu4", 0)
	await g._bam(g._nut("Đeo"))
	dat(g.st["wear"]["vu"] == "riu4" and g.overlay != null, "bam nut Deo")
	var suc: int = g.pl.suc()
	await g._bam(g._nut("Đeo đồ mạnh nhất"))
	dat(g.pl.suc() > suc and t.manh_nhat().is_empty() and g._nut("Đeo đồ mạnh nhất").disabled, "Deo do manh nhat: %d len %d" % [suc, g.pl.suc()])
	# va do: hoi lai roi moi mat
	var n: int = g.spare(1).size()
	await g._bam(g._nut("Vá ra Tốt"))
	dat(t.sure == 1 and g.spare(1).size() == n and t.loi_bo_cuc() == "", "va do: hoi lai " + t.loi_bo_cuc())
	await g._bam(g._nut("Thôi"))
	dat(t.sure == 0 and g.spare(1).size() == n, "  Thoi thi khong mat gi")
	await g._bam(g._nut("Vá ra Tốt"))
	await g._bam(g._nut("Vá luôn"))
	dat(g.spare(1).size() == n - 10, "  Va luon: mat muoi mon")
	# da: tu tui sang kham
	t.chon = {"loai": "da", "id": "thuy1"}
	g.st["nung"]["thuy1"] = 9            # vo nhieu lan roi: lan nay chac duoc
	t.dung()
	await g._bam(g._nut("Ghép liều"))
	dat(g.nang.n("da", "thuy2") == 1 and t.chon["id"] == "thuy2", "ghep da ngay trong tui")
	await g._bam(g._nut("Khảm vào đồ"))
	dat(t.kieu == "kham" and t.da == "thuy2", "sang the kham, giu vien da dang chon")
	g.nang.bang_kham("ao3", "thuy2")
	await g._bam(g._nut("Khảm vào"))
	dat(g.st["kham"].get("ao3", []) == ["thuy2"], "kham bang nut")
	await _nhip()
	await g._cham(Vector2(347, 100))
	await _nhip()
	dat(not g.st["kham"].has("ao3") and g.nang.n("da", "thuy2") == 1, "bam lo tren mon do thi go da")
	await g._cham(Vector2(66, 246))
	await g._bam(g._nut("Trợ Thủ"))
	dat(g.overlay != null and g.overlay.name == "Book", "So nguoi")
	g._close_overlay()
	# mon moi co dau do, xem roi thi het
	g.st["items"].erase("chung2")
	g.nhap_do("chung2")
	dat(t.moi.has("chung2"), "mon moi co dau")
	g._open_bag()
	g._fill_bag("chung2", 0)
	dat(not t.moi.has("chung2"), "  xem roi thi het dau")
	g._close_overlay()
	# may cham that: khong bi loi khi tui trong
	g.st["items"] = {"riu1": 1, "ao1": 1, "com1": 1}
	g.st["wear"] = g.DO.DAU.duplicate()
	g.st["da"] = {}
	g.st["vl"] = {}
	g.st["trang"] = {}
	g.st["kham"] = {}
	g._open_bag()
	for i in t.LOC.size():
		t.loc = t.LOC[i][0]
		t.dung()
		await _nhip()
	t._sang("kham")
	await _nhip()
	t._sang("che")
	await _nhip()
	dat(t.loi_bo_cuc() == "", "tui gan nhu trong van mo du cac the")
	g._close_overlay()
	dat(t.hinh_chinh() != "", "hinh nhan vat: " + t.hinh_chinh())

func _chuot(p: Vector2, xuong: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = g.get_viewport().get_screen_transform() * p
	e.global_position = e.position
	e.pressed = xuong
	Input.parse_input_event(e)
	await _nhip(2)

func _tui_hinh() -> void:
	var t = g.tui
	_day()
	g.nhap_do("ngoc4")
	g._open_bag()
	await _xem("mo", func() -> void: g._fill_bag("riu4", 0))
	await _xem("so", func() -> void: g._fill_bag("nanh1", 0))
	await _xem("va", func() -> void: g._fill_bag("nanh1", 1))
	await _xem("da", func() -> void:
		t.loc = "da"
		t.chon = {"loai": "da", "id": "hoa2"}
		t.sure = 0
		t.dung())
	await _xem("vl", func() -> void:
		t.loc = "vl"
		t.chon = {"loai": "vl", "id": "go"}
		t.dung())
	await _xem("kham0", func() -> void: g.nang.bang_kham("gay3", ""))
	await _xem("kham", func() -> void: g.nang.bang_kham("gay3", "hoa2"))
	await _xem("che", func() -> void: g.nang.bang_che("gay4"))
	await _xem("manh", func() -> void:
		t._sang("do")
		t.deo_manh_nhat())
	g._close_overlay()
	dat(true, "chup")

func _xem(ten: String, f: Callable) -> void:
	f.call()
	await _nhip(24)
	await g._shot(ten)
