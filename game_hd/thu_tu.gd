extends RefCounted
# Kiem tu chay, tu san quai, ban di theo, am thanh, hieu ung moi.
# tu = luat; tu1..tu3 = tu chay toi dich cua tung giai doan; tu4, tu5 = tu san quai o cac vung (truyen / phieu luu)
var g
var a

func dat(ok: bool, s: String) -> void:
	g._check(ok, s)

func cho(s: float) -> void:
	var t: float = g.clock
	while g.clock - t < s:
		await g.get_tree().process_frame

func vao(r: String, p := Vector2.INF) -> void:
	if a.fighting:                 # tran do dang: danh cho xong han, khong thi no keo Khoi ve vung cu
		a.waves.clear()
		for f in a.foes:
			f["hp"] = 1.0
		g.tu.danh = true
		var t: float = g.clock
		while (a.fighting or g.busy) and g.clock - t < 30.0:
			a.hero["hp"] = a.hero["max"]
			await g.get_tree().process_frame
	a._end(false)
	g.room = ""
	g.enter(r, p if p != Vector2.INF else Vector2(g.maps[r]["start"][0], g.maps[r]["start"][1]))
	g.busy = false
	g.lock = Rect2()
	g.tu.tat()

func chay(game, part: String) -> void:
	g = game
	a = g.arena
	g.bot = false
	g.st = g._new_state()
	g.st["vo"] = g.VO.ORDER.duplicate()
	g.st["mon"] = "hoa"
	g.st["party"] = ["coc", "gau", "cop"]
	g.st["call"] = ["ong", "giong"]
	match part:
		"tu": await _luat()
		"tu4", "tu5", "tu6", "tu7": await _san(int(part.right(1)) - 4)
		_: await _duong(int(part.right(1)) - 1)

