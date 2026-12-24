extends RefCounted
# Kiem loi vat va tien ich. choi = luat; choi_anh = chup moi bang de soi bang mat.
var g
var a

func dat(ok: bool, s: String) -> void:
	g._check(ok, s)

func cho(s: float) -> void:
	var t: float = g.clock
	while g.clock - t < s:
		await g.get_tree().process_frame

func vao(r: String, p := Vector2.INF) -> void:
	if a.fighting:
		a._end(false)
		await cho(0.2)
	g.room = ""
	g.enter(r, p if p != Vector2.INF else Vector2(g.maps[r]["start"][0], g.maps[r]["start"][1]))
	g.busy = false
	g.lock = Rect2()
	g.tu.tat()
	g.packs.clear()

func day() -> void:                # mot van choi gan cuoi, du thu
	g.st = g._new_state()
	g.st["vo"] = g.VO.ORDER.duplicate()
	g.st["mon"] = "hoa"
	g.st["stage"] = 44
	g.st["party"] = ["coc", "gau", "cop"]
	g.st["call"] = a.FRIENDS.keys().filter(func(k: String) -> bool: return not k in ["coc", "gau", "cop"])
	g.st["seen"] = g.maps.keys()
	g.st["cau"] = 60
	for id in g.DO.all:
		g.st["items"][id] = 2
	for d in g.nang.DA:
		g.st["da"][d + "1"] = 5
	for v in g.nang.VL:
		g.st["vl"][v] = 12
	for m in g.VO.ORDER:
		g.st["trang"][m] = 50

func chay(game, part: String) -> void:
	g = game
	a = g.arena
	g.bot = false
	day()
	if part == "choi_anh":
		await _anh()
	elif part == "choi3":
		await _giao()
	elif part == "choi2":
		await _tu_dong()
	else:
		await _luat()

func bam(chu: String) -> void:
	var b: Button = g._nut(chu)
	dat(b != null and not b.disabled, "  co nut " + chu)
	await g._bam(b)

func chon() -> Array:
	return g.choice_box.get_children().filter(func(b: Node) -> bool: return not b.is_queued_for_deletion())

