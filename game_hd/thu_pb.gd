extends RefCounted
# Kiem pho ban choi mot minh. pb = khoa mo, vao ra, luu, mang, thuong, di het mot pho ban that; pbd0..pbd9 = do ba boss cua tung pho ban
# voi do dung suc nen co (in dong DO); pbc = ca 14 chieu, moi chieu co bao truoc va ne duoc; pbx = anh.
var g
var a
var b
var t                                  # thu_aib: muon cach mac do dung suc

func dat(ok: bool, s: String) -> void:
	g._check(ok, s)

func cho(x: float) -> void:
	await t.cho(x)

func chay(game, part: String) -> void:
	g = game
	a = g.arena
	b = a.v9.pb
	t = load("res://thu_aib.gd").new()
	t.g = g
	t.a = a
	t.v = a.v9
	g.bot = false
	g.st = g._new_state()
	g.st["vo"] = g.VO.ORDER.duplicate()
	g.st["mon"] = "hoa"
	g.st["stage"] = 22
	g._sum()
	g.enter("xom", Vector2(g.maps["xom"]["start"][0], g.maps["xom"]["start"][1]))
	g.busy = false
	if part == "pb":
		await _luat()
	elif part.begins_with("pbd"):
		await _do(int(part.substr(3, 1)), int(part.substr(4, 1)) if part.length() > 4 else -1)
	elif part.begins_with("pbnhe"):
		await _nhe(part.substr(5))
	elif part == "pbvs":
		await _vi_sao()
	elif part == "pbleo":
		await _leo()
	elif part.begins_with("pbld"):
		await _leo_do(int(part.substr(4)))
	elif part == "pblx":                # anh Leo Doc
		t.trang_bi(125)
		g.st["stage"] = 30
		_ha_het(5)
		b.so()["leo"] = 4
		b.bang = load("res://pho_ban_bang.gd").new()
		b.bang.g = g
		b.bang.b = b
		b.bang.mo()
		await g._shot("bang")
		b.bang.chon = 10
		b.bang._ve()
		await g._shot("leo")
		g._close_overlay()
		await b.leo.vao()
		await cho(1.0)
		await g._shot("vao")
		b.leo.bua = {"vuot": 1}
		g.auto = false
		b.danh()
		await cho(1.0)
		a.v9.con_boss()["hp"] = 1.0
		await g._shot("danh")
		a._end(true)
		await cho(4.0)
		await g._shot("chonbua")
		g.auto = true
		g.chosen.emit(0)
		await cho(1.5)
		b.bang.mo()
		await g._shot("dangleo")
	elif part == "pbtl":
		await _thu_lai()
	elif part == "pbc":
		await _chieu()
	else:
		await _anh()

func _vao(i: int) -> void:
	b.so()["mo"] = i
	g.busy = false
	b._dang = false
	g._close_overlay()
	b.vao(i)
	var t0: float = g.clock
	while g.busy and g.clock - t0 < 5.0:
		await g.get_tree().process_frame

