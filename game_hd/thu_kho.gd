extends RefCounted
# --part=kho: do moi, he, hao quang, dap do, va do, do an tieu hao, bo do, thu cuoi, tro thu.  --part=kho2: suc tung loai vu khi
var g

func dat(ok: bool, s: String) -> void:
	g._check(ok, s)

func moi() -> void:
	g.arena._end(false)
	g.st = g._new_state()
	g.st["vo"] = ["hoa"]
	g.st["mon"] = "hoa"
	g.enter("troi", Vector2(320, 230))
	g.busy = false
	g._sum()

func mac(ids: Array) -> void:
	g._wear_test(ids)

func chay(part: String) -> void:
	match part:
		"kho":
			_so()
			_dap()
			_he()
			_va()
			await _an()
			_phep()
			_bo()
			_luu()
			await _cuoi()
			await _bang()
		"kho2": _vukhi()
		"kho3": await _hinh()
		"kho4": await _hinh_cuoi()

func _so() -> void:
	moi()
	var DO = g.DO
	var tim := {}
	var vang := {}
	for id in DO.goc:
		if not g.arena.hu.has_method("i_" + id) and DO.goc[id]["cap"] >= 3 and DO.goc[id]["o"] != "an":
			dat(g.phep.HIEU.has(id), "mon moi co hieu ung rieng: " + id)
			var d: Dictionary = tim if DO.goc[id]["cap"] == 3 else vang
			if DO.goc[id]["cap"] < 5:
				d[DO.goc[id]["o"]] = d.get(DO.goc[id]["o"], 0) + 1
	dat(tim == {"vu": 8, "ao": 4, "bua": 4, "nhan": 4} and vang == tim, "20 mon Tim moi va 20 mon Vang moi: %s %s" % [tim, vang])
	# ti le ra he
	for x in [["ao3", 12.0, 0.0], ["ao4", 5.0, 0.8], ["rong5", 14.0, 4.0]]:
		var mot := 0
		var hai := 0
		for i in 30000:
			var k: int = DO.all[DO.gieo_he(x[0], g.kho.r)]["he"].size()
			mot += int(k == 1)
			hai += int(k == 2)
		dat(absf(mot / 300.0 - x[1]) < 1.0 and absf(hai / 300.0 - x[2]) < 0.6, "%s: mot he %.1f%%, hai he %.1f%%" % [x[0], mot / 300.0, hai / 300.0])
	dat(DO.gieo_he("riu1", g.kho.r) == "riu1" and DO.gieo_he("chung3", g.kho.r) == "chung3" if DO.all.has("chung3") else true, "do Trang va do an khong co he")
	# do Do
	var ra := 0
	g.st["xui_do"] = 0
	for i in 5000:
		ra += int(g.kho.gieo_do(5) != "")
	dat(ra > 5000 * 0.014 and ra < 5000 * 0.03, "do Than Thoai boss bac 6: %.1f%%" % (ra / 50.0))
	dat(range(200).all(func(_i: int) -> bool: return g.kho.gieo_do(2) == ""), "boss thuong khong bao gio ra do Than Thoai")
	dat(range(2000).all(func(_i: int) -> bool: return DO.goc[DO.roll_item(DO.roll_cap("boss", 0), {})]["cap"] < 5) and not g.tui._ds_che().any(func(k: String) -> bool: return DO.goc[k]["cap"] > 4), "  va khong roi thuong, khong che duoc")

