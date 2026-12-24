extends RefCounted
# Bai thu pho Bao Hoang Thien. bht: vao ra, luu mo lai, tien nong. bht2: bang va nut bam. bht3: chup tung bang. bht4: do xu kiem duoc so voi gia trong pho.
var g
var b

func dat(ok: bool, s: String) -> void:
	g._check(ok, s)

func cho(t: float) -> void:
	await g.get_tree().create_timer(t).timeout

func _nhip(n := 3) -> void:
	for i in n:
		await g.get_tree().process_frame

func chay(game, part: String) -> void:
	g = game
	b = g.bht
	_moi()
	g.enter("nui", Vector2(300, 250))
	g.busy = false
	g.lop.bien.clear()
	match part:
		"bht":
			await _vao_ra()
			_tien()
			_nau()
			_thuoc()
		"bht2": await _bang()
		"bht3": await _chup()
		"bht4": _can_xu()

func _moi() -> void:
	g.st = g._new_state()
	g.st["vo"] = ["hoa", "moc"]
	g.st["mon"] = "hoa"
	g.st["stage"] = 12
	g.st["seen"] = ["nui", "rung"]
	b._danh = false

# gui day du thu
func _day() -> void:
	var st: Dictionary = g.st
	st["xu"] = 12500
	st["items"] = {"riu1": 1, "ao1": 1, "com1": 14, "riu4.hoa": 1, "gay3": 2, "dao3b": 1, "ao3": 1, "kiem4.kim.thuy": 1, "gay2": 3, "ao2": 2, "da2" if g.DO.all.has("da2") else "sung2": 1, "co1": 4, "oc1": 2, "dong3n": 1, "ly4n": 1, "chung2": 9, "pho3": 5}
	for id in ["da3", "riu2", "dao1", "kho1"]:
		st["items"][id] = 1
	st["wear"] = {"vu": "riu4.hoa", "ao": "ao3", "bua": "da3", "nhan": "ly4n", "nhan2": "dong3n", "an": "com1"}
	st["dap"] = {"riu4.hoa": 6, "gay3": 3, "ao3": 2}
	st["da"] = {"kim1": 5, "hoa2": 3, "moc3": 4, "thuy1": 12, "tho2": 2}
	st["kham"] = {"riu4.hoa": ["hoa2", "kim1"], "gay3": ["kim1"]}
	st["vl"] = {"go": 30, "dong": 60, "da": 9, "nep": 24, "hon": 5, "dava": 8, "keo": 2, "mai": 40, "giu": 3, "may": 2, "ho": 1, "thit": 12, "ca": 9, "rau": 14, "nam": 6, "tieu": 7, "mat": 8, "sen": 5}
	g._sum()

# ---------- vao ra, luu ----------
func _vao_ra() -> void:
	dat(not b.ban.is_empty(), "co ban do pho")
	dat(not g.maps.has("baohoang"), "ban do pho khong nam trong maps khi o ngoai")
	for k in b.NOI:
		dat(b.ban["spots"].has("bht_" + k), "  ban do co cho cho %s" % k)
	g.st["stage"] = 3
	b.vao()
	dat(not b.duoc_mo() and g.room == "nui", "stage 3: chua mo")
	g.st["stage"] = 12
	g.arena.hero["pos"] = Vector2(320, 262)
	await b.vao()
	dat(b.o() and not g.busy, "vao pho")
	dat(g.packs.is_empty() and g.st["tiet"] == "quang" and not g.st["seen"].has("baohoang"), "  khong quai, troi quang, khong tinh la vung da di")
	dat(g.things.size() == b.ban["spots"].size(), "  du %d cho" % g.things.size())
	g.troi.on = true                     # ban dem cung khong co ma troi
	g.st["gio"] = 23.0
	g.room = ""
	g.enter("baohoang", Vector2(b.ban["start"][0], b.ban["start"][1]))
	dat(g.packs.is_empty() and g.st["tiet"] == "quang", "  nua dem van khong co bay quai")
	g.troi.on = false
	# di toi duoc moi noi
	var ket: Array = []
	for k in b.NOI:
		var p: Vector2 = g.spot("bht_" + k)
		var w: PackedVector2Array = g.nang.tim_duong(g.arena.hero["pos"], p, false)
		if w.is_empty() or w[-1].distance_to(p) > 24.0:
			ket.append("%s %s" % [k, w[-1].distance_to(p) if not w.is_empty() else -1])
	dat(ket.is_empty(), "co duong toi moi quan %s" % [ket])
	# tu chay toi noi roi tu mo bang
	b.chay_toi("loren")
	dat(g.tu.chay, "bam chi duong thi tu chay")
	var t0: float = g.clock
	while g.tu.chay and g.clock - t0 < 60.0:
		await g.get_tree().process_frame
	await _nhip(4)
	dat(g._near().get("id", "") == "bht_loren", "  toi Lo Ren sau %.1f giay" % (g.clock - t0))
	if g.overlay == null:
		await g._tap(KEY_E)
	await _nhip()
	dat(g.overlay != null and b.bang.quan == "loren", "  mo dung bang Lo Ren")
	g._close_overlay()
	# luu roi mo lai ngay trong pho
	g.nang.dan = ""
	g.st["xu"] = 777
	g._save()
	var x: Vector2 = g.arena.hero["pos"]
	g.st = g._new_state()
	g.maps.erase("baohoang")
	g.room = ""
	dat(g._load() and g.st["room"] == "baohoang" and g.kho.xu() == 777, "mo lai file luu: van trong pho")
	g.enter(g.st["room"], Vector2(g.st["x"], g.st["y"]))
	dat(b.o() and x.distance_to(g.arena.hero["pos"]) < 2.0 and g.packs.is_empty(), "  dung dung cho cu")
	# san than tu trong pho, xong tro ve tran the
	g.st["san_ve"] = ["baohoang", 100.0, 100.0]
	b.nap("nui")
	dat(g.st["san_ve"][0] == "nui" and not g.maps.has("baohoang"), "di san tu trong pho: cho ve la vung cu")
	b.nap("baohoang")
	await b.ve()
	dat(g.room == "nui" and Vector2(g.arena.hero["pos"]).distance_to(Vector2(320, 262)) < 2.0 and not g.maps.has("baohoang"), "ve dung vung va cho dung cu")
	# file luu hong hoac thieu thi khong ket
	g.st["bht"] = {"ve": "linh tinh"}
	await b.vao()
	g.st["bht"] = {"ve": ["khong_co", 1, 2]}
	await b.ve()
	dat(g.room == "nui" and not g.blocked(g.arena.hero["pos"]), "cho cu hong: ve nha")