func _luat() -> void:
	dat(b.DS.size() == 10 and b.B.size() == 30, "10 pho ban, 30 boss")
	for k in b.B:
		dat(g.art.spr.has(b.B[k]["hinh"]) and a.FOES.has(b.B[k]["phu"]) and b.LUAT.has(b.B[k]["luat"]), "%s co hinh, co dan, co luat" % k)
	for i in 10:
		for q in b.DS[i]["quai"]:
			dat(a.FOES.has(q) and g.art.spr.has(q), "%s: quai %s" % [b.DS[i]["ten"], q])
		var m: Dictionary = g.maps[b.DS[i]["map"]]
		dat(b.DS[i]["cho"].all(func(c: Array) -> bool: return m["solid"][int(c[1] + 7) >> 3][int(c[0]) >> 3] == "0"), b.DS[i]["ten"] + ": cho danh khong nam trong tuong")
	g.st["stage"] = 5
	dat(not b.duoc_mo() and b.khoa(0) == "Còn 5 đoạn truyện nữa" and g.gon.con_may(b.MO_TU[0]) == "Còn 5 đoạn truyện", "dau game chua mo, noi ro con may doan")
	g.st["stage"] = 9
	g._stage(10)
	dat("Rừng Mất Ngủ" in String(g.notice[0]), "truyen toi doan 10 thi bao mo pho ban")
	g.notice = ["", 0.0]
	g._stage(14)
	dat(not "Phó bản" in String(g.notice[0]), "pho ban 2 con khoa vi chua qua pho ban 1: khong bao nham")
	g.st["stage"] = 22
	dat(b.khoa(0) == "" and b.khoa(1) != "", "mo pho ban dau, chua qua thi chua toi pho ban sau")
	t.trang_bi(75)
	g.st["stage"] = 22
	b.mo_bang()
	await g.get_tree().process_frame
	dat(g.overlay != null, "mo duoc bang chon")
	g._close_overlay()
	var tu: Array = [g.room, a.hero["pos"]]
	var seen: Array = g.st["seen"].duplicate()
	await _vao(0)
	dat(b.o() and g.maps.has("phoban"), "vao duoc pho ban")
	dat(g.st["seen"] == seen, "pho ban khong tinh la vung cot truyen")
	g._save()
	var f: Dictionary = g._doc_luu(g.save_path)
	dat(f["room"] == tu[0] and absf(f["x"] - tu[1].x) < 2.0, "luu giua pho ban: file ghi cho cu (%s)" % f["room"])
	b.ve()
	await cho(1.2)
	dat(g.room == tu[0] and not b.o() and not g.maps.has("phoban"), "bo do giua chung: ve dung cho cu")
	# dang o pho ban nay ma vao pho ban khac: nen phai doi
	await _vao(0)
	b.so()["mo"] = 1
	var nen = g._ground
	b.vao(1)
	await cho(2.0)
	dat(b.o() and b.p == 1 and g._ground != nen and b.goc[0] == tu[0], "doi thang sang pho ban khac: nen doi theo, van nho cho cu")
	b.ve()
	await cho(1.2)
	b.so()["mo"] = 0
	# dang o pho ban ma mo moi bang, roi di san than, vao pho cho: khong ket, van ve dung cho cu
	await _vao(0)
	for m in [g._open_map, g._open_bag, g._open_book, g._open_team, g._open_vo, g.nang.mo_viec, func() -> void: g._open_settings(false), func() -> void: g.press("menu", false), b.mo_bang, a.v9.mo_bang]:
		m.call()
		await cho(0.1)
		g._close_overlay()
	dat(b.o() and not g.busy, "mo het cac bang trong pho ban van choi tiep duoc")
	a.v9.vao(0)
	await cho(1.2)
	dat(a.v9.o() and not b.o() and g.st["san_ve"][0] == tu[0], "tu pho ban sang san than: nho cho cu %s" % str(g.st["san_ve"][0]))
	a.v9.ve()
	await cho(1.2)
	dat(g.room == tu[0], "san xong ve dung cho cu")
	await _vao(0)
	g.bht.vao()
	await cho(1.2)
	dat(g.bht.o() and not b.o() and not g.maps.has("phoban"), "tu pho ban sang pho cho")
	await _vao(0)
	dat(b.o(), "tu pho cho vao pho ban")
	b.ve()
	await cho(1.2)
	dat(g.bht.o(), "ve lai pho cho")
	await _vao(0)
	a.v9.vao(0)
	await cho(1.2)
	a.v9.ve()
	await cho(1.2)
	dat(g.room == tu[0], "pho cho, pho ban, san than, ve: van ve cho cu (%s)" % g.room)
	# het mang
	await _vao(0)
	b.mang = 1
	g.bot = true
	a.v9.khon = -1.0
	a.hero["pos"] = b.cho_chang()
	await cho(0.5)
	dat(a.fighting, "toi gan vong sang la vao tran")
	a._end(false)
	await cho(1.5)
	dat(not b.o() and g.room == tu[0] and not g.busy, "het mang thi ve cho cu")
	# di het mot pho ban that
	await _vao(0)
	a.v9.khon = 1.0
	var t0: float = g.clock
	while b.o() and g.clock - t0 < 200.0:
		if not a.fighting and not g.busy:
			a.hero["pos"] = b.cho_chang()
		await g.get_tree().process_frame
	await cho(0.6)
	dat(int(b.so()["mo"]) == 1 and b.tong() == 3, "robot di het pho ban dau trong %d giay, con %d mang" % [roundi(g.clock - t0), b.mang])
	dat(b.khoa(1) == "" and int(b.so()["tg"].get("0", 0)) > 0, "mo pho ban hai, ghi ky luc %s" % str(b.so()["tg"]))
	dat(not g.busy and not a.fighting and g.room == tu[0], "xong thi ve cho cu")
	dat(range(3).all(func(j: int) -> bool: return g.am_dem.get("b_pb0_%d" % j, 0) > 0 and g.am_dem.get("d_pb0_%d" % j, 0) > 0), "ba boss deu gam luc ra va keu luc ra don")
	b.mo_bang()
	await g.get_tree().process_frame
	g._close_overlay()