func _dap() -> void:
	moi()
	mac(["riu3"])
	g.st["xu"] = 1000000
	g.st["vl"] = {"mai": 9999, "giu": 5, "may": 5}
	var c0: float = g.g("cong")
	for i in 2:
		dat(g.kho.dap("riu3", false, false, 99.0) == "len", "dap len +%d chac chan duoc" % (i + 1))
	dat(g.kho.dap("riu3", false, false, 99.0) == "truot" and g.kho.cap_dap("riu3") == 2, "duoi +4 hong thi khong tut")
	for i in 2: g.kho.dap("riu3", false, false, 0.0)
	dat(g.g("cong") > c0, "  sat thuong tang %d len %d" % [c0, g.g("cong")])
	dat(g.kho.dap("riu3", false, false, 99.5) == "tut" and g.kho.cap_dap("riu3") == 3, "+5 hong thi tut mot cap")
	g.st["hut"].clear()
	g.kho.dap("riu3", false, false, 0.0)
	dat(g.kho.co_dap("riu3", false) == g.kho.CO_DAP[4] and g.kho.dap("riu3", true, false, 99.5) == "giu" and g.kho.cap_dap("riu3") == 4 and g.nang.n("vl", "giu") == 4, "co bua giu cap thi khong tut, mat mot la")
	dat(g.kho.co_dap("riu3", true) == g.kho.CO_DAP[4] + g.kho.DU_HONG + g.kho.THEM_MAY, "hong mot lan thi lan sau de hon, them bua may man")
	dat(g.kho.dap("riu3", false, false, 99.9, 1) == "truot" and g.kho.cap_dap("riu3") == 4 and g.nang.n("vl", "giu") == 4, "nhe tay: hong khong tut, khong mat bua")
	dat(not g.kho.khac_an("riu3"), "thieu loi va keo thi khong khac an duoc")
	g.st["vl"].merge({"loi": 9, "keo": 20, "dava": 9})
	dat(g.kho.khac_an("riu3") and g.kho.san_cap("riu3") == 4 and g.nang.n("vl", "loi") == 8, "khac an o +4")
	g.kho.dap("riu3", false, false, 0.0)
	dat(g.kho.dap("riu3", true, false, 99.9, 2) == "nut" and g.kho.cap_dap("riu3") == 4 and g.nang.n("vl", "giu") == 4, "manh tay: hong la nut, an giu lai +4, bua khong mat")
	dat(g.kho.dap("riu3", false, false, 0.0) == "" and g.kho.so("riu3")["cong"] < g.DO.all["riu3"]["so"]["cong"] * (1.0 + 4 * g.kho.MOI_CAP), "mon nut thi yeu di va khong dap tiep duoc")
	dat(g.kho.va_nut("riu3") and not g.kho.nut("riu3") and g.nang.n("vl", "dava") == 6, "va lanh bang Da Va")
	while g.kho.cap_dap("riu3") < 10:
		g.kho.dap("riu3", false, false, 0.0)
	dat(g.kho.dap("riu3", false, false, 0.0) == "" and int(g.st["items"]["riu3"]) == 1, "+10 la het")
	var xu0: int = g.kho.xu()
	g.st["items"]["riu4"] = 1
	dat(g.kho.chuyen("riu3", "riu4") and g.kho.cap_dap("riu4") == 9 and g.kho.cap_dap("riu3") == 0 and g.kho.xu() < xu0, "chuyen cap sang riu moi, hao mot cap")
	dat(not g.kho.chuyen("riu4", "ao1"), "khong chuyen sang loai khac")
	g.st["xu"] = 0
	dat(g.kho.dap("ao1", false, false) == "" and g.kho.xu() == 0, "het xu thi khong dap duoc")
	g.st["items"]["riu4"] = 1
	g.nang.bot("riu4")
	dat(g.kho.cap_dap("riu4") == 0, "mat mon do thi cap dap cung het, khong de lai cho mon sau")

func _he() -> void:
	moi()
	mac(["riu3.kim", "ao3.kim", "da3.kim", "ngoc3n.kim"])
	dat(g.kho.hao.is_empty() and g.kho.he_dem == {"kim": 4}, "bon mon Kim chua co hao quang")
	var h0: float = g.g("chi")
	g.st["items"]["dong3n.kim"] = 1
	g.wear("dong3n.kim")
	dat(g.st["wear"]["nhan2"] == "dong3n.kim" and g.kho.hao == ["kim"] and g.g("chi") >= h0 + 8.0, "du nam mon Kim: hao quang va chi mang +8")
	dat(g.kho.khac("Mộc") == 20.0 and g.kho.khac("Hỏa") == 0.0, "  danh quai Moc +20%, quai khac khong doi")
	mac(["riu4.kim.moc", "ao4.kim.moc", "ngoc4.kim.moc", "ly4n.kim.moc"])
	g.st["items"]["mua4n.kim.moc"] = 1
	g.wear("mua4n.kim.moc")
	dat(g.kho.hao.size() == 2 and g.kho.khac("Mộc") == 25.0 and g.kho.khac("Thổ") == 25.0, "nam mon hai he: hai hao quang, khong qua 25%")
	dat(g.rieng.has("rong") and g.rieng.has("mua") and g.rieng.has("set"), "  mon co he van giu phep rieng")
	g.st["xu"] = 100000
	g.st["da"] = {"hoa3": 3}
	g.st["dap"]["riu4.kim.moc"] = 6
	g.st["kham"]["riu4.kim.moc"] = ["kim1"]
	var to: String = g.kho.doi_he("riu4.kim.moc", "kim", "hoa")
	dat(to == "riu4.moc.hoa" and g.st["wear"]["vu"] == to and g.kho.cap_dap(to) == 6 and g.st["kham"][to] == ["kim1"] and not g.st["items"].has("riu4.kim.moc") and g.nang.n("da", "hoa3") == 0, "doi he: giu cap dap, da kham, dang deo")
	dat(g.kho.doi_he("ao3", "kim", "hoa") == "", "mon khong he thi khong doi duoc")
	mac(["ngoc3n"])
	g.wear("ngoc3n")
	dat(g.st["wear"]["nhan"] == "ngoc3n" and g.st["wear"]["nhan2"] == "", "mot chiec nhan khong deo hai tay")