# ---------- tien nong ----------
func _tien() -> void:
	_day()
	var st: Dictionary = g.st
	# khong mon nao mua roi ban lai ma loi
	var loi: Array = []
	for id in b.GIA_VL:
		if b.gia_ban("vl", id) >= b.gia_mua("vl", id):
			loi.append(id)
		if not g.nang.VL.has(id):
			loi.append("la " + id)
	for id in g.nang.VL:
		if not b.GIA_VL.has(id):
			loi.append("thieu gia " + id)
	for m in g.nang.DA:
		for c in [1, 2, 3]:
			if b.gia_ban("da", m + str(c)) >= b.gia_mua("da", m + str(c)) or c > 1 and b.gia_ban("da", m + str(c)) >= 3 * b.gia_mua("da", m + str(c - 1)):
				loi.append(m + str(c))
	dat(loi.is_empty(), "mua roi ban lai deu lo %s" % [loi])
	# doi vat vong tron cung lo; doi ra roi ban cung khong hon gia mua
	for x in b.DOI:
		for y in b.DOI:
			if x != y:
				var t: Array = b.ti_le(x, y)
				if t[1] * b.gia_ban("vl", y) >= t[0] * b.GIA_VL[x] or t[1] * b.GIA_VL[y] > t[0] * b.GIA_VL[x]:
					loi.append(x + ">" + y)
	dat(loi.is_empty(), "doi vat khong ra loi %s" % [loi])
	# nau tu nguyen lieu mua, ca khi canh lua trung ba nhip
	for id in b.CONG_THUC:
		var von := 0
		for x in b.CONG_THUC[id]:
			von += b.GIA_VL[x[0]] * x[1]
		if (b.MOI_NOI + 2) * b.gia_ban("do", id) >= von or g.DO.all[id]["o"] != "an":
			loi.append(id)
	dat(loi.is_empty(), "mua nguyen lieu nau roi ban deu lo %s" % [loi])
	# che do tu nguyen lieu mua
	for id in g.DO.goc:
		var d: Dictionary = g.DO.goc[id]
		if d["cap"] in [2, 3, 4] and d["o"] != "an":
			var von := 0
			for x in g.nang.gia(id):
				von += b.GIA_VL[x[0]] * x[1]
			if BAN_CAO(d["cap"]) >= von:
				loi.append(id)
	dat(loi.is_empty(), "mua nguyen lieu che do roi ban deu lo %s" % [loi])
	# hang hiem 60 ngay
	var than := 0
	for n in 60:
		st["ngay"] = n + 1
		var h: Array = b.hang()
		for x in h:
			than += int(x["loai"] == "do" and g.DO.all[x["id"]]["cap"] == 4)
			if x["loai"] != "trang" and int(x["gia"]) <= b.gia_ban(x["loai"], x["id"]) * int(x["n"]):
				loi.append(x)
	dat(loi.is_empty() and than > 15 and than < 45, "hang hiem 60 ngay: %d mon Than, ban lai deu lo %s" % [than, loi])
	var h0 := JSON.stringify(b.hang())
	st["bht"] = JSON.parse_string(JSON.stringify(st["bht"]))
	st["xu"] = 9999
	var h1: Array = b.hang()
	var xu0: int = g.kho.xu()
	dat(b.mua_hiem(0) and not b.mua_hiem(0) and g.kho.xu() == xu0 - int(h1[0]["gia"]) and b.co("do", h1[0]["id"]) >= 1, "mua hang hiem mot lan, het hang, qua file JSON van dung")
	st["bht"].erase("hang")
	dat(JSON.stringify(b.hang()) == h0, "  cung ngay thi hang giong nhau")
	# mua, ban that
	_day()
	xu0 = g.kho.xu()
	dat(b.mua("vl", "mai", 5) and g.kho.xu() == xu0 - 225 and b.co("vl", "mai") == 45, "mua 5 Da Mai")
	dat(b.ban_di("vl", "mai", 5) == 45 and g.kho.xu() == xu0 - 180, "  ban lai con mot phan nam")
	st["xu"] = 10
	dat(not b.mua("vl", "mai", 1) and not b.mua("vl", "rau", 0) and g.kho.xu() == 10, "khong du tien thi khong mua duoc")
	dat(b.ban_di("do", "riu4.hoa", 1) == 0 and b.co("do", "riu4.hoa") == 1, "khong ban duoc mon dang deo")
	dat(b.ban_di("do", "riu1", 1) == 0 and b.ban_di("vl", "giu", 1) == 0, "khong ban do ba La cho, bua")
	dat(b.can_hoi("do", "gay3", 2) != "" and b.can_hoi("do", "co1", 1) == "" and b.can_hoi("do", "kiem4.kim.thuy", 1) != "", "mon da dap, co he thi hoi lai")
	var kim: int = b.co("da", "kim1")
	b.ban_di("do", "gay3", 2)
	dat(b.co("do", "gay3") == 0 and not st["dap"].has("gay3") and b.co("da", "kim1") == kim + 1, "ban het mon thi da kham ve gui")
	var ds: Array = b.du_ban(1) + b.du_ban(2) + b.du_ban(3)
	var cam: Array = ds.filter(func(k: String) -> bool: return g.kho.giu_lai(k) or k in b.KHONG_BAN or g.DO.all[k]["o"] == "an")
	xu0 = g.kho.xu()
	var gia: int = b.gia_loat(1) + b.gia_loat(2)
	var duoc: int = b.ban_loat(1) + b.ban_loat(2)
	dat(cam.is_empty() and duoc == gia and g.kho.xu() == xu0 + gia and gia > 0, "ban ca loat %d mon duoc %d xu" % [ds.size(), duoc])
	dat(st["wear"].values().all(func(k: String) -> bool: return k == "" or b.co("do", k) > 0) and b.co("do", "da3") == 1, "  do dang deo va mon mo ai con nguyen")
	b.ban_loat(3)
	dat(b.co("do", "dao3b") == 1, "  Dao tru ta de lai")
	# doi vat
	var go: int = b.co("vl", "go")
	var ti: Array = b.ti_le("go", "hon")
	dat(b.doi("go", "hon", 1) and b.co("vl", "go") == go - ti[0] and not b.doi("go", "hon", 50) and not b.doi("go", "go", 1), "doi %d go lay 1 hon" % ti[0])
	# dap, chuyen
	st["xu"] = 5000
	st["dap"] = {}
	xu0 = g.kho.xu()
	var gd: Array = g.kho.gia_dap("ao3")
	dat(g.kho.dap("ao3", false, false) == "len" and g.kho.cap_dap("ao3") == 1 and g.kho.xu() == xu0 - gd[0], "dap Lo Ren: len +1, tra %d xu" % gd[0])
	# thu cuoi
	st["xu"] = 1000
	dat(b.mua_thu("trau") and g.kho.xu() == 200 and g.cuoi.dang() == "trau" and not b.mua_thu("trau") and not b.mua_thu("voi") and not b.mua_thu("rong"), "mua trau, khong mua hai lan, khong mua con khong ban")

