extends RefCounted
# --part=cap: phep tinh kinh nghiem, len cap, tiem nang, file luu cu, can bang voi quai.  --part=bando: keo, cham, bang ben.  *_anh: chup
var g

func dat(ok: bool, s: String) -> void:
	g._check(ok, s)

func cho(t: float) -> void:
	await g.get_tree().create_timer(t).timeout

func moi(gd := 0, r := "rung") -> void:
	g.auto = true
	g.busy = false
	g.st = g._new_state()
	g.st["stage"] = gd
	g.st["seen"] = g.maps.keys().slice(0, 12)
	g._sum()
	g.enter(r, Vector2(g.maps[r]["start"][0], g.maps[r]["start"][1]))

func chay(game, part: String) -> void:
	g = game
	g.bot = false
	match part:
		"cap":
			_tinh()
			_nhan()
			_tiem()
			await _luu()
			await _tran()
			await _bang()
		"cap_anh": await _anh_cap()
		"bando": await _bando()
		"bando_anh": await _anh_bd()

func _tinh() -> void:
	var c = g.capdo
	var ok := true
	for i in range(1, c.MAX):
		ok = ok and c.can(i) > 0 and c.can(i + 1) > c.can(i) and c.cap_tu(c.tong(i + 1)) == i + 1 and c.cap_tu(c.tong(i + 1) - 1) == i
	dat(ok, "bang kinh nghiem tang deu, doi qua lai dung")
	dat(c.cap_tu(0) == 1 and c.cap_tu(999999999) == c.MAX, "cap 1 toi cap %d" % c.MAX)
	dat(c.lech(10, 10) == 1.0 and c.lech(30, 10) == 0.1 and c.lech(10, 14) > 1.0, "quai thap cho it, quai cao cho them")
	dat(g.NODES.keys().all(func(r: String) -> bool: return c.VUNG.has(r)) and c.VUNG.size() == g.NODES.size(), "vung nao cung co cap")

func _nhan() -> void:
	var c = g.capdo
	moi()
	var m0: float = g.arena.hero["max"]
	dat(c.cap() == 1 and c.cong()["mau"] == 0.0, "van moi: cap 1, chua cong gi")
	c.nhan(c.tong(2) - 1)
	dat(c.cap() == 1, "thieu 1 diem: chua len")
	c.nhan(1)
	dat(c.cap() == 2 and g.arena.hero["max"] > m0, "du diem: cap 2, mau %d" % g.arena.hero["max"])
	var xu: int = g.kho.xu()
	c.nhan(c.tong(11) - int(g.st["exp"]))
	dat(c.cap() == 11 and g.kho.xu() - xu == 600, "nhay mot luc nhieu cap: du qua hai moc 5 va 10")
	c.nhan(99999999)
	dat(c.cap() == c.MAX and c.phan() == 1.0, "cap cao nhat thi dung")
	var e: int = g.st["exp"]
	c.nhan(500)
	dat(int(g.st["exp"]) == e, "cap cao nhat: khong cong nua")
	g.training = true
	moi()
	c.nhan(500)
	dat(int(g.st["exp"]) == 0, "tap luyen khong tinh kinh nghiem")
	g.training = false

func _tiem() -> void:
	var c = g.capdo
	moi()
	c.nhan(c.tong(21))
	dat(c.con_diem() == 0 and g.st["diem"].values().all(func(x: int) -> bool: return x == 5), "tu chia deu 20 diem")
	var s0: int = g.pl.suc()
	g.kho.them_xu(5000)
	var xu: int = g.kho.xu()
	dat(c.chia_lai() and c.con_diem() == 20 and g.kho.xu() == xu - c.gia_lai(), "chia lai: tra du diem, tru dung xu")
	dat(not c.chia_lai(), "chua chia gi thi khong mat xu lan nua")
	for i in 20:
		c.them("ben")
	dat(not c.them("ben") and int(g.st["diem"]["ben"]) == 20 and g.g("mau") >= 60.0, "don het vao suc ben: mau +%d" % g.g("mau"))
	dat(g.pl.suc() == s0, "suc manh chi tinh do, vo, ban: %d" % s0)
	c.nhan(c.tong(41) - int(g.st["exp"]))
	for i in 20:
		c.them("ben")
	dat(int(g.st["diem"]["ben"]) == c.TRAN and c.con_diem() == 10, "mot dong khong qua %d diem" % c.TRAN)