func _luat() -> void:
	# tieng du cho moi boss, moi chieu, moi vu khi quy
	var thieu: Array = []
	for k in a.FOES:
		if a.FOES[k]["ai"] in a.BOSS:
			var n: String = "chudong" if a.FOES[k]["ai"] == "re" else k
			for x in ["b_" + n, "d_" + n]:
				if not g.sounds.has(x) and not x in thieu:
					thieu.append(x)
	for m in g.VO.ORDER:
		for i in 4:
			if not g.sounds.has("k_%s%d" % [m, i]):
				thieu.append(m + str(i))
	for id in g.DO.goc:                   # mon co he dung tieng mon goc
		if g.DO.all[id]["cap"] >= 3 and g.DO.all[id]["o"] == "vu" and not g.sounds.has("v_" + id):
			thieu.append("v_" + id)
	for id in a.FRIENDS:
		if not g.sounds.has("g_" + a.FRIENDS[id]["he"]):
			thieu.append("g_" + a.FRIENDS[id]["he"])
	for f in g.lop.TIENG:
		if not g.sounds.has(g.lop.TIENG[f][0]):
			thieu.append(f)
	dat(thieu.is_empty() and g.sounds.size() >= 70, "du tieng: %d, thieu %s" % [g.sounds.size(), thieu])
	# nut muc tieu: bam la chay, bam nua la dung, tu buoc di cung dung
	g.st["stage"] = 22
	await vao("nui", Vector2(300, 250))
	g.packs.clear()
	await cho(0.3)
	var p0: Vector2 = a.hero["pos"]
	await g._cham(Vector2(60, 52))
	dat(g.tu.chay and g.overlay == null and g.nang.dan == "chinh", "bam dong muc tieu: tu chay")
	await cho(1.2)
	dat(p0.distance_to(a.hero["pos"]) > 60.0, "  Khoi tu di %d buoc" % p0.distance_to(a.hero["pos"]))
	await g._shot("tu_chay")
	await g._cham(Vector2(60, 52))
	p0 = a.hero["pos"]
	await cho(0.5)
	dat(not g.tu.chay and p0.distance_to(a.hero["pos"]) < 3.0, "bam lan nua: dung")
	await g._tap(KEY_C)
	dat(g.tu.chay, "phim C cung tu chay")
	g.hud.stick = Vector2(0, 1)
	await cho(0.1)
	g.hud.stick = Vector2.ZERO
	dat(not g.tu.chay, "gat can di chuyen: tu chay dung")
	await g._cham(g.hud.viec_box().get_center())
	dat(g.overlay != null and g._nut("Chạy tới") != null, "o ben canh mo bang nhiem vu")
	await g._bam(g._nut("Chạy tới"))
	dat(g.tu.chay and g.overlay == null, "nut Chay toi trong bang")
	await g._tap(KEY_C)
	# ban dong hanh: di sau luc chay, di loanh quanh luc dung
	await vao("lang", Vector2(380, 270))
	g.packs.clear()
	await cho(0.5)
	var sau := 0
	var tong := 0
	var ket_t := 0
	var xa := 0.0
	await vao("nui", Vector2(300, 250))
	g.packs.clear()
	g.st["stage"] = 22
	g.nang.dan = "chinh"
	g.tu.bat_chay()
	var t0: float = g.clock
	while g.clock - t0 < 12.0 and g.tu.chay:
		await g.get_tree().process_frame
		if g.clock - t0 < 1.0 or a.dung_t > 0.0 or a.vet.size() < 12:
			continue
		var huong: Vector2 = (Vector2(a.hero["pos"]) - Vector2(a.vet[-10])).normalized()
		for b in a.allies:
			var v: Vector2 = Vector2(b["pos"]) - Vector2(a.hero["pos"])
			tong += 1
			sau += int(v.dot(huong) < 0.0)
			xa = maxf(xa, v.length())
			ket_t += int(g.blocked(b["pos"]))
	dat(tong > 100 and sau > tong * 0.85 and xa < 120.0, "ban di sau lung: %d/%d nhip, xa nhat %d" % [sau, tong, int(xa)])
	dat(ket_t < tong * 0.05, "  khong di xuyen tuong (%d nhip)" % ket_t)
	g.tu.tat()
	await vao("lang", Vector2(380, 270))
	g.packs.clear()
	var cho_dung := {}
	xa = 0.0
	ket_t = 0
	t0 = g.clock
	await cho(2.0)
	while g.clock - t0 < 16.0:
		await cho(1.0)
		for b in a.allies:
			var o := Vector2i(Vector2(b["pos"]) / 8.0)
			cho_dung[b["id"] + str(o)] = true
			xa = maxf(xa, Vector2(b["pos"]).distance_to(a.hero["pos"]))
			ket_t += int(g.blocked(b["pos"]))
	dat(cho_dung.size() >= 12 and xa < 90.0 and ket_t == 0, "Khoi dung yen: ban di loanh quanh %d cho, xa nhat %d" % [cho_dung.size(), int(xa)])
	await g._shot("loanh_quanh")
	# tran nho thi danh ho, tran boss va viec rieng thi khong
	await vao("lang", Vector2(380, 270))
	g.packs.clear()
	g.tu.danh = true
	g.busy = true
	a.begin([["bdao" if a.FOES.has("bdao") else a.FOES.keys()[0]]])
	dat(g.tu.duoc(), "quai nho: duoc danh ho")
	t0 = g.clock
	while a.fighting and g.clock - t0 < 30.0:
		await g.get_tree().process_frame
	dat(not a.fighting and a.hero["hp"] > 0.0, "  tu danh xong trong %.1f giay" % (g.clock - t0))
	a._end(false)
	for k in ["han", "chan", "ke"]:
		g.am_dem.clear()
		a.begin([[k]])
		var h0: float = a.foes[0]["hp"]
		p0 = a.hero["pos"]
		var ban: Array = a.allies.duplicate()
		a.allies.clear()
		dat(not g.tu.duoc() and g.am_dem.get("b_" + k, 0) == 1, "%s: khong danh ho, co tieng ra san" % a.FOES[k]["name"])
		t0 = g.clock
		var tu_di := false
		while a.fighting and g.clock - t0 < 14.0 and (g.clock - t0 < 3.0 or g.am_dem.get("d_" + k, 0) == 0):
			await g.get_tree().process_frame
			a.hero["hp"] = a.hero["max"]
			tu_di = tu_di or a.move != Vector2.ZERO or a.hold_atk
		dat(not tu_di and a.foes[0]["hp"] >= h0, "  Khoi dung yen cho nguoi choi")
		dat(g.am_dem.get("d_" + k, 0) >= 1, "  boss lay da co tieng (%d)" % g.am_dem.get("d_" + k, 0))
		a.allies.assign(ban)
		a._end(false)
	for k in ["han", "chan", "ke"]:          # vat can nam giua: boss phai di vong toi noi, khong dung huc mai
		a.begin([[k]])
		var ban2: Array = a.allies.duplicate()
		a.allies.clear()
		a.foes[0].merge({"pos": Vector2(612, 292), "state": "rest", "t": 0.2}, true)
		a.hero["pos"] = Vector2(489.8, 281.8)
		var xa0: float = Vector2(a.foes[0]["pos"]).distance_to(a.hero["pos"])
		var gan := xa0
		t0 = g.clock
		while a.fighting and g.clock - t0 < 9.0:
			await g.get_tree().process_frame
			a.hero["hp"] = a.hero["max"]
			a.hero["pos"] = Vector2(489.8, 281.8)
			gan = minf(gan, Vector2(a.foes[0]["pos"]).distance_to(a.hero["pos"]))
		dat(gan < 106.0, "  %s bi chan van toi duoc cho Khoi (con cach %d, luc dau %d)" % [a.FOES[k]["name"], gan, xa0])
		a.allies.assign(ban2)
		a._end(false)
	a.begin([["bdao"]], {"kind": "giu", "pos": Vector2(380, 270), "hp": 50.0, "max": 50.0, "t": 9.0})
	dat(not g.tu.duoc(), "viec co luat rieng: khong danh ho")
	a._end(false)
	# tieng chieu, vu khi than, tuyet chieu, danh lien
	g.tu.tat()
	g.st["wear"]["vu"] = "riu4"
	g._sum()
	a.begin([["bdao", "bdao"]])
	g.am_dem.clear()
	a.foes[0]["hp"] = 9999.0
	a.khi = 100.0
	a.cast(0)
	await cho(1.5)
	a.khi = 100.0
	a.cast(3)
	dat(g.am_dem.get("k_hoa0", 0) == 1 and g.am_dem.get("k_hoa3", 0) == 1 and g.lop.dem.get("tuyet", 0) >= 1, "chieu va tuyet chieu co tieng, co man chop")
	await cho(0.15)
	await g._shot("tuyet_chieu")
	await cho(2.5)
	for i in 240:
		a.hero["pos"] = Vector2(a.foes[0]["pos"]) + Vector2(-a.foes[0]["r"] - 14.0, 0)
		a.hero["hp"] = a.hero["max"]
		a.hero["dir"] = Vector2.RIGHT
		a.want_atk = 0.1
		await g.get_tree().process_frame
	dat(g.am_dem.get("v_riu4", 0) >= 3 and g.am_dem.get("p_set", 0) >= 1, "riu than: tieng rieng %d, set %d" % [g.am_dem.get("v_riu4", 0), g.am_dem.get("p_set", 0)])
	dat(a.lien >= 5, "danh lien: %d" % a.lien)
	await g._shot("lien_hoan")
	a._end(false)
	# nga thi tat tu dong
	g.tu.danh = true
	g.tu.san = true
	g.tu.thua()
	dat(not g.tu.danh and not g.tu.san, "Khoi nga: tat tu dong")
	g.give("riu4")
	await cho(0.5)
	await g._shot("do_quy")
	g.busy = false

