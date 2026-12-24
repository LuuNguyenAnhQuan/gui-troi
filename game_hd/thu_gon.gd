extends RefCounted
# --part=gon: Menu, Manh len, tu kham da, dap toi moc, mua bua tai lo, giu nut danh thi ra chieu.  --part=gon_anh: chup
var g
var t                              # muon do nghe cua thu_choi

func dat(ok: bool, s: String) -> void:
	g._check(ok, s)

func chay(game, part: String) -> void:
	g = game
	t = load("res://thu_choi.gd").new()
	t.g = g
	t.a = g.arena
	g.bot = false
	if part == "gon_anh":
		await _anh()
		return
	_kham()
	_dap()
	await _menu()
	await _manh()
	await _lo()
	await _giu()
	await _dau_game()

func _gia_da(da: Dictionary, kham: Dictionary) -> int:      # tong da quy ra vien Vun; mot vien Thanh la nam vien Troi
	var n := 0
	for k in da:
		n += int(da[k]) * [0, 1, 3, 9, 45][int(k.right(1))]
	for id in kham:
		for s in kham[id]:
			n += [0, 1, 3, 9, 45][int(s.right(1))]
	return n

func _kham() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 7
	var hong := 0
	var yeu := 0
	for lan in 300:
		t.day()
		g.st["dap"] = {}
		g.st["kham"] = {}
		g.st["wear"] = {"vu": ["riu1", "riu3", "riu4.hoa"][lan % 3], "ao": ["ao1", "ao4"][lan % 2], "bua": "", "nhan": "", "nhan2": "", "an": ""}
		g.st["da"] = {}
		for m in g.nang.DA:
			for b in 3:
				if r.randf() < 0.5:
					g.st["da"][m + str(b + 1)] = r.randi() % 7
		for id in ["riu4.hoa", "ao4"]:
			if r.randf() < 0.4:
				g.st["kham"][id] = [g.nang.DA.keys()[r.randi() % 5] + "1"]
		g._sum()
		var s0: int = g.pl.suc()
		var q0 := _gia_da(g.st["da"], g.st["kham"])
		g.gon.tu_kham()
		if _gia_da(g.st["da"], g.st["kham"]) != q0:
			hong += 1
		if g.pl.suc() < s0:
			yeu += 1
		for id in g.st["kham"]:
			var lo: Array = g.st["kham"][id]
			var mau := {}
			for s in lo:
				mau[s.left(-1)] = true
			if lo.size() > g.nang.LO[g.DO.all[id]["cap"]] or mau.size() != lo.size():
				hong += 1
		for k in g.st["da"].values():
			hong += int(k <= 0)
		if g.gon.tinh_kham()["vao"] != 0:
			hong += 1
	dat(hong == 0, "tu kham 300 gui ngau nhien: khong mat da, khong qua lo, khong trung mau, bam lan hai khong doi gi (%d loi)" % hong)
	dat(yeu == 0, "  khong lan nao lam yeu di (%d)" % yeu)

func _dap() -> void:
	t.day()
	g.st["items"]["riu4.hoa"] = 1
	g.st["wear"]["vu"] = "riu4.hoa"
	var p = g.bht._bang()
	g.kho.r.seed = 3
	g.st["dap"] = {}
	g.st["xu"] = 1000000
	g.st["vl"].merge({"mai": 999, "giu": 0, "may": 0}, true)
	var k: Dictionary = p.dap_toi("riu4.hoa", 4, true, true)
	dat(k["len"] == 4 and k["lan"] == 4 and k["xu"] == 1240, "dap toi +4: bon lan, 1240 xu %s" % k)
	k = p.dap_toi("riu4.hoa", 7, true, true)
	dat(k["lan"] == 0 and k["vi"] == "hết Bùa Giữ Cấp", "het bua giu thi khong dap lieu: %s" % k)
	g.st["vl"].merge({"giu": 30, "may": 30}, true)
	k = p.dap_toi("riu4.hoa", 10, true, true)
	dat(k["len"] == 10 and k["vi"] == "", "du bua thi len +10: %s" % k)
	g.st["dap"] = {}
	g.st["xu"] = 500
	k = p.dap_toi("riu4.hoa", 4, true, true)
	dat(k["vi"] == "hết xu" and g.kho.xu() >= 0 and k["len"] == 2, "het xu thi dung, khong am tien: %s" % k)
	g.st["xu"] = 100000
	g.st["vl"]["mai"] = 1
	k = p.dap_toi("riu4.hoa", 4, true, true)
	dat(k["vi"] == "hết Đá Mài", "het da mai thi dung: %s" % k)

