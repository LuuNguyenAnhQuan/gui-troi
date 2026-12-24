extends RefCounted
# --part=cr: chuyện riêng: dữ liệu, chỗ đặt, tiến độ, lưu, ghép mảnh, chơi trọn một chuyện. --part=cr1 cr2 cr3: máy chơi trọn một chuyện. --part=crtrum: mọi trùm hiện ra được. cranh: chụp hình
var g
var c

func dat(ok: bool, s: String) -> void:
	g._check(ok, s)

func _moi(ban: Array) -> void:
	g.st = g._new_state()
	g.st["stage"] = 53
	g.st["exp_gd"] = 53
	g.st["exp"] = g.capdo.tong(50)
	g.st["vo"] = ["hoa", "moc", "thuy", "kim", "tho"]
	g.st["mon"] = "hoa"
	g.st["che"] = "pl"
	g.st["call"] = ban.duplicate()
	for r in g.maps:
		if g.capdo.VUNG.has(r): g.st["seen"].append(r)
	for o in ["vu", "ao", "bua", "nhan"]:           # đồ Thần +5, như người vừa phá đảo Phiêu Lưu
		var k: String = g.DO.goc.keys().filter(func(i: String) -> bool: return g.DO.goc[i]["cap"] == 4 and g.DO.goc[i]["o"] == o)[0]
		g.st["items"][k] = 1
		g.st["dap"][k] = 5
		g.st["wear"][o] = k
	g.capdo.tu_chia()
	g._sum()

func chay(game, p: String) -> void:
	g = game
	c = g.cr
	c.bat_thu = true
	g.busy = false
	if p == "crtrum": await _trum()
	elif p == "cranh": await _anh()
	elif p in ["cr1", "cr2", "cr3"]: await _choi({"cr1": "khoaphu", "cr2": "moclan", "cr3": "coc"}[p])      # vác, đưa, giữ
	else: await _chinh()

func _chinh() -> void:
	var ban: Array = g.arena.FRIENDS.keys()
	dat(c.ds.size() == 62 and ban.all(func(k: String) -> bool: return c.ds.has(k)), "62 ban deu co chuyen rieng")
	_moi(ban)
	dat(ban.all(func(k: String) -> bool: return c.mo(k)), "phá đảo rồi thì mở đủ 62 chuyện")
	for id in ban:
		var d: Dictionary = c.ds[id]
		dat(not g.maps[c.nha(id)]["packs"].is_empty() and not g.maps[d["v2"]]["packs"].is_empty() and g.arena.FOES.has(d["quai"]), "%s: hai vung deu co quai" % id)
		g.enter(c.nha(id), c.cho_nha(id))
		dat(not g.blocked(c.cho_nha(id) + Vector2(0, 14)) or not g.blocked(c.cho_nha(id) + Vector2(18, 6)) or not g.blocked(c.cho_nha(id) + Vector2(-18, 6)), "%s: dung canh duoc" % id)
		dat(g.things.any(func(t: Dictionary) -> bool: return t["id"] == "cr_" + id), "%s: co o nha" % id)
		g.room = ""
		g.enter(d["v2"], c.cho_diem(id, 4)[0])
		for h in [1, 3, 4]:
			var o: Array = c.cho_diem(id, h)
			dat(o.all(func(q: Vector2) -> bool: return not g.blocked(q)), "%s hoi %d: cho dat di toi duoc" % [id, h])
			if o.size() > 1:
				var gan := 9999.0
				for i in o.size():
					for j in i: gan = minf(gan, o[i].distance_to(o[j]))
				dat(gan > 60.0, "%s hoi %d: rai xa nhau (%d)" % [id, h, int(gan)])
	# chưa rủ, chưa tới thì chưa mở; đang chơi mạng thì không có
	_moi(["coc"])
	dat(c.mo("coc") and not c.mo("son"), "chua ru thi chua co chuyen")
	g.st["seen"].erase("rung")
	dat(not c.mo("coc"), "chua toi vung thu hai thi chua mo")
	g.st["seen"].append("rung")
	# săn quái
	g.enter("dong", c.cho_nha("coc"))
	c._nhan("coc")
	dat(c.dich("coc") == ["dong", "bay"] and c.san_day() == "coc", "hoi 0: dan toi bai san")
	var can: int = c.can("coc")
	c.diet(can - 1)
	dat(c.buoc("coc") == 1 and c.dem("coc") == can - 1, "dem quai")
	c.diet(5)
	dat(c.buoc("coc") == 2 and c.dich("coc")[1] == "cr_coc", "du quai thi ve tra")
	c.dat("coc", 0, 1, 9)
	c.dat("coc", 0, 0, c.dem("coc"))
	g.packs.clear()
	g.cho_ve.clear()
	c._nhan("coc")
	dat(c.dem("coc") == 9 and not g.packs.is_empty(), "gac lai roi nhan lai: con nguyen so da ha, bai co quai")
	dat(c._ba_mon("coc") == c._ba_mon("coc"), "ba mon ky niem khong gieo lai duoc")
	c.dat("coc", 0, 2, can)
	# lưu rồi mở lại
	g.nang.dan = "cr:coc"
	g._save()
	g.st = g._new_state()
	dat(g._load() and c.buoc("coc") == 2 and typeof(g.st["cr"]["coc"][0]) == TYPE_INT, "luu va mo lai con nguyen")
	for x in [{"coc": "hong"}, {"la": [1, 1, 1]}, {"coc": [9, 7, -4]}, {"coc": [1, 1, 99]}, {"coc": [4, 1, 3]}, {"coc": [1, 2]}, {"coc": [0, 1, 999]}, {"coc": [null, 1, 1]}]:
		g.st["cr"] = x
		c.don()
		g.enter("rung", c.cho_diem("coc", 4)[0])
		dat(g.st["cr"].keys().all(func(k: String) -> bool: return c.ds.has(k) and c.hoi(k) <= 5 and c.buoc(k) <= 2) and c.viec("coc") != "", "file luu hong %s van mo duoc" % JSON.stringify(x))
	# ghép mảnh
	g.st["vl"]["manh"] = c.GHEP
	var th: int = c.thieu().size()
	dat(c.ghep_duoc() and c.ghep(c.thieu()[0]) and c.thieu().size() == th - 1 and g.nang.n("vl", "manh") == 0, "ghep manh duoc mot mon Than Thoai")
	dat(not c.ghep_duoc() and not c.ghep(c.thieu()[0]), "het manh thi khong ghep duoc")
	dat(g.bht.gia_ban("vl", "manh") == 0, "manh khong ban duoc")
	g.nang.bang_viec()