func _do(i: int, chi := -1) -> void:
	var suc: int = t.trang_bi(b.SUC[i])
	g.st["stage"] = maxi(b.MO_TU[i], int(g.st["stage"]))
	var ban := [g.st["party"].duplicate(), g.st["call"].duplicate()]
	print("DO %s suc %d" % [b.DS[i]["ten"], suc])
	for j in 3:
		if chi >= 0 and j != chi:
			continue
		for khon in [1.0, 0.0]:
			var tg: Array = []
			var th := 0
			for lan in (3 if khon > 0.0 else 1):
				g.st["party"] = ban[0].duplicate()
				g.st["call"] = ban[1].duplicate()
				g._sum()
				await _vao(i)
				b.chang = j
				seed(100 + lan + i * 10)
				var c: Vector2 = b.cho_chang()
				a.hero["pos"] = b._dat(c + Vector2(0, 74))
				var k: String = b.ma(i, j)
				var kq := [false]
				g.busy = true
				_tran(k, c, kq)
				await cho(0.1)
				g.bot = true
				a.v9.khon = khon
				a.v9.dem = {"trung": 0, "don": 0, "ne": 0}
				var t0: float = g.clock
				var han := 1.0
				var mau := 1.0
				while a.fighting and g.clock - t0 < 200.0:
					var bo: Dictionary = a.v9.con_boss()
					if not bo.is_empty():
						han = bo["hp"] / bo["max"]
					mau = a.hero["hp"] / a.hero["max"]
					await g.get_tree().process_frame
				var thang: bool = kq[0]
				if a.fighting:
					a._end(false)
				await cho(0.3)
				thang = kq[0]
				th += int(thang)
				tg.append("%d%s trung %d/%d" % [roundi(g.clock - t0), " hp%d%%" % roundi(mau * 100) if thang else "x(boss con %d%%)" % roundi(han * 100), a.v9.dem["trung"], a.v9.dem["don"]])
				g.busy = false
			print("DO %s %-20s %-8s %s thang %d %s" % [b.ma(i, j), b.B[b.ma(i, j)]["name"], b.B[b.ma(i, j)]["luat"], "ne" if khon > 0.0 else "khong_ne", th, tg])
			if khon > 0.0:
				dat(th >= 2, "%s: biet ne thi thang" % b.B[b.ma(i, j)]["name"])

