extends RefCounted
# Kiem giao dien, nhac, man dau, canh vat. gd = tat ca; gdxem = chi chup hinh; gdnhanh = do toc do
var g
var a

func dat(ok: bool, s: String) -> void:
	g._check(ok, s)

func cho(s: float) -> void:
	await g.get_tree().create_timer(s).timeout

func nut(ten: String) -> Button:
	for b in g.ui.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and not b.is_queued_for_deletion() and not b.disabled and b.text.begins_with(ten):
			return b
	return null

func chay(game, part: String) -> void:
	g = game
	a = g.arena
	g.bot = false
	match part:
		"gdxem": await _xem()
		"gdnhac": await _nhac()
		"gdnhanh": await _nhanh()
		"gddau": await _dau()
		"gdbang": await _bang()
		_:
			await _dau()
			await _thoai()
			await _nhac()
			await _nhanh()

func vao(r: String, giai := 8) -> void:
	a._end(false)
	g.room = ""
	g.st = g._new_state()
	g.st["stage"] = giai
	g.st["party"] = ["coc", "cua", "cop"]
	g.st["call"] = ["ong", "gau"]
	g.st["vo"] = ["hoa"]
	g.st["mon"] = "hoa"
	g.enter(r, Vector2(g.maps[r]["start"][0], g.maps[r]["start"][1]))
	g.cam = g._cam_goal()
	g.busy = false

func _dau() -> void:
	g.auto = false
	g.save_path = "user://test_gd.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.dau.bat_mo()
	g._title()
	await cho(1.8)
	await g._shot("mo_dau")
	dat(g.dau.mo_t > 0.0, "doan mo dau dang chieu")
	await g._tap(KEY_SPACE)
	await cho(1.2)
	dat(g.dau.mo_t < 0.0, "bam phim la qua doan mo dau")
	dat(g.room == "" and nut("Chơi mới") != null, "bam bo qua khong lo bam vao nut ben duoi")
	await cho(1.0)
	await g._shot("man_dau")
	_du_nut()
	var k := Rect2(0, 0, 480, 270)
	var truoc := Rect2()
	for b in g.choice_box.get_children():
		if b.is_queued_for_deletion():
			continue
		var r: Rect2 = b.get_global_rect()
		dat(k.encloses(r) and r.size.y >= 20.0 and not (truoc.has_area() and truoc.grow(-1).intersects(r)), "nut '%s' nam gon trong man" % b.text)
		truoc = r
	nut("Cách chơi").pressed.emit()
	await cho(0.4)
	await g._shot("cach_choi")
	dat(g.overlay != null and g.overlay.get_global_rect().end.y <= 270.0, "bang cach choi vua man")
	g._close_overlay()
	await cho(0.6)
	nut("Cài đặt").pressed.emit()
	await cho(0.4)
	await g._shot("cai_dat_dau")
	dat(g.overlay.find_children("*", "HSlider", true, false).size() == 2, "co hai thanh am luong")
	var sl: HSlider = g.overlay.find_children("*", "HSlider", true, false)[0]
	sl.value = 0.3
	dat(is_equal_approx(g.nhac.to_nhac, 0.3), "keo thanh thi doi am luong nhac")
	g._ghi_cai_dat()
	g.nhac.to_nhac = 0.9
	g._doc_cai_dat()
	dat(is_equal_approx(g.nhac.to_nhac, 0.3), "am luong duoc luu lai")
	g.nhac.to_nhac = 0.7
	g._ghi_cai_dat()
	g._close_overlay()
	await cho(0.6)
	dat(nut("Chơi mới") != null, "dong cai dat thi ve lai man dau")
	nut("Phòng tập").pressed.emit()
	await cho(0.6)
	await g._shot("phong_tap")
	nut("Quay lại").pressed.emit()
	await cho(0.4)
	for c in g.choice_box.get_children():
		c.queue_free()
	g.auto = true

