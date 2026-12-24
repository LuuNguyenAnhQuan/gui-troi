extends RefCounted
# Bai thu cua nguoi choi thich pha. pha: ban luu cu va hong, nhan doi do / da / xu, do an.  pha2: chi so cao nhat, don manh nhat, thu cuoi, doi bo, bam nhanh.
var g
var b
var kho
const FILE := {"stage": 9, "party": ["coc"], "call": [], "met": [], "room": "nui", "x": 300, "y": 250}

func dat(ok: bool, s: String) -> void:
	g._check(ok, s)

func _nhip(n := 3) -> void:
	for i in n:
		await g.get_tree().process_frame

func chay(game, part: String) -> void:
	g = game
	b = g.bht
	kho = g.kho
	_moi()
	if part == "pha":
		_luu_cu()
		_luu_hong()
		_file_cut()
		_dap_chuyen()
		_va()
		_bo_nhan()
		_an()
		_phat()
		await _giua_dap()
	elif part == "pha2":
		_tran()
		_don()
		await _luc_danh()
		await _bam_nhanh()
	else:
		dat(false, "khong co phan " + part)

func _moi() -> void:
	g.arena._end(false)
	if g.overlay != null:
		g._close_overlay()
	g.st = g._new_state()
	g.st["vo"] = ["hoa"]
	g.st["mon"] = "hoa"
	g.st["stage"] = 12
	g.st["seen"] = ["nui", "rung"]
	g.enter("nui", Vector2(300, 250))
	g.busy = false
	g.chot = {}
	g._sum()

func _ghi(d: Dictionary) -> void:
	_ghi_chu(JSON.stringify(d))

func _ghi_chu(s: String) -> void:
	var f := FileAccess.open(g.save_path, FileAccess.WRITE)
	f.store_string(s)
	f.close()

# tong da: trong gui cong tren do, quy ra so vien tung loai
func _da() -> Dictionary:
	var t := {}
	for s in g.st["da"]:
		if int(g.st["da"][s]) > 0:
			t[s] = int(t.get(s, 0)) + int(g.st["da"][s])
	for id in g.st["kham"]:
		for s in g.st["kham"][id]:
			t[s] = int(t.get(s, 0)) + 1
	return t

func _tong_do() -> int:
	var t := 0
	for id in g.st["items"]:
		t += int(g.st["items"][id]) if g.DO.all[id]["o"] != "an" else 0
	return t

# mo ra choi duoc: vao tran, danh may nhat, ra, luu, mo lai y nguyen
func _choi_duoc(ten: String) -> void:
	g.enter(g.st["room"], Vector2(g.st["x"], g.st["y"]))
	g.busy = false
	g._sum()
	g.arena.begin([["san"]])
	for i in 40:
		g.press("danh", true)
		g.arena.step(1.0 / 60.0)
	dat(g.arena.hero["max"] >= 100.0 and g.arena.fighting, "  %s: vao tran duoc" % ten)
	g.arena._end(false)
	g._save()
	var giu := JSON.stringify(g.st, "", true)
	g._load()
	g._sum()
	g.enter(g.st["room"], Vector2(g.st["x"], g.st["y"]))
	g.busy = false
	g._save()
	g._load()
	var sau := JSON.stringify(JSON.parse_string(JSON.stringify(g.st)), "", true)
	dat(JSON.stringify(JSON.parse_string(giu), "", true) == sau, "  %s: luu va mo lai y nguyen" % ten)