func _nhe(chi: String) -> void:                   # khung hinh ton bao lau tren CPU, muc hinh day du va muc nhe
	for k in [[0, 0], [1, 2], [6, 2], [7, 2], [8, 2], [9, 2]]:
		if chi != "" and int(chi) != k[0]:
			continue
		for nhe in [false, true]:
			g.hinh_nhe = nhe
			t.trang_bi(b.SUC[k[0]])
			await _vao(k[0])
			b.chang = k[1]
			g.busy = true
			seed(5)
			a.hero["pos"] = b._dat(b.cho_chang() + Vector2(0, 74))
			_tran(b.ma(k[0], k[1]), b.cho_chang(), [false])
			await cho(0.1)
			g.bot = true
			a.v9.khon = 1.0
			var ds: Array = []
			var t0: float = g.clock
			while a.fighting and g.clock - t0 < (25.0 if chi == "" else 8.0):
				var u := Time.get_ticks_usec()
				await g.get_tree().process_frame
				ds.append((Time.get_ticks_usec() - u) / 1000.0)
			if a.fighting:
				a._end(false)
			await cho(0.4)
			g.busy = false
			ds.sort()
			print("NHE pb%d_%d %s: giua %.2f ms, 95%% %.2f, 99%% %.2f, to nhat %.1f (%d khung)" % [k[0], k[1], "nhe" if nhe else "du ", ds[ds.size() / 2], ds[ds.size() * 95 / 100], ds[ds.size() * 99 / 100], ds[-1], ds.size()])
	g.hinh_nhe = false
	dat(true, "do xong")

func _vi_sao() -> void:               # thua thi noi dung ten don, va meo dung loai don
	var la := {}
	for x in [[0, "babi"], [2, "hotinh"], [4, "nhaptrang"], [5, "quychua"], [-1, "pb1_1"], [-1, "pb7_2"], [-1, "pb8_2"]]:
		if x[0] >= 0:
			t.trang_bi(t.GIUA[x[0]])
			t.vao(x[0])
			await t.vao_tran(x[1])
		else:
			var i := int(x[1].substr(2, 1))
			t.trang_bi(b.SUC[i])
			await _vao(i)
			b.chang = int(x[1].substr(4, 1))
			g.busy = true
			a.hero["pos"] = b._dat(b.cho_chang() + Vector2(0, 74))
			_tran(x[1], b.cho_chang(), [false])
			await cho(0.1)
		var ho: Dictionary = a.v9.bo(x[1])
		var ten: Array = ho["chieu"].map(func(c: Array) -> String: return c[1]) if ho.has("chieu") else a.v9.SO.TEN_DON.values().map(func(c: Array) -> String: return String(c[0]).trim_suffix("!"))
		g.bot = false
		var t0: float = g.clock
		while a.fighting and g.clock - t0 < 40.0:
			a.hero["guard"] = 0.0
			await g.get_tree().process_frame
		if a.fighting:
			a._end(false)
		var loi: String = a.vs.loi()
		print("VS %s: %s" % [ho["name"], loi])
		dat((ten + ["hơi nóng", "đòn của"]).any(func(n: String) -> bool: return n in loi) and "Mẹo: " in loi, "%s: noi duoc ten don" % x[1])
		la[loi.get_slice("Mẹo: ", 1)] = 1
		await cho(0.5)
		g.busy = false
		a.hero["hp"] = a.hero["max"]
	dat(la.size() >= 4, "meo khac nhau theo don (%d)" % la.size())

func _tran(k: String, c: Vector2, kq: Array) -> void:
	kq[0] = await g.fight([[k]], {"kind": "sanb", "id": k, "mid": c + Vector2(0, -16), "ra": c + Vector2(0, -12)})
	a.v9.ds.clear()