func BAN_CAO(cap: int) -> int:      # gia ban cao nhat cua mot mon cap nay, ke ca ra he
	return int(b.BAN_DO[cap] * (1.0 if cap < 3 else (1.4 if cap == 3 else 1.8)))

func _nau() -> void:
	_day()
	var st: Dictionary = g.st
	var n: int = b.noi_duoc("com1")
	dat(n == 12, "24 nep nau duoc 12 noi com (%d)" % n)
	dat(b.nau("com1", 13) == 0 and b.co("vl", "nep") == 24, "qua so nguyen lieu thi khong nau")
	dat(b.nau("com1", 2) == 6 and b.co("vl", "nep") == 20 and b.co("do", "com1") == 20, "nau 2 noi duoc 6 phan")
	dat(b.thuong_lua("com1", 2, 1) == 0 and b.thuong_lua("com1", 2, 2) == 2 and b.thuong_lua("com1", 2, 3) == 4 and b.co("do", "com1") == 26, "canh lua: thuong 0, 2, 4 phan")
	for id in st["items"].keys():
		if g.DO.all[id]["o"] == "an":
			st["items"].erase(id)
	st["wear"]["an"] = ""
	b.nau("canh2", 1)
	dat(st["wear"]["an"] == "canh2" and g.kho.phan() == 3, "het do an, nau xong thi mang luon")
	dat(b.ban_di("do", "canh2", 3) == 9 and st["wear"]["an"] == "", "ban het mon dang mang thi khong ket")

