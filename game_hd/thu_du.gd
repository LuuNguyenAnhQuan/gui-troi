extends RefCounted
# --part=du: do du cua boss san, dau vinh vien, da Thanh, loi nhac sau hai lan thua boss, luu va doc lai.
# --part=dudoL (L = 1..10): do 12 boss o do L voi ban luu DU_LUU (moi boss mot tran, ne duoc khoang 78%), in dong DO DU. DU_CON=0..3: chi lam mot phan tu so boss.
# --part=duanh: anh bang chon va so.
var g
var a
var v

func dat(ok: bool, s: String) -> void:
	g._check(ok, s)

func cho(s: float) -> void:
	var t: float = g.clock
	while g.clock - t < s:
		await g.get_tree().process_frame

func chay(game, part: String) -> void:
	g = game
	a = g.arena
	v = a.v9
	g.bot = false
	g.st = g._new_state()
	g.st["stage"] = 53
	g.st["che"] = "pl"
	g.st["vo"] = g.VO.ORDER.duplicate()
	g.st["mon"] = "hoa"
	g.st["party"] = ["coc", "gau", "cop"]
	g._sum()
	g.enter("xom", Vector2(g.maps["xom"]["start"][0], g.maps["xom"]["start"][1]))
	g.busy = false
	if part == "du":
		await _luat()
		await _da()
		await _nhac()
	elif part == "duanh":
		await _anh()
	else:
		await _do(int(part.substr(4)))

func _thang() -> void:                  # dang trong tran: cho boss guc
	await cho(0.3)
	a.foes[0]["hp"] = 1.0
	a._hurt(a.foes[0], 50.0, "Kim", Vector2.ZERO)
	await cho(1.0)

func _luat() -> void:
	g.st["stage"] = 52
	dat(v.du_cao() == 0 and not v.du_mo(), "chua ket truyen: chua co do du")
	v.chon_du(3)
	dat(v.du() == 0, "  khong chon duoc")
	g.st["stage"] = 53
	dat(v.du_cao() == 1, "ket truyen: mo do 1")
	v.chon_du(9)
	dat(v.du() == 1, "chi chon toi do dang mo")
	g.st["hung"] = {"babi": 2, "mada": 1}
	dat(v.du_cao() == 1, "hai boss chua du de mo do 2")
	g.st["hung"]["hotinh"] = 1
	dat(v.du_cao() == 2, "ba boss khac nhau: mo do 2")
	var ds := {}
	for id in v.SO.BOSS: ds[id] = 99
	g.st["hung"] = ds
	dat(v.du_cao() == 10 and v.tong_dau() == 120, "du het: do 10, 120 dau, so qua to bi cat")
	g.st["hung"] = "hong"
	dat(v.du_cao() == 1 and v.tong_dau() == 0, "so hong kieu: coi nhu chua ha con nao")
	g.st["hung"] = {}
	# suc boss tang dan theo do, boss bac thap cung bi keo len
	v.chon_du(0)
	var truoc := 0.0
	for l in range(1, 11):
		v.dang_du = l
		var mau: Array = v.SO.BOSS.keys().map(func(k: String) -> float: return v.SO.BOSS[k]["hp"] * v.lv(k)[0])
		var it: float = mau.min()
		dat(it > truoc and mau.max() < it * 2.6, "do %d: mau %d toi %d" % [l, it, mau.max()])
		truoc = it
	v.dang_du = 0
	var goc: Array = v.lv("babi")
	# danh that
	var s0: int = g.pl.suc()
	await v.vao(0)
	v.chon_du(1)
	v.so()["babi"] = 1
	v.thach("babi")
	await cho(0.3)
	dat(a.foes[0]["cap"] == g.capdo.MAX and a.foes[0]["max"] > v.SO.BOSS["babi"]["hp"] * goc[0] * 3.0, "vao tran do 1: cap 60, mau %d" % a.foes[0]["max"])
	await _thang()
	dat(v.hung("babi") == 1 and v.dang_du == 0, "thang: ghi so, het tran thi thoi du")
	dat(g.nang.n("vl", "loi") == v.du_loi(1) + 1, "roi %d Loi Than (lan dau them 1)" % g.nang.n("vl", "loi"))
	dat(is_equal_approx(v.tong_dau(), 1), "mot dau")
	var c0: float = g.g("cong")
	g.st["hung"] = {"babi": 1, "mada": 5}
	g._sum()
	dat(is_equal_approx(g.g("cong") - c0, 2.0), "moi dau cong 0,4%% sat thuong (%.2f)" % (g.g("cong") - c0))
	dat(g.pl.suc() > s0, "suc manh tang")
	g.st["hung"] = {"babi": 1}
	# danh lai do cu: van roi loi, khong them dau
	v.hoi.clear()
	var l0: int = g.nang.n("vl", "loi")
	v.thach("babi")
	await _thang()
	dat(v.tong_dau() == 1 and g.nang.n("vl", "loi") == l0 + v.du_loi(1), "danh lai: khong them dau, van roi loi")
	# thua
	v.hoi.clear()
	v.thach("babi")
	await cho(0.3)
	a.hero["hp"] = 0.0
	await cho(0.6)
	dat(not a.fighting and v.dang_du == 0 and v.con_hoi("babi") <= 0.0, "thua: tra ve binh thuong, thach lai duoc ngay")
	# boss thuong va thap khong bi anh huong
	v.chon_du(0)
	v.thach("babi")
	await cho(0.3)
	dat(a.foes[0]["max"] == roundf(v.SO.BOSS["babi"]["hp"] * goc[0] * g.capdo.he_quai(g.capdo.VUNG_SAN[0])), "boss thuong y nhu cu")
	await _thang()
	v.chon_du(1)
	g._save()
	dat(g._load() and v.hung("babi") == 1 and v.du() == 1, "luu, doc lai con nguyen")
	dat(typeof(g.st["hung"]) == TYPE_DICTIONARY, "  dung kieu")
	v.chon_du(0)