func _chieu() -> void:                 # moi chieu: dung yen thi an don, robot ne thi an it han
	t.trang_bi(125)
	g.st["stage"] = 30
	g.st["party"] = []
	g.st["call"] = []
	var thay := {}
	for k in b.B:
		for x in b.B[k]["chieu"]:
			if not thay.has(x[0]):
				thay[x[0]] = [k, x]
	dat(thay.size() >= 18, "%d loai chieu" % thay.size())
	for m in thay:
		var k: String = thay[m][0]
		var i := int(k.substr(2, 1))
		await _vao(i)
		b.chang = 0
		var c: Vector2 = b.cho_chang()
		var kq := [false]
		g.busy = true
		_tran(k, c, kq)
		await cho(0.2)
		g.bot = true
		a.v9.chi_ne = true
		var ra: Array = []
		for ne in [-1.0, 1.0]:
			a.v9.khon = ne
			a.v9.dem["trung"] = 0
			for lan in 3:
				var f: Dictionary = a.v9.con_boss()
				if f.is_empty():
					break
				for q in a.foes.duplicate():
					if q != f:
						a.foes.erase(q)
				a.v9.ds.clear()
				f["hp"] = f["max"]
				f["kh"] = 0.0
				f["pos"] = b._san(c)
				a.hero["pos"] = b._dat(c + Vector2(0, 50))
				a.hero["hp"] = a.hero["max"]
				a.hero["cd"] = 0.0
				f["state"] = "bao"
				f["move"] = "pb"
				f["t"] = 99.0
				b._chieu(f, m, int(thay[m][1][2].get("n", 0)), 1.0)
				await cho(4.2 if m != "khien" else 7.5)
			ra.append(a.v9.dem["trung"])
		a.v9.chi_ne = false
		a._end(false)
		await cho(0.3)
		if m in ["goi", "phan", "hoi"]:
			dat(true, "%s chay duoc" % m)
		else:
			dat(ra[0] >= 1 and ra[1] < ra[0], "chieu %s: dung yen trung %d, biet ne trung %d (3 lan)" % [m, ra[0], ra[1]])

func _anh() -> void:
	g.troi.on = true
	t.trang_bi(215)
	g.st["stage"] = 52
	b.so()["mo"] = 9
	b.so()["lan"] = {"pb0_0": 3, "pb0_1": 1, "pb8_0": 2}
	b.mo_bang()
	b.bang.chon = 8
	b.bang._ve()
	await cho(0.3)
	await g._shot("bang")
	g._close_overlay()
	for i in 10:
		await _vao(i)
		if i == 0:
			await cho(0.8)
			await g._shot("vao")
		for j in 3:
			b.chang = j
			b.p = i
			var c: Vector2 = b.cho_chang()
			a.hero["pos"] = b._dat(c + Vector2(30, 60))
			g.busy = true
			_tran(b.ma(i, j), c, [false])
			await cho(0.2)
			var f: Dictionary = a.v9.con_boss()
			a.v9.khon = -1.0
			f["i"] = j - 1
			f["t"] = 0.0
			var ds: Array = b.B[f["kind"]]["chieu"]
			f["state"] = "bao"
			f["t"] = 4.0
			var x: Array = ds[(i + j) % ds.size()]
			await cho(0.3)
			b.noi(f, x[1] + "!", "#fff0c0", 1.5)
			b._chieu(f, x[0], int(x[2].get("n", 0)), 1.0)
			a.hero["hp"] = a.hero["max"]
			await cho(0.75)
			await g._shot("pb%d_%d" % [i, j])
			a._end(false)
			await cho(0.2)

func _thu_lai() -> void:                # thua boss ngoai pho ban: hoi "Thu lai ngay", danh lai tai cho voi day mau
	g.busy = true
	g.thu_lai = true
	g.auto_picks.assign([0, 1])          # lan dau thu lai, lan sau nghi
	var x := {"xong": false, "thang": true}
	var job := {"n": [1]}
	var chay_ := func() -> void:
		x["thang"] = await g.fight([["ke"]], job)
		x["xong"] = true
	chay_.call()
	for lan in 2:
		var t0: float = g.clock
		while not a.fighting and g.clock - t0 < 8.0:
			await g.get_tree().process_frame
		dat(a.fighting and a.hero["hp"] >= a.hero["max"] and a.foes.size() == 1, "tran %d: boss moi, day mau" % (lan + 1))
		a.job["n"].append(2)
		a.hero["hp"] = 1.0
		await cho(0.3)
		a._end(false)
		t0 = g.clock
		while a.fighting and g.clock - t0 < 5.0:
			await g.get_tree().process_frame
	var t1: float = g.clock
	while not x["xong"] and g.clock - t1 < 8.0:
		await g.get_tree().process_frame
	dat(x["xong"] and not x["thang"] and g.auto_picks.is_empty(), "chon Nghi da thi thoi, tinh la thua")
	dat(job["n"] == [1], "tran sau khong bi dinh trang thai cua tran truoc")
	g.thu_lai = false
	g.busy = false

