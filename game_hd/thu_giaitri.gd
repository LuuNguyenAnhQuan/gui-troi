extends RefCounted
# --part=giaitri: luat, thuong, kinh te, luu mo cua sau tro o Bao Hoang Thien.  --part=giaitri2: bam that tung tro, chup hinh, bo cuc.  --part=giaitri3: leo thap that
# --part=giaitrido0..5: robot danh that nam tang cua mot bac thap, voi suc manh dung nhu bang khuyen; giaitridomot0..5: khong ban nao; giaitridoyeu0..5: suc 80% muc khuyen
var g
var c                            # bht_choi

func dat(ok: bool, s: String) -> void:
	g._check(ok, s)

func cho(t: float) -> void:
	await g.get_tree().create_timer(t).timeout

func moi() -> void:
	g.arena._end(false)
	if g.overlay != null:
		g._close_overlay()
	g.st = g._new_state()
	g.st["stage"] = 12
	g.st["vo"] = ["hoa"]
	g.st["mon"] = "hoa"
	var S: Array = g.bht.ban["start"]
	g.enter("baohoang", Vector2(S[0], S[1]))
	g.busy = false
	g._sum()
	c.so()["luat"] = c.TEN.keys()

func chay(game, part: String) -> void:
	g = game
	c = g.bht_choi
	dat(c != null and g.bht.TRO.all(func(k: String) -> bool: return c.TEN.has(k) and c.LUAT.has(k)), "du sau tro, tro nao cung co luat")
	g.kho.r.seed = 777
	match part:
		"giaitri":
			_quay()
			_ca()
			_de()
			_nieu()
			_oq()
			_thap()
			_luu()
		"giaitri2": await _bang()
		"giaitri3": await _leo()
		"giaitrihinh": await _hinh()
		"giaitricanh": await _canh()
		_: await _do_kho(int(part.right(1)), not part.contains("mot"), 0.8 if part.contains("yeu") else 1.0)
	moi()

# ---------- luat va thuong ----------
func _quay() -> void:
	moi()
	var tong := 0.0
	for o in c.O_QUAY:
		tong += o[2]
		dat(g.art.spr.has(o[1]), "o quay co hinh " + o[1])
	dat(absf(tong - 100.0) < 0.001, "ti le vong quay cong lai dung 100: %.2f" % tong)
	var dem := {}
	for i in 60000:
		var k: int = c.quay_gieo(g.kho.r.randf() * 100.0)
		dem[k] = int(dem.get(k, 0)) + 1
	dat(range(10).all(func(k: int) -> bool: return absf(dem.get(k, 0) / 600.0 - c.O_QUAY[k][2]) < 0.6), "quay 60000 lan dung ti le ghi tren bang: %s" % [dem])
	dat(c.quay_tra() and g.kho.xu() == 0 and not c.quay_tra(), "mot luot mien phi, het luot va het xu thi khong quay duoc")
	# quay hoai bang tien thi phai hao
	g.st["thu"] = ["lan"]
	g.st["cuoi"] = "lan"
	g.kho.them_xu(200000, false)
	var luot := 0
	while luot < 1500 and c.quay_tra():
		c.quay_thuong(c.quay_gieo())
		luot += 1
	var con: int = g.kho.xu()
	var ban := 0
	for k in g.st["vl"]:
		ban += g.bht.gia_ban("vl", k) * int(g.st["vl"][k])
	for k in g.st["items"]:
		ban += g.bht.gia_ban("do", k) * int(g.st["items"][k])
	dat(con + ban < 200000 - luot * 20 and con > 0, "quay %d luot, ban sach moi thu trung duoc van lo: con %d + ban %d < 200000" % [luot, con, ban])
	moi()
	c.so()["xui"] = c.CHAC_LAN
	var i0: int = c.quay_gieo()
	c.quay_thuong(i0)
	dat(i0 == 0 and g.cuoi.co("lan") and int(c.so()["xui"]) == 0, "150 luot chua gap thi chac chan ra Ky Lan")
	var x: int = g.kho.xu()
	c.quay_thuong(0)
	dat(g.kho.xu() == x + 1500 and g.st["thu"].count("lan") == 1, "co Ky Lan roi thi doi ra xu")
	# ngu lien tuc khong lay them luot
	moi()
	c.quay_tra()
	g.st["ngay"] = 2
	dat(int(c.so()["quay"]) == 0, "ngu qua dem lien thi chua co luot moi")
	c.so()["luc"] = float(c.so()["luc"]) - 400.0
	dat(int(c.so()["quay"]) == 1 and int(c.so()["ngay"]) == 2, "sang ngay moi va du lau thi co luot moi")