# tung giai doan: dung o dich cu, bam chi duong, Khoi phai tu toi noi moi
func _duong(phan: int) -> void:
	var hong := 0
	var n := 0
	var dai := 0.0
	g.tu.dem["ne"] = 0
	for s in range(phan, 53, 3):
		g.st["stage"] = maxi(0, s - 1)
		var cu: Array = g.nang.dich("chinh")
		g.st["stage"] = s
		var d: Array = g.nang.dich("chinh")
		if d.is_empty() or d[0] == "":
			print("  giai doan ", s, " khong co dich")
			continue
		var tu: String = cu[0] if not cu.is_empty() and cu[0] != "" else "nui"
		if tu == d[0] and s >= 18 and s % 2 == 0:
			tu = "xom"            # them duong xa
		await vao(tu)
		g.nang.dan = ""
		g.tu.bam_chay()
		g.tu.danh = true
		var toi0: int = g.tu.dem["toi"]
		var t0: float = g.clock
		var vuong := ""
		while g.clock - t0 < 260.0 and g.tu.dem["toi"] == toi0:
			await g.get_tree().process_frame
			if a.fighting:
				a.hero["hp"] = a.hero["max"]
			elif not g.tu.chay and not g.busy and g.tu.dem["toi"] == toi0:
				vuong = "dung o %s %s: %s" % [g.room, a.hero["pos"], g.notice[0]]
				break
		n += 1
		dai = maxf(dai, g.clock - t0)
		if g.tu.dem["toi"] == toi0 or g.room != d[0]:
			hong += 1
			print("  hong: giai doan ", s, " tu ", tu, " toi ", d, " dang o ", g.room, " ", a.hero["pos"], " ban ", g.busy, " danh ", a.fighting, " | ", vuong)
	dat(hong == 0 and n > 10, "tu chay toi noi %d/%d giai doan, lau nhat %d giay" % [n - hong, n, int(dai)])