func _cho_ranh(x: float) -> void:
	var t0_: float = g.clock
	while (g.busy or b._dang) and g.clock - t0_ < x:
		await g.get_tree().process_frame

func _ha_het(mo: int) -> void:           # coi nhu da ha het boss cua `mo` pho ban dau
	b.so()["mo"] = mo
	for i in mo:
		for j in 3:
			b.so()["lan"][b.ma(i, j)] = 1

func _leo() -> void:                     # Leo Doc: mo khoa, boc boss, bua co tac dung that, thuong moc, het mang thi ve
	var L = b.leo
	t.trang_bi(125)
	g.st["stage"] = 30
	_ha_het(2)
	dat(not L.mo_duoc(), "chua qua 3 pho ban thi chua mo Leo Doc")
	_ha_het(4)
	dat(L.mo_duoc() and L.ds_boss().size() == 12, "qua 4 pho ban: boc trong 12 boss")
	var mau0: float = a.hero["max"]
	var tu: Array = [g.room, a.hero["pos"]]
	b.mo_bang()
	await g.get_tree().process_frame
	var nut: Array = g.overlay.find_children("leodoc", "Button", true, false)
	dat(nut.size() == 1, "bang pho ban co nut Leo Doc")
	nut[0].pressed.emit()
	await g.get_tree().process_frame
	g.overlay.find_children("vaoleo", "Button", true, false)[0].pressed.emit()
	await cho(0.3)
	await _cho_ranh(5.0)
	dat(b.o() and L.dang() and b.mang == 2 and L.m == 3 and g._doc_luu(g.save_path).get("room", tu[0]) == tu[0], "vao duoc, hai mang, suc theo pho ban cao nhat")
	var gap: Array = []
	var dau := 0.0
	for lan in 4:
		L.bua = {} if lan == 0 else L.bua
		var k: String = L.con
		gap.append(k)
		b.danh()
		await cho(0.2)
		var f: Dictionary = a.v9.con_boss()
		if lan in [0, 3]:
			var it: Array = a.v9.SO.IT_BAN[clampi(g.st["party"].size(), 0, 3)]
			var R: Array = b.RIENG.get(k, [1.0, 1.0])
			var goc1: float = f["max"] / (it[0] * R[0])        # da tru phan it ban, phan rieng cua con do
			if lan == 0:
				dau = goc1
			dat(f["kind"] == k and goc1 > b.MAU[3] * 0.95 and goc1 < b.MAU[3] * 1.2 * pow(1.12, lan) and absf(goc1 / dau / pow(1.12, lan) - 1.0) < 0.02, "tang %d: %s mau %d dung muc" % [lan + 1, k, f["max"]])
		f["hp"] = 0.0
		a._end(true)
		await cho(0.2)
		await _cho_ranh(6.0)
		dat(L.tang == lan + 1 and L.bua.values().reduce(func(x: int, y: int) -> int: return x + y, 0) == lan + 1 and b.chang == L.tang % 3, "xong tang %d, co %d la bua: %s" % [L.tang, lan + 1, L.chu_bua()])
		g._close_overlay()
	dat(gap[0] != gap[1] and gap[1] != gap[2] and gap[2] != gap[3], "khong gap mot con hai lan lien")
	dat(L.cao() == 4 and int(b.so()["leo_moc"]) == 3, "ghi tang cao nhat 4, nhan moc 3")
	# tung la bua
	var F := {"stun": 0.0, "ho": 0.0}
	L.bua = {}
	g._sum()
	var goc_: float = a.hero["max"]
	L.bua = {"vuot": 2, "mau": 1, "da": 2, "hoi": 1, "ban": 1}
	g._sum()
	dat(absf(L.danh_manh(F) - 1.3) < 0.001 and absf(a.hero["max"] - roundf(goc_ * 1.2)) < 1.1 and absf(L.nhe() - 0.7744) < 0.001 and L.hoi() < 0.86 and L.ban() > 1.39, "vuot, mau, da, hoi, ban: dung so")
	L.bua = {"ne": 1, "giot": 1, "lieu": 1, "ho": 1}
	a.hero["hp"] = a.hero["max"] * 0.3
	dat(absf(L.danh_manh(F) - 1.35) < 0.001 and absf(L.danh_manh({"ho": 1.0}) - 1.8225) < 0.001, "lieu, ho: dung so")
	L.ne()
	dat(a.hero["hp"] > a.hero["max"] * 0.34 and absf(L.danh_manh(F) - 1.5 * 1.35) < 0.001, "ne dep: hoi mau va danh manh 3 giay")
	L.bua = {"vuot": 3, "khi": 1}
	dat(range(30).all(func(_i: int) -> bool:
		var q: Array = L.moi_chon()
		return q.size() == 3 and not "vuot" in q and not "khi" in q), "la da chong het thi khong moi nua")
	L.bua = {"mau": 2}
	g._sum()
	# thua hai lan thi ve
	for lan in 2:
		b.danh()
		await cho(0.2)
		a._end(false)
		await cho(0.2)
		await _cho_ranh(8.0)
		if lan == 0:
			dat(b.o() and b.mang == 1 and L.tang == 4, "thua mot lan: con mot mang, o nguyen tang")
	dat(not b.o() and not L.on and g.room == tu[0] and L.bua.is_empty(), "het mang: ve cho cu, het bua")
	dat(a.hero["max"] >= mau0 and a.hero["max"] == roundf(100.0 + g.g("mau")), "mau toi da tro lai nhu cu")
	# vao pho ban thuong sau khi leo: khong dinh gi cua Leo Doc
	await _vao(0)
	dat(b.o() and not L.on and b.mang == 3 and b.he_so("pb0_0")[0] <= 1.01, "pho ban thuong khong dinh Leo Doc")
	_ha_het(4)
	await L.vao()
	dat(L.dang() and b.goc[0] == tu[0], "dang trong pho ban thi leo thang duoc, van nho cho cu")
	b.ve()
	await cho(1.2)
	dat(not L.on and g.room == tu[0], "bam Tro ve giua chung: ve cho cu")

func _leo_do(i: int) -> void:            # do: robot ne leo duoc may tang voi suc nen co cua pho ban i
	t.trang_bi(b.SUC[i])
	g.st["stage"] = maxi(b.MO_TU[i], 24)
	_ha_het(i + 1)
	for lan in 2:
		seed(500 + lan * 7 + i)
		await cho(1.5)                    # cho man chuyen xong
		await _cho_ranh(5.0)
		await b.leo.vao()
		await _cho_ranh(5.0)
		var t0_: float = g.clock
		a.v9.khon = 0.9
		var cao := 0
		while b.o() and g.clock - t0_ < 1300.0 and cao < 20:
			if not g.busy and not b._dang:
				b.danh()
			g.bot = a.fighting
			if b.leo.on:
				cao = b.leo.tang
			await g.get_tree().process_frame
		g.bot = false
		print("DO leo muc %d lan %d: %d tang, %d giay" % [i + 1, lan + 1, cao, roundi(g.clock - t0_)])
		if b.o():                          # het gio giua tran: cho thua luon de lan sau bat dau sach
			b.mang = 1
			if a.fighting:
				a._end(false)
			await _cho_ranh(8.0)
			b.ve()