func _luu() -> void:
	var c = g.capdo
	moi(20)
	c.xet_truyen()
	dat(c.cap() == c.cap_gd(20), "file luu cu o giai doan 20: bu len cap %d" % c.cap())
	var e: int = g.st["exp"]
	c.xet_truyen()
	dat(int(g.st["exp"]) == e, "bu dung mot lan")
	g.st["stage"] = 21
	c.xet_truyen()
	dat(int(g.st["exp"]) > e, "xong mot buoc truyen: +%d" % (int(g.st["exp"]) - e))
	for x in [{"exp": -5}, {"exp": "abc"}, {"exp": 1e18}, {"diem": {"suc": 999, "ben": "x", "la": 4}}, {"diem": [1]}, {"exp_gd": -9}]:
		moi(10)
		c.xet_truyen()
		g.st.merge(x, true)
		g.kho.don(g._new_state())
		c.don()
		g._sum()
		var n := 0
		for k in g.st["diem"]:
			n += int(g.st["diem"][k])
		dat(c.cap() >= 1 and c.cap() <= c.MAX and n <= c.so_diem() and g.st["diem"].size() == 4, "file hong %s: van chay" % [x])
	moi(12)
	c.xet_truyen()
	c.nhan(77)
	e = g.st["exp"]
	var ma: String = g.st["ma"]
	g._save()
	dat(g._load() and int(g.st["exp"]) == e and typeof(g.st["exp"]) == TYPE_INT, "luu roi doc lai: %d" % e)
	dat(ma.length() == 16 and g.st["ma"] == ma and g._new_state()["ma"] != ma, "ma nhan vat giu nguyen qua file luu, van moi thi ma moi")
	await g.get_tree().process_frame

func _tran() -> void:
	var c = g.capdo
	moi(1)
	c.xet_truyen()
	var e: int = g.st["exp"]
	var gd := func() -> void: g._stage(1)
	g.fight([["dacon", "dacon"]])
	await cho(0.3)
	var f: Dictionary = g.arena.foes[0]
	dat(f["cap"] == 1, "quai rung tre dau van: cap %d" % f["cap"])
	for x in g.arena.foes.duplicate():
		x["state"] = "rest"
		x["khungroi"] = true
		g.arena._hurt(x, 9999.0, "Thổ", Vector2.ZERO)
	await cho(0.6)
	dat(int(g.st["exp"]) - e == 2 * c.exp_quai(1), "ha hai con cap 1: +%d" % (int(g.st["exp"]) - e))
	while g.arena.fighting or g.busy:
		await g.get_tree().process_frame
	# phan nho cap va phan quai duoc them phai xap xi nhau, de do kho giu nguyen
	for L in [10, 25, 40, 50, 60]:
		moi()
		var mau0: float = 100.0 + 3.0 * L        # mau cua nguoi co do vua tam
		c.nhan(c.tong(L))
		var h: float = c.he_quai(L)
		var minh_dau: float = 1.0 + c.cong()["cong"] / (100.0 + 0.8 * L)
		var minh_trau: float = 1.0 + c.cong()["mau"] / mau0
		dat(absf(minh_dau / h - 1.0) < 0.12 and absf(minh_trau / h - 1.0) < 0.16, "cap %d: don %.2f, mau %.2f so voi quai %.2f" % [L, minh_dau, minh_trau, h])

func _bang() -> void:
	var c = g.capdo
	moi(9, "rung")
	c.xet_truyen()
	g.st["diem_tu"] = false
	c.nhan(c.tong(10) - int(g.st["exp"]))
	await cho(0.2)
	dat(g.hud.at(Vector2(20, 20)) == "cap", "cham vao mat minh")
	g.press("cap", false)
	await cho(0.3)
	dat(g.overlay != null and g.overlay.size.y <= 262.0, "bang cap do vua man")
	var con: int = c.con_diem()
	dat(con >= 1, "tat tu chia: con %d diem" % con)
	await g._bam(g.overlay.find_child("them_suc", true, false))
	await cho(0.1)
	dat(c.con_diem() == con - 1, "bam +1: chia duoc")
	await g._bam(g._nut("Tự chia"))
	await cho(0.1)
	dat(c.con_diem() == 0 and g.st["diem_tu"], "bat tu chia: chia het")
	await g._tap(KEY_P)
	await cho(0.2)
	dat(g.overlay == null, "phim P dong bang")
	g.gon.mo_menu()
	await cho(0.2)
	dat(g.overlay.find_child("m_cap", true, false) != null and g.overlay.size.y <= 262.0, "Menu co muc Cap do, vua man")
	g._close_overlay()