func _choi(id: String) -> void:          # máy đánh thật, đồ mạnh: chỉ xem luồng năm hồi, độ khó đo bằng cong_cu/do_chuyen*
	_moi(g.arena.FRIENDS.keys())
	for k in ["gau", "cop", "son"]:
		g.st["call"].erase(k)
		g.st["party"].append(k)
	for o in ["vu", "ao", "bua", "nhan"]:
		var k: String = g.DO.goc.keys().filter(func(i: String) -> bool: return g.DO.goc[i]["cap"] == 5 and g.DO.goc[i]["o"] == o)[0]
		g.st["items"][k] = 1
		g.st["dap"][k] = 10
		g.st["wear"][o] = k
	g._sum()
	g.bot = true
	await _tron(id)

func _tron(id: String) -> void:
	var d: Dictionary = c.ds[id]
	var n0: int = g.nang.n("vl", "manh")
	var t4: int = g.st["items"].size()
	for lan in 60:
		if c.xong(id): break
		var h: int = c.hoi(id)
		if c.buoc(id) == 1 and h == 0:
			c.diet(10)
			continue
		var di: Array = c.dich(id)
		var r: String = di[0]
		var tid: String = "cr_" + id if c.buoc(id) != 1 or h == 2 else "crv_" + id
		g.room = ""
		g.enter(r, c.cho_vat(tid))
		g.packs.clear()
		dat(g.things.any(func(t: Dictionary) -> bool: return t["id"] == tid), "%s hoi %d buoc %d: vat dung cho" % [id, h, c.buoc(id)])
		g.arena.hero["hp"] = g.arena.hero["max"]
		g.busy = true
		var t0: float = g.clock
		await c.noi_vat(tid)
		g.busy = false
		print("  %s hoi %d: %.0f giay -> hoi %d buoc %d dem %d" % [id, h, g.clock - t0, c.hoi(id), c.buoc(id), c.dem(id)])
	dat(c.xong(id) and g.nang.n("vl", "manh") == n0 + 1 and g.st["items"].size() > t4, "%s: choi tron nam hoi, duoc manh va mon do" % id)

func _trum() -> void:
	_moi(g.arena.FRIENDS.keys())
	for id in c.ds:
		var d: Dictionary = c.ds[id]
		g.room = ""
		g.enter(d["v2"], c.cho_diem(id, 4)[0])
		c.dat(id, 4, 1)
		c.tran = [1.0, 1.0]
		g.lock = Rect2(g._cam_at(g.arena.hero["pos"]), Vector2(480, 270))
		g.arena.begin([[]], {"tuong": d["quai"], "ten_tuong": d["trum"], "nhan": 11.0})
		var f: Array = g.arena.foes.filter(func(x: Dictionary) -> bool: return x.has("to"))
		dat(f.size() == 1 and f[0]["name"] == d["trum"] and f[0]["max"] > 1000, "%s: trum %s mau %d" % [id, d["trum"], f[0]["max"] if f.size() else 0])
		for i in 90:
			g.arena.hero["hp"] = g.arena.hero["max"]
			await g.get_tree().process_frame
		dat(f[0]["pos"].is_finite() and g.arena.foes.has(f[0]), "%s: trum dung vung" % id)
		g.arena._end(false)
		c.tran = []
		g.lock = Rect2()

func _anh() -> void:
	_moi(g.arena.FRIENDS.keys())
	g.troi.on = false
	c.dat("coc", 1, 1, 2)
	c.dat("son", 0, 1, 11)
	c.dat("khoaphu", 4, 1, 0)
	c.dat("vua", 5, 0, 0)
	g.st["vl"]["manh"] = 15
	g.enter("dong", c.cho_nha("coc") + Vector2(20, 14))
	await g._shot("cr_nha")
	g.nang.mo_viec()
	await g._shot("cr_bang")
	g._close_overlay()
	g.enter("rung", c.cho_diem("coc", 1)[2] + Vector2(16, 10))
	await g._shot("cr_dau")
	g._window()
	c.bang_ghep()
	await g._shot("cr_ghep")
	g._close_overlay()
	g.enter("congmay", c.cho_diem("khoaphu", 4)[0] + Vector2(-60, 20))
	await g._shot("cr_trum0")
	c.tran = c.he()
	g.lock = Rect2(g._cam_at(g.arena.hero["pos"]), Vector2(480, 270))
	g.arena.begin([[]], {"tuong": "tphuong", "ten_tuong": c.ds["khoaphu"]["trum"], "nhan": 11.0})
	await g.get_tree().create_timer(0.8).timeout
	await g._shot("cr_trum")
	g.arena._end(false)