func _luat() -> void:
	g.auto = false                 # doi bam that nhu nguoi choi
	g.tien.da.clear()
	await vao("trangvuong")
	# Tab dong duoc bang du dang co nut sang
	for m in [g._open_bag, g._open_book, g._open_map]:
		m.call()
		await cho(0.1)
		var bs: Array = g.overlay.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.focus_mode != Control.FOCUS_NONE and not b.disabled)
		if not bs.is_empty():
			bs[0].grab_focus()
		await g._tap(KEY_TAB)
		await cho(0.05)
		dat(g.overlay == null, "Tab dong bang khi co nut dang sang")
		g._close_overlay()
	# dang chon cau tra loi, mo cai dat roi dong: phim van chon duoc
	g.st["che"] = "truyen"
	g.busy = true
	var kq := [-1]
	var hoi := func() -> void:
		await g.say("BÀ LẢ", "Mai đi, hay hôm nay đi?")
		kq[0] = await g.choose(["Mai.", "Hôm nay."])
	hoi.call()
	await cho(0.4)
	await g._shot("thoai")
	dat(g.tien.nut_bo.visible and not chon().size() > 0, "dang nghe thoai co nut Bo qua")
	await g._tap(KEY_E)
	await cho(0.5)
	dat(g.dlg.visible and g.dlg_text.text.begins_with("Mai đi") and chon().size() == 2, "luc chon van thay cau hoi")
	await g._shot("chon")
	dat(chon()[-1].get_global_rect().end.y <= g.dlg.position.y, "  nut chon khong de len cau hoi")
	await g._tap(KEY_ESCAPE)
	await cho(0.2)
	dat(g.overlay != null, "  mo cai dat giua luc chon")
	await g._shot("cai_dat")
	await g._tap(KEY_ESCAPE)
	await cho(0.2)
	dat(g.get_viewport().gui_get_focus_owner() == chon()[0], "dong cai dat: o chon sang lai")
	await cho(0.3)
	await g._tap(KEY_DOWN)
	await g._tap(KEY_ENTER)
	await cho(0.2)
	dat(kq[0] == 1 and not g.dlg.visible, "chon duoc bang phim (%d)" % kq[0])
	# cau ba dong va cau chon dai nhat: van nam gon trong man
	var dai := func() -> void:
		await g.say("BÀ LẢ", "Ba ngọn đèn trên ba cây dầu. Phe đào ao tới tắt đèn: đuổi họ ra. Đèn nào tắt thì tới gốc cây đứng một nhịp cho sáng lại. Càng nhiều đèn sáng, họ càng tin là sao Mai.")
		await g.choose([g.HOI["congcong"]["dung"]] + g.HOI["congcong"]["sai"])
		await g.say("BÀ LẢ", "Ngắn.")
	dai.call()
	await cho(0.4)
	dat(g.dlg.get_global_rect().end.y <= 268.0 and g.dlg_text.get_visible_line_count() == 3, "thoai ba dong khong tut khoi man")
	await g._shot("ba_dong")
	await g._tap(KEY_E)
	await cho(0.5)
	dat(chon().all(func(b: Control) -> bool: return Rect2(0, 0, 480, g.dlg.position.y).encloses(b.get_global_rect())), "cau chon dai nam gon trong man")
	await g._shot("chon_dai")
	await g._tap(KEY_ENTER)
	await cho(0.4)
	dat(g.dlg.size.y < 75.0, "  cau ngan thi khung thu lai (%d)" % g.dlg.size.y)
	await g._tap(KEY_E)
	await cho(0.3)
	# dien thoai: khong cau nao con nhac phim; may tinh: khong nhac nut NE
	for may in [true, false]:
		g.touch_only = may
		g.tien._nho.clear()
		var sai: Array = []
		var tim := RegEx.create_from_string("([Bb]ấm (E|V|K|J|R|T|G|H|U|N|M|Tab|1)(?=[ .,;:)]|$)|\\((Tab|[A-Z])\\)|1, 2, 3|\\bE:)" if may else "[Bb]ấm NÉ")
		var trich := RegEx.create_from_string("\"([^\"]*)\"")
		for f in ["main.gd", "arena.gd", "nang.gd", "phieuluu.gd", "tu.gd", "hud.gd", "viec6.gd", "viec7.gd", "viec8.gd", "viec9.gd", "truyen9.gd", "troi.gd", "lop.gd"]:
			var n := 0
			for l in FileAccess.get_file_as_string("res://" + f).split("\n"):
				n += 1
				if l.contains("_check(") or l.contains("WASD") or l.contains("(phím") or not (l.contains(" ") and l.length() > 12):
					continue
				for m in trich.search_all(l):
					if tim.search(g.tien.theo_may(m.get_string(1))) != null:
						sai.append("%s:%d %s" % [f, n, m.get_string(1)])
		dat(sai.is_empty(), "cau chu hop may %s: %s" % ["cam ung" if may else "tinh", sai])
	g.touch_only = false
	g.tien._nho.clear()
	# bo qua ca doan, dung lai o cau chon; cau hoc vo van hien
	var toi := [0]
	kq[0] = -1
	var doan := func() -> void:
		for i in 6:
			await g.say("BÀ LẢ", "Câu thử số %d." % i)
			toi[0] = i + 1
		kq[0] = await g.choose(["Ừ.", "Thôi."])
		await g.say("BÀ LẢ", "Câu sau khi chọn.")
		toi[0] = 7
	doan.call()
	await cho(0.4)
	await g._bam(g.tien.nut_bo)
	await cho(0.3)
	dat(toi[0] == 6 and chon().size() == 2 and g.dlg_text.text == "Câu thử số 5.", "Bo qua: nhay toi cau chon (%d)" % toi[0])
	await cho(0.3)
	await g._tap(KEY_ENTER)
	await cho(0.5)
	dat(toi[0] == 6 and g.dlg.visible, "  sau cau chon thi lai doi bam")
	await g._tap(KEY_X)
	await cho(0.2)
	dat(toi[0] == 7, "  phim X cung bo qua")
	g.tien.bo = true
	dat(not g.tien.luot("Học được môn Vật") and g.tien.luot("Ừ."), "  cau hoc vo khong bi bo qua")
	g.tien.bo = false
	# thoai da doc tu tua, cau moi van doi
	g.tien.cd["tua"] = 1
	toi[0] = 0
	var hai := func() -> void:
		await g.say("BÀ LẢ", "Câu chưa ai nghe.")
		toi[0] = 1
		await g.say("BÀ LẢ", "Câu chưa ai nghe.")
		toi[0] = 2
	hai.call()
	await cho(1.5)
	dat(toi[0] == 0, "tua: cau moi van doi bam")
	await g._tap(KEY_E)
	await cho(1.0)
	dat(toi[0] == 2, "  cau da doc tu qua (%d)" % toi[0])
	g.tien.cd["tua"] = 0
	g.busy = false
	# luu: file hong thi lay ban lan truoc
	g.save_path = "user://test_choi.json"
	g.st["cau"] = 77
	g._save()
	dat(g._load() and int(g.st["cau"]) == 77, "luu roi doc lai")
	var f := FileAccess.open(g.save_path, FileAccess.WRITE)
	f.store_string("{\"stage\": 4, \"par")
	f.close()
	dat(g._load() and int(g.st["cau"]) == 77, "file luu hong: lay ban lan choi truoc")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path + ".cu"))
	dat(not g._load(), "  khong con ban nao thi bao khong doc duoc")
	day()
	await vao("trangvuong")
	# cai dat: doi, doc lai, gia tri la thi giu mac dinh
	g._open_settings()
	await cho(0.1)
	await bam("Tiện ích")
	await cho(0.1)
	await g._shot("tien_ich")
	dat(g.overlay.get_combined_minimum_size().y + g.overlay.position.y <= 268.0, "bang tien ich vua man")
	await bam("45%")
	dat(g.tien.cd["nguong"] == 60, "doi nguong an")
	g._close_overlay()
	g.tien.doc({"tien": {"an": 2.0, "toc": 1.5, "nguong": 999, "noi": "x"}})
	dat(g.tien.cd["an"] == 2 and g.tien.cd["toc"] == 1.5 and g.tien.cd["nguong"] == 60, "doc cai dat, bo gia tri la")
	g.tien.cd.merge({"an": 1, "nguong": 45, "noi": 1, "toc": 1.0, "bao": 1, "tua": 0}, true)
	# do manh hon: the bao, bam deo ngay, da chuyen theo
	g.st["che"] = "pl"
	g.st["items"] = {"riu1": 1, "ao1": 1, "com1": 1}
	g.st["wear"] = g.DO.DAU.duplicate()
	g.st["kham"] = {"riu1": ["hoa1"]}
	g._sum()
	g.give("riu4")
	await cho(0.6)
	dat(g.tien.the.size() == 1 and g.tien.co_the(), "nhat do manh hon: hien the")
	await g._shot("do_hon")
	var hon: int = g.tien.the[0]["hon"]
	var s0: int = g.pl.suc()
	await g._cham(g.tien.THE.get_center() + Vector2(0, 14))
	dat(g.st["wear"]["vu"] == "riu4" and g.st["kham"].get("riu4", []) == ["hoa1"] and not g.st["kham"].has("riu1"), "Deo ngay: deo va chuyen da sang")
	dat(g.pl.suc() - s0 == hon and hon > 0, "  so tang bao dung: %d, that %d" % [hon, g.pl.suc() - s0])
	dat(g.tien.the.is_empty(), "  the tat")
	g.give("riu1")
	dat(g.tien.the.is_empty(), "do yeu hon thi khong bao")
	g.give("ao3" if g.DO.all.has("ao3") else "ao4")
	await cho(0.2)
	await g._cham(Vector2(g.tien.THE.end.x - 12, g.tien.THE.position.y + 12))
	dat(g.tien.the.is_empty() and g.st["wear"]["ao"] == "ao1", "bam dau X: bo qua, khong deo")
	# cham do
	g.st["da"] = {}
	g.st["vl"] = {}
	g.st["trang"] = {}
	g.st["items"] = {"riu1": 1, "ao1": 1, "com1": 1}
	g.st["wear"] = g.DO.DAU.duplicate()
	g.st["kham"] = {}
	g._sum()
	await cho(0.7)
	dat(not g.tien.cham("vo") and not g.tien.cham("gui"), "khong co viec: khong cham do")
	g.st["trang"] = {"hoa": 50}
	g.st["da"] = {"hoa1": 1}
	await cho(0.7)
	dat(g.tien.cham("vo") and g.tien.cham("gui"), "du bi kip, co da: cham do o nut vo va nut gui")
	await g._shot("cham_do")
	# tu an: theo cai dat
	g.busy = true
	for x in [[1, false, false], [2, false, true], [0, true, false], [1, true, true]]:
		g.tien.cd["an"] = x[0]
		g.tien.an_t = 0.0
		a.begin([["bdao"]])
		g.tu.danh = x[1]
		a.foes[0]["hp"] = 9999.0
		a.foes[0]["stun"] = 9.0
		a.allies.clear()
		a.rice = 3
		a.hero["hp"] = a.hero["max"] * 0.4
		await cho(0.3)
		dat((a.rice < 3) == x[2], "tu an che do %d, tu san %s: %s" % [x[0], x[1], "an" if x[2] else "khong an"])
		a._end(false)
	g.tu.tat()
	g.tien.cd["an"] = 1
	g.busy = false
	g.auto = true