func _va() -> void:
	moi()
	g.st["items"] = {"riu1": 1, "ao1": 1, "com1": 5, "riu3": 12, "riu3.hoa": 2, "gay3": 3}
	g.st["dap"] = {"gay3": 2}
	dat(g.spare(3).size() == 12, "mon co he, mon da dap khong bi dem di va")
	dat(g.merge_up(3) == "", "thieu nguyen lieu thi khong va")
	g.st["vl"] = {"dava": 6, "keo": 3}
	var got: String = g.merge_up(3)
	dat(g.DO.all[got]["cap"] == 4 and g.st["items"]["riu3"] == 2 and g.nang.n("vl", "keo") == 0, "va 10 Quy ra " + g.DO.all[got]["ten"])
	g.st["items"]["riu4"] = 20
	g.st["vl"] = {"dava": 99, "keo": 99, "hon": 99}
	dat(g.merge_up(4) == "" and g.st["items"]["riu4"] >= 20, "do Vang khong va len Do")

func _an() -> void:
	moi()
	var a = g.arena
	g.st["items"] = {"riu1": 1, "ao1": 1, "com1": 2, "pho3": 1}
	g._sum()
	a.begin([["dacon"]])
	g.arena.foes[0]["pos"] = Vector2(500, 300)
	dat(a.rice == 2, "mang 2 phan thi vao tran an duoc 2")
	a.hero["hp"] = 10.0
	a.eat()
	await g.get_tree().process_frame
	dat(g.st["items"]["com1"] == 1 and a.hero["hp"] > 10.0, "an mot phan mat mot phan")
	a.hero["hp"] = 10.0
	a.hero["state"] = ""
	a.eat()
	dat(not g.st["items"].has("com1") and g.st["wear"]["an"] == "pho3", "het com thi sang pho")
	a.hero["hp"] = 10.0
	a.hero["state"] = ""
	a.rice = maxi(a.rice, 1)
	a.eat()
	dat(g.st["wear"]["an"] == "" and a.rice == 0, "het sach thi khong con nut an")
	g.hud.queue_redraw()
	await g.get_tree().process_frame
	a.eat()
	dat(g.st["wear"]["an"] == "", "  bam an khi het khong loi")
	a._end(false)
	dat(g.nang.sao_khong("com1", "kim1") != "", "do an khong kham duoc")
	g.kho.ba_goi()
	dat(g.st["items"]["com1"] == 5 and g.st["wear"]["an"] == "com1", "ba La goi cho nam phan")
	g.kho.ba_goi()
	dat(g.st["items"]["com1"] == 5, "  khong xin them khi con du")