func _ca() -> void:
	moi()
	dat(c.CA.size() == 24, "24 loai ca")
	for k in c.CA:
		dat(g.art.spr.has("ca_" + k), "co hinh ca_" + k)
	for i in 3:
		dat(c.MOI[i][2].reduce(func(a: int, b: int) -> int: return a + b, 0) == 100, "ti le moi %s dung 100" % c.MOI[i][0])
	var n12 := 0
	var n24 := 0
	for i in 5000:
		c.ca_duoc(c.ca_gieo(1))
		if n12 == 0 and c.loai_ca() >= 12:
			n12 = i + 1
			dat(g.cuoi.co("rua"), "du 12 loai thi co Rua Vang")
		if c.loai_ca() == 24:
			n24 = i + 1
			break
	dat(n12 >= 12 and n12 < 60 and n24 > n12 and n24 < 900 and bool(c.so()["tron"]), "12 loai sau %d con, tron so sau %d con" % [n12, n24])
	var x: int = g.kho.xu()
	for i in 200:
		c.ca_duoc(c.ca_gieo(0))
	dat(g.kho.xu() == x and g.nang.n("vl", "ca") > 200 and g.nang.n("vl", "sen") > 0, "tron so roi thi cau chi ra ca va hat sen, khong ra xu")

func _de() -> void:
	moi()
	for d in c.DE:
		dat(g.art.spr.has("de_" + d[1]) and g.art.spr["de_" + d[1]]["n"] == 5, "co hinh de " + d[0])
	g.nang.add("vl", "rau", 200)
	var an := 0
	while c.de_an():
		an += 1
	dat(int(c.so()["de_cap"]) == c.DE_TOI_DA and an == 54, "de lon toi cap %d het %d bua" % [int(c.so()["de_cap"]), an])
	for i in c.DE.size():
		c.de_thang(i)
	var x: int = g.kho.xu()
	for i in 100:
		c.de_thang(7)
	dat(g.kho.xu() - x == c.QUY and int(c.so()["quy"]) == 0, "da de ca ngay cung chi duoc %d xu tu quy" % (g.kho.xu() - x))

func _nieu() -> void:
	moi()
	var x: int = g.kho.xu()
	for k in 6:
		c.nieu_mo(k)
	dat(g.kho.xu() - x == 90 and g.nang.n("vl", "mat") == 2 and g.nang.n("vl", "mai") == 1, "sau nieu cho dung do ben trong")
	for i in 50:
		c.nieu_mo(0)
	dat(g.kho.xu() - x == c.QUY, "nieu cung an chung quy ngay")