func _san(phan: int) -> void:         # 4 phan, hai phan cot truyen, hai phan phieu luu
	var che := "" if phan < 2 else "pl"
	g.st["che"] = che
	var kq: Array = []
	for r in g.maps:
		var ps: Array = g.maps[r]["packs"]
		if ps.is_empty():
			continue
		var s := 3
		for p in ps:
			s = maxi(s, int(p.get("min", 0)))
		if g.maps.keys().find(r) % 4 != phan:
			continue
		g.st["stage"] = s + 1
		g.st["thua"] = 0
		await vao(r)
		var cap := 1 if s < 8 else (2 if s < 20 else 3)          # do vua suc
		for o in g.DO.O:
			for id in g.DO.all:
				if g.DO.all[id]["o"] == o and g.DO.all[id]["cap"] == cap:
					g.st["wear"][o] = id
					g.st["items"][id] = 1
					break
		g._sum()
		await vao(r)
		g.tu.bam_danh()
		var tr0: int = g.tu.dem["tran"]
		var t0: float = g.clock
		var tong: int = g.packs.size()
		while g.clock - t0 < 45.0 and g.tu.danh:
			await g.get_tree().process_frame
			if g.auto and kq.is_empty() and (a.lien == 18 or absf(g.clock - t0 - 1.5) < 0.009):
				await g._shot("tu_san")
		kq.append([r, g.tu.dem["tran"] - tr0, tong, g.tu.danh, int(g.clock - t0)])
	var ok := 0
	for k in kq:
		ok += int(k[1] >= 2 and k[3])
	print("  ", kq)
	dat(ok >= kq.size() * 0.8, "tu san quai (%s): %d/%d vung danh duoc tu 2 bay va khong nga" % [che if che != "" else "truyen", ok, kq.size()])