func _phep() -> void:               # chay that moi phep, moi hao quang: khong loi, co tac dung
	var a = g.arena
	for id in g.DO.goc:
		if g.DO.goc[id]["cap"] < 4 or g.DO.goc[id]["o"] == "an":
			continue
		moi()
		mac([id])
		g._dummies()
		g.phep.vao_tran()
		a.khi = 80.0
		for i in 12:
			a.hero["combo"] = i % 3
			a.hero["hit"] = []
			a.hero["dir"] = Vector2.RIGHT
			a._slash()
		a.cast(0)
		for i in 30:
			a.step(0.05)
		a.hero["safe"] = 0.0
		a.hero["inv"] = 0.0
		a.hit_hero(5.0, Vector2.RIGHT)
		dat(a.stats["dealt"] > 0.0 if a.stats.has("dealt") else a.foes.any(func(f: Dictionary) -> bool: return f["hp"] < 5000.0), "phep cua %s chay duoc" % id)
	moi()
	mac(["ly4n"])
	dat(g.phep.chi_mang() == 2.0, "nhan rong: chi mang gap doi")
	mac(["caong4n"])
	g._dummies()
	a.hero["tro"] = 0.0
	g.phep.vao_tran()
	dat(a.hero["tro"] == 40.0, "nhan ca Ong: khien 40")
	mac(["sat4"])
	g._dummies()
	g.phep.vao_tran()
	var hp: float = a.hero["hp"]
	a.hero["safe"] = 0.0
	a.hero["inv"] = 0.0
	a.hit_hero(30.0, Vector2.RIGHT)
	dat(a.hero["hp"] == hp, "giap sat do han don dau")
	a.hero["inv"] = 0.0
	a.hero["safe"] = 0.0
	a.hit_hero(30.0, Vector2.RIGHT)
	dat(a.hero["hp"] < hp, "  don sau van dau")
	for h in g.DO.HE:
		moi()
		mac(["riu3." + h, "ao3." + h, "da3." + h, "ngoc3n." + h])
		g.st["items"]["dong3n." + h] = 1
		a._end(false)
		g.wear("dong3n." + h)
		g._dummies()
		g.phep.vao_tran()
		a.hero["hp"] = 50.0
		for i in 80:
			a.foes[0]["pos"] = Vector2(a.hero["pos"]) + Vector2(30, 0)
			g.phep.nhip(0.05)
		var co: bool = {"kim": a.foes.any(func(f: Dictionary) -> bool: return f["hp"] < 5000.0), "hoa": a.foes[0]["hp"] < 5000.0, "tho": a.foes[0]["hp"] < 5000.0, "moc": a.hero["hp"] > 50.0, "thuy": a.foes[0].get("cham", 0.0) > 0.0}[h]
		dat(g.kho.hao == [h] and co, "hao quang %s co tac dung" % h)

func _bo() -> void:
	moi()
	mac(["riu3", "ao3"])
	g.kho.luu_bo(0)
	mac(["gay3", "ao2", "ngoc3n"])
	g.kho.luu_bo(1)
	g.st["wear"]["an"] = "com1"
	dat(g.kho.mac_bo(0) == 5 and g.st["wear"]["vu"] == "riu3" and g.st["wear"]["ao"] == "ao3" and g.st["wear"]["nhan"] == "" and g.st["wear"]["an"] == "com1", "doi ca bo mot lan bam, do an giu nguyen")
	g.kho.bo_ke()
	dat(g.st["wear"]["vu"] == "gay3" and g.kho.dang_mac(1), "nut doi nhanh sang bo ke")
	g.st["items"].erase("riu3")
	g.kho.mac_bo(0)
	dat(g.st["wear"]["vu"] == "gay3" and g.st["wear"]["ao"] == "ao3", "mon khong con thi giu mon dang deo")
	dat(g.kho.mac_bo(4) == -1, "bo trong thi khong lam gi")

func _luu() -> void:
	moi()
	mac(["riu4.kim.hoa", "ly4n"])
	g.st["dap"]["ly4n"] = 7
	g.kho.luu_bo(2)
	g.st["xu"] = 1234
	g.cuoi.them("trau")
	g._save()
	var giu: Array = [g.st["wear"].duplicate(), g.st["bo"].duplicate(true)]
	dat(g._load() and g.st["wear"] == giu[0] and g.kho.cap_dap("ly4n") == 7 and g.st["xu"] == 1234 and g.st["cuoi"] == "trau" and g.st["bo"].size() == 3 and g.st["bo"][2]["wear"] == giu[1][2]["wear"], "luu va mo lai du do moi")
	# file cu: do an co da kham, so luong do an nho
	var cu := {"stage": 9, "party": [], "call": [], "met": [], "room": "nui", "x": 300, "y": 250, "items": {"riu3": 1, "ao1": 1, "nieu4": 1, "com1": 2}, "wear": {"vu": "riu3", "ao": "ao1", "bua": "", "an": "nieu4"}, "kham": {"nieu4": ["kim1", "hoa2"], "riu3": ["moc1"]}, "da": {"kim1": 1}, "vl": {}}
	var f := FileAccess.open(g.save_path, FileAccess.WRITE)
	f.store_string(JSON.stringify(cu))
	f.close()
	dat(g._load() and g.st["wear"] == {"vu": "riu3", "ao": "ao1", "bua": "", "nhan": "", "nhan2": "", "an": "nieu4"}, "file cu mo duoc: %s" % g.st["wear"])
	dat(g.st["items"]["nieu4"] == 8 and g.nang.n("da", "kim1") == 2 and g.nang.n("da", "hoa2") == 1 and not g.st["kham"].has("nieu4") and g.st["kham"]["riu3"] == ["moc1"] and g.st["xu"] == 300, "  do an thanh 8 phan, da tren do an ve gui, duoc 300 xu")
	g._save()
	dat(g._load() and g.st["items"]["nieu4"] == 8 and g.st["xu"] == 300, "  mo lai lan nua khong nhan them")