func _oq() -> void:
	moi()
	var b: Dictionary = c.oq_moi()
	c.oq_di(b, 0, 2, 1)
	dat(_tong(b) == 70, "rai kieu gi thi tong van 70: %d" % _tong(b))
	b = {"d": [0, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0], "q": [true, true], "a": [0, 0]}
	c.oq_di(b, 0, 2, 1)
	dat(b["a"][0] == 0 and b["d"] == [0, 0, 0, 1, 0, 1, 1, 1, 1, 1, 1, 0], "o ke con soi thi boc rai tiep: %s" % [b])
	b = {"d": [0, 0, 3, 0, 4, 0, 0, 0, 0, 0, 1, 0], "q": [true, true], "a": [0, 0]}
	c.oq_di(b, 0, 10, 1)         # rai vao o quan trai, o 0 va o 1 deu trong: mat luot
	dat(b["a"][0] == 0, "hai o trong lien thi mat luot")
	b = {"d": [1, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0], "q": [true, true], "a": [0, 0]}
	c.oq_di(b, 0, 0, 1)          # rai o 1; o 2 trong; an o 3 (3); o 4 trong; an o quan (10)
	dat(b["a"][0] == 13 and not b["q"][0], "an lien hai o, an ca quan: %s" % [b])
	b = {"d": [0, 0, 0, 1, 0, 0, 2, 0, 0, 0, 0, 0], "q": [true, true], "a": [0, 0]}
	c.oq_di(b, 0, 3, 1)
	dat(b["a"][0] == 0 and b["q"][0], "toi truoc o quan thi dung, khong boc quan")
	# may danh voi may: van nao cung ket thuc, tong van 70, may kho thang may de
	var thang := [0, 0, 0]
	var dai := 0
	var lech := 0
	for v in 24:
		b = c.oq_moi()
		var n := 0
		var ai := 0
		while not c.oq_het(b) and n < 160:
			c.oq_rai(b, ai)
			var x: Array = _dao(b) if ai == 0 else []      # ben 0 di ngau nhien, ben 1 la may kho
			if ai == 1:
				x = c.oq_may(b, 2)
			c.oq_di(b, ai, x[0], x[1])
			ai = 1 - ai
			n += 1
		c.oq_thu(b)
		dai = maxi(dai, n)
		lech += int(_tong(b) != 70)
		thang[0 if b["a"][0] > b["a"][1] else (1 if b["a"][0] < b["a"][1] else 2)] += 1
	dat(lech == 0 and dai < 160, "24 van deu xong, dai nhat %d nuoc, khong mat vien soi nao" % dai)
	dat(thang[1] >= 20, "Ong Do thang nguoi di bua: %s" % [thang])
	var x0: int = g.kho.xu()
	for k in 3:
		c.oq_thuong(k)
	var x1: int = g.kho.xu()
	for i in 30:
		c.oq_thuong(2)
	dat(x1 - x0 == 360 and g.kho.xu() - x1 == c.QUY, "o an quan: thuong lan dau %d, con lai theo quy ngay" % (x1 - x0))

func _dao(b: Dictionary) -> Array:
	var ds: Array = c.oq_nuoc(b, 0)
	return ds[c.ri(ds.size())]

func _tong(b: Dictionary) -> int:
	var t: int = b["a"][0] + b["a"][1]
	for i in 12:
		t += c.oq_co(b, i)
	return t

func _thap() -> void:
	moi()
	var truoc := 0.0
	for t in range(1, 31):
		var dot: Array = c.thap_dot(t)
		var ok := true
		var mau := 0.0
		for w in dot:
			for k in w:
				ok = ok and g.arena.FOES.has(k) and g.art.spr.has(k)
				mau += g.arena.FOES[k]["hp"] * c.thap_he(t)[0]
		dat(ok and (dot.size() == 1 and dot[0].size() == 1) == (t % 5 == 0), "tang %d: %s, tong mau %d" % [t, dot, mau])
		if t % 5 == 1:
			dat(mau > truoc, "tang %d nang hon tang %d" % [t, t - 5])
			truoc = mau
	for t in range(1, 31):
		c.thap_thuong(t)
	dat(c.thap_cao() == 30 and ["ho", "sat", "rong"].all(func(k: String) -> bool: return g.cuoi.co(k)), "toi dinh: co Bach Ho, Ngua Sat, Rong Vang; tong %d xu" % g.kho.xu())
	var x: int = g.kho.xu()
	var ra := 0
	for i in 160:
		g.rot.ds.clear()
		c.thap_thuong(30)
		ra += g.rot.ds.filter(func(d: Dictionary) -> bool: return d["loai"] == "do" and g.DO.all[d["id"]]["cap"] == 5).size()
	dat(g.kho.xu() == x and ra >= 2 and ra <= 16, "danh lai dinh thap 160 lan: khong them xu, ra %d mon Than Thoai" % ra)
	g.rot.ds.clear()