func _tu_dong() -> void:
	g.st["stage"] = 23
	g.st["che"] = "pl"
	# toc do: chi khi tu san, khong khi mo bang hay danh boss
	await vao("nui", Vector2(300, 250))
	g.tien.cd["toc"] = 2.0
	dat(g.tien.nhip() == 1.0, "khong tu san: toc do thuong")
	g.tu.danh = true
	dat(g.tien.nhip() == 2.0, "tu san: nhanh gap doi")
	await cho(0.3)
	await g._shot("toc_do")
	await g._cham(g.tien.nut()[0]["pos"])
	dat(g.tien.cd["toc"] == 1.0, "bam nut doi toc do")
	g.tien.cd["toc"] = 2.0
	g._open_map()
	dat(g.tien.nhip() == 1.0, "mo bang: ve toc do thuong")
	await cho(0.1)
	# ban do: chon vung roi tu chay toi
	var n: Array = g.overlay.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text.ends_with(g.maps["lang"]["name"]))
	await g._bam(n[0])
	await cho(0.1)
	await g._shot("chon_vung")
	dat(g.overlay != null and g._nut("Đi nhanh") != null, "bam vung: hien hai cach di")
	for r in g.NODES:                 # khung chon luon nam gon trong ban do, khong de len chinh no
		if r != g.room:
			g.tien.bang_vung(n[0].get_parent(), r)
			var p: Control = n[0].get_parent().get_node("vung")
			var k := Rect2(p.position, p.get_combined_minimum_size())
			if not Rect2(0, 0, 440, 186).encloses(k):
				dat(false, "khung chon tran: %s %s" % [r, k])
			await g.get_tree().process_frame
	g.tien.bang_vung(n[0].get_parent(), "lang")
	await cho(0.1)
	await bam("Tự chạy tới")
	dat(g.tu.chay and g.nang.dan == "vung:lang" and g.overlay == null, "bat dau tu chay")
	g.tu.danh = false
	await cho(0.3)
	await g._shot("chay_vung")
	var t0: float = g.clock
	while g.clock - t0 < 120.0 and g.room != "lang":
		await g.get_tree().process_frame
		if not g.busy:
			g.packs.clear()
	await cho(0.6)
	dat(g.room == "lang" and not g.tu.chay and g.nang.dan == "", "toi Lang Giong thi dung (%d giay)" % (g.clock - t0))
	# chay toi noi la noi chuyen; che do 2 thi noi xong chay tiep
	for x in [[0, false], [1, false], [2, true]]:
		g.st = g._new_state()
		g.st["che"] = "pl"
		g.st["stage"] = 3
		g.tien.cd["noi"] = x[0]
		await vao("nui", Vector2(420, 260))
		g.nang.dan = ""
		g.tu.bam_chay()
		t0 = g.clock
		while g.clock - t0 < 20.0 and int(g.st["stage"]) == 3 and (g.tu.chay or g.busy):
			await g.get_tree().process_frame
		await cho(0.5)
		dat((int(g.st["stage"]) > 3) == (x[0] > 0) and g.tu.chay == x[1], "toi noi, che do %d: buoc %d, chay tiep %s" % [x[0], g.st["stage"], g.tu.chay])
		g.tu.tat()
	g.tien.cd["noi"] = 0
	# tong ket buoi san
	day()
	g.st["stage"] = 23
	g.st["che"] = "pl"
	for o in g.DO.O:
		for id in g.DO.all:
			if g.DO.all[id]["o"] == o and g.DO.all[id]["cap"] == 4:
				g.st["wear"][o] = id
	await vao("rung")
	g.packs = g.maps["rung"]["packs"].duplicate(true)
	g.tien._thu = true
	g.tu.bam_danh()
	t0 = g.clock
	while g.clock - t0 < 150.0 and (int(g.tien.phien.get("tran", 0)) < 4 or a.fighting):
		await g.get_tree().process_frame
		a.hero["hp"] = a.hero["max"]
	var ph: Dictionary = g.tien.phien.duplicate(true)
	await cho(0.3)
	g.tu.bam_danh()
	await cho(0.4)
	await g._shot("tong_ket")
	dat(g.overlay != null and g._nut("Săn tiếp") != null and int(ph.get("tran", 0)) >= 4 and int(ph["quai"]) >= 4 and ph["do"].size() >= 4, "tong ket: %s" % [ph])
	await bam("Săn tiếp")
	dat(g.overlay == null and g.tu.san, "san tiep")
	g.tu.tat()
	await cho(0.3)
	dat(g.tien.phien.is_empty() and g.overlay == null, "san chua duoc tran nao: khong hien bang")