func _cuoi() -> void:
	moi()
	for k in g.cuoi.DS:
		g.cuoi.them(k)
		g.cuoi.chon(k)
		g._sum()
		g.arena.queue_redraw()
		await g.get_tree().process_frame
		dat(g.cuoi.bat() and g.cuoi.nhanh() > 1.2, "cuoi %s: nhanh %d%%" % [g.cuoi.DS[k]["ten"], g.cuoi.DS[k]["toc"]])
		await g._shot("cuoi_" + k)
	g.arena.begin([["dacon"]])
	dat(not g.cuoi.bat() and g.cuoi.nhanh() == 1.0, "vao tran thi xuong dat")
	g.arena._end(false)
	g.cuoi.ke()
	dat(g.st["cuoi"] == "" and not g.cuoi.bat(), "bam nut thi xuong")
	g.cuoi.ke()
	dat(g.st["cuoi"] != "", "bam lan nua thi len lai con cu")

func _bang() -> void:
	moi()
	var t = g.tui
	mac(["riu4.kim.hoa", "ao4.kim", "rua4.kim", "ly4n.kim"])
	g.st["items"]["mua4n.kim"] = 1
	g.wear("mua4n.kim")
	g.st["dap"] = {"riu4.kim.hoa": 7}
	g.kho.luu_bo(0)
	g.kho.luu_bo(3)
	for id in ["rong5.kim.tho", "no5", "nguyet5"]:
		g.st["items"][id] = 1
	g._open_bag()
	for k in ["do", "bo", "kham", "che"]:
		t._sang(k)
		await g.get_tree().create_timer(0.15).timeout
		dat(t.loi_bo_cuc() == "", "the %s gon gang %s" % [k, t.loi_bo_cuc()])
		await g._shot("kho_" + k)
	t.bo_chon = 0
	t._sang("bo")
	await g._bam(g._nut("Lưu bộ đang mặc"))
	dat(g.kho.dang_mac(0), "luu bo bang nut")
	t.xem_do("rong5.kim.tho", 0)
	await g.get_tree().create_timer(0.1).timeout
	dat(t.loi_bo_cuc() == "", "xem do Do " + t.loi_bo_cuc())
	await g._shot("kho_do_do")
	t.xem_do("", 3)
	await g.get_tree().create_timer(0.1).timeout
	dat(t.loi_bo_cuc() == "", "bang va " + t.loi_bo_cuc())
	await g._shot("kho_va")
	g._close_overlay()
	g.st["met"] = ["Sơn Tinh", "Thánh Gióng", "Thạch Sanh"]
	var co := 0
	for r in g.roster:
		co += int(g.tro_thu.hinh_cua(r["nhanvat"]) != "")
	dat(co == g.roster.size(), "tro thu co hinh: %d/%d" % [co, g.roster.size()])
	g._open_book()
	var ds: ItemList = g.overlay.find_children("*", "ItemList", true, false)[0]
	for i in [0, 1, 5, 60, 118]:
		ds.select(i)
		ds.item_selected.emit(i)
		await g.get_tree().create_timer(0.35).timeout
		await g._shot("tro_thu%d" % i)
	g._close_overlay()