func _luu() -> void:
	moi()
	c.quay_tra()
	c.de_thang(0)
	c.oq_thuong(0)
	c.ca_duoc("ro")
	c.thap_thuong(1)
	c.so()["nieu"] = 1
	g._save()
	var x: int = g.kho.xu()
	dat(g._load(), "mo lai file luu")
	var s: Dictionary = c.so()
	dat(int(s["quay"]) == 0 and int(s["nieu"]) == 1 and int(s["de_ha"]) == 1 and c.loai_ca() == 1 and c.thap_cao() == 1 and g.kho.xu() == x, "luu mo lai giu du luot, de, so ca, tang")
	c.oq_thuong(0)
	dat(g.kho.xu() == x + 20 and s["oq"].size() == 1, "mo lai thi Co Tam khong thuong lan dau nua")
	c.ca_duoc("ro")
	c.quay_thuong(6)
	c.de_an()
	c.thap_thuong(2)
	dat(c.thap_cao() == 2 and int(g.st["ca"]["ro"]) == 2, "choi tiep tren file luu cu khong loi")
	g.st["bht"] = {}
	dat(int(c.so()["quay"]) == 1 and int(c.so()["quy"]) == c.QUY, "file luu chua choi lan nao van mo duoc")
	g.enter("baohoang", Vector2(1100, 1196))

# ---------- bang that ----------
func _soat(ten: String) -> void:             # khung khong tran man, nut du to, nut khong de len nhau, chu khong tran nut
	await cho(0.1)
	var ov: Control = g.overlay
	var R := ov.get_global_rect()
	var loi := ""
	if R.size.x > 461.0 or R.end.y > 262.0:
		loi += " khung %s" % R
	var nut: Array = ov.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.is_visible_in_tree() and not b.is_queued_for_deletion())
	for b in nut:
		var r: Rect2 = b.get_global_rect()
		if r.size.x < 24.0 or r.size.y < 18.0 or not R.encloses(r):
			loi += " nut %s %s" % [b.text, r]
		if g.font.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x > r.size.x - 6.0:
			loi += " chu tran " + b.text
		for q in nut:
			if q != b and q.get_global_rect().grow(-1).intersects(r.grow(-1)):
				loi += " de nhau %s/%s" % [b.text, q.text]
	dat(loi == "", "bo cuc %s%s" % [ten, loi])

func _bam_o(p: Vector2, lau := 0.05) -> void:        # cham that vao san
	var q: Vector2 = c.san.global_position + p
	for d in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = g.get_viewport().get_screen_transform() * q
		e.global_position = e.position
		e.pressed = d
		Input.parse_input_event(e)
		await cho(lau)