func _da() -> void:
	g.st["da"] = {"kim3": 11, "kim4": 1}
	g.st["vl"].erase("loi")
	dat(g.nang.ghep("kim3") == "", "khong co Loi Than thi khong nung duoc")
	g.nang.add("vl", "loi", 7)
	dat(g.nang.ghep_duoc("kim3") == 1, "7 loi: nung duoc mot vien")
	dat(g.nang.ghep("kim3", false, 0.0) == "kim4" and g.nang.n("da", "kim3") == 6 and g.nang.n("vl", "loi") == 1 and g.nang.n("da", "kim4") == 2, "nung: tru 5 da, 6 loi, duoc mot vien Thanh")
	dat(g.nang.ghep("kim4") == "", "bac Thanh la cao nhat")
	g.st["da"]["hoa1"] = 3
	dat(g.nang.ghep("hoa1", false, 99.9) == "vo" and g.nang.n("da", "hoa1") == 1 and g.nang.co_ghep("hoa1") == 85, "ghep lieu hong: vo con mot vien, lan sau de hon")
	g.st["da"]["hoa1"] = 7
	dat(g.nang.ghep("hoa1", true, 99.9) == "hoa2" and g.nang.n("da", "hoa1") == 3, "ghep chac: bon vien, luon duoc")
	dat(g.nang.ghep("hoa1", false, 0.0) == "hoa2", "ghep lieu: ba vien lay mot")
	for m in g.nang.DA:
		dat(g.art.spr.has("da_" + m + "4") and g.nang.DA[m]["v"][4] > g.nang.DA[m]["v"][3], "da %s: co hinh, manh hon bac Troi" % g.nang.ten_cua("da", m + "4"))
	dat(g.art.spr.has("vl_loi") and g.bht.gia_ban("vl", "loi") == 0, "Loi Than co hinh, khong ban")
	dat(not g.bht.BUA.has("loi") and not g.bht.DOI.has("loi"), "Loi Than khong mua, khong doi duoc bang xu")
	# tu kham: co da va loi thi tu nung, khong mat vien nao vo ly
	g.st["items"]["riu4"] = 1
	g.st["wear"]["vu"] = "riu4"
	g.st["kham"] = {"riu4": ["kim3", "hoa3", "tho3"]}
	g.st["da"] = {"kim3": 6, "hoa3": 9, "tho3": 2}     # mot vien Trang vao ao truoc
	g.st["vl"]["loi"] = 13
	g._sum()
	g.gon.tu_kham()
	dat(g.st["kham"]["riu4"].has("kim4") and g.st["kham"]["riu4"].has("hoa4") and g.st["kham"]["riu4"].has("tho3"), "kham giup: nung va thay %s" % [g.st["kham"]["riu4"]])
	dat(g.nang.n("vl", "loi") == 1 and g.nang.n("da", "kim3") == 1 and g.nang.n("da", "hoa3") == 5, "  dung so: loi %d, da %s" % [g.nang.n("vl", "loi"), g.st["da"]])
	g._save()
	dat(g._load() and g.st["kham"]["riu4"].has("kim4"), "luu, doc lai van con da Thanh")