func _thoai() -> void:
	vao("lang", 8)
	g.busy = true
	g.auto = false
	var xong := [false]
	var noi := func() -> void:
		await g.say("KHÔI", "Tôi đi từ núi Mù xuống đây. Trời đứt một mảnh, rơi trúng mái nhà bà tôi, nên tôi phải đi tìm cho ra lẽ.")
		await g.say("", "Đoạn đầu nó dùng tóc, kim và lụa. Đoạn hai nó tách làm ba: con thật KHÔNG CÓ BÓNG. Đoạn ba nó đeo mặt bà: đừng đánh mặt bà, đánh TẤM DA đang bay. Đúng lúc nó đội lốt mà gọi Vương Sinh thì mặt vẽ trôi hết, đánh đau hơn.")
		await g.say("MẸ GIÓNG", "Con đi đâu mà vội thế?")
		xong[0] = true
	noi.call()
	await cho(0.35)
	dat(not g.gdn.het_chu() and g.dlg_text.visible_characters > 3, "chu chay tung ky tu")
	await g._shot("thoai_chay")
	await g._tap(KEY_E)
	await cho(0.05)
	dat(g.gdn.het_chu() and g.dlg.visible and g.dlg_text.text.begins_with("Tôi đi từ núi"), "bam lan dau thi hien het cau, chua sang cau sau")
	await cho(0.3)
	await g._shot("thoai_het")
	await g._tap(KEY_E)
	await cho(0.2)
	dat(g.dlg_text.text.begins_with("Đoạn đầu"), "bam lan hai thi sang cau sau")
	g.gdn.hien_het()
	await cho(0.3)
	dat(g.dlg.position.y > 100.0 and g.dlg.position.y + g.dlg.size.y <= 270.0, "cau dai nhat van nam trong man")
	await g._shot("thoai_dai")
	await g._tap(KEY_E)
	await cho(0.5)
	g.gdn.hien_het()
	await g._shot("thoai_me")
	dat(g.gdn.mat == "me", "chan dung dung nguoi noi")
	await cho(0.3)
	await g._tap(KEY_E)
	await cho(0.1)
	dat(xong[0], "het ba cau")
	var thieu: Array = []
	for n in ["KHÔI", "BÀ LẢ", "MỴ CHÂU", "THẠCH SANH", "LÃO DỞ", "HỌA BÌ", "CHUNG QUỲ", "CÓC", "AN DƯƠNG VƯƠNG", "PHÁP HẢI", "THẦN MƯA", "ĐĂM SĂN", "NỮ OA", "CỤ TỪ"]:
		if g.gdn.chan_dung(n) == "":
			thieu.append(n)
	dat(thieu.is_empty(), "nguoi quan trong deu co chan dung %s" % [thieu])
	g.auto = true
	g.busy = false
	g._open_map()
	await cho(0.4)
	await g._shot("ban_do")
	g._close_overlay()
	dat(g.overlay == null, "dong bang la game chay tiep ngay")
	await cho(0.2)
	g._open_settings()
	await cho(0.4)
	dat(g.overlay.get_global_rect().end.y <= 270.0, "bang tam dung vua man")
	await g._shot("tam_dung")
	g._close_overlay()
	await cho(0.2)

func _nhac() -> void:
	var n = g.nhac
	vao("lang", 8)
	await cho(1.8)
	dat(n.dang == "lang" and n.loa["lang"].playing and n.muc["lang"] > 0.95, "vao lang thi nghe bai lang que")
	var vt: float = n.loa["lang"].get_playback_position()
	a.begin([["dalan", "dalan"]])
	await cho(1.8)
	dat(n.dang == "tran" and n.loa["lang"].stream_paused, "vao tran thi doi nhac tran, bai lang nam cho")
	var vt2: float = n.loa["lang"].get_playback_position()
	a._end(false)
	await cho(3.2)
	print("  vi tri %.2f %.2f %.2f" % [vt, vt2, n.loa["lang"].get_playback_position()])
	dat(n.dang == "lang" and not n.loa["lang"].stream_paused and n.loa["lang"].get_playback_position() >= vt and n.loa["lang"].get_playback_position() < vt2 + 4.5, "het tran bai lang hat tiep cho dang do")
	a.begin([["han"]])
	await cho(0.5)
	dat(n.dang == "boss", "gap boss thi nhac boss")
	a._end(false)
	g.auto = false
	g.busy = true
	g.say("", "Nhạc lui xuống nhường lời.")
	await cho(0.8)
	dat(n.nho < 0.7, "dang thoai thi nhac nho xuong")
	g.advance.emit()
	g.auto = true
	g.busy = false
	n._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	dat(n.loa.values().all(func(p: AudioStreamPlayer) -> bool: return p.stream_paused), "ung dung xuong nen thi nhac dung")
	n._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	n.bat = false
	await cho(0.6)
	dat(n.muc.values().all(func(x: float) -> bool: return x <= 0.0), "tat nhac thi im")
	n.bat = true
	n.dang = ""
	var thieu: Array = []
	var bai := {}
	for r in g.maps:
		if not n.VUNG.has(r) and not r.begins_with("san"):
			thieu.append(r)
		bai[n.VUNG.get(r, "rung")] = true
	dat(thieu.is_empty(), "vung nao cung co nhac %s" % [thieu])
	for b in bai.keys() + ["dau", "tran", "boss", "san"]:
		var s := AudioStreamOggVorbis.load_from_buffer(FileAccess.get_file_as_bytes("res://nhac/%s.bin" % b))
		dat(s != null and s.get_length() > 40.0 and s.get_length() < 85.0, "bai %s dai %.0f giay" % [b, s.get_length() if s != null else 0.0])
	n.ep = "san"
	await cho(0.4)
	dat(n.dang == "san", "ep bai theo y")
	n.ep = ""
	dat(n.loa.size() <= 5, "chi giu vai bai trong bo nho")
	print("  nap bai lau nhat %.1f ms" % n.nap_ms)
	dat(n.nap_ms < 60.0, "nap nhac khong khung hinh")