func _vukhi() -> void:              # sat thuong moi giay tung loai vu khi vao mot con va vao bay
	var a = g.arena
	for k in ["riu3", "gay3", "dao3", "no3", "kiem3", "giao3", "chuy3", "quat3", "cung3", "dao3s", "lieu3", "riu4", "no4", "kiem4", "chuy4", "dao4s", "giao4", "gay4n", "quat4", "cung4", "riu5", "kiem5", "no5", "giao5"]:
		var ra := []
		for so in [1, 5]:
			moi()
			mac([k])
			seed(7)
			g._dummies()
			while a.foes.size() > so:
				a.foes.pop_back()
			while a.foes.size() < so:
				var f: Dictionary = a.foes[0].duplicate(true)
				a.foes.append(f)
			for f in a.foes:
				f["hp"] = 900000.0
				f["max"] = 900000.0
			g.phep.vao_tran()
			var t := 0.0
			while t < 20.0:
				for i in a.foes.size():
					a.foes[i]["pos"] = Vector2(a.hero["pos"]) + Vector2.from_angle((i - (so - 1) / 2.0) * 0.5) * 26.0
					a.foes[i]["stun"] = 9.0
				g.press("danh", true)
				a.step(1.0 / 60.0)
				t += 1.0 / 60.0
			var mat := 0.0
			for f in a.foes:
				mat += 900000.0 - f["hp"]
			ra.append(mat / 20.0)
			a._end(false)
		print("  %-6s mot con %5.1f/giay, nam con %6.1f/giay" % [k, ra[0], ra[1]])

func _hinh() -> void:               # hao quang tung he va cam tung loai vu khi, de nhin
	for h in ["kim", "moc", "thuy", "hoa", "tho", "hoa.tho"]:
		moi()
		var hai: bool = h.contains(".")
		mac(["riu4." + h, "ao4." + h, "ngoc4." + h, "ly4n." + h] if hai else ["riu3." + h, "ao3." + h, "da3." + h, "ngoc3n." + h])
		var n: String = ("mua4n." if hai else "dong3n.") + h
		g.st["items"][n] = 1
		g.wear(n)
		g.toasts.clear()
		g.arena.pops.clear()
		g.lop.don()
		await g.get_tree().create_timer(1.6).timeout
		dat(g.kho.hao.size() == (2 if hai else 1), "hao quang " + h)
		await g._shot("hao_" + h.replace(".", "_"))
	for k in ["no4", "kiem4", "chuy4", "dao4s", "giao4", "quat4", "cung4", "lieu3"]:
		moi()
		mac([k])
		g._dummies()
		await g.get_tree().create_timer(1.2).timeout
		g.lop.don()
		g.toasts.clear()
		g.arena.hero["combo"] = 2
		g.press("danh", true)
		await g.get_tree().create_timer(0.12).timeout
		dat(true, "cam " + k)
		await g._shot("cam_" + k)
	moi()                           # nut ben trai: khong nut nao de chu cua nut khac
	g.st["stage"] = 20
	g.enter("lang", Vector2(300, 250))
	g.st["thu"] = ["trau"]
	g.st["cuoi"] = "trau"
	g.kho.luu_bo(0)
	g.kho.luu_bo(1)
	g.toasts.clear()
	await g.get_tree().create_timer(0.3).timeout
	var n: Array = g.hud.buttons()
	var de := ""
	for a in n:
		for b in n:
			if a != b and a.has("ten") and absf(a["pos"].x - b["pos"].x) < 30.0 and b["pos"].y > a["pos"].y and b["pos"].y - b["r"] < a["pos"].y + a["r"] + 9.0:
				de += " %s/%s" % [a["id"], b["id"]]
	dat(de == "" and not n.is_empty(), "nut ben trai khong de chu%s (%d nut)" % [de, n.size()])
	await g._shot("hud_thu")

func _hinh_cuoi() -> void:          # tung con thu cuoi luc dang chay
	moi()
	g.enter("lang", Vector2(300, 250))
	g.st["thu"] = g.cuoi.DS.keys()
	await g.get_tree().create_timer(2.2).timeout
	for k in g.cuoi.DS:
		g.st["cuoi"] = k
		g._sum()
		g.toasts.clear()
		g.arena.hero["pos"] = Vector2(300, 250)
		Input.action_press("ui_right") if InputMap.has_action("ui_right") else null
		await g.get_tree().create_timer(0.35).timeout
		dat(g.cuoi.bat() and g.art.spr.has("c_" + k), "cuoi " + k)
		await g._shot("cuoi_" + k)
	Input.action_release("ui_right")