func _bang() -> void:
	moi()
	g.gdn.nhanh = true
	c.so()["luat"] = []
	g.nang.add("vl", "rau", 5)
	g.nang.add("vl", "nep", 5)
	for id in c.TEN:                          # lan dau mo thi hien luat
		c.mo(id)
		dat(g.overlay != null and c.tro.luat != null, "mo %s: lan dau hien luat" % id)
		await _soat("luat " + id)
		var nh: Label = c.tro.luat.get_child(0)
		dat(nh.get_line_count() * (nh.get_line_height() + 4) < 156, "luat %s vua to giay: %d dong" % [id, nh.get_line_count()])
		if id in ["choide", "thap"]:
			await g._shot("luat_" + id)
		await g._bam(g._nut("Hiểu rồi"))
		dat(c.tro.luat == null, "bam la cat to luat")
		await _soat(id)
		await g._shot(id)
		await g._bam(g._nut("Đóng"))
		dat(g.overlay == null, "dong duoc " + id)
	# vong quay
	c.mo("vongquay")
	await g._bam(g._nut("Quay miễn phí"))
	dat(c.tro.t >= 0.0 and int(c.so()["quay"]) == 0, "vong dang quay")
	await cho(1.0)
	await g._shot("vongquay_dang")
	await cho(4.0)
	dat(c.tro.t < 0.0 and c.tro.loi != "", "vong dung, bao: " + c.tro.loi)
	var o := TAU / 10.0
	dat(int(fposmod(-c.tro.goc, TAU) / o) == c.tro.trung, "kim chi dung o trung")
	await _soat("vongquay xong")
	await g._shot("vongquay_xong")
	g._close_overlay()
	# cau ca: giu tha theo con ca nhu nguoi choi
	c.mo("aocau")
	await g._bam(g._nut("Thóc nếp"))
	dat(c.tro.moi == 1, "chon moi thoc nep")
	var duoc := 0
	for lan in 6:
		await g._bam(g._nut("Quăng câu!"))
		if lan == 0:
			await cho(1.0)
			await g._shot("aocau_doi")
		for i in 900:
			await g.get_tree().process_frame
			if c.tro.buoc_ == "can":
				break
		dat(c.tro.buoc_ == "can", "ca can cau")
		if lan == 0:
			await cho(0.1)
			await g._shot("aocau_can")
		await _bam_o(Vector2(200, 100))
		dat(c.tro.buoc_ == "keo", "cham dung luc thi keo")
		var khung := 0
		while c.tro.buoc_ == "keo" and khung < 3000:
			c.tro.giu = c.tro.cv > c.tro.o + c.tro.cao_o() * 0.5 + c.tro.ov * 0.22
			await g.get_tree().process_frame
			khung += 1
			if khung == 60 and lan == 0:
				await g._shot("aocau_keo")
		if c.tro.buoc_ == "duoc":
			duoc += 1
			if duoc == 1:
				await _soat("aocau duoc")
				await g._shot("aocau_duoc")
	dat(duoc >= 4, "cau 6 lan duoc %d con" % duoc)
	await g._bam(g._nut("Quăng câu!"))
	await cho(0.8)
	await _bam_o(Vector2(200, 100))
	dat(c.tro.buoc_ == "nghi", "giat som thi xong mat")
	for k in c.CA:
		if g.kho.r.randf() < 0.6:
			g.st["ca"][k] = 1 + c.ri(5)
	await g._bam(g._nut("Sổ cá"))
	await _bam_o(Vector2(30, 20))
	dat(c.tro.chon == "ro", "bam vao so ca")
	await _soat("so ca")
	await g._shot("soca")
	g._close_overlay()
	# choi de: danh dung don khac
	c.mo("choide")
	await g._bam(g._nut("Cho ăn rau"))
	dat(int(c.so()["de_no"]) == 1, "cho de an")
	await g._bam(g._nut("Vào sới!"))
	var chup := false
	for i in 4000:
		await g.get_tree().process_frame
		if c.tro.buoc_ == "nhin" and c.tro.gia == c.tro.don:
			if not chup:
				chup = true
				await cho(0.2)
				await _soat("choide danh")
				await g._shot("choide_nhin")
			if c.tro.buoc_ == "nhin":
				await g._bam(g._nut({"can": "Cắn", "huc": "Húc", "ne": "Né"}[c.KHAC_DE[c.tro.don]]))
				if c.tro.mau[1] == 2:
					await cho(0.4)
					await g._shot("choide_don")
		if c.tro.buoc_ == "xong":
			break
	dat(c.tro.buoc_ == "xong" and int(c.so()["de_ha"]) == 1, "ha De Nhui: " + c.tro.loi)
	await _soat("choide xong")
	await g._shot("choide_xong")
	c.tro.i = 7
	c.tro.bat_dau()
	for i in 6000:                # khong lam gi thi thua, khong ket
		await g.get_tree().process_frame
		if c.tro.buoc_ == "xong":
			break
	dat(c.tro.buoc_ == "xong" and c.tro.mau[0] == 0, "dung yen thi thua, khong ket")
	g._close_overlay()
	# dap nieu
	c.mo("dapnieu")
	await g._bam(g._nut("Bịt mắt"))
	await cho(0.6)
	await g._shot("dapnieu_nhin")
	await cho(3.8)
	dat(c.tro.buoc_ == "mu" and int(c.so()["nieu"]) == 2, "bit mat, tru mot van")
	await g._bam(g._nut("Phải"))
	await _soat("dapnieu mu")
	await g._shot("dapnieu_mu")
	c.tro.x = c.tro.vt(2)
	await g._bam(g._nut("Đập!"))
	dat(c.tro.vo[2] and c.tro.gay == 2, "dung duoi nieu thi dap trung: " + c.tro.loi)
	await g._shot("dapnieu_trung")
	await cho(2.0)
	c.tro.x = c.tro.vt(3) + 30.0
	await g._bam(g._nut("Đập!"))
	dat(c.tro.vo.count(true) == 1 and c.tro.gay == 1, "dung lech thi hut")
	await cho(0.6)
	c.tro.x = c.tro.vt(4)
	await g._bam(g._nut("Đập!"))
	await cho(2.2)
	dat(c.tro.buoc_ == "xong", "het gay thi xong van")
	await _soat("dapnieu xong")
	await g._shot("dapnieu_xong")
	# nghe loi bach mach ma dap thi trung bao nhieu
	var trung := 0
	for v in 200:
		c.so()["nieu"] = 1
		c.tro.bat_dau()
		c.tro.buoc_ = "mu"
		var b0 := -1
		for q in 3:
			for w in 9:
				c.tro.di(-1 if ["trái", "Trái"].any(func(z: String) -> bool: return c.tro.mach.contains(z)) else 1)
				if ["Đấy", "trên đầu", "Chuẩn"].any(func(z: String) -> bool: return c.tro.mach.contains(z)):
					break
			c.tro.vung = 0.0
			c.tro.sang = 0.0
			c.tro.dap()
		trung += c.tro.vo.count(true)
	dat(trung > 200 and trung < 590, "nghe bach mach thi trung %.2f nieu moi van" % (trung / 200.0))
	g._close_overlay()
	# o an quan
	c.mo("oanquan")
	await g._bam(g._nut("Mời Cô Tấm"))
	dat(c.tro.buoc_ == "minh", "vao ban, minh di truoc")
	await _bam_o(c.tro.o(2).get_center())
	dat(c.tro.chon == 2, "cham chon o")
	await _soat("oanquan minh")
	await g._shot("oanquan_chon")
	await g._bam(g._nut("Rải sang phải"))
	await cho(0.9)
	await g._shot("oanquan_rai")
	var khung := 0
	while c.tro.buoc_ != "xong" and khung < 40000:
		if c.tro.buoc_ == "minh":
			var x: Array = _hay(c.tro.ban)
			c.tro.chon = x[0]
			c.tro.di(x[1])
		c.tro.t = minf(c.tro.t, 0.0)
		await g.get_tree().process_frame
		khung += 1
	dat(c.tro.buoc_ == "xong" and _tong(c.tro.ban) == 70, "choi het van sau %d nuoc: %s, %s" % [c.tro.nuoc, c.tro.ban["a"], c.tro.loi])
	await _soat("oanquan xong")
	await g._shot("oanquan_xong")
	g._close_overlay()
	# thap o vai muc
	for t in [0, 9, 17, 30]:
		g.st["thap"] = t
		c.mo("thap")
		await _soat("thap %d" % t)
		await cho(0.2)
		await g._shot("thap_%d" % t)
		g._close_overlay()