# ---------- 1. ban luu cu ----------
func _luu_cu() -> void:
	# truoc khi co trang bi kip, nhan, xu, dap, bo, thu
	_ghi(FILE.merged({"items": {"riu3": 1, "ao1": 2, "com1": 2}, "wear": {"vu": "riu3", "ao": "ao1", "bua": "", "an": "com1"}}))
	dat(g._load() and g.st["wear"]["vu"] == "riu3" and int(g.st["items"]["ao1"]) == 2 and g.st["wear"].has("nhan2") and g.st["xu"] == 300, "ban luu truoc khi co da, nhan, xu")
	_choi_duoc("truoc khi co da")
	# co da, da kham ca trong do an, mon dang deo khong con trong gui
	_ghi(FILE.merged({"stage": 20, "items": {"riu4": 1, "ao3": 1, "nieu4": 2, "com1": 1}, "wear": {"vu": "riu4", "ao": "ao4", "bua": "da3", "an": "nieu4"},
		"kham": {"nieu4": ["kim1", "hoa2"], "riu4": ["moc1", "tho3"], "ao4": ["thuy2", "kim3"]}, "da": {"kim1": 1}, "vl": {"go": 4}}))
	dat(g._load(), "ban luu co da trong do an mo duoc")
	dat(_da() == {"kim1": 2, "hoa2": 1, "moc1": 1, "tho3": 1, "thuy2": 1, "kim3": 1}, "  khong mat vien da nao: %s" % _da())
	dat(g.st["wear"]["vu"] == "riu4" and g.st["wear"]["ao"] == g.DO.DAU["ao"] and g.st["wear"]["bua"] == "", "  mon khong con thi ve do dau")
	_choi_duoc("da trong do an")
	# co nhan ma chua co nhan2, hai tay cung mot nhan, chua co bo thu dap
	_ghi(FILE.merged({"xu": 55, "items": {"riu1": 1, "ao1": 1, "com1": 12, "ngoc3n": 1}, "wear": {"vu": "riu1", "ao": "ao1", "bua": "", "nhan": "ngoc3n", "nhan2": "ngoc3n", "an": "com1"}}))
	dat(g._load() and g.st["wear"]["nhan"] == "ngoc3n" and g.st["wear"]["nhan2"] == "" and g.st["xu"] == 55 and int(g.st["items"]["com1"]) == 12, "ban luu hai tay cung mot chiec nhan")
	_choi_duoc("hai tay mot nhan")
	# mon mang he la (da doi ten): ve mon goc, khong mat
	_ghi(FILE.merged({"xu": 5, "items": {"riu1": 1, "ao1": 1, "com1": 5, "riu4.xua": 1, "khongco9": 3}, "wear": {"vu": "riu4.xua", "ao": "khongco9", "bua": "", "an": "com1"}, "kham": {"riu4.xua": ["kim1"], "khongco9": ["hoa1"]}, "bo": [{"ten": "A", "wear": {"vu": "riu4.xua", "ao": "khongco9"}}]}))
	dat(g._load() and int(g.st["items"].get("riu4", 0)) == 1 and g.st["wear"]["vu"] == "riu4" and not g.st["items"].has("khongco9"), "mon he la tro ve mon goc")
	dat(_da() == {"kim1": 1, "hoa1": 1} and g.st["kham"].get("riu4", []) == ["kim1"], "  da tren mon do van con: %s" % _da())
	_choi_duoc("mon doi ten")

func _luu_hong() -> void:
	var nguyen: Dictionary = g._new_state()
	# tung khoa mot sai kieu du kieu
	var loi := ""
	for k in nguyen:
		for x in ["chu", 7, null, [], {}, [1, null, "la"], {"la": "la", "riu1": "2"}, -5]:
			var d: Dictionary = g._new_state()
			d["vo"] = ["hoa"]
			d["mon"] = "hoa"
			d["stage"] = 12
			d["xu"] = 40
			d[k] = x
			_ghi(d)
			if not g._load():
				loi = "%s = %s: khong mo duoc" % [k, x]
				continue
			g._sum()
			for m in nguyen:
				var t := typeof(g.st[m])
				if t != typeof(nguyen[m]) and not (t in [TYPE_INT, TYPE_FLOAT] and typeof(nguyen[m]) in [TYPE_INT, TYPE_FLOAT]):
					loi = "%s = %s lam %s sai kieu" % [k, x, m]
			if g.st["xu"] < 0 or g.st["wear"].size() != g.DO.O.size():
				loi = "%s = %s: xu %s, do deo %s" % [k, x, g.st["xu"], g.st["wear"]]
	dat(loi == "", "khoa sai kieu nao cung mo duoc " + loi)
	# chon lon nhieu thu
	var d: Dictionary = FILE.merged({"xu": "120", "la": [1, 2], "items": {"riu3": 1, "ao1": -4, "com1": 6, "gay3": "2"}, "wear": {"vu": "ao1", "ao": "riu3", "nhan": 5, "an": "com1"},
		"dap": {"riu3": 99, "gay3": -2, "ao4": 5}, "da": {"kim1": 2, "la7": 3, "kim9": 1}, "vl": {"go": 3, "bay": 8}, "kham": {"riu3": ["kim1", "kim2", "hoa1", "moc1", "tho1", 5, "la1"]},
		"bo": [5, {"wear": {"vu": "riu3", "ao": "riu3", "bua": 9}}, null], "thu": ["trau", "trau", "rong_la"], "cuoi": "rong_la", "party": ["coc", "aila", "coc"], "call": ["coc", "cua"], "bht": {"hang": 5, "thuoc": "x", "phat": "x"}, "vo": ["hoa", "la"], "mon": "la"}, true)
	_ghi(d)
	dat(g._load(), "ban luu lon xon mo duoc")
	dat(int(g.st["xu"]) == 120 and kho.cap_dap("riu3") == 10 and int(g.st["items"]["gay3"]) == 2 and not g.st["vl"].has("bay") and g.st["thu"] == ["trau"] and g.st["party"] == ["coc"] and g.st["call"] == ["cua"] and g.st["mon"] == "hoa", "  giu cai dung, bo cai la")
	dat(g.st["wear"]["vu"] == "riu1" and g.st["wear"]["nhan"] == "", "  mon deo sai cho thi thao ra: %s" % g.st["wear"])
	var t := _da()
	dat(t == {"kim1": 3, "kim2": 1, "hoa1": 1, "moc1": 1, "tho1": 1} and g.st["kham"]["riu3"].size() == g.nang.LO[3], "  da qua so lo va trung mau ve gui: %s" % t)
	_choi_duoc("lon xon")
	dat(b.hang() is Array and b.thuoc().is_empty(), "  sap hang va thang thuoc hong thi lam lai")

