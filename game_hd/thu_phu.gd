extends RefCounted
# --part=phu: thuoc hai thang, nuoi thu, hoi hom nay, dua thu (robot lai).  --part=phuhinh: bam that cac bang do, chup hinh
var g
var b
var c
var p

func dat(ok: bool, s: String) -> void:
	g._check(ok, s)

func cho(t: float) -> void:
	await g.get_tree().create_timer(t).timeout

func moi() -> void:
	if g.overlay != null:
		g._close_overlay()
	g.st = g._new_state()
	g.st["stage"] = 12
	var S: Array = b.ban["start"]
	g.enter("baohoang", Vector2(S[0], S[1]))
	g.busy = false
	g._sum()
	for k in g.kho.NAU + ["dong"]:
		g.nang.add("vl", k, 400)
	g.kho.them_xu(20000, false)

func chay(game, part: String) -> void:
	g = game
	b = g.bht
	c = g.bht_choi
	moi()
	if part == "phuhinh":
		await _hinh()
		return
	_thuoc()
	_thu()
	_hoi()
	_dua()

func _thuoc() -> void:
	var c0: float = g.g("cong")
	var m0: float = g.g("mau")
	dat(b.THUOC.keys().all(func(k: String) -> bool: return b.VI.has(k) and g.art.spr.has(b.THUOC[k]["hinh"]) and (b.THUOC[k].has("gia") or b.THUOC[k]["vl"].all(func(x: Array) -> bool: return g.nang.VL.has(x[0])))), "tam thang thuoc du vi, du hinh, nguyen lieu co that")
	dat(b.uong("gan") and b.uong("huyet"), "uong hai thang")
	dat(is_equal_approx(g.g("cong"), c0 + 7.5) and is_equal_approx(g.g("mau"), m0 + 43.75), "  Moc sinh Hoa: ca hai manh them mot phan tu (%.2f, %.2f)" % [g.g("cong") - c0, g.g("mau") - m0])
	b.du()["thuoc2"]["con"] = 2
	dat(b.uong("than") and b.ds_thuoc().map(func(t: Dictionary) -> String: return t["id"]) == ["gan", "than"], "  thang thu ba thay thang sap het")
	dat(is_equal_approx(g.g("cong"), c0 + 3.0), "  Moc khac Tho: chi con mot nua")
	var n: int = b.co("vl", "rau")
	dat(b.uong("cam", true) and b.co("vl", "rau") == n - 12, "sac dac ton gap ba")
	g.st["bht"] = JSON.parse_string(JSON.stringify(g.st["bht"]))
	g._sum()
	dat(b.ds_thuoc().size() == 2 and b.ds_thuoc().any(func(t: Dictionary) -> bool: return t["dac"] == true), "  qua file JSON van con")
	for i in b.TRAN_THUOC:
		b._danh = true
		b.nhip()
	dat(b.ds_thuoc().is_empty() and g.g("cong") == c0 and g.g("mau") == m0, "  het tran thi het ca hai")

func _thu() -> void:
	var u = g.cuoi
	dat(u.DS.keys().all(func(k: String) -> bool: return u.NUOI.has(k) and g.nang.VL.has(u.NUOI[k][0])), "du mon thich cho muoi con")
	var m0: float = g.g("mau")
	u.them("trau")
	dat(g.g("mau") == m0 + 10.0 and u.cap("trau") == 0, "trau cap 0: mau +10")
	dat(u.cho_an("ho", "thit", 5) == -1 and u.cho_an("trau", "loi", 1) == -1, "khong cho an con chua co, khong cho an do la")
	var n: int = b.co("vl", "rau")
	dat(u.cho_an("trau", "rau", 4) == 1 and u.cap("trau") == 1 and b.co("vl", "rau") == n - 4, "bon phan rau: len cap 1")
	while u.cap("trau") < 5:
		u.cho_an("trau", "rau", 10)
	dat(is_equal_approx(g.g("mau"), m0 + 10.0 * 1.3 + 8.0), "cap 5: suc goc +30%%, them net rieng (%.1f)" % (g.g("mau") - m0))
	n = b.co("vl", "rau")
	u.cho_an("trau", "rau", 999)
	dat(u.cap("trau") == 10 and u.no("trau") == 0 and b.co("vl", "rau") > 0 and u.cho_an("trau", "rau", 1) == -1, "cap 10 la het, khong an phi (con %d rau)" % b.co("vl", "rau"))
	g.st = JSON.parse_string(JSON.stringify(g.st))
	g._sum()
	dat(u.cap("trau") == 10 and is_equal_approx(g.g("mau"), m0 + 10.0 * 1.6 + 16.0), "luu mo lai van cap 10")
	g.st["thu_nuoi"] = {"trau": ["x"], "ga": 3}
	dat(u.cap("trau") == 0 and u.cap("ga") == 0, "so nuoi hong thi coi nhu cap 0")