func _nhanh() -> void:
	print("  khoi dong toi luc chay duoc: %d ms ke tu khi mo may, bo nho %d MB" % [g.xong_nap, OS.get_static_memory_usage() / 1048576])
	for r in ["lang", "rung", "bienbac", "trangvuong"]:
		vao(r, 47)
		await cho(0.6)
		var t0 := Time.get_ticks_usec()
		var n := 0
		while n < 90:
			await g.get_tree().process_frame
			n += 1
		var nao := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		print("  %s: khung %.2f ms, process %.2f ms, canh vat %.2f ms, co %d" % [r, (Time.get_ticks_usec() - t0) / 90000.0, nao, g.canh.ms, g.canh.co.size()])
		dat(g.canh.ms < 1.5, "canh vat ve nhanh o " + r)
	for z in 2:                                       # di map van nhanh nhu cu
		var t: float = g.clock
		g.busy = true
		await g.travel("lang", Vector2(530, 340))
		g.busy = false
		dat(g.clock - t < 0.75, "chuyen vung %.2f giay" % (g.clock - t))

func _xem() -> void:
	for k in [["nui", 1], ["lang", 8], ["rung", 8], ["songto", 25], ["bienbac", 35], ["tayho", 42], ["trangvuong", 46], ["muong", 28]]:
		vao(k[0], k[1])
		await cho(0.9)
		await g._shot(k[0])
	vao("lang", 8)
	g.hud.pad_on = true
	await cho(2.2)
	a.hero["hp"] = a.hero["max"] * 0.8
	var c: Vector2 = a.hero["pos"]
	g.lock = Rect2(g._cam_at(c), Vector2(480, 270))
	a.begin([["han"]])
	await cho(1.8)
	a.foes[0]["hp"] = a.foes[0]["max"] * 0.62
	a.hero["hp"] = a.hero["max"] * 0.5
	a.khi = 70.0
	await cho(0.25)
	await g._shot("boss")
	a.hero["hp"] = a.hero["max"] * 0.25
	await cho(0.5)
	await g._shot("boss2")
	a._end(false)
	g.lock = Rect2()
	vao("nui", 1)
	g.busy = true
	g.travel("rung", Vector2(80, 300))
	await cho(0.09)
	await g._shot("chuyen1")
	await cho(0.16)
	await g._shot("chuyen2")

func _bang() -> void:                                # chup moi bang con lai, soi tran man
	vao("lang", 30)
	g.st["vo"] = ["hoa", "tho", "kim", "thuy", "moc"]
	g.troi.on = true
	g.st["seen"] = g.maps.keys()
	for x in [["vo", g._open_vo], ["doi", g._open_team], ["so", g._open_book], ["viec", g.nang.mo_viec], ["dat", g._open_settings], ["ban_do", g._open_map]]:
		x[1].call()
		await cho(0.5)
		dat(g.overlay != null, "mo duoc bang " + x[0])
		if g.overlay != null:
			var r: Rect2 = g.overlay.get_global_rect()
			dat(Rect2(-1, -1, 482, 272).encloses(r) and r.end.y <= 270.0, "bang %s nam gon %s" % [x[0], r])
			await g._shot("b_" + x[0])
			g._close_overlay()
		await cho(0.3)

func _du_nut() -> void:                  # 5, 6, 7 nut o man dau deu phai nam gon trong man
	for n in [5, 6, 7]:
		var o := VBoxContainer.new()
		g.ui.add_child(o)
		var ten: Array = ["Chơi tiếp", "Chơi mới", "Ván mạnh sẵn để thử", "Phòng tập", "Cách chơi", "Cài đặt", "Thoát"].slice(0, n)
		for t in ten:
			o.add_child(g._button(t, func() -> void: pass))
		g.dau.xep(o, ten)
		var day: float = o.position.y + o.get_combined_minimum_size().y
		g._check(day <= 270.0, "man dau %d nut nam gon, day %.0f" % [n, day])
		o.free()