func _file_cut() -> void:
	_moi()
	g.st["xu"] = 777
	g._save()
	g._load()                                # tao ban .cu
	var chu := FileAccess.get_file_as_string(g.save_path)
	var hong := 0
	for i in 12:
		_ghi_chu(chu.left(chu.length() * i / 12))
		hong += int(not g._load() or int(g.st["xu"]) != 777)
	dat(hong == 0, "file cut o muoi hai cho deu mo lai duoc ban truoc")
	_ghi_chu(chu.left(90))
	var f := FileAccess.open(g.save_path + ".cu", FileAccess.WRITE)
	f.store_string("{")
	f.close()
	if FileAccess.file_exists(g.save_path + ".truoc"):
		DirAccess.remove_absolute(g.save_path + ".truoc")
	dat(not g._load() and FileAccess.get_file_as_string(g.save_path + ".hong") == chu.left(90), "ca hai ban deu cut: bao khong mo duoc, giu lai ban hong")
	_moi()
	g._save()

# ---------- 2. loi dung ----------
func _do(items: Dictionary, wear := {}) -> void:
	_moi()
	g.st["items"].merge(items, true)
	for o in wear:
		g.st["wear"][o] = wear[o]
	g._sum()

func _dap_chuyen() -> void:
	# dap mon re roi chuyen sang mon quy: khong duoc re hon nhieu so voi dap thang mon quy
	for x in [["riu1", "riu4"], ["riu2", "riu3"], ["riu3", "riu4"]]:
		_do({x[0]: 1, x[1]: 1})
		var thang := 0.0
		var vong := 0.0
		for n in 10:
			vong += kho.gia_mot(g.DO.all[x[0]]["cap"], n) * 100.0 / kho.CO_DAP[n]
			if n < 9:
				thang += kho.gia_mot(g.DO.all[x[1]]["cap"], n) * 100.0 / kho.CO_DAP[n]
		g.st["dap"][x[0]] = 10
		vong += kho.gia_chuyen(x[0], x[1])
		dat(vong >= thang * 0.95, "dap %s roi chuyen sang %s khong re hon dap thang: %d so voi %d xu" % [x[0], x[1], vong, thang])
	_do({"riu3": 1, "riu4": 1})
	g.st["dap"]["riu3"] = 8
	g.st["xu"] = 999999
	dat(kho.chuyen("riu3", "riu4") and not kho.chuyen("riu3", "riu4") and kho.cap_dap("riu4") == 7 and kho.cap_dap("riu3") == 0, "bam chuyen cap hai lan chi an mot")
	dat(not kho.chuyen("riu4", "riu4") and kho.cap_dap("riu4") == 7, "khong chuyen sang chinh no")
	# doi he: mon deo, trong bo, da dap, co da; bam hai lan
	_do({"riu4.kim": 1}, {"vu": "riu4.kim"})
	g.st["xu"] = 999999
	g.st["dap"]["riu4.kim"] = 6
	g.st["kham"]["riu4.kim"] = ["kim1", "moc2"]
	g.st["da"] = {"hoa3": 9}
	kho.luu_bo(0)
	var n := _tong_do()
	var to: String = kho.doi_he("riu4.kim", "kim", "hoa")
	var xu: int = kho.xu()
	var lai: String = kho.doi_he("riu4.kim", "kim", "hoa")
	dat(to == "riu4.hoa" and lai == "" and kho.xu() == xu and _tong_do() == n, "bam doi he hai lan chi doi mot, khong ra them do")
	dat(kho.cap_dap(to) == 6 and g.st["kham"][to].size() == 2 and g.st["wear"]["vu"] == to and kho.bo(0)["wear"]["vu"] == to, "  cap dap, da, mon deo, bo luu san deu theo sang")
	g._save()
	g._load()
	dat(_tong_do() == n and g.st["wear"]["vu"] == to, "  thoat ra mo lai van the")
	# co san mon dich: hai mon thanh hai ban cua cung mot id
	_do({"riu4.kim": 2, "riu4.hoa": 1}, {"vu": "riu4.kim"})
	g.st["xu"] = 999999
	g.st["da"] = {"hoa3": 9}
	g.st["dap"] = {"riu4.kim": 4, "riu4.hoa": 7}
	g.st["kham"] = {"riu4.kim": ["kim1"], "riu4.hoa": ["kim2"]}
	n = _tong_do()
	var d0 := _da()
	var c: int = kho.gia_he("riu4.kim")[1]
	to = kho.doi_he("riu4.kim", "kim", "hoa")
	d0["hoa3"] -= c
	dat(to == "riu4.hoa" and _tong_do() == n and _da() == d0, "doi sang he da co san: khong them khong mat do va da")
	dat(kho.cap_dap("riu4.hoa") <= 7 and kho.cap_dap("riu4.kim") <= 4, "  khong cong don cap dap")
	# ban mon trong bo, mon da dap
	_do({"riu3": 1, "gay3": 1}, {"vu": "riu3"})
	kho.luu_bo(0)
	g.st["kham"]["riu3"] = ["kim1"]
	g.st["wear"]["vu"] = "gay3"
	xu = kho.xu()
	var ra: int = b.ban_di("do", "riu3", 5)
	dat(ra == b.gia_ban("do", "gay3") and kho.xu() == xu + ra and b.ban_di("do", "riu3", 5) == 0 and _da() == {"kim1": 1}, "ban mon trong bo: duoc tien mot lan, da ve gui")
	kho.mac_bo(0)
	dat(g.st["wear"]["vu"] == "gay3" and not g.st["items"].has("riu3"), "  mac lai bo cu khong goi mon da ban ve")
	dat(b.ban_di("do", "gay3", 1) == 0, "  mon dang deo khong ban duoc")

