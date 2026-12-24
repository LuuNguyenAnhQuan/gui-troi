extends RefCounted
# Bai tu kiem nut thoat (part = thoat) va lop hieu ung (part = lop). main.gd goi: await load("res://thu8.gd").new().chay(self, part)
# "thoat" bam that vao cac nut; ve man dau la nap lai ca man nen bai chay thanh ba khuc, dem bang g.ve_lan.

var g

func chay(game, part: String) -> void:
	g = game
	if part == "lop":
		await _lop()
		g._finish()
	else:
		await _thoat()

func dat(ok: bool, s: String) -> void:
	g._check(ok, s)

func cho(s := 0.5) -> void:
	await g.get_tree().create_timer(s).timeout

func nut(ten: String) -> Button:
	for b in g.ui.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and not b.is_queued_for_deletion() and b.text.begins_with(ten):
			return b
	return null

func bam(ten: String, nghi := 0.5) -> void:
	var b := nut(ten)
	dat(b != null, "co nut '%s'" % ten)
	if b != null:
		b.pressed.emit()
	await cho(nghi)

func esc() -> void:
	await g._tap(KEY_ESCAPE)
	await cho(0.1)

func _thoat() -> void:
	g.auto = false
	g.save_path = "user://test_thoat.json"
	if g.ve_lan == 0:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
		g.fails = 0
		await _khuc1()
	elif g.ve_lan == 1:
		await _khuc2()
	else:
		dat(FileAccess.file_exists(g.save_path), "con file luu")
		g._title()
		await cho()
		await bam("Chơi tiếp")
		dat(g.room == "troi" and int(g.st["stage"]) == 7 and not g.busy and not g.arena.fighting, "bo giua tran boss: vao lai dung cho, dung buoc")
		await esc()
		await g._shot("tam_dung_di_dao")
		dat(nut("Lưu và về màn hình chính") != null and nut("Rời trận") == null, "luc di dao: co ve man dau, khong co roi tran")
		await esc()
		dat(g.overlay == null, "ESC dong bang")
		print("  loi khuc truoc: ", FileAccess.get_file_as_string("user://thoat_loi.txt"))
		g.fails += int(FileAccess.get_file_as_string("user://thoat_loi.txt"))
		g.auto = true
		g._finish()

func _ghi_loi() -> void:
	var cu := int(FileAccess.get_file_as_string("user://thoat_loi.txt")) if g.ve_lan > 0 else 0
	var f := FileAccess.open("user://thoat_loi.txt", FileAccess.WRITE)
	f.store_string(str(cu + g.fails))
	f.close()