func _thuoc() -> void:
	_day()
	var st: Dictionary = g.st
	var c0: float = g.g("cong")
	dat(b.uong("gan") and g.g("cong") == c0 + 6.0 and g.kho.xu() == 12410, "uong thang bo gan: cong +6")
	st["bht"] = JSON.parse_string(JSON.stringify(st["bht"]))
	g._sum()
	dat(g.g("cong") == c0 + 6.0, "  qua file JSON van con")
	for i in b.TRAN_THUOC:
		b._danh = true
		b.nhip()
	dat(g.g("cong") == c0 and b.thuoc().is_empty(), "  het %d tran thi het thuoc" % b.TRAN_THUOC)
	var ho: int = b.co("vl", "ho")
	dat(b.phat() and not b.phat() and b.co("vl", "ho") == ho + 1, "bua phat moi ngay mot la")
	st["ngay"] = int(st["ngay"]) + 1
	dat(not b.phat(), "  ngu mot giac ma chua danh tran nao thi chua co")
	for i in b.PHAT_TRAN:
		b._danh = true
		b.nhip()
	dat(b.phat(), "  hom sau, danh du %d tran thi lai co" % b.PHAT_TRAN)
	dat(not b.bat_mach().is_empty(), "bat mach co loi khuyen")

# ---------- bang ----------
func _mo(q: String, the := "") -> void:
	g._close_overlay()
	b.mo(q)
	if the != "":
		b.bang.the = the
		b.bang._quen()
		b.bang.dung()
	await _nhip(4)

const BANG := [["ds", ""], ["loren", "dap"], ["loren", "chuyen"], ["loren", "he"], ["tiemda", "mua"], ["tiemda", "ghep"], ["tiemda", "ban"], ["tiembua", ""], ["nhabuon", "ban"], ["nhabuon", "hiem"], ["nhabuon", "doi"],
	["thaythuoc", "mach"], ["thaythuoc", "thuoc"], ["daubep", "nau"], ["daubep", "cho"], ["chuongthu", ""]]

func _nut(t: String) -> Button:      # nut o ben phai, dung y chu nay (the con cung ten thi bo qua)
	for x in g.overlay.find_children("*", "Button", true, false):
		if x.text == t and x.position.x > 300.0:
			return x
	return null