func _hay(b: Dictionary) -> Array:           # nguoi choi biet tinh mot nuoc
	var tot: Array = []
	var d := -999
	for x in c.oq_nuoc(b, 0):
		var n: Dictionary = b.duplicate(true)
		c.oq_di(n, 0, x[0], x[1])
		if n["a"][0] > d:
			d = n["a"][0]
			tot = x
	return tot

# ---------- leo thap that ----------
func _leo() -> void:
	for x in [[1, true], [5, true], [13, true], [30, true], [1, false]]:
		moi()
		g.st["thap"] = x[0] - 1
		var t: int = x[0]
		c.mo("thap")
		await cho(0.2)
		await g._bam(g._nut("Đánh tầng"))
		var a = g.arena
		await cho(0.4)
		dat(a.fighting and g.overlay == null and c.dang_leo == t, "vao tran tang %d" % t)
		await cho(1.0)
		var f: Dictionary = a.foes[0]
		if t % 5:
			dat(f["max"] == roundf(a.FOES[f["kind"]]["hp"] * c.thap_he(t)[0] * (2.2 if f.has("ta") else 1.0)), "quai tang %d tinh theo tang: mau %d, don %d" % [t, f["max"], f["dmg"]])
		else:
			dat(f["kind"] == c.thap_dot(t)[0][0] and not g.blocked(f["pos"]), "boss tang %d: %s" % [t, f["name"]])
		await g._shot("tang_%d" % t)
		var lau := 0
		while a.fighting and lau < 3000:
			if x[1]:
				a.hero["hp"] = a.hero["max"]
				for q in a.foes.duplicate():
					if a.foes.has(q) and lau % 20 == 0:
						a._hurt(q, 99999.0, "", Vector2.ZERO)
			else:
				a.hero["hp"] = 1.0
			await g.get_tree().process_frame
			lau += 1
			if not x[1] and lau == 1500:
				a._end(false)
		for i in 400:
			if g.dlg.visible:
				g._tap(KEY_E)
			await g.get_tree().process_frame
			if not g.busy:
				break
		dat(not g.busy and c.dang_leo == 0 and c.thap_cao() == (t if x[1] else t - 1), "tang %d %s: cao nhat %d" % [t, "thang" if x[1] else "thua", c.thap_cao()])
		await cho(0.8)
		await g._shot("tang_%d_xong" % t)