# cho giao nhau: do roi, tui, nhac, thoai, luu, nguoi choi khac
func _giao() -> void:
	# do Than vua vao tui ma mo bang: cot sang khong ve de len bang, dong bang thi sang tiep
	day()
	await vao("rung")
	g.lop.man.clear()
	g.give("riutrau" if g.DO.all.has("riutrau") and g.DO.all["riutrau"]["cap"] >= 3 else g.DO.goc.keys().filter(func(k: String) -> bool: return g.DO.all[k]["cap"] == 4)[0])
	dat(g.lop.hien_man().any(func(e: Dictionary) -> bool: return e["fn"] == "do_quy"), "nhat do Than: co cot sang")
	g._open_bag()
	await cho(0.1)
	dat(g.overlay != null and not g.lop.hien_man().any(func(e: Dictionary) -> bool: return e["fn"] == "do_quy"), "mo tui: cot sang khong de len bang")
	g._close_overlay()
	await cho(0.2)
	# tui doi do thi da kham theo sang
	day()
	var ao: Array = g.DO.goc.keys().filter(func(k: String) -> bool: return g.DO.all[k]["o"] == "ao")
	ao.sort_custom(func(x: String, y: String) -> bool: return g.DO.all[x]["cap"] < g.DO.all[y]["cap"])
	g.st["wear"]["ao"] = ao[0]
	g._sum()
	var da: String = g.nang.DA.keys()[0] + "1"
	g.st["kham"] = {ao[0]: [da]}
	g._open_bag()
	g._fill_bag(ao[-1], 0)
	await bam("Đeo")
	dat(g.st["wear"]["ao"] == ao[-1] and g.st["kham"].get(ao[-1], []) == [da] and not g.st["kham"].has(ao[0]), "deo trong tui: da di theo %s" % [g.st["kham"]])
	g._close_overlay()
	await cho(0.2)
	# do dang bay ma sang vung khac: vao tui du, dung mot lan
	day()
	g.st["items"] = {}
	for o in g.DO.O:
		g.st["wear"][o] = ""
	g._sum()
	await vao("rung")
	var than: String = ao[-1]
	g.tien.the.clear()
	g.rot.tha(a.hero["pos"] + Vector2(60, 0), [{"loai": "do", "id": than, "n": 1}, {"loai": "vl", "id": "go", "n": 3}])
	var go: int = g.nang.n("vl", "go")
	dat(g.tien.the.is_empty(), "do con duoi dat thi chua bao deo")
	await cho(0.15)
	dat(not g.rot.ds.is_empty(), "do dang bay")
	g.enter("nui", Vector2(g.maps["nui"]["start"][0], g.maps["nui"]["start"][1]))
	await cho(0.3)
	dat(g.rot.ds.is_empty() and int(g.st["items"].get(than, 0)) == 1 and g.nang.n("vl", "go") == go, "sang vung khac: do vao tui dung mot lan")
	dat(g.tien.the.size() == 1 and g.tien.the[0]["id"] == than, "vao tui roi moi bao deo")
	# deo mon do trong tui thi the bao tu mat
	g.tien.deo(than)
	await cho(0.3)
	dat(g.tien.the.is_empty(), "da deo: the bao mat")
	# luu, mo lai khi do dang bay: khong mat, khong nhan doi
	g.rot.tha(a.hero["pos"] + Vector2(60, 0), [{"loai": "do", "id": than, "n": 1}])
	g.st["nv"] = "thuc"
	g._save()
	dat(g._load() and int(g.st["items"][than]) == 2 and g.st["nv"] == "thuc" and g.st["wear"]["ao"] == than, "mo lai: du do, dung nguoi, dung ao dang mac")
	g.rot.ds.clear()
	# dang tu san, tu chay ma mo tui: dung lai, dong tui thi chay tiep
	g.st = g._new_state()
	g.st["nv"] = "thuc"
	g.st["che"] = "pl"
	g.st["stage"] = 3
	g.nang.dan = ""
	await vao("nui", Vector2(420, 260))
	g.tu.bam_chay()
	await cho(0.4)
	var p0: Vector2 = a.hero["pos"]
	dat(g.tu.chay, "dang tu chay")
	g._open_bag()
	await cho(0.3)
	var p1: Vector2 = a.hero["pos"]
	await cho(0.4)
	dat(g.overlay != null and a.hero["pos"] == p1 and p1.distance_to(p0) < 30.0, "mo tui: dung yen")
	g._close_overlay()
	await cho(0.25)
	dat(g.tu.chay and a.hero["pos"] != p1, "dong tui: chay tiep (%s %s -> %s)" % [g.tu.chay, p1, a.hero["pos"]])
	g.tu.tat()
	# so "manh hon" tren the bao phai dung bang suc that sau khi deo, voi moi nguoi va khi co sao chien tich
	for ai in g.nv.DS:
		day()
		g.st["nv"] = ai
		for b in g.arena.v9.SO.BOSS:
			g.st["san_than"] = g.st.get("san_than", {})
			g.st["san_than"][b] = 99
		g.st["kham"] = {g.st["wear"]["vu"]: [da]}
		g._sum()
		var lech: Array = []
		for id in g.DO.all:
			var truoc: int = g.tien.suc_neu(id)
			g.tien.deo(id)
			if g.pl.suc() != truoc:
				lech.append([id, truoc, g.pl.suc()])
		dat(lech.is_empty() and g.arena.v9.tong_sao() > 0, "%s: suc du tinh khop suc that %s" % [ai, lech.slice(0, 3)])
	# dong bang roi bam tiep trong cung khung hinh (cong san than, chon vung cao hon minh): khong duoc loi
	day()
	g._sum()
	await vao("rung")
	g.arena.v9.mo_bang()
	await cho(0.1)
	var cu: Control = g.overlay
	var the: Array = cu.find_children("*", "Button", true, false)
	g._close_overlay()
	dat(the.size() > 6 and the.all(func(b: Button) -> bool: return b.disabled), "bang vua dong: moi nut da tat")
	await cho(0.2)
	# dang chon cau ma mat o sang: tu sang lai
	g.auto = false
	g.choose(["Mot", "Hai"])
	await cho(0.1)
	g.get_viewport().gui_release_focus()
	await cho(0.1)
	dat(g.get_viewport().gui_get_focus_owner() in chon(), "cau chon mat o sang thi sang lai")
	g.chosen.emit(0)
	await cho(0.1)
	g.auto = true
	# trong vung san than: bang chon vung khong bay chuyen tu chay (khong co duong bo), di nhanh van duoc; nut toc do khong de len nut Tro ve
	day()
	g._sum()
	g.arena.v9.vao(0)
	await cho(0.6)
	dat(g.arena.v9.o(), "vao vung san: " + g.room)
	g.tu.danh = true
	var nb: Array = g.hud.buttons()
	for i in nb.size():
		for k in i:
			if Vector2(nb[i]["pos"]).distance_to(nb[k]["pos"]) < nb[i]["r"] + nb[k]["r"] - 3.0:
				dat(false, "nut %s de len nut %s" % [nb[i]["id"], nb[k]["id"]])
	g.tu.danh = false
	g._open_map()
	await cho(0.1)
	var pic: Control = g.overlay.find_children("*", "TextureRect", true, false)[-1]
	g.tien.bang_vung(pic, "rung")
	dat(g._nut("Tự chạy tới") == null and g._nut("Đi nhanh") != null, "vung san: chi co di nhanh")
	await bam("Đi nhanh")
	await cho(0.8)
	dat(g.room == "rung" and g.overlay == null, "di nhanh ra khoi vung san: " + g.room)
	# nguoi choi khac: khong bang nao con ghi Khoi
	day()
	g.st["nv"] = "thuc"
	g.st["che"] = "pl"
	var mo := {"tien ich": func() -> void: g.tien.bang(false), "tui": g._open_bag, "nhiem vu": func() -> void: g.press("viec", false), "vo": func() -> void: g.press("vo", false), "doi": func() -> void: g.press("doi", false), "ban do": func() -> void: g.press("bando", false), "so": g._open_book, "cai dat": func() -> void: g._open_settings(false)}
	for k in mo:
		if g.overlay != null:
			g._close_overlay()
			await cho(0.2)
		g.busy = false
		mo[k].call()
		await cho(0.15)
		var sai: Array = [] if g.overlay == null else (g.overlay.find_children("*", "Label", true, false) + g.overlay.find_children("*", "Button", true, false)).map(func(x: Control) -> String: return x.text).filter(func(s: String) -> bool: return s.containsn("khôi"))
		dat(sai.is_empty(), "bang %s, nguoi khac: %s" % [k, sai])
		if g.overlay == null:
			print("  (khong mo duoc ", k, ")")
	if g.overlay != null:
		g._close_overlay()
	g.st["nv"] = "khoi"