func _va() -> void:
	_do({"riu3": 2, "gay3": 8, "dao3": 4, "riu3.kim": 5, "ao3": 1, "da3": 1, "no3": 1}, {"vu": "riu3", "ao": "ao3"})
	g.st["wear"]["bua"] = "da3"
	kho.luu_bo(0)
	g.st["wear"]["bua"] = ""
	g.st["dap"]["dao3"] = 2
	g.st["kham"]["gay3"] = ["hoa1", "kim1"]
	g.st["vl"] = {"dava": 60, "keo": 60}
	var co: Array = g.spare(3)
	dat(not "riu3.kim" in co and not "dao3" in co and not "da3" in co and not "ao3" in co, "mon co he, da dap, trong bo, dang deo khong bi dem di va: %s" % [co])
	var n := _tong_do()
	var d0 := _da()
	var lan := 0
	while g.merge_up(3) != "" and lan < 20:
		lan += 1
		n -= 9
	dat(_tong_do() == n and _da() == d0 and g.st["items"]["riu3.kim"] == 5 and g.st["items"]["dao3"] == 4 and g.st["items"]["da3"] == 1 and g.st["items"].has("riu3") and g.st["items"]["ao3"] == 1, "va %d lan: mat dung muoi mon, da ve gui, mon quy con nguyen" % lan)
	dat(g.spare(3).size() < 10 and g.merge_up(3) == "", "  het mon thi thoi")