func _dong() -> void:
	if g.overlay != null:
		g._close_overlay()
	await t.cho(0.2)

func _nam_gon(ten: String) -> void:
	await t.cho(0.15)
	var r: Rect2 = g.overlay.get_global_rect()
	var tran := ""
	for c in g.overlay.find_children("*", "Control", true, false):
		if c.is_visible_in_tree() and not Rect2(-1, -1, 482, 272).encloses(c.get_global_rect()):
			tran = "%s %s" % [c.name, c.get_global_rect()]
	for b in g.overlay.find_children("m_*", "Button", true, false):
		for l in b.find_children("*", "Label", true, false):
			if not b.get_global_rect().encloses(l.get_global_rect()):
				tran += " chu tran o %s" % l.text
	dat(Rect2(-1, -1, 482, 272).encloses(r) and tran == "", "bang %s nam gon trong man %s" % [ten, tran])

func _menu() -> void:
	t.day()
	g.st["thu"] = ["trau"]
	g.kho.luu_bo(0)
	g.kho.luu_bo(1)
	await t.vao("nui")
	g._sum()
	var ids: Array = g.hud.buttons().map(func(b: Dictionary) -> String: return b["id"])
	dat(ids.has("menu") and ids.has("gui") and ids.has("bando") and not ids.has("vo") and not ids.has("doi") and not ids.has("cai"), "luc di lai goc phai chi ba nut: %s" % [ids])
	var bs: Array = g.hud.buttons()
	for i in bs.size():
		for k in i:
			if Vector2(bs[i]["pos"]).distance_to(bs[k]["pos"]) < bs[i]["r"] + bs[k]["r"]:
				dat(false, "nut %s de nut %s" % [bs[i]["id"], bs[k]["id"]])
	await g._tap(KEY_Q)
	dat(g.overlay != null and g.overlay.find_child("m_vo", true, false) != null, "phim Q mo Menu")
	await _nam_gon("Menu")
	await g._tap(KEY_Q)
	dat(g.overlay == null, "  bam lai thi dong")
	await t.cho(0.3)
	for id in ["manh", "gui", "vo", "viec", "doi", "bando", "san", "so", "cai"]:
		await _dong()
		g.press("menu", false)
		await t.cho(0.1)
		var cu = g.overlay
		await g._bam(g.overlay.find_child("m_" + id, true, false))
		await t.cho(0.2)
		dat(g.overlay != null and g.overlay != cu and g.overlay.find_child("m_vo", true, false) == null, "Menu -> %s mo dung bang" % id)
	await _dong()
	var c0: String = g.st["cuoi"]
	g.gon.mo_menu()
	await g._bam(g.overlay.find_child("m_cuoithu", true, false))
	await t.cho(0.2)
	dat(g.overlay == null and g.st["cuoi"] != c0, "Menu -> cuoi thu")
	g.gon.mo_menu()
	await g._bam(g.overlay.find_child("m_pho", true, false))
	await t.cho(1.2)
	dat(g.bht.o(), "Menu -> pho cho")
	g.gon.mo_menu()
	await g._bam(g.overlay.find_child("m_pho", true, false))
	await t.cho(1.2)
	dat(not g.bht.o(), "Menu -> roi pho")