func _nhac() -> void:
	dat(g.gon.boss_cua([["khi", "khi"]]) == "" and g.gon.boss_cua([["khi"], ["laodo"]]) == "laodo", "nhan ra tran boss")
	dat(g.gon.suc_can("laodo") == 265, "Lao Do can 265")
	g.st["da"] = {"kim2": 2, "moc2": 2}
	g.st["kham"] = {}
	g._sum()
	g.gon._luc = -1.0
	var s: String = g.gon.loi_thua("laodo", 2)
	dat(s.contains("Lão Dở 2 lần") and s.contains("265") and s.contains("đeo đồ, khảm đá"), "nhac ro viec: " + s)
	g.st["stage"] = 53
	await v.vao(0)
	v.hoi.clear()
	g.thua_boss.clear()
	for i in 2:
		v.thach("bamuoi")
		await cho(0.3)
		a.hero["hp"] = 0.0
		await cho(0.8)
	dat(int(g.thua_boss.get("bamuoi", 0)) == 2, "dem hai lan thua")
	v.thach("bamuoi")
	await _thang()
	dat(not g.thua_boss.has("bamuoi"), "thang thi xoa dem")

func _do(l: int) -> void:
	var d = JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("DU_LUU")))
	if typeof(d) != TYPE_DICTIONARY:
		dat(true, "khong co DU_LUU, bo qua phan do")
		return
	var moi: Dictionary = g._new_state()
	g.st = g._new_state()
	g.st.merge(d, true)
	g.kho.don(moi)
	g.kho.nap(d)
	g.capdo.don()
	var hg := {}
	for id in v.SO.BOSS: hg[id] = l - 1
	g.st["hung"] = hg
	if OS.get_environment("DU_DA") != "":      # bao nhieu vien da Thanh dang khảm
		var con := int(OS.get_environment("DU_DA"))
		for id in g.st["wear"].values():
			var lo: Array = g.st["kham"].get(id, [])
			for i in lo.size():
				if con > 0:
					lo[i] = String(lo[i]).left(-1) + "4"
					con -= 1
	g.st["items"][g.st["wear"]["an"]] = 60
	a.set_party(g.st["party"])
	g._sum()
	var con := int(OS.get_environment("DU_CON")) if OS.get_environment("DU_CON") != "" else -1
	var j := -1
	for id in v.SO.BOSS:
		j += 1
		if con >= 0 and j % 4 != con: continue
		seed(100 + j)
		v.rd.seed = 77 + j
		v.hoi.clear()
		a._end(false)
		g.busy = false
		await v.vao(v.bac_cua(id))
		g.st["du"] = l
		v.thach(id)
		await cho(0.1)
		g.bot = true
		var t: float = g.clock
		var lo_t := 0.0
		var dt := 0.0
		var con_mau := 1.0
		var thap := 1.0
		while a.fighting and g.clock - t < 300.0:
			dt = g.clock - lo_t
			if dt > 0.0:
				v.khon = 0.0 if randf() < 0.22 else 1.0
				lo_t = g.clock + randf_range(0.5, 1.3)
			var bo: Dictionary = v.con_boss()
			if not bo.is_empty(): con_mau = bo["hp"] / bo["max"]
			thap = minf(thap, a.hero["hp"] / a.hero["max"])
			await g.get_tree().process_frame
		g.bot = false
		print("DO DU %d %s suc %d/%d: %s %d giay, boss con %d%%, minh thap nhat %d%%, com con %d" % [l, id, g.pl.suc(), v.du_suc(l), "thang" if v.con_hoi(id) > 0.0 else "THUA", g.clock - t, roundi(con_mau * 100), roundi(thap * 100), a.rice])
		g.st["hung"] = hg.duplicate()
		await cho(0.5)
	dat(true, "do xong")

func _anh() -> void:
	g.st["hung"] = {"babi": 3, "mada": 2, "thienloi": 3, "quychua": 2, "hotinh": 1}
	for id in v.SO.BOSS: v.so()[id] = 12
	g._sum()
	for l in [0, 3]:
		g.st["du"] = l
		v.mo_bang()
		await cho(0.3)
		await g._shot("du%d" % l)
		g._close_overlay()
	v.mo_bang()
	v.bang._so()
	await cho(0.3)
	await g._shot("so")
	g._close_overlay()
	g.st["da"] = {"kim3": 11, "kim4": 1, "hoa4": 2, "tho4": 1, "moc4": 1, "thuy4": 1}
	g.st["vl"]["loi"] = 7
	g._open_bag()
	g.tui.chon = {"loai": "da", "id": "kim3"}
	g.tui.dung()
	await cho(0.3)
	await g._shot("tui")
	g._close_overlay()
