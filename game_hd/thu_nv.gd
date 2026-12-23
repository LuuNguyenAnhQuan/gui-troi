extends RefCounted
# Bai tu kiem chon nhan vat. main.gd goi: await load("res://thu_nv.gd").new().chay(self, part)
# nv: ca 10 nguoi di, danh, trung don, luu, doc, ban luu cu, doi ten trong loi thoai
# nv2: man chon bang phim va chuot that, bang nao cung khong con chu "Khoi"; nv3: chup ca 10 nguoi bon huong

var g
var xong_nv := false

func chay(game, part: String) -> void:
	g = game
	if part == "nv2":
		await _man()
	elif part == "nv3":
		await _anh()
	else:
		await _muoi()
		dat(xong_nv, "chay het bai")
	g._finish()

func dat(ok: bool, s: String) -> void:
	g._check(ok, s)

func cho(s := 0.3) -> void:
	await g.get_tree().create_timer(s).timeout

func _van(i: String, che := "truyen") -> void:
	g.nv.cho_moi = i
	g.che_moi = che
	g.st = g._new_state()
	g.enter("nui", Vector2(300, 250))
	g.busy = false

func _muoi() -> void:
	var nv = g.nv
	dat(nv.ds(false).size() == 5 and nv.ds(true).size() == 5 and nv.ds(false)[0] == "khoi", "nam nam, nam nu, Khoi dung dau")
	var ten := {}
	var net := {}
	var suc: Array = []
	for i in nv.DS:
		ten[nv.DS[i]["ten"]] = true
		net[nv.DS[i]["so"][0]] = true
		_van(i)
		suc.append(g.pl.suc())
		await cho(0.1)
		dat(g.st["nv"] == i and nv.id() == i and nv.ten() == nv.DS[i]["ten"], i + ": vao van dung nguoi")
		dat(g.art.spr[nv.hinh()]["n"] == 4 and g.art.spr[nv.hinh()]["rows"] == 3 and g.art.spr[nv.hinh()].has("white") and g.art.spr[nv.mat()]["w"] == 64, i + ": du hinh di, ban trang, chan dung")
		dat(g.g(nv.DS[i]["so"][0]) >= nv.DS[i]["so"][1], i + ": net rieng co hieu luc")
		var x0: float = g.arena.hero["pos"].x
		await g._tap(KEY_D, 0.4)
		dat(g.arena.hero["pos"].x > x0 + 20, i + ": di duoc")
		g.fight([["dalan"]])
		await cho(0.2)
		var f: Dictionary = g.arena.foes[0]
		f["pos"] = g.arena.hero["pos"] + Vector2(20, 0)
		g.arena.hero["dir"] = Vector2.RIGHT
		await g._tap(KEY_J, 0.03)
		await cho(0.4)
		dat(f["hp"] < f["max"], i + ": danh trung")
		g.arena.hit_hero(9.0, g.arena.hero["pos"] + Vector2(10, 0))
		await cho(0.05)
		dat(g.arena.hero["hp"] < g.arena.hero["max"], i + ": trung don")
		g.arena._end(false)
		await cho(0.3)
		g._save()
		g.nv.cho_moi = "khoi" if i != "khoi" else "sen"
		g.st = g._new_state()
		dat(nv.doc_luu() == i and g._load() and nv.id() == i, i + ": luu roi doc lai dung nguoi")
	xong_nv = true
	dat(ten.size() == 10 and net.size() == 10, "muoi ten, muoi net rieng khac nhau")
	dat(suc.max() - suc.min() <= 4, "suc manh dau van lech khong qua 4: %s" % [suc])
	# ban luu cu, ban luu hong
	nv.cho_moi = "yen"
	for s in ['{"stage": 1, "party": [], "call": [], "met": [], "room": "nui", "x": 300, "y": 250}', '{"nv": "khongco", "stage": 1, "party": [], "call": [], "met": [], "room": "nui", "x": 300, "y": 250}']:
		var o := FileAccess.open(g.save_path, FileAccess.WRITE)
		o.store_string(s)
		o.close()
		dat(nv.doc_luu() == "khoi" and g._load() and nv.id() == "khoi" and nv.ten() == "Khôi", "ban luu cu hoac la: ve Khoi")
	# loi thoai
	dat(nv.doi("Cậu đi với Khôi", "SỌ DỪA") == "Cậu đi với Khôi", "Khoi: giu nguyen cau chu")
	_van("yen")
	for c in [["Khôi nhặt được Mảnh Đất.", "", "Yến nhặt được Mảnh Đất."], ["Đi, tôi lăn theo cậu.", "SỌ DỪA", "Đi, tôi lăn theo cô."], ["Cậu tự hỏi bà cậu.", "THẦN ĐỒNG CỔ", "Cô tự hỏi bà của cô."], ["Ai bảo cậu ta là con gái?", "CHÚC ANH ĐÀI", "Ai bảo cậu ta là con gái?"],
		["Đánh xong rồi cậu về đâu?", "KHÔI", "Đánh xong rồi cậu về đâu?"], ["Nhưng cho cậu mượn tớ một mùa.", "THÁNH GIÓNG", "Nhưng cho cậu mượn tớ một mùa."], ["Chú em khỏe thế! Quý quá.", "LÝ THÔNG", "Cô em khỏe thế! Quý quá."], ["Cậu… cậu mở gương hộ ta được không?", "VƯƠNG SINH", "Cô… cô mở gương hộ ta được không?"], ["Mặt khôi ngô, tay cầu cậy.", "", "Mặt khôi ngô, tay cầu cậy."]]:
		dat(nv.doi(c[0], c[1]) == c[2], "doi: %s -> %s" % [c[0], nv.doi(c[0], c[1])])
	dat(nv.ten_vao("KHÔI") == "YẾN", "ten nguoi noi: " + nv.ten_vao("KHÔI"))
	g.dlg_name.text = ""
	await g.say("KHÔI", "Rồi sao nữa bà?")
	dat(g.dlg_name.text == "YẾN", "khung thoai ghi ten da chon")
	await g.noi("", "Khôi ngã. Nghỉ một lát rồi thử lại.")
	dat(g.dlg_text.text.begins_with("Yến ngã"), "loi ke dung ten")
	g.st["che"] = "pl"
	g.thoai.noi("KHÔI", "Khôi đây, cậu à.")
	dat(g.thoai.cho[-1]["loi"] == "Yến đây, cậu à." and g.thoai.tim("KHÔI") == g.arena.hero["pos"], "bong thoai dung nguoi, dung cho")
	g.arena.pop(Vector2.ZERO, "Tới lượt cậu gảy!", Color.WHITE)
	dat(g.arena.pops[-1]["s"] == "Tới lượt cô gảy!", "chu bay cung doi")
	_van("bach")
	dat(nv.doi("Đi, tôi theo cậu, Khôi ạ.", "ANH KHOAI") == "Đi, tôi theo cậu, Bách ạ.", "nam khac: van goi cau")