func _hoi() -> void:
	var s: Dictionary = c.so()
	var h: Array = c.hoi()
	dat(h.size() == 3 and h.map(func(x: Array) -> String: return x[0]).all(func(k: String) -> bool: return c.HOI.has(k) and g.art.spr.has(c.HOI[k][2])), "ba viec hoi, co hinh: %s" % [h])
	dat(h[0][0] != h[1][0] and h[1][0] != h[2][0] and h[0][0] != h[2][0], "  khong trung nhau")
	var ph := int(s["phieu"])
	for x in h:
		c.viec(x[0], 99)
		c.viec(x[0], 99)
	dat(int(c.so()["phieu"]) == ph + 5, "xong ca ba: 5 phieu, lam nua khong duoc them")
	dat(c.doi_phieu(["keo", 1, 3]) and int(c.so()["phieu"]) == ph + 2 and not c.doi_phieu(["loi", 1, 12]), "doi phieu lay qua, thieu phieu thi khong")
	var co := {}
	for i in 60:
		g.st["ngay"] = int(g.st["ngay"]) + 1
		c.so()["luc"] = 0.0
		for x in c.hoi():
			co[x[0]] = true
			dat(int(x[1]) == 0, "") if int(x[1]) != 0 else null
	dat(co.size() == c.HOI.size(), "60 ngay: viec nao cung co luc ra (%d)" % co.size())

func _chay_dua(thu: String, k: int, seed_: int, kieu: String) -> int:       # kieu: gioi, vung, dung
	var d = c.DuaThu.new()
	d.m = c
	d.g = g
	d.san = c.San.new()
	d.san.t = d
	d.phu = g._label("", 10, Color.WHITE)
	d.thu = thu
	d.k = k
	var r := RandomNumberGenerator.new()
	r.seed = seed_
	d.bat_dau(r)
	var nghi := 0.0
	for i in 60 * 90:
		if d.buoc_ == "xong":
			break
		nghi -= 1.0 / 60.0
		if d.buoc_ == "chay" and kieu != "dung" and nghi <= 0.0:
			nghi = 0.12 if kieu == "gioi" else 0.4
			var nhin := 130.0 if kieu == "gioi" else 75.0
			var chan: Array = d.vat.filter(func(q: Array) -> bool: return q[2] == "rao" and q[0] > d.x and q[0] < d.x + nhin).map(func(q: Array) -> int: return q[1])
			if chan.has(d.lan):
				var toi: Array = range(3).filter(func(l: int) -> bool: return not chan.has(l))
				if not toi.is_empty():
					toi.sort_custom(func(a: int, e: int) -> bool: return absi(a - d.lan) < absi(e - d.lan))
					d.doi(signi(toi[0] - d.lan))
			if d.mat > 0 and d.phi <= 0.0:
				d.phong()
		d.buoc(1.0 / 60.0)
	var h: int = d.hang
	d.san.free()
	d.phu.free()
	return h