func _khuc1() -> void:
	g._title()
	await cho()
	await g._shot("man_dau")
	await bam("Phòng tập")
	await g._shot("chon_mon")
	await bam("Quay lại")
	dat(nut("Chơi mới") != null, "phong tap: quay lai man dau tu bang chon mon")
	await bam("Phòng tập")
	await esc()
	await cho()
	dat(nut("Chơi mới") != null, "ESC o bang chon mon cung quay lai")
	await bam("Phòng tập")
	await bam(g.VO.MON["hoa"]["ten"])
	await bam("Quay lại")
	dat(nut(g.VO.MON["moc"]["ten"]) != null, "tu bang chon do quay lai bang chon mon")
	await bam(g.VO.MON["hoa"]["ten"])
	await bam("Đồ thường", 1.0)
	dat(g.arena.fighting and g.training, "dang tap")
	dat(g.hud.buttons().any(func(b: Dictionary) -> bool: return b["id"] == "cai"), "dang danh van co nut tam dung")
	await esc()
	dat(g.overlay != null, "ESC mo bang tam dung")
	await g._shot("tam_dung_tap")
	var t0: float = g.arena.clock
	await cho(0.4)
	dat(g.arena.clock == t0, "tam dung thi tran dung han")
	await bam("Tập tiếp")
	dat(g.arena.clock > t0 and g.arena.fighting, "tap tiep")
	g.press("cai", false)
	await cho(0.1)
	await bam("Đổi môn")
	dat(not g.arena.fighting and nut(g.VO.MON["kim"]["ten"]) != null, "doi mon giua chung")
	await bam(g.VO.MON["kim"]["ten"])
	await bam("Đồ Thần", 1.0)
	dat(g.st["mon"] == "kim" and g.arena.fighting, "vao tap mon moi")
	g.arena.hero["hp"] = 0.0
	await cho(0.6)
	while g.dlg.visible:
		g.advance.emit()
		await cho(0.3)
	await cho()
	dat(nut("Thử lại") != null, "thua trong phong tap: hoi thu lai")
	await bam("Thử lại", 1.0)
	await esc()
	await bam("Thôi tập")
	dat(nut("Chơi mới") != null and g.room == "" and not g.training, "thoi tap ve man dau")
	dat(not FileAccess.file_exists(g.save_path), "phong tap khong ghi file luu")
	# vao choi, roi mot tran bai quai
	await bam("Chơi mới")
	await bam("Phiêu lưu")
	await bam("Chọn")
	dat(g.room == "nui" and not g.busy, "vao game")
	g.st["stage"] = 5
	g.enter("rung", Vector2(300, 250))
	var bay: Dictionary = g.packs.filter(func(p: Dictionary) -> bool: return p.get("min", 0) <= 5)[0]
	var n: int = g.packs.size()
	g.arena.hero["pos"] = Vector2(bay["pos"][0], bay["pos"][1])
	await cho(1.0)
	dat(g.arena.fighting, "cham bai quai")
	var thua: int = g.thua
	await esc()
	await g._shot("tam_dung_danh")
	await bam("Rời trận")
	dat(not g.arena.fighting and not g.busy and g.thua == thua and g.packs.size() == n and g.roi == "", "roi tran: khong tinh thua, bai quai con do")
	dat(Vector2(g.arena.hero["pos"]).distance_to(Vector2(bay["pos"][0], bay["pos"][1])) > 62.0, "roi tran: dung xa bai quai")
	# dang nghe thoai (cot truyen) ma muon thoat
	g.st["che"] = "truyen"
	g.st["stage"] = 5
	g.enter("dong", Vector2(300, 250))
	g.arena.hero["pos"] = g.spot("coc") + Vector2(0, 16)
	g._interact()
	await cho(0.4)
	dat(g.dlg.visible and g.nut_dung.visible, "dang thoai van co nut tam dung")
	await g._shot("thoai_co_nut")
	await esc()
	var loi: String = g.dlg_text.text
	await g._tap(KEY_SPACE)
	await cho(0.3)
	dat(g.dlg_text.text == loi, "bang dang mo thi khong lo cau thoai")
	dat(g.overlay == null and g.dlg.visible, "phim cach bam nut Choi tiep, cau thoai con nguyen")
	await esc()
	await g._shot("tam_dung_thoai")
	g.st["met"].append("Thu nua chung")
	_ghi_loi()
	await bam("Lưu và về màn hình chính")

func _khuc2() -> void:
	dat(g.room == "" and g.overlay == null and g.arena.foes.is_empty(), "nap lai man sach se")
	g._title()
	await cho()
	await bam("Chơi tiếp")
	dat(g.room == "dong" and int(g.st["stage"]) == 5 and not g.st["met"].has("Thu nua chung") and not g.st["party"].has("coc"), "thoat giua cau chuyen: ve lai luc truoc khi noi")
	g.st["stage"] = 7
	g.st["che"] = "pl"
	for k in ["coc", "cua", "ong", "gau", "cop"]:
		g.st["party" if g.st["party"].size() < 3 else "call"].append(k)
	g.enter("troi", Vector2(320, 250))
	g.arena.hero["pos"] = g.spot("troi") + Vector2(0, 20)
	g._interact()
	for i in 30:
		await cho(0.3)
		if nut("Đánh luôn") != null:
			await bam("Đánh luôn")
		if g.arena.fighting:
			break
	dat(g.arena.fighting, "vao tran Han Than")
	await cho(0.7)
	await g._shot("boss_ra_san")
	await esc()
	_ghi_loi()
	await bam("Lưu và về màn hình chính")