func _manh() -> void:
	t.day()
	g.st["wear"] = {"vu": "riu1", "ao": "ao1", "bua": "", "nhan": "", "nhan2": "", "an": ""}
	g.st["xu"] = 100000
	await t.vao("nui")
	g._sum()
	await t.cho(0.7)
	dat(g.hud.buttons().any(func(b: Dictionary) -> bool: return b["id"] == "manh"), "co viec thi hien nut Manh len")
	var s0: int = g.pl.suc()
	g.press("manh", false)
	await _nam_gon("Manh len")
	await g._bam(g._nut("Làm giúp"))
	await t.cho(0.2)
	dat(g.pl.suc() > s0 and g.overlay != null, "Lam giup: suc %d -> %d, bang hien lai" % [s0, g.pl.suc()])
	dat(not g.gon.viec().any(func(x: Dictionary) -> bool: return x["id"] == "deo"), "  lam xong thi het viec deo do")
	await _nam_gon("Manh len lan hai")
	for x in [["Nâng võ học", "Mở võ"], ["Vá", "Xem"], ["Đập", "Tới lò rèn"]]:
		if g.overlay == null:
			g.gon.bang_manh()
		await t.cho(0.1)
		var b: Button = g._nut(x[1])
		dat(b != null, "co dong %s" % x[0])
		await g._bam(b)
		await t.cho(1.2)
		dat(g.overlay != null, "  %s mo dung cho" % x[1])
		if x[1] == "Tới lò rèn":
			dat(g.bht.o() and g.bht.bang.quan == "loren" and g.bht.deo(g.bht.bang.chon["id"]), "  dung lo ren, chon san mon dang deo")
		await _dong()
	# het viec
	g.st["items"] = {"riu1": 1}
	g.st["wear"] = {"vu": "riu1", "ao": "", "bua": "", "nhan": "", "nhan2": "", "an": ""}
	for k in ["da", "vl", "trang", "kham", "dap"]:
		g.st[k] = {}
	g.st["xu"] = 0
	g.st["stage"] = 3
	await t.vao("nui")
	g._sum()
	await t.cho(0.7)
	dat(not g.gon.co_viec() and not g.hud.buttons().any(func(b: Dictionary) -> bool: return b["id"] == "manh"), "het viec thi nut Manh len tu an")
	g.gon.bang_manh()
	await _nam_gon("Manh len luc het viec")
	await _dong()

func _lo() -> void:
	t.day()
	g.st["items"]["riu4.hoa"] = 1
	g.st["wear"]["vu"] = "riu4.hoa"
	g.st["dap"] = {"riu4.hoa": 5}
	g.st["xu"] = 60000
	g.st["vl"].merge({"mai": 200, "giu": 0, "may": 0}, true)
	await t.vao("nui")
	await g.gon.toi_quan("loren", "riu4.hoa")
	await t.cho(0.3)
	var p = g.bht.bang
	dat(g._nut("Mua Giữ Cấp") != null and p.loi_bo_cuc() == "", "het bua thi co nut mua ngay tai lo %s" % p.loi_bo_cuc())
	await g._bam(g._nut("Mua Giữ Cấp"))
	await g._bam(g._nut("Mua May Mắn"))
	await t.cho(0.1)
	dat(g.bht.co("vl", "giu") == 1 and g.bht.co("vl", "may") == 1 and g.kho.xu() == 60000 - 330 and p.giu and p.may, "mua xong bat san, tru dung 330 xu")
	g.st["vl"].merge({"giu": 20, "may": 20}, true)
	p.dung()
	await g._bam(g._nut("Tới +7"))
	await t.cho(0.1)
	dat(g._nut("Đập tới +7") != null and g.kho.cap_dap("riu4.hoa") == 5 and p.loi_bo_cuc() == "", "tu +4 thi hoi lai truoc %s" % p.loi_bo_cuc())
	await g._bam(g._nut("Thôi"))
	dat(g.kho.cap_dap("riu4.hoa") == 5, "  bam Thoi thi khong mat gi")
	await g._bam(g._nut("Tới +7"))
	await g._bam(g._nut("Đập tới +7"))
	await t.cho(0.1)
	dat(g.kho.cap_dap("riu4.hoa") == 7, "dap lien tay toi +7")
	await _dong()