func _bang() -> void:
	await b.vao()
	_day()
	var p = null
	# moi mon trong moi bang deu khong tran, khong de nhau
	for q in BANG:
		await _mo(q[0], q[1])
		p = b.bang
		var hong := {}
		if p.loi_bo_cuc() != "":
			hong[p.loi_bo_cuc()] = true
		var n: int = p.ds.muc.size()
		if q[0] != "ds":
			for i in n:
				if p.ds.muc.size() > i and not p.ds.muc[i].get("tinh", false):
					p.bam(i)
					await _nhip(2)
					if p.loi_bo_cuc() != "":
						hong[p.loi_bo_cuc()] = true
					if q[1] == "chuyen":
						p.tu = ""
						p.dung()
		dat(hong.is_empty() and n > 0, "bang %s %s: %d the %s" % [q[0], q[1], n, hong.keys().slice(0, 4)])
	# cung bang ay khi gui trong tron
	g.st["items"] = {"riu1": 1, "ao1": 1}
	g.st["wear"] = {"vu": "riu1", "ao": "ao1", "bua": "", "nhan": "", "nhan2": "", "an": ""}
	for k in ["da", "vl", "kham", "dap"]:
		g.st[k] = {}
	g.st["xu"] = 0
	g._sum()
	for q in BANG:
		await _mo(q[0], q[1])
		dat(p.loi_bo_cuc() == "", "  tui rong: %s %s %s" % [q[0], q[1], p.loi_bo_cuc()])
	_day()
	# bam that bang ngon tay
	await _mo("loren", "dap")
	p.chon = {"loai": "do", "id": "gay2"}
	p.dung()
	var xu0: int = g.kho.xu()
	await g._bam(g._nut("Đập!"))
	dat(g.kho.cap_dap("gay2") == 1 and g.kho.xu() < xu0, "bam nut Dap")
	p.chon = {"loai": "do", "id": "riu4.hoa"}
	g.st["dap"]["riu4.hoa"] = 0
	p.dung()
	dat(not p.giu and p.muon_giu, "duoi +4 khong dot bua")
	g.st["dap"]["riu4.hoa"] = 4
	p.dung()
	dat(p.giu and p.may, "tu +4 co bua thi tu bat san")
	await g._bam(g._nut("☑ May"))
	dat(not p.may and p.giu, "bam tat bua may")
	g.kho.r.seed = 5
	var i := 0
	while g.kho.cap_dap("riu4.hoa") < 7 and b.co("vl", "giu") > 0 and i < 9:
		i += 1
		await g._bam(g._nut("Đập!"))
	dat(g.kho.cap_dap("riu4.hoa") >= 6, "co bua giu thi khong tut (+%d sau %d lan)" % [g.kho.cap_dap("riu4.hoa"), i])
	var may0: int = b.co("vl", "may")
	dat(p.giu == (b.co("vl", "giu") > 0) and may0 == 2, "  het bua thi tu tat, khong dung bua may khi khong bat")
	# loi nhac bua o +7 tro len: dung chu, mot dong, khong tran, chi hien khi chua bat bua
	for n in [4, 6, 7, 8, 9]:
		for la in [0, 2]:
			for bat in [false, true]:
				if bat and la == 0:
					continue
				g.st["dap"]["riu4.hoa"] = n
				g.st["vl"]["giu"] = la
				p.chon = {"loai": "do", "id": "riu4.hoa"}
				p.muon_giu = bat
				p.dung()
				await _nhip(2)
				var l: String = p.loi_dap(n, "riu4.hoa")
				var hien: bool = g.overlay.find_children("*", "Label", true, false).any(func(x: Label) -> bool: return x.text == l and x.is_visible_in_tree() and x.get_line_count() == 1)
				dat(hien and p.loi_bo_cuc() == "" and (l.contains("vẫn giữ") if bat and la >= g.kho.BUA_GIU[n] else l.contains("cần 3 Bùa") if bat else l.contains("tụt")), "  +%d, %d bua, %s: %s %s" % [n, la, "bat" if bat else "tat", l, p.loi_bo_cuc()])
	p.muon_giu = true
	g.st["vl"]["giu"] = 3
	# chuyen cap: gay3 +3 sang gay2
	g.st["dap"] = {"gay3": 5}
	await _mo("loren", "chuyen")
	await g._cham(p.ds.global_position + p.ds.cho(0).get_center())
	await _nhip()
	dat(p.tu == "gay3", "chon mon cu")
	for k in p.ds.muc.size():
		if p.ds.muc[k]["x"]["id"] == "gay2":
			p.bam(k)
	await g._bam(_nut("Chuyển cấp"))
	dat(g.kho.cap_dap("gay2") == 4 and g.kho.cap_dap("gay3") == 0, "chuyen +5 thanh +4 (%d)" % g.kho.cap_dap("gay2"))
	# doi he
	await _mo("loren", "he")
	p.chon = {"loai": "do", "id": "riu4.hoa"}
	p.dung()
	await g._bam(g._nut("Mộc"))
	await g._bam(g._nut("Nung lại"))
	dat(b.co("do", "riu4.moc") == 1 and b.co("do", "riu4.hoa") == 0 and g.st["wear"]["vu"] == "riu4.moc" and b.co("da", "moc3") == 1, "doi he Hoa sang Moc, van dang deo")
	# tiem da: mua, them so luong
	await _mo("tiemda", "mua")
	var m0: int = b.co("vl", "mai")
	await g._bam(_nut("+10"))
	await g._bam(_nut("+1"))
	await g._bam(_nut("-1"))
	await g._bam(g._nut("Mua %d" % p.sl))
	dat(b.co("vl", "mai") == m0 + 10, "mua %d Da Mai mot lan bam" % (b.co("vl", "mai") - m0))
	# phu ong: ban ca loat phai hoi lai
	await _mo("nhabuon", "ban")
	var n1: int = b.du_ban(1).size()
	xu0 = g.kho.xu()
	await g._bam(g._nut("Bán %d món Thường" % n1))
	dat(b.du_ban(1).size() == n1 and g.kho.xu() == xu0 and p.loi_bo_cuc() == "", "ban ca loat: hoi lai da %s" % p.loi_bo_cuc())
	await g._bam(g._nut("Thôi"))
	dat(p.hoi.is_empty() and g.kho.xu() == xu0, "  thoi thi khong mat gi")
	await g._bam(g._nut("Bán %d món Thường" % n1))
	await g._bam(g._nut("Bán hết"))
	dat(b.du_ban(1).is_empty() and g.kho.xu() > xu0, "  dong y thi ban, +%d xu" % (g.kho.xu() - xu0))
	p.chon = {"loai": "do", "id": "kiem4.kim.thuy"}
	p.dung()
	xu0 = g.kho.xu()
	await g._bam(g._nut("Bán 1"))
	dat(b.co("do", "kiem4.kim.thuy") == 1 and not p.hoi.is_empty() and p.loi_bo_cuc() == "", "ban mon co he: hoi lai %s" % p.loi_bo_cuc())
	# doi vat
	await _mo("nhabuon", "doi")
	p.tu = "dong"
	p.sang = "sen"
	p.dung()
	var s0: int = b.co("vl", "sen")
	await g._bam(_nut("Đổi"))
	dat(b.co("vl", "sen") == s0 + 1, "doi dong lay hat sen")
	# nau canh lua
	await _mo("daubep", "nau")
	var c0: int = b.co("do", "com1")
	await g._bam(g._nut("Canh lửa"))
	await _nhip()
	dat(p.the == "lua" and p.loi_bo_cuc() == "" and b.co("do", "com1") == c0 + 3, "canh lua: phan co ban vao gui ngay %s" % p.loi_bo_cuc())
	for k in 3:
		while p.bep != null and (p.bep.nhip != k or p.bep.nghi > 0.0 or p.bep.x < p.bep.vung.x + 0.03 or p.bep.x > p.bep.vung.y - 0.05):
			await g.get_tree().process_frame
		await g._cham(Vector2(386, 213))
	await cho(0.9)
	dat(p.the == "nau" and b.co("do", "com1") == c0 + 5, "  trung ba nhip: them hai phan (%d)" % (b.co("do", "com1") - c0))
	await g._bam(g._nut("Nấu ngay"))
	dat(b.co("do", "com1") == c0 + 8, "  nau ngay: ba phan")
	# thuoc, thu
	await _mo("thaythuoc", "mach")
	await g._bam(g._nut("Nhận bùa"))
	dat(not b.phat_duoc() and g._nut("Mai quay lại").disabled, "nhan bua phat")
	g.st["xu"] = 9000
	await _mo("chuongthu")
	p.chon = {"loai": "thu", "id": "ngua"}
	p.dung()
	await g._bam(g._nut("Mua · 4.500"))
	dat(g.cuoi.dang() == "ngua", "mua ngua thi cuoi luon")
	await g._bam(g._nut("Xuống đi bộ"))
	dat(g.cuoi.dang() == "", "xuong di bo")
	await g._bam(g._nut("Cưỡi con này"))
	dat(g.cuoi.dang() == "ngua", "cuoi lai")
	await g._bam(g._nut("Quán khác"))
	await _nhip()
	dat(p.quan == "ds", "nut Quan khac mo danh sach")
	await g._bam(g._nut("Đóng"))
	dat(g.overlay == null, "nut Dong")
	# nut tren man hinh va phim
	var ids: Array = g.hud.buttons().map(func(x: Dictionary) -> String: return x["id"])
	dat(ids.has("bht_ds") and ids.has("bht_ve") and not ids.has("san") and not ids.has("tu"), "nut ngoai man hinh: Quan xa, Tro ve")
	await g._tap(KEY_B)
	dat(g.overlay != null and p.quan == "ds", "phim B mo danh sach quan")
	await g._tap(KEY_ESCAPE)
	dat(g.overlay == null, "  Esc dong")
	await g._tap(KEY_M)
	dat(g._nut("Về chỗ cũ") != null, "ban do co nut Ve cho cu")
	await g._bam(g._nut("Về chỗ cũ"))
	await cho(1.0)
	dat(g.room == "nui", "  bam thi ve")
	await g._tap(KEY_M)
	await g._bam(g._nut("Phố Chợ Mây"))
	await cho(1.0)
	dat(b.o(), "ban do co nut vao pho")
	# dang trong pho ma bam di lam nhiem vu: tu ve roi chay tiep
	g.nang.dan = "chinh"
	g.tu.bat_chay()
	await cho(1.2)
	dat(not b.o() and g.nang.dan == "chinh" and g.tu.chay, "bam di nhiem vu trong pho: ve cho cu roi chay tiep")
	g.tu.dung()
	# dau bang ban do luc cuoi truyen, nhieu nut nhat, khong tran
	g.st["stage"] = 50
	g.troi.on = true
	for t in g.troi.TIET:
		g.st["tiet"] = t
		g._close_overlay()
		g._open_map()
		await _nhip(3)
		if g.overlay.size.x > 462.0 or g.overlay.size.y > 256.0:
			dat(false, "bang ban do tran: %s %s" % [t, g.overlay.size])
	dat(g.overlay != null and g._nut("Phố Chợ Mây") != null, "bang ban do khi du nut")
	await g._shot("ban_do_du")
	g._close_overlay()
	g.troi.on = false
	await b.vao()
	for k in b.TRO:
		if g.bht_choi == null:
			b.mo(k)
			dat(g.overlay == null and String(g.notice[0]).contains("đang dựng"), "tro %s chua co: bao dang dung" % k)