func _anh() -> void:
	g.troi.on = true
	for che in ["pl", "truyen"]:
		g.st["che"] = che
		await vao("trangvuong")
		await cho(2.6)
		await g._shot("hud_" + che)
		for x in [["ban_do", g._open_map], ["cai_dat", g._open_settings], ["doi", g._open_team], ["vo", g._open_vo], ["viec", g.nang.mo_viec], ["so", g._open_book], ["gui", g._open_bag]]:
			x[1].call()
			await cho(0.2)
			await g._shot(x[0] + "_" + che)
			g._close_overlay()
	g.st["che"] = "truyen"
	# chu dai nhat o dong muc tieu
	var dai := ["", 0.0]
	for s in 48:
		g.st["stage"] = s
		for r in g.maps:
			g.room = r
			for c in ["pl", "truyen"]:
				g.st["che"] = c
				g._update_goal()
				var w: float = g.font.get_string_size(g.goal, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
				if w > 380.0:
					print("  muc tieu dai ", int(w), " ", s, " ", g.goal)
				if w > dai[1]:
					dai = [g.goal, w]
	print("  dai nhat ", dai)
	_soi_chu()
	g.st["stage"] = 44
	await vao("trangvuong")
	g.busy = true
	g.fight([["quyhang", "quyhang", "quyhang"], ["quyhang"]])
	await cho(0.7)
	await g._shot("tran")
	g._open_team()
	await cho(0.2)
	await g._shot("doi_tran")
	g._close_overlay()
	a._end(false)
	await cho(0.3)
	g.busy = false

# moi cau chon, moi cau thoai trong ma nguon: khong duoc rong qua khung
func _soi_chu() -> void:
	var r := RegEx.create_from_string("choose\\(\\[(.*?)\\]\\)")
	var c := RegEx.create_from_string("\"([^\"]*)\"")
	var n := 0
	for f in ["main.gd", "nang.gd", "phieuluu.gd"]:
		for l in FileAccess.get_file_as_string("res://" + f).split("\n"):
			for m in r.search_all(l):
				for x in c.search_all(m.get_string(1)):
					n += 1
					var w: float = g.font.get_string_size(x.get_string(1), HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
					if w > 352.0:
						print("  cau chon rong ", int(w), ": ", x.get_string(1))
			if l.contains(" say(") or l.contains(" noi("):
				var cc := c.search_all(l)
				if cc.size() >= 2:
					var t: String = cc[1].get_string(1)
					if g.font.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, 428, 11).y > 34.0:
						print("  thoai 3 dong: ", t)
	for k in a.FRIENDS:
		var d: Dictionary = a.FRIENDS[k]
		var t := "   %s: %s" % [d["call"], d["info"]]
		if g.font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x > 300.0:
			print("  ban dai: ", t)
	for k in g.HOI:
		for t in [g.HOI[k]["dung"]] + g.HOI[k]["sai"]:
			if g.font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x > 352.0:
				print("  tra loi rong: ", t)
	print("  da soi ", n, " cau chon")