func _bo_nhan() -> void:
	_do({"ngoc3n": 1, "dong3n": 1}, {"nhan": "ngoc3n", "nhan2": "dong3n"})
	kho.luu_bo(0)
	g.st["wear"]["nhan"] = "dong3n"
	g.st["wear"]["nhan2"] = ""
	kho.luu_bo(1)
	for i in 6:
		kho.mac_bo(i % 2)
	kho.mac_bo(0)
	dat(g.st["wear"]["nhan"] != g.st["wear"]["nhan2"], "doi bo qua lai: khong hai tay mot nhan")
	g.st["bo"][0]["wear"]["nhan2"] = "ngoc3n"
	kho.mac_bo(0)
	dat(g.st["wear"]["nhan"] == "ngoc3n" and g.st["wear"]["nhan2"] == "", "bo ghi hai tay mot nhan thi chi deo mot")
	for i in 4:
		g.wear("ngoc3n")
		dat(g.st["wear"]["nhan"] != g.st["wear"]["nhan2"] or g.st["wear"]["nhan"] == "", "deo di deo lai mot chiec nhan lan %d" % i)

# ---------- 3. do an ----------
func _an() -> void:
	_moi()
	var a = g.arena
	g.st["items"]["com1"] = 0
	g.st["items"].erase("com1")
	g.st["wear"]["an"] = ""
	g._sum()
	for i in 30:
		kho.ba_goi()
	dat(int(g.st["items"]["com1"]) == 5 and b.gia_ban("do", "com1") == 0 and b.ban_di("do", "com1", 5) == 0, "ba goi com: khong qua nam phan, khong ban duoc")
	g.st["items"]["com1"] = 0
	g.st["items"].erase("com1")
	g.st["items"]["pho3"] = 5
	kho.ba_goi()
	dat(not g.st["items"].has("com1"), "  con mon khac thi ba khong goi")
	# het giua tran
	g.st["items"]["pho3"] = 1
	g.st["wear"]["an"] = "pho3"
	g._sum()
	a.begin([["san"]])
	for i in 6:
		a.hero["hp"] = 5.0
		g.press("com", true)
	dat(not g.st["items"].has("pho3") and g.st["wear"]["an"] == "" and a.rice == 0, "an het giua tran thi het, bam nua khong an chui")
	a._end(false)
	# luyen tap khong ton, khong sinh ra com
	g.st["items"]["com1"] = 1
	g.st["wear"]["an"] = "com1"
	g._sum()
	g.training = true
	a.begin([["san"]])
	for i in 6:
		a.hero["hp"] = 5.0
		a.eat()
	a._end(false)
	g.training = false
	dat(int(g.st["items"]["com1"]) == 1, "bai luyen tap khong ton cung khong them com")
	# nieu than va goi ban: luot an khong vuot so phan dang mang
	a.begin([["san"]])
	a.rice = 1
	a.hero["hp"] = 5.0
	a.eat()
	dat(a.rice == 0 and not g.st["items"].has("com1") or a.rice <= kho.phan(), "luot an khong qua so phan con")
	a._end(false)

func _phat() -> void:
	_moi()
	var ho: int = b.co("vl", "ho")
	for i in 20:
		b.phat()
		g.st["ngay"] = int(g.st["ngay"]) + 1
	dat(b.co("vl", "ho") == ho + 1, "ngu lien 20 ngay khong lay duoc 20 la bua (%d)" % (b.co("vl", "ho") - ho))
	for i in b.PHAT_TRAN:
		b._danh = true
		b.nhip()
	dat(b.phat(), "  di danh ve thi lai co")

func _giua_dap() -> void:
	_do({"riu3": 1}, {"vu": "riu3"})
	g.st["xu"] = 9000
	g.st["vl"] = {"mai": 90}
	b.vao()
	await _nhip(4)
	dat(g.chot.is_empty(), "bang pho khong giu ban luu cu")
	var n: int = 0
	while kho.cap_dap("riu3") < 4 and n < 9:
		kho.dap("riu3", false, false)
		n += 1
		var cap: int = kho.cap_dap("riu3")
		var xu: int = kho.xu()
		var mai: int = b.co("vl", "mai")
		g._load()
		dat(kho.cap_dap("riu3") == cap and kho.xu() == xu and b.co("vl", "mai") == mai, "thoat ngay sau khi dap +%d roi mo lai: cap, xu, da mai y nguyen" % cap)