# ---------- chup ----------
func _chup() -> void:
	await b.vao()
	_day()
	g.st["bht"]["thuoc"] = {"id": "gan", "con": 5}
	g.st["thu"] = ["trau", "ngua"]
	g.st["cuoi"] = "ngua"
	g._sum()
	g.lop.bien.clear()
	await cho(0.4)
	await g._shot("pho")
	for q in BANG:
		await _mo(q[0], q[1])
		await cho(0.15)
		await g._shot("%s_%s" % q)
	var p = b.bang
	await _mo("loren", "dap")
	p.muon_may = true
	p.dung()
	p._dap("riu4.hoa")
	await cho(0.15)
	await g._shot("dap_xong")
	g.st["dap"]["gay2"] = 7
	p.chon = {"loai": "do", "id": "gay2"}
	p.dung()
	await cho(1.6)
	await g._shot("dap_nhac")
	g.st["dap"].erase("gay2")
	await _mo("loren", "chuyen")
	p.tu = "riu4.hoa"
	p.sang = "gay2"
	p.dung()
	await cho(0.1)
	await g._shot("chuyen2")
	await _mo("loren", "he")
	p.sang = "thuy"
	p.dung()
	await cho(0.1)
	await g._shot("he2")
	await _mo("nhabuon", "ban")
	await g._bam(g._nut("Bán %d món Thường" % b.du_ban(1).size()))
	await cho(0.1)
	await g._shot("ban_loat")
	await _mo("daubep", "nau")
	await g._bam(g._nut("Canh lửa"))
	await cho(0.6)
	await g._shot("canh_lua")
	for k in [["pho_ren", "loren", 80], ["pho_bep", "daubep", -60], ["pho_chuong", "chuongthu", 60], ["pho_thap", "thap", 0]]:
		g._close_overlay()
		g.arena.hero["pos"] = g.spot("bht_" + k[1]) + Vector2(k[2], 30)
		g.cam = g._cam_goal()
		await cho(0.3)
		await g._shot(k[0])
	await _mo("chuongthu")
	p.chon = {"loai": "thu", "id": "rong"}
	p.dung()
	await cho(0.1)
	await g._shot("thu_rong")
	g._close_overlay()
	g.tro_thu.mo()
	await cho(0.4)
	await g._shot("tro_thu")
	g._close_overlay()
	g._open_map()
	await cho(0.2)
	await g._shot("ban_do")
	dat(true, "chup")