func _giu() -> void:               # giu nut danh: quai nho thi tu ra chieu, boss thi khong, tat duoc
	for x in [["nho", 1, true], ["nho", 0, false], ["boss", 1, false]]:
		t.day()
		await t.vao("nui")
		g.tien.cd["chieu"] = x[1]
		g._sum()
		g.arena.stats["sk"] = {}
		g.tu.tat()
		var a = g.arena
		if x[0] == "nho":
			g.fight([["khi", "khi", "khi"]])
		else:
			g.fight([["chan"]])
		await t.cho(1.0)
		for f in a.foes:
			f["pos"] = a.hero["pos"] + Vector2(26, 0)
			f["hp"] = 99999.0
			f["max"] = 99999.0
		a.hero["hp"] = a.hero["max"]
		a.scd.clear()
		await g._tap(KEY_J, 0.1)
		await t.cho(0.3)
		dat(a.stats["sk"].is_empty(), "cham nhanh nut danh thi chi chem")
		g._key(KEY_J, true)
		await t.cho(1.5)
		g._key(KEY_J, false)
		var n: int = a.stats["sk"].values().reduce(func(u: int, v: int) -> int: return u + v, 0) if not a.stats["sk"].is_empty() else 0
		dat((n > 0) == x[2], "giu nut danh, %s, cai dat %d: %d chieu" % [x[0], x[1], n])
		a._end(false)
		await t.cho(0.3)
	g.tien.cd["chieu"] = 1

func _dau_game() -> void:          # van moi tinh: Menu mo duoc, muc chua mo thi mo di va ghi vi sao
	g.st = g._new_state()
	await t.vao("nui")
	g._sum()
	g.gon.mo_menu()
	await _nam_gon("Menu van moi")
	var khoa: Array = []
	for m in g.gon.muc():
		if g.overlay.find_child("m_" + m["id"], true, false).disabled:
			khoa.append(m["id"])
	dat(khoa == ["vo", "cuoithu", "doibo", "san", "phoban", "pho"], "van moi khoa dung sau muc %s" % [khoa])
	await _dong()

func _anh() -> void:
	t.day()
	g.st["thu"] = ["trau"]
	g.st["wear"] = {"vu": "riu1", "ao": "ao1", "bua": "", "nhan": "", "nhan2": "", "an": ""}
	g.st["xu"] = 60000
	await t.vao("lang")
	g._sum()
	await t.cho(3.0)
	await g._shot("hud")
	g.gon.mo_menu()
	await t.cho(0.4)
	await g._shot("menu")
	g._close_overlay()
	g.gon.bang_manh()
	await t.cho(0.4)
	await g._shot("manh")
	g._close_overlay()
	g.gon.deo_kham()
	await t.cho(0.4)
	await g._shot("manh2")
	g._close_overlay()
	g._window()
	g.tien.bang(false)
	await t.cho(0.4)
	await g._shot("tien_ich")
	g._close_overlay()
	g.st["items"]["riu4.hoa"] = 1
	g.st["wear"]["vu"] = "riu4.hoa"
	g.st["dap"] = {"riu4.hoa": 5}
	g.st["vl"].merge({"mai": 200, "giu": 0, "may": 3}, true)
	await g.gon.toi_quan("loren", "riu4.hoa")
	await t.cho(0.5)
	await g._shot("lo")
	g.st["vl"]["giu"] = 9
	g.bht.bang._hoi_toi("riu4.hoa", 7)
	await t.cho(0.4)
	await g._shot("lo_hoi")
	g._close_overlay()
	g.st = g._new_state()
	await t.vao("nui")
	g._sum()
	g.gon.mo_menu()
	await t.cho(0.4)
	await g._shot("menu_moi")
