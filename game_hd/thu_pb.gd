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
	elif part == "pbvs":
		await _vi_sao()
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
	dat(not b.duoc_mo() and b.khoa(0) != "", "dau game chua mo")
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