# robot mac do gieo that, suc dung muc "Nen co", danh that tung tang
func _do_kho(b: int, co_ban := true, phan := 1.0) -> void:
	var cb = load("res://thu_cb.gd").new()
	cb.g = g
	var tang := 0
	var tong := 0
	for k in [1, 4, 5]:
		var t: int = b * 5 + k
		for lan in 2:
			moi()
			cb._moi()
			g.st["stage"] = cb.GD[b]
			g.st["bac"]["hoa"] = [1, 1, 2, 2, 3, 3][b]
			g.st["vo"] = ["hoa"]
			if co_ban:
				cb._ban(cb.BAN[b])
			else:
				g.st["party"] = []
				g._sum()
			var can: int = phan * (c.SUC_THAP[b] + (15 if k == 5 else 3 * (k - 1)))
			var n := 0
			while cb.suc() < can and n < 80:
				g.rot.boss(Vector2(1100, 1196), b)
				g.rot.ds.clear()
				cb.do_tot()
				n += 1
			g.st["thap"] = t - 1
			g.arena.set_party(g.st["party"])
			g.bot = true
			g.arena.v9.khon = 1.0
			var t0: float = g.clock
			c.leo(t)
			await cho(0.5)
			var it: float = 1.0
			while c.dang_leo > 0 and g.clock - t0 < 240.0:
				if g.arena.fighting:
					it = minf(it, g.arena.hero["hp"] / g.arena.hero["max"])
				if g.dlg.visible:
					g._tap(KEY_E)
				await g.get_tree().process_frame
			g.bot = false
			var won: bool = c.thap_cao() == t
			tong += 1
			tang += int(won)
			print("THAP tang %d suc %d/%d: %s sau %.0f giay, mau thap nhat %d%%" % [t, cb.suc(), can, "thang" if won else "THUA", g.clock - t0, it * 100])
			if g.arena.fighting:
				g.arena._end(false)
			for i in 300:
				if g.dlg.visible:
					g._tap(KEY_E)
				await g.get_tree().process_frame
				if not g.busy:
					break
	dat(tang >= tong / 2 if co_ban and phan == 1.0 else tang > 0, "robot danh %d tran thang %d" % [tong, tang])