# ---------- 4. chi so ----------
# do tot nhat cho mot chi so: thu het moi mon moi cho, dap +10, kham kin da bac 3, du ai, du sao, thang thuoc
func _toi_da(k: String, thuoc: String, he: String) -> Dictionary:
	_moi()
	var st: Dictionary = g.st
	st["ai"] = g.nang.AI.keys()
	st["san_than"] = {}
	for id in g.arena.v9.SO.BOSS:
		st["san_than"][id] = 10
	var con := {}
	for o in g.DO.O:
		var hay := ""
		var diem := -1.0
		for id in g.DO.all:
			var d: Dictionary = g.DO.all[id]
			if d["o"] != g.DO.loai(o) or con.has(id) or (he != "" and d["o"] != "an" and d["cap"] >= 3 and not he in d["he"]):
				continue
			st["items"][id] = 1
			if d["o"] != "an":
				st["dap"][id] = 10
			var v: float = kho.so(id).get(k, 0.0) * 100.0 + g.nang.LO[d["cap"]] + kho.so(id).get("cong", 0.0) * 0.01
			if v > diem:
				diem = v
				hay = id
		con[hay] = true
		st["wear"][o] = hay
		if o != "an":
			var da: Array = {"cong": ["kim3", "hoa3", "tho3"], "chi": ["hoa3", "kim3", "tho3"], "do": ["tho3", "kim3", "hoa3"], "khi": ["thuy3", "kim3", "hoa3"], "mau": ["moc3", "kim3", "tho3"]}.get(k, ["kim3", "hoa3", "moc3"])
			st["kham"][hay] = da.slice(0, g.nang.LO[g.DO.all[hay]["cap"]])
	if thuoc != "":
		b.du()["thuoc"] = {"id": thuoc, "con": 8}
	g._sum()
	return g.gear.duplicate()

func _tran() -> void:
	for x in [["cong", "gan"], ["chi", ""], ["do", ""], ["toc", ""], ["hoi", "than"], ["goi", ""], ["khi", "mat"], ["mau", "huyet"]]:
		var cao := 0.0
		var luc := {}
		for h in ["", "kim", "hoa", "tho", "moc", "thuy"]:
			for nv in g.nv.DS:
				if g.nv.DS[nv]["so"][0] != x[0] and nv != "khoi":
					continue
				g.nv.cho_moi = nv
				var r := _toi_da(x[0], x[1], h)
				g.nv.cho_moi = "khoi"
				if r.get(x[0], 0.0) > cao:
					cao = r[x[0]]
					luc = g.st["wear"].duplicate()
		print("PHA cao nhat %s = %.1f  %s" % [x[0], cao, luc])
		var tran: float = g.nang.TRAN.get(x[0], 700.0 if x[0] == "mau" else 400.0)
		dat(cao > 0.0 and cao <= tran, "%s cao nhat %.0f, khong qua %d" % [x[0], cao, tran])
	_moi()
	g.st["items"].merge({"riu3": 1, "riu4": 1}, true)
	g.st["wear"]["vu"] = "riu3"
	b.du()["thuoc"] = {"id": "gan", "con": 8}
	g._sum()
	var s0: int = g.pl.suc()
	var hon: int = g.tien.hon("riu4")
	g.wear("riu4")
	dat(g.pl.suc() - s0 == hon, "dang uong thang thuoc: loi bao manh hon %d khop voi that %d" % [hon, g.pl.suc() - s0])