# ---------- can bang xu ----------
# moi moc: giai doan truyen, bac vung san vua suc luc do, cap mon hay dap
const MOC := [[6, 0, 2], [14, 1, 3], [22, 2, 3], [32, 3, 4], [40, 4, 4], [50, 5, 4], [52, 5, 5]]
const DICH := [4, 7, 10]
const BAY_DO := 1500
const BOSS_DO := 250
const LAN_DAP := 1500

func _rong() -> void:                # giu lai mon da co (de con roi mon moi), chi don xu va nguyen lieu
	g.st["xu"] = 0
	g.st["vl"] = {}
	g.st["da"] = {}
	g.toasts.clear()
	g.nang.drops.clear()
	g.rot.ds.clear()

func _ban_do() -> float:             # gia ban lai het do, mon an chi tinh nhu mot phan
	var t := 0.0
	for id in g.st["items"]:
		if not id in b.KHONG_BAN:
			t += float(int(g.st["items"][id]) * b.gia_ban("do", id))
	return t

# mot bay quai: di dung duong that rot.vao, rot.ha, rot.ket (kho.roi nam trong rot.ha)
func _bay(waves: Array) -> void:
	g.arena.fighting = true
	g.rot.vao(waves, "bay", true)
	for w in waves:
		for q in w:
			var f: Dictionary = g.arena.FOES[q].duplicate()
			f.merge({"kind": q, "pos": g.arena.hero["pos"], "ta": 1.3} if not g.rot.con_ta and randf() < g.rot.CO_TA else {"kind": q, "pos": g.arena.hero["pos"]}, true)
			g.rot.con_ta = g.rot.con_ta or f.has("ta")
			g.rot.ha(f)
	g.rot.chuoi = 0
	g.arena.fighting = false
	g.rot.ket(true)

func _thu_boss(bac: int) -> void:
	var id: String = g.arena.v9.SO.VUNG[bac]["boss"].pick_random()
	var f: Dictionary = g.arena.FOES[id].duplicate()
	f.merge({"kind": id, "pos": g.arena.hero["pos"]}, true)
	g.arena.fighting = true
	g.rot.vao([[id]], "truyen", true)
	g.rot.chia = []
	g.rot.ha(f)
	g.arena.fighting = false
	g.rot.ket(true)
	g.rot.boss(g.arena.hero["pos"], bac)

# thu nhap trung binh moi lan: [xu, da mai, ban lai do roi]
func _thu_nhap(lam: Callable, n: int) -> Array:
	g.st["items"] = {"riu1": 1, "ao1": 1, "com1": 1}
	_rong()
	var xu := 0.0
	var mai := 0.0
	for i in n:
		lam.call()
		xu += g.kho.xu()
		mai += b.co("vl", "mai")
		_rong()
	return [xu / n, mai / n, _ban_do() / n]

# dap mot mon tu +0: gia tri trung binh [xu, mai, giu, may, so lan dap] khi lan dau cham +4, +7, +10
# cach: 0 khong bua; 1 bua giu tu +4; 2 giu va may tu +4. Gia va ti le lay thang tu kho, chi khong goi _sum va _save
func _dap_thu(id: String, cach: int) -> Array:
	var tong := [[0.0, 0.0, 0.0, 0.0, 0.0], [0.0, 0.0, 0.0, 0.0, 0.0], [0.0, 0.0, 0.0, 0.0, 0.0]]
	var kho = g.kho
	for lan in LAN_DAP:
		g.st["dap"].erase(id)
		g.st["hut"].erase(id)
		var t := [0.0, 0.0, 0.0, 0.0, 0.0]
		var moc := 0
		while moc < 3:
			var n: int = kho.cap_dap(id)
			var bua: bool = kho.CO_DAP[n] < 100 and n >= 4
			var gia: Array = kho.gia_dap(id)
			t[0] += gia[0]
			t[1] += gia[1]
			t[4] += 1.0
			t[3] += float(cach == 2 and bua)
			if kho.r.randf() * 100.0 < kho.co_dap(id, cach == 2 and bua):
				g.st["dap"][id] = n + 1
				g.st["hut"].erase(id)
			else:
				g.st["hut"][id] = int(g.st["hut"].get(id, 0)) + 1
				if n >= kho.VE_GIU:
					if cach > 0:
						t[2] += kho.BUA_GIU[n]
					else:
						g.st["dap"][id] = maxi(3, n - 1)
			if kho.cap_dap(id) >= DICH[moc]:
				for i in 5:
					tong[moc][i] += t[i] / LAN_DAP
				moc += 1
	g.st["dap"].erase(id)
	g.st["hut"].erase(id)
	return tong

# can bao nhieu lan: dung Da Mai nhat duoc truoc, thieu thi mua o Tiem Da
func _lan(c: Array, thu: Array, ban: bool) -> int:
	var xu: float = thu[0] + (thu[2] if ban else 0.0)
	var bua: float = c[2] * b.GIA_VL["giu"] + c[3] * b.GIA_VL["may"]
	return ceili(maxf((c[0] + bua) / xu, (c[0] + bua + c[1] * b.GIA_VL["mai"]) / (xu + thu[1] * b.GIA_VL["mai"])))