# mon moi trong gui va tren tay, de nhin co that
func _hinh() -> void:
	for lo in 3:
		moi()
		var ds: Array = g.DO.goc.keys().filter(func(k: String) -> bool: return g.DO.goc[k]["cap"] >= 2)
		g.st["items"] = {"riu1": 1, "ao1": 1, "com1": 1}
		for k in ds.slice(lo * 28, lo * 28 + 28):
			g.st["items"][k] = 1
		g._open_bag()
		await cho(0.4)
		await g._shot("gui%d" % lo)
		g._close_overlay()
	for k in g.DO.goc:
		if g.DO.goc[k]["o"] != "vu" or g.DO.goc[k]["cap"] < 3:
			continue
		moi()
		g._wear_test([k])
		g.bht_choi.dang_leo = 0
		g.fight([["chuot"]], {})
		await cho(0.7)
		g.lop.don()
		g.toasts.clear()
		g.arena.hero["hp"] = 100.0
		g.press("danh", true)
		await cho(0.1)
		await g._shot("tay_" + k)
	dat(true, "chup xong")

# khach di dao trong pho: duong di khong xuyen tuong, co noi, khong lam nang may
func _canh() -> void:
	moi()
	await g.bht.vao()
	await cho(0.3)
	var v = g.bht_canh
	var ket := ""
	for k in v.KHACH:
		dat(g.art.spr.has(k["h"]), "co hinh " + k["h"])
		var d: Array = k["d"].duplicate()
		if k["vong"]:
			d.append(d[0])
		for i in d.size() - 1:
			for u in 60:
				var p: Vector2 = d[i].lerp(d[i + 1], u / 59.0)
				if g.blocked(p) and not ket.ends_with("%s doan %d; " % [k["h"], i]):
					ket += "%s %s doan %d; " % [p.round(), k["h"], i]
	dat(ket == "", "khach khong di xuyen vat can " + ket)
	for a in v.ng:
		g.arena.hero["pos"] = a["p"] + Vector2(34, 22)
		v.noi = {}
		v.cho_noi = 0.0
		await cho(0.9)
		g.lop.don()
		g.toasts.clear()
		dat(true, "%s: %s" % [a["k"]["h"], v.noi.get("loi", "(gan quan, khong noi)")])
		await g._shot("canh_" + a["k"]["h"])
	for q in [["cong", Vector2(1100, 1310)], ["mep", Vector2(420, 1220)], ["mep2", Vector2(1830, 1220)], ["day", Vector2(520, 650)]]:
		g.arena.hero["pos"] = q[1]
		await cho(0.9)
		await g._shot("canh_" + q[0])
	for q in [["quang truong", Vector2(1100, 860)], ["pho", Vector2(1250, 640)], ["cong", Vector2(1100, 1250)]]:
		g.arena.hero["pos"] = q[1]
		var ds: Array = []
		await cho(0.3)
		for _i in 240:
			await g.get_tree().process_frame
			ds.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
		var tay: Array = []
		for _i in 240:
			var t0 := Time.get_ticks_usec()
			await g.get_tree().process_frame
			tay.append((Time.get_ticks_usec() - t0) / 1000.0)
		ds.sort()
		tay.sort()
		# so cua Performance moi giay moi doi mot lan va lay khung cham nhat, nen cham theo dong ho tuong
		print("KHUNG %s: trung vi %.2f ms, 95%% %.2f ms (dong ho tuong %.2f)" % [q[0], ds[120], ds[228], tay[120]])
		dat(tay[120] <= 4.0 or DisplayServer.get_name() != "headless", "khung hinh trung vi o " + q[0])