func nut(ten: String) -> Button:
	for b in g.ui.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and not b.is_queued_for_deletion() and b.text.begins_with(ten):
			return b
	return null

func _con_khoi(o: Node) -> String:       # chu "Khoi" con sot trong mot bang
	for c in o.find_children("*", "Control", true, false):
		if (c is Label or c is Button) and (c.text.contains("Khôi") or c.text.contains("KHÔI")):
			return c.text
	return ""

func _toi_man() -> void:
	(nut("Chơi mới") as Button).pressed.emit()
	await cho(0.6)
	(nut("Phiêu lưu") as Button).pressed.emit()
	await cho(0.5)

func _man() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.auto = false
	g._title()
	await cho(0.6)
	await _toi_man()
	var nv = g.nv
	dat(nv.man != null and nv.man.dang == "khoi", "chon che do xong thi hien man chon")
	await cho(0.8)
	await g._shot("chon_nam")
	await g._tap(KEY_D)
	dat(nv.man.dang == "can", "phim D: nguoi ke tiep")
	await g._tap(KEY_LEFT)
	await g._tap(KEY_LEFT)
	dat(nv.man.dang == "rang", "phim trai: vong ve cuoi")
	await g._tap(KEY_S)
	dat(nv.man.dang == "yen", "phim S: sang nu, giu cho dung")
	await cho(0.8)
	await g._shot("chon_nu")
	await g._tap(KEY_ESCAPE)
	await cho(0.5)
	dat(nv.man == null and g.room == "" and nut("Chơi mới") != null, "ESC: ve man dau")
	await _toi_man()
	await g._cham(nut("Quay lại").get_global_rect().get_center())
	await cho(0.5)
	dat(nv.man == null and nut("Chơi mới") != null, "nut Quay lai: ve man dau")
	await _toi_man()
	for nu in [false, true]:
		await g._cham(nut("Nữ" if nu else "Nam").get_global_rect().get_center())
		for i in 5:
			await g._cham(nv.man.o_the(i).get_center())
			dat(nv.man.dang == nv.ds(nu)[i], "cham the %d %s" % [i, "nu" if nu else "nam"])
			await cho(6.65 if i in [1, 4] else 0.4)
			await g._shot("man_" + nv.man.dang)
			for b in nv.man.get_children():
				dat(b.get_combined_minimum_size().x <= b.size.x + 0.5, "chu vua nut " + b.text)
	await g._cham(nv.man.o_the(3).get_center())
	await g._cham(nut("Chọn").get_global_rect().get_center())
	await cho(0.8)
	dat(nv.man == null and g.room == "nui" and nv.id() == "sen" and not g.busy, "cham Chon: vao van voi Sen")
	await g._shot("vao_van")
	# moi bang trong van
	g.auto = true
	g.st["stage"] = 23
	g.st["party"] = ["gau", "son", "tan"]
	g.st["call"] = ["vua", "so", "vong"]
	g.st["vo"] = g.VO.ORDER.duplicate()
	g.st["mon"] = "hoa"
	for r in g.maps:
		g.st["seen"].append(r)
	for mo in [g._open_bag, g._open_team, g._open_vo, g._open_map, g._open_book, g.nang.mo_viec, g._open_settings]:
		mo.call()
		await cho(0.1)
		dat(g.overlay != null and _con_khoi(g.overlay) == "", "bang %s khong con ten Khoi: %s" % [mo.get_method(), _con_khoi(g.overlay) if g.overlay != null else "khong mo"])
		g._close_overlay()
		await cho(0.05)
	g._save()
	# ve man dau: nguoi trong ban luu
	g.auto = false
	g._title()
	await cho(0.3)
	dat(nv.id() == "sen", "man dau ve nguoi trong ban luu")
	await g._shot("man_dau_sen")
	g.auto = true

func _anh() -> void:
	for i in g.nv.DS:
		_van(i)
		g.cam = g._cam_goal()
		await cho(0.2)
		for h in [[KEY_S, "truoc"], [KEY_D, "phai"], [KEY_W, "sau"], [KEY_A, "trai"]]:
			g._key(h[0], true)
			await cho(0.17)
			await g._shot("%s_%s" % [i, h[1]])
			g._key(h[0], false)
			await cho(0.05)
		g.arena.hero["dir"] = Vector2.RIGHT
		g.arena.begin([["dalan"]], {})
		g.arena.foes[0]["pos"] = g.arena.hero["pos"] + Vector2(60, 0)
		await g._tap(KEY_J, 0.03)
		await cho(0.08)
		await g._shot(i + "_danh")
		g.arena.hero["flash"] = 0.3
		await cho(0.02)
		await g._shot(i + "_dau")
		g.arena._end(false)
		await cho(0.1)