func _bando() -> void:
	moi(8, "dong")
	g.st["seen"] = ["nui", "rung", "dong", "troi", "lang", "dam"]
	g._open_map()
	await cho(0.3)
	var to = g.bd.to
	dat(to.pins.size() == g.NODES.size() and g.overlay.size.y <= 262.0, "%d vung, bang cao %d" % [to.pins.size(), int(g.overlay.size.y)])
	var o0: Vector2 = to.get_global_rect().get_center()
	to.toi("dong", true)
	var m0: Vector2 = to.mep
	await _keo(o0, o0 + Vector2(-90, 40))
	dat(to.mep.distance_to(m0 + Vector2(90, -40)) < 14.0, "keo: to ban do di theo tay %s" % [to.mep - m0])
	var d0: String = g.bd.dang
	dat(g.bd.dang == d0, "keo khong lam doi noi dang xem")
	await _keo(o0, o0 + Vector2(4000, 4000))
	dat(to.mep == Vector2.ZERO, "keo qua mep thi dung lai")
	for r in g.NODES:                # vung nao cung keo toi va bam trung duoc
		to.toi(r, true)
		var p: Vector2 = to.get_global_rect().position + Vector2(g.NODES[r]) - to.mep
		var nen: bool = to._o_nho().has_point(p - to.get_global_rect().position) or to._nut(0).has_point(p - to.get_global_rect().position) or to._nut(1).has_point(p - to.get_global_rect().position)
		await g._cham(p)
		await g.get_tree().process_frame
		await g.get_tree().process_frame
		if g.bd.dang != r or nen:
			dat(false, "bam vao %s ma ra %s" % [r, g.bd.dang])
	dat(true, "bam trung ca %d vung" % g.NODES.size())
	g.bd.chon("loa")
	dat(g._nut("Đi nhanh") == null, "noi chua toi: khong di nhanh duoc")
	g.bd.chon("rung")
	dat(g._nut("Đi nhanh") != null and g._nut("Tự chạy tới") != null, "noi da toi: hai cach di")
	g.st["seen"] = g.maps.keys()
	for s in [8, 30, 53]:
		g.st["stage"] = s
		for che in ["pl", "truyen"]:
			g.st["che"] = che
			for r in g.NODES:
				g.bd.chon(r)
				await g.get_tree().process_frame
				await g.get_tree().process_frame
				if g.overlay.size.y > 252.0:
					dat(false, "bang ben tran o %s: %d" % [r, int(g.overlay.size.y)])
	dat(true, "bang ben vua khung o moi vung")
	g._close_overlay()

func _keo(a: Vector2, b: Vector2) -> void:
	for i in 12:
		var e: InputEvent
		var p := a.lerp(b, clampf((i - 1) / 9.0, 0.0, 1.0))
		if i in [0, 11]:
			e = InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = i == 0
		else:
			e = InputEventMouseMotion.new()
			e.button_mask = MOUSE_BUTTON_MASK_LEFT
			e.relative = (b - a) / 9.0 * g.get_viewport().get_screen_transform().get_scale() if i > 1 else Vector2.ZERO
		e.position = g.get_viewport().get_screen_transform() * p
		e.global_position = e.position
		Input.parse_input_event(e)
		await g.get_tree().process_frame

func _anh_bd() -> void:
	for x in [[8, 6, "dong", "bd_dau"], [30, 21, "chudong", "bd_giua"], [53, 40, "vuondao", "bd_cuoi"]]:
		moi(x[0], x[2])
		g.st["che"] = "pl"
		g.st["seen"] = g.NODES.keys().slice(0, x[1])
		g.capdo.xet_truyen()
		g._open_map()
		await cho(0.4)
		await g._shot(x[3])
		if x[2] == "dong":
			g.bd.to.toi("rung", true)
			g.bd.chon("rung")
			await cho(0.2)
			await g._shot("bd_chon")
		g._close_overlay()
		await cho(0.3)

func _anh_cap() -> void:
	moi(12, "dam")
	g.capdo.xet_truyen()
	g.capdo.nhan(150)
	await cho(2.5)
	await g._shot("cap_hud")
	g.capdo.mo_bang()
	await cho(0.3)
	await g._shot("cap_bang")
	g._close_overlay()
	await cho(0.3)
	g.gon.mo_menu()
	await cho(0.3)
	await g._shot("cap_menu")
	g._close_overlay()
	await cho(0.3)
	g.capdo.nhan(g.capdo.tong(15) - int(g.st["exp"]))
	await cho(0.5)
	await g._shot("cap_len")
	await cho(3.0)
	g.fight([["song", "song", "tom"]])
	await cho(0.5)
	g.arena.foes[0]["khungroi"] = true
	g.arena._hurt(g.arena.foes[0], 9999.0, "Thổ", Vector2.ZERO)
	await cho(0.15)
	await g._shot("cap_danh")