# do cao nhat, chieu nao cung thu, len boss it mau nhat khi di mot minh: khong duoc chet vi mot nhat
func _don() -> void:
	var a = g.arena
	seed(5)
	var yeu := 99999.0
	for id in a.v9.SO.BOSS:
		yeu = minf(yeu, float(a.FOES[id]["hp"]) * a.v9.SO.IT_BAN[0][0])
	for mon in g.VO.MON:
		var manh := 0.0
		var ten := ""
		var ca := 0.0
		_toi_da("cong", "gan", "")
		g.st["vo"] = [mon]
		g.st["mon"] = mon
		g.st["bac"][mon] = 3
		g._sum()
		for i in 5:
			for lan in 6:
				a.begin([["gau"]])
				a.foes = [a.foes[0]]
				var f: Dictionary = a.foes[0]
				f["ai"] = a.BOSS[0]
				f["max"] = yeu
				f["dmg"] = 0.0
				g.phep.vao_tran()
				g.phep.luc = 1.12
				a.scd.clear()
				a.khi = 100.0
				var het := 0.0
				for k in 90:
					f["pos"] = Vector2(a.hero["pos"]) + Vector2(a.hero["dir"]) * 24.0
					f["stun"] = 99.0
					f["hp"] = yeu            # do tung nhat mot, moi nhat danh vao boss day mau
					a.hero["hp"] = a.hero["max"]
					if i == 4:
						g.press("danh", true)
					elif k == 0:
						a.cast(i)
					a.step(1.0 / 60.0)
					if a.foes.is_empty():
						manh = yeu
						break
					var mat: float = yeu - f["hp"]
					het += mat
					if mat > manh:
						manh = mat
						ten = "danh thuong" if i == 4 else "chieu %d" % (i + 1)
				ca = maxf(ca, het if i < 4 else 0.0)
				a._end(false)
		print("PHA %s: mot nhat manh nhat %.0f (%s), ca mot chieu %.0f, boss yeu nhat %.0f mau" % [mon, manh, ten, ca, yeu])
		dat(manh > 50.0 and manh < yeu * 0.6, "%s: mot nhat manh nhat %.0f tren %.0f mau" % [mon, manh, yeu])

# ---------- thu cuoi, doi bo giua tran, hoi thoai, qua vung ----------
func _luc_danh() -> void:
	_do({"riu3": 1, "gay3": 1}, {"vu": "riu3"})
	kho.luu_bo(0)
	g.st["wear"]["vu"] = "gay3"
	kho.luu_bo(1)
	g.cuoi.them("trau")
	g.cuoi.chon("trau")
	var a = g.arena
	dat(g.cuoi.bat(), "dang cuoi trau")
	a.begin([["san"]])
	var v0: String = g.st["wear"]["vu"]
	for i in 6:
		g._tap(KEY_P)
		g.press("doibo", true)
		g._tap(KEY_Y)
		kho.mac_bo(i % 2)
		await _nhip(1)
	dat(g.st["wear"]["vu"] == v0 and not g.cuoi.bat(), "giua tran: khong doi bo duoc, thu o ngoai")
	g.press("cuoithu", true)
	dat(g.st["cuoi"] == "trau", "  bam nut thu giua tran khong lam gi")
	var x0: int = kho.xu()
	g.st["dap"]["riu3"] = 5
	g.st["xu"] = 9999
	g.st["vl"] = {"mai": 50}
	dat(not kho.chuyen("riu3", "gay3") and b.ban_di("do", "riu3", 1) == 0 and kho.xu() == 9999, "  giua tran khong ban, khong chuyen cap")
	g.st["xu"] = x0
	a._end(false)
	dat(g.cuoi.bat(), "  xong tran lai cuoi")
	for r in ["rung", "nui"]:
		g.enter(r, Vector2(300, 250))
		await _nhip(3)
		dat(g.cuoi.bat() and g.st["cuoi"] == "trau", "qua vung %s van cuoi" % r)
	# hoi thoai
	g.busy = true
	g._tap(KEY_Y)
	g._tap(KEY_P)
	await _nhip(2)
	g.press("cuoithu", true)
	g.press("cuoithu", true)
	dat(g.st["cuoi"] == "trau", "dang chuyen tro: bam phim thu khong roi mat thu")
	g.busy = false
	g._tap(KEY_Y)
	await _nhip(2)
	dat(g.st["thu"] == ["trau"], "  khong mat thu, khong them thu")
	b.mua_thu("trau")
	dat(g.st["thu"].count("trau") == 1, "mua con da co khong ton cho")

func _bam_nhanh() -> void:
	_do({"riu3": 1, "gay3": 3}, {"vu": "riu3"})
	kho.luu_bo(0)
	g.st["wear"]["vu"] = "gay3"
	kho.luu_bo(1)
	for i in 40:
		g._tap(KEY_P)
		g._tap(KEY_B)
		g._tap(KEY_X)
		g._tap(KEY_ESCAPE)
		if i % 4 == 0:
			await _nhip(1)
	await _nhip(6)
	if g.overlay != null:
		g._close_overlay()
	dat(int(g.st["items"]["riu3"]) == 1 and int(g.st["items"]["gay3"]) == 3 and g.st["wear"]["vu"] in ["riu3", "gay3"], "bam lien tuc 160 phim: do con nguyen")
	g._load()
	dat(int(g.st["items"]["riu3"]) == 1 and int(g.st["items"]["gay3"]) == 3, "  mo lai van the")