# ---------- lop hieu ung ----------
func _lop() -> void:
	var l = g.lop
	g.auto = false
	g.st = g._new_state()
	g.st["stage"] = 8
	g.st["vo"] = g.VO.ORDER.duplicate()
	g.st["mon"] = "hoa"
	g.enter("lang", Vector2(530, 340))
	g.cam = g._cam_goal()
	g.busy = true
	await cho(0.5)
	await g._shot("lop_vung")
	var p: Vector2 = g.arena.hero["pos"]
	var q := p + Vector2(60, 0)
	var vang := Color("#ffd23f")
	l.bien.clear()
	var ds := [["hien_quai", 0.55, {"r": 14.0, "col": vang}], ["boss_den", 1.6, {"r": 24.0, "he": "Hỏa", "col": Color("#ff7a3a")}], ["tan", 0.6, {"kind": "qua", "r": 14.0, "he": "Hỏa", "col": Color("#ff7a3a")}],
		["trung", 0.3, {"g": 0.4, "col": vang}], ["no_dat", 0.4, {"r": 22.0, "col": vang}], ["ne", 0.4, {"dir": Vector2.RIGHT, "k": 1.0}], ["an", 1.1, {}], ["noi_gian", 0.9, {"r": 22.0, "he": "Thổ", "col": Color("#e0b04a")}],
		["quy", 2.6, {}], ["hoa_giai", 2.4, {"kind": "han"}], ["thang", 1.0, {"to": true}], ["nga", 1.4, {}], ["mo_ruong", 2.2, {"mon": "riu4", "col": vang}], ["nhat_manh", 2.2, {}], ["ket_ban", 1.8, {"col": Color("#8fe08f")}],
		["lo_bimat", 2.0, {}], ["xong_viec", 1.1, {}], ["buoc", 0.4, {"mua": false, "k": 1.0}], ["buoc", 0.4, {"mua": true, "k": 1.0}]]
	for x in ds:
		dat(l.has_method(x[0]), "co ham " + x[0])
		l.hien(x[0], q, x[1], x[2])
		await cho(x[1] * 0.4)
		await g._shot("lop_" + x[0])
		await cho(x[1] * 0.75)
		dat(l.ds.is_empty(), "%s tu tan" % x[0])
	for x in [["loe", 0.7, {"pos": Vector2(240, 130), "col": vang}], ["toi_lai", 1.6, {}], ["khung_phim", 1.8, {}], ["het_chuong", 5.0, {"so": 7}]]:
		l.tren_man(x[0], x[1], x[2])
		await cho(x[1] * 0.4)
		await g._shot("lop_" + x[0])
		await cho(x[1] * 0.7)
		dat(l.man.is_empty(), "%s tu tan" % x[0])
	# gan vao tran that
	l.dem.clear()
	var a = g.arena
	a.begin([["qua", "qua"]])
	await cho(0.3)
	a.foes[0]["khungroi"] = true
	a._hurt(a.foes[0], 9999.0, "Hỏa", Vector2.ZERO)
	a.shots.append({"pos": p + Vector2(40, 0), "v": Vector2(30, 0), "dmg": 1.0, "t": 3.0, "de": "qua"})
	a.hero["hp"] = a.hero["max"] * 0.2
	await cho(0.2)
	await g._shot("lop_tran")
	dat(l.dem.get("hien_quai", 0) == 2 and l.dem.get("tan", 0) == 1 and l.dem.get("trung", 0) >= 1, "tran that: hien, trung, tan " + str(l.dem))
	a._end(false)
	g.busy = false
	var ruong: Dictionary = g.things.filter(func(t: Dictionary) -> bool: return t["look"] == "ruong")[0]
	a.hero["pos"] = Vector2(ruong["pos"]) + Vector2(0, 14)
	await g._interact()
	await cho(0.8)
	await g._shot("lop_ruong_that")
	dat(l.dem.get("mo_ruong", 0) == 1, "mo ruong that co hieu ung")
	# nhieu don cung luc khong phinh to
	for i in 300:
		l.hien("trung", p, 0.2, {"g": 0.0, "col": vang})
	dat(l.ds.size() <= l.TOI_DA, "so hieu ung co tran")
	await cho(0.4)
	g.auto = true