func _can_xu() -> void:
	seed(20)
	g.kho.r.seed = 20
	g.st["vo"] = ["hoa", "moc", "thuy", "tho", "kim"]
	var thu := []
	print("\nTHU NHAP moi lan (xu | Da Mai | ban lai het do roi)")
	for m in MOC:
		g.st["stage"] = m[0]
		var bays: Array = []
		for k in g.maps:
			for p in g.maps[k]["packs"]:
				if int(p.get("min", 0)) <= m[0] and (int(p.get("min", 0)) >= m[0] - 8 or m[0] <= 14):
					bays.append(p["waves"])
		var x := [_thu_nhap(func() -> void: _bay(bays.pick_random()), BAY_DO), _thu_nhap(func() -> void: _thu_boss(m[1]), BOSS_DO)]
		thu.append(x)
		print("  stage %d  bay quai (%d loai): %.0f | %.2f | %.0f    boss bac %d: %.0f | %.2f | %.0f" % [m[0], bays.size(), x[0][0], x[0][1], x[0][2], m[1] + 1, x[1][0], x[1][1], x[1][2]])
	_rong()
	print("\nGIA DAP tu +0 (xu, Da Mai, bua Giu, bua May, so lan dap)")
	var gia := {}
	for cap in [2, 3, 4, 5]:
		var id: String = g.DO.goc.keys().filter(func(k: String) -> bool: return g.DO.goc[k]["cap"] == cap and g.DO.goc[k]["o"] == "vu")[0]
		g.st["items"][id] = 1
		for cach in 3:
			gia["%d%d" % [cap, cach]] = _dap_thu(id, cach)
			for i in 3:
				var c: Array = gia["%d%d" % [cap, cach]][i]
				var bua: float = c[2] * b.GIA_VL["giu"] + c[3] * b.GIA_VL["may"]
				print("  cap %d %s +%d: %.0f xu, %.0f mai, %.1f giu, %.1f may, %.0f lan; mua het = %.0f xu" % [cap, ["khong bua", "bua giu", "giu + may"][cach], DICH[i], c[0], c[1], c[2], c[3], c[4], c[0] + c[1] * b.GIA_VL["mai"] + bua])
	# doi chieu voi kho.dap that: +0 len +7, khong bua
	g.st["items"]["gay3"] = 1
	var that := 0.0
	for lan in 150:
		g.st["dap"].erase("gay3")
		g.st["hut"].erase("gay3")
		g.st["xu"] = 9000000
		g.st["vl"]["mai"] = 90000
		while g.kho.cap_dap("gay3") < 7:
			g.kho.dap("gay3", false, false)
		that += (9000000.0 - g.kho.xu()) / 150.0
	var uoc: float = gia["30"][1][0]
	dat(absf(that - uoc) < uoc * 0.15, "uoc tinh khop kho.dap that: %.0f so voi %.0f xu" % [uoc, that])
	print("\nSO LAN CAN DANH de dap mot mon tu +0 (chi xu nhat duoc | ca ban lai do roi), cach re nhat")
	for i in MOC.size():
		var m: Array = MOC[i]
		for j in 3:
			var o := []
			for x in thu[i]:
				for ban in [false, true]:
					var tot := 1 << 30
					var c0 := 0
					for cach in 3:
						var n := _lan(gia["%d%d" % [m[2], cach]][j], x, ban)
						if n < tot:
							tot = n
							c0 = cach
					o.append("%d (%s)" % [tot, ["khong bua", "giu", "giu+may"][c0]])
			print("  stage %d mon cap %d +%d: bay %s | %s    boss bac %d %s | %s" % [m[0], m[2], DICH[j], o[0], o[1], m[1] + 1, o[2], o[3]])
	print("\nTHU CUOI, so lan danh (bay / boss, chi xu nhat duoc)")
	for k in g.cuoi.DS:
		var tien: int = g.cuoi.DS[k]["gia"]
		if tien > 0:
			print("  %s %d xu: %s" % [g.cuoi.DS[k]["ten"], tien, ", ".join(range(MOC.size()).map(func(i: int) -> String: return "stage %d: %d / %d" % [MOC[i][0], ceili(tien / thu[i][0][0]), ceili(tien / thu[i][1][0])]))])
	print("\nHANG HIEM, tong gia mot ngay (8 phut) va so lan danh de mua het")
	for i in MOC.size():
		g.st["stage"] = MOC[i][0]
		var t := 0.0
		for n in 100:
			g.st["ngay"] = n + 1
			for x in b.hang():
				t += x["gia"] / 100.0
		print("  stage %d: %.0f xu = %d bay / %d boss" % [MOC[i][0], t, ceili(t / thu[i][0][0]), ceili(t / thu[i][1][0])])
	print("\nBUA, so lan danh cho mot la o stage 6 / 22 / 50 (bay quai)")
	for k in b.BUA:
		print("  %s %d xu: %s" % [g.kho.NL[k], b.GIA_VL[k], " / ".join([0, 2, 5].map(func(i: int) -> String: return "%.1f" % (b.GIA_VL[k] / thu[i][0][0])))])
	dat(thu.all(func(x: Array) -> bool: return x[0][0] > 0.0 and x[1][0] > x[0][0]), "boss luon duoc nhieu xu hon bay quai")