func _dua() -> void:
	g.st["thu"] = g.cuoi.DS.keys()
	g.st["thu_nuoi"] = {}
	var dong := {}
	for kieu in ["dung", "vung", "gioi"]:
		for x in [["trau", 0], ["ngua", 5], ["rong", 10]]:
			g.st["thu_nuoi"][x[0]] = [x[1], 0]
			var thang: Array = []
			for k in 5:
				var n := 0
				for i in 12:
					n += int(_chay_dua(x[0], k, i * 31 + k, kieu) == 1)
				thang.append(n)
			dong[kieu + x[0]] = thang
			print("  dua %s, %s cap %d: thang tren 12 van o nam duong %s" % [kieu, x[0], x[1], thang])
	dat(dong["dungtrau"][0] <= 2, "khong lai gi thi trau khong thang noi")
	dat(dong["gioitrau"][0] >= 9 and dong["vungtrau"][0] >= 3, "trau lai kheo thi thang duong dau")
	dat(dong["gioitrau"][4] <= 2, "trau cap 0 khong thang duong cuoi")
	dat(dong["gioirong"][4] >= 9 and dong["vungrong"][4] >= 3, "rong cap 10 thang duoc duong cuoi")
	g.st["bht"]["choi"]["dua"] = 0
	var l0: int = b.co("vl", "loi")
	for k in 5:
		c.dua_thang(k)
	dat(int(c.so()["dua"]) == 5 and b.co("vl", "loi") == l0 + 1, "thang het nam duong: them mot Loi Than")
	c.dua_thang(4)
	dat(b.co("vl", "loi") == l0 + 1, "  thang lai khong them Loi")

func _soat(ten: String) -> void:
	await cho(0.25)
	await g._shot(ten)
	var s: String = b.bang.loi_bo_cuc()
	dat(s == "", ten + " khong tran, khong de chu " + s)

func _hinh() -> void:
	b._bang().mo("thaythuoc")
	p = b.bang
	p.the = "thuoc"
	p._quen()
	p.dung()
	await _soat("thuoc")
	await g._bam(g._nut("Uống"))
	for k in b.THUOC:
		p.chon = {"loai": "thuoc", "id": k}
		p.dung()
		await _soat("thuoc_" + k)
	await g._bam(g._nut("Sắc đặc"))
	dat(b.ds_thuoc().size() == 2, "bam nut sac dac: ngam hai thang")
	g._close_overlay()
	b._bang().mo("chuongthu")
	await _soat("thu")
	p.the = "nuoi"
	p.dung()
	await _soat("nuoi_trong")
	g.st["thu"] = g.cuoi.DS.keys()
	for k in g.cuoi.DS:
		g.st["thu_nuoi"][k] = [9, 0] if k == "rong" else [4, 0]
		p.the = "nuoi"
		p.chon = {"loai": "thu", "id": k}
		p.dung()
		await _soat("nuoi_" + k)
		p.the = "thu"
		p.dung()
		await _soat("thu_" + k)
	p.the = "nuoi"
	p.chon = {"loai": "thu", "id": "trau"}
	p.dung()
	for i in 2:
		await g._bam(g._nut("♥"))
	dat(g.cuoi.cap("trau") == 5, "bam nut cho an: len cap 5")
	await _soat("nuoi_len")
	g._close_overlay()
	b._bang().mo("ds")
	await _soat("ds")
	await g._bam(g._nut("Hội hôm nay"))
	c.so()["phieu"] = 4
	c.viec(c.hoi()[0][0], 99)
	c.viec(c.hoi()[1][0], 1)
	c.so()["phieu"] = 4
	p.dung()
	await _soat("hoi")
	await g._bam(g._nut("Đá Vá x2"))
	dat(int(c.so()["phieu"]) == 3, "bam doi phieu")
	g._close_overlay()
	c.so()["luat"] = c.TEN.keys()
	c.so()["dua"] = 2
	g.st["cuoi"] = "ngua"
	b._bang().mo("chuongthu")
	await g._bam(g._nut("Đua thú"))
	await cho(0.3)
	await g._shot("dua_chon")
	dat(c.tro.id == "duathu" and c.tro.thu != "", "bam nut Dua thu: mo truong dua, dem theo " + c.tro.thu)
	await g._bam(g._nut("Vào vạch!"))
	await cho(1.0)
	await g._shot("dua_dem")
	for i in 10:
		await cho(0.7)
		if i == 4:
			await g._bam(g._nut("Phi!"))
		if i == 6:
			await g._bam(g._nut("Lên"))
		await g._shot("dua_%d" % i)
	c.tro.x = c.DAI_DUA - 60.0
	await cho(1.2)
	await g._shot("dua_xong")
	dat(c.tro.buoc_ == "xong", "toi dich")
	g._close_overlay()
	g.st["thu_nuoi"]["rong"] = [10, 0]
	g.st["cuoi"] = "rong"
	await cho(0.4)
	await g._shot("rong_sang")
