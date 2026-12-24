extends RefCounted
# --part=luu: tat ngang luc di, luc danh bay quai, luc san boss, luc giua chuyen, file luu hong, van thu
var g

func dat(ok: bool, s: String) -> void:
	g._check(ok, s)

func _file(p := "") -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(g.save_path if p == "" else p))

func _mo() -> void:                 # nhu mo lai game: bo het thu trong may, chi con file
	g.arena.fighting = false
	g.arena.foes.clear()
	g.chot = {}
	g.chot_song = false
	g.arena.v9.hoi.clear()
	g.nang.dan = ""
	g.st = g._new_state()
	dat(g._load(), "  mo lai duoc")
	g.enter(g.st["room"], Vector2(g.st["x"], g.st["y"]))
	g._nho_lai()
	g.busy = false

func chay(game, _p: String) -> void:
	g = game
	g.bot = false
	for q in ["", ".tam", ".truoc", ".cu", ".hong"]:
		if FileAccess.file_exists(g.save_path + q): DirAccess.remove_absolute(g.save_path + q)
	g.st = g._new_state()
	g.st["stage"] = 8
	g.st["vo"] = ["hoa"]; g.st["mon"] = "hoa"
	g.st["che"] = "pl"
	# dang di
	g.auto = false
	g.busy = false
	g.enter("dong", Vector2(g.maps["dong"]["start"][0], g.maps["dong"]["start"][1]))
	g.packs = g.packs.slice(1)
	g.arena.v9.hoi = {"babi": g.clock + 40.0}
	g.nang.dan = "chinh"
	var n: int = g.packs.size()
	var p0: Vector2 = g.arena.hero["pos"] + Vector2(10, 0)
	g.arena.hero["pos"] = p0
	g.fade.modulate.a = 0.0
	g.luu_t = 0.0
	for i in 3: g._tu_luu(1.5)
	dat(FileAccess.file_exists(g.save_path) and _file()["x"] == p0.x, "dang di: vai giay tu ghi mot lan")
	_mo()
	dat(g.room == "dong" and g.arena.hero["pos"].distance_to(p0) < 1.0, "  dung dung cho cu")
	dat(g.packs.size() == n, "  bay quai da ha khong song lai (%d/%d)" % [g.packs.size(), n])
	dat(absf(g.arena.v9.con_hoi("babi") - 40.0) < 1.5, "  boss san van con hoi suc %d giay" % int(g.arena.v9.con_hoi("babi")))
	dat(g.nang.dan == "chinh", "  van nho dang dan duong")
	# dang danh bay quai
	g.yen_den = 0.0
	var b: Dictionary = g.packs[0]
	var cho := Vector2(b["pos"][0], b["pos"][1]) + Vector2(50, 0)
	g.arena.hero["pos"] = cho
	g._packs()
	for i in 5: await g.get_tree().process_frame
	dat(g.arena.fighting and g.chot_song, "dang danh bay quai")
	var x0 := int(g.st["exp"])
	g.st["exp"] = x0 + 77
	g.kho.them_xu(33, false)
	g.arena.hero["pos"] = cho + Vector2(30, 20)
	g._save()
	dat(int(_file()["exp"]) == x0 + 77 and int(_file()["xu"]) == int(g.st["xu"]), "  kinh nghiem va xu vua nhat duoc ghi ngay")
	g.roi = "thoat"
	g.arena._end(false)
	for i in 5: await g.get_tree().process_frame
	g.roi = ""
	var f := _file()
	dat(f.has("dang"), "  co ghi bay quai con lai")
	# mo lai ngay canh bay: duoc nghi vai giay
	g.yen_den = g.clock + 3.0
	g.busy = false
	g.arena.hero["pos"] = cho
	g._packs()
	dat(not g.arena.fighting, "  mo lai canh bay quai thi duoc vai giay chuan bi")
	# giua chuyen: ve dau doan, nhung do trong tran van con
	g._chot()
	g.st["stage"] = 9
	g.arena.fighting = true
	g.st["exp"] = int(g.st["exp"]) + 50
	g._save()
	g.arena.fighting = false
	dat(int(_file()["stage"]) == 8 and int(_file()["exp"]) == int(g.st["exp"]), "giua chuyen: chuyen lui ve dau doan, kinh nghiem van giu")
	g.st["stage"] = 8
	g._tha()
	# ban chinh hong: luu tiep khong duoc de ban hong len ban .truoc con tot
	var luu0: String = g.save_path
	g._save()
	DirAccess.copy_absolute(luu0, luu0 + ".truoc")
	var hu := FileAccess.open(luu0, FileAccess.WRITE)
	hu.store_string("{hong")
	hu.close()
	g.truoc_luc = -1.0
	g.luu_cuoi = ""
	g._save()
	dat(not g._doc_luu(luu0 + ".truoc").is_empty() and not g._doc_luu(luu0).is_empty(), "ban chinh hong: ban .truoc con nguyen, luu lai duoc")
	g.save_path = "user://khong_co_thu_muc/x.json"
	g.bao_hong = -999.0
	g.luu_cuoi = ""
	g._save()
	dat(g.bao_hong > -999.0 and not g._doc_duoc(), "khong ghi duoc file: co bao cho nguoi choi")
	g.save_path = luu0
	g.luu_cuoi = ""
	g._save()
	# file hong
	g.truoc_luc = -1.0
	g.st["xu"] = 4321
	g._save()
	g.st["xu"] = 4322
	await g.get_tree().process_frame
	OS.delay_msec(1100)
	g.truoc_luc = -1.0
	g._save()
	var h := FileAccess.open(g.save_path, FileAccess.WRITE)
	h.store_string("{\"stage\": 8, \"xu")
	h.close()
	_mo()
	dat(int(g.st["xu"]) == 4321, "file luu bi cut nua chung: lay ban cat gan nhat (%d xu)" % int(g.st["xu"]))
	# van thu
	var chinh: String = g.save_path
	g._save()
	g.save_path = g.LUU_THU
	g.luu_cuoi = ""
	g.st["xu"] = 999
	g._save()
	g.save_path = chinh
	var van := [""]
	var hoi := func() -> void: van[0] = await g._chon_van(chinh)
	hoi.call()
	await g.get_tree().process_frame
	dat(g.choice_box.get_child_count() >= 3, "co ca van chinh lan van thu: hoi choi tiep van nao")
	g.chosen.emit(0)
	await g.get_tree().process_frame
	dat(van[0] in [chinh, g.LUU_THU], "  chon duoc: " + van[0].get_file())
	g.save_path = g.LUU_THU
	_mo()
	dat(int(g.st["xu"]) == 999, "  van thu mo lai van nguyen")
	g.save_path = chinh
	_mo()
	dat(int(g.st["xu"]) != 999, "  van chinh khong bi van thu dung toi")
	DirAccess.remove_absolute(g.LUU_THU)
	g.auto = true
