extends Node2D
# Gui Troi - ban danh quai thoi gian thuc (chuong 0, 1 va phong tap). Do hoa tam ve bang ma.

const BEATS := {"Kim": "Mộc", "Mộc": "Thổ", "Thổ": "Thủy", "Thủy": "Hỏa", "Hỏa": "Kim"}
const HELPERS := ["cua", "ong", "gau", "cop"]

var save_path := "user://save.json"
var font: Font
var roster: Array = []          # 119 nhan vat doc tu nhanvat.txt
var st := {}                    # trang thai luu
var room := ""
var art: RefCounted
var maps := {}
var cam := Vector2.ZERO
var lock := Rect2()             # khung nhin bi khoa khi danh nhau
var packs: Array = []           # bay quai dang di lai tren ban do
var goal := ""
const DO := preload("res://do.gd")
var gear := {}                  # tong chi so do dang deo
var rieng: Array = []           # phep rieng cua do Vang dang deo
var toasts: Array = []
var nang = preload("res://nang.gd").new()      # kham da, che tao, bac vo, chi duong, ai su tich
var cr = preload("res://chuyen.gd").new()      # chuyen rieng cua ban dong hanh
var nv = preload("res://nhan_vat.gd").new()    # nguoi choi chon: hinh, ten, net rieng
var cb = preload("res://can_bang.gd").new()    # moc suc manh, cap bac
var tu = preload("res://tu.gd").new()          # tu chay, tu san quai
var gon = preload("res://gon.gd").new()        # bang Menu, bang Manh len, tu kham da
var tien = preload("res://tien.gd").new()      # tien ich: tu an, tua thoai, bao do, tong ket...
var bd = preload("res://bando.gd").new()        # bang ban do
var capdo = preload("res://cap.gd").new()        # cap do nhan vat, kinh nghiem, tiem nang
var gdn = preload("res://giaodien.gd").new()   # bo da giao dien, khung thoai, chuyen canh
var nhac = preload("res://nhac.gd").new()      # nhac nen
var canh = preload("res://canh.gd").new()      # nuoc chay, co lay, khoi bep, chim, bong may
var mang                         # mang.gd: choi online
var dau                          # man_dau.gd: man hinh dau
var rot = preload("res://rot.gd").new()        # do roi ra dat
var tro_thu = preload("res://tro_thu.gd").new()      # bang Tro Thu
var kho = preload("res://kho.gd").new()        # xu, dap do, he, do an tieu hao, bo do
var cuoi = preload("res://thu_cuoi.gd").new()  # thu cuoi
var bht = preload("res://bht.gd").new()        # pho cho Bao Hoang Thien
var bht_canh = preload("res://bht_canh.gd").new()      # khach di dao, den lac, may troi trong pho
var bht_choi                     # bht_choi.gd: cac tro giai tri trong pho, null neu chua co
var phep = preload("res://phep.gd").new()      # loai vu khi, phep moi cua do, hao quang bo he
var tui = preload("res://tui.gd").new()        # giao dien tui do
var loot_kind := "truyen"
var sound_on := true
var touch_only := false
var fade: ColorRect
var things: Array = []
var busy := true
var clock := 0.0
var shake_on := true
var lop                           # lop.gd: hieu ung ngoai chieu thuc
var nut_dung: Button              # nut tam dung khi dang nghe thoai hoac chon cau
var roi := ""                     # roi tran giua chung: "tran" = lui ra, "doi" = doi mon trong phong tap, "nghi" = thoi tap
var chot_song := false            # dang danh bay quai, san than, leo thap: tat ngang thi giu ca do vua roi, chi lui ve cho dung truoc tran
var luu_t := 0.0                  # dem toi lan tu luu ke tiep
var luu_cuoi := ""                # noi dung vua ghi, giong het thi khoi ghi lai
var truoc_luc := -1.0             # lan cuoi cat them mot ban du phong
var yen_den := 0.0                # vua mo lai van: bay quai ben canh cho mot lat moi danh
var chot := {}                    # trang thai luc bat dau noi chuyen/vao bay quai; thoat giua chung thi quay ve day
var lui := -1                     # cau chon nao la "Quay lai"
static var ve_lan := 0            # so lan da ve man dau (cho bai thu)
var arena: Node2D
var hud: Control
var sounds := {}
var players: Array = []

var ui: CanvasLayer
var hud_goal: Label
var hud_hint: Label
var dlg: PanelContainer
var dlg_name: Label
var dlg_text: Label
var choice_box: VBoxContainer
var overlay: Control = null

var auto := false
var thoai: Control             # bong thoai che do Phieu Luu
var pl = preload("res://phieuluu.gd").new()
var thua := 0
var thua_boss := {}              # boss -> so lan thua lien, thang thi xoa; de nhac nang do
var xong_nap := 0               # ms tu luc mo den luc nap xong (gdnhanh in ra)
var che_moi := "truyen"         # che do cho van moi
var cho_ve: Array = []          # bay quai doi quay lai (Phieu Luu)
var troi                        # ngay dem, thoi tiet, trang thai xau
var notice := ["", 0.0]         # dong bao thoi tiet duoi dong ho
var bot := false
var shot_dir := ""
var shot_n := 0

signal advance
signal closed
signal chosen(i: int)

# ---------- khoi dong ----------
func _ready() -> void:
	nang.game = self
	tu.game = self
	cb.game = self
	nv.game = self
	pl.game = self
	cr.game = self
	t9.g = self
	tien.game = self
	gon.game = self
	bd.game = self
	capdo.game = self
	Engine.time_scale = 1.0
	rot.game = self
	kho.game = self
	tro_thu.game = self
	cuoi.game = self
	bht.game = self
	bht_canh.game = self
	if ResourceLoader.exists("res://bht_choi.gd"):
		bht_choi = load("res://bht_choi.gd").new()
		bht_choi.game = self
	phep.game = self
	tui.game = self
	font = ThemeDB.fallback_font
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--auto="):
			auto = true
			shot_dir = a.substr(7)
			rot.bat_ta = false      # bai thu: khong de may rui chen tinh anh vao
		elif a.begins_with("--part="):
			part = a.substr(7)
		elif a == "--che=pl":
			che_moi = "pl"
	_load_roster()
	art = preload("res://art.gd").new()
	art.load_all()
	bht.lay()
	cr.lay()
	DO.read()
	for id in DO.goc:              # mon chua co hinh rieng thi muon hinh mon cung loai
		if not art.spr.has("vp_" + id):
			art.spr["vp_" + id] = art.spr["vp_" + {"vu": "riu1", "ao": "ao1", "bua": "ngoc4", "nhan": "ngoc4", "an": "com1"}[DO.goc[id]["o"]]]
	for k in kho.NL.keys() + ["xu"]:      # vat lieu chua co hinh thi muon tam
		var n: String = "vl_" + String(k)
		if not art.spr.has(n):
			art.spr[n] = art.spr["vl_da"]
	for k in cuoi.DS:
		if not art.spr.has("c_" + k):
			art.spr["c_" + k] = art.spr["ngua"]
	for id in DO.all:              # ban co he dung chung hinh voi mon goc
		art.spr["vp_" + id] = art.spr["vp_" + DO.gid(id)]
	st = _new_state()
	_sum()
	maps = art.maps
	mang = preload("res://mang.gd").new()
	mang.game = self
	mang.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(mang)
	arena = preload("res://arena.gd").new()
	arena.hu.setup(arena, art)
	arena.game = self
	arena.v9.g = self
	arena.asked.connect(_ask_boss)
	arena.visible = false
	add_child(arena)
	troi = preload("res://troi.gd").new()
	troi.game = self
	troi.on = not auto or part == "troi"      # cac bai thu cu chay trong troi quang
	add_child(troi)
	gdn.game = self
	nhac.game = self
	canh.game = self
	_build_ui()
	_build_sounds()
	add_child(nhac)
	add_child(gdn)
	canh.dung()
	xong_nap = Time.get_ticks_msec()
	if auto:
		_autotest()
	else:
		_player()
		_title()

# nguoi choi thu bang phim that (chi khi chay kem --choi=...)
func _player() -> void:
	var at: Array = Array(OS.get_cmdline_user_args()).filter(func(a: String) -> bool: return a.begins_with("--choi="))
	if at.is_empty():
		return
	var p: Node = load("res://cay.gd" if OS.get_cmdline_user_args().has("--cay") else "res://nguoi.gd").new()
	p.game = self
	p.dir = at[0].substr(7)
	save_path = p.dir + "/luu.json"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tay="):
			p.skill = float(a.substr(6))
		elif a.begins_with("--toi="):
			p.till = int(a.substr(6))
		elif a.begins_with("--gio="):
			p.limit = float(a.substr(6))
		elif a == "--che=pl":
			p.che = "pl"
		elif a.begins_with("--nv="):
			p.nv = a.substr(5)
		elif a == "--lieu":
			p.lieu = true
		elif a == "--ghi":
			p.ghi = true
		elif a == "--san":
			p.san = true
		elif a == "--luoi":
			p.luoi = true
			tien.cd.merge({"noi": 2, "toc": 1.5, "an": 2}, true)
		elif a == "--loan":
			p.monkey = true
			touch_only = true      # khong co nut thoat game de bam nham
		elif a.begins_with("--luu="):
			DirAccess.copy_absolute(a.substr(6), save_path)
			p.plan = "Chơi tiếp"
	add_child(p)

# am thanh: am_thanh/am.py tao san thanh mot file am.bin, am.json ghi tung tieng nam o dau
var tieng_to: Array = []         # loa rieng cho boss va tuyet chieu, de tieng danh lat vat khong chen mat
var hinh_nhe := false:          # muc hinh nhe cho may yeu: tat nuoc chay, may, chim, bot hat bay
	set(x):
		hinh_nhe = x
		preload("res://mang_vd_hieu.gd").nhe = x
var cham_dem := 0.0              # may ve cham bao lau roi: qua 8 giay thi nhac mot lan co nut Hinh nhe
var cham_nhac := false
var am_luc := {}                 # moi tieng keu lan cuoi luc nao
var am_dem := {}                 # dem cho bai thu

func _build_sounds() -> void:
	var du := FileAccess.get_file_as_bytes("res://am/am.bin")
	var muc = JSON.parse_string(FileAccess.get_file_as_string("res://am/am.json"))
	if typeof(muc) != TYPE_DICTIONARY or du.is_empty():
		push_error("Thieu am thanh")
		return
	for n in muc:
		var w := AudioStreamWAV.new()
		w.format = AudioStreamWAV.FORMAT_16_BITS
		w.mix_rate = 22050
		w.data = du.slice(int(muc[n][0]), int(muc[n][0]) + int(muc[n][1]))
		sounds[n] = w
	for k in arena.v9.pb.AM:              # boss pho ban trung tich voi boss cu thi dung chung tieng
		for d in ["b_", "d_"]:
			sounds[d + k] = sounds[d + arena.v9.pb.AM[k]]
	for i in 14:
		var p := AudioStreamPlayer.new()
		add_child(p)
		if i < 10:
			players.append(p)
		else:
			tieng_to.append(p)

func sfx(n: String) -> void:
	am(n)

# to: tieng boss, tuyet chieu; het loa thi cat tieng to cu nhat
func am(n: String, to := false, cao := 0.0) -> void:
	if not sounds.has(n):
		return
	am_dem[n] = am_dem.get(n, 0) + 1
	if not sound_on:
		return
	var luc := Time.get_ticks_msec()
	if luc - int(am_luc.get(n, -999)) < (250 if to else 45):      # cung mot tieng dap don thi bo bot, khong be loa
		return
	am_luc[n] = luc
	var loa: AudioStreamPlayer = null
	for p in tieng_to if to else players:
		if not p.playing:
			loa = p
			break
	if loa == null:
		if not to:
			return
		loa = tieng_to[0]
		tieng_to.append(tieng_to.pop_front())
	loa.stream = sounds[n]
	loa.pitch_scale = cao if cao > 0.0 else (1.0 if to else 0.94 + 0.12 * fposmod(luc * 0.0137, 1.0))
	loa.play()

func _load_roster() -> void:
	var f := FileAccess.open("res://nhanvat.txt", FileAccess.READ)
	if f == null:
		push_error("Thieu nhanvat.txt")
		return
	var head := f.get_csv_line()
	while not f.eof_reached():
		var row := f.get_csv_line()
		if row.size() != head.size():
			continue
		var d := {}
		for i in head.size():
			d[head[i]] = row[i]
		roster.append(d)

func who(n: String) -> Dictionary:
	for r in roster:
		if r["nhanvat"] == n:
			return r
	push_error("Khong co nhan vat " + n)
	return {}

# ---------- giao dien ----------
func _style(bg: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = Color("#e0b04a")
	s.set_border_width_all(1)
	s.set_corner_radius_all(3)
	s.set_content_margin_all(5)
	s.shadow_color = Color(0.05, 0.03, 0.09, 0.6)
	s.shadow_size = 1
	return s

func _label(text: String, size: int, col := Color("#efe3c6")) -> Label:
	var l := Label.new()
	l.text = nv.ten_vao(tien.theo_may(text))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l

func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = nv.ten_vao(tien.theo_may(text))
	b.add_theme_font_size_override("font_size", 10)
	gdn.nut(b)
	b.pressed.connect(cb)
	return b

func _build_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	hud_goal = _label("", 10)
	hud_goal.position = Vector2(6, 256)
	hud_goal.add_theme_color_override("font_outline_color", Color.BLACK)
	hud_goal.add_theme_constant_override("outline_size", 4)
	ui.add_child(hud_goal)
	hud_hint = _label("", 9, Color("#ffe9a8"))
	hud_hint.position = Vector2(180, 214)
	hud_hint.add_theme_color_override("font_outline_color", Color.BLACK)
	hud_hint.add_theme_constant_override("outline_size", 4)
	ui.add_child(hud_hint)
	hud = preload("res://hud.gd").new()
	touch_only = DisplayServer.is_touchscreen_available() and OS.has_feature("mobile")
	hud.pad_on = touch_only
	hud.game = self
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.visible = false
	ui.add_child(hud)
	thoai = preload("res://thoai.gd").new()
	thoai.game = self
	thoai.size = Vector2(480, 270)
	thoai.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(thoai)
	dlg = PanelContainer.new()
	dlg.position = Vector2(20, 196)
	dlg.custom_minimum_size = Vector2(440, 68)
	var v := VBoxContainer.new()
	dlg_name = _label("", 10, Color("#ffe9a8"))
	dlg_text = _label("", 11)
	dlg_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dlg_text.custom_minimum_size = Vector2(428, 34)
	v.add_child(dlg_name)
	v.add_child(dlg_text)
	dlg.add_child(v)
	dlg.visible = false
	dlg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(dlg)
	fade = ColorRect.new()
	fade.color = Color("#1d1a26")
	fade.size = Vector2(480, 270)
	fade.modulate.a = 0.0
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(fade)
	choice_box = VBoxContainer.new()
	choice_box.position = Vector2(100, 110)
	choice_box.custom_minimum_size = Vector2(280, 0)
	ui.add_child(choice_box)
	nut_dung = _button("II", func() -> void: _open_settings())
	nut_dung.position = Vector2(448, 6)
	nut_dung.custom_minimum_size = Vector2(26, 22)
	nut_dung.focus_mode = Control.FOCUS_NONE
	nut_dung.visible = false
	ui.add_child(nut_dung)
	lop = preload("res://lop.gd").new()
	lop.game = self
	lop.hu = arena.hu
	lop.size = Vector2(480, 270)
	lop.z_index = 5
	lop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(lop)
	gdn.dung()
	dau = preload("res://man_dau.gd").new()
	dau.game = self
	ui.add_child(dau)
	ui.move_child(dau, 0)
	tien.mo()
	mang.bang.dung()
	_doc_cai_dat()

const TEN_KHAC := {"MẸ GIÓNG": "me", "GIÓNG": "me", "ĐỨA BÉ": "me", "THÁNH GIÓNG": "ren", "CỤ TỪ": "gia4", "ÔNG KHÁCH": "k1", "CHỊ KHÁCH": "k2", "ANH KHÁCH": "k3", "ÔNG BỤT": "butu"}

# cau quan trong: Cot Truyen hien khung thoai nhu say(), Phieu Luu hien ngan gon tren dau nguoi noi
func noi(speaker: String, text: String, ngan := "") -> void:
	if text.begins_with("HẾT CHƯƠNG "):
		lop.tren_man("het_chuong", 5.0, {"so": int(text.substr(11, 1))})
		sfx("goi")
	elif text.begins_with("Khôi nhặt được Mảnh"):
		lop.hien("nhat_manh", arena.hero["pos"], 2.2)
		sfx("goi")
	if st.get("che", "") == "pl":
		thoai.noi(speaker, tien.theo_may(ngan if ngan != "" else text))
	else:
		await say(speaker, text)

# loi ke them: che do Phieu Luu bo qua
func say(speaker: String, text: String) -> void:
	if st.get("che", "") == "pl":
		return
	text = nv.doi(tien.theo_may(text), speaker)
	noi_cuoi = [nv.ten_vao(speaker), text, clock]
	if tien.luot(text):
		await get_tree().process_frame
		noi_cuoi[2] = clock
		return
	dlg_name.text = noi_cuoi[0]
	dlg_text.text = text
	dlg.visible = true
	gdn.bat_dau()
	dlg_at = int(clock * 1000.0)
	if auto:
		if shot_n < 2 and speaker != "":
			await _shot("thoai")
		await get_tree().create_timer(0.02).timeout
	else:
		await tien.doi_bam(text)
	dlg.visible = false
	noi_cuoi[2] = clock

var noi_cuoi := ["", "", -9.0]     # cau vua nghe: giu tren man hinh trong luc chon cau tra loi
var dlg_at := 0
var pick_at := 0
var auto_picks: Array = []      # cau tra loi dat truoc cho bai thu

func choose(options: Array) -> int:
	thoai.giu()
	for c in choice_box.get_children():
		c.queue_free()
	for i in options.size():
		var idx: int = i
		var b := _button(options[i], func() -> void:
			if overlay == null and int(clock * 1000.0) - pick_at > 350:
				chosen.emit(idx))
		choice_box.add_child(b)
		if i == 0:
			_sang_nut.call_deferred(b)
	pick_at = int(clock * 1000.0)
	tien.bo = false
	var hoi: bool = options.size() <= 3 and room != "" and st.get("che", "") != "pl" and clock - noi_cuoi[2] < 0.3
	if hoi:
		dlg_name.text = noi_cuoi[0]
		dlg_text.text = noi_cuoi[1]
		dlg.visible = true
		gdn.hien_het()
	var rong := 280.0
	for o in options:                # cau dai thi khung rong ra hai ben, khong tran mep phai
		rong = maxf(rong, font.get_string_size(o, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 14.0)
	choice_box.custom_minimum_size.x = rong
	choice_box.position.x = 240.0 - rong / 2.0
	choice_box.add_theme_constant_override("separation", 4)
	choice_box.size.x = rong
	choice_box.position.y = minf(110.0, (192.0 if hoi else 262.0) - 28.0 * options.size())      # danh sach dai thi day len cho du
	if room == "":
		dau.xep(choice_box, options)
	lui = options.find("Quay lại")
	var pick := 0
	if auto:
		await get_tree().create_timer(0.02).timeout
		pick = 0 if auto_picks.is_empty() else auto_picks.pop_front()
	else:
		pick = await chosen
	lui = -1
	if hoi:
		dlg.visible = false
	for c in choice_box.get_children():
		c.queue_free()
	return pick

# dien thoai: nut Quay lai dong bang dang mo, khong thoat game; an nut Home thi tha het nut dang giu
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		for nhan in [true, false]:
			var e := InputEventKey.new()
			e.keycode = KEY_ESCAPE
			e.physical_keycode = KEY_ESCAPE
			e.pressed = nhan
			Input.parse_input_event(e)
	elif what == NOTIFICATION_APPLICATION_PAUSED and hud != null:
		hud.release_all()
		if room != "" and not auto:      # an nut Home: may co the tat game luc nao khong hay, luu ngay
			_save()
			if mang.on:
				mang.day()
	elif what in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT] and hud != null and room != "" and not auto:
		_save()

# dang mo bang ma co nut sang thi Tab bi giao dien lay mat: dong bang truoc
func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_TAB and overlay != null and not dang_go():      # dang go chu thi Tab sang o ke tiep
		_close_overlay()
		get_viewport().set_input_as_handled()

func dang_go() -> bool:          # con tro dang o mot o chu: phim la chu, khong phai phim tat
	return get_viewport().gui_get_focus_owner() is LineEdit

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and dang_go() and e.keycode != KEY_ESCAPE:
		return
	var ok := false
	var key := KEY_NONE
	if e is InputEventKey and e.pressed and not e.echo:
		key = e.keycode
		if key == KEY_ESCAPE:
			if overlay != null:
				_close_overlay()
			elif lui >= 0:
				chosen.emit(lui)
			elif room == "":
				if touch_only and choice_box.get_child_count() > 0:      # dien thoai: Quay lai o man dau = thoat
					get_tree().quit()
			else:
				_open_settings()
			return
		if key == KEY_TAB:
			_open_bag()
			return
		if key == KEY_M:
			_open_map()
			return
		if key == KEY_O:
			if room != "":
				_open_settings()
			return
		if key == KEY_Q:
			gon.mo_menu()
			return
		if key == KEY_P:
			capdo.mo_bang()
			return
		if key == KEY_SLASH and overlay == null:
			mang.bang.mo_chat()
			get_viewport().set_input_as_handled()
			return
		if key == KEY_V:
			_open_vo()
			return
		if key == KEY_T:
			_open_team()
			return
		if key == KEY_N:
			nang.mo_viec()
			return
		if key == KEY_X and overlay == null:
			if dlg.visible:
				tien.bo_qua()
			elif hud.active():
				tien.deo_ngay()
			return
		if key == KEY_Z and hud.active() and not tien.nut().is_empty():
			press("toc", false)
			return
		if key == KEY_B:
			if bht.o():
				bht.mo_ds()
			else:
				arena.v9.mo_bang()
			return
		if key in [KEY_C, KEY_F] and hud.active():
			press("chay" if key == KEY_C else "tu", false)
			return
		ok = key in [KEY_E, KEY_SPACE, KEY_ENTER, KEY_J]
	var click: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	var rclick: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT
	if click and overlay == null and not dlg.visible and not busy and mang.pho.trong() and hud.at(e.position) == "" and not (hud.pad_on and e.position.x < 230.0):
		var ai: String = mang.pho.cham(e.position + cam)      # cham vao nguoi choi khac: xem the
		if ai != "":
			mang.bang.mo_the(ai, mang.pho.ten_cua(ai))
			return
	if hud.pad_on or hud.at(e.position if e is InputEventMouse else Vector2(-99, -99)) != "":
		if not dlg.visible:
			click = false      # cu bam nay la cua nut hoac can ao
		rclick = false
	if dlg.visible:
		if overlay == null and (ok or click) and int(clock * 1000.0) - dlg_at > 250:      # dang bam danh lien tay thi khong lo mat cau thoai
			if gdn.het_chu():
				advance.emit()
			else:
				gdn.hien_het()      # chu dang chay: bam lan dau thi hien het cau
				dlg_at = int(clock * 1000.0) - 120
		return
	if overlay != null or room == "" or arena.hoi or (busy and not arena.fighting):
		return
	if key == KEY_J or click:
		arena.want_atk = 0.15
		arena.mouse_aim = click
	elif key in [KEY_K, KEY_SPACE] or rclick:
		arena.want_dodge = 0.15
	elif key in [KEY_U, KEY_I, KEY_L, KEY_R]:
		arena.ask([KEY_U, KEY_I, KEY_L, KEY_R].find(key))
	elif key == KEY_G:
		_mode()
	elif key == KEY_H:
		arena.eat()
	elif key == KEY_Y and not arena.fighting:
		cuoi.ke()
	elif key == KEY_P and not arena.fighting:
		kho.bo_ke()
	elif key in [KEY_1, KEY_2, KEY_3]:
		var i := int(key) - int(KEY_1)
		if i < st["call"].size():
			arena.call_friend(st["call"][i])
	elif key == KEY_E and arena.fighting:
		arena.want_tell = 0.3
	elif key in [KEY_E, KEY_ENTER] and not arena.fighting:
		_interact()

# nut tren man hinh; down = luc cham xuong, false = luc tha ra
func press(id: String, down: bool) -> void:
	if down:
		match id:
			"danh": arena.want_atk = 0.15
			"cuoithu": cuoi.ke()
			"doibo": kho.bo_ke()
			"ne": arena.want_dodge = 0.15
			"com": arena.eat()
			"kenot": arena.want_tell = 0.3
			"lenh": _mode()
			"chieu0", "chieu1", "chieu2", "chieu3": arena.ask(int(id.right(1)))
			"goi0", "goi1", "goi2":
				var i := int(id.right(1))
				if i < st["call"].size():
					arena.call_friend(st["call"][i])
		return
	match id:
		"noi":
			if not arena.fighting:
				_interact()
		"doi": _open_team()
		"menu": gon.mo_menu()
		"cap": capdo.mo_bang()
		"manh": gon.bang_manh()
		"gui": _open_bag()
		"bando": _open_map()
		"cai": _open_settings()
		"vo": _open_vo()
		"viec": nang.mo_viec()
		"chay":
			if bht.o() and not tu.chay:
				bht.mo_ds()
			else:
				tu.bam_chay()
		"tu": tu.bam_danh()
		"toc": tien.doi("toc")
		"deo_ngay": tien.deo_ngay()
		"boqua_do": tien.the.pop_front()
		"san": arena.v9.mo_bang()
		"sanve": arena.v9.ve()
		"pbve": arena.v9.pb.ve()
		"bht_ds": bht.mo_ds()
		"chat": mang.bang.mo_chat()
		"bht_ve": bht.ve()

# ---------- ban do ----------
var t9 = preload("res://truyen9.gd").new()      # loi thoai chuong 9
const LOOK := {"ba": ["Bà Lả", "ba"], "chim": ["Mỏ Vàng", "chim"], "suoi": ["Suối", ""], "manh": ["Mảnh đá xanh", "manh"], "coc": ["Cóc", "coc"], "cua": ["Cua", "cua"], "ong": ["Ong", "ong"],
	"gau": ["Gấu", "gau"], "cop": ["Cọp", "cop"], "troi": ["Cửa Trời", ""], "gia": ["Cụ già", "gia"], "chai": ["Bác chài", "chai"], "me": ["Mẹ Gióng", "me"], "ren": ["Bác thợ rèn", "ren"], "mua": ["Thần Mưa", "mua"],
	"com1": ["Nhà bà Năm", "noi"], "com2": ["Nhà anh gánh cỏ", "noi"], "com3": ["Nhà chị dệt", "noi"], "com4": ["Nhà ông mõ", "noi"], "com5": ["Nhà cô bán cà", "noi"], "xe": ["Xe sắt", "xe"], "lieu": ["Lang Liêu", "lieu"],
	"son": ["Sơn Tinh", "son"], "chu": ["Chử Đồng Tử", "chu"], "tan": ["Tân Lang", "tan"], "tda": ["Tảng đá trắng", "tda"], "tcau": ["Cây cau", "tcau"], "tday": ["Dây trầu", "tday"], "tiem": ["Mai An Tiêm", "tiem"],
	"vua": ["An Dương Vương", "vua"], "rua": ["Rùa Vàng", "rua"], "my": ["Mỵ Châu", "my"], "su": ["Sứ Việt Thường", "su"], "ly": ["Lý Ông Trọng", "ly"],
	"so": ["Sọ Dừa", "so"], "muc": ["Bác chăn bò", "muc"], "vong": ["Tô Thị", "vong"], "tam": ["Tấm", "tam"], "khoai": ["Anh Khoai", "khoai"], "bahang": ["Bà hàng nước", "bahang"], "lythong": ["Lý Thông", "lythong"],
	"sanh": ["Thạch Sanh", "sanh"], "congchua": ["Công chúa", "congchua"], "butu": ["Ông Bụt", "butu"], "mieu": ["Cửa miếu", ""], "cuoi": ["Chú Cuội", "cuoi"],
	"hanh": ["Liễu Hạnh", "hanh"], "k1": ["Ông khách mất túi", "gia"], "k2": ["Chị khách mất túi", "me"], "k3": ["Anh khách mất túi", "muc"], "phuc": ["Lý Phục Man", "phuc"], "ngua": ["Ngựa của ông Phục Man", "ngua"],
	"tolich": ["Tô Lịch", "tolich"], "lado": ["Lão Dở", "lado"], "nuong": ["Man Nương", "nuong"], "mye": ["Mỵ Ê", "mye"], "thandc": ["Thần Đồng Cổ", "thandc"], "gia4": ["Cụ từ giữ đình", "gia"],
	"thuta": ["Ông Thu Tha", "thuta"], "ailac": ["Ải Lậc Cậc", "ailac"], "damsan": ["Đăm Săn", "damsan"], "om": ["Bà Om", "om"], "tho": ["Thỏ Thần", "tho"], "dit": ["Dịt Dàng", "dit"], "dnoi": ["Đăm Noi", "dnoi"], "trai": ["Bếp lửa trại", ""],
	"nuoa": ["Nữ Oa", "nuoa"], "banco": ["Bàn Cổ", "banco"], "khoaphu": ["Khoa Phụ", "khoaphu"], "haunghe": ["Hậu Nghệ", "haunghe"], "gaycam": ["Cây gậy trổ hoa", "gaycam"], "tinhve": ["Tinh Vệ", "tinhve"],
	"daivu": ["Đại Vũ", "daivu"], "hinhthien": ["Hình Thiên", "hinhthien"], "congc": ["Cộng Công", "congc"],
	"nguulang": ["Ngưu Lang", "nguulang"], "manhkh": ["Mạnh Khương Nữ", "manhkh"], "moclan": ["Mộc Lan", "moclan"], "banha": ["Bá Nha", "banha"], "truongchi": ["Trương Chi", "truongchi"], "bachxa": ["Bạch Tố Trinh", "bachxa"],
	"chucanh": ["Chúc Anh Đài", "chucanh"], "thap": ["Tháp Lôi Phong", ""],
	"thien": ["Nhiếp Tiểu Thiến", "thien"], "chungquy": ["Chung Quỳ", "chungquy"], "vuongthat": ["Vương Thất", "vuongthat"], "vuongsinh": ["Vương Sinh", "vuongsinh"], "thanhdanh": ["Thành Danh", "thanhdanh"], "duoinien": ["Người Đuổi Niên", "duoinien"], "hoabi": ["Người Đẹp", "hoabi"],
	"mato": ["Ma Tổ", "mato"], "natra": ["Na Tra", "natra"], "ngokhong": ["Tôn Ngộ Không", "ngokhong"], "vuongmau": ["Tây Vương Mẫu", "vuongmau"], "dongtan": ["Lã Động Tân", "dongtan"],
	"khuongtn": ["Khương Tử Nha", "khuongtn"], "tramhuong": ["Trầm Hương", "tramhuong"], "thietquai": ["Lý Thiết Quải", "thietquai"], "xac": ["Xác người ăn mày", "xacmay"], "laodo": ["Lão Dở", "laodo"],
	"bht_loren": ["Lò Rèn Trời", "loren"], "bht_tiemda": ["Tiệm Đá Ngũ Sắc", "tiemda"], "bht_tiembua": ["Tiệm Bùa Ông Đồ", "tiembua"], "bht_nhabuon": ["Sạp Phú Ông", "nhabuon"], "bht_thaythuoc": ["Nhà Thuốc Nam", "thaythuoc"], "bht_daubep": ["Bếp Ông Táo", "daubep"], "bht_chuongthu": ["Chuồng Thú Trời", "chuongthu"],
	"bht_vongquay": ["Vòng Quay Trăng Sao", ""], "bht_aocau": ["Ao Vạn Giới", ""], "bht_choide": ["Sới Chọi Dế", ""], "bht_dapnieu": ["Sân Đập Niêu", ""], "bht_oanquan": ["Chiếu Ô Ăn Quan", ""], "bht_thap": ["Tháp Chín Tầng Mây", ""], "bht_ve": ["Cổng Về", ""]}
const TOI := {"dam": 12, "dao": 13, "loa": 14, "doi": 16, "xom": 17, "goc": 19, "hang": 21, "duong": 23, "songto": 24, "dongco": 25, "coso": 27, "muong": 27, "sapden": 28, "aobaom": 29, "chudong": 30, "congmay": 32, "dongnang": 33, "bienbac": 34, "batchu": 35, "benngan": 37, "chanthanh": 38, "bentrang": 39, "tayho": 40, "chuadem": 42, "truongthi": 43, "nuilao": 44, "trangvuong": 45, "benden": 47, "damsen": 48, "nuida": 49, "vuondao": 50, "dinhvo": 52}      # buoc cot truyen mo tung dat
const COT := [Vector2(395, 335), Vector2(605, 335), Vector2(415, 432), Vector2(585, 432)]
var broken: Array = []          # cot da do trong tran Bach Ke Tinh

func _show(k: String, s: int) -> bool:
	if k.begins_with("com"):
		return s == 9 and not st["com"].has(k)
	match k:
		"manh": return s == 2
		"mua": return s >= 8
		"troi": return s < 8
		"xe": return s == 11
		"lieu": return s >= 9
		"rua", "my": return s >= 15
		"mieu": return s == 20
		"sanh": return {"goc": s in [19, 20], "hang": s == 21, "xom": s >= 22}[room]
		"congchua": return s == 21 if room == "hang" else s >= 22
		"lythong": return s in [18, 19, 20, 21, 22]
		"k1", "k2", "k3": return s == 23
		"lado": return s == 24
		"phuc", "ngua": return s == 26
		"mye", "nuong": return s >= 25
		"trai": return s == 31
		"gaycam": return s >= 34
		"congc": return s == 36
		"thap": return s == 41
		"hoabi": return s == 46
		"xac": return not st["met"].has("Lý Thiết Quải")
	return true

func _cols() -> void:
	broken.clear()
	arena.cols = COT.duplicate() if room == "loa" else []

func enter(r: String, pos: Vector2) -> void:
	arena.v9.nap(r)
	bht.nap(r)
	var fresh := r != room
	var moi: bool = not st["seen"].has(r)
	room = r
	if fresh:
		lop.don()
		lop.bien.clear()
		lop.cho = pos
		if not training:
			lop.bang(maps[r]["name"], arena.v9.ten_bac() if arena.v9.nap_o(r) else ("Leo Dốc: boss bốc ngẫu nhiên, hai mạng" if arena.v9.pb.leo.on else "Ba chặng, ba boss, ba mạng") if arena.v9.pb.o() else "Phố chợ trên mây, ai cũng ghé được" if bht.o() else ("Vùng đất mới" if moi and int(st["stage"]) > 0 else ""), Color("#ffe9a8"), 2.4 if moi else 1.6)
	var m: Dictionary = maps[r]
	arena.visible = true
	arena.hero["pos"] = pos
	arena.ROOM = Rect2(6, 12, m["w"] - 12, m["h"] - 20)
	arena.set_party(st["party"])
	_sum()
	if not st["seen"].has(r) and not arena.v9.o() and not bht.o() and not arena.v9.pb.o():      # vung san khong tinh la vung cot truyen
		st["seen"].append(r)
	if fresh:
		if not grounds.has(r):
			grounds[r] = ImageTexture.create_from_image(art.image("map_" + r))
		_ground = grounds[r]
		packs = [] if training else m["packs"].duplicate(true)
		cho_ve.clear()
		cam = _cam_goal()
	arena.pops.clear()
	_cols()
	troi.enter(fresh)
	things.clear()
	for k in m["spots"]:
		if training or bht.o() or not LOOK.has(k) or st["party"].has(k) or st["call"].has(k):
			continue
		if not _show(k, st["stage"]):
			continue
		var p: Array = m["spots"][k]
		_thing(k, LOOK[k][0], Vector2(p[0], p[1]), LOOK[k][1])
	for k in m["spots"]:
		if k.begins_with("ruong") and not training:
			var p: Array = m["spots"][k]
			var open: bool = st["ruong"].has(r + k)
			_thing(k, "" if open else "Rương", Vector2(p[0], p[1]), "ruong_mo" if open else "ruong")
	if room == "batchu" and st["stage"] == 36 and not training:
		_thing("lado", "Lão Dở", CONG["lado"], "lado")
	if room == "tayho" and st["stage"] == 41 and not training:
		_thing("phaphai", "Pháp Hải", PHAP_HAI, "phaphai")
		_thing("lado", "Lão Dở", LADO_THAP, "lado")
	if room == "trangvuong" and st["stage"] == 46 and not training:
		_thing("lado", "Lão Dở", LADO_VE, "lado")
	if not training:
		nang.bay_bia()
		pl.bay()
		arena.v9.bay()
		bht.bay()
		cr.bay()
	_update_goal()
var _ground: Texture2D
var grounds := {}
var training := false

func spot(k: String) -> Vector2:
	var p: Array = maps[room]["spots"][k]
	return Vector2(p[0], p[1])

func blocked(p: Vector2) -> bool:
	if room == "":
		return false
	var g: Array = maps[room]["solid"]
	var y := int(p.y + 7.0) >> 3
	var x := int(p.x) >> 3
	if y < 0 or y >= g.size() or x < 0 or x >= g[0].length():
		return true
	return g[y][x] == "1"

func _cam_goal() -> Vector2:
	if lock.size.x > 0.0:
		# Khoi vao goc phai duoi (cho cac nut) thi khung nhin truot theo, de nut khong che
		var at: Vector2 = arena.hero["pos"] - lock.position
		var m: Dictionary = maps[room]
		var to := lock.position + Vector2(maxf(0.0, at.x - 300.0), maxf(0.0, at.y - 150.0) if at.x > 250.0 else 0.0)
		if arena.v9.co():
			to.y = arena.v9.khung_y(to.y)
		return to.clamp(Vector2.ZERO, Vector2(maxf(0.0, m["w"] - 480.0), maxf(0.0, m["h"] - 270.0)))
	return _cam_at(arena.hero["pos"])

func _cam_at(p: Vector2) -> Vector2:
	var m: Dictionary = maps[room]
	return (p - Vector2(240, 140)).clamp(Vector2.ZERO, Vector2(m["w"] - 480, m["h"] - 270))

func near_props(view: Rect2) -> Array:
	if room == "":
		return []
	return maps[room]["props"].filter(func(q: Array) -> bool:
		var s: Dictionary = art.spr[q[0]]
		return view.intersects(Rect2(q[1] - s["w"] / 2.0, q[2] - s["h"], s["w"], s["h"])))

func draw_prop(c: CanvasItem, q: Array) -> void:
	var s: Dictionary = art.spr[q[0]]
	var box := Rect2(q[1] - s["w"] / 2.0, q[2] - s["h"], s["w"], s["h"]).grow(-4)
	var h: Vector2 = arena.hero["pos"]
	var hide: bool = s["h"] > 30 and h.y + 9 < q[2] and box.has_point(h)
	var n: String = "gocchu" if q[0] == "caychu" and st["stage"] >= 31 else q[0]
	if n == "loiphong":
		if arena.fighting and arena.job.get("kind", "") == "thap":      # dang danh thi thap la boss, khong ve hai cai
			return
		if st["stage"] >= 42:
			n = "tuongdo"
	elif n == "trudat" and st["stage"] >= 43:      # den da da thap thi sang mai
		n = "trusang"
	elif n == "guongup" and st["stage"] >= 46:
		n = "guongsang"
	if n in ["trudat", "guongup", "dongcui", "bepnui"] and arena.fighting and arena.v8.co():      # dang lam viec thi viec tu ve
		return
	if n == "chotda":
		if arena.fighting and arena.v10.co():
			return
		if st["met"].has("Trầm Hương"):
			n = "chotvo"
	if n.begins_with("bh_") and bht_canh.vat(c, n, Vector2(q[1], q[2]), Color(1, 1, 1, 0.45 if hide else 1.0)):
		return
	if canh.cay(c, n, Vector2(q[1], q[2]), Color(1, 1, 1, 0.45 if hide else 1.0)):
		return
	art.draw(c, n, Vector2(q[1], q[2]), 0, 0, false, false, 1.0, Color(1, 1, 1, 0.45 if hide else 1.0))

func shadow(c: CanvasItem, p: Vector2, k := 1.0) -> void:
	var s: Dictionary = art.spr["bong"]
	c.draw_texture_rect(s["tex"], Rect2(p - Vector2(10, 5) * k, Vector2(20, 10) * k), false)

func beast(c: CanvasItem, id: String, p: Vector2, t: float, left := false, k := 1.0, row := 0) -> void:
	shadow(c, p + Vector2(0, 8), k)
	art.draw(c, id, p + Vector2(0, 10), int(t * 4.0), row, left, false, k)

# ra khoi ban do: tra ve true neu da sang ban do khac
func _exits() -> void:
	for x in maps[room]["exits"]:
		var q: Array = x["rect"]
		if not Rect2(q[0], q[1], q[2], q[3]).grow(4).has_point(arena.hero["pos"]):
			continue
		busy = true
		var no := ""
		if training:
			no = "Đang ở phòng tập."
		elif x["to"] == "rung" and st["stage"] < 4:
			no = "Chưa. Còn bà ở nhà."
		elif x["to"] == "troi" and st["stage"] < 7:
			no = "Lên tay không thì trời chẳng thèm nghe. Rủ đủ bạn đã."
		elif x["to"] == "lang" and st["stage"] < 8:
			no = "Trời chưa mưa, đi đâu cũng khát. Kiện Trời xong đã."
		elif st["stage"] < TOI.get(x["to"], 0):
			no = {"dam": "Để đứa bé với cả làng thế này mà đi thì không đành.", "dao": "Đê chưa vững. Giúp ông giữ đê đã.", "loa": "Nghe nói ngoài đảo có người thạo con nước. Ra đó hỏi đã.",
				"doi": "Dưới kia gió hú như ai gọi. Lo cho xong Loa Thành đã.", "xom": "Bò của người ta lạc hết trên đồi, bỏ đi sao được.", "goc": "Rừng ấy có miếu, người trong xóm dặn đừng vào. Hỏi cho rõ đã.", "hang": "Hang sâu, không biết có gì trong đó. Chưa có việc thì đừng vào.",
				"duong": "Lên phía ấy là đất đền miếu. Việc ở xóm chưa xong, đi thì áy náy.", "songto": "Ngồi uống với bà chủ quán bát nước đã. Người ta gọi mà.", "dongco": "Sông còn kêu dưới kia. Xuống sông xem đã.", "coso": "Giặc rào kín đường vào làng. Một mình không lọt được.",
				"muong": "Lên đấy là đất Mường. Đưa ngài về làng đã rồi tính.", "sapden": "Nghe tiếng mo vọng ra từ giữa bản. Ngồi nghe đã.", "aobaom": "Đăm Săn đi về phía nhà Mặt Trời một mình. Không bỏ người ta lại được.", "chudong": "Bên ao đang thi đào. Bà cụ vẫy mình kia kìa.",
				"congmay": "Thân cây bắc thẳng lên mây thế kia… Nghỉ một đêm cho lại sức rồi hãy leo.", "dongnang": "Lò còn nguội mà bỏ đi thì vết nứt trên kia ai vá. Giúp bà ấy đã.", "bienbac": "Có người đang chạy giữa đồng, môi nứt cả ra. Đưa cho ông ấy ngụm nước đã.",
				"batchu": "Con chim kia vẫn bay đi bay lại một mình. Ngồi với nó một lúc đã.",
				"benngan": "Núi còn đang rung mà bỏ đi thì ai đỡ. Xong chuyện cột trời đã.", "chanthanh": "Hai đứa bé ngồi trong quang vẫn ngóng sang sông. Giúp nhà họ gặp nhau đã.",
				"bentrang": "Chị ấy ôm áo rét đi một mình dưới chân thành. Đi cùng chị một đoạn đã.", "tayho": "Ông lão ngồi trước năm phiến đá, tay giơ lên rồi lại thôi. Ngồi nghe ông ấy đã.",
				"chuadem": "Lối ấy đi trong đêm, chưa biết có gì. Chuyện bên hồ xong đã.", "truongthi": "Chị cầm đèn còn đứng đợi trước chùa. Bỏ đi thì chị ấy lại đợi tiếp.",
				"nuilao": "Trong trường thi còn quỷ trà trộn. Để ông râu xồm khám một mình thì oan người ta mất.", "trangvuong": "Anh gánh củi mới được hai chuyến. Gánh cho xong với anh ấy đã.",
				"benden": "Trong sân còn có kẻ mang mặt bà. Quay lưng đi lúc này sao được.", "damsen": "Ngoài khơi còn thuyền chưa về. Đèn đang cần người cầm.", "nuida": "Cậu bé kia còn chưa có chân mà đi. Đóng cho xong cái thân đã.",
				"vuondao": "Hứa nghe con khỉ kể hết rồi. Bỏ giữa chừng thì nó lại bị đè thêm năm trăm năm.", "dinhvo": "Còn thiếu một mảnh. Về tay không thì bà lại bảo: thôi, đi ngủ."}[x["to"]]
		if no != "":
			tu.dung()
			arena.hero["pos"] = Vector2(x["back"][0], x["back"][1])
			await noi("KHÔI", no)
		else:
			await travel(x["to"], Vector2(x["at"][0], x["at"][1]))
		busy = false
		return

func travel(to: String, at: Vector2) -> void:
	var t := create_tween()
	t.tween_property(fade, "modulate:a", 1.0, 0.18)
	await t.finished
	if to == "dong" and st["stage"] == 4:
		st["stage"] = 5
	enter(to, at)
	_save()
	t = create_tween()
	t.tween_property(fade, "modulate:a", 0.0, 0.25)
	await t.finished

func _packs() -> void:
	for q in cho_ve.duplicate():      # Phieu Luu: quai quay lai de san tiep, nhung khong hien ngay truoc mat
		if clock > q[1] and Vector2(q[0]["pos"][0], q[0]["pos"][1]).distance_to(arena.hero["pos"]) > 170.0:
			cho_ve.erase(q)
			packs.append(q[0])
	if clock < yen_den:
		return
	for p in packs:
		if st["stage"] < p.get("min", 0):
			continue
		if Vector2(p["pos"][0], p["pos"][1]).distance_to(arena.hero["pos"]) < 62.0:
			packs.erase(p)
			busy = true
			var s: Array = maps[room]["start"]
			_chot()
			chot_song = true
			loot_kind = "bay"
			var won := await fight(p["waves"])
			loot_kind = "truyen"
			if not won:
				arena.hero["pos"] = Vector2(s[0], s[1])
				packs.append(p)
			elif pl.bat() or tu.san or arena.v9.o() or cr.san_day() != "":
				cho_ve.append([p, clock + 14.0])
			busy = false
			_tha()
			return

func _thing(id: String, n: String, pos: Vector2, look: String) -> void:
	things.append({"id": id, "name": n, "pos": pos, "look": look})

func recruited() -> int:
	return HELPERS.filter(func(k: String) -> bool: return st["party"].has(k) or st["call"].has(k)).size()

func _update_goal() -> void:
	var g := ""
	match int(st["stage"]):
		0: g = "Nói chuyện với bà Lả"
		1: g = "Ra suối xem con chim nói gì"
		2: g = "Nhặt mảnh đá vừa rơi trong vườn"
		3: g = "Đem mảnh đá cho bà Lả"
		4: g = "Xuống núi, qua Rừng Tre" if room != "dong" else "Hỏi con Cóc"
		5: g = "Hỏi con Cóc đang đeo tay nải"
		6: g = "Rủ bạn đi kiện Trời: %d/4" % recruited()
		7: g = "Đi lên phía bắc, tới Cổng Trời" if room != "troi" else "Tới trước Cửa Trời"
		8: g = "Sang Làng Gióng ở phía đông" if room != "lang" else "Hỏi chuyện mẹ Gióng"
		9: g = "Gom cơm năm nhà: %d/5" % st["com"].size()
		10: g = "Đem cơm về cho mẹ Gióng"
		11: g = "Đưa xe sắt tới lò rèn"
		12: g = "Sang Bến Đầm ở phía đông" if room != "dam" else "Gặp người đang đắp đê"
		13: g = "Xuống bến, lên thuyền ra Đảo Dưa" if room != "dao" else "Gặp Mai An Tiêm"
		14: g = "Đi lên phía bắc Bến Đầm, tới Loa Thành" if room != "loa" else "Theo ba vòng thành vào giữa, gặp An Dương Vương"
		15: g = "Hỏi chuyện Mỵ Châu trong thành"
		16: g = "Xuống Đồi Gió, phía nam Đồng Hạn" if room != "doi" else "Hỏi chuyện Sọ Dừa trên đồi"
		17: g = "Sang Xóm Bếp ở phía tây Đồi Gió" if room != "xom" else "Hỏi chuyện cô Tấm bên giếng"
		18: g = "Nghe Lý Thông nhờ việc gì" if room == "xom" else "Về Xóm Bếp gặp Lý Thông"
		19: g = "Vào rừng Gốc Đa ở phía tây Xóm Bếp" if room != "goc" else "Gặp Thạch Sanh ở túp lều dưới gốc đa"
		20: g = "Tới trước cửa miếu, canh đêm nay" if room == "goc" else "Về Gốc Đa, ra cửa miếu"
		21: g = "Theo vết máu tới Hang Đại Bàng, phía tây Gốc Đa" if room != "hang" else "Gặp Thạch Sanh trong hang"
		22: g = "Về Xóm Bếp hỏi Lý Thông cho ra lẽ" if room != "xom" else "Hỏi Lý Thông trước mặt cả xóm"
		23: g = "Lên phía bắc Rừng Tre, tới Quán Bên Đường" if room != "duong" else "Vào quán, hỏi chuyện bà chủ"
		24: g = "Xuống Sông Tô, phía đông quán" if room != "songto" else "Ra bãi cạn, gặp thần sông Tô"
		25: g = "Lên Núi Trống, phía tây quán" if room != "dongco" else "Gặp Thần Đồng Cổ bên trống đồng"
		26: g = "Về Quán Bên Đường, có người cưỡi ngựa hỏi thăm" if room != "duong" else "Gặp người cưỡi ngựa ở phía bắc quán"
		27: g = "Ra phía tây đình Cổ Sở, lên Bản Mường" if room != "muong" else "Ngồi nghe Ông Thu Tha bên bếp lửa"
		28: g = "Sang Rừng Sáp Đen, phía tây Bản Mường" if room != "sapden" else "Tới Nhà Mặt Trời ở cuối rừng, gặp Đăm Săn"
		29: g = "Xuống Ao Bà Om, phía nam Rừng Sáp Đen" if room != "aobaom" else "Hỏi Bà Om chuyện thi đào ao"
		30: g = "Xuống Đồi Chu Đồng, phía nam ao" if room != "chudong" else "Gặp Dịt Dàng dưới gốc cây đồng"
		31: g = "Ngồi nghỉ bên bếp lửa trại ở chân Đồi Chu Đồng"
		32: g = "Theo thân cây đổ ở phía đông Đồi Chu Đồng, lên Cổng Mây" if room != "congmay" else "Gặp Nữ Oa bên lò luyện đá"
		33: g = "Sang Đồng Đuổi Nắng, phía đông Cổng Mây" if room != "dongnang" else "Gặp người đang chạy theo mặt trời"
		34: g = "Qua rừng đào, ra Bờ Biển Đông" if room != "bienbac" else "Hỏi con chim đang tha đá trên bãi"
		35: g = "Tới Núi Bất Chu, phía nam bờ biển" if room != "batchu" else "Gặp Đại Vũ bên bầu nước đầu nguồn"
		36: g = "Tới chân Núi Bất Chu, gặp Cộng Công" if room == "batchu" else "Về Núi Bất Chu, có người đang húc cột trời"
		37: g = "Ra lối phía đông Núi Bất Chu, tới Bến Sông Ngân" if room != "benngan" else "Hỏi chuyện người gánh hai đứa nhỏ bên sông"
		38: g = "Tới Chân Trường Thành, phía đông Bến Sông Ngân" if room != "chanthanh" else "Gặp người đàn bà ôm áo rét dưới chân thành"
		39: g = "Sang Bến Đò Trăng, phía đông Trường Thành" if room != "bentrang" else "Gặp ông lão ngồi trước năm phiến đá"
		40: g = "Tới Tây Hồ, phía đông Bến Đò Trăng" if room != "tayho" else "Gặp cô áo trắng bên cầu gãy"
		41: g = "Tới trước cửa Tháp Lôi Phong" if room == "tayho" else "Về Tây Hồ, tháp đang đòi người"
		42: g = "Theo lối phía nam Tây Hồ, tới Chùa Đêm" if room != "chuadem" else "Gặp người cầm đèn lồng trước chùa"
		43: g = "Sang Trường Thi Cũ, phía đông Chùa Đêm" if room != "truongthi" else "Gặp ông râu xồm giữa sân thi"
		44: g = "Tới Núi Lao, phía đông Trường Thi" if room != "nuilao" else "Gặp anh gánh củi dưới chân dốc"
		45: g = "Sang Trang Họ Vương, phía đông Núi Lao" if room != "trangvuong" else "Gặp chàng thư sinh trước nhà"
		46: g = "Ra sân đá nhà họ Vương, gặp người đẹp" if room == "trangvuong" else "Về Trang Họ Vương, có kẻ đang vẽ mặt"
		47: g = "Theo lối phía đông Trang Họ Vương, tới Bến Đèn" if room != "benden" else "Gặp cô gái cầm đèn bên bãi cát"
		48: g = "Sang Đầm Sen, phía đông Bến Đèn" if room != "damsen" else "Nói chuyện với cậu bé trong suốt giữa đầm"
		49: g = "Tới Ngũ Hành Sơn, phía đông Đầm Sen" if room != "nuida" else "Gặp con khỉ bị đè dưới núi"
		50: g = "Sang Vườn Đào, phía đông Ngũ Hành Sơn" if room != "vuondao" else "Gặp bà áo vàng ngồi bên bàn đá"
		51: g = "Vào quán lá ở Vườn Đào, hỏi ông nấu kê"
		52: g = "Về Đỉnh Mù, theo lối phía đông Vườn Đào" if room != "dinhvo" else "Tới bên bếp lửa"
		53: g = "Đã kết truyện. Đã kể %d chuyện, còn bạn chưa rủ: %d" % [t9.dem_chuyen(), left_side().size()] if arena.v9.tong_dau() > 0 or not pl.bat() and left_side().size() > 0 else "Đã kết truyện. Cổng Săn Thần giờ có boss dữ hơn, rơi Lõi Thần"
	if training:
		g = "Phòng tập: đánh hết các đợt"
	if pl.bat() and pl.BOSS.has(int(st["stage"])):
		g += "  ·  Sức mạnh %d/%d" % [pl.suc(), pl.BOSS[int(st["stage"])][1]]
	goal = "Mục tiêu: " + g
	arena.v9.nhip()

func _near() -> Dictionary:
	var best := {}
	var d := 30.0
	for t in things:
		if t["look"] == "ruong_mo":
			continue
		var x: float = Vector2(arena.hero["pos"]).distance_to(t["pos"])
		if x < d:
			d = x
			best = t
	return best

func _down(a: Key, b: Key) -> float:
	return float(Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b))

func _nhac_hinh() -> void:
	if auto or hinh_nhe or cham_nhac or room == "":
		return
	cham_dem = cham_dem + 1.0 if Engine.get_frames_per_second() < 28.0 else 0.0
	if cham_dem > 8.0 * maxf(12.0, Engine.get_frames_per_second()):
		cham_nhac = true
		notice = ["Máy vẽ hơi chậm. Vào Cài đặt, bật Hình nhẹ sẽ mượt hơn.", 6.0]

func _process(dt: float) -> void:
	clock += dt
	_nhac_hinh()
	Engine.time_scale = tien.nhip()
	tien.xep()
	for t in toasts.duplicate():
		t["t"] -= dt
		if t["t"] <= 0.0:
			toasts.erase(t)
	for t in nang.drops.duplicate():
		t["t"] -= dt
		if t["t"] <= 0.0:
			nang.drops.erase(t)
	if overlay == null:
		rot.buoc(minf(dt, 0.05))
	var play: bool = room != "" and overlay == null and not dlg.visible and not arena.hoi
	hud.visible = play
	nut_dung.visible = room != "" and overlay == null and not play and not auto and fade.modulate.a < 0.05
	hud_goal.text = ""
	hud_hint.text = ""
	bht.nhip()
	if overlay == null and bht.o():
		bht_canh.nhip(minf(dt, 0.1))
	if play and (arena.fighting or not busy):
		if bot:
			_bot()
		else:
			arena.move = Vector2(_down(KEY_D, KEY_RIGHT) - _down(KEY_A, KEY_LEFT), _down(KEY_S, KEY_DOWN) - _down(KEY_W, KEY_UP)) + hud.stick
			arena.hold_atk = Input.is_physical_key_pressed(KEY_J) or hud.holding("danh")
			tien.tick(minf(dt, 0.05))
			tu.lai(minf(dt, 0.05))
		notice[1] = maxf(0.0, notice[1] - dt)
		troi.tick(minf(dt, 0.05))
		arena.step(minf(dt, 0.05) * (0.3 if lop.cham > 0.0 else 1.0))
		if not arena.fighting and not busy:
			_packs()
			if not busy:
				_exits()
	if room != "":
		cam = cam.lerp(_cam_goal(), 1.0 - exp(-9.0 * dt))
		var jolt := Vector2(randf_range(-2, 2), randf_range(-2, 2)) if arena.shake > 0.0 and shake_on else Vector2.ZERO
		position = -(cam + jolt).round()
	else:
		position = Vector2.ZERO
	arena.v9.nhip()
	if room != "" and not busy and not arena.fighting and overlay == null:
		capdo.xet_truyen()
	_tu_luu(dt)
	hud.queue_redraw()
	arena.queue_redraw()
	queue_redraw()

func draw_thing(c: CanvasItem, t: Dictionary) -> void:
	if t["id"] in ["congsan", "pbcho"] or t["id"].begins_with("sanboss"):
		arena.v9.ve_san.vat(arena.v9, t)
		return
	var p: Vector2 = t["pos"]
	var n: String = t["look"]
	if t["id"] == "bimat":
		pl.ve_bimat(c, p)
		return
	if cr.ve(c, t):
		return
	if n.begins_with("ruong"):
		shadow(c, p + Vector2(0, 9), 1.1)
		art.draw(c, n, p + Vector2(0, 12))
		if n == "ruong_mo":
			return
	elif n == "manh":
		art.draw(c, n, p + Vector2(0, 6 + sin(clock * 4.0) * 2.0))
		c.draw_arc(p, 12.0 + sin(clock * 4.0) * 3.0, 0, TAU, 24, Color(0.7, 1, 0.85, 0.5), 1.5)
	elif n != "" and art.spr[n]["rows"] > 1:
		var d: Vector2 = Vector2(arena.hero["pos"]) - p
		var near := d.length() < 60.0
		var row := 1 if near and absf(d.x) > absf(d.y) else (2 if near and d.y < 0.0 else 0)
		shadow(c, p + Vector2(0, 9), 0.9)
		canh.tho(c, n, p + Vector2(0, 11), row, d.x < 0.0 and row == 1)
	elif n != "":
		beast(c, n, p, clock * 0.5)
	elif t["id"] == "trai":
		for i in 4:
			arena.hu.spr("lua", p + Vector2((i - 1.5) * 5.0, 6.0 - fmod(clock * 22.0 + i * 6.0, 16.0)), 0.0, 1.8)
	if arena.fighting:
		return
	var near2: bool = Vector2(arena.hero["pos"]).distance_to(p) < 30.0
	var w := font.get_string_size(t["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	var up := maxf(0.0, art.spr[n]["h"] - 34.0) if n != "" else 0.0
	var at := p + Vector2(-w / 2, -22 - up)
	c.draw_string_outline(font, at, t["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 4, Color("#1d1a26"))
	c.draw_string(font, at, t["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#ffe14d") if near2 else Color.WHITE)
	if _wanted(t["id"]):
		c.draw_string_outline(font, p + Vector2(-2, -32 - up + sin(clock * 5.0) * 2.0), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 5, Color("#1d1a26"))
		c.draw_string(font, p + Vector2(-2, -32 - up + sin(clock * 5.0) * 2.0), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#ffd23f"))

# nguoi dang giu buoc tiep theo cua cot truyen
func _wanted(id: String) -> bool:
	if id.begins_with("cr"):
		return cr.can_goi(id)
	match int(st["stage"]):
		0, 3: return id == "ba"
		1: return id == "suoi"
		2: return id == "manh"
		5: return id == "coc"
		6: return id in HELPERS
		7: return id == "troi"
		8, 10: return id == "me"
		9: return id.begins_with("com")
		11: return id == "xe"
		12: return id == "son"
		13: return id == "tiem"
		14: return id == "vua"
		15: return id == "my"
		16: return id == "so"
		17: return id == "tam"
		18, 22: return id == "lythong"
		19, 21: return id == "sanh"
		20: return id == "mieu"
		23: return id == "hanh"
		24: return id == "tolich"
		25: return id == "thandc"
		26: return id == "phuc"
		27: return id == "thuta"
		28: return id == "damsan"
		29: return id == "om"
		30: return id == "dit"
		31: return id == "trai"
		32: return id == "nuoa"
		33: return id == "khoaphu"
		34: return id == "tinhve"
		35: return id == "daivu"
		36: return id == "congc"
		37: return id == "nguulang"
		38: return id == "manhkh"
		39: return id == "banha"
		40: return id == "bachxa"
		41: return id == "thap"
		42: return id == "thien"
		43: return id == "chungquy"
		44: return id == "vuongthat"
		45: return id == "vuongsinh"
		46: return id == "hoabi"
		47: return id == "mato"
		48: return id == "natra"
		49: return id == "ngokhong"
		50: return id == "vuongmau"
		51: return id == "dongtan"
		52: return id == "laodo"
	return false

func left_side() -> Array:
	return (["lieu", "chu", "tan", "su", "ly"] + (["khoai", "vong", "cuoi"] if st["stage"] >= 23 else []) + (["nuong", "mye"] if st["stage"] >= 27 else []) + (["ailac", "tho", "dnoi"] if st["stage"] >= 32 else []) + (["banco", "haunghe", "hinhthien"] if st["stage"] >= 37 else []) + (["moclan", "truongchi", "chucanh"] if st["stage"] >= 42 else []) + (["thanhdanh", "duoinien"] if st["stage"] >= 47 else []) + (["khuongtn", "tramhuong", "thietquai"] if st["stage"] >= 53 else [])).filter(func(k: String) -> bool: return not st["party"].has(k) and not st["call"].has(k))

func _draw() -> void:
	if room == "":
		return
	draw_texture(_ground, Vector2.ZERO)
	if room == "chudong" and st["stage"] >= 31:      # than cay do bac len may
		art.draw(self, "thancay", Vector2(1040, 340))
	nang.ve_duong(self)
	for x in maps[room]["exits"]:
		var q: Array = x["rect"]
		var p := Vector2(q[0] + q[2] / 2.0, q[1] + q[3] / 2.0)
		var w := font.get_string_size(x["label"], HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		var at := Vector2(clampf(p.x - w / 2.0, 6, maps[room]["w"] - w - 6), clampf(p.y, 24, maps[room]["h"] - 8))
		draw_string_outline(font, at, x["label"], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, 4, Color("#1d1a26"))
		draw_string(font, at, x["label"], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#ffe9a8"))
	if not arena.fighting:
		for k in packs:
			if st["stage"] < k.get("min", 0):
				continue
			var i := 0
			for f in k["waves"][0]:
				var p := Vector2(k["pos"][0], k["pos"][1]) + Vector2(cos(clock * 0.7 + i * 2.4), sin(clock * 0.9 + i * 2.4)) * 20.0
				shadow(self, p + Vector2(0, 6))
				art.draw(self, f, p + Vector2(0, 9), int(clock * 4.0) + i)
				i += 1

# ---------- cot truyen ----------
func _interact() -> void:
	var t := _near()
	if t.is_empty():
		return
	busy = true
	tien.bo = false
	_chot()
	await _talk(t["id"])
	busy = false
	_tha()
	tien.ghi_da()
	tien.noi_xong()

func _stage(n: int) -> void:
	if n > int(st["stage"]):
		lop.hien("xong_viec", arena.hero["pos"], 1.1)
	var cu := int(st["stage"])
	st["stage"] = n
	enter(room, arena.hero["pos"])
	gon.bao_mo(cu, n)
	_save()

func _talk(id: String) -> void:
	var s: int = st["stage"]
	if id.begins_with("ruong"):
		_chest(id)
		return
	thoai.xoa()
	if id == "bimat":
		pl.dao()
		return
	if id == "pbcho":                  # toi gan la tu vao tran
		return
	if id == "congsan" or id.begins_with("sanboss"):
		await arena.v9.noi_vat(id)
		return
	if id.begins_with("bht_"):
		bht.noi_vat(id)
		return
	if id.begins_with("cr_") or id.begins_with("crv_"):
		await cr.noi_vat(id)
		return
	if id.begins_with("ai_"):
		await nang.vao_ai(id.substr(3))
		return
	if id in t9.NGUOI:
		await t9.chay(id)
		return
	match id:
		"xac": await noi("", "Người ăn mày nằm co như đang ngủ. Tay vẫn ôm cái bát mẻ.")
		"ba":
			kho.ba_goi()
			if room == "dinhvo":
				await noi("BÀ LẢ", "Ngồi xuống đi. Bà không đi đâu cả." if s < 53 else "Đói chưa? Cơm lam đấy. Ăn rồi kể bà nghe hôm nay đi tới đâu.")
			elif s == 0:
				await noi("BÀ LẢ", "Ngày xưa trời thấp, giã gạo chày chạm mây. Thế rồi có một ông…", "Ngày xưa trời thấp, giã gạo chày chạm mây… Thôi, đi ngủ.")
				await say("KHÔI", "Rồi sao nữa bà?")
				await say("BÀ LẢ", "Rồi đi ngủ.")
				var c := await choose(["Mai bà kể nốt nhé.", "Cháu xuống núi hỏi người khác."])
				await noi("BÀ LẢ", "Ừ, mai." if c == 0 else "(đánh rơi bát) Ai dạy mày nói thế?")
				await noi("BÀ LẢ", "Mà khoan. Đi đâu cũng phải biết giữ thân. Mày nhìn con gà chọi nhà mình chưa?", "Đi đâu cũng phải biết giữ thân. Học con gà chọi nhà mình này.")
				await say("BÀ LẢ", "Nó bé hơn con kia nửa cân mà chưa thua trận nào. Nó không đứng im cho người ta đá.")
				await learn("hoa")
				await noi("BÀ LẢ", "Con sáo đá ngoài suối lại kêu gì đấy. Ra xem.")
				_stage(1)
			elif s == 3:
				await say("BÀ LẢ", "(đứng rất lâu nhìn mảnh đá) Nó nhận mày rồi.")
				await noi("BÀ LẢ", "Đây mới là mẩu vụn thôi, gọi là Đá Mồi. Gùi này của người vá trời lần trước để lại. Bỏ đủ chín mảnh lớn thì trời lành.", "Đá Mồi đấy. Bỏ đủ chín mảnh lớn vào gùi thì trời lành.")
				await noi("BÀ LẢ", "Dọc đường, con gì khựng lại, chữ bay quanh người, thì nó là chuyện bị kể dở. Đừng vội chém. Lại gần, đứng yên mà kể nốt cho nó.", "Con gì khựng lại, chữ bay quanh người: lại gần, đứng yên mà kể nốt cho nó.")
				await say("KHÔI", "Sao bà có?")
				await say("BÀ LẢ", "Chuyện dài. Một nửa thôi: đừng nghe ai kể đến hết chuyện của chính mày.")
				await say("KHÔI", "Cháu đi rồi về.")
				await say("MỎ VÀNG", "Đi rồi về! Đi rồi về!")
				_stage(4)
			else:
				await noi("BÀ LẢ", "Cơm lam trong gùi. Ăn đi rồi hãy nghĩ chuyện vá trời.")
		"chim":
			await noi("MỎ VÀNG", "Ai dạy mày! Ai dạy mày!" if s <= 1 else "Một nửa thôi! Một nửa thôi!")
		"suoi":
			if s == 1:
				await say("KHÔI", "Nước trong thế này mà con chim cứ kêu ầm lên.")
				await noi("", "Một tiếng như nứa tách. Vệt đen chạy ngang trời.")
				_stage(2)
				await noi("", "Chín đốm sáng rơi về chín phía. Một mẩu vụn rơi ngay trong vườn.")
			else:
				await noi("KHÔI", "Cá trốn hết dưới đá rồi.")
		"manh":
			await say("KHÔI", "Ấm như người…")
			await noi("", "Đá trong vườn lăn lại, chồm lên chắn đường!")
			var won: bool = await fight([["dalan"], ["dacon", "dacon", "dacon"]])
			if won:
				await say("KHÔI", "Đá cũng biết giữ của.")
				_stage(3)
		"gia":
			if room == "rung" and not st["vo"].has("moc"):
				await say("CỤ GIÀ", "Cầm cái rìu mà đòi đi xa. Rìu ngắn, đường thì dài.")
				await noi("CỤ GIÀ", "Lấy đoạn tre kia. Đầu to nắm chắc, đầu nhỏ đưa ra. Đâm cho thẳng như so đôi đũa.", "Cầm đoạn tre kia. Đâm cho thẳng như so đôi đũa.")
				await learn("moc")
			elif room == "rung":
				await say("CỤ GIÀ", "Măng năm nay đắng. Dưới đồng ba năm không mưa rồi.")
				await noi("CỤ GIÀ", "Đi đường này đá hay lăn lắm. Nó lấy đà thì né ngang, đừng lùi.")
			else:
				await noi("CỤ GIÀ", "Đứa bé nhà kia ba tuổi chưa nói câu nào. Hôm nay nghe mõ sứ giả, nó ngồi dậy.")
		"chai":
			if room == "dong":
				await noi("BÁC CHÀI", "Sông cạn thì tao cầm chèo làm gì. Con Cóc kia đòi kiện Trời, mày nghe nó xem.", "Con Cóc kia đòi kiện Trời, mày nghe nó xem.")
				if not st["vo"].has("thuy"):
					await noi("BÁC CHÀI", "Rảnh quá, tao dạy mày cái này. Nước xiết thì đừng chống, xoay thuyền theo nó.", "Tao dạy cái này: nước xiết thì đừng chống, xoay theo nó.")
					await learn("thuy")
			else:
				await noi("BÁC CHÀI", "Nước về rồi! Mưa đêm qua to bằng ba năm gộp lại.")
		"me":
			await _me(s)
		"ren":
			await noi("BÁC THỢ RÈN", "Sắt thì có, người đánh xe thì không. Giặc phục ngoài đường kia kìa.")
			if not st["vo"].has("kim"):
				await noi("BÁC THỢ RÈN", "Cầm thử thanh đao này. Trên sống tao khắc bốn con: rồng, lân, rùa, phượng. Mỗi con một nhát.", "Cầm thử thanh đao này. Bốn con khắc trên sống, mỗi con một nhát.")
				await learn("kim")
		"mua":
			await noi("THẦN MƯA", "Ta ghi sổ rồi: Cóc nghiến răng là mưa.")
		"coc":
			if s == 5:
				await say("CÓC", "Tránh ra. Đi kiện.")
				await say("KHÔI", "Kiện ai?")
				await say("CÓC", "Trời. Ba năm không giọt nào.")
				await say("KHÔI", "Một mình à?")
				await noi("CÓC", "Đang một mình. Rủ thêm cua, ong, gấu, cọp đi, rồi tao tính.", "Ba năm không mưa, tao đi kiện Trời. Rủ thêm cua, ong, gấu, cọp đã.")
				await noi("", "Hơi nóng tụ lại thành quái!")
				if not await fight([["nang", "nang"], ["nang", "qua"]]):
					return
				st["met"].append("Cóc")
				join("coc")
				await say("CÓC", "Đánh được đấy. Tao đi với mày.")
				await noi("CÓC", "Mà đánh thì nhìn nhau. Mộc nuôi Hỏa, Hỏa ra Thổ, Thổ sinh Kim, Kim đọng Thủy, Thủy lại nuôi Mộc. Con nào có dấu hệ trên đầu thì tung chiêu hệ kế tiếp vào.", "Con nào có dấu hệ trên đầu thì tung chiêu hệ kế tiếp vào.")
				_stage(6)
			else:
				await noi("CÓC", "Bé thì bé, đi kiện vẫn đi.")
		"cua", "ong", "gau", "cop":
			await _helper(id)
		"troi":
			if s == 7:
				await noi("CÓC", "Trời! Mưa hay không thì bảo?")
				await say("", "Hạn Thần chặn trước cửa, hơi nóng phả ra.")
				var won: bool = await fight([["han"]])
				if not won:
					return
				await say("THẦN MƯA", "Ơ, còn chỗ đấy à? Ta quên.")
				await say("KHÔI", "Quên ba năm?")
				await noi("THẦN MƯA", "Trên này một lát.", "Ơ, ta quên. Trên này mới một lát thôi mà.")
				var c := await choose(["Một lát của ngài là người ta chết đói.", "Từ nay Cóc nghiến răng thì ngài mưa."])
				await noi("THẦN MƯA", "Được, ta mưa đúng hẹn." if c == 0 else "Được. Nghe tiếng nó là ta đổ nước.")
				await noi("", "Khôi nhặt được Mảnh Đất. Đường sang Làng Gióng ở phía đông đã mở.")
				_stage(8)
		_:
			await _ch2(id)

# man toi di roi sang lai, dung cho ngay lap o lang Phu Dong
func _dim() -> void:
	for a in [1.0, 0.0]:
		var t := create_tween()
		t.tween_property(fade, "modulate:a", a, 0.18 if st.get("che", "") == "pl" else 0.35)
		await t.finished

func _me(s: int) -> void:
	if s == 8:
		await say("", "Sứ giả gõ mõ qua ngõ: Ai đánh được giặc thì ra giúp nước!")
		await say("ĐỨA BÉ", "Mẹ.")
		await _dim()
		await say("", "Trời tối sập. Rồi lại sáng. Sứ giả lại gõ mõ qua ngõ.")
		await say("ĐỨA BÉ", "Mẹ.")
		await noi("MẸ GIÓNG", "Sáng nào con tôi cũng nói câu đầu tiên. Không bao giờ nói được câu thứ hai.", "Con tôi thiếu cơm mới lớn được. Cháu gom giúp năm nhà nhé.")
		await say("KHÔI", "Nó thiếu gì hả bác?")
		await say("MẸ GIÓNG", "Thiếu cơm. Cả làng góp mới đủ, mà ngày chưa kịp góp đã hết.")
		await say("KHÔI", "Để cháu chạy. Năm nhà thì cháu chạy năm nhà.")
		_stage(9)
	elif s == 9:
		await noi("MẸ GIÓNG", "Còn %d nhà nữa thôi cháu." % (5 - st["com"].size()))
	elif s == 10:
		await say("", "Bảy nong cơm, ba nong cà. Đứa bé ăn một hơi. Mặt trời đứng lại, không tối nữa.")
		await say("GIÓNG", "Mẹ mời sứ giả vào đây.")
		await say("MẸ GIÓNG", "(vừa cười vừa khóc) Câu thứ hai.")
		await noi("GIÓNG", "Con cần ngựa sắt, roi sắt, giáp sắt. Sắt ở trên xe kia, giặc phục dọc đường.", "Con cần sắt đánh giặc. Sắt trên xe kia, giặc phục dọc đường.")
		await say("KHÔI", "Tớ đẩy xe cho.")
		_stage(11)
	elif s == 11:
		await noi("MẸ GIÓNG", "Xe sắt đỗ trước ngõ. Đưa nó tới lò rèn giúp tôi.")
	else:
		await noi("MẸ GIÓNG", "Nó đi mà không ngoái lại. Tôi mừng. Ngoái lại thì tôi giữ mất.")

# them mot nguoi vao doan, noi ro nguoi do di theo hay vao danh sach
func _welcome(id: String) -> void:
	var n: String = arena.FRIENDS[id]["name"]
	if not st["met"].has(n):
		st["met"].append(n)
	var follows := join(id)
	await noi("", "%s %s. Chiêu gọi: %s." % [n, "đi theo Khôi" if follows else "vào danh sách gọi giúp đỡ (bấm T)", arena.FRIENDS[id]["call"]])

func _next(id: String, n: int) -> void:
	await _welcome(id)
	_stage(n if n > 0 else int(st["stage"]))

func _hide(id: String) -> void:
	things = things.filter(func(t: Dictionary) -> bool: return t["id"] != id)

func _ch2(id: String) -> void:
	var s: int = st["stage"]
	if id.begins_with("com"):
		var c := {"com1": ["BÀ NĂM", "Nhà còn nồi cơm này thôi. Đem đi, nó lớn thì làng còn."], "com2": ["ANH GÁNH CỎ", "Khoan! Đêm nào ma trơi cũng rình nồi cơm nhà tôi."], "com3": ["CHỊ DỆT", "Cơm với tấm vải. Lớn thế thì áo nào mặc vừa."],
			"com4": ["ÔNG MÕ", "Tôi gõ mõ cả đời, chưa thấy ai đáp. Mà cẩn thận, có đốm lửa xanh theo sau cậu."], "com5": ["CÔ BÁN CÀ", "Ba nong cà. Ăn mặn cho có sức."]}
		await noi(c[id][0], c[id][1])
		if id in ["com2", "com4"]:
			if not await fight([["matroi", "matroi"]] if id == "com2" else [["matroi", "matroi"], ["matroi", "matroi", "matroi"]]):
				return
			await say("KHÔI", "Nó mờ thế mà lúc sắp phun lửa lại hiện rõ. Chém lúc ấy là trúng.")
		st["com"].append(id)
		_stage(10 if st["com"].size() == 5 else 9)
		return
	match id:
		"xe":
			await say("KHÔI", "Nặng thế. Tớ đi cạnh, bánh lăn. Tớ bỏ đi, bánh đứng.")
			await noi("", "Lính Ân cầm khiên: đánh trước mặt bị đỡ. Vòng ra sau lưng, hoặc đợi nó đánh xong mà chém.", "Lính cầm khiên: vòng ra sau lưng mà chém.")
			_hide("xe")
			if not await fight([["linhan", "matroi"], ["linhan", "linhan"], ["linhan", "matroi", "linhan"]], {"kind": "hotong", "ten": "Đưa xe sắt tới lò rèn", "hinh": "xe", "pos": spot("xe"), "b": spot("lo"), "hp": 170.0, "max": 170.0}):
				enter(room, arena.hero["pos"])
				return
			await noi("BÁC THỢ RÈN", "Đủ sắt rồi! Cả làng kéo bễ!")
			await say("", "Đứa bé vươn vai. Áo chật. Nhà chật. Ngựa sắt hí một tiếng, tàn lửa bay kín ngõ.")
			await noi("THÁNH GIÓNG", "Roi mà gãy thì còn tre.")
			await say("KHÔI", "Đánh xong rồi cậu về đâu?")
			await say("THÁNH GIÓNG", "Về trời. Nhưng cho cậu mượn tớ một mùa.")
			await _next("giong", 12)
		"son":
			if s < 13:
				await say("SƠN TINH", "Nước lên sớm một tháng. Trên trời ai làm thủng cái gì?")
				await say("KHÔI", "…Cháu đang đi vá.")
				await say("SƠN TINH", "Một mình?")
				await say("KHÔI", "Có con cóc.")
				await noi("SƠN TINH", "(nhìn cóc) Được đấy. Đứng đây giữ đê với ta. Ba đợt lũ.", "Nước lên sớm một tháng. Giữ đê với ta: ba đợt lũ.")
				if not await fight([["song", "song", "song"], ["song", "song", "tom"], ["tom", "song", "song", "tom"]], {"kind": "giu", "ten": "Giữ đê qua ba đợt lũ", "hinh": "ke_de", "pos": spot("de"), "hp": 170.0, "max": 170.0}):
					return
				await noi("SƠN TINH", "Nước cao bao nhiêu, đất cao bấy nhiêu. Đi, ta theo cháu tới chỗ thủng.", "Nước cao bao nhiêu, đất cao bấy nhiêu. Ta theo cháu.")
				await _next("son", 13)
		"tiem":
			await noi("MAI AN TIÊM", "Khắc tên lên dưa mà thả. Người ta vớt được mới biết còn ai ngoài này.", "Thả dưa ra biển giúp ta, để người ta biết ngoài này còn người.")
			await say("KHÔI", "Cháu khắc tên bà cháu được không?")
			await say("MAI AN TIÊM", "Được. Nhưng khắc cả tên mình nữa, không thì bà biết đường nào.")
			await noi("", "Ôm dưa ở ruộng ra bãi biển. Chỉ thả khi nước rút. Chim biển mổ trúng là rơi dưa.")
			if not await fight([["haiau", "haiau"]], {"kind": "ganh", "ten": "Thả dưa", "lay": "Ôm dưa, ra biển!", "roi": "Rơi mất dưa!", "quai": "haiau", "trieu": true, "a": spot("vuon"), "b": spot("bien"), "need": 3, "done": 0}):
				return
			await noi("MAI AN TIÊM", "Đi hết rồi. Quả nào cũng tới nơi, chỉ là không biết nơi nào.")
			await _next("tiem", maxi(s, 14))
		"vua":
			await _loa()
		"rua":
			await noi("RÙA VÀNG", "Vảy ta đã cho một lần. Lần này ta chỉ cho lời: đừng để ai canh một mình.")
		"my":
			await say("MỴ CHÂU", "Anh đi vá trời à? Vá được lòng người không?")
			await say("KHÔI", "Cháu chưa thử.")
			await say("MỴ CHÂU", "Đừng thử bằng cách giấu. Ta biết.")
			await noi("MỴ CHÂU", "Nhặt giúp ta những chiếc lông đã rắc. Đúng theo thứ tự ta đi.", "Nhặt giúp ta những chiếc lông đã rắc, đúng thứ tự ta đi.")
			await noi("", "Bóng Truy Binh đuổi sau lưng, chém không trúng. Đừng đánh, cứ chạy theo lông ngỗng.")
			var pts: Array = [Vector2(350, 330), Vector2(420, 395), Vector2(490, 310), Vector2(555, 385), Vector2(650, 330), Vector2(640, 410), Vector2(520, 440), Vector2(370, 400)]
			_hide("my")
			if not await fight([["truy", "truy"]], {"kind": "long", "ten": "Nhặt lông ngỗng", "pos": MID, "pts": pts, "done": 0}):
				enter(room, arena.hero["pos"])
				return
			await noi("MỴ CHÂU", "Đủ rồi. Giờ không ai lần theo được nữa.")
			await say("AN DƯƠNG VƯƠNG", "(đứng xa, không gọi con) …Đi đường cẩn thận.")
			await _next("my", 16)
			await noi("", "HẾT CHƯƠNG 2. Trong gùi đã có hai mảnh trời và hòn Đá Mồi. Gió từ phía nam Đồng Hạn thổi lại, có tiếng sáo.")
		"lieu":
			await say("LANG LIÊU", "Các anh đi tìm của quý, ta chỉ có thóc.")
			await say("KHÔI", "Ở núi, thóc quý nhất.")
			await noi("LANG LIÊU", "Quý thế nào cho cha hiểu?", "Ta chỉ có thóc. Quý thế nào cho cha hiểu?")
			if await choose(["Cùng gói bánh vuông, giã bánh tròn.", "Để tôi đi săn thay anh."]) == 1:
				await noi("LANG LIÊU", "Đó không phải của ta làm ra.")
				return
			await noi("LANG LIÊU", "Bánh luộc suốt đêm. Chuột đánh hơi thấy gạo rồi, giữ nồi giúp ta.", "Chuột đánh hơi thấy gạo rồi, giữ nồi bánh giúp ta.")
			if not await fight([["chuot", "chuot", "chuot"], ["chuot", "chuot", "matroi"], ["chuot", "chuot", "chuot", "chuot"]], {"kind": "giu", "ten": "Canh nồi bánh suốt đêm", "hinh": "noibanh", "pos": spot("banh"), "hp": 130.0, "max": 130.0}):
				return
			await noi("LANG LIÊU", "Vuông là đất, tròn là trời. Cha ăn, rồi cha gật.")
			await _next("lieu", 0)
		"chu":
			await say("CHỬ ĐỒNG TỬ", "Cha bảo giữ khố lại, tôi đem chôn theo cha.")
			await say("KHÔI", "Anh không tiếc à?")
			await say("CHỬ ĐỒNG TỬ", "Tiếc. Nhưng tôi ngủ được.")
			await noi("CHỬ ĐỒNG TỬ", "Có thuyền buôn sắp cập bến mà thuồng luồng rình. Cậu đi dọc bờ canh giúp tôi.", "Thuyền buôn sắp cập bến mà thuồng luồng rình. Đi dọc bờ canh giúp tôi.")
			if not await fight([["luong"], ["luong", "song"], ["luong", "luong"]], {"kind": "hotong", "ten": "Đưa thuyền buôn về bến", "hinh": "thuyen", "pos": spot("bt1"), "b": spot("bt2"), "hp": 150.0, "max": 150.0}):
				return
			await noi("CHỬ ĐỒNG TỬ", "Lần này tôi không vùi mình dưới cát nữa. Tôi đi với cậu.")
			await _next("chu", 0)
		"tda", "tcau", "tday":
			await noi({"tda": "TẢNG ĐÁ TRẮNG", "tcau": "CÂY CAU", "tday": "DÂY TRẦU"}[id], {"tda": "Anh có vợ, tôi thấy mình thừa. Tôi bỏ đi trong đêm, tới bờ suối thì ngồi xuống.", "tcau": "Sáng ra không thấy em đâu. Tôi đi tìm, gặp tảng đá thì dừng.", "tday": "Chồng tôi đi tìm em. Tôi đi tìm chồng, gặp cái cây thì ôm lấy."}[id])
			if not st["nghe"].has(id):
				st["nghe"].append(id)
				_save()
		"tan":
			await say("TÂN LANG", "Ba chúng tôi đứng cạnh nhau mà không nói được.")
			await say("KHÔI", "Sao lúc còn là người không nói?")
			await say("TÂN LANG", "Ai cũng tưởng người kia phải tự hiểu.")
			if st["nghe"].size() < 3:
				await noi("", "Hỏi chuyện tảng đá trắng, cây cau và dây trầu quanh đây rồi quay lại (%d/3)." % st["nghe"].size())
				return
			await noi("TÂN LANG", "Cậu nghe cả rồi. Ai đi trước, ai đi sau?")
			if await choose(["Người em, rồi người anh, rồi người vợ.", "Người anh, rồi người em, rồi người vợ.", "Người vợ, rồi người em, rồi người anh."]) != 0:
				await noi("", "Đá, cau, trầu cùng lặng. Nghe lại lời kể lần nữa xem.")
				return
			await noi("TÂN LANG", "Đúng thế. Giờ thì ai cũng nghe được ai.")
			await _next("tan", 0)
		"su":
			await say("SỨ VIỆT THƯỜNG", "Ta nói, người thứ nhất dịch, người thứ hai dịch nữa.")
			await say("KHÔI", "Đến nơi còn đúng ý không?")
			await noi("SỨ VIỆT THƯỜNG", "Thế mới phải mang con chim, nó khỏi dịch. Mà có kẻ săn bám theo từ sáng.", "Có kẻ săn bám theo con chim quý. Đi cùng ta một đoạn.")
			var at := spot("su") + Vector2(46, 6)
			if not await fight([["san", "san"], ["san", "san", "san"]], {"kind": "giu", "ten": "Giữ chim trĩ trắng", "hinh": "tri", "pos": at, "hp": 110.0, "max": 110.0}):
				return
			await noi("SỨ VIỆT THƯỜNG", "Chim không sợ cậu. Vậy là dịch đúng rồi.")
			await _next("su", 0)
		"ly":
			await say("LÝ ÔNG TRỌNG", "Lính nhà ai cũng ngước lên, không ai nhìn mặt.")
			await say("KHÔI", "Cháu nhìn được, nếu ngài ngồi xuống.")
			await noi("LÝ ÔNG TRỌNG", "…Lâu rồi mới có người bảo ta ngồi. Mà ngồi thì phải vật một keo đã.", "Muốn nói chuyện với ta thì vật một keo đã.")
			if not await fight([["ly"]]):
				return
			await noi("LÝ ÔNG TRỌNG", "Khá. Ta đúc tượng đứng canh ải thay ta, rồi theo cậu.")
			await _next("ly", 0)
		_:
			await _ch3(id)

# ---------- chuong 3: Bep Lua Co Tich ----------
func _ch3(id: String) -> void:
	var s: int = st["stage"]
	match id:
		"muc":
			await noi("BÁC CHĂN BÒ", "Hổ về đồi từ hôm trời thủng. Cả làng chỉ có thằng Sọ Dừa dám chăn." if s <= 16 else "Bò no rồi. Tối nào cũng nghe sáo, con nào cũng béo.")
			await say("BÁC CHĂN BÒ", "Trên mỏm đá kia có người đàn bà đứng nhìn ra biển. Bà ấy đợi thư đấy.")
		"so":
			await say("SỌ DỪA", "Người ta nhìn tôi lăn rồi cười.")
			await say("KHÔI", "Cô út có cười đâu.")
			await say("SỌ DỪA", "Cô ấy nghe sáo trước khi thấy tôi.")
			await noi("SỌ DỪA", "Có con bò cái đi chậm lắm, hổ đang rình. Cậu đi cạnh nó, tôi thổi sáo dẫn đường.", "Bò cái đi chậm, hổ đang rình. Cậu đi cạnh nó, tôi thổi sáo dẫn đường.")
			await noi("", "Đứng gần thì bò đi theo tiếng sáo. Hổ tới gần thì bò đứng lại. Đứng chắn giữa hổ và bò.")
			_hide("so")
			if not await fight([["ho"], ["ho", "ran"], ["ho", "ho"]], {"kind": "hotong", "ten": "Lùa bò về chuồng theo tiếng sáo", "hinh": "bo", "pos": spot("bo"), "b": spot("chuong"), "hp": 160.0, "max": 160.0}):
				enter(room, arena.hero["pos"])
				return
			await noi("SỌ DỪA", "Cậu có thấy lúc trăng lên tôi bước ra khỏi vỏ không?")
			if await choose(["Thấy. Nhưng tôi giữ kín cho anh.", "Thấy. Để tôi đi kể cho cả làng."]) == 1:
				await noi("SỌ DỪA", "Kể thì hai cô chị biết. Biết thì cô út khổ. Cậu nghĩ lại đi.")
				enter(room, arena.hero["pos"])
				return
			await noi("SỌ DỪA", "Đừng nhìn cái vỏ. Đi, tôi lăn theo cậu.")
			await _next("so", maxi(s, 17))
		"vong":
			await say("TÔ THỊ", "Chàng về chưa?")
			await say("KHÔI", "Cháu không biết. Dưới bờ biển có túi thư, gió thổi tung cả ra.")
			await noi("TÔ THỊ", "Ta bế con đứng đây, xuống thì sợ lúc ấy thuyền về. Cậu nhặt lên giúp ta ba lá.", "Túi thư của chồng ta bay tung ngoài bãi. Nhặt giúp ta ba lá.")
			await noi("", "Lấy thư ở bãi cát, đem lên mỏm đá. Khi cây rạp xuống thì ép sát tảng đá, gió giật là mất thư.")
			if not await fight([["haiau"]], {"kind": "ganh", "ten": "Đem thư lên mỏm đá", "lay": "Nhặt được thư!", "roi": "Rơi mất thư!", "quai": "haiau", "do": "thu", "a": spot("ta"), "b": spot("tb"), "che": [spot("d1") + Vector2(0, -4), spot("d2") + Vector2(0, -4), spot("d3") + Vector2(0, -4)], "need": 3, "done": 0}):
				return
			await say("TÔ THỊ", "(đọc rất chậm) Lá nào cũng viết: sắp về.")
			await say("KHÔI", "Cháu đi nhiều nơi. Gặp chú ấy cháu nhắn.")
			await noi("TÔ THỊ", "Vậy ta đi cùng. Chờ mà đi thì vẫn là chờ.")
			await _next("vong", 0)
		"bahang":
			await noi("BÀ HÀNG NƯỚC", {17: "Thị ơi thị rụng bị bà. Bà để bà ngửi chứ bà không ăn. …Cô Tấm bên giếng đấy, hỏi nó đi.", 18: "Lý Thông hôm nay ngọt lắm. Người ngọt đột ngột thì phải coi chừng.", 22: "Ở hiền thì gặp lành. Nhưng hiền mà im thì kẻ ác nó ngủ ngon lắm cháu ạ."}.get(s, "Uống bát nước vối đã. Bếp còn lửa là còn chuyện."))
		"tam":
			await _tam(s)
		"khoai":
			await say("ANH KHOAI", "Phú ông bảo đủ trăm đốt tre mới gả con gái.")
			await say("KHÔI", "Không có cây nào dài thế.")
			await noi("ANH KHOAI", "Ai bảo phải mọc sẵn một cây? Đốt tre chặt rồi, khuân về cho tôi. Mà gia nhân của lão rình cướp đấy.", "Phú ông đòi đủ trăm đốt tre. Khuân về cho tôi, coi chừng gia nhân lão cướp.")
			if not await fight([["gian"]], {"kind": "ganh", "ten": "Khuân tre (mỗi bó 20 đốt)", "lay": "Vác lên vai, đi!", "roi": "Rơi mất bó tre!", "quai": "gian", "do": "tredot", "a": spot("tre") + Vector2(110, 40), "b": spot("tre") + Vector2(-90, -10), "need": 5, "done": 0}):
				return
			await noi("ANH KHOAI", "Đủ trăm rồi. Mà nó rời ra từng khúc thế này. Ông Bụt dặn câu gì ấy nhỉ?")
			if await choose(["Khắc nhập, khắc nhập!", "Vừng ơi, mở ra!", "Úm ba la!"]) != 0:
				await noi("ANH KHOAI", "Không phải. Ông Bụt ngồi trong rừng Gốc Đa ấy. Hay cậu thử đoán lại?")
				return
			await say("", "Trăm đốt tre khớp vào nhau, dính luôn cả phú ông. Lão hứa giữ lời, anh Khoai mới hô khắc xuất.")
			await noi("ANH KHOAI", "Đếm kỹ rồi hãy chê. Đi, tôi theo cậu.")
			await _next("khoai", 0)
		"butu":
			await say("ÔNG BỤT", "Làm sao con khóc?")
			await say("KHÔI", "Cháu có khóc đâu.")
			await noi("ÔNG BỤT", "Ừ nhỉ, quen miệng. Tre trăm đốt thì hô khắc nhập. Chằn Tinh tàng hình thì nhìn dấu chân. Nhớ chưa?")
		"cuoi":
			await say("CHÚ CUỘI", "Vợ tôi quên, tưới nước bẩn. Cây đa muốn bay lên trời rồi.")
			await say("KHÔI", "Buông ra đi!")
			await noi("CHÚ CUỘI", "Buông thì mất thuốc cứu người. Rễ nào bật thì giẫm xuống giúp tôi!", "Cây đa sắp bay lên trời! Rễ nào bật thì giẫm xuống giúp tôi!")
			await noi("", "Rễ bật thì chạy tới giẫm lên. Khỉ ném đất vào gốc: rảnh lúc nào đuổi lúc ấy.")
			var re: Array = []
			for i in range(1, 6):
				re.append({"pos": spot("r%d" % i), "bat": false})
			if not await fight([["khi", "khi"], ["khi", "khi", "khi"], ["khi", "khi", "khi"]], {"kind": "giu", "ten": "Giữ gốc đa khỏi bay", "hinh": "", "pos": spot("goc") + Vector2(0, 14), "hp": 170.0, "max": 170.0, "re": re}):
				return
			await noi("CHÚ CUỘI", "Đứng rồi! Để tôi giâm một cành xuống đây.")
			await say("CHÚ CUỘI", "Lỡ mai cây có bay thật thì lá vẫn còn ở lại. Đừng tưới nước bẩn đấy.")
			await _next("cuoi", 0)
		"lythong":
			await _ly_thong(s)
		"sanh":
			await _sanh(s)
		"mieu":
			await _mieu()
		"congchua":
			if room == "hang":
				await noi("CÔNG CHÚA", "(lắc đầu, chỉ lên nóc hang)")
			else:
				await noi("CÔNG CHÚA", "Ta không nói được suốt mấy tháng. Không phải vì ốm. Vì ai hỏi cũng hỏi sai người." if s >= 23 else "(nhìn Lý Thông, mím chặt môi)")

		_:
			await _ch4(id)

# ---------- chuong 4: Den Mieu ----------
func _ch4(id: String) -> void:
	var s: int = st["stage"]
	match id:
		"hanh": await _quan()
		"k1": await noi("ÔNG KHÁCH", "Tôi già rồi, để quên túi ở đâu không nhớ nổi.")
		"k2": await noi("CHỊ KHÁCH", "Trong túi có mỗi cái lược của mẹ tôi. Chẳng đáng tiền.")
		"k3": await noi("ANH KHÁCH", "Mất túi rồi, thôi coi như của đi thay người.")
		"tolich": await _song_to()
		"lado": await noi("LÃO DỞ", "Suỵt. Cột sắp gãy rồi. Đoạn này mà dừng thì đẹp." if room == "batchu" else "Cửa tháp đóng khéo nhỉ. Không ai ra, tức là không ai phải chia tay." if room == "tayho" else "Vẽ khéo không? Ta ngồi tả cho nó cả đêm đấy." if room == "trangvuong" else "Đừng làm ồn. Ta đang giữ cho nó đứng yên.")
		"thandc": await _nui_trong()
		"phuc", "ngua": await _phi_ngua()
		"nuong": await _go_than()
		"mye": await _my_e()
		"gia4":
			await say("CỤ TỪ", "Ngài về tới sân đình thì ngựa quỵ xuống. Dân làng đắp đất cho ngài ngay chỗ này.")
			await noi("CỤ TỪ", "Hỏi đầu còn không, ai cũng bảo còn. Không phải nói dối. Còn người nhớ thì còn.")
		_: await _ch5(id)

# ---------- chuong 5: Nui Rung Phuong Nam ----------
func _ch5(id: String) -> void:
	match id:
		"thuta": await _dem_mo()
		"damsan": await _nha_mat_troi()
		"om": await _ao_thi()
		"dit": await _cay_chu()
		"trai": await _lua_trai()
		"ailac": await _vet_cay()
		"tho": await _lung_sau()
		"dnoi": await _nha_rong()
		_: await _ch6(id)

func _dem_mo() -> void:
	await say("ÔNG THU THA", "Ngồi. Mo đẻ đất đẻ nước, kể đến sáng.")
	await say("KHÔI", "Cháu không được nghe đến hết chuyện. Cứ gần hết là bà cháu ngừng.")
	await say("ÔNG THU THA", "Chuyện này không phải của cậu. Của mọi người. Nghe được.")
	await noi("ÔNG THU THA", "Nhưng Bóng Rừng không ưa ánh lửa. Bếp tắt thì lời mo cũng đứt. Cậu giữ bếp, ta giữ lời.", "Mo phải nghe tới sáng. Bóng Rừng không ưa lửa: cậu giữ bếp, ta giữ lời.")
	await noi("", "Giữ bếp cháy tới sáng. Lửa vơi thì chạy ra đống củi, ôm về. Trong vùng sáng Bóng Rừng chậm và yếu, ngoài vùng sáng thì khó đánh.")
	if troi.on:
		troi.set_hour(22.0)
		troi.turn("quang", 120.0)
	_hide("thuta")
	var c := spot("lua")
	var won: bool = await fight([["bongr", "bongr"]], {"kind": "lua", "pos": c, "lua": 100.0, "con": 50.0, "cui": [c + Vector2(-140, -36), c + Vector2(136, -44), c + Vector2(-112, 66), c + Vector2(120, 64)]})
	enter(room, c + Vector2(-34, 22))
	if not won:
		return
	if troi.on:
		troi.set_hour(5.8)
	await _dim()
	await say("ÔNG THU THA", "…Thuở ấy đất với trời còn dính nhau. Mưa dầm chín tháng, nắng hạn chín năm, rồi mới có cây si, có trứng, có người.")
	await say("ÔNG THU THA", "Người Mường ta bảo thế. Nơi khác kể khác. Không cách nào thừa.")
	await say("KHÔI", "Rồi sao nữa ạ?")
	await say("ÔNG THU THA", "Rồi hết. Hết thật. Đất có người ở, thế là hết.")
	await say("", "Khôi ngồi im. Lần đầu tiên cậu nghe trọn một câu chuyện.")
	await say("", "Trên đầu, một đoạn vết nứt nhỏ khép lại. Mỏ Vàng nhìn lên, không nói gì.")
	await noi("ÔNG THU THA", "Chuyện có người nghe hết thì trời cũng lành được một đoạn. Cho ta đi cùng, xem còn ai chưa được nghe.", "Cậu vừa nghe trọn một chuyện, trời lành được một đoạn. Ta đi cùng.")
	await _next("thuta", 28)

func _nha_mat_troi() -> void:
	await say("ĐĂM SĂN", "Ta đi hỏi cưới Nữ thần Mặt Trời.")
	await say("KHÔI", "Rồi sao ạ?")
	await noi("ĐĂM SĂN", "Bà ấy cười. Bảo ta về đi, mà đừng về qua rừng Sáp Đen lúc trời đã sáng.", "Nữ thần Mặt Trời dặn đừng về qua rừng Sáp Đen lúc trời sáng. Ta vẫn về.")
	await say("KHÔI", "Trời sắp sáng rồi!")
	await say("ĐĂM SĂN", "Ta vẫn về. Buôn ta ở bên kia.")
	if await choose(["Vậy cháu đi cùng anh tới bìa rừng.", "Đừng đi! Đợi tối hẵng về!"]) == 1:
		await noi("ĐĂM SĂN", "Cản được ta thì không phải truyện của ta.")
		await say("KHÔI", "…Thế thì cháu chạy cùng.")
	await noi("", "Chạy về bên PHẢI. Mây che thì chạy, nắng lên thì đứng trên RỄ CÂY: đất sáp chảy ra là lún. Đừng để ánh nắng sau lưng đuổi kịp.")
	if troi.on:
		troi.turn("quang", 120.0)
		troi.set_hour(5.4)
	_hide("damsan")
	var at := spot("damsan")
	arena.hero["pos"] = at + Vector2(24, 0)
	arena.hero["dir"] = Vector2.RIGHT
	var won: bool = await fight([["bongr"]], {"kind": "sap", "goc": maps[room]["goc"].map(func(q: Array) -> Vector2: return Vector2(q[0], q[1])), "b": spot("het"), "ck": 0.0, "mep": at.x - 150.0, "ban": at, "moc": [760.0, 1240.0, 1720.0]})
	if not won:
		enter(room, at + Vector2(30, 0))
		return
	enter(room, spot("het") + Vector2(16, 0))
	_hide("damsan")
	await say("", "Sau lưng, cả khu rừng chảy ra thành một vũng đen bóng. Phía trước là cỏ.")
	await say("ĐĂM SĂN", "Ai cũng bảo ta chết ở đây. Kể mãi thành thật.")
	await say("KHÔI", "Trong truyện anh ấy đi một mình.")
	await noi("ĐĂM SĂN", "…Ừ. Lần này có hai người. Ta không quay lại. Ta đi tiếp với cậu.", "Ai cũng bảo ta chết ở đây. Lần này có hai người. Đi tiếp!")
	await _next("damsan", 29)

func _ao_thi() -> void:
	await say("BÀ OM", "Làng cãi nhau xem bên nào phải đi hỏi cưới. Thế là thi đào ao: bên đàn bà, bên đàn ông. Sao Mai mọc thì dừng.")
	await say("BÀ OM", "Đàn ông đào xa rồi. Thắp đèn lên cao.")
	await say("KHÔI", "Thế là ăn gian.")
	await noi("BÀ OM", "Là mưu. Các ông ấy khỏe hơn, chúng ta thì nghĩ. Cậu giữ đèn hay không?", "Treo đèn cao làm sao Mai giả cho bên kia nghỉ tay. Cậu giữ đèn không?")
	if await choose(["Cháu giữ. Mưu cũng là sức.", "Cháu không giúp ăn gian đâu."]) == 1:
		await noi("BÀ OM", "Vậy cậu đứng xem. Thua thì đời con cháu gái làng này lại phải đi hỏi cưới nhé.")
		return
	await noi("", "Ba ngọn đèn trên ba cây dầu. Phe đào ao tới tắt đèn: đuổi họ ra. Đèn nào tắt thì tới gốc cây đứng một nhịp cho sáng lại. Càng nhiều đèn sáng, họ càng tin là sao Mai.")
	if troi.on:
		troi.set_hour(2.0)
		troi.turn("quang", 120.0)
	_hide("om")
	var won: bool = await fight([["phe", "phe"]], {"kind": "den", "mid": spot("ao"), "sao": 0.0, "dens": maps[room]["den"].map(func(q: Array) -> Dictionary: return {"pos": Vector2(q[0], q[1]), "sang": true, "tat": 0.0})})
	enter(room, spot("om") + Vector2(-26, 14))
	if not won:
		return
	await noi("PHE ĐÀO AO", "Sao Mai mọc rồi! Thôi, nghỉ tay, về ngủ!")
	await say("BÀ OM", "Đào tiếp, các chị! Trời còn lâu mới sáng.")
	await _dim()
	if troi.on:
		troi.set_hour(6.4)
	await say("", "Sáng ra, ao bên đàn bà đầy nước, trong vắt. Bên kia mới có một cái hố cạn.")
	await say("BÀ OM", "Mỗi dân có một cách kể. Có chỗ kể ta là bà đỡ, có chỗ kể ta là bà chúa. Đều được. Miễn là còn cái ao.")
	await noi("BÀ OM", "Đèn này đem theo. Phía nam có cây đồng cao tới trời, người ta đang định chặt.")
	await _next("om", 30)

func _cay_chu() -> void:
	await say("DỊT DÀNG", "Cây đồng, lá thau, quả thiếc. Chặt nó thì mường ta có nhà, có trống, có nồi.")
	await say("KHÔI", "Thế sao anh chưa chặt?")
	await noi("DỊT DÀNG", "Chặt rồi. Chặt ba lần. Đêm về vết rìu lại liền. Thân nó không đứt được, phải chặt rễ. Mà rễ thì có năm cái cùng lên một lúc.", "Chém thân không đứt đâu, phải chặt rễ. Rễ có năm cái.")
	await say("KHÔI", "Vậy mình cần năm người.")
	await noi("", "Rễ ĐỎ sắp quật thì né. Rễ XANH đã kẹt thì chém. Thân cây chém không ăn thua.")
	_hide("dit")
	var won: bool = await fight([["chudong"]], {"pos": spot("goccay"), "mid": spot("goccay") + Vector2(0, -8)})
	enter(room, spot("goccay") + Vector2(-60, 66))
	if not won:
		return
	st["stage"] = 31                 # tu day cay chi con goc
	await _dim()
	await say("", "Cây đổ. Đất rung một hồi dài, rồi trời ở chỗ ấy bỗng rộng hẳn ra.")
	await noi("DỊT DÀNG", "Cây đổ rồi mới biết nó che gì.")
	await say("KHÔI", "Nó che gì ạ?")
	await say("DỊT DÀNG", "Nắng. Mưa. Cả một đàn chim. Ta chặt vì mường, mà không hỏi ai câu nào.")
	await say("ĐĂM NOI", "Buôn tôi cũng tới giữ một rễ đây. Đồng này chia đều chứ?")
	await say("DỊT DÀNG", "Chia. Mỗi dân một phần. Chỗ gốc để lại, cho nó mọc chồi.")
	await say("", "Dưới gốc cây, giữa vòng gỗ đỏ, có một mảnh đá mọc rêu, ấm như da người.")
	await noi("", "Khôi nhặt được Mảnh Cây.")
	await say("DỊT DÀNG", "Ta nợ cái cây này một câu chuyện tử tế. Đi với cậu, ta sẽ kể.")
	await _next("dit", 31)
	await noi("KHÔI", "Tối rồi. Ra bếp lửa ở chân đồi nghỉ đã.")

func _lua_trai() -> void:
	if troi.on:
		troi.set_hour(20.5)
	await _dim()
	await say("", "Cả đoàn ngủ quanh bếp. Lửa xuống thấp. Con chim đậu trên thành gùi, mắt mở.")
	await noi("MỎ VÀNG", "(giọng bà Lả, thì thầm) Mảnh thứ mười đang nằm trên giường nhà tôi.")
	await say("KHÔI", "…Mày nghe ở đâu?")
	await say("MỎ VÀNG", "Trên giường nhà tôi. Trên giường nhà tôi.")
	await say("", "Trên giường nhà bà chỉ có một người từng nằm. Khôi sờ tay lên ngực. Cái gùi rung theo nhịp tim.")
	var ke: bool = await choose(["Đánh thức mọi người, kể hết.", "Giấu đi. Chắc nó nói nhảm."]) == 0
	st["nghe"].append("tin_ke" if ke else "tin_giau")
	if ke:
		await say("KHÔI", "Con chim bảo mảnh cuối ở trên giường nhà cháu. Mà giường ấy… chỉ có cháu nằm.")
		await noi("SƠN TINH", "Thì tìm cách khác. Đê cũng đâu chỉ đắp một kiểu.")
		await say("ÔNG THU THA", "Chuyện chưa kể hết thì chưa ai biết đoạn cuối. Ngủ đi. Mai đi tiếp.")
	else:
		await say("KHÔI", "Không có gì đâu ạ. Con chim nói mê.")
		await say("MỴ CHÂU", "Ta đã bảo đừng giấu.")
		await noi("MỴ CHÂU", "Ta không hỏi nữa. Nhưng lúc nào muốn nói thì gọi ta dậy.")
	if troi.on:
		troi.set_hour(6.2)
	await _dim()
	_stage(32)
	var n := left_side().filter(func(k: String) -> bool: return k in ["ailac", "tho", "dnoi"]).size()
	await noi("", "HẾT CHƯƠNG 5. Trong gùi đã có năm mảnh trời và hòn Đá Mồi." + (" Quanh đây còn %d người chưa đi cùng: hỏi thăm ở Bản Mường, Ao Bà Om và nhà rông trên Đồi Chu Đồng." % n if n > 0 else "") + " Thân cây đổ bắc lên tới mây: đi về phía đông đồi để lên Cổng Mây.")

# ---------- chuong 6: Khai Thien Trung Hoa ----------
const CONG := {"kind": "cong", "mid": Vector2(780, 322), "go": [Vector2(620, 332), Vector2(780, 408), Vector2(940, 332)], "nui": Vector2(780, 262), "chan_nui": 300.0, "lado": Vector2(640, 285)}

func _ch6(id: String) -> void:
	match id:
		"nuoa": await _lo_da()
		"khoaphu": await _duoi_nang()
		"tinhve": await _lap_bien()
		"daivu": await _khoi_song()
		"congc": await _bat_chu()
		"banco": await _chong_troi()
		"haunghe": await _chin_troi()
		"hinhthien": await _nhip_bua()
		"gaycam": await noi("", "Cây gậy cắm xuống từ hôm ấy, giờ đã trổ hoa. Ai chạy ngang cũng có chỗ ngồi thở.")
		"thien", "chungquy", "vuongthat", "vuongsinh", "hoabi", "thanhdanh", "duoinien": await _ch8(id)
		_: await _ch7(id)

func _lo_da() -> void:
	await say("", "Mây ở đây giẫm lên được. Giữa bãi đá có cái lò to bằng gian nhà, nguội ngắt.")
	await noi("NỮ OA", "Người phương nam. Cái gùi ấy ta nhận ra.")
	await say("KHÔI", "Lần trước trời thủng, là bà vá ạ?")
	await say("NỮ OA", "Vá một mảng thôi. Phương nam có người đứng chống cột thì ta mới rảnh tay luyện đá. Trời rộng lắm, không ai làm một mình.")
	if st["nghe"].has("tin_ke"):
		await noi("KHÔI", "Con chim bảo mảnh cuối là cháu. Đá bà bỏ vào lò… có biết đau không?", "Mảnh cuối hình như là cháu. Đá bỏ vào lò có biết đau không ạ?")
		await noi("NỮ OA", "Ta chưa từng hỏi nó. Vá xong ta mới nghĩ ra, và ta nghĩ mãi tới giờ.")
	elif st["nghe"].has("tin_giau"):
		await noi("NỮ OA", "Cái gùi rung theo ngực cậu. Cậu biết vì sao, phải không?")
		await noi("KHÔI", "…Chắc tại leo dốc ạ.")
		await say("NỮ OA", "Ừ. Dốc cao thật. Bao giờ hết mệt thì kể ta nghe.")
	await noi("NỮ OA", "Lò cần năm viên đá, năm màu. Bầy thú Sơn Hải ngậm mất, mỗi con một viên. Lấy về đây, ta nhóm lửa.", "Lò thiếu năm viên đá năm màu, thú Sơn Hải ngậm mất rồi. Lấy về giúp ta.")
	await noi("", "Mỗi con thú một màu, một hệ. Đánh bằng hệ khắc nó thì đau, hệ khác thì kém hẳn. Nhặt viên đá nó nhả ra, ôm về trước lò. Trúng đòn là rơi đá.")
	_hide("nuoa")
	arena.hero["pos"] = Vector2(395, 446)
	var won: bool = await fight([["thu5", "thu5", "thu5"]], {"kind": "lo", "pos": Vector2(395, 412), "mid": Vector2(395, 392)})
	enter(room, spot("nuoa") + Vector2(24, 20))
	if not won:
		return
	await _dim()
	await say("", "Lò đỏ lên. Năm màu chảy vào nhau, không màu nào mất hẳn.")
	await say("NỮ OA", "Đấy. Ta chưa bao giờ luyện được bằng một thứ đá.")
	await say("KHÔI", "Đủ vá rồi hả bà?")
	await noi("NỮ OA", "Đủ một chỗ. Nhưng Núi Bất Chu đang rung. Cột mà gãy thì vá đằng nào cũng hở. Ta đi với cậu.", "Đủ vá một chỗ. Nhưng cột trời ở Núi Bất Chu đang rung. Ta đi với cậu.")
	await _next("nuoa", 33)

func _duoi_nang() -> void:
	await say("", "Đất nứt chân chim. Một người cao lớn đang quấn lại xà cạp, mắt không rời mặt trời.")
	await noi("KHOA PHỤ", "Sắp kịp rồi.")
	await say("KHÔI", "Môi ông nứt hết rồi kìa.")
	await say("KHOA PHỤ", "Ừ. Hôm qua cũng sắp kịp.")
	await say("KHÔI", "Kịp rồi thì ông làm gì?")
	await say("KHOA PHỤ", "…Chưa ai hỏi ta câu ấy. Để kịp đã.")
	await noi("KHOA PHỤ", "Cậu có bầu nước không? Đưa nước cho ta. Đừng bảo ta dừng.")
	await noi("", "Múc nước ở các vũng dọc đường rồi chạm vào ông để đưa. Ra nắng thì nước cạn nhanh, đi trong bóng ông thì giữ được lâu. Đừng để thanh khát đầy.")
	_hide("khoaphu")
	arena.hero["pos"] = spot("khoaphu") + Vector2(-36, 10)
	var ao: Array = []
	for q in maps[room]["goc"]:
		ao.append(Vector2(q[0], q[1]))
	var won: bool = await fight([["nang", "nang"]], {"kind": "duoi", "ong": spot("khoaphu"), "b": spot("het"), "ao": ao})
	if not won:
		enter(room, spot("khoaphu") + Vector2(-40, 10))
		return
	enter(room, spot("het") + Vector2(0, 14))
	await _dim()
	await say("", "Mặt trời lặn sau rặng đất đỏ. Khoa Phụ đứng lại, thở, rồi bật cười.")
	await noi("KHOA PHỤ", "Vẫn hụt một gang tay.")
	await say("KHÔI", "Ông có buồn không?")
	await say("KHOA PHỤ", "Mọi hôm thì buồn. Hôm nay có người chạy cùng, thấy đường ngắn hẳn.")
	await say("", "Ông cắm cây gậy xuống đất. Từ chỗ ấy, một mầm đào tách vỏ.")
	await noi("KHOA PHỤ", "Để gậy lại đây. Người sau chạy ngang còn có bóng mà ngồi. Ta đi cùng cậu, mặt trời thì mai nó lại mọc.", "Để gậy lại làm bóng mát cho người sau. Ta đi cùng cậu.")
	await _next("khoaphu", 34)

func _lap_bien() -> void:
	await say("", "Một con chim nhỏ thả hòn sỏi xuống biển. Tõm. Rồi nó bay về, tìm hòn khác.")
	await noi("TINH VỆ", "Một viên nữa.")
	await say("KHÔI", "Biển không đầy đâu.")
	await say("TINH VỆ", "Ta biết.")
	await say("KHÔI", "Thế sao còn ném?")
	await say("TINH VỆ", "Hồi xưa ta ra đây chơi rồi không về nữa. Nếu ta thôi ném, biển sẽ quên là nó đã lấy mất một người.")
	await noi("TINH VỆ", "Cậu không phải tin. Cầm hộ ta một viên thôi.", "Ta biết biển không đầy. Cầm hộ ta một viên thôi.")
	await noi("", "Ôm đá ở đống sỏi, đợi nước RÚT rồi chạy ra mép biển mà ném. Đủ mười viên. Chỗ nào đã có đá thì sóng vỡ ở đó: nấp phía sau.")
	_hide("tinhve")
	var won: bool = await fight([["songdu", "songdu"]], {"kind": "lap", "pos": spot("bobien"), "mid": spot("bobien"), "dong": [Vector2(500, 270), Vector2(494, 350), Vector2(500, 430)]})
	enter(room, spot("tinhve") + Vector2(-26, 14))
	if not won:
		return
	await say("", "Mười viên đá nhô lên khỏi mặt nước, thành một vệt ngắn. Sóng tới đó thì vỡ ra.")
	await say("KHÔI", "Sau chỗ ấy lặng hẳn. Trẻ con ra tắm được đấy.")
	await say("TINH VỆ", "(im rất lâu) …Ta cứ nhìn ra khơi. Chưa bao giờ ngoái lại xem mình đã che được gì.")
	await noi("TINH VỆ", "Mai ta ném tiếp. Còn hôm nay ta đi với cậu.", "Đá che được một khoảng nước lặng rồi. Mai ta ném tiếp, hôm nay ta đi với cậu.")
	await _next("tinhve", 35)

func _khoi_song() -> void:
	await say("", "Nước từ khe núi đổ xuống, dồn thành một cái bầu căng. Một người lội bùn tới gối, đang đo bằng sợi dây.")
	await noi("ĐẠI VŨ", "Đừng ném đá vào đấy. Chặn chỗ này thì nó vỡ chỗ khác.")
	await say("KHÔI", "Quê cháu có người đắp đê, nước lên bao nhiêu núi lên bấy nhiêu.")
	await say("ĐẠI VŨ", "Đê giữ cho người ta ngủ được một đêm. Còn nước thì vẫn phải có đường mà đi. Phải có cả hai.")
	await say("ĐẠI VŨ", "Cha ta chặn chín năm, rồi mất vì nó. Ta đi ngang cửa nhà ba lần, nghe con khóc mà không dám vào. Vào thì không ra nổi.")
	await noi("ĐẠI VŨ", "Còn ba nhánh sông nghẽn đất. Cậu mở hộ, ta coi con nước.", "Chặn thì vỡ. Phải dẫn cho nước đi. Còn ba nhánh nghẽn đất, cậu mở hộ ta.")
	await noi("", "Tới cửa từng nhánh, đứng YÊN mà đào. Có quái thì đuổi trước, bị đánh là phải dừng tay. Mở được nhánh nào, nước rút theo nhánh ấy. Đừng để lũ đầy.")
	_hide("daivu")
	arena.hero["pos"] = Vector2(262, 424)
	var won: bool = await fight([["songdu", "tom"]], {"kind": "khoi", "pos": Vector2(262, 334), "mid": Vector2(265, 440), "cua": [Vector2(140, 440), Vector2(262, 474), Vector2(388, 436)]})
	enter(room, spot("daivu") + Vector2(30, 14))
	if not won:
		return
	await say("", "Ba dòng nước tách ra, chạy về ba phía. Không dòng nào vội.")
	await noi("ĐẠI VŨ", "Nghe không? Nước đi được thì nó hiền.")
	await say("", "Mặt đất giật một cái. Rồi một cái nữa. Phía đông, đá trên đỉnh Bất Chu lăn xuống.")
	await noi("ĐẠI VŨ", "Cộng Công. Lại húc rồi. Ta đi với cậu. Lúc đất nghiêng thì gọi ta, ta dẫn nước đi chỗ khác.", "Cộng Công lại húc núi rồi! Ta đi với cậu. Đất nghiêng thì gọi ta khơi nước.")
	await _next("daivu", 36)

func _bat_chu() -> void:
	await noi("CỘNG CÔNG", "Ta thua. Thua rồi thì sập hết đi.")
	await say("KHÔI", "Ông thua ai?")
	await say("CỘNG CÔNG", "Còn nhớ tên nó thì ta đã đỡ giận.")
	await noi("LÃO DỞ", "Cứ để ông ấy húc. Sập dở dang mới đẹp. Không ai phải nhìn cảnh sau đó.")
	await say("KHÔI", "Sau đó là người ở dưới chân núi.")
	await say("LÃO DỞ", "Thì đừng kể tới họ.")
	await noi("KHÔI", "Cháu kể tới họ đấy.")
	await noi("", "Đứng trước vách núi, đợi ông ta lao tới thì né ngang: húc phải núi là choáng lâu. Sóng quét thì chạy lên GÒ ĐÁ CAO. Đất nghiêng quá thì gọi Đại Vũ.")
	_hide("congc")
	_hide("lado")
	arena.hero["pos"] = Vector2(780, 410)
	var won: bool = await fight([["congcong"]], CONG)
	enter(room, Vector2(780, 400))
	if not won:
		return
	await _dim()
	await say("", "Bụi lắng xuống. Cột trời nứt dọc thân, nhưng còn đứng. Đất vẫn hơi nghiêng: từ đây mọi con sông đều chảy về một phía.")
	await noi("CỘNG CÔNG", "Ta thua, nên ta húc. Húc xong vẫn là thua. Mà đầu thì đau.")
	await say("ĐẠI VŨ", "Đất nghiêng cũng được việc. Nước biết lối ra biển rồi.")
	await say("CỘNG CÔNG", "…Anh nói thế để ta đỡ xấu hổ à?")
	await say("ĐẠI VŨ", "Một nửa thôi. Nửa kia là thật.")
	await say("", "Dưới chân núi, chỗ vai Cộng Công húc vào, có một mảnh sắt đen nằm trong đá vỡ. Cầm lên thấy nặng hơn vẻ ngoài.")
	await noi("", "Khôi nhặt được Mảnh Sắt.")
	await say("NỮ OA", "Đưa đá đây. Cậu giữ thang mây, ta trám.")
	await say("", "Năm màu chảy vào vết nứt. Trời khép lại một đoạn dài, để lại một đường sẹo óng ánh như cầu vồng.")
	await say("KHÔI", "Còn nhìn thấy chỗ vá, bà ạ.")
	await noi("NỮ OA", "Cứ để thấy. Cho người sau biết chỗ này từng vỡ, và từng có người vá.", "Vá xong một đoạn trời rồi. Cứ để lại vết sẹo cho người sau biết.")
	await noi("LÃO DỞ", "Sức một đời có hạn, cậu ạ. Vá được mấy chỗ thì hết đời?")
	await say("KHÔI", "Hết đời cháu thì có người khác.")
	await noi("LÃO DỞ", "Bà cậu cũng nói y như thế. Đúng một lần. Rồi bà ấy giấu cậu đi.")
	_hide("lado")
	await say("", "Khôi quay lại thì trên tảng đá chỉ còn cái nón. Gió lật nón lên, bên dưới không có gì.")
	await noi("CỘNG CÔNG", "Vai ta còn dùng được. Lần này cậu chỉ chỗ nào đáng húc, ta mới húc.")
	await _next("congc", 37)
	var n := left_side().filter(func(k: String) -> bool: return k in ["banco", "haunghe", "hinhthien"]).size()
	await noi("", "HẾT CHƯƠNG 6. Trong gùi đã có sáu mảnh trời và hòn Đá Mồi." + (" Còn %d người chưa đi cùng: tìm trên hòn mây phía bắc Cổng Mây, trong rừng đào cuối Đồng Đuổi Nắng và ở góc đông nam Núi Bất Chu." % n if n > 0 else "") + " Muốn đi tiếp thì ra lối phía đông Núi Bất Chu: dưới ấy có một bến sông toàn sao.")

# ---------- chuong 7: Tinh va Nghia ----------
const THAP := {"kind": "thap", "mid": Vector2(940, 345), "thap": Vector2(940, 300)}
const PHAP_HAI := Vector2(872, 372)
const LADO_THAP := Vector2(1040, 392)

func _ch7(id: String) -> void:
	match id:
		"nguulang": await _cau_qua()
		"manhkh": await _chan_thanh()
		"banha": await _dan_da()
		"bachxa": await _co_tien()
		"thap": await _loi_phong()
		"moclan": await _tap_tran()
		"truongchi": await _tieng_hat()
		"chucanh": await _dua_thu()
		"phaphai": await noi("PHÁP HẢI", "Thí chủ muốn hỏi thì hỏi ở cửa tháp. Bần tăng không nói sau lưng ai.")

func _cau_qua() -> void:
	if troi.on:
		troi.set_hour(21.0)
	await say("", "Sông này không có nước. Toàn sao, chảy lặng lẽ. Một người đặt đôi quang gánh xuống bờ, mỗi đầu một đứa nhỏ đang ngủ gật.")
	await noi("NGƯU LANG", "Khẽ thôi. Chúng nó thức chờ mẹ từ chập tối.")
	await say("KHÔI", "Mẹ các em ở đâu hả chú?")
	await say("NGƯU LANG", "Bên kia. Một năm được gặp một đêm. Tôi hẹn rồi: đêm mồng bảy, có cầu là tôi sang.")
	await say("KHÔI", "Nhỡ không có cầu?")
	await say("NGƯU LANG", "Thì tôi đứng đây, cho nàng thấy là tôi có đến.")
	await noi("NGƯU LANG", "Mọi năm quạ về bắc cầu. Năm nay sao rơi nhiều quá, chúng nó bay lạc cả. Cậu gọi về giúp tôi với.", "Đêm nay hẹn vợ tôi bên kia sông, mà bầy ô thước bay lạc cả. Cậu gọi về bắc cầu giúp tôi với.")
	await noi("", "Chạm vào ô thước để nó bay theo. Dẫn cả đàn tới ĐẦU CẦU phía bắc. Đàn càng dài càng nhanh xong, nhưng trúng đòn là chúng tan. Đủ mười hai con.")
	arena.hero["pos"] = Vector2(520, 392)
	var won: bool = await fight([["saoroi", "saoroi"]], {"kind": "qua", "mid": Vector2(520, 340), "cau": spot("caudau")})
	enter(room, spot("nguulang") + Vector2(28, 14))
	if not won:
		return
	await _dim()
	await say("", "Ô thước chụm cánh vào nhau. Cây cầu đen nhánh vắt qua sông sao, hơi rung, nhưng bước lên thì vững.")
	await say("CHỨC NỮ", "(từ bên kia cầu) Áo con lớn chật vai rồi. Thiếp đoán đúng mà, thiếp may rộng thêm hai đốt tay.")
	await say("NGƯU LANG", "Năm ngoái nàng bảo sang năm con cao tới ngực. Nàng xem.")
	await say("", "Hai đứa bé dụi mắt, chạy ào lên cầu. Không ai nói gì thêm một lúc lâu.")
	await noi("KHÔI", "Một năm có một đêm. Chú không thấy ít à?")
	await noi("NGƯU LANG", "Ít chứ. Nhưng đêm nào cũng là đêm nàng có tới. Giữ được lời thì ba trăm ngày kia mới đi qua nổi.", "Ít chứ. Nhưng năm nào nàng cũng tới. Có lời hẹn thì mới đi qua nổi ba trăm ngày kia.")
	await say("NGƯU LANG", "Đêm nay các con ở với mẹ. Tôi rảnh đôi vai, để tôi gánh đồ cho cậu.")
	await noi("NGƯU LANG", "Lúc nãy có chị ôm tấm áo rét đi ngang, hỏi đường ra Trường Thành. Chị ấy đi một mình. Ta theo xem sao.")
	await _next("nguulang", 38)

func _chan_thanh() -> void:
	await say("", "Tường cao tới mây. Dưới chân tường, một người đàn bà ngồi khâu nốt cái cúc áo, dù áo đã đủ cúc.")
	await noi("MẠNH KHƯƠNG NỮ", "Áo rét đây. Chàng đâu?")
	await say("LÍNH CAI THÀNH", "(nhìn đi chỗ khác) Đông người lắm. Chúng tôi không nhớ tên.")
	await say("MẠNH KHƯƠNG NỮ", "Chàng đi từ mùa hạ. Tôi hẹn trước khi tuyết xuống thì đem áo tới. Tôi đi ba tháng, tuyết xuống trước tôi hai ngày.")
	await say("KHÔI", "Chị trễ có hai ngày thôi.")
	await say("MẠNH KHƯƠNG NỮ", "Hai ngày rét.")
	await noi("MẠNH KHƯƠNG NỮ", "Tôi đi dọc tường gọi chàng. Tới đâu tôi khóc tới đó. Cậu đừng cản, chỉ đừng để họ lôi tôi đi.", "Tôi đi dọc tường, gọi tên chàng. Đừng để họ lôi tôi đi.")
	await say("KHÔI", "Cháu có nên bảo chị ấy đừng khóc không?")
	await say("NGƯU LANG", "Đừng. Có thứ phải để cho đổ.")
	await noi("", "Đi cùng nàng qua bốn đoạn tường, giữ lính khỏi nàng. Đợi lúc lính VUNG ROI thì đánh: roi rơi là lính bỏ đi. Đánh lúc khác gần như không ăn thua.")
	var doan: Array = []
	for q in maps[room]["doan"]:
		doan.append(Vector2(q[0], q[1]))
	_hide("manhkh")
	arena.hero["pos"] = spot("manhkh") + Vector2(-26, 14)
	var won: bool = await fight([["caithanh", "caithanh"]], {"kind": "thanh", "mid": spot("manhkh"), "doan": doan, "nguoi": spot("manhkh")})
	if not won:
		enter(room, spot("manhkh") + Vector2(-30, 14))
		return
	enter(room, doan[-1] + Vector2(-30, 26))
	await _dim()
	await say("", "Tường đổ từ trên xuống, không ầm ĩ, như người mỏi quá thì ngồi xuống. Trong lòng tường toàn người là người, nằm cạnh nhau.")
	await noi("MẠNH KHƯƠNG NỮ", "Chàng đây rồi. Vẫn đeo sợi chỉ tôi buộc.")
	await say("", "Nàng đắp tấm áo lên, vuốt cho phẳng, cài từng cái cúc.")
	await say("LÍNH CAI THÀNH", "(bỏ mũ) Còn nhiều người nữa. Chị… chị có nhớ tên ai ở làng chị không? Tôi chép lại.")
	await noi("KHÔI", "Chị trễ hẹn mà chị vẫn đi tới nơi.")
	await noi("MẠNH KHƯƠNG NỮ", "Hẹn với người còn sống thì dễ. Người mất rồi, chẳng ai trách nếu mình quay về. Thế nên mới phải đi cho tới.", "Người mất rồi thì chẳng ai trách nếu mình quay về. Thế nên mới phải đi cho tới.")
	await say("MẠNH KHƯƠNG NỮ", "Kim tôi còn, chỉ tôi còn. Trong đoàn cậu ai rách áo thì đưa đây.")
	await noi("MẠNH KHƯƠNG NỮ", "Phía đông có bến đò. Đêm qua tôi nghe ở đó có tiếng đàn, mới nửa khúc thì tắt.")
	await _next("manhkh", 39)

func _dan_da() -> void:
	await say("", "Một cây đàn vỡ nằm trên bãi cỏ. Cạnh đó là năm phiến đá căng dây, và một ông lão ngồi quay lưng lại với tất cả.")
	await noi("BÁ NHA", "Đi đi. Đàn đập rồi.")
	await say("KHÔI", "Thế năm phiến đá này là gì hả ông?")
	await say("BÁ NHA", "Đá. Nó tự ngân. Ta không gảy.")
	await say("KHÔI", "Sao ông lại đập đàn?")
	await say("BÁ NHA", "Ta gảy núi, Tử Kỳ bảo: cao vời vợi. Ta gảy nước, Tử Kỳ bảo: chảy mênh mang. Hẹn nhau rằm tháng Tám năm sau. Ta tới đúng ngày.")
	await say("BÁ NHA", "Hắn không tới. Hắn nằm dưới gò đất đằng kia.")
	await noi("KHÔI", "Ông ấy có muốn lỡ hẹn đâu.")
	await noi("BÁ NHA", "…Ngươi thì biết gì về đàn. Nghe năm phiến đá kia đi. Nghe được thì dẫm lại cho đúng, ta mới tin là có tai.", "Bạn ta mất rồi, đàn cho ai nghe? Ngươi có tai thì nghe đá ngân, dẫm lại cho đúng ta xem.")
	await noi("", "Nghe và NHÌN năm phiến đá sáng lên theo thứ tự, rồi giẫm lại đúng như thế. Bốn khúc: ba, bốn, năm, sáu tiếng. Sai bốn lần thì ông đuổi về.")
	var day: Array = []
	for q in maps[room]["day"]:
		day.append(Vector2(q[0], q[1]))
	arena.hero["pos"] = Vector2(300, 300)
	var won: bool = await fight([["thuytoc"]], {"kind": "dan", "mid": Vector2(300, 280), "day": day})
	enter(room, spot("banha") + Vector2(28, 22))
	if not won:
		return
	await say("", "Tiếng cuối cùng tan trên mặt sông. Ông lão đã quay lại từ lúc nào.")
	await noi("BÁ NHA", "Khúc thứ ba, ngươi nghe thấy gì?")
	if await choose(["Cháu thấy có người đang đợi.", "Cháu thấy hay ạ."]) == 0:
		await noi("BÁ NHA", "(rất lâu) Không phải hắn. Nhưng ngươi có nghe.")
	else:
		await noi("BÁ NHA", "Hay. (bật cười) Tử Kỳ mà nghe câu ấy thì ngã xuống sông mất. Thôi, thật thà cũng là có tai.")
	await say("BÁ NHA", "Ta giận hắn thất hẹn. Giận cho đỡ phải nhớ.")
	await say("KHÔI", "Rằm tháng Tám sang năm ông có ra đây nữa không?")
	await noi("BÁ NHA", "Ra chứ. Hẹn hai người, còn một người thì vẫn là hẹn. Đàn này ta nối lại dây, đi với ngươi cho có người nghe.", "Rằm sang năm ta vẫn ra đây. Hẹn thì vẫn là hẹn. Giờ ta nối dây đàn, đi với ngươi.")
	await noi("BÁ NHA", "Chiều nào bên Tây Hồ cũng vẳng sang một tiếng chuông gắt. Lạc hẳn một cung. Ta chịu không nổi, đi xem ai đánh.")
	await _next("banha", 40)

func _co_tien() -> void:
	await say("", "Cây cầu bên hồ gãy mất nhịp giữa. Một cô áo trắng gói từng thang thuốc, đặt thành hàng trên lan can cho người qua đường.")
	await noi("BẠCH TỐ TRINH", "Người ta bảo ta là rắn.")
	await say("KHÔI", "Cô là rắn.")
	await say("BẠCH TỐ TRINH", "Phải.")
	await say("KHÔI", "Cô cũng phát thuốc cho cả phố.")
	await say("BẠCH TỐ TRINH", "(lâu) …Phải.")
	await noi("BẠCH TỐ TRINH", "Chàng ốm. Chàng thấy ta hiện nguyên hình, sợ quá mà ngã bệnh. Phố này thuốc gì ta cũng có, chỉ thiếu đúng thứ chữa được chàng.")
	await say("KHÔI", "Chú ấy sợ cô, mà cô vẫn chữa?")
	await say("BẠCH TỐ TRINH", "Hôm cưới ta hứa lúc ốm đau thì có nhau. Lúc hứa, ta đâu có dặn: trừ khi chàng sợ.")
	await noi("BẠCH TỐ TRINH", "Trên gò phía bắc có ba khóm cỏ tiên, bầy hạc canh ngày canh đêm. Ta lên là chúng ngửi ra ngay. Cậu đi hộ ta.", "Chồng ta ốm. Cần ba khóm cỏ tiên trên gò, mà hạc canh ngửi thấy mùi ta. Cậu hái hộ ta.")
	await noi("", "Tránh VÙNG NHÌN của ba con hạc. Tới khóm cỏ thì đứng yên một nhịp để hái. Đủ ba khóm thì đem về cho Bạch Tố Trinh. Bị thấy ba lần là phải làm lại.")
	var co: Array = []
	for q in maps[room]["co"]:
		co.append(Vector2(q[0], q[1]))
	arena.hero["pos"] = spot("bachxa") + Vector2(24, 12)
	var won: bool = await fight([[]], {"kind": "cotien", "mid": Vector2(320, 180), "co": co, "ve": spot("bachxa")})
	enter(room, spot("bachxa") + Vector2(28, 14))
	if not won:
		return
	await say("", "Con hạc già nhìn theo, nghiêng đầu, rồi thôi không đuổi nữa. Nó nhả thêm một nhánh cỏ xuống chân Khôi.")
	await _dim()
	await say("", "Thuốc sắc xong. Trong nhà có tiếng người ngồi dậy.")
	await say("HỨA TIÊN", "(từ trong nhà) Nàng… nàng đi cả đêm à? Vào đây kẻo lạnh.")
	await say("KHÔI", "Chú ấy hết sợ rồi kìa.")
	await noi("BẠCH TỐ TRINH", "Chưa hết đâu. Nhưng chàng gọi ta vào nhà.")
	await say("", "Bên kia hồ, chuông tháp đánh một tiếng gắt. Bàn tay cô áo trắng mờ đi, như mực gặp nước.")
	await noi("BẠCH TỐ TRINH", "Tối nào tháp cũng gọi ta về. Sáng ra ta lại ở đây, chàng lại ốm. Ta sắc cùng một thang thuốc không biết bao nhiêu lần rồi.", "Tối nào tháp cũng kéo ta về. Sáng ra chàng lại ốm, ta lại sắc thuốc. Không biết bao nhiêu lần rồi.")
	await noi("KHÔI", "Vậy hôm nay mình tới tháp trước, đừng đợi nó gọi.")
	await noi("BẠCH TỐ TRINH", "…Chưa lần nào ta nghĩ tới việc ấy. Đi. Trong tháp nóng quá thì gọi ta, ta mượn nước hồ.", "Đi! Đánh tháp mà khó quá thì gọi ta, ta dâng nước hồ lên.")
	await _next("bachxa", 41)

func _loi_phong() -> void:
	if troi.on:
		troi.set_hour(18.5)
	await say("", "Tháp năm tầng, cửa không có tay nắm. Một nhà sư đứng thẳng như cây trượng trong tay ông.")
	await noi("PHÁP HẢI", "Thí chủ dừng bước. Người và yêu, mỗi bên một lối. Luật là thế.")
	await say("KHÔI", "Cô ấy có hại ai đâu ạ.")
	await say("PHÁP HẢI", "Bần tăng biết.")
	await say("KHÔI", "Thầy biết mà thầy vẫn nhốt?")
	await say("PHÁP HẢI", "Nới cho một người vì người ấy tốt, mai kẻ khác tới cũng bảo mình tốt. Bần tăng không đọc được lòng người. Nên bần tăng giữ luật.")
	await noi("BẠCH TỐ TRINH", "Thầy từng hứa: bao giờ tháp Lôi Phong đổ thì ta được ra. Thầy còn nhớ không?", "Thầy từng hứa: tháp đổ thì ta được ra.")
	await noi("PHÁP HẢI", "Nhớ. Lời đã nói thì bần tăng giữ. Nhưng tháp này không đổ.")
	await noi("LÃO DỞ", "Nghe chưa? Không đổ. Không ai ra, không ai vào, không ai phải tiễn ai. Đẹp thế còn gì.")
	await say("KHÔI", "Ông lại chêm gạch vào đây rồi.")
	await say("LÃO DỞ", "Có vài viên. Ta chỉ giúp cho nó bền.")
	await noi("", "Đánh GẠCH, đừng đánh người: chém trúng tiểu tăng là mình mất máu. Mỗi tầng tháp ra đòn một kiểu, nhìn vùng đỏ mà tránh. Gọi Bạch Tố Trinh dâng nước hồ: tháp chịu đòn gấp đôi.")
	_hide("thap")
	_hide("phaphai")
	_hide("lado")
	arena.hero["pos"] = Vector2(940, 446)
	var won: bool = await fight([["loiphong"]], THAP)
	enter(room, Vector2(940, 440))
	if not won:
		return
	_hide("thap")
	st["stage"] = 42                 # tu day thap chi con dong gach
	await _dim()
	await say("", "Gạch nằm thành một gò thấp. Các chú tiểu phủi bụi, đếm lại nhau, không thiếu ai.")
	await noi("PHÁP HẢI", "Tháp đổ. Bạch thí chủ, mời ra. Từ nay không ai được gọi thí chủ về nữa, kể cả bần tăng.")
	await say("BẠCH TỐ TRINH", "Thầy không giận à?")
	await say("PHÁP HẢI", "Bần tăng giữ luật suốt đời. Hôm nay mới biết giữ một lời hứa còn khó hơn. (chắp tay) Cũng nhẹ hơn.")
	await say("", "Bên cầu gãy có người chống gậy đi ra, vừa đi vừa gọi. Cô áo trắng đứng yên, để cho người ta tới.")
	await say("", "Dưới móng tháp, chỗ viên gạch cuối cùng, có một mảnh ngọc xanh. Áp vào tai nghe như có người vừa dặn xong một câu.")
	await noi("", "Khôi nhặt được Mảnh Ngọc.")
	await noi("LÃO DỞ", "Hứa với hẹn. Người ta cứ hứa rồi đi tìm nhau, mệt chết. Bà cậu còn khéo hơn: bà ấy hứa với ta.", "Hứa với hẹn, mệt chết. Mà cậu biết không, bà cậu cũng hứa với ta đấy.")
	await noi("KHÔI", "Bà cháu… quen ông?")
	await noi("LÃO DỞ", "Mười tám năm. Bà ấy giữ lời giỏi lắm, chưa sai một tối nào.")
	await noi("KHÔI", "Bà hứa cái gì?")
	await noi("LÃO DỞ", "Về mà hỏi. Nhưng hỏi rồi thì phải nghe cho hết đấy. Nhà cậu có ai chịu nghe cho hết bao giờ đâu.")
	_hide("lado")
	await say("", "Lão đi vào bụi gạch. Bụi lắng xuống thì không thấy lão nữa. Khôi áp Mảnh Ngọc vào ngực, nó ấm lên đúng theo nhịp tim.")
	if st["nghe"].has("tin_ke"):
		await noi("NGƯU LANG", "Cậu tái mặt rồi. Chuyện mảnh thứ mười, cậu đã kể thì cả đoàn cùng nghĩ. Đừng ôm một mình.")
	elif st["nghe"].has("tin_giau"):
		await noi("NGƯU LANG", "Cậu tái mặt rồi. Có gì giấu bọn tôi thì cứ giấu, nhưng đừng giấu lâu quá.")
	await noi("KHÔI", "…Bà nói gì cũng chỉ nói một nửa. Bao giờ về, cháu sẽ hỏi nốt nửa kia.")
	await noi("BẠCH TỐ TRINH", "Chàng khỏe rồi, chàng bảo ta cứ đi cho trọn nghĩa. Hẹn mùa hoa sen thì về.", "Chồng ta khỏe rồi. Ta đi với cậu cho trọn nghĩa.")
	_stage(42)
	enter(room, arena.hero["pos"])
	var n := left_side().filter(func(k: String) -> bool: return k in ["moclan", "truongchi", "chucanh"]).size()
	await noi("", "HẾT CHƯƠNG 7. Trong gùi đã có bảy mảnh trời và hòn Đá Mồi." + (" Còn %d người chưa đi cùng: tìm ở giữa Chân Trường Thành, bên con đò ở Bến Đò Trăng và góc tây nam Tây Hồ." % n if n > 0 else "") + " Muốn đi tiếp thì ra lối phía nam Tây Hồ: đêm nào dưới ấy cũng có một ngọn đèn lồng đi qua đi lại.")

func _tap_tran() -> void:
	await say("", "Một viên tướng trẻ xếp đá thành hàng quân, lùi lại ngắm, rồi xếp lại từ đầu. Bên hông có cái thoi dệt cửi.")
	await noi("MỘC LAN", "Đừng hỏi ta là trai hay gái. Hỏi ta đánh thế nào.")
	await say("KHÔI", "Chị đánh thế nào ạ?")
	await say("MỘC LAN", "…Vừa bảo đừng hỏi. (cười) Sao biết?")
	await say("KHÔI", "Cái thoi. Bà cháu cũng giắt kim bên hông như thế.")
	await say("MỘC LAN", "Tên cha ta có trong sổ lính. Cha già, em nhỏ, ngựa thì ta mua được. Ta hứa với cha đúng một câu: con về.")
	await noi("MỘC LAN", "Muốn về thì không được đánh một mình. Vào trận với ta: đứng sát ta mà đánh, rời hàng là yếu.", "Ta hứa với cha là ta sẽ về. Muốn về thì phải biết giữ hàng. Tập với ta một trận.")
	await noi("", "Đứng TRONG VÒNG TRÒN quanh Mộc Lan thì đòn mạnh hẳn, ra ngoài thì yếu đi. Nàng vừa đánh vừa di chuyển, bám cho kịp. Hạ đủ mười hai quân tập.")
	_hide("moclan")
	arena.hero["pos"] = spot("moclan") + Vector2(-28, 12)
	var won: bool = await fight([["giatran", "giatran"]], {"kind": "tran", "mid": spot("moclan")})
	enter(room, spot("moclan") + Vector2(-30, 14))
	if not won:
		return
	await noi("MỘC LAN", "Được. Ngươi liếc sang ta tám lần. Trong trận, thế gọi là tin nhau.")
	await say("KHÔI", "Mười hai năm mà không ai biết chị là con gái à?")
	await say("MỘC LAN", "Có ông bếp biết. Ông ấy lẳng lặng để phần ta một chậu nước nóng, suốt mười hai năm, không nói với ai. Người như thế mới gọi là anh em.")
	await noi("MỘC LAN", "Cha còn đợi, nhưng đường về đi ngang chỗ cậu. Ta đi cùng. Cậu cũng phải hứa: có ngày về nhà.", "Ta đi cùng cậu. Nhưng cậu cũng phải hứa: có ngày về nhà.")
	await noi("KHÔI", "…Cháu hứa.")
	await _next("moclan", 0)

func _tieng_hat() -> void:
	if troi.on:
		troi.set_hour(22.0)
	await say("", "Con đò không người chèo mà vẫn lững lờ. Trên mũi đò có cái chén ngọc. Người ngồi cạnh nó trong suốt như sương.")
	await noi("TRƯƠNG CHI", "Cậu nhìn mặt tôi mà không quay đi à?")
	await say("KHÔI", "Cháu ở núi. Mặt gấu cháu còn nhìn quen.")
	await say("TRƯƠNG CHI", "(cười, lần đầu) Nàng nghe tôi hát mà ốm vì thương. Gặp mặt thì hết ốm. Người ta bảo thế là khỏi.")
	await noi("TRƯƠNG CHI", "Tôi đi rồi, còn lại cái chén này. Tiếng hát thì vương khắp bến, chưa biết về đâu.")
	if await choose(["Để cháu gom tiếng hát về cho chú.", "Thôi chú quên cô ấy đi."]) == 1:
		await noi("TRƯƠNG CHI", "Cậu nói phải. (hát to hơn, buồn hơn, cả bến không ai ngủ được)")
		return
	await noi("", "Cầm chén ngọc, lần theo NỐT NHẠC: nốt bay tới từ đâu thì tiếng hát ở đó. Tới đúng chỗ, đứng yên một nhịp để hứng. Đủ bốn chỗ. Trúng đòn là chén nứt.")
	arena.hero["pos"] = Vector2(720, 440)
	var won: bool = await fight([["thuytoc"]], {"kind": "dotrang", "mid": Vector2(720, 430)})
	enter(room, spot("truongchi") + Vector2(-28, -8))
	if not won:
		return
	await say("", "Rót nước vào chén, thấy có con đò nhỏ xíu chèo quanh đáy. Bên kia sông, một ô cửa sổ sáng đèn.")
	await say("MỴ NƯƠNG", "(từ ô cửa sáng đèn) Chàng ơi. Hôm ấy em quay đi. Em xin lỗi. Chàng hát nốt được không? Lần này em nghe hết.")
	await say("", "Trương Chi hát. Lần này có cả đoạn cuối. Một giọt nước mắt rơi vào chén, và chén tan ra, nhẹ như thở.")
	await noi("TRƯƠNG CHI", "Nàng nghe hết rồi. Hóa ra tôi chỉ cần có thế.")
	await say("KHÔI", "Giờ chú đi đâu?")
	await noi("TRƯƠNG CHI", "Đò còn, mái chèo còn. Bến nào cậu qua mà vắng quá thì gọi, tôi hát cho.", "Bến nào vắng quá thì cậu gọi, tôi hát cho. Ta đi.")
	await _next("truongchi", 0)

func _dua_thu() -> void:
	await say("", "Một thư sinh mặt mũi sáng sủa đi đi lại lại, tay cầm lá thư. Mỗi vòng lại thở dài một tiếng, đều như đếm.")
	await noi("CHÚC ANH ĐÀI", "Ta ví hai người như đôi uyên ương, huynh ấy bảo ta làm văn lạc đề.")
	await say("KHÔI", "Thì chị nói thẳng đi.")
	await say("CHÚC ANH ĐÀI", "Nói thẳng thì ta là con g… Khoan. Ai bảo cậu ta là con gái?")
	await say("KHÔI", "Chị vừa bảo.")
	await noi("CHÚC ANH ĐÀI", "Ba năm chung một bàn học, huynh ấy không nhìn ra. Cậu gặp ta chưa ấm chỗ. …Huynh ngốc thật.")
	await noi("CHÚC ANH ĐÀI", "Mai nhà họ Mã sang rước dâu. Lá thư này phải tới tay huynh ấy trước đó.", "Mai nhà họ Mã rước dâu rồi. Lá thư này phải tới tay Lương huynh trước đó.")
	if await choose(["Để cháu đưa thư, hai người tự nói với nhau.", "Để cháu nói hộ chị cho nhanh."]) == 1:
		await noi("CHÚC ANH ĐÀI", "Lời của ta, sao lại để cậu nói? Ta đợi ba năm rồi, đợi thêm một đoạn đường cũng được!")
		return
	await noi("", "Đưa thư sang đầu phía ĐÔNG. TRỐNG đang đánh thì chạy. Trống DỨT là gia nhân ngó quanh: nấp sát sau kiệu hoa. Bị thấy bốn lần thì hỏng việc.")
	arena.hero["pos"] = spot("chucanh") + Vector2(24, 6)
	var won: bool = await fight([[]], {"kind": "kieu", "mid": spot("chucanh"), "a": spot("chucanh"), "b": spot("thu_b")})
	if not won:
		enter(room, spot("chucanh") + Vector2(26, 8))
		return
	enter(room, spot("thu_b") + Vector2(-24, 6))
	await say("LƯƠNG SƠN BÁ", "Thư của Chúc hiền đệ? (đọc) …Uyên ương. Giếng nước. Tượng Quan Âm. (đọc lại) Trời ơi. Trời ơi, ta ngốc thật.")
	await say("KHÔI", "Chị ấy cũng bảo thế ạ.")
	await _dim()
	await say("", "Không ai kịp nghe hai người nói gì. Chỉ thấy từ bụi hoa bên hồ có đôi bướm bay lên, không con nào bay trước.")
	enter(room, spot("chucanh") + Vector2(26, 8))
	await noi("CHÚC ANH ĐÀI", "Nói được rồi. Một câu mà mất ba năm.")
	await say("CHÚC ANH ĐÀI", "Chuyện ta ai cũng biết kết ra sao. Nhưng đoạn giữa này là của bọn ta, hôm nay mới có.")
	await noi("CHÚC ANH ĐÀI", "Ta đi với cậu một quãng. Huynh ấy bảo sẽ đợi. Lần này thì biết là đợi ai rồi.")
	await _next("chucanh", 0)

# ---------- chuong 8: Nui Yeu Ma ----------
const HOA := {"kind": "hoabi", "mid": Vector2(820, 395), "ra": Vector2(820, 350)}
const LADO_VE := Vector2(940, 340)

func _diem(k: String) -> Array:          # cac diem rieng cua ban do: tru den, loi di, cua nha, guong
	return maps[room][k].map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))

func _ch8(id: String) -> void:
	match id:
		"thien": await _chua_dem()
		"chungquy": await _truong_thi()
		"vuongthat": await _ganh_cui()
		"vuongsinh": await _bon_guong()
		"hoabi": await _hoa_bi()
		"thanhdanh": await _con_de()
		"duoinien": await _duoi_nien()

func _chua_dem() -> void:
	if troi.on:
		troi.set_hour(22.0)
	await say("", "Chùa không có sư. Cỏ mọc cao tới bậc thềm, vậy mà trước cửa có người thắp đèn lồng đứng chờ, như đã hẹn ai.")
	await noi("NHIẾP TIỂU THIẾN", "Vàng đây, cầm đi.")
	if await choose(["Cháu ở núi, vàng để làm gì?", "Cháu xin một thỏi thôi."]) == 1:
		await noi("", "Thỏi vàng vừa chạm tay đã hóa thành khúc xương, lạnh buốt tới khuỷu.")
		await noi("NHIẾP TIỂU THIẾN", "Trả lại đây. Ai cũng cầm, nên chưa ai thấy được trời sáng.")
		return
	await noi("NHIẾP TIỂU THIẾN", "(cười, lần đầu cười thật) Thế thì ngươi sống được qua đêm.")
	await say("KHÔI", "Vàng này là bẫy ạ?")
	await say("NHIẾP TIỂU THIẾN", "Là khúc xương. Mỗ Mỗ bắt ta đem mời khách. Ai cầm thì bà ấy ăn. Ta mời đẹp lắm, nên bà ấy chưa đói bữa nào.")
	await say("KHÔI", "Sao chị không bỏ đi?")
	await noi("NHIẾP TIỂU THIẾN", "Cốt ta chôn ngay dưới rễ bà ấy. Rễ quấn tới đâu, ta đi được tới đó. Muốn đi hẳn thì phải dời mộ, trong đêm, trước khi bà ấy tỉnh.", "Cốt ta chôn dưới rễ Mỗ Mỗ Cây. Giúp ta dời mộ sang gò phía đông, trước khi bà ấy tỉnh.")
	await noi("", "Ôm hũ cốt, đi trong VÙNG SÁNG của đèn lồng. Đèn nhỏ dần: gặp ĐÈN ĐÁ thì đứng cạnh mà thắp, đèn lồng sẽ sáng lại. Rễ sợ ánh sáng, đánh trong vùng sáng thì đau hơn.")
	arena.hero["pos"] = spot("thien") + Vector2(-20, 26)
	_hide("thien")
	var won: bool = await fight([["remo"]], {"kind": "domo", "mid": spot("thien"), "lo": _diem("lo"), "tru": _diem("tru")})
	if not won:
		enter(room, spot("thien") + Vector2(-28, 26))
		return
	enter(room, spot("molanh") + Vector2(-34, 6))
	await _dim()
	await say("", "Gò đất cao, quay về hướng mặt trời mọc. Khôi lấp nắm đất cuối cùng. Phía sau, cả cây cổ thụ nghiến rễ ken két mà không với tới.")
	await say("NHIẾP TIỂU THIẾN", "Ở đây nghe được tiếng gà.")
	await say("KHÔI", "Gà gáy thì sao ạ?")
	await noi("NHIẾP TIỂU THIẾN", "Thì trời sáng. Lâu rồi ta chỉ biết trời sáng qua việc phải trốn.")
	await noi("NHIẾP TIỂU THIẾN", "Cả núi này sống bằng cái đẹp. Đẹp quá thì nhìn xuống chân nó: ma không có bóng.", "Núi này thấy đẹp thì đừng tin vội. Nhìn xuống chân: ma không có bóng.")
	await say("KHÔI", "Chị cũng không có bóng.")
	await noi("NHIẾP TIỂU THIẾN", "Ừ. Nên ta mới nói cho ngươi biết trước. Trường thi bên kia đang ồn lắm, có ông râu xồm đòi khám từng người.")
	await _next("thien", 43)

func _truong_thi() -> void:
	if troi.on:
		troi.set_hour(21.0)
	await say("", "Trường thi bỏ hoang mà đêm nào cũng có người ngồi viết. Giữa sân, một ông mặt đen râu xồm đang trừng mắt nhìn từng gầm chõng.")
	await noi("CHUNG QUỲ", "Quỷ đâu, ra đây!")
	await say("KHÔI", "(giật mình) Ông… ông là quỷ ạ?")
	await say("CHUNG QUỲ", "Ta bắt quỷ! Mặt này trông giống quỷ lắm hả?")
	await say("KHÔI", "Dạ… hơi giống.")
	await noi("CHUNG QUỲ", "Ha! Ngươi thật thà. Năm xưa ta thi đỗ đầu. Vua ngẩng lên thấy mặt ta, gạch tên ta đi. Bài thì vua chưa đọc.", "Năm xưa ta thi đỗ đầu. Vua thấy mặt ta xấu, gạch tên. Bài thì chưa đọc.")
	await say("KHÔI", "Thế ông có giận không?")
	await say("CHUNG QUỲ", "Giận chứ. Nên từ đó không đứa nào được gian lận trước mặt ta. Đời đã chấm sai ta một lần, ta không để nó chấm sai người khác.")
	await noi("CHUNG QUỲ", "Có bầy Quỷ Tráo Bài trà trộn trong đám học trò: đánh cắp bài hay, nhét bài dở vào. Mắt ta nóng quá, nhìn ai cũng ra quỷ. Ngươi nhìn hộ ta.", "Quỷ Tráo Bài đang trà trộn trong đám học trò. Ngươi tinh mắt, tìm hộ ta.")
	await noi("", "Trăng sáng thì ai cũng có BÓNG in dưới đất, riêng quỷ thì không. Tới gần kẻ KHÔNG CÓ BÓNG mà đánh. Mây che trăng thì đợi. Đánh nhầm học trò bốn lần là bị đuổi ra. Đủ sáu quỷ.")
	_hide("chungquy")
	arena.hero["pos"] = Vector2(430, 350)
	var won: bool = await fight([["quytrao"]], {"kind": "soibong", "mid": Vector2(430, 345)})
	enter(room, spot("chungquy") + Vector2(0, 32))
	if not won:
		return
	await _dim()
	await say("", "Bài bị tráo được trả về đúng chõng. Đám học trò nhìn nhau, rồi cúi xuống viết tiếp. Không ai để ý trời sắp sáng.")
	await say("HỌC TRÒ GIÀ", "Tôi thi hai mươi năm, năm nào cũng trượt. Hóa ra không phải tại tôi dốt.")
	await noi("CHUNG QUỲ", "Viết cho xong đi. Lần này có người đọc.")
	await noi("KHÔI", "Ông sẽ đọc hết ạ?")
	await noi("CHUNG QUỲ", "Từng chữ. Đẹp hay xấu ta cũng đọc hết rồi mới chấm. Khó gì đâu, chẳng qua người ta lười.", "Từng chữ. Đẹp hay xấu, ta đọc hết rồi mới chấm.")
	await noi("CHUNG QUỲ", "Bắt được con quỷ cuối, nó khai có kẻ đặt nó vẽ mặt người. Kẻ ấy ở phía đông, sau Núi Lao. Đi! Chấm bài thì để tối.")
	await _next("chungquy", 44)

func _ganh_cui() -> void:
	await say("", "Một anh trán còn vết u tím đang ngồi thở cạnh đống củi. Trên đầu dốc có cái bếp, khói lên thẳng tắp.")
	await noi("VƯƠNG THẤT", "Suỵt. Ta đang học đi xuyên tường.")
	await say("KHÔI", "Học bằng cách gánh củi ạ?")
	await say("VƯƠNG THẤT", "Ta cũng hỏi thầy đúng câu ấy. Thầy bảo: gánh đi.")
	await say("KHÔI", "Trán anh sao thế?")
	await noi("VƯƠNG THẤT", "Lần trước ta học được rồi. Về nhà khoe vợ, chạy ba bước, húc đầu vào tường. Cả làng tới xem.", "Lần trước học được rồi, về khoe vợ, húc luôn đầu vào tường. Nay ta lên xin học lại.")
	await say("VƯƠNG THẤT", "Thầy không mắng. Thầy chỉ xuống đống củi. Năm chuyến, mà ta cứ gánh tới chuyến thứ ba lại hỏi bao giờ thì xong, thế là đếm lại từ đầu.")
	if await choose(["Cháu gánh với anh, không hỏi nữa.", "Hay mình lẻn vào bếp xem trộm thần chú?"]) == 1:
		await noi("VƯƠNG THẤT", "Ta xem rồi. Đọc thuộc lòng rồi. Vết u này là từ đó mà ra đấy.")
		return
	await noi("", "Ôm củi ở CHÂN DỐC, đem lên BẾP ở đầu dốc, đủ năm chuyến. Khúc gỗ lăn thẳng từ trên xuống: thấy vệt đỏ thì bước sang bên. Trúng gỗ là rơi mất bó củi.")
	_hide("vuongthat")
	arena.hero["pos"] = Vector2(290, 326)
	var won: bool = await fight([["gachoi"]], {"kind": "ganhcui", "mid": Vector2(400, 240), "a": Vector2(250, 330), "b": Vector2(560, 160)})
	enter(room, spot("vuongthat") + Vector2(30, 6))
	if not won:
		return
	await say("", "Củi xếp đầy bếp. Vương Thất phủi tay, quay đi lấy nước rửa mặt, đi thẳng qua vách bếp rồi vòng lại.")
	await say("KHÔI", "Anh vừa…")
	await say("VƯƠNG THẤT", "Vừa gì?")
	await say("KHÔI", "Anh vừa đi xuyên tường.")
	await noi("VƯƠNG THẤT", "(sờ trán, không có vết u mới) …À. Hóa ra lúc không nghĩ tới nó thì nó được.")
	await noi("KHÔI", "Anh có về khoe chị ấy nữa không?")
	await noi("VƯƠNG THẤT", "Lần này ta không khoe. Ta về bổ củi cho nàng, rồi đi với cậu. Mà bên kia núi có nhà người họ hàng xa của ta. Dạo này anh ấy đóng cửa suốt, vợ gõ cũng không mở.", "Lần này ta không khoe. Bên kia núi có người họ hàng của ta đóng cửa suốt, vợ gõ cũng không mở. Đi xem sao.")
	await _next("vuongthat", 45)

func _bon_guong() -> void:
	if troi.on:
		troi.set_hour(19.0)
	await say("", "Nhà rất đẹp, đèn lồng đỏ sáng trưng, mà gương trong nhà cái nào cũng úp mặt vào tường. Một chàng thư sinh đứng chắn trước cửa.")
	await noi("VƯƠNG SINH", "Nàng hiền lắm.")
	await say("KHÔI", "Cháu đã hỏi gì đâu ạ?")
	await say("VƯƠNG SINH", "Ai tới cũng hỏi. Ta gặp nàng ngoài đường, khuya, một mình ôm tay nải khóc. Ta đưa về thư phòng. Có thế thôi.")
	await noi("MỎ VÀNG", "(nhại) Vẽ thêm lông mày. Vẽ thêm lông mày.")
	await say("VƯƠNG SINH", "Con chim nói gì thế?")
	await say("KHÔI", "Nó chỉ nhại lại thôi ạ. Nó nghe thấy ở đâu thì nói y như thế.")
	await noi("VƯƠNG SINH", "(tái mặt) …Đêm nào trong phòng cũng có tiếng mài mực. Ta hỏi, nàng bảo nàng viết thư cho mẹ.")
	await noi("KHÔI", "Sao gương trong nhà úp hết vào tường thế chú?")
	await noi("VƯƠNG SINH", "Nàng bảo chói. …Vợ ta bảo: người không dám soi gương thì mình phải soi hộ. Ta mắng vợ. Ta mắng vợ ba hôm rồi.", "Nàng bảo chói mắt. Vợ ta bảo phải soi, ta lại mắng vợ. Cậu… cậu mở gương hộ ta được không?")
	await noi("", "Đứng cạnh từng tấm gương để xoay mặt nó ra, đủ bốn tấm. Nàng sẽ đuổi theo: đánh không ăn thua, đừng để nàng chạm vào. Gương đã mở soi trúng nàng thì nàng phải dừng lại che mặt.")
	arena.hero["pos"] = Vector2(820, 470)
	var won: bool = await fight([["damuc"]], {"kind": "guong", "mid": Vector2(820, 395), "guong": _diem("guong")})
	enter(room, spot("vuongsinh") + Vector2(30, 10))
	if not won:
		return
	await _dim()
	await say("", "Bốn tấm gương cùng sáng. Trong gương chỉ có một tấm da người treo trên lưng ghế, và cây bút còn ướt mực.")
	await say("VƯƠNG SINH", "Ta… ta đã rót trà cho nó.")
	await say("VỢ VƯƠNG SINH", "(đứng ở cửa từ lâu) Chàng có bỏng tay không?")
	await say("VƯƠNG SINH", "Nàng không mắng ta à?")
	await say("VỢ VƯƠNG SINH", "Có. Nhưng để mai.")
	await noi("VƯƠNG SINH", "Ta nhìn nhầm một lần rồi. Nó còn ở ngoài sân, đang vẽ lại mặt khác. Để ta đi với cậu: mực nó vẽ, ta vẩy mực cho trôi.", "Ta nhìn nhầm một lần rồi. Nó đang ở ngoài sân vẽ mặt khác. Lúc đánh nó thì gọi ta, ta vẩy mực cho trôi mặt nạ.")
	await noi("VƯƠNG SINH", "Nhớ hộ ta: nó mà đeo mặt người quen thì đừng đánh cái mặt. Đánh tấm da.")
	await _next("vuongsinh", 46)

func _doi_mat(look: String) -> void:      # Hoa Bi doi mat ngay truoc mat Khoi
	for t in things:
		if t["id"] == "hoabi":
			t["look"] = look
			lop.hien("tan", t["pos"], 0.6, {"kind": "", "r": 16.0, "he": "Mộc", "col": Color("#f4d8c4")})

func _hoa_bi() -> void:
	if troi.on:
		troi.set_hour(23.0)
	await say("", "Người đẹp ngồi quay lưng, soi mặt xuống vũng mực, vẽ rất chậm. Vẽ xong, người ấy quay lại.")
	_doi_mat("ba")
	await say("", "Là bà Lả. Cả nốt ruồi bên má, cả cái khăn vấn lệch.")
	await noi("“BÀ LẢ”", "Về đi cháu. Đừng đi nữa. Bà kể nửa chuyện cho nghe.")
	await say("", "Đúng giọng bà. Đúng cả tiếng ho nhỏ trước khi kể.")
	if await choose(["Bà cháu chưa bao giờ bảo cháu đừng đi.", "…Bà ơi, cháu mệt quá."]) == 1:
		await noi("“BÀ LẢ”", "Mệt thì ngồi xuống. Ngồi xuống đây là hết mệt.")
		await noi("MỎ VÀNG", "Không có bóng! Không có bóng! Về đi, về đi!")
		await noi("", "Khôi giật mình lùi lại. Suýt nữa thì ngồi xuống.")
		_doi_mat("hoabi")
		return
	await noi("KHÔI", "…Bà cháu bảo đừng nghe đến hết chuyện của cháu. Bà giấu cháu nhiều thứ. Nhưng bà chưa bao giờ bảo đừng đi.", "Bà cháu giấu cháu nhiều thứ. Nhưng bà chưa bao giờ bảo đừng đi. Bà không phải bà cháu.")
	await say("", "Nụ cười trên mặt “bà” đứng yên lâu quá. Từ khóe miệng, một đường nứt chạy lên tới thái dương.")
	_doi_mat("hoabi")
	await noi("HỌA BÌ", "Người ta thường không hỏi. Người ta thấy mặt mình thương là chạy tới.")
	await noi("", "Đoạn đầu nó dùng tóc, kim và lụa. Đoạn hai nó tách làm ba: con thật KHÔNG CÓ BÓNG. Đoạn ba nó đeo mặt bà: đừng đánh mặt bà, đánh TẤM DA đang bay. Đúng lúc nó đội lốt mà gọi Vương Sinh thì mặt vẽ trôi hết, đánh đau hơn.")
	_hide("hoabi")
	_hide("lado")
	arena.hero["pos"] = Vector2(820, 470)
	var won: bool = await fight([["hoabi"]], HOA)
	enter(room, Vector2(820, 470))
	if not won:
		return
	_hide("hoabi")
	_hide("lado")
	await _dim()
	await say("", "Tấm da rơi xuống sân, nhẹ như chiếc áo phơi. Người đứng đó thấp bé, mặt trơn, chưa có mắt mũi gì. Nó lấy tay che mặt.")
	await noi("KHÔI", "Mặt bà cháu, sao ngươi vẽ giống thế?")
	await noi("HỌA BÌ", "Ta không gặp bà cậu. Có ông lão hay cười ngồi tả cho ta vẽ. Tả từng nếp nhăn. Tả tới đôi mắt thì ông ấy nghỉ một lúc lâu mới tả tiếp.", "Có ông lão hay cười ngồi tả cho ta vẽ, tả từng nếp nhăn.")
	things.append({"id": "lado", "name": "Lão Dở", "pos": LADO_VE, "look": "lado"})
	await noi("LÃO DỞ", "Mười tám năm nhìn nhau qua một bếp lửa thì tả gì chẳng đúng.")
	await noi("KHÔI", "Ông định lừa cho cháu quay về à?")
	await noi("LÃO DỞ", "Ta định cho cậu một cái cớ. Về mà nghe bà kể nửa chuyện, tối nào cũng thế, mãi mãi. Có gì xấu? Đi tới cuối chuyện thì cậu được cái gì?", "Ta cho cậu cái cớ để về. Tối nào cũng nghe bà kể nửa chuyện, mãi mãi. Có gì xấu?")
	if await choose(["Được biết. Biết rồi cháu mới chọn.", "Cháu cũng không chắc nữa."]) == 0:
		await noi("LÃO DỞ", "(im một lúc) …Bà ấy cũng nói y như cậu. Hồi bà ấy còn dám hỏi.")
	else:
		await noi("LÃO DỞ", "Thật thà. (cười, nhưng không ra tiếng) Không chắc mà vẫn đi. Giống bà ấy hồi trẻ quá.")
	await say("", "Lão nhặt cây bút trên sân, ngắm một lát rồi bỏ vào tay áo, đi khuất sau bình phong.")
	_hide("lado")
	await say("", "Chỗ tấm da rơi có một mảnh tối, mỏng như lá. Đặt lên lòng tay thì bàn tay bỗng có thêm một cái bóng.")
	await noi("", "Khôi nhặt được Mảnh Bóng.")
	await say("KHÔI", "Dưới trăng ai cũng có bóng đổ. …Cháu cũng có. Nhạt hơn mọi người một tí.")
	await noi("NHIẾP TIỂU THIẾN", "Nhạt cũng là có. Ta nhìn từ đầu tới giờ rồi.")
	if st["nghe"].has("tin_ke"):
		await noi("VƯƠNG SINH", "Cậu là mảnh trời hay là người thì cái bóng ấy vẫn chạy theo cậu, chứ có chạy theo ai đâu.")
	elif st["nghe"].has("tin_giau"):
		await noi("VƯƠNG SINH", "Cậu nhìn xuống chân mình lâu quá đấy. Có gì muốn nói thì nói. Ta giấu trong thư phòng một lần, biết nó nặng thế nào rồi.")
	await noi("HỌA BÌ", "Ta… vẽ cái mặt của ta, được không? Xấu cũng được.")
	await noi("KHÔI", "Được chứ. Vẽ xong thì soi gương nhé.")
	_stage(47)
	enter(room, arena.hero["pos"])
	var n := left_side().filter(func(k: String) -> bool: return k in ["thanhdanh", "duoinien"]).size()
	await noi("", "HẾT CHƯƠNG 8. Trong gùi đã có tám mảnh trời và hòn Đá Mồi." + (" Còn %d người chưa đi cùng: tìm trong bãi cỏ phía nam Trường Thi và giữa xóm nhỏ ở Núi Lao." % n if n > 0 else "") + " Từ lối phía đông Trang Họ Vương có gió mặn thổi vào, mùi biển.")

func _con_de() -> void:
	await say("", "Một ông gầy gò bò trong cỏ, tai áp sát đất. Bên hông treo cái ống tre khoét lỗ.")
	await noi("THÀNH DANH", "Khẽ chân. Nó vừa gáy.")
	await say("KHÔI", "Ai gáy hả bác?")
	await say("THÀNH DANH", "Con dế. Trên kinh thích xem chọi dế, quan bắt mỗi nhà nộp một con. Không có thì nộp trâu, nộp ruộng.")
	await say("THÀNH DANH", "Tôi tìm được một con. Thằng bé nhà tôi mở nắp hũ ra xem, dế nhảy mất. Nó sợ quá, nằm li bì ba hôm nay chưa dậy.")
	await noi("THÀNH DANH", "Từ hôm ấy tối nào cũng có con dế này về gáy trước cửa. Bé tí. Tôi đuổi nó chạy, tôi quay về thì nó lại theo.", "Quan bắt nộp dế, con tôi sợ quá nằm mê ba hôm nay. Tối nào con dế này cũng về gáy trước cửa nhà tôi.")
	if await choose(["Để cháu bắt thật nhẹ, không làm nó đau.", "Bắt con to hơn mà nộp, bác ạ."]) == 1:
		await noi("THÀNH DANH", "Con to thì dễ. Nhưng con này… nó nghe tiếng tôi thì nín gáy. Y như thằng bé lúc bị mắng.")
		return
	await noi("", "Dế nhảy khi mình tới gần, nhảy xong thì nghỉ một nhịp. DỒN nó vào góc rồi bước tới. Đừng lăn, đừng chém gần nó. Gà chọi rình mổ thì đuổi gà ra trước. Bắt được ba lần thì nó chịu.")
	_hide("thanhdanh")
	arena.hero["pos"] = Vector2(790, 540)
	var won: bool = await fight([["gachoi"]], {"kind": "batde", "mid": Vector2(850, 545)})
	enter(room, spot("thanhdanh") + Vector2(-30, 8))
	if not won:
		return
	await noi("THÀNH DANH", "Bé thế này thì chọi với ai. (đưa lên tai) …Nó gáy đúng cái nhịp thằng bé hay gõ bát.")
	await _dim()
	await say("", "Con dế nhảy lên đầu con gà chọi to nhất, bám chặt vào mào. Con gà quay ba vòng, rồi bỏ chạy.")
	await say("THẰNG BÉ", "(chạy từ xóm tới, tóc còn rối) Bố ơi! Con mơ con đánh nhau với gà! Con thắng!")
	await say("", "Ông ôm con. Không ai nhắc tới chuyện nộp dế nữa.")
	await noi("KHÔI", "Bé mà lì ghê bác nhỉ.")
	await noi("THÀNH DANH", "Nó nhỏ mà lì. Tôi thì to mà nhát. Từ nay ai bắt nộp gì vô lý, tôi hỏi lại đã. Con dế này đi theo cậu, tôi đi theo nó.", "Nó nhỏ mà lì. Con dế này muốn đi theo cậu, thế thì tôi đi theo nó.")
	await _next("thanhdanh", 0)

func _duoi_nien() -> void:
	if troi.on:
		troi.set_hour(20.0)
	await say("", "Cả xóm đóng cửa, tắt đèn, dắt nhau lên núi trốn. Còn đúng một ông già ngồi giữa sân, cắt giấy đỏ.")
	await noi("NGƯỜI ĐUỔI NIÊN", "Đi trốn thì mang theo cơm nắm nhé. Trên ấy lạnh.")
	await say("KHÔI", "Trốn ai hả ông?")
	await say("NGƯỜI ĐUỔI NIÊN", "Con Niên. Đêm cuối năm nó xuống, ăn sạch bồ thóc. Trăm năm nay ai cũng trốn, nên trăm năm nay nó vẫn xuống.")
	await say("KHÔI", "Ông không sợ à?")
	await noi("NGƯỜI ĐUỔI NIÊN", "Có. Nhưng năm ngoái ta ngủ quên, không kịp chạy. Thức dậy thấy nó đứng ngoài cửa, run cầm cập, nhìn cái áo đỏ phơi trên dây.", "Năm ngoái ta ngủ quên, thấy nó đứng run cầm cập trước cái áo đỏ phơi trên dây. Hóa ra nó cũng biết sợ.")
	if await choose(["Vậy ông cháu mình dán giấy đỏ cả xóm.", "Cháu với ông trốn lên núi thôi."]) == 1:
		await noi("NGƯỜI ĐUỔI NIÊN", "Ừ, đi đi. Cơm nắm ở kia. Ta ở lại, ta cắt dở mất rồi.")
		return
	await noi("", "Đứng cạnh CỬA NHÀ một nhịp để dán giấy đỏ, treo pháo. Rồi đứng SAU cửa ấy mà nhử: con Niên lao qua là pháo nổ. Mỗi lần nổ phải dán lại. Dọa đủ năm lần.")
	_hide("duoinien")
	arena.hero["pos"] = Vector2(700, 566)
	var won: bool = await fight([["gachoi"]], {"kind": "nien", "mid": Vector2(760, 568), "cua": _diem("cua")})
	enter(room, spot("duoinien") + Vector2(-28, 6))
	if not won:
		return
	await say("", "Con Niên ngồi bệt ở đầu xóm, hai tay ôm tai. Trông nó lúc này giống con chó to hơn là con thú dữ.")
	await say("NGƯỜI ĐUỔI NIÊN", "(để một rá xôi xuống, lùi lại) Đói thì gõ cửa mà xin. Đừng xông vào.")
	await say("", "Nó ngửi rá xôi, nhìn ông, rồi tha cả rá lên núi. Sáng ra, cái rá không nằm úp trước cửa, đã rửa sạch.")
	await _dim()
	await say("", "Dân xóm về, thấy nhà nào cũng còn nguyên. Người ta mặc áo mới, gõ cửa từng nhà hỏi: năm qua có khỏe không.")
	await noi("KHÔI", "Từ nay năm nào cũng làm thế ạ?")
	await noi("NGƯỜI ĐUỔI NIÊN", "Đỏ lên, nổ to vào! Vui thế cơ mà. Lúc đầu là để dọa nó, sau này chắc chẳng ai nhớ là dọa ai. Ta đi với cậu, xem chỗ nào còn tắt đèn.", "Đỏ lên, nổ to vào! Ta đi với cậu, xem chỗ nào còn đang tắt đèn.")
	await _next("duoinien", 0)

func _chong_troi() -> void:
	await say("", "Một ông lão râu tóc bù xù đứng giạng chân, hai tay đẩy lên khoảng không. Không, không phải khoảng không.")
	await noi("BÀN CỔ", "Mỗi ngày ta chống thêm một trượng.")
	await say("KHÔI", "Mỏi thì ông nghỉ một lát đi.")
	await say("BÀN CỔ", "Nghỉ là trời đất dính lại. Hồi còn dính, tối lắm. Ta ngủ trong ấy mười tám nghìn năm, ta biết.")
	await say("KHÔI", "Quê cháu cũng có ông đắp cột chống trời. Đắp xong ông ấy phá cột đi.")
	await say("BÀN CỔ", "Thế à? (cười) Vậy là có ngày được bỏ tay xuống.")
	await noi("BÀN CỔ", "Cậu đỡ bốn góc giúp ta. Ta muốn gãi lưng. Lâu lắm rồi.", "Cậu đỡ bốn góc trời giúp ta một lát. Ta muốn gãi lưng.")
	await noi("", "Bốn góc trời sụt dần. Đứng ngay dưới góc nào thì đẩy góc ấy lên. Để sụp ba lần là thua. Cố cho hết giờ.")
	var o := spot("banco")
	arena.hero["pos"] = o + Vector2(0, 34)
	var won: bool = await fight([["thu5", "cungky"]], {"kind": "chong", "mid": o, "goc4": [o + Vector2(-105, -45), o + Vector2(105, -45), o + Vector2(-105, 45), o + Vector2(105, 45)]})
	enter(room, o + Vector2(30, 24))
	if not won:
		return
	await noi("BÀN CỔ", "(gãi lưng rất lâu) Đấy là việc sướng nhất từ thuở khai thiên.")
	await say("KHÔI", "Ông thử buông tay xem. Trời cao rồi mà.")
	await say("", "Bàn Cổ hé một ngón tay. Rồi cả bàn tay. Trời vẫn ở trên ấy.")
	await noi("BÀN CỔ", "…Nó tự đứng được từ bao giờ thế? Sao không ai bảo ta? Đi, dẫn ta đi xem ở dưới có những gì.", "Trời tự đứng được rồi! Đi, dẫn ta đi xem ở dưới có những gì.")
	await _next("banco", 0)

func _chin_troi() -> void:
	await noi("HẬU NGHỆ", "Mười mặt trời cùng mọc. Ruộng cháy, giếng cạn. Ta bắn hết thì yên.")
	await say("KHÔI", "Bắn hết thì lúa sống bằng gì?")
	await say("HẬU NGHỆ", "…")
	await say("KHÔI", "Quê cháu có người bắn trời để đòi mưa. Trời mưa rồi thì thôi bắn.")
	await noi("HẬU NGHỆ", "Đưa ta đếm lại. Mười, bỏ chín. Cậu nhắc ta dừng tay, ta bắn quen tay rồi.", "Bắn hết thì lúa chết. Mười, bỏ chín, chừa một. Nhớ nhắc ta dừng tay.")
	await noi("", "Hạ CHÍN mặt trời con. Con thứ mười sẽ xin tha: lúc ấy thôi đánh, đứng yên đợi nó bay lên.")
	_hide("haunghe")
	arena.hero["pos"] = Vector2(2400, 262)
	var won: bool = await fight([["mtroi", "mtroi", "mtroi"]], {"kind": "chin", "mid": Vector2(2400, 250)})
	enter(room, spot("haunghe") + Vector2(-26, 20))
	if not won:
		return
	await say("", "Con thứ mười bay lên, lảo đảo, rồi yên vị. Nắng dịu lại. Một con gà ở đâu đó gáy thử.")
	await say("HẬU NGHỆ", "Mũi tên thứ mười ta vẫn cầm đây. Nặng hơn chín mũi kia cộng lại.")
	await noi("HẬU NGHỆ", "Kéo cung thì dễ. Hạ cung xuống mới khó. Ta đi với cậu, có gì còn người nhắc.", "Hạ cung khó hơn kéo cung. Ta đi với cậu, có gì còn người nhắc.")
	await _next("haunghe", 0)

func _nhip_bua() -> void:
	await say("", "Một người không đầu đang múa khiên múa rìu giữa bãi đá. Mắt ở ngực, miệng ở rốn. Miệng ấy đang cười.")
	await noi("HÌNH THIÊN", "Mất đầu chứ chưa mất ý!")
	await say("KHÔI", "Ông… đang đánh ai ạ?")
	await noi("HÌNH THIÊN", "Chẳng còn ai. Đánh mãi thì quên mất đánh ai, chỉ nhớ nhịp. Nào, đứa bé kia, giúp ta một tay?", "Chẳng còn ai để đánh, ta chỉ nhớ nhịp. Giúp ta một tay?")
	if await choose(["Cháu gõ nhịp cùng ông.", "Để cháu đi tìm cái đầu cho ông."]) == 1:
		await noi("HÌNH THIÊN", "Đầu? Có đầu ta chỉ tổ nghĩ ngợi. Ta hỏi nhịp cơ mà. Về nghĩ lại đi!")
		return
	await noi("", "Đứng gần ông. Vòng sáng thu nhỏ lại, chạm vòng vàng thì bấm ĐÁNH. Đủ mười hai nhịp. Về sau nhịp nhanh hơn. Bấm bừa là tự đau tay.")
	arena.hero["pos"] = spot("hinhthien") + Vector2(-32, 6)
	var won: bool = await fight([["hontron"]], {"kind": "nhip", "pos": spot("hinhthien"), "mid": spot("hinhthien")})
	enter(room, spot("hinhthien") + Vector2(-32, 10))
	if not won:
		return
	await say("", "Nhát thứ mười hai ngân rất lâu. Hình Thiên hạ rìu, lần đầu tiên.")
	await say("HÌNH THIÊN", "Thì ra ta không thiếu đối thủ. Ta thiếu người gõ cùng.")
	await noi("HÌNH THIÊN", "Đi! Đường xa thì cứ bước theo nhịp, chân đỡ mỏi.")
	await _next("hinhthien", 0)

func _vet_cay() -> void:
	await say("ẢI LẬC CẬC", "Một đường cày bằng một con suối. Bước một bước là qua một quả đồi.")
	await say("KHÔI", "To thế thì ai ăn được hết thóc của ông?")
	await noi("ẢI LẬC CẬC", "Cả mường. Ta cày xong cánh này thì nằm nghỉ, mà còn dở ba luống. Cậu kéo hộ xem có theo kịp vết chân ta không.", "Còn dở ba luống. Cậu kéo cày hộ, đi theo vết chân ta.")
	await noi("", "Kéo cày theo từng vết chân sáng. Chỗ nào đất gồ lên đỏ là có đá ngầm: tránh ra.")
	_hide("ailac")
	var c := Vector2(230, 540)
	var pts: Array = [c + Vector2(-130, -44), c + Vector2(0, -52), c + Vector2(130, -44), c + Vector2(130, -4), c + Vector2(0, 0), c + Vector2(-130, -4), c + Vector2(-130, 40), c + Vector2(0, 50), c + Vector2(130, 42)]
	arena.hero["pos"] = c + Vector2(-60, -70)
	var won: bool = await fight([["bongr", "horung"]], {"kind": "long", "ten": "Theo vết chân khổng lồ", "mid": c, "pts": pts, "done": 0, "ngam": 1.6, "chan": true})
	enter(room, spot("ailac") + Vector2(40, 10))
	if not won:
		return
	await say("ẢI LẬC CẬC", "Ba luống, thẳng cả ba! Mường Thanh rộng thế cũng là từ mấy luống như thế này mà ra.")
	await say("KHÔI", "Ông để lại vết chân cho người sau biết lối.")
	await noi("ẢI LẬC CẬC", "Ha! Nói hay. Ta đi với cậu. Đi chậm thôi, kẻo giẫm vỡ đồi.")
	await _next("ailac", 0)

func _lung_sau() -> void:
	await say("THỎ THẦN", "Đếm hộ tôi xem đủ cá sấu chưa. Tôi bảo vua sai tôi đếm, chúng nó tin, xếp hàng ngay ngắn kia kìa.")
	await say("KHÔI", "Vua có sai thật không?")
	await noi("THỎ THẦN", "Không. Nhưng tôi phải qua suối. Yếu thì phải nghĩ. Cậu sang thử trước, thấy êm thì quay lại đón tôi.", "Tôi lừa cá sấu xếp hàng rồi. Cậu sang thử, êm thì quay lại đón tôi.")
	await noi("", "Đi trên lưng cá sấu sang bờ PHẢI, quay lại đón Thỏ, rồi cõng sang. Con nào chớp trắng là sắp lặn. Rơi xuống nước thì bị táp.")
	_hide("tho")
	var a := spot("saua")
	var b := spot("saub")
	var sau: Array = []
	for i in 4:
		for j in 3:
			sau.append({"pos": Vector2(836.0 + 48.0 * i, a.y - 46.0 + 46.0 * j + (i % 2) * 12.0), "le": fmod(i * 1.1 + j * 1.7, 5.0)})
	arena.hero["pos"] = a
	var won: bool = await fight([["bongr"]], {"kind": "sau", "sau": sau, "bo": Vector2(818, 990), "a": a, "b": b, "luot": 0, "mid": (a + b) / 2.0})
	if not won:
		enter(room, a + Vector2(-20, 0))
		return
	await say("THỎ THẦN", "Đủ rồi, mười hai con! Vua cảm ơn nhé! (nhảy phốc lên bờ)")
	await say("CÁ SẤU", "…Khoan. Vua nào?")
	await noi("THỎ THẦN", "Chạy thôi cậu! Cho tôi đi cùng, tôi còn nhiều mẹo lắm.")
	await _next("tho", 0)
	enter(room, a + Vector2(-20, 0))

func _nha_rong() -> void:
	await say("ĐĂM NOI", "Không cha mẹ thì có buôn. Buôn nuôi tôi, tôi dựng lại nhà rông cho buôn.")
	await noi("ĐĂM NOI", "Mà cứ dựng xong là quỷ tới phá. Nó sợ mỗi tiếng chiêng, nhưng chỉ lúc nó há miệng hú thì chiêng mới lọt vào.", "Cứ dựng xong nhà rông là quỷ tới phá. Giữ giúp tôi!")
	await noi("", "Giữ nhà rông. Khi quái hiện dấu ! là nó đang há miệng: đứng cạnh chiêng bấm E. Gõ trúng lúc thì nó ngã, đánh đau gấp đôi.")
	if troi.on:
		troi.set_hour(20.0)
	_hide("dnoi")
	var won: bool = await fight([["marung", "marung"], ["marung", "bongr", "horung"], ["marung", "marung"]], {"kind": "giu", "ten": "Giữ nhà rông", "hinh": "", "mid": spot("chieng") + Vector2(100, -44), "pos": spot("chieng") + Vector2(0, 2), "hp": 190.0, "max": 190.0, "trong": 9, "chieng": 0.0, "tuong": "marung", "ten_tuong": "Quỷ Phá Nhà Rông"})
	enter(room, spot("dnoi") + Vector2(20, 24))
	if not won:
		return
	await say("", "Đêm ấy cả buôn thắp lửa dưới mái nhà rông. Chiêng gõ tới khuya, không phải để đuổi ai.")
	await say("ĐĂM NOI", "Hồi bé tôi ngủ dưới gầm nhà này. Giờ tôi giữ nó.")
	await say("KHÔI", "Cháu cũng không biết cha mẹ là ai.")
	await noi("ĐĂM NOI", "Vậy cậu cũng có buôn rồi. Mấy người đi theo cậu đấy, không phải buôn thì là gì?", "Mấy người đi theo cậu, không phải buôn thì là gì? Tôi đi với.")
	await _next("dnoi", 0)

func _quan() -> void:
	await say("LIỄU HẠNH", "Uống nước đi. Không lấy tiền. Lấy một chuyện.")
	await say("KHÔI", "Cháu chỉ biết nửa đầu.")
	await say("LIỄU HẠNH", "(thôi cười) Ai dạy cậu kể thế?")
	await say("KHÔI", "Bà cháu.")
	await noi("LIỄU HẠNH", "…Uống đi. Uống xong giúp ta một việc: ba người khách bỏ quên ba túi tiền. Người nào túi nấy, trả hộ ta.", "Ba người khách bỏ quên ba túi tiền. Người nào túi nấy, trả hộ ta.")
	await noi("", "Lấy túi trước quán, đem tới chỗ có vòng sáng. Bùa giấy thấy tiền là bay tới giật.")
	if not await fight([["bua"]], {"kind": "ganh", "ten": "Trả túi cho khách", "lay": "Nặng tay thật. Của ai thì trả người nấy.", "roi": "Bị giật mất túi!", "quai": "bua", "do": "tui", "mid": Vector2(480, 320), "a": spot("tui"), "b": spot("k1"), "bs": [spot("k1"), spot("k2"), spot("k3")],
			"cau": ["Ơ, còn nguyên! Cậu không mở ra xem à?", "Cái lược của mẹ tôi! Tôi tưởng mất rồi.", "Người tử tế còn nhiều nhỉ. Cảm ơn cậu!"], "need": 3, "done": 0}):
		return
	await noi("LIỄU HẠNH", "Ba người, ba túi, không thiếu đồng nào. À, trong gùi cậu còn một nén vàng kìa.")
	if await choose(["Không phải của cháu. Cháu gửi lại quán.", "Chắc ai thưởng công cho cháu."]) == 1:
		await noi("LIỄU HẠNH", "Thế à. Vậy cậu cầm. Nhưng quán này hết nước rồi.")
		await noi("", "Khôi ngẩng lên: quán đã đóng cửa, nén vàng trong tay hóa ra hòn sỏi. Thử lại xem.")
		return
	await say("LIỄU HẠNH", "Ta ngồi đây ba lần giáng trần, thử không biết bao người. Người trả của thì có. Người trả mà không kể công thì ít.")
	await noi("LIỄU HẠNH", "Khách ăn gì, quán có cả. Dọn hàng thôi, ta đi với cậu một đoạn.", "Trả của mà không kể công, hiếm đấy. Ta đi với cậu một đoạn.")
	await say("LIỄU HẠNH", "Mà nghe gì không? Dưới sông Tô có tiếng ai nghẹn.")
	await _next("hanh", 24)

func _song_to() -> void:
	await noi("TÔ LỊCH", "Có kẻ đóng cọc dưới sông. Ta không thở được.")
	await say("LÃO DỞ", "Ta chỉ đóng cho nó đứng lại. Đứng lại thì không mất.")
	await say("KHÔI", "Ông là ai?")
	await say("LÃO DỞ", "Người kể chuyện. Chuyện nào ta cũng dừng trước lúc buồn. Thế chẳng tốt hơn à?")
	await noi("TÔ LỊCH", "Bảy cọc nối thành sao. Cọc nào sáng thì nhổ cọc ấy. Nhổ nhầm thì cả bảy cùng phóng tia.", "Cọc nào sáng thì nhổ cọc ấy. Nhổ nhầm là cả bảy phóng tia.")
	_hide("tolich")
	_hide("lado")
	arena.hero["pos"] = spot("giua") + Vector2(0, 20)
	var won: bool = await fight([["cocyem"]], {"pos": spot("giua")})
	enter(room, spot("giua") + Vector2(0, 40))
	if not won:
		return
	await _dim()
	await say("", "Nước xoáy một vòng rồi chảy. Mùi bùn tan đi. Có tiếng cá quẫy.")
	await noi("LÃO DỞ", "Chảy thì trôi hết. Rồi cậu sẽ nhớ hôm nay cậu làm gì.")
	await say("", "Lão kéo nón xuống, đi lên bờ. Dấu chân lão không in xuống cát.")
	await say("TÔ LỊCH", "Đất có thần của đất, sông có thần của sông. Có người gọi tên thì thần mới còn.")
	await noi("TÔ LỊCH", "Ta thở được rồi. Ta đi cùng cậu. Trên Núi Trống phía tây, trống tự kêu ba đêm nay.")
	await _next("tolich", 25)

func _nui_trong() -> void:
	await say("THẦN ĐỒNG CỔ", "Đêm nay đừng ngủ say.")
	await say("KHÔI", "Có giặc ạ?")
	await say("THẦN ĐỒNG CỔ", "Quân phản loạn lên núi cướp trống. Trống mất thì không ai báo cho dân dưới kia.")
	await noi("THẦN ĐỒNG CỔ", "Trống già rồi, gõ được ba hồi thôi. Mỗi hồi cả bọn choáng váng. Chúng lên ba đợt, đợt sau đông hơn đợt trước.", "Quân phản loạn lên cướp trống. Trống chỉ gõ được ba hồi thôi.")
	await noi("", "Giữ trống qua ba đợt. Đứng cạnh trống bấm E để gõ. Đừng gõ hết từ đợt đầu.")
	if troi.on:
		troi.set_hour(21.0)
	_hide("thandc")
	var won: bool = await fight([["loan", "loan", "loan"], ["loan", "loan", "bua", "loan"], ["loan", "loan", "loan", "bua", "loan"]], {"kind": "giu", "ten": "Giữ trống đồng", "hinh": "", "pos": spot("mat") + Vector2(0, 2), "hp": 190.0, "max": 190.0, "trong": 3})
	enter(room, spot("mat") + Vector2(40, 40))
	if not won:
		return
	await say("THẦN ĐỒNG CỔ", "Dưới làng thắp đèn rồi. Nghe trống là họ biết. Ngủ một lát đi, ta canh cho.")
	await say("KHÔI", "Ngài bảo đừng ngủ say…")
	await say("THẦN ĐỒNG CỔ", "Ừ. Ngủ thôi, đừng say.")
	await _mo()
	await say("KHÔI", "Bà cháu biết chuyện này từ trước!")
	await say("THẦN ĐỒNG CỔ", "Trống chỉ báo mộng, không giải mộng. Cậu tự hỏi bà cậu.")
	await noi("THẦN ĐỒNG CỔ", "Dưới quán có người cưỡi ngựa hỏi đường về làng. Người ấy mệt lắm rồi. Đi, ta theo cậu.")
	await _next("thandc", 26)

# giac mo tren Nui Trong: ve lai Dinh Mu, nghe ba La noi voi tang da nut
func _mo() -> void:
	if st.get("che", "") == "pl":
		await _dim()
		await noi("", "Khôi mơ thấy bà Lả nói chuyện với một tảng đá nứt: “Kể xong thì nó đi mất.”")
		if troi.on:
			troi.set_hour(6.2)
		return
	var at: Vector2 = arena.hero["pos"]
	var t := create_tween()
	t.tween_property(fade, "modulate:a", 1.0, 0.6)
	await t.finished
	enter("nui", spot_of("nui", "ba") + Vector2(52, 34))
	cam = _cam_goal()
	arena.set_party([])
	things = things.filter(func(x: Dictionary) -> bool: return x["id"] == "ba")
	t = create_tween()
	t.tween_property(fade, "modulate:a", 0.25, 0.6)
	await t.finished
	await say("", "(Trong mơ) Đỉnh Mù. Bà Lả ngồi khâu bên cửa, trước mặt là một tảng đá nứt.")
	await say("BÀ LẢ", "Tôi nuôi nó mười tám năm rồi. Nó giống người ấy lắm. Hỏi gì cũng hỏi cho tới cùng.")
	await say("BÀ LẢ", "Tôi chưa dám kể đoạn cuối. Kể xong thì nó đi mất.")
	await say("KHÔI", "Bà ơi! (gọi mà không ra tiếng)")
	await say("", "Tảng đá nứt thêm một đường. Kim rơi xuống đất.")
	t = create_tween()
	t.tween_property(fade, "modulate:a", 1.0, 0.5)
	await t.finished
	enter("dongco", at)
	cam = _cam_goal()
	if troi.on:
		troi.set_hour(6.2)
	t = create_tween()
	t.tween_property(fade, "modulate:a", 0.0, 0.5)
	await t.finished

func _phi_ngua() -> void:
	await say("LÝ PHỤC MAN", "Đầu ta còn không?")
	await say("KHÔI", "Còn. Hơi lệch.")
	await noi("LÝ PHỤC MAN", "Lệch cũng về. Ta giữ ải tới lúc hết quân. Giờ chỉ muốn về làng Cổ Sở trước khi trời tối.", "Ta muốn về làng Cổ Sở trước khi trời tối. Cậu đưa ta về nhé.")
	await say("KHÔI", "Cháu cầm cương cho. Ông chỉ đường.")
	await noi("", "Giặc rào kín đường, truy binh đuổi sau lưng. Chạy sang TRÁI. Gặp rào thì bấm NÉ để ngựa nhảy: nhảy trúng thì chạy nhanh hơn một nhịp.")
	var at: Vector2 = arena.hero["pos"]
	var moi: bool = not st["seen"].has("coso")
	await _dim()
	enter("coso", spot_of("coso", "di"))
	things.clear()
	cam = _cam_goal()
	if troi.on:
		troi.set_hour(16.6)
	arena.set_party([])
	arena.hero["dir"] = Vector2.LEFT
	var rao: Array = []
	for i in 10:
		var x := 2640.0 - i * 220.0
		rao.append({"x": x, "y": arena.giua_duong(x)})
	var won: bool = await fight([["tbinh", "tbinh", "tbinh"]], {"kind": "ngua", "b": spot("dich") + Vector2(80, 0), "rao": rao, "da": 0.0, "con": 27.0})
	if not won:
		enter("duong", at)
		if moi:
			st["seen"].erase("coso")
		_save()
		return
	await _dim()
	enter("coso", spot("dich") + Vector2(30, 0))
	await say("", "Ngựa dừng trước sân đình. Cả làng cầm đuốc ra đón.")
	await say("LÝ PHỤC MAN", "Bà con ơi. Đầu ta còn không?")
	await noi("CỤ TỪ", "Còn! Ngài về là còn!")
	await say("LÝ PHỤC MAN", "(đặt tay lên trán, sửa lại cho ngay) …Ừ. Vậy là về tới nơi.")
	await say("", "Gió từ ngoài đồng thổi vào sân đình, xoay một vòng quanh mái, thả xuống một mảnh đá nhẹ như lông chim.")
	await noi("", "Khôi nhặt được Mảnh Gió.")
	await noi("LÝ PHỤC MAN", "Đầu còn thì ta còn về. Mà về rồi thì lại đi được. Cho ta theo với.")
	st["seen"].append("duong")
	await _next("phuc", 27)
	await say("KHÔI", "Người đã khuất cũng cần có người nhớ. Cháu nhớ hết. Cháu kể lại hết.")
	await noi("", "HẾT CHƯƠNG 4. Trong gùi đã có bốn mảnh trời và hòn Đá Mồi. Bên Sông Tô còn hai người đang đợi: Man Nương và Mỵ Ê.")
	await noi("CỤ TỪ", "Phía tây sân đình có lối lên Bản Mường. Mấy đêm nay trên ấy có tiếng mo, kể mãi không dứt.")

func _go_than() -> void:
	await say("MAN NƯƠNG", "Ta gửi con vào thân cây. Bão quật cây xuống sông, trôi về tới đây.")
	await say("KHÔI", "Người ta định xẻ nó làm cửa đấy ạ.")
	await noi("MAN NƯƠNG", "Gỗ ấy biết đau. Kéo lên giúp ta. Bốn người thì mới nhúc nhích, có thêm người gọi thêm thì nhanh.", "Con ta ở trong khúc gỗ dưới sông. Kéo lên giúp ta.")
	await noi("", "Đứng gần thì gỗ nhích lên bờ. Bấm 1, 2, 3 gọi bạn tới kéo cùng. Vong Lạc bám vào gỗ thì phải đuổi ra.")
	if not await fight([["vlac", "vlac"], ["vlac", "vlac", "vlac"], ["vlac", "bua", "vlac", "vlac"]], {"kind": "hotong", "ten": "Kéo khúc gỗ thần lên bờ", "hinh": "gothan", "pos": spot("g1"), "b": spot("g2"), "hp": 230.0, "max": 230.0, "keo": 0.0}):
		return
	await say("", "Thợ trong làng tạc bốn pho tượng: Mây, Mưa, Sấm, Chớp. Chỗ có đốm sáng thì không ai nỡ đục.")
	await say("MAN NƯƠNG", "Con ta ở trong gỗ. Giờ thì cả làng đều gọi tên nó, mỗi khi cần mưa.")
	await noi("MAN NƯƠNG", "Ta đi với cậu. Bốn đứa con ta thay phiên nhau giúp.")
	await _next("nuong", 0)

func _my_e() -> void:
	await say("MỴ Ê", "Người ta kể ta chết vì tiết. Không ai hỏi ta nhớ gì.")
	await noi("MỴ Ê", "Ta nhớ…", "Người ta kể ta chết vì tiết. Không ai hỏi ta nhớ gì. Ta nhớ…")
	if await choose(["(ngồi xuống, đợi bà nói)", "Bà trinh liệt quá, cháu phục lắm!"]) == 1:
		await noi("MỴ Ê", "…Lại thế. (quay mặt ra sông, sóng nổi lên)")
		return
	await noi("MỴ Ê", "Ta nhớ tiếng trống làng ta. Mẹ ta giặt lụa, cha ta gõ paranưng. Tùng, tùng, cắc. Tùng, tùng, cắc. Rồi nghỉ một nhịp.", "Ta nhớ tiếng trống làng ta. Tùng, tùng, cắc. Rồi nghỉ một nhịp.")
	if await choose(["(im lặng, để bà nói tiếp)", "Thế rồi bà nhảy xuống sông ạ?"]) == 1:
		await noi("MỴ Ê", "Cậu cũng chỉ muốn nghe đoạn ấy thôi à?")
		return
	await say("MỴ Ê", "Không ai đẩy ta. Ta chọn dòng nước. Nhưng trước đó ta đã sống nhiều năm lắm.")
	await noi("", "Khôi lập đàn bên sông, gõ lên mặt gùi. Vong Lạc nghe tiếng, kéo tới giành đồ cúng.")
	if not await fight([["vlac", "vlac", "vlac"], ["vlac", "vlac", "bua", "vlac"]], {"kind": "giu", "ten": "Giữ đàn cúng bên sông", "hinh": "", "pos": spot("dan") + Vector2(0, 2), "hp": 150.0, "max": 150.0}):
		return
	await noi("MỴ Ê", "Điệu trống ấy thế nào, cậu còn nhớ không?")
	var c := await choose(["Tùng, tùng, cắc, rồi nghỉ một nhịp.", "Tùng, cắc, tùng, cắc.", "Cắc, cắc, tùng."])
	if c != 0:
		await noi("MỴ Ê", "Gần đúng. Để ta gõ lại cho mà nghe. Tùng, tùng, cắc. Rồi nghỉ một nhịp.")
	await say("MỴ Ê", "Cậu nghe hết, không ngắt lời. Lâu rồi mới có người nghe thế.")
	await noi("MỴ Ê", "Giờ sông nhẹ rồi. Ta đi cùng cậu, tìm xem còn ai nhớ điệu trống ấy.")
	await _next("mye", 0)

func _tam(s: int) -> void:
	await say("TẤM", "Ta chết bốn lần rồi. Lần nào cũng có người bảo: thôi, ở hiền đi.")
	await say("KHÔI", "Cô còn hiền không?")
	await say("TẤM", "Còn. Nhưng ta về.")
	await noi("TẤM", "Gọi giúp ta đủ bốn kiếp: chim vàng anh, cây xoan đào, khung cửi, quả thị. Bóng ghen ghét sẽ đuổi theo từng kiếp một.", "Gọi giúp ta đủ bốn kiếp: chim, cây xoan, khung cửi, quả thị.")
	await noi("", "Chạy tới chỗ sáng để gọi một kiếp. Bóng Dao, Bóng Lửa xúm lại: đuổi hết rồi mới gọi được kiếp sau.")
	var c := spot("kiep")
	_hide("tam")
	var ok: bool = await fight([["blua"]], {"kind": "long", "ten": "Gọi đủ bốn kiếp", "pos": c, "pts": [c + Vector2(-110, -10), c + Vector2(90, 34), c + Vector2(-60, 62), c + Vector2(70, -56)], "done": 0,
		"hinhs": ["chim", "cay2", "khungcui", "thi"], "loi": ["Vàng ảnh vàng anh!", "Hai cây xoan đào!", "Cót ca cót két!", "Thị rụng bị bà!"],
		"dot": [["bdao", "bdao"], ["blua", "blua", "blua"], ["bdao", "blua", "blua"], ["bdao", "bdao", "blua"]]})
	if not ok:
		enter(room, arena.hero["pos"])
		return
	await say("", "Bốn đốm sáng chụm lại. Cô Tấm bước ra từ quả thị, tay còn dính mùi trầu.")
	await noi("TẤM", "Ta không làm quả thị mãi. Lần này không ai kể hộ ta nữa, ta tự đi.")
	await _next("tam", maxi(s, 18))

func _ly_thong(s: int) -> void:
	if s == 18:
		await say("LÝ THÔNG", "Chú em khỏe thế! Quý quá. Anh em mình ăn với nhau bữa cơm.")
		await noi("LÝ THÔNG", "À mà tối nay đến lượt anh canh miếu, trót cất mẻ rượu… Chú canh hộ một đêm nhé?", "Tối nay đến lượt anh canh miếu, trót cất mẻ rượu… Chú canh hộ nhé?")
		await say("KHÔI", "Canh miếu thì có gì mà phải nhờ?")
		await say("LÝ THÔNG", "Có gì đâu! Ngồi tới sáng rồi về. Thằng Thạch Sanh em nuôi anh cũng ra đấy.")
		await noi("BÀ HÀNG NƯỚC", "(nói nhỏ) Năm nào cũng có một người đi canh. Chưa ai về cả.")
		_stage(19)
	elif s < 22:
		await noi("LÝ THÔNG", "Ơ, chú chưa đi à? Trời sắp tối rồi đấy.")
	else:
		await noi("LÝ THÔNG", "Chính tay ta chém Chằn Tinh, chính tay ta cứu công chúa! Thằng kia trộm của trong kho, giải nó đi!")
		await say("THẠCH SANH", "…Thôi, anh ấy nói thế thì cứ thế.")
		if await choose(["Không thôi được. Nói thẳng trước mặt cả xóm.", "Thôi vậy. Ở hiền rồi sẽ gặp lành."]) == 1:
			await noi("BÀ HÀNG NƯỚC", "Hiền mà im thì kẻ ác nó ngủ ngon. Cháu có mặt ở miếu, cháu không nói thì ai nói?")
			return
		await say("KHÔI", "Tôi ở miếu đêm ấy. Tôi ở hang hôm ấy. Ông lấp cửa hang lúc bọn tôi còn ở trong!")
		await noi("LÝ THÔNG", "Bay đâu! Bịt miệng nó lại!")
		if not await fight([["gian", "gian"], ["gian", "gian", "gian"], ["gian", "bdao", "gian"]], {"pos": spot("lythong")}):
			return
		await say("", "Thạch Sanh ngồi xuống gảy đàn. Đám gia nhân buông gậy, đứng nghe.")
		await noi("CÔNG CHÚA", "Là người này. Người gảy đàn này đã xuống hang.")
		await say("LÝ THÔNG", "(lùi dần) Anh… anh đùa đấy mà…")
		await say("THẠCH SANH", "Anh về đi. Tôi không đánh anh. Nhưng tôi cũng không nhận là mình sai nữa.")
		await say("BÀ HÀNG NƯỚC", "Đấy. Ở hiền chưa đủ, phải dám đòi công bằng.")
		await _dim()
		await say("", "Bếp giữa xóm bùng lên. Trong than hồng có một mảnh đá, ấm mà không bỏng.")
		await noi("", "Khôi nhặt được Mảnh Lửa.")
		await noi("THẠCH SANH", "Cơm một niêu, chia vẫn ăn được. Tôi đi với cậu.")
		await _next("sanh", 23)
		await noi("", "HẾT CHƯƠNG 3. Trong gùi đã có ba mảnh trời và hòn Đá Mồi. Người ta kháo nhau: phía bắc Rừng Tre mới mở một quán nước.")

func _sanh(s: int) -> void:
	if s == 19:
		await say("THẠCH SANH", "Anh Lý Thông nhờ tôi ra canh miếu. Cậu cũng thế à?")
		await say("KHÔI", "Ông ấy bảo đến lượt ông ấy.")
		await noi("THẠCH SANH", "Chắc anh ấy bận thật. Ngồi xuống ăn đã. Niêu bé nhưng ăn không hết đâu.", "Anh Lý Thông nhờ tôi canh miếu. Ngồi xuống ăn đã, đêm còn dài.")
		await say("KHÔI", "Anh không nghi gì à?")
		await say("THẠCH SANH", "Có. Nhưng nếu mình không ra thì người khác phải ra.")
		await noi("", "Trời sập tối. Ngoài miếu có tiếng vảy cọ vào đá.")
		_stage(20)
	elif s == 20:
		await noi("THẠCH SANH", "Miếu ở phía tây, qua lối mòn. Tôi đi vòng sau lưng nó, cậu đứng cửa trước.")
	elif s == 21:
		await say("THẠCH SANH", "Lý Thông mang đầu Chằn Tinh lên kinh lĩnh thưởng rồi. Kệ. Con đại bàng cắp công chúa bay về hang này, tôi bắn trúng cánh nó.")
		await noi("THẠCH SANH", "Nó bay lên thì tránh vệt bóng. Đúng lúc nó chạm đất mà chém, cánh nó gãy, nó nằm ba giây.")
		await say("KHÔI", "Còn lúc nó quạt?")
		await noi("THẠCH SANH", "Chạy ngược gió. Hai bên là vực đấy.", "Nó quạt thì chạy ngược gió. Hai bên là vực đấy.")
		_hide("congchua")
		_hide("sanh")
		arena.hero["pos"] = spot("giua") + Vector2(60, 40)
		var won: bool = await fight([["dbang"]], {"pos": spot("giua")})
		enter(room, spot("giua") + Vector2(60, 40))
		if not won:
			return
		await noi("", "Công chúa được kéo lên trước. Rồi cửa hang tối sầm: có người lăn đá lấp lại.")
		await say("KHÔI", "Lý Thông! Ông ấy lấp cửa!")
		await say("THẠCH SANH", "(im một lúc) …Lần này thì tôi không bảo là anh ấy bận nữa.")
		await noi("", "Thạch Sanh gảy đàn. Đá trong hang rung theo, nứt ra một lối.")
		await _dim()
		await noi("KHÔI", "Về xóm. Chuyện này phải nói cho ra lẽ.")
		_stage(22)
	else:
		await noi("THẠCH SANH", "Anh ấy từng cho tôi ăn, cho tôi ở. Tôi không biết mở miệng thế nào.")

func _mieu() -> void:
	await say("", "Cửa miếu tự mở. Bên trong có hai đốm vàng nhìn ra.")
	await noi("", "Vòng đỏ là đuôi nó quật, chạy ra ngoài vòng. Nó biến mất thì nhìn dấu chân mà chém.")
	await noi("", "Bị nó cuộn thì bấm đánh liên tục, bạn đi cùng cũng đang gỡ cho Khôi.")
	_hide("mieu")
	arena.hero["pos"] = spot("mieu") + Vector2(0, 50)
	var won: bool = await fight([["chan"]], {"pos": spot("mieu")})
	enter(room, spot("mieu") + Vector2(0, 60))
	if not won:
		return
	await _dim()
	await say("THẠCH SANH", "Sáng rồi. Lần đầu có người canh miếu mà về được.")
	await noi("LÝ THÔNG", "(chạy tới, tái mặt) Chết rồi! Con ấy là của vua nuôi! Hai chú trốn đi, để anh nhận tội cho!", "(tái mặt) Con ấy là của vua nuôi! Hai chú trốn đi, anh nhận tội cho!")
	await say("KHÔI", "Của vua nuôi mà năm nào cũng ăn thịt người?")
	await say("", "Lý Thông vác đầu Chằn Tinh chạy mất. Trên trời có bóng cánh lớn lướt qua, cắp theo một người áo hồng.")
	await noi("THẠCH SANH", "Công chúa! (giương cung) …Trúng cánh rồi. Theo vết máu, về phía tây.")
	_stage(21)

const MID := Vector2(500, 365)

func _loa() -> void:
	if st["stage"] != 14:
		await noi("AN DƯƠNG VƯƠNG", "Thành đứng rồi mà ta vẫn chưa dám ngủ.")
		return
	await noi("AN DƯƠNG VƯƠNG", "Ngày đắp đêm đổ. Đêm nào cũng là đêm ấy.")
	await noi("RÙA VÀNG", "Còn oan chưa nguôi thì đất chưa đứng. Đánh thì nó ngã, còn oan thì phải có người nghe.", "Đánh thì nó ngã, còn oan thì phải có người nghe.")
	await say("KHÔI", "Đổ lúc nào ạ?")
	await say("AN DƯƠNG VƯƠNG", "Canh ba. Lúc con gà trắng gáy.")
	await noi("", "Nó nhảy xuống sân. Mổ ba nhát thì cắm mỏ xuống đất: chém lúc ấy. Nó hít hơi thì chạy ra sau cột!")
	arena.hero["pos"] = MID + Vector2(0, 60)
	_hide("vua")
	var won: bool = await fight([["ke"]], {"pos": MID})
	enter(room, MID + Vector2(0, 60))
	if not won:
		return
	await _dim()
	await noi("RÙA VÀNG", "Nó kể xong rồi, nó đi. Đất đứng được rồi.")
	await say("", "Ba vòng thành đứng yên. Lần đầu tiên trời sáng ở Loa Thành mà không có tiếng đất lở.")
	await say("AN DƯƠNG VƯƠNG", "(cầm chiếc lẫy) Ta giữ cái này trong tay mà không dám ngủ.")
	await say("KHÔI", "Thế thì ngài đi với cháu. Đông người, thay nhau thức.")
	await noi("", "Khôi nhặt được Mảnh Nước.")
	await _next("vua", 15)

func _helper(id: String) -> void:
	var names := {"cua": "CUA", "ong": "ONG", "gau": "GẤU", "cop": "CỌP"}
	if st["stage"] < 6:
		await noi(names[id], "Nóng quá, không rảnh nói chuyện.")
		return
	var quiz := {
		"cua": ["Lỗ tao khô nứt. Kiện thì được gì?", ["Được mưa, lỗ lại ướt.", "Được làm quan."]],
		"ong": ["Hoa héo hết. Ai đi đầu?", ["Cóc đi đầu, có cả bọn sau lưng.", "Ong đi một mình."]],
		"gau": ["Tao đang ngủ. Vì sao phải dậy?", ["Vì suối cạn thì hết cá.", "Vì ta bảo thế."]],
		"cop": ["Chúa rừng mà đi theo cóc à?", ["Đi cùng, không phải đi theo.", "Sợ thì thôi."]]}
	await noi(names[id], quiz[id][0])
	var c := await choose(quiz[id][1])
	if c == 0:
		if not await _trial(id):
			return
		await noi(names[id], {"cua": "Lỗ ướt rồi. Tao đi, càng còn cứng.", "ong": "Tổ còn nguyên. Cả đàn nợ mày.", "gau": "Khá. Tao tỉnh ngủ rồi đấy.", "cop": "Được. Tao đi cạnh mày, không đi sau."}[id])
		var follows := join(id)
		if id == "gau" and not st["vo"].has("tho"):
			await noi("GẤU", "Mày đẩy bằng tay. Vật thì phải dùng cả lưng. Lại đây tao chỉ.", "Vật thì phải dùng cả lưng. Lại đây tao chỉ.")
			await learn("tho")
		_stage(7 if recruited() == 4 else 6)
		if not follows and st["call"].size() == 1:
			await noi("", "Chỉ ba bạn đi theo. %s vào danh sách gọi: bấm 1 trong trận để gọi giúp. Bấm T để đổi người." % names[id])
	else:
		await noi(names[id], "Thế thì ở nhà.")

# moi con mot kieu nhiem vu thu phuc
func _trial(id: String) -> bool:
	match id:
		"cua":
			await noi("CUA", "Nói suông. Gánh ba gáo nước về lỗ tao đã.")
			await noi("", "Lấy nước ở vũng xanh, đem về lỗ nâu. Đang gánh thì chậm và không chém được. Trúng đòn là đổ.")
			return await fight([["nang"]], {"kind": "ganh", "a": spot("nuoc"), "b": spot("lo"), "need": 3, "done": 0})
		"ong":
			await noi("ONG", "Khoan! Lũ nắng lại tới đốt tổ!")
			await noi("", "Giữ tổ ong. Quái nhắm vào tổ, đừng để tổ cháy hết.")
			return await fight([["nang", "nang", "nang"], ["nang", "nang", "nang", "qua"]], {"kind": "giu", "pos": spot("to"), "hp": 120.0, "max": 120.0})
		"gau":
			await noi("GẤU", "Đẩy được tao ra khỏi ổ thì tao đi.")
			return await fight([["gau"]])
		"cop":
			await noi("CỌP", "Đi cạnh tao thì phải nhanh bằng tao.")
			return await fight([["cop"]])
	return true

# tra ve true neu di theo, false neu vao danh sach goi
func join(id: String) -> bool:
	var follows: bool = st["party"].size() < arena.MAX_PARTY
	var o: Vector2 = Vector2(arena.hero["pos"]) + Vector2(30, 0)
	for t in things:
		if t["id"] == id:
			o = t["pos"]
	lop.hien("ket_ban", o, 1.8, {"col": arena.FRIENDS[id]["col"]})
	lop.bang(arena.FRIENDS[id]["name"], "đi cùng Khôi" if follows else "sẵn lòng tới giúp khi gọi", arena.FRIENDS[id]["col"], 2.2)
	st["party" if follows else "call"].append(id)
	arena.set_party(st["party"])
	return follows

var thu_lai := false            # bai thu: hoi "Thu lai ngay" ca khi chay tu dong

func fight(waves: Array, job := {}, lai := false) -> bool:
	if not lai and not await pl.san_sang(waves):
		return false
	var cho0: Vector2 = arena.hero["pos"]
	# khoa khung nhin quanh cho danh nhau
	var mid: Vector2 = arena.hero["pos"]
	if job.has("mid"):
		mid = job["mid"]
	elif job.has("a"):
		mid = (job["a"] + job["b"]) / 2.0
	elif job.has("pos"):
		mid = job["pos"] if not job.has("b") else (job["pos"] + job["b"]) / 2.0
	var full: Rect2 = arena.ROOM
	lock = Rect2(_cam_at(mid), Vector2(480, 270))
	arena.ROOM = Rect2(lock.position + Vector2(12, 34), Vector2(456, 218)).intersection(full)
	if job.get("kind", "") in ["ngua", "sap", "duoi", "thanh", "kieu", "domo"]:      # phi ngua, chay rung thi khung nhin chay theo
		lock = Rect2()
		arena.ROOM = full
	var key := room + str(JSON.stringify(waves).hash())
	var big := "" if training or not troi.on else ("han" if waves.any(func(w: Array) -> bool: return w.has("han")) else ("ke" if waves.any(func(w: Array) -> bool: return w.has("ke")) else ""))
	if big == "han":
		if troi.night() > 0.0 or troi.gio() > 16.0:      # Han Than danh giua trua
			troi.set_hour(11.0)
		troi.turn("nang", 999.0)
	elif waves.any(func(w: Array) -> bool: return w.has("chan")) and troi.on and not training:
		troi.set_hour(21.0)
		troi.turn("quang", 200.0)
	elif big == "ke":              # canh ba, luc con ga trang gay
		troi.set_hour(0.0)
		troi.turn("quang", 200.0)
	tien.bo = false
	var big_boss: Array = waves.duplicate(true)      # arena lay dan tung dot ra khoi waves
	var la_boss: bool = waves.any(func(w: Array) -> bool: return w.any(func(k: String) -> bool: return HOI.has(k)))
	rot.vao(waves, "boss" if la_boss else loot_kind, not la_boss)
	if job.get("kind", "") == "sanb":      # boss vung san: phan thuong do rot.boss lo, khong chia o day
		rot.chia = []
	capdo.vao_tran()
	arena.begin(waves, job)
	var won: bool = await arena.finished
	if not won or training:
		rot.ket(false)
	if big == "han":
		troi.turn("mua" if won else "nang", 120.0)
	elif won and troi.on and not training and (big == "ke" or waves.any(func(w: Array) -> bool: return w.has("chan"))):
		st["gio"] = 5.6
	if won and arena.told > 0 and not training and not st["dake"].has(key):
		st["dake"].append(key)     # moi tran chi cho Cau Ke mot lan, khoi phai cay
		st["cau"] = int(st["cau"]) + arena.told
		arena.pop(Vector2(arena.hero["pos"]) + Vector2(0, -34), "+%d Câu Kể" % arena.told, Color("#ffd86a"), 2.4, 12)
	lock = Rect2()
	arena.ROOM = full
	_cols()
	if roi != "":
		var kieu := roi
		roi = "" if kieu == "tran" else roi
		if kieu == "tran":
			await noi("", "Khôi lùi ra. Giữ sức đã, lúc nào quay lại cũng được.")
		return false
	if won:
		lop.hien("thang", arena.hero["pos"], 1.0, {"to": loot_kind != "bay"})
	else:
		lop.hien("nga", arena.hero["pos"], 1.4)
		lop.tren_man("toi_lai", 1.6)
	if not won:
		kho.ba_goi()                 # thua ma het com thi co goi com ben canh, khong bao gio ket vi doi
		thua += 1
		tu.thua()
		await noi("", "Khôi ngã. Nghỉ một lát rồi thử lại.")
		if arena.vs.loi() != "" and not auto:
			await noi("", arena.vs.loi())
		var k := gon.boss_cua(big_boss)
		if k != "" and not training:
			thua_boss[k] = int(thua_boss.get(k, 0)) + 1
			if int(thua_boss[k]) % 2 == 0:
				await noi("", gon.loi_thua(k, int(thua_boss[k])))
			if (not auto or thu_lai) and not arena.v9.pb.o():      # thua boss thi danh lai ngay tai cho, khoi di bo lai; pho ban co mang rieng
				if await choose(["Thử lại ngay", "Nghỉ đã"]) == 0:
					arena.hero["pos"] = cho0
					return await fight(waves, job, true)
	elif not training:
		thua_boss.erase(gon.boss_cua(big_boss))
		if waves.any(func(w: Array) -> bool: return w.has("han")):
			rot.ket(true, [{"loai": "do", "id": "riu4", "n": 1}])
		elif waves.any(func(w: Array) -> bool: return w.has("ke")):
			rot.ket(true, [{"loai": "do", "id": "to4", "n": 1}])
		elif waves.any(func(w: Array) -> bool: return w.has("chan") or w.has("cocyem") or w.has("chudong") or w.has("congcong") or w.has("loiphong") or w.has("hoabi") or w.has("laodo")):
			rot.ket(true, [{"loai": "do", "kieu": "boss"}])
		elif waves.any(func(w: Array) -> bool: return w.has("dbang")):
			rot.ket(true, [{"loai": "do", "id": "nieu4", "n": 1}])
		else:
			rot.ket(true)
		if la_boss and job.get("kind", "") != "sanb":
			capdo.ha_boss(capdo.cap_gd(int(st["stage"])) + 1)
		if loot_kind == "bay":
			var ha := 0
			for w in waves:
				ha += w.size()
			pl.cong("diet", ha)
			cr.diet(ha)
			tien.thang(waves)
		nang.nhac()
		_save()
	return won

# ---------- vat pham ----------
func g(k: String) -> float:
	return gear.get(k, 0.0)

func has(k: String) -> bool:
	return rieng.has(k)

func _sum() -> void:
	gear = {}
	rieng = []
	for o in DO.O:
		var id: String = st["wear"][o]
		if id == "":
			continue
		var d: Dictionary = DO.all[id]
		var s: Dictionary = kho.so(id)
		for k in s:
			gear[k] = gear.get(k, 0.0) + s[k]
		if d["rieng"] != "":
			rieng.append_array(DO.phep(id))
	nv.cong_vao(gear)
	nang.cong_vao(gear)
	kho.cong_vao(gear)
	bht.cong_vao(gear)
	capdo.cong_vao(gear)
	if arena != null:
		arena.v9.cong_vao(gear)
	nang.chan_tran(gear)
	if arena != null:
		arena.refresh()

func give(id: String) -> void:
	nhap_do(id)
	bao_do(id, DO.all[id]["cap"] >= 3)
	if DO.all[id]["cap"] < 3:
		sfx("nhat")
	_save()

func nhap_do(id: String) -> void:         # ghi vao gui
	if not st["items"].has(id):
		tui.moi[id] = true
	st["items"][id] = int(st["items"].get(id, 0)) + (3 if DO.all[id]["o"] == "an" else 1)      # do an tinh theo phan
	if DO.all[id]["o"] == "an" and st["wear"]["an"] == "":
		st["wear"]["an"] = id
		_sum()
	st["xui"] = 0 if DO.all[id]["cap"] >= 3 else int(st["xui"]) + 1
	tien.ghi("do", id, 1)

func bao_do(id: String, lon: bool) -> void:      # bang ten mon; lon: them cot sang giua man
	toasts.append({"id": id, "t": 3.5})
	if toasts.size() > 3:
		toasts.pop_front()
	tien.co_do(id)
	if lon:
		lop.tren_man("do_quy", 1.5, {"id": id, "col": DO.MAU[DO.all[id]["cap"]]})

const HOI := {
	"han": {"hoi": "Ba năm ta đốt đồng mà chẳng ai lên hỏi ta một câu. Rồi sao nữa?", "dung": "Rồi có con cóc lên hỏi, và mưa về đồng.", "sai": ["Rồi ngươi đốt nốt cả trời.", "Rồi ai cũng bỏ làng mà đi."],
		"xong": "…Có người hỏi. Vậy là đủ rồi.", "nhac": "Kiện Trời! Kiện Trời! Ai đi kiện? Ai đi kiện?"},
	"ke": {"hoi": "Đêm nào ta cũng gáy cho thành đổ. Rồi sao nữa?", "dung": "Rồi có người ngồi nghe ngươi kể hết nỗi oan, và trời sáng.", "sai": ["Rồi ngươi bị chém chết.", "Rồi vua thôi không xây thành nữa."],
		"xong": "…Ta kể xong rồi. Sáng thật rồi à?", "nhac": "Oan chưa nguôi! Oan thì phải nghe! Phải nghe!"},
	"chan": {"hoi": "Mỗi năm làng đẩy cho ta một mạng, rồi khóa cửa miếu lại. Rồi sao nữa?", "dung": "Rồi có hai người ngồi lại canh, và từ đó không ai phải nộp mạng.", "sai": ["Rồi làng nộp mỗi năm hai mạng.", "Rồi ngươi đói mà nằm chết trong miếu."],
		"xong": "…Không phải chờ cửa mở nữa. Nhẹ cả người.", "nhac": "Ai canh? Hai người canh! Hết nộp mạng! Hết nộp mạng!"},
	"dbang": {"hoi": "Hang này vắng quá, ta cắp người về mà ai cũng khóc. Rồi sao nữa?", "dung": "Rồi ngươi thả người ta về, và có người ghé lại gảy đàn cho nghe.", "sai": ["Rồi ngươi cắp thêm người nữa cho đông.", "Rồi ngươi bay đi mãi không ai biết."],
		"xong": "…Tiếng đàn ấy, ta nghe được từ trong hang.", "nhac": "Thả người ta về! Thả về! Nghe đàn! Nghe đàn!"},
	"cocyem": {"ai": "LÃO DỞ", "hoi": "Ta đóng cọc cho sông đứng lại, đứng lại thì không mất gì cả. Rồi sao nữa?", "dung": "Rồi nước tù, cá chết. Sông phải chảy thì mới còn là sông.", "sai": ["Rồi sông đứng yên mãi mãi.", "Rồi ông lấp luôn con sông."],
		"xong": "…Cậu này. Cậu giống một người ta từng quen.", "nhac": "Sông phải chảy! Chảy đi! Chảy đi!"},
	"chudong": {"hoi": "Ta che mưa che nắng cho cả mường, rồi mường vác rìu tới. Rồi sao nữa?", "dung": "Rồi đồng của cây chia đều mỗi dân một phần, còn gốc để lại cho mọc chồi.", "sai": ["Rồi ai khỏe nhất thì lấy hết đồng.", "Rồi người ta quên là từng có cây."],
		"xong": "…Chia đều. Vậy là ta vẫn còn che.", "nhac": "Mỗi dân một phần! Để lại gốc! Để lại gốc!"},
	"congcong": {"ai": "CỘNG CÔNG", "hoi": "Ta thua một trận, nên ta húc gãy cột trời cho cả thiên hạ thua cùng. Rồi sao nữa?", "dung": "Rồi đất nghiêng, sông tìm được lối ra biển, và người ta cùng nhau vá lại trời.", "sai": ["Rồi trời sập, không còn ai để cười ông.", "Rồi ông đánh thêm trận nữa và thắng."],
		"xong": "…Vá lại à. Vậy là vẫn còn chỗ cho ta.", "nhac": "Sông ra biển! Cùng nhau vá trời! Vá trời!"},
	"loiphong": {"ai": "PHÁP HẢI", "cu": "(đặt cây trượng xuống) ", "hoi": "Tháp đổ rồi. Rồi sao nữa?", "dung": "Rồi người trong tháp được về nhà, đúng như lời thầy đã hứa.", "sai": ["Rồi thầy xây cái khác, cao hơn.", "Rồi cháu quên hết chuyện hôm nay."],
		"khong": "Không. Bần tăng chưa từng hứa như thế.", "xong": "…Phải. Bần tăng đã hứa: tháp đổ thì người được ra. Lời ấy nay vẫn còn.", "nhac": "Tháp đổ thì được ra! Thầy hứa rồi! Thầy hứa rồi!"},
	"hoabi": {"ai": "HỌA BÌ", "cu": "(mặt bà Lả nứt làm đôi) ", "hoi": "Vẽ mãi, đẹp mãi, mà vẫn không ai ở lại. Rồi sao nữa?", "dung": "Rồi ngươi thôi vẽ mặt người khác, cho người ta xem mặt mình.", "sai": ["Rồi ngươi vẽ lại, đẹp hơn lần trước.", "Rồi ngươi lấy luôn mặt của cháu."],
		"khong": "Không! Ta vẽ thế rồi. Lần nào họ cũng chạy!", "xong": "…Mặt ta đây. Chưa có gì cả. Sao cậu không chạy?", "nhac": "Thôi vẽ đi! Cho xem mặt mình! Mặt mình!"},
	"laodo": {"ai": "LÃO DỞ", "cu": "(bé bằng đứa trẻ, ôm chặt quyển sách) ", "hoi": "Ta là chỗ người ta dừng lại. Hết chuyện rồi thì ta đi đâu? Rồi sao nữa?", "dung": "Rồi ông ngồi lại bên bếp. Ai nghe mệt thì nghỉ ở chỗ ông, mai kể tiếp.", "sai": ["Rồi ông biến mất, chẳng ai cần tới ông nữa.", "Rồi thôi. Chuyện dừng ở đây mãi mãi."],
		"khong": "Không… Thế thì ta không gấp sách lại đâu!", "xong": "…Mai kể tiếp. Hóa ra câu ấy là một lời hẹn.", "nhac": "Mai kể tiếp! Mai kể tiếp! Ngồi bên bếp! Bên bếp!"}}

# boss het mau thi hoi mot cau; tra loi dung cau ket moi thang
func _ask_boss(f: Dictionary) -> void:
	var h: Dictionary = HOI[f["kind"]]
	var n: String = h.get("ai", String(f["name"]).to_upper())
	await get_tree().create_timer(0.5).timeout
	if int(f.get("hut", 0)) >= 2:
		await noi("MỎ VÀNG", h["nhac"])
	await noi(n, h.get("cu", "(quỳ xuống) ") + h["hoi"])
	var opts: Array = [h["dung"]] + h["sai"]
	if not auto:
		opts.shuffle()
	dlg_name.text = n
	dlg_text.text = "Rồi sao nữa?"
	var c := await choose(opts)
	var right: bool = opts[c] == h["dung"]
	if right:
		await say("KHÔI", opts[c])
		await noi(n, h["xong"])
	else:
		f["hut"] = int(f.get("hut", 0)) + 1
		await noi(n, h.get("khong", "Không! Chuyện của ta không hết như thế!"))
	arena.answer(f, right)

func loot(kind: String) -> void:
	give(DO.gieo_he(DO.roll_item(DO.roll_cap(kind, int(st["xui"])), st["items"]), kho.r))

# ruong tren ban do: mo mot lan, cap co dinh nen khong can may man
const RUONG := {"nuiruong1": 2, "rungruong1": 2, "rungruong2": 2, "dongruong1": 2, "dongruong2": 3, "troiruong1": 3, "langruong1": 3, "damruong1": 2, "damruong2": 3, "daoruong1": 3, "daoruong2": 2, "loaruong1": 3, "loaruong2": 4, "loaruong3": 3,
	"doiruong1": 2, "doiruong2": 3, "xomruong1": 3, "xomruong2": 2, "gocruong1": 3, "gocruong2": 3, "hangruong1": 4, "hangruong2": 3,
	"duongruong1": 3, "duongruong2": 3, "songtoruong1": 3, "songtoruong2": 3, "dongcoruong1": 3, "dongcoruong2": 3, "cosoruong1": 4, "cosoruong2": 3,
	"muongruong1": 3, "muongruong2": 3, "sapdenruong1": 4, "sapdenruong2": 3, "aobaomruong1": 3, "aobaomruong2": 3, "chudongruong1": 4, "chudongruong2": 3,
	"congmayruong1": 3, "congmayruong2": 3, "dongnangruong1": 3, "dongnangruong2": 4, "bienbacruong1": 3, "bienbacruong2": 3, "batchuruong1": 4, "batchuruong2": 3,
	"bennganruong1": 3, "bennganruong2": 3, "chanthanhruong1": 3, "chanthanhruong2": 4, "bentrangruong1": 3, "bentrangruong2": 3, "tayhoruong1": 4, "tayhoruong2": 3,
	"chuademruong1": 3, "chuademruong2": 4, "truongthiruong1": 4, "truongthiruong2": 3, "nuilaoruong1": 3, "nuilaoruong2": 4, "trangvuongruong1": 4, "trangvuongruong2": 4,
	"bendenruong1": 3, "bendenruong2": 3, "damsenruong1": 3, "damsenruong2": 4, "nuidaruong1": 4, "nuidaruong2": 3, "vuondaoruong1": 4, "vuondaoruong2": 3, "dinhvoruong1": 4, "dinhvoruong2": 4}

func _chest(id: String) -> void:
	var k := room + id
	if st["ruong"].has(k):
		return
	st["ruong"].append(k)
	var mon: String = DO.gieo_he(DO.roll_item(RUONG[k], st["items"]), kho.r)
	kho.them_xu(40 * RUONG[k])
	give(mon)
	lop.hien("mo_ruong", spot(id), 2.2, {"mon": mon, "col": DO.MAU[DO.all[mon]["cap"]]})
	nang.add("da", nang.DA.keys().pick_random() + ("2" if RUONG[k] >= 4 else "1"), 1)
	if not st["vo"].is_empty():
		nang.trang(1)
	nang.nhac()
	enter(room, arena.hero["pos"])

func loe(col: Color) -> void:
	var p := get_viewport().get_mouse_position()
	lop.tren_man("loe", 0.7, {"pos": p if Rect2(10, 10, 460, 250).has_point(p) else Vector2(240, 130), "col": col})

func wear(id: String) -> void:
	if arena.fighting or int(st["items"].get(id, 0)) < 1:
		return
	st["wear"][kho.cho_deo(id)] = id
	if DO.all[id]["cap"] >= 3:
		loe(DO.MAU[DO.all[id]["cap"]])
	_sum()
	tien.loc()
	_update_goal()
	_save()

# so mon du (tru mon dang deo) cua mot cap; mon trung xep truoc de bi dung truoc
func spare(cap: int) -> Array:
	var dup: Array = []
	var one: Array = []
	for id in DO.goc:
		if DO.all[id]["cap"] != cap or DO.all[id]["o"] == "an" or kho.giu_lai(id):
			continue
		var n := int(st["items"].get(id, 0))
		var worn: bool = st["wear"].values().has(id)
		for i in n:
			if i == 0:
				if not worn:
					one.append(id)
			else:
				dup.append(id)
	return dup + one

func merge_up(cap: int) -> String:
	var use := spare(cap).slice(0, kho.VA_CAN)
	if arena.fighting or not kho.du_va(cap):
		return ""
	for x in kho.GIA_VA[cap]:
		nang.add("vl", x[0], -x[1])
	for id in use:
		nang.bot(id)
	var got := DO.gieo_he(DO.roll_item(cap + 1, st["items"], false), kho.r)
	give(got)
	return got

func _open_bag() -> void:
	if overlay != null:
		_close_overlay()
		return
	if busy or dlg.visible or room == "" or arena.fighting:
		return
	tui.mo()
	_fill_bag(st["wear"]["vu"], 0)

func _fill_bag(view: String, sure: int) -> void:      # giao dien o tui.gd
	tui.xem_do(view, sure)

func _wrap(s: String, c: Color) -> Label:
	var l := _label(s, 8, c)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(178, 0)
	return l

# ---------- vo ----------
const VO := preload("res://vo.gd")

func learn(id: String) -> void:
	var m: Dictionary = VO.MON[id]
	st["vo"].append(id)
	if st["mon"] == "":
		st["mon"] = id
	_save()
	sfx("goi")
	var names: Array = m["sk"].map(func(s: Dictionary) -> String: return s["ten"])
	await noi("", "Học được môn %s (hệ %s): %s, %s, %s." % [m["ten"], m["he"], names[0], names[1], names[2]])
	if st["vo"].size() == 1:
		await noi("", "Trong trận bấm U, I, L để tung chiêu. Đánh trúng, né đẹp thì đầy Khí, đầy rồi bấm R ra tuyệt chiêu.")
	else:
		await say("", "Bấm V để đổi môn đang dùng.")

func _open_vo() -> void:
	if overlay != null:
		_close_overlay()
		return
	if busy or dlg.visible or room == "" or arena.fighting or st["vo"].is_empty():
		return
	_window()
	_fill_vo(st["mon"])

func _fill_vo(view: String) -> void:
	if overlay == null:
		return
	var v: VBoxContainer = overlay.get_child(0)
	for c in v.get_children():
		v.remove_child(c)
		c.queue_free()
	gdn.dau(v, "Võ", "V")
	var row := HBoxContainer.new()
	v.add_child(row)
	for k in VO.ORDER:
		var id: String = k
		var known: bool = st["vo"].has(id)
		var b := _button(("● " if id == st["mon"] else "") + (VO.MON[id]["ten"] if known else "?"), func() -> void: _fill_vo(id))
		b.custom_minimum_size = Vector2(86, 22)
		if id == view:
			b.add_theme_stylebox_override("normal", gdn.khung("gd_nut_go"))
		row.add_child(b)
	var m: Dictionary = VO.MON[view]
	if not st["vo"].has(view):
		v.add_child(_label("Chưa học. Người dạy: %s." % m["thay"], 11))
		return
	v.add_child(_label("%s, hệ %s (%s). %s" % [m["ten"], m["he"], m["goc"], m["loi"]], 9, m["col"]))
	var b0: int = nang.bac(view)
	var bacs := HBoxContainer.new()
	v.add_child(bacs)
	for i in [1, 2, 3]:
		var bl := _label(("◆ " if i <= b0 else "◇ ") + nang.BAC[i] + ("   ▸" if i < 3 else ""), 11, [Color.WHITE, Color("#e8e4da"), Color("#7fd0ff"), Color("#ffd23f")][i] if i <= b0 else Color("#7a7484"))
		bl.custom_minimum_size = Vector2(98, 0)
		bacs.add_child(bl)
	for i in 4:
		var s: Dictionary = nang.chieu(view, i)
		var line := HBoxContainer.new()
		var pic := TextureRect.new()
		pic.texture = art.spr["i_%s_%s" % [s["icon"], view]]["tex"]
		line.add_child(pic)
		line.add_child(_label(" %s  %s: %s%s" % [["U", "I", "L", "R"][i], s["ten"], s["tt"], ". Chờ %s giây" % str(snappedf(s["cd"], 0.1)).trim_suffix(".0") if i < 3 else ". Cần đầy Khí"], 10))
		v.add_child(line)
	var use := _button("Đang dùng" if view == st["mon"] else "Dùng môn này", func() -> void:
		st["mon"] = view
		_save()
		_fill_vo(view))
	use.disabled = view == st["mon"]
	var duoi := HBoxContainer.new()
	v.add_child(duoi)
	duoi.add_child(use)
	if b0 < 3:
		var up := _button("Nâng lên %s (%d/%d trang)" % [nang.BAC[b0 + 1], nang.n("trang", view), nang.TRANG[b0]], func() -> void:
			if nang.len_bac(view):
				_close_overlay()
				arena._sig("len_bac", arena.hero["pos"], 60.0, 1.8, {"mon": view, "bac": nang.bac(view), "theo": true})
				arena.pop(Vector2(arena.hero["pos"]) + Vector2(0, -44), "%s: %s!" % [m["ten"], nang.BAC[nang.bac(view)]], Color("#ffd23f"), 2.4, 14))
		up.disabled = not nang.len_duoc(view)
		duoi.add_child(up)
	v.add_child(_label(["", "Lên Tinh Thông: đau +20%, rộng +15%, chờ ít hơn 8%, chiêu đổi vẻ. Bí kíp rơi khi thắng trận, mở rương.",
		"Lên Thông Thần: đau +45%, rộng +30%, chờ ít hơn 15%, linh thú hiện ra, chiêu để lại dư chấn.", "Đã tới đỉnh: mỗi chiêu có linh thú hiện ra và để lại dư chấn."][b0], 8, Color("#9fe8c8")))

# ---------- doi hinh va danh sach goi ----------
func _open_team() -> void:
	if overlay != null:
		_close_overlay()
		return
	if dlg.visible or room == "" or (busy and not arena.fighting):
		return
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", gdn.khung("gd_go", 0.0, 6.0, 4.0))
	p.position = Vector2(10, 10)
	p.custom_minimum_size = Vector2(460, 250)
	overlay = p
	ui.add_child(p)
	gdn.mo_bang(p)
	_fill_team()

func _fill_team() -> void:
	if overlay == null:
		return
	for c in overlay.get_children():
		overlay.remove_child(c)
		c.queue_free()
	var v := VBoxContainer.new()
	overlay.add_child(v)
	v.add_theme_constant_override("separation", 2)
	gdn.dau(v, "Đội hình", "T")
	v.add_child(_label("Đi theo: %d/%d" % [st["party"].size(), arena.MAX_PARTY], 11, Color("#e0b04a")))
	for id in st["party"]:
		var k: String = id
		var row := _row(v, k, nv.ten_vao("tự đánh giúp Khôi"))
		var b := _button("Vào danh sách", func() -> void: _swap(k, "party", "call"))
		b.disabled = arena.fighting
		row.add_child(b)
	if st["mon"] != "":
		var h: String = VO.MON[st["mon"]]["he"]
		var mom: String = arena.SINH.find_key(h)
		var con: String = arena.SINH[h]
		v.add_child(_label("Nối đòn, môn %s: bạn hệ %s đánh trước ra %s · bạn hệ %s nối sau ra %s" % [h, mom, arena.NO[h], con, arena.NO[con]], 9, Color("#9fe8c8")))
	v.add_child(_label("Danh sách gọi giúp đỡ (ba người đầu là phím 1, 2, 3)", 11, Color("#e0b04a")))
	if st["call"].is_empty():
		v.add_child(_label("Chưa có ai. Đủ ba bạn đi theo thì người sau vào đây.", 9))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(444, 80)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	v = VBoxContainer.new()
	sc.add_child(v)
	for id in st["call"]:
		var k: String = id
		var d: Dictionary = arena.FRIENDS[k]
		var row := _row(v, k, "%s: %s" % [d["call"], d["info"]])
		if arena.fighting:
			var cd: float = arena.cds.get(k, 0.0)
			var b := _button("Gọi" if cd <= 0.0 else "Chờ %d" % ceili(cd), func() -> void:
				_close_overlay()
				arena.call_friend(k))
			b.disabled = cd > 0.0
			row.add_child(b)
		else:
			var b := _button("Cho đi theo", func() -> void: _swap(k, "call", "party"))
			b.disabled = st["party"].size() >= arena.MAX_PARTY
			row.add_child(b)
			if st["call"].find(k) >= 3:
				row.add_child(_button("Lên đầu", func() -> void:
					st["call"].erase(k)
					st["call"].push_front(k)
					_save()
					_fill_team()))

func _mode() -> void:
	arena.mode = (arena.mode + 1) % 3
	arena.pop(Vector2(arena.hero["pos"]) + Vector2(0, -28), "Bạn: " + arena.MODES[arena.mode], Color("#ffe9a8"))

func _row(v: VBoxContainer, id: String, text: String) -> HBoxContainer:
	var d: Dictionary = arena.FRIENDS[id]
	var row := HBoxContainer.new()
	var c := VBoxContainer.new()
	c.custom_minimum_size = Vector2(300, 0)
	c.add_theme_constant_override("separation", -2)
	c.add_child(_label("  %s (%s)" % [d["name"], d["he"]], 10))
	var l := _label("   " + text, 8, Color("#cfc4ae"))
	l.clip_text = true
	c.add_child(l)
	row.add_child(c)
	v.add_child(row)
	return row

func _swap(id: String, from: String, to: String) -> void:
	if to == "party" and st["party"].size() >= arena.MAX_PARTY:
		return
	st[from].erase(id)
	st[to].append(id)
	arena.set_party(st["party"])
	_save()
	_fill_team()

func _sang_nut(b) -> void:              # goi cham mot nhip: nut co the da bi dong mat trong luc cho
	if is_instance_valid(b) and b.is_inside_tree():
		b.grab_focus()

func _close_overlay() -> void:
	if overlay != null:
		gdn.dong_bang(overlay)
		overlay = null
		closed.emit()
		for b in choice_box.get_children():      # dang chon cau do dang thi sang lai o dau, khong thi phim khong chon duoc nua
			if not b.is_queued_for_deletion():
				_sang_nut.call_deferred(b)
				break

# ---------- gui (so nhan vat) ----------
func _open_book() -> void:
	if overlay != null:
		_close_overlay()
		return
	if busy or dlg.visible or room == "" or arena.fighting:
		return
	tro_thu.mo()

# ---------- ban do the gioi, cai dat ----------
var NODES: Dictionary:            # cho cua tung vung tren to ban do the gioi (ve_hinh/ve_bando.py)
	get: return art.cho

func _window() -> VBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", gdn.khung("gd_go", 0.0, 6.0, 4.0))
	p.position = Vector2(10, 10)
	p.custom_minimum_size = Vector2(460, 250)
	var v := VBoxContainer.new()
	p.add_child(v)
	overlay = p
	ui.add_child(p)
	gdn.mo_bang(p)
	return v

func _open_map() -> void:
	if overlay != null:
		_close_overlay()
		return
	if busy or dlg.visible or room == "" or arena.fighting:
		return
	bd.mo()

func _rest() -> void:
	busy = true
	var t := create_tween()
	t.tween_property(fade, "modulate:a", 1.0, 0.4)
	await t.finished
	troi.set_hour(6.5 if troi.is_night() or troi.gio() > 16.5 else 19.6)
	troi.roll()
	_save()
	t = create_tween()
	t.tween_property(fade, "modulate:a", 0.0, 0.5)
	await t.finished
	busy = false

func _jump(to: String) -> void:
	busy = true
	var s: Array = maps[to]["start"]
	await travel(to, Vector2(s[0], s[1]))
	busy = false

func _open_settings(from_title := false) -> void:
	if overlay != null:
		_close_overlay()
		return
	if not from_title and (room == "" or fade.modulate.a > 0.05):
		return
	hud.release_all()
	_window()
	_fill_settings(from_title)

func _fill_settings(from_title: bool) -> void:
	if overlay == null:
		return
	var v: VBoxContainer = overlay.get_child(0)
	for c in v.get_children():
		v.remove_child(c)
		c.queue_free()
	var danh: bool = arena.fighting and not from_title
	v.add_theme_constant_override("separation", 7)
	v.add_child(_label("Cài đặt" if from_title else ("Phòng tập: tạm dừng" if training else "Tạm dừng"), 14, Color("#e0b04a")))
	var tiep := _button("Đóng" if from_title else ("Tập tiếp" if training else ("Đánh tiếp" if danh else "Chơi tiếp")), func() -> void: _close_overlay())
	v.add_child(tiep)
	_sang_nut.call_deferred(tiep)
	if training:
		v.add_child(_button("Đổi môn, đổi đồ", func() -> void: _roi_tran("doi")))
		v.add_child(_button("Thôi tập, về màn hình chính", func() -> void: _roi_tran("nghi")))
	elif danh and not arena.hoi:
		v.add_child(_button("Rời trận này (không mất gì, đánh lại sau)", func() -> void: _roi_tran("tran")))
	if not from_title and not busy:
		v.add_child(_button("Chế độ: " + ("Phiêu lưu (thoại ngắn trên đầu)" if st["che"] == "pl" else "Cốt truyện (đủ lời thoại)"), func() -> void:
			st["che"] = "truyen" if st["che"] == "pl" else "pl"
			enter(room, arena.hero["pos"])
			_save()
			_fill_settings(from_title)))
	var on := func(b: bool) -> String: return "bật" if b else "tắt"
	var hang := HBoxContainer.new()
	hang.add_theme_constant_override("separation", 6)
	v.add_child(hang)
	var bat := func(ten: String, b: bool, doi: Callable) -> void:
		var n := _button(ten + ": " + on.call(b), func() -> void:
			doi.call()
			_ghi_cai_dat()
			_fill_settings(from_title))
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hang.add_child(n)
	bat.call("Nhạc", nhac.bat, func() -> void: nhac.bat = not nhac.bat)
	bat.call("Tiếng", sound_on, func() -> void: sound_on = not sound_on)
	bat.call("Rung", shake_on, func() -> void: shake_on = not shake_on)
	bat.call("Hình nhẹ", hinh_nhe, func() -> void: hinh_nhe = not hinh_nhe)
	bat.call("Cần ảo", hud.pad_on, func() -> void: hud.pad_on = not hud.pad_on)
	v.add_child(gdn.hang_am())
	v.add_child(_button("Tiện ích: tự ăn, tự nói chuyện, tốc độ tự săn, tua thoại…", func() -> void: tien.bang(from_title)))
	gdn.gon()
	if from_title:
		return
	if not training:
		v.add_child(_button("Lưu và về màn hình chính", func() -> void: ve_man_dau()))
		if not touch_only:
			v.add_child(_button("Lưu và thoát game", func() -> void:
				_save()
				await mang.day_het()
				get_tree().quit()))
	if not chot.is_empty():
		v.add_child(_label("Thoát bây giờ thì lần sau đứng ngay trước trận này, đồ đã rơi vẫn giữ." if chot_song else "Đang giữa câu chuyện: thoát bây giờ thì lần sau chơi lại từ đầu đoạn này.", 9, Color("#ffd8a8")))

# dung tran dang danh; doan truyen goi fight() tu xu nhu khi chua thang
func _roi_tran(kieu: String) -> void:
	_close_overlay()
	if arena.fighting:
		roi = kieu
		arena._end(false)

# ---------- menu va luu ----------
func _new_state() -> Dictionary:
	nang.dan = ""
	nang.drops.clear()
	return nang.fresh().merged(kho.fresh()).merged(capdo.fresh()).merged({"cr": {}, "nv": nv.cho_moi, "che": che_moi, "san": [], "san_xong": 0, "hung": {}, "du": 0, "bimat": [], "stage": 0, "party": [], "call": [], "met": [], "seen": [], "vo": [], "mon": "", "items": {"riu1": 1, "ao1": 1, "com1": 12}, "wear": DO.DAU.duplicate(), "xui": 0, "ruong": [], "com": [], "nghe": [], "ket": [], "cau": 0, "dake": [], "gio": 7.0, "ngay": 1, "tiet": "quang", "tiet_t": 60.0, "biet": [], "room": "nui", "x": 300.0, "y": 250.0})

func _chot(x := Vector2.INF) -> void:
	st["room"] = room
	var p: Vector2 = arena.hero["pos"] if x == Vector2.INF else x
	st["x"] = p.x
	st["y"] = p.y
	chot = st.duplicate(true)

func _tha() -> void:
	chot = {}
	chot_song = false
	_save()

# ve man hinh dau tu bat cu dau: luu roi nap lai ca man, moi doan truyen dang do deu bo
func ve_man_dau() -> void:
	_save()
	ve_lan += 1
	fade.modulate.a = 1.0
	busy = true
	if mang.on:
		await mang.day_het()
	get_tree().reload_current_scene.call_deferred()

func _ghi_cai_dat() -> void:
	if auto:
		return
	var f := FileAccess.open("user://cai_dat.json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"tieng": sound_on, "rung": shake_on, "can": hud.pad_on, "nhe": hinh_nhe, "nhac": nhac.bat, "to_nhac": nhac.to_nhac, "to_tieng": nhac.to_tieng, "tien": tien.cd}))

func _doc_cai_dat() -> void:
	if auto or not FileAccess.file_exists("user://cai_dat.json"):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string("user://cai_dat.json"))
	if typeof(d) == TYPE_DICTIONARY:
		sound_on = bool(d.get("tieng", true))
		shake_on = bool(d.get("rung", true))
		hinh_nhe = bool(d.get("nhe", false))
		hud.pad_on = bool(d.get("can", touch_only))
		tien.doc(d)
		nhac.bat = bool(d.get("nhac", true))
		nhac.to_nhac = clampf(float(d.get("to_nhac", 0.7)), 0.0, 1.0)
		nhac.to_tieng = clampf(float(d.get("to_tieng", 1.0)), 0.0, 1.0)

func _save() -> void:
	if training:
		return
	luu_t = 0.0
	if not chot.is_empty() and not chot_song:      # dang giua cau chuyen: chi giu ban luc bat dau, de khong bao gio ket nua chung
		if arena.fighting:                         # nhung do, kinh nghiem vua kiem trong tran thi khong duoc mat
			for k in KIEM_DUOC:
				chot[k] = st[k].duplicate(true) if st[k] is Dictionary or st[k] is Array else st[k]
		_ghi_luu(chot)
		return
	if chot_song:
		for k in ["room", "x", "y"]:
			st[k] = chot[k]
	else:
		st["room"] = room
		st["x"] = arena.hero["pos"].x
		st["y"] = arena.hero["pos"].y
	_nho()
	_ghi_luu(st)

# tat ngang luc nao cung duoc: dang choi thi cu vai giay ghi mot lan
const LUU_MOI := 4.0
const KIEM_DUOC := ["items", "wear", "exp", "diem", "xu", "vl", "da", "trang", "xui", "gio", "ngay", "cr"]
func _tu_luu(dt: float) -> void:
	if auto or training or room == "":
		return
	luu_t += dt
	if luu_t >= LUU_MOI and fade.modulate.a < 0.05 and (not busy or not chot.is_empty()):
		_save()

# nhung thu nho nho cua vung dang dung: bay nao da ha, boss con hoi suc bao lau, dang nho dan duong toi dau
func _nho() -> void:
	var xy := func(p: Dictionary) -> Array: return [p["pos"][0], p["pos"][1]]
	st["dang"] = {"vung": st["room"], "con": packs.map(xy), "cho": cho_ve.map(func(q: Array) -> Array: return xy.call(q[0]) + [maxf(0.0, q[1] - clock)]),
		"hoi": arena.v9.con_het(), "dan": nang.dan}

func _nho_lai() -> void:              # goi sau enter() khi mo lai van
	var d = st.get("dang", {})
	yen_den = clock + 3.0
	if typeof(d) != TYPE_DICTIONARY or d.get("vung", "") != room:
		return
	arena.v9.nap_hoi(d.get("hoi", {}))
	var dan := str(d.get("dan", ""))
	if dan == "chinh" or (dan.begins_with("vung:") and maps.has(dan.substr(5))) or (dan.begins_with("cr:") and not cr.dich(dan.substr(3)).is_empty()) or (dan.begins_with("san:") and int(dan.substr(4)) < st["san"].size()):
		nang.dan = dan
	if typeof(d.get("con")) != TYPE_ARRAY or typeof(d.get("cho")) != TYPE_ARRAY:
		return
	var o := func(p: Dictionary) -> Vector2: return Vector2(p["pos"][0], p["pos"][1])
	var con: Array = d["con"].filter(func(x) -> bool: return typeof(x) == TYPE_ARRAY and x.size() == 2).map(func(x: Array) -> Vector2: return Vector2(float(x[0]), float(x[1])))
	var cho: Array = d["cho"].filter(func(x) -> bool: return typeof(x) == TYPE_ARRAY and x.size() == 3)
	for p in packs.duplicate():
		if con.has(o.call(p)) or o.call(p).distance_to(arena.hero["pos"]) < 62.0:      # con, hoac chinh la bay dang danh do
			continue
		packs.erase(p)
		for x in cho:
			if Vector2(float(x[0]), float(x[1])) == o.call(p):
				cho_ve.append([p, clock + clampf(float(x[2]), 0.0, 14.0)])

# ghi ra file tam roi moi thay file cu: may tat giua luc ghi thi van con ban cu nguyen ven.
# Moi phut cat them mot ban .truoc: mat dien dung luc dia chua kip ghi xong thi mat nhieu nhat chung mot phut.
func _ghi_luu(d: Dictionary) -> void:
	var chu := JSON.stringify(arena.v9.pb.ghi(d))
	if chu == luu_cuoi:
		return
	var f := FileAccess.open(save_path + ".tam", FileAccess.WRITE)
	if f == null:
		_luu_hong()
		return
	f.store_string(chu)
	var ok := f.get_error() == OK
	f.close()
	if not ok:
		_luu_hong()
		return
	if truoc_luc < 0.0 or clock - truoc_luc > 60.0:
		truoc_luc = clock
		if not _doc_luu(save_path).is_empty():      # ban chinh hong thi khong de no de len ban .truoc con tot
			DirAccess.copy_absolute(save_path, save_path + ".truoc")
	if DirAccess.rename_absolute(save_path + ".tam", save_path) == OK:
		luu_cuoi = chu
		mang.co_luu(chu)
	else:
		_luu_hong()

var bao_hong := -999.0
func _luu_hong() -> void:          # khong ghi duoc (het cho, thu muc bi khoa): noi cho nguoi choi biet, moi phut mot lan
	if clock - bao_hong > 60.0:
		bao_hong = clock
		tu.bao("Không lưu được ván chơi! Máy hết chỗ trống hoặc bị khóa. Dọn bớt máy rồi hẵng thoát.", 8.0)

func _doc_duoc() -> bool:          # con ban luu nao mo duoc khong
	return ["", ".cu", ".truoc"].any(func(d: String) -> bool: return not _doc_luu(save_path + d).is_empty())

func ten_hien() -> String:        # ten tren dau minh: choi online thi la ten da dat
	return mang.toi["ten"] if mang.on else nv.ten()

func _doc_luu(p: String) -> Dictionary:
	if not FileAccess.file_exists(p):
		return {}
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(p)) != OK or typeof(j.data) != TYPE_DICTIONARY or not j.data.has("stage"):
		return {}
	return j.data

func _load() -> bool:
	var d := _doc_luu(save_path)
	if d.is_empty():               # file hong: lay ban cat gan nhat, roi moi toi ban cua lan choi truoc
		if FileAccess.file_exists(save_path):      # giu lai ban hong, dung de lan luu sau de len mat
			DirAccess.copy_absolute(save_path, save_path + ".hong")
		var phu := [save_path + ".cu", save_path + ".truoc"]
		if FileAccess.get_modified_time(phu[1]) > FileAccess.get_modified_time(phu[0]):
			phu.reverse()
		d = _doc_luu(phu[0])
		if d.is_empty():
			d = _doc_luu(phu[1])
		if d.is_empty():
			return false
	else:
		DirAccess.copy_absolute(save_path, save_path + ".cu")
	st = _new_state()
	var moi: Dictionary = st.duplicate(true)
	st["che"] = "truyen"          # file luu cu la che do cot truyen
	st["nv"] = "khoi"
	st.merge(d, true)
	kho.don(moi)
	capdo.don()
	cr.don()
	# file luu cu chua co vo: bu lai nhung mon da toi luot hoc
	if st["vo"].is_empty() and st["stage"] >= 1:
		st["vo"] = ["hoa"]
		st["mon"] = "hoa"
	if st["met"].has("Gấu") and not st["vo"].has("tho"):
		st["vo"].append("tho")
	st["wear"] = DO.DAU.merged(st["wear"], true)
	kho.nap(d)
	# file luu truoc khi co bac vo: bu bi kip theo doan duong da di
	if not d.has("trang") and st["mon"] != "":
		st["trang"][st["mon"]] = mini(st["stage"], 53)
	for id in st["kham"].keys():
		if not st["items"].has(id):
			st["kham"].erase(id)
	for o in DO.O:
		if not st["items"].has(st["wear"].get(o, "")):
			st["wear"][o] = DO.DAU[o]
			if o == "an" and d.has("xu"):          # an het that thi de trong
				st["wear"][o] = "com1" if st["items"].has("com1") else ""
			elif DO.DAU[o] != "":
				st["items"][DO.DAU[o]] = maxi(1, int(st["items"].get(DO.DAU[o], 0)))
	# file luu cu co the dat Khoi vao cho nay da co nha hoac cay
	arena.v9.nap(st["room"])      # luu luc dang o vung san
	bht.nap(st["room"])
	if not maps.has(st["room"]):
		st["room"] = "nui"
	room = st["room"]
	if blocked(Vector2(st["x"], st["y"])):
		st["x"] = maps[room]["start"][0]
		st["y"] = maps[room]["start"][1]
	room = ""
	return true

# ban choi thu kem mot file luu dung ngay dau chuong moi; choi thu ghi rieng, khong dung toi van dang choi
const THU_MOI := "res://thu_chuong_moi.json"
const THU_PHA := "res://thu_pha_dao.json"      # van da pha dao: thu do du, da Thanh
const THU_VIP := "res://thu_vip.json"          # du moi mon do, xu, da, vat lieu (cong_cu/tao_van_vip.py)
var mau_thu := THU_MOI
const LUU_THU := "user://choi_thu.json"
func _mo_thu() -> bool:                # bat dau van thu moi tinh
	save_path = LUU_THU
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(FileAccess.get_file_as_string(mau_thu))
	f.close()
	if not _load():
		return false
	_vip_luot()
	return true

func _vip_luot() -> void:                # van VIP: nhieu luot quay, dap nieu, quy thuong lon de thu het tro
	if mau_thu == THU_VIP:
		var c: Dictionary = bht_choi.so()
		c.merge({"quay": 99, "nieu": 99, "quy": 999999, "ngay": int(st["ngay"]), "luc": Time.get_unix_time_from_system()}, true)

func _noi_van(p: String) -> String:      # "cấp 12, Làng Gióng"
	var d := _doc_luu(p)
	return "cấp %d" % capdo.cap_tu(int(d["exp"])) if d.has("exp") else "đang chơi dở"

# co ca van chinh lan van thu: hoi choi tiep van nao, van vua choi nam tren. "" = quay lai
func _chon_van(chinh: String) -> String:
	if _doc_luu(LUU_THU).is_empty() or chinh == LUU_THU:
		return chinh
	if _doc_luu(chinh).is_empty() and _doc_luu(chinh + ".truoc").is_empty():
		return LUU_THU
	var ds := [chinh, LUU_THU]
	if FileAccess.get_modified_time(LUU_THU) > FileAccess.get_modified_time(chinh):
		ds.reverse()
	var c := await choose(ds.map(func(p: String) -> String: return ("Ván thử, " if p == LUU_THU else "Ván của mình, ") + _noi_van(p)) + ["Quay lại"])
	return ds[c] if c < 2 else ""

func _title() -> void:
	room = ""
	busy = true
	arena.visible = false
	nv.cho_moi = nv.doc_luu()
	st = _new_state()
	var pick := ""
	var on_moi := false
	var on_manh := false
	var chinh := save_path
	if mang.loi_cho != "":
		var lc: String = mang.loi_cho
		mang.loi_cho = ""
		await mang.bang.bao_to(lc)
	while true:
		save_path = chinh
		var opts := ["Chơi mới", "Chơi online", "Phòng tập", "Cách chơi", "Cài đặt", "Thoát"]
		if FileAccess.file_exists(save_path) or FileAccess.file_exists(save_path + ".truoc") or not _doc_luu(LUU_THU).is_empty():
			opts.push_front("Chơi tiếp")
		if touch_only:               # dien thoai thoat bang nut Home; bot mot dong cho vua man hinh
			opts.erase("Thoát")
		if FileAccess.file_exists(THU_MOI):
			opts.insert(opts.find("Phòng tập"), "Ván mạnh sẵn để thử")
		var c := await choose(opts)
		pick = opts[c]
		if pick == "Chơi mới":
			var k := await choose(["Phiêu lưu: thoại ngắn, săn đồ, đánh boss", "Cốt truyện: đọc đủ lời thoại", "Quay lại"])
			if k == 2:
				continue
			if (FileAccess.file_exists(save_path) or _doc_duoc()) and await choose(["Quay lại", "Bỏ ván cũ, chơi lại từ đầu"]) == 0:
				continue
			che_moi = ["pl", "truyen"][k]
			if not await nv.chon():
				continue
			break
		if pick == "Chơi tiếp" and FileAccess.file_exists(save_path) and not _doc_duoc() and _doc_luu(LUU_THU).is_empty():
			DirAccess.copy_absolute(save_path, save_path + ".hong")
			await mang.bang.bao_to("Ván cũ bị hỏng, không mở được. File hỏng được giữ lại với đuôi .hong. Muốn chơi thì chọn Chơi mới.", "Chơi tiếp")
			continue
		if pick == "Chơi online":
			var cua: String = await mang.bang.vao_cua()
			if cua == "":
				continue
			on_moi = cua == "moi"
			if on_moi:
				var ks := ["Phiêu lưu: thoại ngắn, săn đồ, đánh boss", "Cốt truyện: đọc đủ lời thoại", "Quay lại"]
				if mang.thu and FileAccess.file_exists(THU_VIP):
					ks.append("Nhân vật VIP, đủ mọi món đồ (chỉ máy chủ thử)")
				var ko := await choose(ks)
				if ko == 2:
					continue
				if ko == 3:
					var fm := FileAccess.open(mang.duong_luu(), FileAccess.WRITE)
					fm.store_string(FileAccess.get_file_as_string(THU_VIP))
					fm.close()
					save_path = mang.duong_luu()
					on_manh = true
					mau_thu = THU_VIP
					on_moi = false
					break
				che_moi = ["pl", "truyen"][ko]
				if not await nv.chon():
					continue
			save_path = mang.duong_luu()
			break
		if pick == "Cách chơi":
			gdn.mo_cach_choi()
			await closed
			continue
		if pick == "Chơi tiếp":
			var van := await _chon_van(chinh)
			if van == "":
				continue
			save_path = van
			break
		if pick == "Ván mạnh sẵn để thử" and not _doc_luu(LUU_THU).is_empty():
			var c2 := await choose(["Chơi tiếp ván thử", "Bắt đầu lại ván thử", "Quay lại"])
			if c2 == 2:
				continue
			if c2 == 0:
				save_path = LUU_THU
				pick = "Chơi tiếp"
		if pick == "Ván mạnh sẵn để thử" and FileAccess.file_exists(THU_PHA):
			var c3 := await choose(["VIP: đủ mọi món đồ, 10 triệu xu", "Vừa phá đảo: săn thần, độ dữ", "Giữa truyện: đi tiếp cốt truyện", "Quay lại"])
			if c3 == 3:
				continue
			mau_thu = [THU_VIP, THU_PHA, THU_MOI][c3]
		if pick != "Cài đặt":
			break
		_open_settings(true)
		await closed
	if pick == "Thoát":
		get_tree().quit()
	elif pick.begins_with("Phòng"):
		await _phong_tap()
		_title()
	elif pick == "Ván mạnh sẵn để thử" and _mo_thu():
		enter(st["room"], Vector2(st["x"], st["y"]))
		busy = false
	elif pick == "Chơi online" and not on_moi and not _load():
		await mang.bang.bao_to("Bản lưu trên máy chủ không đọc được. Chưa có gì bị ghi đè, báo người quản trị giúp nhé.")
		save_path = chinh
		_title()
	elif pick == "Chơi online":
		if on_moi:
			st = _new_state()
			enter("nui", Vector2(300, 250))
		else:
			enter(st["room"], Vector2(st["x"], st["y"]))
			_nho_lai()
			if on_manh:
				_vip_luot()
		mang.bat_dau(mang.bang.chao)
		busy = false
		if on_moi or on_manh:
			_save()
		if mang.loi_cho != "":
			tu.bao(mang.loi_cho, 8.0)
			mang.loi_cho = ""
	elif pick == "Chơi tiếp" and _load():
		enter(st["room"], Vector2(st["x"], st["y"]))
		_nho_lai()
		busy = false
	else:
		st = _new_state()
		enter("nui", Vector2(300, 250))
		busy = false

# phong tap: moi dot quai mac mot bo khac, de xem het hieu ung
var tap_cap := 0
var tap_i := 0
var tap_note := ""
func next_set() -> void:
	if not training or tap_cap == 0:
		return
	var names: Array = []
	for o in DO.O:
		var pool: Array = DO.goc.keys().filter(func(k: String) -> bool: return DO.all[k]["o"] == DO.loai(o) and DO.all[k]["cap"] == tap_cap)
		var id: String = pool[(tap_i + int(o == "nhan2")) % pool.size()] if not pool.is_empty() else (DO.DAU["an"] if tap_cap != 5 or o != "an" else "yen4")
		st["items"][id] = 1
		st["wear"][o] = id
		names.append(DO.all[id]["ten"])
	tap_i += 1
	tap_note = "Đang mặc: " + ", ".join(names)
	_sum()
	arena.rice = int(g("lan"))

# vong chon mon, chon do, tap, roi hoi tiep; buoc nao cung co duong ra
func _phong_tap() -> void:
	var mon := ""
	var cap := -1
	while true:
		busy = true
		if mon == "":
			var c := await choose(VO.ORDER.map(func(k: String) -> String: return "%s (hệ %s)" % [VO.MON[k]["ten"], VO.MON[k]["he"]]) + ["Quay lại"])
			if c >= VO.ORDER.size():
				return
			mon = VO.ORDER[c]
			var d := await choose(["Đồ thường", "Đồ Quý, mỗi đợt một bộ", "Đồ Thần, mỗi đợt một bộ", "Đồ Thần Thoại, mỗi đợt một bộ", "Quay lại"])
			if d == 4:
				mon = ""
				continue
			cap = [0, 3, 4, 5][d]
		roi = ""
		var won := await _training(mon, cap)
		var kieu := roi
		roi = ""
		if kieu == "nghi":
			return
		if kieu != "doi":
			var c := await choose([("Tập lại" if won else "Thử lại"), "Đổi môn, đổi đồ", "Quay lại"])
			if c == 2:
				return
			if c == 0:
				continue
		mon = ""

func _training(pick := "hoa", cap := 0) -> bool:
	busy = true
	st = _new_state()
	st["vo"] = VO.ORDER.duplicate()
	st["mon"] = pick
	tap_cap = cap
	tap_i = 0
	tap_note = ""
	arena.khi = 0.0
	st["party"] = ["coc", "cua", "gau"]
	st["call"] = ["ong", "cop"]
	training = true
	enter("troi", Vector2(320, 250))
	var won := await fight([["nang", "nang"], ["dalan", "qua"], ["nang", "nang", "nang", "qua"], ["dalan", "dalan", "qua", "qua"], ["han"]])
	if won:
		await noi("", "Xong cả năm đợt.")
	training = false
	room = ""
	arena.visible = false
	return won

# ---------- tu kiem thu ----------
func _shot(tag: String) -> void:
	shot_n += 1
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [shot_dir, shot_n, tag])

func _key(code: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = down
	Input.parse_input_event(e)

func _tap(code: Key, hold := 0.05) -> void:
	_key(code, true)
	await get_tree().create_timer(hold).timeout
	_key(code, false)

# may tu choi: ap sat, chem, ne khoang 70% don
var bot_shots := {}
var bot_tell := true
# huong di vong qua tuong toi mot cho
func _loi(to: Vector2) -> Vector2:
	var w: PackedVector2Array = arena.grid.get_point_path(arena._cell(arena.hero["pos"]), arena._cell(to), true)
	var hp: Vector2 = arena.hero["pos"]
	if w.size() <= 2 or to.distance_to(hp) < 14.0:
		return to - hp
	return (w[1] if w[1].distance_to(hp) > 5.0 else w[2]) - hp

func _bot() -> void:
	var a := arena
	var hp: Vector2 = a.hero["pos"]
	var f: Dictionary = a._nearest(hp, 999.0)
	a.hold_atk = false
	a.move = Vector2.ZERO
	var kind: String = a.job.get("kind", "")
	if kind == "sanb":
		a.v9.lai_bot()
		return
	if kind == "long" and (f.is_empty() or not a.job.has("dot")):
		a.move = _loi(Vector2(a.job["pts"][mini(a.job["done"], a.job["pts"].size() - 1)]))
		return
	if kind == "hotong" and f.is_empty():
		var w: Vector2 = Vector2(a.job["pos"]) + Vector2(0, -22) - hp
		a.move = w if w.length() > 20.0 else Vector2.ZERO
		return
	if kind in ["lua", "den", "sap", "sau", "cay"] and _bot5(kind):
		return
	if kind in a.v6.VIEC:
		var y: Dictionary = a.v6.y_dinh()
		if not y.is_empty():
			var toi: Vector2 = y["toi"]
			a.move = _loi(toi) if toi.distance_to(hp) > 5.0 else Vector2.ZERO
			if y.get("danh", false):
				a.want_atk = 0.1
			return
		if not f.is_empty() and f["ai"] == "cong" and f["state"] == "bao" and f["move"] == "huc" and f["t"] < 0.12:
			a.move = Vector2(f["dir"]).orthogonal()
			a.want_dodge = 0.1
			return
	if kind in a.v7.VIEC:
		var y: Dictionary = a.v7.y_dinh()
		if not y.is_empty():
			var toi: Vector2 = y["toi"]
			a.move = _loi(toi) if toi.distance_to(hp) > 5.0 else Vector2.ZERO
			if y.get("danh", false):
				a.want_atk = 0.1
			return
	if kind in a.v8.VIEC or kind in a.v10.VIEC:
		var y: Dictionary = a.v8.y_dinh() if kind in a.v8.VIEC else a.v10.y_dinh()
		if not y.is_empty():
			var toi: Vector2 = y["toi"]
			a.move = _loi(toi) if toi.distance_to(hp) > 5.0 else Vector2.ZERO
			if y.get("danh", false):
				a.want_atk = 0.1
			return
	if a.job.has("chieng") and a.foes.any(func(x: Dictionary) -> bool: return x["state"] == "bao") and a.trong_duoc():
		a.want_tell = 0.1
		return
	if kind == "ngua":
		var y: Vector2 = a.giua_duong(hp.x - 50.0)
		a.move = Vector2(-50.0, clampf((y.x + y.y) / 2.0 - hp.y, -40.0, 40.0))
		if a.job["rao"].any(func(r: Dictionary) -> bool: return r["x"] > 0.0 and hp.x - r["x"] < 34.0 and hp.x > r["x"]):
			a.want_dodge = 0.1
		return
	if kind == "yem" and a.job.has("nho") and a.job["nho"] >= 5 and Vector2(a.job["go"]).distance_to(hp) > a.job["kho"] * 0.7:
		a.move = _loi(a.job["go"])
		return
	if not a.job.has("chieng") and a.job.get("trong", 0) > a.waves.size() and a.foes.size() >= 3 and a.foes.filter(func(x: Dictionary) -> bool: return x["stun"] > 0.0).is_empty():
		a.move = _loi(a.job["pos"] + Vector2(0, 24))
		if a.trong_duoc():
			a.want_tell = 0.1
		return
	if not f.is_empty() and f["ai"] == "ke" and f["state"] != "duoi" and f["move"] in ["gay", "long"]:
		var tag: String = "boss_" + f["move"] + str(int(f["t"] * 4.0)) + f["state"]
		if not bot_shots.has(tag):
			bot_shots[tag] = true
			_shot(tag)
	if not f.is_empty() and f["ai"] == "ke" and f["state"] == "bao" and f["move"] == "gay":
		var best := Vector2.INF
		for q in a.cols:
			if a.safe_spot(q, f["pos"]).distance_to(hp) < best.distance_to(hp):
				best = a.safe_spot(q, f["pos"])
		if best != Vector2.INF:
			a.move = best - hp if best.distance_to(hp) > 3.0 else Vector2.ZERO
		elif f["t"] < 0.08:
			a.want_dodge = 0.1
		return
	if a.job.has("re"):
		for r in a.job["re"]:
			if r["bat"]:
				a.move = Vector2(r["pos"]) - hp
				return
	if a.job.has("che") and a.carrying and a.gust() > 0:
		var c: Vector2 = a.job["che"][0]
		for q in a.job["che"]:
			if hp.distance_to(q) < hp.distance_to(c):
				c = q
		a.move = c + Vector2(-22, 0) - hp if hp.distance_to(c) > 28.0 else Vector2.ZERO
		return
	if f.is_empty():
		if a.job.get("kind", "") == "ganh":
			a.move = Vector2(a.job["b"] if a.carrying else a.job["a"]) - hp
		return
	if a.hero["state"] == "noi":
		if a.hero["t"] > 0.35 and not bot_shots.has("ke%d" % a.told):
			bot_shots["ke%d" % a.told] = true
			_shot("bot_ke")
		return
	for e in a.fx:
		if String(e.get("fn", "")).begins_with("n_") and e["t"] < 0.42 and not bot_shots.has(e["fn"] + str(a.stats["ke"] if a.stats.has("ke") else 0)):
			bot_shots[e["fn"] + str(a.stats["ke"] if a.stats.has("ke") else 0)] = true
			_shot("bot_" + e["fn"])
	if f.get("khung", 0.0) > 0.0 and bot_tell:
		if a.foes.any(func(x: Dictionary) -> bool: return x["state"] in ["bao", "danh"] and Vector2(x["pos"]).distance_to(hp) < 90.0):
			f = a._nearest(hp, 999.0, true)
		else:
			a.move = Vector2(f["pos"]) - hp if Vector2(f["pos"]).distance_to(hp) > 40.0 else Vector2.ZERO
			a.want_tell = 0.1
			if a.job.get("kind", "") != "ganh" or not a.carrying:
				return
	if f.is_empty():
		return
	var to: Vector2 = f["pos"] - hp
	if f.has("khien") and f["state"] != "rest" and f["stun"] <= 0.0 and Vector2(f["dir"]).dot(-to) > 0.0:
		a.move = to.orthogonal() + to * 0.25
	elif to.length() > f["r"] + 24.0:
		a.move = _loi(f["pos"]) if to.length() > 60.0 else to
	else:
		a.want_atk = 0.1
	for x in a.foes:
		if x["state"] == "bao" and x["t"] < 0.08 and Vector2(x["pos"]).distance_to(hp) < 125.0:
			if x.get("bot", -1) != x["n"]:
				x["bot"] = x["n"]
				if randf() < 0.7:
					a.move = Vector2(x["dir"]).orthogonal()
					a.want_dodge = 0.1
	if a.job.get("kind", "") == "ganh" and (a.carrying or to.length() > 110.0):
		a.move = Vector2(a.job["b"] if a.carrying else a.job["a"]) - hp
	for z in a.zones:
		if z["dmg"] > 0.0 and z["t"] > 0.0 and hp.distance_to(z["pos"]) < z["r"] + 6.0:
			a.move = hp - Vector2(z["pos"]) + Vector2(0.1, 0.1)
			a.want_atk = 0.0
	if to.length() < 62.0 and not a.hero["state"] in ["chieu", "ne"]:
		for i in [3, 0, 1, 2]:
			if a.ready_sk(i) and (i == 3 or randf() < 0.08):
				a.ask(i)
				break
	if a.hero["hp"] < 45.0:
		a.eat()
	for id in st["call"].slice(0, 3):
		if a.call_friend(id) and not bot_shots.has(id):
			bot_shots[id] = true
			_shot("goi_" + id)

# may tu choi cac viec chuong 5; tra ve true neu da lo xong buoc di
func _bot5(kind: String) -> bool:
	var a := arena
	var hp: Vector2 = a.hero["pos"]
	for z in a.zones:
		if z["dmg"] > 0.0 and z["t"] > 0.0 and hp.distance_to(z["pos"]) < z["r"] + 7.0:
			a.move = hp - Vector2(z["pos"]) + Vector2(0.1, 0.1)
			if kind == "cay":
				var c: Vector2 = a.job["pos"]
				a.move = (hp - Vector2(z["pos"])) * 0.4 + (Vector2(0, 1) if hp.y > z["pos"].y else Vector2(0, -1)) * 6.0 + (c + Vector2(0, 60) - hp).limit_length(3.0)
				if z["t"] < 0.12:
					a.want_dodge = 0.1
			return true
	match kind:
		"lua":
			if a.carrying:
				a.move = _loi(a.job["pos"])
				return true
			if a.job["lua"] < 60.0:
				var q: Array = a.job["cui"].duplicate()
				q.sort_custom(func(x: Vector2, y: Vector2) -> bool: return hp.distance_to(x) < hp.distance_to(y))
				a.move = _loi(q[0])
				return true
		"den":
			var l: Dictionary = a.den_gan(hp, false)
			if not l.is_empty():
				a.move = _loi(a.chan_den(l)) if hp.distance_to(a.chan_den(l)) > 18.0 else Vector2.ZERO
				return true
		"sap":
			var ke: Array = a.job["goc"].filter(func(q: Vector2) -> bool: return q.x > hp.x + 12.0)
			var con: float = a.NANG_LEN[1] - a.job["ck"]
			if a.pha_nang() == 2 and a.tren_re(hp):
				a.move = Vector2.ZERO
			elif ke.is_empty():
				a.move = _loi(a.job["b"] + Vector2(6, 0))
			elif a.tren_re(hp) and a.job["ck"] < a.NANG_LEN[1] and hp.distance_to(ke[0]) / 85.0 > con:
				a.move = Vector2.ZERO
			else:
				a.move = _loi(ke[0] - Vector2(0, 7))
			return true
		"sau":
			var di := -1.0 if a.job["luot"] == 1 else 1.0
			var ke: Array = a.job["sau"].filter(func(c: Dictionary) -> bool: return (c["pos"].x - hp.x) * di > 14.0 and a.sau_noi(c) == 0 and c["pos"].distance_to(hp) < 78.0)
			ke.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x["pos"].distance_to(hp) < y["pos"].distance_to(hp))
			if hp.x > 965.0 if di > 0.0 else hp.x < 850.0:
				a.move = Vector2(di, 0)
			elif not ke.is_empty():
				a.move = Vector2(ke[0]["pos"]) - Vector2(0, 5) - hp
			elif not a.tren_sau(hp) and hp.x > 822.0 and hp.x < 985.0:
				a.move = Vector2(di, 0)
			return true
		"cay":
			var re: Array = a.foes.filter(func(x: Dictionary) -> bool: return x["ai"] == "re")
			if not re.any(func(x: Dictionary) -> bool: return x["state"] == "xanh"):
				a.move = Vector2(a.job["pos"]) + Vector2(46, 52) - hp
				if a.move.length() < 8.0:
					a.move = Vector2.ZERO
				if a.hero["hp"] < 45.0:
					a.eat()
				return true
	return false

func _go(id: String) -> void:
	if id.begins_with(">"):
		for x in maps[room]["exits"]:
			if x["to"] == id.substr(1):
				arena.hero["pos"] = Vector2(x["rect"][0] + x["rect"][2] / 2.0, x["rect"][1] + x["rect"][3] / 2.0)
				while room != x["to"] or busy:
					await get_tree().process_frame
				await get_tree().create_timer(0.3).timeout
				await _shot("map_" + room)
				return
	for t in things:
		if t["id"] == id:
			arena.hero["pos"] = t["pos"] + Vector2(0, 14)
			await _interact()
			return
	push_error("Khong thay vat: " + id)

func _finger(p: Vector2, down: bool, i := 0) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = get_viewport().get_final_transform() * p
	e.pressed = down
	Input.parse_input_event(e)

# tung tung chieu cua tung mon vao quai dung im, xem co tac dung khong
func _vo_test() -> void:
	st = _new_state()
	st["vo"] = VO.ORDER.duplicate()
	st["mon"] = "hoa"
	enter("troi", Vector2(320, 230))
	busy = false
	hud.pad_on = true
	await _tap(KEY_V)
	_check(overlay != null, "V: mo bang vo")
	for m in VO.ORDER:
		_fill_vo(m)
		await get_tree().create_timer(0.1).timeout
		await _shot("bang_" + m)
	_close_overlay()
	lock = Rect2(_cam_at(Vector2(320, 230)), Vector2(480, 270))
	var a := arena
	for m in VO.ORDER:
		st["mon"] = m
		for i in 4:
			a.fighting = true
			a.foes.clear()
			a.scd.clear()
			a.khi = 100.0 if i == 3 else 0.0
			a.hero["pos"] = Vector2(320, 230)
			a.hero["hp"] = 50.0
			a.hero["state"] = ""
			for q in [Vector2(30, 0), Vector2(46, 14), Vector2(-30, 8)]:
				a._spawn("dacon", Vector2(320, 230) + q)
			for f in a.foes:
				f["hp"] = 5000.0
				f["max"] = 5000.0
				f["stun"] = 99.0
			var sk: Dictionary = VO.MON[m]["sk"][i]
			var key: Key = [KEY_U, KEY_I, KEY_L, KEY_R][i]
			if i == 1:        # chieu thu hai bam bang ngon tay
				var at: Vector2 = Vector2(420, 171)
				_finger(at, true)
				await get_tree().process_frame
				_finger(at, false)
			else:
				await _tap(key, 0.02)
			await get_tree().create_timer(0.14).timeout
			await _shot("%s_%d" % [m, i])
			if sk["kind"] == "the":
				a.hit_hero(20.0, Vector2.RIGHT)
			await get_tree().create_timer(1.5).timeout
			var hurt: int = a.foes.filter(func(f: Dictionary) -> bool: return f["hp"] < 5000.0).size()
			var ok: bool = hurt > 0 and a.hero["hp"] >= 50.0 and a.hero["state"] == ""
			if sk["kind"] == "ho":
				ok = a.hero["hp"] > 60.0 and a.hero["armor"] > 0.0
			if sk["kind"] in ["dai", "non", "luot"]:
				ok = ok and a.foes[2]["hp"] == 5000.0     # con sau lung khong duoc trung
			_check(ok and (i == 3 or a.scd.get(i, 0.0) > 0.0), "%s / %s: trung %d con" % [VO.MON[m]["ten"], sk["ten"], hurt])
			_check(not a.ready_sk(i), "  phai cho moi dung lai")
	a.fighting = false
	a.foes.clear()

func _dummies(hp := 5000.0) -> void:
	var a := arena
	a._end(false)
	a.fighting = true
	a.khi = 0.0
	a.hero["inv"] = 0.0
	a.hero["pos"] = Vector2(320, 230)
	a.hero["dir"] = Vector2.RIGHT
	for q in [Vector2(28, 0), Vector2(44, 12), Vector2(-28, 6)]:
		a._spawn("dacon", Vector2(320, 230) + q)
	for f in a.foes:
		f["hp"] = hp
		f["max"] = 5000.0
		f["stun"] = 99.0

func _wear_test(ids: Array) -> void:
	arena._end(false)      # dang danh thi khong cho doi do
	st["wear"] = DO.DAU.duplicate()
	for id in ids:
		st["items"][id] = 20 if DO.all[id]["o"] == "an" else 1
		wear(id)

func _do_test() -> void:
	st = _new_state()
	st["mon"] = "hoa"
	st["vo"] = ["hoa"]
	enter("troi", Vector2(320, 230))
	busy = false
	var a := arena
	# du lieu: moi cap dung so dong, o nao cung du bon cap
	var bad := 0
	for id in DO.goc:
		var d: Dictionary = DO.all[id]
		var n: int = d["so"].size() - (2 if d["o"] == "an" else 0)
		var want: int = [0, 1, 2, 3, 3, 3][d["cap"]] - ([0, 1, 1, 2, 2, 2][d["cap"]] if d["o"] == "an" else 0)
		if n != want or (d["rieng"] != "") != (d["cap"] >= 4) or not art.spr.has("vp_" + id) or not DO.phep(id).all(func(k: String) -> bool: return DO.RIENG.has(k)):
			bad += 1
			print("  sai: ", id)
	_check(bad == 0 and DO.goc.size() == 106, "106 mon dung quy tac cap")
	# ti le roi
	var cnt := [0, 0, 0, 0, 0]
	for i in 20000:
		cnt[DO.roll_cap("bay", 0)] += 1
	print("  roi tu bay quai: ", cnt)
	_check(absf(cnt[1] / 200.0 - 60) < 2 and absf(cnt[2] / 200.0 - 30) < 2 and absf(cnt[3] / 200.0 - 9) < 1.2 and cnt[4] > 100 and cnt[4] < 300, "ti le roi dung bang")
	var worst := 0
	for i in 300:
		loot("bay")
		worst = maxi(worst, int(st["xui"]))
	_check(worst <= DO.XUI, "xui nhat %d lan la phai ra do Quy" % DO.XUI)
	toasts.clear()
	# mac do
	st["items"] = {"riu1": 1, "ao1": 1, "com1": 1}
	_wear_test(["to4", "riu4", "rua4"])
	_check(a.hero["max"] == 135.0 and g("cong") == 28.0 and g("chi") == 22.0, "cong chi so khi deo")
	_dummies()
	a.hit_hero(50.0, Vector2.RIGHT)
	_check(a.hero["hp"] == 135.0 - 42.0 and a.foes[0]["hp"] < 5000.0, "giap rua: giam don va hat quai")
	_dummies()
	for i in 5:
		a.hero["hit"] = []
		a.hero["combo"] = 0
		a._slash()
	_check(a.stats.get("set", 0) >= 1, "luoi tam set")
	await _shot("set")
	_wear_test(["kho4"])
	a.fighting = false
	a.refresh()
	a.revived = false
	_dummies()
	a.hit_hero(999.0, Vector2.RIGHT)
	_check(a.hero["hp"] == 56.0 and a.revived, "ao hac: dung day mot lan")
	a.hero["safe"] = 0.0
	a.hero["inv"] = 0.0
	a.hit_hero(999.0, Vector2.RIGHT)
	_check(a.hero["hp"] <= 0.0, "  lan hai thi guc")
	_wear_test(["gay4"])
	_dummies()
	a.hero["combo"] = 2
	a.hero["hit"] = []
	a._slash()
	_check(a.foes[2]["hp"] < 5000.0, "tre dang nga: trung ca sau lung")
	_wear_test(["ao4"])
	_dummies()
	a.hero["hp"] = 50.0
	a.hero["state"] = "ne"
	a.hero["t"] = 0.05
	a.hero["nice"] = false
	a.hit_hero(20.0, Vector2.RIGHT)
	_check(a.hero["hp"] == 58.0, "ao long ngong: ne dep hoi mau")
	a.hero["state"] = ""
	_wear_test(["dao4"])
	_dummies(1000.0)
	var p1: float = 0.0
	var p2: float = 0.0
	for i in 400:
		p1 += a.power({"hp": 1000.0, "max": 5000.0}, 10.0)
		p2 += a.power({"hp": 4000.0, "max": 5000.0}, 10.0)
	_check(p1 / p2 > 1.4 and p1 / p2 < 1.6, "manh guom: dau hon khi quai yeu mau")
	_wear_test(["rua4"])
	a.hero["big"] = true
	a.hero["state"] = "chieu"
	p1 = 0.0
	for i in 400:
		p1 += a.power({"hp": 4000.0, "max": 5000.0}, 10.0)
	a.hero["big"] = false
	p2 = 0.0
	for i in 400:
		p2 += a.power({"hp": 4000.0, "max": 5000.0}, 10.0)
	a.hero["state"] = ""
	_check(p1 / p2 > 1.2 and p1 / p2 < 1.4, "vuot rua: tuyet chieu dau hon")
	_wear_test(["dui4"])
	_dummies()
	st["party"] = ["cop"]
	st["call"] = ["cua"]
	a.set_party(["cop"])
	a.allies[0]["pos"] = Vector2(340, 232)
	a.allies[0]["wait"] = 0.0
	for i in 3:
		a.step(0.02)
	var lost: float = 15000.0 - a.foes[0]["hp"] - a.foes[1]["hp"] - a.foes[2]["hp"]
	_check(lost >= 14.0, "dui trong: ban danh dau hon (%d)" % int(lost))
	a.call_friend("cua")
	_check(absf(a.cds["cua"] - 9.6) < 0.1, "  goi ban cho ngan hon")
	_wear_test(["dao4b"])
	_dummies()
	a.rice = 1
	a.hero["hp"] = 20.0
	a.eat()
	_check(a.hero["hp"] == a.hero["max"] and a.hero["safe"] == 2.0, "dao tien")
	a._end(false)
	_wear_test(["nieu4", "ngoc4"])
	a.khi = 0.0
	a.begin([["dacon"], ["dacon"]])
	_check(a.khi == 50.0 and a.rice == 4, "ngoc trai: vao tran co Khi")
	a.rice = 1
	a.foes.clear()
	a.step(0.02)
	_check(a.rice == 2, "nieu com day lai")
	a._end(false)
	# va do
	st["items"] = {"riu1": 11, "ao1": 1, "com1": 9, "gay1": 1, "riu2": 1}
	st["vl"] = {"dava": 2}
	st["wear"] = DO.DAU.duplicate()
	_check(spare(1).size() == 11 and merge_up(2) == "", "do dang deo va do an khong bi dem")
	var got := merge_up(1)
	_check(DO.all[got]["cap"] == 2 and int(st["items"].get("riu1", 0)) + int(st["items"].get("gay1", 0)) == 2 and st["items"]["riu1"] >= 1 and st["items"]["com1"] == 9 and nang.n("vl", "dava") == 0 and merge_up(1) == "", "va 10 Thuong thanh 1 Tot, giu mon dang deo")
	# luu
	st["items"] = {"riu1": 1, "ao1": 1, "com1": 1}
	st["party"] = []
	st["call"] = []
	enter("nui", Vector2(140, 345))
	var n0: int = st["items"].size()
	_chest("ruong1")
	_chest("ruong1")
	_check(st["items"].size() == n0 + 1 and st["ruong"] == ["nuiruong1"], "ruong mo mot lan")
	await get_tree().create_timer(0.2).timeout
	await _shot("ruong")
	wear("riu1")
	var keep := JSON.stringify([st["items"], st["wear"]])
	_check(_load() and JSON.stringify([st["items"], st["wear"]]) == keep, "luu va doc lai do")
	var old := FileAccess.open(save_path, FileAccess.WRITE)
	old.store_string('{"stage": 1, "party": [], "call": [], "met": [], "room": "nui", "x": 300, "y": 250}')
	old.close()
	_check(_load() and st["wear"]["vu"] == "riu1" and st["items"].has("com1"), "file luu cu duoc phat do dau game")
	room = ""
	enter("nui", Vector2(300, 250))
	for id in DO.goc:
		st["items"][id] = 1 + int(id == "riu2") + 2 * int(id == "gay1")
	wear("riu4")
	wear("ao3")
	wear("ngoc4")
	wear("chung2")
	await _tap(KEY_TAB)
	_check(overlay != null, "Tab: mo vat pham")
	await get_tree().create_timer(0.1).timeout
	await _shot("gui_do")
	_fill_bag("ngoc4", 1)
	await get_tree().create_timer(0.1).timeout
	await _shot("gui_va")
	_fill_bag("ao4", 0)
	await get_tree().create_timer(0.1).timeout
	await _shot("gui_so")
	var loi := ""
	for w in [["riu4", "ao3", "da3", "chung2"], ["dao3", "to3", "dao3b", "dua3"]]:
		for id in w:
			wear(id)
		for id in DO.goc:
			_fill_bag(id, 1)
			for _i in 2:
				await get_tree().process_frame
			loi = tui.loi_bo_cuc() if loi == "" else loi
			_fill_bag(id, 0)
			for _i in 2:
				await get_tree().process_frame
			loi = tui.loi_bo_cuc() if loi == "" else loi
	_check(loi == "", "tui do khong tran, khong de chu " + loi)
	_close_overlay()

# chay that tung chieu, tung mon do; dem hieu ung va chup thanh chuoi hinh
func _film(tag: String, frames := 12) -> void:
	if DisplayServer.get_name() == "headless":
		var het := clock + 0.15          # tinh theo giay, de bai kiem dung o moi toc do khung hinh
		while clock < het:
			await get_tree().process_frame
		arena.pops.clear()
		return
	for i in frames:
		for _j in 3:
			await get_tree().process_frame
		arena.pops.clear()
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			var img := get_viewport().get_texture().get_image()
			img.get_region(Rect2i(320, 170, 320, 240)).save_png("%s/hu_%s_%02d.png" % [shot_dir, tag, i])

func _hu_test() -> void:
	st = _new_state()
	st["vo"] = VO.ORDER.duplicate()
	st["mon"] = "hoa"
	enter("troi", Vector2(320, 230))
	busy = false
	lock = Rect2(_cam_at(Vector2(320, 230)), Vector2(480, 270))
	var a := arena
	var hu = a.hu
	var seen: Dictionary = a.stats["hu"]
	for m in (VO.ORDER if part == "hu" else []):
		for i in 4:
			_dummies()
			st["mon"] = m
			a.scd.clear()
			a.khi = 100.0
			a.hero["state"] = ""
			a.fx.clear()
			await _tap([KEY_U, KEY_I, KEY_L, KEY_R][i], 0.01)
			var the: bool = VO.MON[m]["sk"][i]["kind"] == "the"
			if the:
				_check(hu.has_method("g_%s%d" % [m, i]), "dung the %s%d" % [m, i])
				await _film(m + str(i) + "_a", 5)
				a.hit_hero(20.0, Vector2.RIGHT)
			await _film(m + str(i), 12 if i < 3 else 20)
			var fn := "s_%s%d" % [m, i]
			_check(hu.has_method(fn) and seen.has(fn) and hu.CHIEU.has(m + str(i)), "%s: %s" % [VO.MON[m]["sk"][i]["ten"], hu.CHIEU.get(m + str(i), "?")])
	st["mon"] = "hoa"
	for id in (DO.goc.keys() if part == "hu2" else []):
		var d: Dictionary = DO.all[id]
		if d["cap"] < 3:
			continue
		_wear_test([id])
		_dummies()
		a.scd.clear()
		a.fx.clear()
		a.hero["state"] = ""
		a.hero["cd"] = 0.0
		a.hero["hp"] = 50.0
		a.rice = 3
		match String(d["o"]):
			"vu": await _tap(KEY_J, 0.01)
			"ao": await _tap(KEY_K, 0.01)
			"bua": await _tap(KEY_U, 0.01)
			"nhan":
				a.khi = 100.0
				await _tap(KEY_R, 0.01)
			"an": await _tap(KEY_H, 0.01)
		var rieng_moi: bool = phep.HIEU.has(id)      # do dot sau: hinh ghep o phep.gd
		await _film(id)
		if rieng_moi:
			_check(seen.has("i_" + id), "%s: %s" % [d["ten"], phep.HIEU[id][2]])
			continue
		_check(hu.has_method("i_" + id) and seen.has("i_" + id) and hu.DO_VAT.has(id), "%s: %s" % [d["ten"], hu.DO_VAT.get(id, "?")])
		_check(d["cap"] == 3 or d["o"] == "an" or hu.has_method("a_" + id), "  do Than co anh sang rieng")
	_wear_test([])
	st["party"] = ["coc", "cua", "ong"]
	for f in (FRIEND_FX if part == "hu" else []):
		_dummies()
		a.fx.clear()
		a._friend_move({"id": f, "pos": Vector2(300, 230), "the": "", "col": Color.WHITE, "he": "Kim"}, a.foes[0])
		_check(hu.has_method("f_" + f) and seen.has("f_" + f), "the cua " + f)
		await _film("ban_" + f, 8)
	a._end(false)
	# phong tap doi bo do moi dot
	st = _new_state()
	training = true
	tap_cap = 4
	tap_i = 0
	var got := {}
	for i in 3:
		next_set()
		for o in DO.O:
			got[st["wear"][o]] = 1
	_check(got.size() >= 16, "phong tap: 3 dot mac %d mon Than khac nhau" % got.size())
	training = false
	tap_cap = 0
const FRIEND_FX := ["coc", "cua", "ong", "gau", "cop"]

func _touch_test() -> void:
	hud.pad_on = true
	arena.hero["pos"] = Vector2(300, 250)
	await get_tree().create_timer(0.7).timeout
	var x0: float = arena.hero["pos"].x
	_finger(Vector2(60, 200), true, 0)
	await get_tree().process_frame
	var d := InputEventScreenDrag.new()
	d.index = 0
	d.position = get_viewport().get_final_transform() * Vector2(95, 200)
	Input.parse_input_event(d)
	await get_tree().create_timer(0.3).timeout
	_check(arena.hero["pos"].x > x0 + 15, "can ao: chay")
	_finger(Vector2(438, 226), true, 1)
	await get_tree().create_timer(0.06).timeout
	_check(arena.hero["state"] == "chem", "vua chay vua bam nut danh (2 ngon)")
	await _shot("cam_ung")
	_finger(Vector2(438, 226), false, 1)
	_finger(Vector2(95, 200), false, 0)
	await get_tree().create_timer(0.5).timeout
	_check(hud.stick == Vector2.ZERO, "tha can ao thi dung")
	for b in [["menu", Vector2(460, 18)], ["bando", Vector2(376, 18)], ["gui", Vector2(418, 18)]]:
		_finger(b[1], true)
		await get_tree().create_timer(0.05).timeout
		_finger(b[1], false)
		await get_tree().create_timer(0.1).timeout
		_check(overlay != null, "nut " + b[0])
		if b[0] in ["bando", "cai"]:
			await _shot(b[0])
		_close_overlay()
		await get_tree().process_frame
	# nut khong duoc de len nhau
	st["call"] = ["cua", "ong", "gau"]
	st["mon"] = "hoa"
	arena.fighting = true
	var bs: Array = hud.buttons()
	arena.fighting = false
	st["call"] = []
	st["mon"] = ""
	var clash := false
	for i in bs.size():
		for j in i:
			clash = clash or bs[i]["pos"].distance_to(bs[j]["pos"]) < bs[i]["r"] + bs[j]["r"]
	_check(not clash, "cac nut khong de nhau")
	# vat can: di thang vao nha thi khong xuyen
	arena.hero["pos"] = Vector2(206, 206)
	await _tap(KEY_W, 0.8)
	_check(arena.hero["pos"].y > 180.0, "khong di xuyen nha")
	hud.pad_on = false

func _check(ok: bool, what: String) -> void:
	print("DAT  " if ok else "HONG ", what)
	if not ok:
		fails += 1
var fails := 0
var part := "phim"

func _finish() -> void:
	print("  ", arena.stats)
	_check(arena.stats["max_attackers"] <= 2, "khong qua 2 quai danh cung luc")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	print("KET QUA ", part, ": ", "DAT" if fails == 0 else "HONG %d" % fails)
	get_tree().quit(mini(fails, 1))

# may choi tron chuong 2, kiem tung luat moi truoc
func _ch2_test() -> void:
	st = _new_state()
	st["stage"] = 8
	st["vo"] = VO.ORDER.duplicate()
	st["mon"] = "hoa"
	st["party"] = ["coc", "gau", "cop"]
	st["call"] = ["ong", "cua"]
	st["items"].merge({"riu3": 1, "ao3": 1, "chung2": 1}, true)
	st["wear"].merge({"vu": "riu3", "ao": "ao3"}, true)
	if part != "ch2":
		await _ch2_play()
		return
	enter("loa", MID)
	var a := arena
	lock = Rect2(_cam_at(MID), Vector2(480, 270))
	a.fighting = true
	a._spawn("linhan", MID + Vector2(20, 0))
	var f: Dictionary = a.foes[0]
	f["state"] = "duoi"
	f["dir"] = Vector2.LEFT
	a._hurt(f, 20.0, "Thổ", Vector2(10, 0))
	var front: float = f["max"] - f["hp"]
	f["hp"] = f["max"]
	a._hurt(f, 20.0, "Thổ", Vector2(-10, 0))
	_check(front > 0.0 and (f["max"] - f["hp"]) > front * 3.0, "linh khien: truoc mat bi do, sau lung an du")
	a.foes.clear()
	a._spawn("ambinh", MID + Vector2(20, 0))
	f = a.foes[0]
	a._hurt(f, 500.0, "Kim", Vector2.ZERO)
	_check(a.foes.size() == 1 and f["nga"] > 0.0, "am binh nga lan dau roi day lai")
	a._hurt(f, 500.0, "Kim", Vector2.ZERO)
	_check(a.foes[0]["khung"] > 0.0, "am binh nga lan hai thi khung, cho ke not")
	a.foes.clear()
	a._spawn("ke", MID + Vector2(0, -60))
	f = a.foes[0]
	_check(a.cols.size() == 4, "san co bon cot")
	a.hero["pos"] = a.safe_spot(COT[3], f["pos"])
	a._crow(f)
	_check(a.hero["stun"] <= 0.0 and a.hero["hp"] == a.hero["max"] and a.cols.size() == 3 and broken.size() == 1, "nap sau cot: khong choang, cot do")
	a._crow(f)
	_check(a.hero["stun"] > 0.0 and a.hero["hp"] < a.hero["max"], "khong nap: bi choang va mat mau")
	a._end(false)
	_cols()
	_check(a.cols.size() == 4 and broken.is_empty(), "vao lai thi cot dung day")
	lock = Rect2()
	for id in ["lieu", "tiem", "my", "chu", "vua", "son", "tan", "su", "ly", "giong"]:
		st["call"] = [id]
		a.fighting = true
		a._spawn("tom", a.hero["pos"] + Vector2(30, 0))
		f = a.foes[0]
		a.hero["hp"] = 30.0
		var h0 := [a.hero["hp"], f["hp"], f["stun"], f.get("cham", 0.0), a.hero["armor"], a.hero["non"], a.hero["ocs"], a.hero["nhanh"]]
		a.cds.clear()
		_check(a.call_friend(id) and [a.hero["hp"], f["hp"], f["stun"], f.get("cham", 0.0), a.hero["armor"], a.hero["non"], a.hero["ocs"], a.hero["nhanh"]] != h0, "goi %s co tac dung" % id)
		a._end(false)
	st["stage"] = 16
	st["call"] = ["ong", "cua", "giong", "son", "tiem", "vua", "my", "lieu", "chu", "tan", "su", "ly"]
	enter("loa", Vector2(500, 720))
	busy = false
	_check(left_side().is_empty(), "du 15 ban")
	_open_team()
	await get_tree().create_timer(0.1).timeout
	_check(overlay.size.y <= 262.0, "bang doi vua man: %d" % int(overlay.size.y))
	await _shot("doi15")
	_close_overlay()
	st["seen"] = maps.keys()
	_open_map()
	await get_tree().create_timer(0.1).timeout
	_check(overlay.size.y <= 270.0, "ban do vua man: %d" % int(overlay.size.y))
	await _shot("bando8")
	_close_overlay()
	_save()
	var keep := JSON.stringify([st["party"], st["call"], st["stage"]])
	st = _new_state()
	_check(_load() and JSON.stringify([st["party"], st["call"], st["stage"]]) == keep, "luu va choi tiep")

# bot choi tung chang, moi chang bat dau dung noi chang truoc ket thuc
func _ch2_play() -> void:
	var leg: Array = {
		"ch2a": [8, ["ong", "cua"], "dong", Vector2(1000, 330), [">lang", "me", "com1", "com2", "com3", "com4", "com5", "me", "xe", "lieu", ">dam"]],
		"ch2b": [12, ["ong", "cua", "giong", "lieu"], "dam", Vector2(60, 330), ["son", "chu", "tda", "tcau", "tday", "tan", ">dao", "tiem", ">dam", ">loa"]],
		"ch2c": [14, ["ong", "cua", "giong", "lieu", "son", "chu", "tan", "tiem"], "loa", Vector2(500, 720), ["su", "ly", "vua", "my"]]}[part]
	st["stage"] = leg[0]
	st["call"] = leg[1]
	enter(leg[2], leg[3])
	bot = true
	busy = false
	var now := func() -> String: return JSON.stringify([st["stage"], st["party"], st["call"], st["com"], st["nghe"], room])
	for id in leg[4]:
		var c0 := clock
		var tries := 0
		var before: String = now.call()
		while tries < 4 and now.call() == before:
			tries += 1
			if id in ["xe", "son", "chu", "tiem", "vua", "my", "lieu", "su", "ly", "com4"]:
				for w in [2.5, 6.0, 11.0]:
					get_tree().create_timer(w).timeout.connect(func() -> void:
						if arena.fighting:
							_shot("tran_" + id))
			await _go(id)
		_check(now.call() != before, "%s: %d giay, thu %d lan, giai doan %d" % [id, int(clock - c0), tries, st["stage"]])
	if part == "ch2c":
		print("  gay ", arena.stats.get("gay", 0), " nap ", arena.stats.get("nap", 0))
		_check(st["stage"] == 16, "het chuong 2")
		_check(st["items"].has("to4"), "ha Bach Ke Tinh duoc Giap Vay Rua Vang")

# chuong 3: luat moi, roi may choi tung chang
func _ch3_test() -> void:
	st = _new_state()
	st["stage"] = 16
	st["vo"] = VO.ORDER.duplicate()
	st["mon"] = "hoa"
	st["party"] = ["coc", "gau", "giong"]
	st["call"] = ["ong", "cua", "cop", "son", "tiem", "vua", "my", "lieu"]
	st["items"].merge({"riu4": 1, "to4": 1, "chung2": 1}, true)
	st["wear"].merge({"vu": "riu4", "ao": "to4"}, true)
	if part != "ch3":
		await _ch3_play()
		return
	st["wear"] = DO.DAU.duplicate()          # xem boss danh the nao khi khong co do khac
	var a := arena
	st["party"] = []
	enter("goc", spot_of("goc", "mieu"))
	var c := spot("mieu")
	var ready := func(k: String) -> Dictionary:
		a._end(false)
		lock = Rect2(_cam_at(c), Vector2(480, 270))
		cam = lock.position
		a.begin([[k]])
		a.foes.clear()
		a.hero["pos"] = c + Vector2(0, 40)
		a.hero["inv"] = 0.0
		a.hero["safe"] = 0.0
		a.hero["stun"] = 0.0
		a._spawn(k, c + Vector2(0, -20))
		return a.foes[0]
	var run := func(s: float) -> void:
		for i in int(s * 60.0):
			a.step(1.0 / 60.0)
	var full: Rect2 = a.ROOM
	a.ROOM = Rect2(_cam_at(c) + Vector2(12, 34), Vector2(456, 218)).intersection(full)
	busy = true
	set_process(false)
	# Chan Tinh
	var f: Dictionary = ready.call("chan")
	f.merge({"state": "bao", "move": "quat", "t": 0.1, "dir": Vector2.DOWN}, true)
	run.call(0.2)
	_check(a.hero["hp"] < a.hero["max"], "chan: dung trong vong duoi thi trung")
	f = ready.call("chan")
	a.hero["pos"] = c + Vector2(130, 40)
	f.merge({"state": "bao", "move": "quat", "t": 0.1, "dir": Vector2.DOWN}, true)
	run.call(0.2)
	_check(a.hero["hp"] == a.hero["max"], "  ra ngoai vong thi khong sao")
	f = ready.call("chan")
	a.hero["pos"] = c + Vector2(150, 60)
	f.merge({"state": "rest", "t": 0.0, "phase": 2, "n": 2}, true)
	run.call(0.7)
	_check(f["an"] and a.dau_chan.size() >= 2, "tang hinh thi de lai %d dau chan" % a.dau_chan.size())
	_check(a._nearest(f["pos"], 200.0, true).is_empty(), "  ban dong hanh khong thay no")
	var hp: float = f["hp"]
	a.in_ally = true
	a._hurt(f, 30.0, "Kim", Vector2.ZERO)
	a.in_ally = false
	_check(f["hp"] == hp and f["an"], "  don cua ban khong lam lo")
	a._hurt(f, 30.0, "Kim", Vector2.ZERO)
	_check(not f["an"] and f["stun"] >= 2.0 and f["hp"] < hp, "  Khoi chem trung thi lo va choang")
	f = ready.call("chan")
	f.merge({"state": "danh", "move": "cuon", "t": 0.4, "dir": Vector2.DOWN}, true)
	run.call(0.35)
	_check(f["state"] == "siet" and a.hero["stun"] > 0.0, "bi cuon thi khong di duoc")
	var left: float = f["siet"]
	a.in_ally = true
	a._hurt(f, 5.0, "Kim", Vector2.ZERO)
	a.in_ally = false
	_check(f["siet"] < left - 1.0, "  ban danh thi long vong siet")
	for i in 14:
		a.want_atk = 0.1
		a.step(1.0 / 60.0)
	_check(f["state"] != "siet" and a.hero["stun"] <= 0.0 and f["stun"] > 0.0, "  bam danh lien tuc thi go duoc")
	f = ready.call("chan")
	f.merge({"state": "danh", "move": "cuon", "t": 0.4, "dir": Vector2.DOWN}, true)
	a.hold_atk = false
	run.call(5.5)
	_check(f["state"] != "siet" and a.hero["hp"] >= 1.0, "  khong lam gi thi 4,5 giay cung duoc tha")
	# Dai Bang
	f = ready.call("dbang")
	a._vut(f, 0.6)
	hp = f["hp"]
	a._hurt(f, 50.0, "Hỏa", Vector2.ZERO)
	_check(f["hp"] == hp, "dai bang tren cao: chem khong toi")
	run.call(0.65)
	_check(f["state"] == "dap" and a.hero["hp"] < a.hero["max"], "sa xuong dau Khoi")
	a._hurt(f, 5.0, "Hỏa", Vector2.ZERO)
	_check(f["state"] == "dap", "  gai ao giap khong lam no roi")
	a.hero["state"] = "chem"
	a._hurt(f, 20.0, "Hỏa", Vector2.ZERO)
	_check(f["stun"] >= 2.9 and f["nga"] > 0.0, "chem luc cham dat thi roi, ho 3 giay")
	f = ready.call("dbang")
	f.merge({"state": "danh", "move": "gio", "t": 2.4, "dir": Vector2.RIGHT, "phase": 2}, true)
	a.hero["pos"] = Vector2(a.vuc_x(1.0) - 60.0, c.y + 40)
	a.move = Vector2.ZERO
	run.call(2.0)
	_check(a.stats.get("vuc", 0) == 1 and a.hero["hp"] < a.hero["max"] and a.hero["pos"].x < a.vuc_x(1.0), "dung im thi bi thoi toi mep vuc")
	f = ready.call("dbang")
	f.merge({"state": "danh", "move": "gio", "t": 2.4, "dir": Vector2.RIGHT, "phase": 2}, true)
	a.hero["pos"] = Vector2(a.vuc_x(1.0) - 60.0, c.y + 40)
	a.move = Vector2.LEFT
	run.call(2.0)
	a.move = Vector2.ZERO
	_check(a.stats.get("vuc", 0) == 1 and a.hero["hp"] == a.hero["max"], "chay nguoc gio thi khong roi")
	for k in ["chan", "dbang"]:
		f = ready.call(k)
		f["hp"] = f["max"] * 0.74
		a._hurt(f, 1.0, "Thổ", Vector2.ZERO)
		var p2: int = f["phase"]
		f["hp"] = f["max"] * 0.44
		a._hurt(f, 1.0, "Thổ", Vector2.ZERO)
		_check(p2 == 2 and f["phase"] == 3, "%s doi hai lan khi yeu mau" % k)
	# goi ban
	for id in ["so", "tam", "sanh", "khoai", "vong", "cuoi"]:
		f = ready.call("gian")
		st["call"] = [id]
		a.cds.clear()
		a.hero["hp"] = 30.0
		var h0 := [a.hero["hp"], f["hp"], f["stun"], a.hero["safe"], a.hero["kiep"]]
		_check(a.call_friend(id) and [a.hero["hp"], f["hp"], f["stun"], a.hero["safe"], a.hero["kiep"]] != h0, "goi %s co tac dung" % id)
		hp = f["hp"]
		f["hp"] = 90.0
		a._friend_move({"id": id, "pos": Vector2(f["pos"]) + Vector2(-20, 0), "the": "", "col": Color.WHITE, "he": "Kim"}, f)
		_check((a.foes.is_empty() or f["hp"] < 90.0) and a.hu.has_method("f_" + id), "  the vo cua " + id)
	f = ready.call("gian")
	a.hero["kiep"] = 5.0
	a.hit_hero(999.0, Vector2.RIGHT)
	_check(a.hero["hp"] > 20.0 and a.hero["kiep"] == 0.0, "Tam: nga thi day mot lan")
	a.hero["safe"] = 0.0
	a.hero["inv"] = 0.0
	a.hit_hero(999.0, Vector2.RIGHT)
	_check(a.hero["hp"] <= 0.0, "  lan hai thi nga that")
	a._end(false)
	lock = Rect2()
	set_process(true)
	# du nguoi, du dat
	st["stage"] = 23
	st["party"] = ["coc", "gau", "sanh"]
	st["call"] = ["ong", "cua", "cop", "giong", "son", "tiem", "vua", "my", "lieu", "chu", "tan", "su", "ly", "so", "tam", "khoai", "vong", "cuoi"]
	for id in st["party"] + st["call"]:
		st["met"].append(arena.FRIENDS[id]["name"])
	enter("xom", Vector2(540, 420))
	busy = false
	_check(left_side().is_empty(), "du 21 ban")
	var names: Array = roster.map(func(r: Dictionary) -> String: return r["nhanvat"])
	for id in ["so", "tam", "sanh", "khoai", "vong", "cuoi"]:
		if not names.has(arena.FRIENDS[id]["name"]):
			_check(false, "khong co trong So Gui: " + arena.FRIENDS[id]["name"])
	_open_team()
	await get_tree().create_timer(0.1).timeout
	_check(overlay.size.y <= 262.0, "bang doi vua man: %d" % int(overlay.size.y))
	await _shot("doi21")
	_close_overlay()
	st["seen"] = maps.keys()
	_open_map()
	await get_tree().create_timer(0.1).timeout
	_check(overlay.size.y <= 270.0, "ban do vua man: %d" % int(overlay.size.y))
	var rs: Array = []
	for b in overlay.find_children("*", "Button", true, false):
		if maps.values().any(func(m: Dictionary) -> bool: return b.text.ends_with(m["name"])):
			rs.append(b.get_global_rect())
	var clash := false
	for i in rs.size():
		for j in i:
			clash = clash or rs[i].intersects(rs[j])
	_check(rs.size() == 37 and not clash, "37 vung tren to ban do, ten khong de nhau")
	await _shot("bando12")
	_close_overlay()

func spot_of(r: String, k: String) -> Vector2:
	return Vector2(maps[r]["spots"][k][0], maps[r]["spots"][k][1])

func _ch3_play() -> void:
	var leg: Array = {
		"ch3a": [16, [], "dong", Vector2(585, 640), [">doi", "so", "vong", ">xom", "tam"]],
		"ch3b": [18, ["so", "tam", "vong"], "xom", Vector2(540, 420), ["khoai", "lythong", ">goc", "sanh", "cuoi", "mieu"]],
		"ch3c": [21, ["so", "tam", "vong", "khoai", "cuoi"], "goc", Vector2(60, 400), [">hang", "sanh", ">goc", ">xom", "lythong"]]}[part]
	st["stage"] = leg[0]
	st["call"] += leg[1]
	enter(leg[2], leg[3])
	bot = true
	busy = false
	var now := func() -> String: return JSON.stringify([st["stage"], st["party"], st["call"], room])
	for id in leg[4]:
		var c0 := clock
		var tries := 0
		var before: String = now.call()
		while tries < 4 and now.call() == before:
			tries += 1
			if not id.begins_with(">"):
				for w in [2.0, 5.0, 9.0, 14.0, 20.0]:
					get_tree().create_timer(w).timeout.connect(func() -> void:
						if arena.fighting:
							_shot("tran_" + id))
			await _go(id)
		_check(now.call() != before, "%s: %d giay, thu %d lan, giai doan %d" % [id, int(clock - c0), tries, st["stage"]])
	if part == "ch3b":
		_check(st["stage"] == 21, "ha Chan Tinh")
	if part == "ch3c":
		_check(st["stage"] == 23 and st["items"].has("nieu4"), "het chuong 3, duoc Nieu Com Thach Sanh")

func _ch4_test() -> void:
	st = _new_state()
	st["stage"] = 23
	st["vo"] = VO.ORDER.duplicate()
	st["mon"] = "hoa"
	st["party"] = ["coc", "gau", "sanh"]
	st["call"] = ["ong", "cua", "cop", "giong", "son", "tiem", "vua", "my", "so", "tam", "lieu", "chu", "tan", "su", "ly", "khoai", "vong", "cuoi"]
	st["items"].merge({"riu4": 1, "to4": 1, "chung2": 1}, true)
	st["wear"].merge({"vu": "riu4", "ao": "to4"}, true)
	if part != "ch4":
		await _ch4_play()
		return
	st["wear"] = DO.DAU.duplicate()
	var a := arena
	st["party"] = []
	busy = true
	enter("songto", spot_of("songto", "giua"))
	var c := spot("giua")
	var full: Rect2 = a.ROOM
	var ready := func(k: String, j := {}) -> void:
		a._end(false)
		lock = Rect2(_cam_at(c), Vector2(480, 270))
		cam = lock.position
		a.ROOM = Rect2(lock.position + Vector2(12, 34), Vector2(456, 218)).intersection(full)
		a.begin([[k]], j)
		a.hero["pos"] = c + Vector2(0, 20)
		for x in ["inv", "safe", "stun"]:
			a.hero[x] = 0.0
	var run := func(s: float) -> void:
		for i in int(s * 60.0):
			a.step(1.0 / 60.0)
	set_process(false)
	# --- coc yem
	ready.call("cocyem", {"pos": c})
	_check(a.foes.size() == 7, "dong du bay coc")
	_check(a.foes.all(func(f: Dictionary) -> bool: return a.ROOM.has_point(f["pos"]) and not blocked(f["pos"]) and a.can_reach(f["pos"])), "  coc nao cung toi duoc")
	var f: Dictionary = a.coc_nay()
	_check(f["stt"] == 1, "  coc thu nhat sang")
	var sai: Dictionary = a.foes.filter(func(x: Dictionary) -> bool: return x["stt"] == 4)[0]
	var hp: float = sai["hp"]
	a.hero["state"] = "chem"
	a._hurt(sai, 50.0, "Mộc", Vector2.ZERO)
	_check(sai["hp"] == hp and a.shots.size() == 7, "chem nham: khong mat mau, bay tia bay ra")
	a.hero["state"] = ""
	a.shots.clear()
	a.job["sai"] = 0.0
	a.in_ally = true
	a._hurt(sai, 50.0, "Mộc", Vector2.ZERO)
	a.in_ally = false
	_check(a.shots.is_empty(), "  ban danh lac thi khong bi phat")
	_check(a._nearest(sai["pos"], 999.0) == f, "  don tu ngam chi nham coc dang sang")
	for i in 6:
		f = a.coc_nay()
		_check(f["stt"] == i + 1, "  nho coc %d" % (i + 1))
		a._hurt(f, 9999.0, "Mộc", Vector2.ZERO)
		if i == 2:
			run.call(1.4)
			_check(a.foes.any(func(x: Dictionary) -> bool: return x["kind"] == "vlac"), "  nho ba coc thi Vong Lac ngoi len")
	a.hero["hp"] = a.hero["max"]
	a.hero["pos"] = c + Vector2(0, 30)
	for i in 480:
		a.hero["pos"] = c + Vector2(150, -50)
		a.hero["hp"] = a.hero["max"]
		a.step(1.0 / 60.0)
	_check(a.stats.get("ngap", 0) > 0 and a.ngap(a.hero["pos"]), "nuoc dang: dung ngoai go thi mat mau")
	f = a.coc_nay()
	_check(not a.ngap(f["pos"]) and not a.ngap(Vector2(f["pos"]) + Vector2(30, 0)), "  quanh coc cuoi van kho")
	a._hurt(f, 9999.0, "Mộc", Vector2.ZERO)
	_check(f.has("quy") and a.hoi, "coc cuoi thi hoi Roi sao nua")
	a.answer(f, false)
	_check(f["hp"] > 50.0 and a.foes.has(f) and not a.hoi, "  tra loi sai thi con mau")
	a.hoi = false
	# --- vong lac niu chan
	ready.call("vlac")
	a.hit_hero(5.0, Vector2.RIGHT, "vlac")
	_check(a.hero["bam"] > 0.0, "Vong Lac niu chan")
	a.want_dodge = 0.1
	run.call(0.1)
	_check(a.hero["bam"] == 0.0, "  lan ne la go")
	# --- trong
	ready.call("loan", {"kind": "giu", "pos": c, "hp": 100.0, "max": 100.0, "trong": 3})
	a.foes[0]["pos"] = c + Vector2(100, 0)
	a.want_tell = 0.2
	run.call(0.05)
	_check(a.job["trong"] == 2 and a.foes[0]["stun"] > 2.5, "go trong: ca dot choang")
	a.hero["pos"] = c + Vector2(90, 40)
	a.want_tell = 0.2
	run.call(0.05)
	_check(a.job["trong"] == 2, "  dung xa trong thi khong go duoc")
	# --- keo go
	st["call"] = ["ong"]
	ready.call("vlac", {"kind": "hotong", "ten": "", "hinh": "gothan", "pos": c, "b": c + Vector2(200, 0), "hp": 99.0, "max": 99.0, "keo": 0.0})
	a.foes.clear()
	a.waves = [["vlac"]]
	run.call(1.0)
	var d1: float = a.job["pos"].x - c.x
	a.cds.clear()
	a.foes.clear()
	_check(a.call_friend("ong"), "goi ban keo go khi khong co quai")
	var x0: float = a.job["pos"].x
	run.call(1.0)
	_check(a.job["pos"].x - x0 > d1 * 2.5, "  co ban keo thi nhanh hon: %.0f so voi %.0f" % [a.job["pos"].x - x0, d1])
	# --- giao nhieu nguoi
	ready.call("bua", {"kind": "ganh", "a": c, "b": c + Vector2(60, 0), "bs": [c + Vector2(60, 0), c + Vector2(-60, 0)], "cau": ["a", "b"], "need": 2, "done": 0})
	a.foes.clear()
	a.carrying = true
	a.hero["pos"] = c + Vector2(60, 0)
	a.step(1.0 / 60.0)
	_check(a.job["done"] == 1 and a.job["b"] == c + Vector2(-60, 0), "tra xong nguoi thu nhat thi sang nguoi thu hai")
	# --- goi ban
	for id in ["hanh", "tolich", "thandc", "phuc", "nuong", "mye"]:
		ready.call("loan")
		f = a.foes[0]
		st["call"] = [id, "ong"]
		a.cds.clear()
		a.cds["ong"] = 12.0
		a.hero["hp"] = 30.0
		a.zones.append({"pos": c, "r": 5.0, "t": 9.0, "max": 9.0, "dmg": 1.0, "col": Color.RED, "after": 1.0})
		var h0 := [a.hero["hp"], f["hp"], f["stun"], a.hero["armor"], a.hero["gan"], a.zones.size(), a.cds["ong"]]
		_check(a.call_friend(id) and [a.hero["hp"], f["hp"], f["stun"], a.hero["armor"], a.hero["gan"], a.zones.size(), a.cds["ong"]] != h0, "goi %s co tac dung" % id)
		f["hp"] = 90.0
		a._friend_move({"id": id, "pos": Vector2(f["pos"]) + Vector2(-20, 0), "the": "", "col": Color.WHITE, "he": "Kim"}, f)
		_check((a.foes.is_empty() or f["hp"] < 90.0) and a.hu.has_method("f_" + id), "  the vo cua " + id)
	ready.call("loan")
	a.hero["gan"] = 5.0
	a.hit_hero(999.0, Vector2.RIGHT)
	_check(a.hero["hp"] > 0.0 and a.hero["dkr"] > 3.0 and a.power(a.foes[0], 10.0) >= 15.0, "Dau Khong Roi: guc roi van danh, don manh hon")
	# --- phi ngua: dam rao va nhay rao
	a._end(false)
	lock = Rect2()
	enter("coso", spot_of("coso", "di"))
	var rao := [{"x": 2800.0, "y": a.giua_duong(2800.0)}, {"x": 2600.0, "y": a.giua_duong(2600.0)}]
	_check(rao.all(func(r: Dictionary) -> bool: return r["y"].y - r["y"].x > 90.0), "duong du rong de cuoi ngua")
	a.begin([["tbinh", "tbinh"]], {"kind": "ngua", "b": Vector2(320, 262), "rao": rao, "da": 0.0, "con": 30.0})
	a.hero["safe"] = 99.0
	a.move = Vector2.LEFT
	run.call(0.7)
	_check(a.stats.get("vuong", 0) == 1 and a.hero["stun"] > 0.0, "khong ne thi vuong rao")
	while a.hero["pos"].x > 2630.0:
		a.step(1.0 / 60.0)
	a.want_dodge = 0.1
	run.call(0.3)
	_check(a.stats.get("nhay", 0) == 1 and a.job["da"] > 0.0, "ne thi nhay qua va nhanh hon")
	_check(not a.ready_sk(0) and not a.call_friend("mye"), "tren ngua khong ra chieu, khong goi ban")
	a.job["con"] = 0.01
	a.step(1.0 / 60.0)
	_check(not a.fighting, "troi toi thi thua")
	a.move = Vector2.ZERO
	set_process(true)
	# --- du nguoi, du dat
	st["stage"] = 42
	st["party"] = ["coc", "gau", "phuc"]
	st["call"] = []
	for id in arena.FRIENDS:
		if not id in st["party"]:
			st["call"].append(id)
		st["met"].append(arena.FRIENDS[id]["name"])
	enter("coso", Vector2(300, 262))
	_check(left_side().is_empty() and arena.FRIENDS.size() == 62, "du %d ban" % arena.FRIENDS.size())
	var names: Array = roster.map(func(r: Dictionary) -> String: return r["nhanvat"])
	for id in ["hanh", "tolich", "thandc", "phuc", "nuong", "mye"]:
		if not names.has(arena.FRIENDS[id]["name"]):
			_check(false, "khong co trong So Gui: " + arena.FRIENDS[id]["name"])
	busy = false
	_open_team()
	await get_tree().create_timer(0.1).timeout
	_check(overlay.size.y <= 262.0, "bang doi vua man: %d" % int(overlay.size.y))
	_close_overlay()
	st["seen"] = maps.keys()
	_open_map()
	await get_tree().create_timer(0.1).timeout
	_check(overlay.size.y <= 270.0, "ban do vua man: %d" % int(overlay.size.y))
	var rs: Array = []
	for b in overlay.find_children("*", "Button", true, false):
		if maps.values().any(func(m: Dictionary) -> bool: return b.text.ends_with(m["name"])):
			rs.append(b.get_global_rect())
	var clash := false
	for i in rs.size():
		for j in i:
			clash = clash or rs[i].intersects(rs[j])
	_check(rs.size() == 37 and not clash, "37 vung tren to ban do, ten khong de nhau")
	await _shot("bando16")
	_close_overlay()

func _ch4_play() -> void:
	var leg: Array = {
		"ch4a": [23, [], "rung", Vector2(560, 60), [">duong", "hanh", ">songto", "tolich"]],
		"ch4b": [25, ["hanh", "tolich"], "duong", Vector2(60, 330), [">dongco", "thandc", ">duong", "phuc"]],
		"ch4c": [27, ["hanh", "tolich", "thandc", "phuc"], "duong", Vector2(900, 330), [">songto", "nuong", "mye"]]}[part]
	st["stage"] = leg[0]
	st["call"] += leg[1]
	enter(leg[2], leg[3])
	bot = true
	busy = false
	var now := func() -> String: return JSON.stringify([st["stage"], st["party"], st["call"], room])
	for id in leg[4]:
		var c0 := clock
		var tries := 0
		var before: String = now.call()
		while tries < 4 and now.call() == before:
			tries += 1
			if not id.begins_with(">"):
				for w in [2.0, 5.0, 9.0, 14.0, 20.0, 28.0]:
					get_tree().create_timer(w).timeout.connect(func() -> void:
						if arena.fighting:
							_shot("tran_" + id))
			await _go(id)
		_check(now.call() != before, "%s: %d giay, thu %d lan, giai doan %d" % [id, int(clock - c0), tries, st["stage"]])
	if part == "ch4b":
		_check(st["stage"] == 27 and room == "coso", "het chuong 4 o Co So, nhay %d vuong %d" % [arena.stats.get("nhay", 0), arena.stats.get("vuong", 0)])
	if part == "ch4c":
		_check(left_side().is_empty(), "du het ban chuong 4")

func _pl_test() -> void:
	st = _new_state()
	st["che"] = "pl"
	st["stage"] = 28
	st["vo"] = VO.ORDER.duplicate()
	st["mon"] = "hoa"
	st["party"] = ["coc", "gau", "phuc"]
	st["seen"] = maps.keys()
	# loi thoai: ten nguoi noi nao cung tim ra cho dung
	for r in maps:
		var p: Vector2 = pl.cho_bimat(r)
		enter(r, p)
		_check(not blocked(p) and _near().get("id", "") in (["bimat"] if st["stage"] >= pl.BIMAT[r][0] else ["", "bimat"]), "bi mat %s o %s dung toi duoc" % [r, p.round()])
	st["stage"] = 53
	for r in pl.BIMAT:
		enter(r, pl.cho_bimat(r))
		await _talk(_near().get("id", ""))
	_check(st["bimat"].size() == 37 and st["items"].keys().filter(func(k: String) -> bool: return DO.all[k]["cap"] == 4).size() >= 5, "nhat du 37 bi mat, duoc 5 mon Than")
	# bong thoai
	st["stage"] = 27
	enter("muong", spot_of("muong", "thuta") + Vector2(20, 10))
	cam = _cam_goal()
	busy = false
	toasts.clear()
	nang.drops.clear()
	await get_tree().create_timer(0.2).timeout
	thoai.dan.clear()
	await noi("ÔNG THU THA", "Dài", "Mo phải nghe tới sáng. Bóng Rừng không ưa lửa: cậu giữ bếp, ta giữ lời.")
	await noi("", "Lửa vơi thì chạy ra đống củi, ôm về.")
	await get_tree().create_timer(0.4).timeout
	var o: Rect2 = thoai.bong(thoai.cho[0])
	var dau: Vector2 = thoai.noi_dung(thoai.cho[0])
	_check(not dlg.visible and o.has_point(Vector2(clampf(dau.x, o.position.x, o.end.x), o.position.y + 5)) and o.end.y <= dau.y - 20.0, "loi hien tren dau nguoi noi")
	await _shot("bong")
	var h0: Vector2 = arena.hero["pos"]
	arena.move = Vector2.RIGHT
	for i in 20:
		arena.step(1.0 / 60.0)
	_check(arena.hero["pos"].x > h0.x + 8.0, "  dang noi van di duoc")
	arena.move = Vector2.ZERO
	await get_tree().create_timer(8.0).timeout
	_check(thoai.cho.is_empty() and thoai.dan.is_empty(), "  noi xong tu tat")
	for k in LOOK:
		if LOOK[k][1] != "" and k in ["thuta", "om", "tho", "dit", "tam", "sanh", "vua"]:
			enter(nang.o_dau(k), Vector2(maps[nang.o_dau(k)]["start"][0], maps[nang.o_dau(k)]["start"][1]))
	# viec san do
	st["san"].clear()
	st["san_xong"] = 0
	st["stage"] = 12
	st["seen"] = ["nui", "rung", "dong", "lang"]
	pl.bu_viec()
	_check(st["san"].size() == 3 and st["san"].all(func(v: Dictionary) -> bool: return v["vung"] != "nui"), "co ba viec san: " + str(st["san"].map(func(v: Dictionary) -> String: return pl.ten_viec(v) + " o " + v["vung"])))
	var v: Dictionary = st["san"][0]
	enter(v["vung"], Vector2(maps[v["vung"]]["start"][0], maps[v["vung"]]["start"][1]))
	nang.bat("san:0")
	_check(nang.duong().size() > 2, "  chi duong toi bai san")
	nang.dan = ""
	var n0: int = st["items"].values().reduce(func(a: int, b: int) -> int: return a + b, 0)
	pl.cong("diet", 8)
	_check(st["san_xong"] == 1 and st["san"].size() == 3 and st["items"].values().reduce(func(a: int, b: int) -> int: return a + b, 0) > n0, "  xong thi co do va co viec moi")
	nang.mo_viec()
	await get_tree().create_timer(0.2).timeout
	await _shot("bang")
	_close_overlay()
	# quai quay lai
	busy = false
	bot = true
	packs = packs.slice(0, 1)
	arena.hero["pos"] = Vector2(packs[0]["pos"][0], packs[0]["pos"][1])
	await _packs()
	_check(cho_ve.size() == 1 or packs.size() == 1, "danh xong bay quai")
	arena.hero["pos"] = Vector2(40, 40)
	for q in cho_ve:
		q[1] = 0.0
	arena.hero["pos"] = Vector2(maps[room]["w"] - 60, maps[room]["h"] - 60)
	_packs()
	_check(cho_ve.is_empty() and packs.size() == 1, "  bay quai quay lai")
	bot = false
	# suc manh tang theo do
	var ds: Array = []
	for b in [["riu1", "ao1", "", "com1"], ["riu2", "ao2", "", "com1"], ["riu3", "ao3", "da3", "dua3"], ["riu4", "to4", "da3", "nieu4"]]:
		for i in 4:
			st["wear"][DO.O[i]] = b[i] if DO.all.has(b[i]) else ""
		_sum()
		ds.append(pl.suc())
	print("suc manh theo cap do: ", ds)
	_check(ds[0] < ds[1] and ds[1] < ds[2] and ds[2] < ds[3], "suc manh tang theo do")
	# che do cot truyen khong doi
	st["che"] = "truyen"
	enter("rung", pl.cho_bimat("rung"))
	_check(not things.any(func(t: Dictionary) -> bool: return t["id"] == "bimat") and not goal.contains("Sức mạnh"), "cot truyen: khong co phan them")

func _ch5_test() -> void:
	st = _new_state()
	st["stage"] = 27
	st["vo"] = VO.ORDER.duplicate()
	st["mon"] = "hoa"
	st["party"] = ["coc", "gau", "phuc"]
	st["call"] = ["ong", "cua", "cop", "giong", "son", "tiem", "vua", "my", "so", "tam", "sanh", "lieu", "chu", "tan", "su", "ly", "khoai", "vong", "cuoi", "hanh", "tolich", "thandc", "nuong", "mye"]
	st["items"].merge({"riu4": 1, "to4": 1, "chung2": 1}, true)
	st["wear"].merge({"vu": "riu4", "ao": "to4"}, true)
	if part != "ch5":
		await _ch5_play()
		return
	st["wear"] = DO.DAU.duplicate()
	st["party"] = []
	var a := arena
	busy = true
	var full: Rect2
	var c := Vector2.ZERO
	var begin := func(at: Vector2, w: Array, j: Dictionary) -> void:
		a._end(false)
		a.ROOM = Rect2(6, 12, maps[room]["w"] - 12, maps[room]["h"] - 20)
		if j.get("kind", "") == "sap":
			lock = Rect2()
		else:
			lock = Rect2(_cam_at(at), Vector2(480, 270))
			cam = lock.position
			a.ROOM = Rect2(lock.position + Vector2(12, 34), Vector2(456, 218)).intersection(a.ROOM)
		a.hero["pos"] = at + Vector2(0, 24)
		a.begin(w, j)
		for x in ["inv", "safe", "stun"]:
			a.hero[x] = 0.0
	var run := func(s: float) -> void:
		for i in int(s * 60.0):
			a.step(1.0 / 60.0)
	set_process(false)
	# --- bep lua
	enter("muong", spot_of("muong", "lua"))
	c = spot("lua")
	var cui := [c + Vector2(-140, -36), c + Vector2(136, -44), c + Vector2(-112, 66), c + Vector2(120, 64)]
	begin.call(c, [["bongr"]], {"kind": "lua", "pos": c, "lua": 100.0, "con": 50.0, "cui": cui})
	_check(cui.all(func(q: Vector2) -> bool: return a.ROOM.has_point(q) and not blocked(q) and a.can_reach(q)), "bon dong cui deu toi duoc")
	var f: Dictionary = a.foes[0]
	f["pos"] = c + Vector2(30, 0)
	f["stun"] = 9.0
	var h0: float = f["hp"]
	a._hurt(f, 10.0, "Thổ", Vector2.ZERO)
	var d1: float = h0 - f["hp"]
	f["pos"] = c + Vector2(200, 0)
	h0 = f["hp"]
	a._hurt(f, 10.0, "Thổ", Vector2.ZERO)
	_check(d1 > (h0 - f["hp"]) * 1.8, "Bong Rung yeu trong vung sang: %.0f so voi %.0f" % [d1, h0 - f["hp"]])
	a.hero["safe"] = 99.0
	a.hero["pos"] = cui[0]
	a.step(1.0 / 60.0)
	_check(not a.carrying, "  lua con day thi khong om cui nham")
	a.job["lua"] = 40.0
	a.step(1.0 / 60.0)
	_check(a.carrying, "  lua voi thi om duoc cui")
	a.hero["pos"] = c + Vector2(0, 18)
	a.step(1.0 / 60.0)
	_check(not a.carrying and a.job["lua"] > 80.0, "  ve bep thi lua bung len")
	a.job["con"] = 0.01
	a.step(1.0 / 60.0)
	_check(not a.fighting, "  het dem thi xong")
	begin.call(c, [["bongr"]], {"kind": "lua", "pos": c, "lua": 0.01, "con": 50.0, "cui": cui})
	a.step(1.0 / 60.0)
	_check(not a.fighting, "  bep tat thi thua")
	# --- cay ruong
	c = Vector2(230, 540)
	var pts := [c + Vector2(-130, -44), c + Vector2(0, -52)]
	begin.call(c, [["bongr"]], {"kind": "long", "ten": "", "pts": pts, "done": 0, "ngam": 0.1, "chan": true})
	a.foes[0]["stun"] = 99.0
	run.call(0.3)
	_check(a.zones.size() >= 2, "da ngam gho len truoc mat")
	a.hero["safe"] = 9.0
	for q in pts:
		a.hero["pos"] = q
		a.step(1.0 / 60.0)
	_check(not a.fighting, "  du vet chan la xong")
	# --- rung sap
	enter("sapden", spot_of("sapden", "damsan"))
	var goc: Array = maps[room]["goc"].map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
	_check(goc.all(func(q: Vector2) -> bool: return not blocked(q)), "re nao cung dung duoc")
	begin.call(goc[2], [["bongr"]], {"kind": "sap", "goc": goc, "b": spot("het"), "ck": 0.0, "mep": 100.0, "ban": goc[2], "moc": [2000.0]})
	a.foes[0]["stun"] = 99.0
	a.hero["safe"] = 0.0
	a.hero["pos"] = goc[2] + Vector2(60, 0)
	a.job["ck"] = 4.5
	h0 = a.hero["hp"]
	run.call(0.4)
	_check(a.hero["hp"] < h0 and a.job["lun"] > 0.0, "nang len dung tren sap thi lun va dau")
	a.hero["pos"] = goc[2] - Vector2(0, 7)
	a.job["ck"] = 4.4
	h0 = a.hero["hp"]
	run.call(0.6)
	_check(a.hero["hp"] == h0, "  dung tren re thi khong sao")
	a.job["mep"] = a.hero["pos"].x + 5.0
	run.call(0.3)
	_check(a.hero["hp"] < h0, "  nang duoi kip thi re cung khong cuu")
	a.hero["pos"] = spot("het") + Vector2(2, 0)
	a.step(1.0 / 60.0)
	_check(not a.fighting, "  ra khoi rung la xong")
	# --- den
	enter("aobaom", spot_of("aobaom", "om"))
	c = spot("ao")
	var dens: Array = maps[room]["den"].map(func(q: Array) -> Dictionary: return {"pos": Vector2(q[0], q[1]), "sang": true, "tat": 0.0})
	begin.call(c, [["phe"]], {"kind": "den", "sao": 0.0, "dens": dens})
	_check(a.job["dens"].all(func(l: Dictionary) -> bool: return a.can_reach(a.chan_den(l)) and a.ROOM.has_point(a.chan_den(l))), "ba goc den deu toi duoc")
	f = a.foes[0]
	f["side"] = 1.0
	a.hero["safe"] = 99.0
	a.hero["pos"] = c + Vector2(60, 100)
	a.job["moi_t"] = 99.0
	run.call(9.0)
	_check(a.job["dens"].any(func(l: Dictionary) -> bool: return not l["sang"]) or a.stats.get("tatden", 0) > 0, "phe dao ao tu toi tat den")
	var s0: float = a.job["sao"]
	a.foes.clear()
	run.call(1.0)
	var cham: float = a.job["sao"] - s0
	var l: Dictionary = a.den_gan(a.hero["pos"], false)
	a.hero["pos"] = a.chan_den(l) + Vector2(0, 12)
	run.call(1.0)
	_check(l["sang"], "  dung canh goc mot nhip thi den sang lai")
	s0 = a.job["sao"]
	run.call(1.0)
	_check(a.job["sao"] - s0 > cham * 1.5, "  ba den cung sang thi nhanh hon")
	a.job["sao"] = 99.99
	run.call(0.1)
	_check(not a.fighting, "  du sang thi xong")
	# --- ca sau
	c = (spot("saua") + spot("saub")) / 2.0
	var sau := [{"pos": c, "le": 0.0}]
	begin.call(c, [["bongr"]], {"kind": "sau", "sau": sau, "bo": Vector2(818, 990), "a": spot("saua"), "b": spot("saub"), "luot": 0})
	a.foes[0]["stun"] = 99.0
	a.hero["pos"] = c + Vector2(0, -5)
	a.clock = 0.0
	h0 = a.hero["hp"]
	run.call(2.0)
	_check(a.hero["hp"] == h0, "dung tren lung ca sau thi kho")
	run.call(2.2)
	_check(a.hero["hp"] < h0, "  no lan thi bi tap")
	for q in ["saub", "saua", "saub"]:
		_check(a.fighting, "  luot %d" % (a.job["luot"] + 1))
		a.hero["pos"] = spot(q)
		a.step(1.0 / 60.0)
	_check(not a.fighting, "  du ba luot thi xong")
	# --- goi ban moi
	enter("muong", spot_of("muong", "lua"))
	c = spot("lua")
	for id in ["thuta", "damsan", "om", "dit", "ailac", "dnoi", "tho"]:
		begin.call(c, [["horung", "horung"]], {})
		f = a.foes[0]
		st["call"] = [id, "ong"]
		a.cds.clear()
		a.scd = {"a": 5.0}
		var x0 := [a.hero["bao"], a.hero["moc"], a.hero["nhanh"], a.scd.size(), a.foes.map(func(x: Dictionary) -> float: return x["hp"])]
		_check(a.call_friend(id) and [a.hero["bao"], a.hero["moc"], a.hero["nhanh"], a.scd.size(), a.foes.map(func(x: Dictionary) -> float: return x["hp"])] != x0, "goi %s co tac dung" % id)
		begin.call(c, [["horung"]], {})
		f = a.foes[0]
		var x1: float = f["hp"]
		a._friend_move({"id": id, "pos": Vector2(f["pos"]) + Vector2(-20, 0), "the": "", "col": Color.WHITE, "he": "Kim"}, f)
		_check((a.foes.is_empty() or f["hp"] < x1) and a.hu.has_method("f_" + id), "  the vo cua " + id)
	begin.call(c, [["horung"]], {})
	a.hero["moc"] = 5.0
	a.hero["hp"] = 10.0
	_check(a.power(a.foes[0], 10.0) > 17.0, "Mo Coi Dung Day: it mau thi don nang")
	# --- chieng
	begin.call(c, [["marung"]], {"kind": "giu", "pos": c, "hp": 100.0, "max": 100.0, "trong": 9, "chieng": 0.0})
	f = a.foes[0]
	f["pos"] = c + Vector2(100, 0)
	a.hero["safe"] = 99.0
	a.want_tell = 0.2
	a._trong()
	_check(f["stun"] <= 0.0, "go chieng luc quy ngam mieng thi vo ich")
	a.job["chieng"] = 0.0
	f["state"] = "bao"
	f["t"] = 0.4
	a._trong()
	_check(f["stun"] > 3.0 and f["nga"] > 3.0, "  luc no ha mieng thi nga")
	# --- cay chu dong
	enter("chudong", spot_of("chudong", "goccay"))
	c = spot("goccay")
	begin.call(c + Vector2(0, -8), [["chudong"]], {"pos": c})
	var cay: Dictionary = a.than_cay()
	var re: Array = a.foes.filter(func(x: Dictionary) -> bool: return x["ai"] == "re")
	_check(re.size() == 5 and re.all(func(x: Dictionary) -> bool: return a.ROOM.has_point(x["pos"]) and not blocked(x["pos"]) and a.can_reach(x["pos"])), "nam re deu toi duoc")
	a._hurt(cay, 500.0, "Kim", Vector2.ZERO)
	_check(cay["hp"] == cay["max"], "chem than thi khong mat mau")
	a._hurt(re[0], 100.0, "Kim", Vector2.ZERO)
	_check(cay["hp"] == cay["max"] and a._nearest(a.hero["pos"], 999.0).is_empty(), "  re con nam duoi dat thi chua chem duoc")
	_check(not a.call_friend("tho"), "  chua co re xanh thi giu lai luot goi ban")
	re[0]["state"] = "do"
	re[0]["t"] = 9.0
	a._hurt(re[0], 100.0, "Kim", Vector2.ZERO)
	var mat: float = cay["max"] - cay["hp"]
	re[0]["state"] = "xanh"
	h0 = cay["hp"]
	a._hurt(re[0], 100.0, "Kim", Vector2.ZERO)
	_check(h0 - cay["hp"] > mat * 3.5, "  re xanh dau hon re do: %.0f so voi %.0f" % [h0 - cay["hp"], mat])
	a.hero["safe"] = 999.0
	run.call(6.0)
	_check(re.any(func(x: Dictionary) -> bool: return x["state"] != "an"), "  re tu troi len")
	cay["hp"] = cay["max"] * 0.69
	re[1]["state"] = "xanh"
	a._hurt(re[1], 5.0, "Kim", Vector2.ZERO)
	_check(cay["phase"] == 2, "  hoi 2: qua dong")
	var qua := 0
	for i in 300:
		a.step(1.0 / 60.0)
		qua = maxi(qua, a.zones.filter(func(z: Dictionary) -> bool: return z.has("qua")).size() + a.shots.size())
	_check(qua >= 4, "  co qua roi hoac manh vang")
	cay["hp"] = cay["max"] * 0.35
	re[1]["state"] = "xanh"
	a._hurt(re[1], 5.0, "Kim", Vector2.ZERO)
	_check(cay["phase"] == 3, "  hoi 3")
	var cung := 0
	for i in 360:
		a.step(1.0 / 60.0)
		cung = maxi(cung, re.filter(func(x: Dictionary) -> bool: return x["state"] == "xanh").size())
	_check(cung == 5 and a.stats.get("giure", 0) > 0, "  nam re cung len, nam dan cung giu")
	re[2]["state"] = "xanh"
	cay["hp"] = 3.0
	a._hurt(re[2], 50.0, "Kim", Vector2.ZERO)
	_check(cay.has("quy") and a.hoi and a.foes.size() == 1, "  het mau thi hoi Roi sao nua")
	a.answer(cay, false)
	_check(a.foes.has(cay) and not a.hoi, "  tra loi sai thi danh tiep")
	a.hoi = false
	run.call(1.0)
	_check(a.foes.filter(func(x: Dictionary) -> bool: return x["ai"] == "re").size() == 5, "  re moc lai de danh tiep")
	a._end(false)
	set_process(true)

func _ch5_play() -> void:
	var leg: Array = {
		"ch5a": [27, [], "coso", Vector2(70, 262), [">muong", "thuta", "ailac", ">sapden", "damsan"]],
		"ch5b": [29, ["thuta", "damsan"], "sapden", Vector2(2440, 400), [">aobaom", "om", "tho"]],
		"ch5c": [30, ["thuta", "damsan", "om"], "aobaom", Vector2(540, 640), [">chudong", "dnoi", "dit", "trai"]],
		"ch5d": [28, ["thuta"], "muong", Vector2(60, 330), [">sapden", "damsan"]],
		"ch5e": [30, ["thuta", "damsan", "om"], "chudong", Vector2(420, 380), ["dit", "trai"]]}[part]
	st["stage"] = leg[0]
	st["call"] += leg[1]
	enter(leg[2], leg[3])
	bot = true
	busy = false
	var now := func() -> String: return JSON.stringify([st["stage"], st["party"], st["call"], room])
	for id in leg[4]:
		var c0 := clock
		var tries := 0
		var before: String = now.call()
		while tries < 4 and now.call() == before:
			tries += 1
			if not id.begins_with(">"):
				for w in [2.0, 5.0, 9.0, 14.0, 20.0, 28.0, 38.0, 50.0]:
					get_tree().create_timer(w).timeout.connect(func() -> void:
						if arena.fighting:
							_shot("tran_" + id))
			await _go(id)
		_check(now.call() != before, "%s: %d giay, thu %d lan, giai doan %d" % [id, int(clock - c0), tries, st["stage"]])
	if part == "ch5c":
		_check(st["stage"] == 32 and room == "chudong", "het chuong 5")
		await _shot("goc_con_lai")

func _troi_test() -> void:
	st = _new_state()
	st["stage"] = 8
	st["vo"] = VO.ORDER.duplicate()
	st["mon"] = "hoa"
	enter("rung", Vector2(500, 330))
	busy = true
	var a := arena
	var h: Dictionary = a.hero
	# moi vung chi gap thoi tiet cua vung do, va gap du
	for r in maps:
		room = r
		var seen := {}
		for i in 120:
			troi.roll()
			seen[st["tiet"]] = true
		_check(seen.size() == troi.VUNG[r].size() and seen.keys().all(func(k: String) -> bool: return troi.VUNG[r].has(k)), "%s: %d kieu troi" % [r, seen.size()])
	st["stage"] = 6
	room = "dong"
	var dry := true
	for i in 60:
		troi.roll()
		dry = dry and st["tiet"] != "mua"
	_check(dry, "chua kien Troi thi Dong Han khong mua")
	st["gio"] = 22.0
	var sun := false
	for r in maps:
		room = r
		for i in 40:
			troi.roll()
			sun = sun or st["tiet"] == "nang"
	_check(not sun, "ban dem khong co nang gat")
	st["gio"] = 10.0
	st["stage"] = 8
	room = "rung"
	var ready := func(k: String) -> Dictionary:
		a._end(false)
		troi.turn(k, 999.0)
		a.begin([["dacon"]])
		h["pos"] = Vector2(500, 330)
		h["hp"] = h["max"]
		h["inv"] = 0.0
		a.foes[0]["stun"] = 99.0
		a.foes[0]["hp"] = 900.0
		a.foes[0]["max"] = 900.0
		a.foes[0]["pos"] = Vector2(560, 330)
		return a.foes[0]
	var run := func(s: float) -> void:
		for i in int(s * 60.0):
			troi.tick(1.0 / 60.0)
			a.step(1.0 / 60.0)
	var f: Dictionary = ready.call("quang")
	run.call(12.0)
	_check(h["db"].is_empty(), "troi quang: khong sao")
	for t in [["mua", "uot"], ["nang", "say"]]:
		f = ready.call(t[0])
		troi.shade = []
		run.call(10.5)
		_check(h["db"].has(t[1]), "%s: phoi 10 giay thi %s" % [t[0], t[1]])
		await _shot("tiet_" + t[0])
		troi.shade = [Vector2(500, 330)]
		run.call(0.1)
		_check(not h["db"].has(t[1]), "%s: vao bong cay thi khoi" % t[0])
	f = ready.call("ret")
	run.call(2.5)
	_check(h["db"].has("cong"), "ret: dung yen thi cong")
	await _shot("tiet_ret")
	f = ready.call("gio")
	run.call(2.0)
	_check(Vector2(h["pos"]).distance_to(Vector2(500, 330)) > 20.0, "gio day nguoi")
	await _shot("tiet_gio")
	f = ready.call("suong")
	await _shot("tiet_suong")
	f = ready.call("dong")
	troi.strikes = [{"pos": h["pos"], "t": 0.5}, {"pos": f["pos"], "t": 0.5}]
	await _shot("tiet_dong")
	run.call(0.6)
	_check(h["hp"] < h["max"] and h["stun"] > 0.0 and f["hp"] < 900.0, "set danh ca nguoi lan quai, nguoi bi te")
	# he duoc troi giup
	f = ready.call("mua")
	var hp0: float = f["hp"]
	for i in 40: a._hurt(f, 10.0, "Hỏa", Vector2.ZERO)
	var fire: float = hp0 - f["hp"]
	troi.turn("nang", 999.0)
	f["hp"] = 900.0
	for i in 40: a._hurt(f, 10.0, "Hỏa", Vector2.ZERO)
	_check(900.0 - f["hp"] > fire * 1.35, "Hoa danh luc nang manh hon luc mua (%d / %d)" % [int(900.0 - f["hp"]), int(fire)])
	# tung trang thai xau
	f = ready.call("quang")
	for b in troi.XAU:
		a.add_db(b, 5.0)
	_check(h["db"].size() == 6, "uot dap tat bong, con lai 6 trang thai")
	await _shot("trang_thai")
	a.khi = 0.0
	a.gain(10.0)
	_check(a.khi < 6.0, "say nang: khi con nua")
	h["hp"] = 50.0
	a._heal(20.0)
	_check(h["hp"] == 60.0, "doc: hoi mau con nua")
	a.eat()
	_check(h["db"].is_empty(), "an com khoi het")
	a.add_db("bong", 5.0)
	h["hp"] = 50.0
	run.call(1.1)
	_check(h["hp"] < 50.0, "bong mat mau dan")
	a.want_dodge = 0.1
	run.call(0.1)
	_check(not h["db"].has("bong"), "lan ne thi tat lua")
	h["hp"] = 2.0
	a.add_db("doc", 5.0)
	run.call(4.0)
	_check(h["hp"] == 1.0 and a.fighting, "trang thai xau khong tu giet Khoi")
	var hit := 0
	for i in 200:
		h["db"].clear()
		h["inv"] = 0.0
		h["hp"] = 100.0
		a.hit_hero(1.0, Vector2.LEFT, "matroi")
		hit += 1 if h["db"].has("via") else 0
	_check(hit > 50 and hit < 110, "ma troi: %d/200 don lam mat via" % hit)
	a._end(false)
	# ngay dem
	st["gio"] = 23.9
	st["ngay"] = 1
	for i in 60 * 5: troi.tick(1.0 / 60.0)
	_check(st["ngay"] == 2 and st["gio"] < 1.0, "qua nua dem sang ngay moi")
	st["gio"] = 0.0
	a.fighting = true
	a._spawn("matroi", Vector2(560, 330))
	st["gio"] = 12.0
	a._spawn("matroi", Vector2(560, 330))
	_check(a.foes[-2]["dmg"] > a.foes[-1]["dmg"], "ma troi ban dem manh hon ban ngay")
	a._end(false)
	busy = false
	await _rest()
	_check(troi.is_night(), "nghi toi toi")
	await _rest()
	_check(not troi.is_night() and st["ngay"] == 3, "nghi toi sang")
	for t in [["lang", 0.0], ["lang", 6.0], ["lang", 12.0], ["lang", 18.0], ["dam", 22.0], ["loa", 22.0]]:
		enter(t[0], Vector2(560, 400) if t[0] != "dam" else Vector2(300, 330))
		st["gio"] = t[1]
		st["tiet"] = "quang" if t[0] == "lang" else ("dong" if t[0] == "dam" else "suong")
		cam = _cam_goal()
		await get_tree().create_timer(1.5).timeout
		await _shot("gio_%s_%d" % [t[0], int(t[1])])
	st["seen"] = maps.keys()
	busy = false
	_open_map()
	await get_tree().create_timer(0.1).timeout
	await _shot("bando_nghi")
	_close_overlay()
	room = "dam"
	st["stage"] = 12
	enter("dam", Vector2(560, 330))
	st["gio"] = 0.0
	st["tiet"] = "mua"
	busy = true
	lock = Rect2(_cam_goal(), Vector2(480, 270))
	a.begin([["matroi", "ambinh", "song"]])
	a.foes[0]["state"] = "bao"
	a.add_db("doc", 5.0)
	a.add_db("lam", 4.0)
	await get_tree().create_timer(1.2).timeout
	await _shot("dem_danh")
	a._end(false)
	lock = Rect2()
	arena.visible = false
	var old := _new_state()
	for k in ["gio", "ngay", "tiet", "tiet_t", "biet"]: old.erase(k)
	var fl := FileAccess.open(save_path, FileAccess.WRITE)
	fl.store_string(JSON.stringify(old))
	fl.close()
	_check(_load() and st["gio"] == 7.0 and st["biet"] == [], "file luu cu van choi duoc")

func _ke_test() -> void:
	st = _new_state()
	st["stage"] = 8
	st["vo"] = VO.ORDER.duplicate()
	st["mon"] = "hoa"
	enter("troi", Vector2(320, 230))
	lock = Rect2(_cam_at(Vector2(320, 230)), Vector2(480, 270))
	busy = false
	var a := arena
	var one := func(kind: String, at := Vector2(30, 0)) -> Dictionary:
		a.fighting = true
		a.hero["pos"] = Vector2(320, 230)
		a.hero["inv"] = 0.0
		a.hero["safe"] = 0.0
		a._spawn(kind, Vector2(320, 230) + at)
		return a.foes[-1]
	var f: Dictionary = one.call("dacon")
	a._spawn("dalan", Vector2(460, 300))         # giu tran chua xong
	a.foes[1]["stun"] = 99.0
	a._hurt(f, 500.0, "Kim", Vector2.ZERO)
	_check(a.foes.has(f) and f["khung"] > 0.0, "don chi mang lam quai khung lai")
	a._hurt(f, 500.0, "Kim", Vector2.ZERO)
	_check(a.foes.has(f), "nhat ke tiep ngay sau do chua tan duoc")
	await get_tree().create_timer(0.5).timeout
	a.in_ally = true
	a._hurt(f, 500.0, "Kim", Vector2.ZERO)
	a.in_ally = false
	_check(a.foes.has(f), "ban dong hanh khong cuop")
	_check(hud.buttons().any(func(b: Dictionary) -> bool: return b["id"] == "kenot"), "hien nut ke not")
	var bs: Array = hud.buttons()
	var clear := true
	for i in bs.size():
		for j in i:
			clear = clear and Vector2(bs[i]["pos"]).distance_to(bs[j]["pos"]) >= bs[i]["r"] + bs[j]["r"] - 1.0
	_check(clear, "nut ke not khong de nut khac")
	a.hero["hp"] = 50.0
	a.khi = 0.0
	_tap(KEY_E)
	await get_tree().create_timer(0.4).timeout
	_check(a.hero["state"] == "noi", "E: dung lai ke")
	await _shot("ke_dang")
	await get_tree().create_timer(0.5).timeout
	_check(not a.foes.has(f) and a.hero["hp"] == 56.0 and a.khi == 20.0 and a.told == 1, "ke xong: tan, +6 mau, +20 khi")
	await _shot("ke_xong")
	f = one.call("dacon")
	a._hurt(f, 500.0, "Kim", Vector2.ZERO)
	a.want_tell = 0.2
	await get_tree().create_timer(0.2).timeout
	a.hit_hero(5.0, Vector2.LEFT)
	_check(a.hero["state"] != "noi" and a.foes.has(f), "trung don thi dut loi")
	await get_tree().create_timer(3.3).timeout
	_check(f["khung"] <= 0.0 and f["hp"] >= f["max"] * 0.15, "bo mac 3 giay thi no guong day")
	a._hurt(f, 500.0, "Kim", Vector2.ZERO)
	_check(not a.foes.has(f), "lan sau danh la tan")
	a._end(false)
	for p in [["Mộc", "Hỏa"], ["Hỏa", "Thổ"], ["Thổ", "Kim"], ["Kim", "Thủy"], ["Thủy", "Mộc"]]:
		f = one.call("dalan")
		var g: Dictionary = one.call("dalan", Vector2(60, 10))
		f["stun"] = 9.0
		g["stun"] = 9.0
		a.hero["hp"] = 50.0
		a.marking = true
		a._hurt(f, 1.0, p[0], Vector2.ZERO)
		await get_tree().create_timer(0.1).timeout
		await _shot("dau_" + p[0])
		a.marking = true
		a._hurt(f, 1.0, p[1], Vector2.ZERO)
		a.marking = false
		var ok: bool = {"Hỏa": f.get("chay", 0.0) > 0.0 and g.get("chay", 0.0) > 0.0, "Thổ": a.hero["tro"] == 20.0, "Kim": f.get("lo", 0.0) > 0.0, "Thủy": f.get("suong", 0.0) > 0.0, "Mộc": a.hero["hp"] == 58.0}[p[1]]
		_check(ok and f["cho"] > 0.0, "%s roi %s: %s" % [p[0], p[1], a.NO[p[1]]])
		if p[1] == "Thổ":
			a.hit_hero(12.0, Vector2.LEFT)
			_check(a.hero["hp"] == 50.0 and a.hero["tro"] > 0.0, "tro do don truoc mau")
		await get_tree().create_timer(0.15).timeout
		await _shot("no_" + p[1])
		a._end(false)
	f = one.call("dalan")
	a._hurt(f, 1.0, "Mộc", Vector2.ZERO)
	_check(f.get("dau_t", 0.0) <= 0.0, "chem thuong khong de dau")
	a.marking = true
	a._hurt(f, 1.0, "Hỏa", Vector2.ZERO)
	a._hurt(f, 1.0, "Mộc", Vector2.ZERO)
	a.marking = false
	_check(f["dau"] == "Mộc" and f["cho"] <= 0.0, "sai thu tu thi khong no")
	f["dau_t"] = 0.0
	a.in_ally = true
	a._hurt(f, 1.0, "Mộc", Vector2.ZERO)
	a._hurt(f, 1.0, "Thổ", Vector2.ZERO)
	a.in_ally = false
	_check(f["dau"] == "Mộc" and f["dau_t"] > 0.0, "ban danh thuong de dau, khong xoa dau cu")
	a._end(false)
	lock = Rect2()
	# boss: tra loi sai hai lan roi dung
	st["wear"]["vu"] = "riu1"
	for kind in HOI:
		enter({"han": "troi", "congcong": "batchu", "loiphong": "tayho", "hoabi": "trangvuong", "laodo": "dinhvo"}.get(kind, "loa"), {"han": Vector2(320, 230), "congcong": Vector2(780, 410), "loiphong": Vector2(940, 440), "hoabi": Vector2(820, 470), "laodo": Vector2(440, 400)}.get(kind, MID))
		var got := []
		busy = true
		auto_picks = [1, 2, 0]
		var go := func() -> void: got.append(await fight([[kind]], {"pos": MID} if kind in ["cocyem", "chudong"] else ({"congcong": CONG, "loiphong": THAP, "hoabi": HOA, "laodo": t9.LAO}.get(kind, {}))))
		go.call()
		if kind == "cocyem":
			for i in 6:
				a._hurt(a.coc_nay(), 99999.0, "Kim", Vector2.ZERO)
		for i in 3:
			await get_tree().create_timer(0.3).timeout
			a.hero["hp"] = a.hero["max"]
			f = a.coc_nay() if kind == "cocyem" else a.foes[0]
			f["phase"] = 3
			if kind == "chudong":            # chi chem re moi rut mau
				var r: Dictionary = a.foes.filter(func(x: Dictionary) -> bool: return x["ai"] == "re")[0]
				r["state"] = "xanh"
				a._hurt(r, 99999.0, "Kim", Vector2.ZERO)
			else:
				a._hurt(f, 99999.0, "Kim", Vector2.ZERO)
			_check(a.hoi and got.is_empty(), "%s het mau thi quy xuong hoi" % kind)
			await get_tree().create_timer(0.55).timeout
			if i == 0:
				await _shot("quy_" + kind)
			while a.hoi:
				await get_tree().process_frame
			if i < 2:
				_check(a.foes.has(f) and absf(f["hp"] - f["max"] * 0.2) < 2.0, "%s: sai lan %d, dung day 20%% mau" % [kind, i + 1])
		await get_tree().create_timer(0.5).timeout
		_check(got == [true], "%s: dung cau ket thi thang" % kind)
		busy = false
	# Cau Ke chi tinh lan dau
	bot = true
	busy = true
	st["cau"] = 0
	enter("troi", Vector2(320, 230))
	await fight([["dacon", "dacon"]])
	var c1: int = st["cau"]
	await fight([["dacon", "dacon"]])
	_check(c1 > 0 and st["cau"] == c1, "Cau Ke chi tinh lan dau moi tran (%d)" % c1)
	bot = false

# ---------- bai thu: kham, che, bac vo, chi duong, ai su tich ----------
func _nut(chu: String) -> Button:
	if overlay == null:
		return null
	for b in overlay.find_children("*", "Button", true, false):
		if not b.is_queued_for_deletion() and b.text.begins_with(chu):
			return b
	return null

# bam chuot that vao giua nut
func _bam(b: Button) -> void:
	if b == null:
		return
	await get_tree().process_frame
	await get_tree().process_frame
	await _cham(b.get_global_rect().get_center())

func _cham(p: Vector2) -> void:
	for d in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = get_viewport().get_screen_transform() * p
		e.global_position = e.position
		e.pressed = d
		Input.parse_input_event(e)
		await get_tree().process_frame
		await get_tree().process_frame

func _moi_test() -> void:
	st = _new_state()
	st["vo"] = VO.ORDER.duplicate()
	st["mon"] = "hoa"
	st["stage"] = 23
	for r in maps:
		st["seen"].append(r)
	enter("nui", Vector2(300, 250))
	busy = false
	if part == "moi":
		await _moi_kho()
	elif part == "moi2":
		await _moi_duong()
	elif part == "moi3":
		await _moi_vo()
	elif part == "moi4":
		await _moi_khac()
	else:
		await _moi_ai()

func _moi_kho() -> void:
	# kham
	st["items"] = {"riu1": 1, "ao1": 1, "com1": 1, "riu4": 1, "ao2": 1, "gay3": 1}
	wear("riu4")
	nang.add("da", "kim1", 7)
	nang.add("da", "hoa2", 1)
	nang.add("da", "moc3", 1)
	nang.add("da", "tho1", 1)
	var c0 := g("cong")
	_check(nang.kham("riu4", "kim1") and g("cong") == c0 + 4.0, "kham da: cong chi so ngay")
	_check(not nang.kham("riu4", "kim1"), "  khong kham hai vien cung mau")
	_check(nang.kham("riu4", "hoa2") and nang.kham("riu4", "moc3") and not nang.kham("riu4", "tho1"), "  do Than ba lo, het lo thi thoi")
	_check(nang.kham("ao2", "tho1") and g("do") == 0.0, "  do khong deo thi khong tinh")
	nang.go("riu4", 0)
	_check(nang.n("da", "kim1") == 7 and g("cong") == c0, "go da ra khong mat")
	_check(nang.ghep("kim1", false, 0.0) == "kim2" and nang.n("da", "kim1") == 4 and nang.n("da", "kim2") == 1, "ghep 3 lay 1 bac tren")
	_check(nang.ghep("moc3") == "" and nang.ghep("hoa1") == "", "  bac cuoi va thieu da thi khong ghep")
	st["items"]["riu2"] = 1
	st["items"]["gay2"] = 8
	st["vl"] = {"dava": 4, "keo": 1}
	merge_up(2)
	_check(not st["kham"].has("ao2") and nang.n("da", "tho1") == 1, "va do: da tren mon mat di tro ve gui")
	st["kham"]["riu4"] = ["kim1", "moc1", "thuy1"]
	st["items"]["ao4"] = 1
	st["kham"]["ao4"] = ["hoa1", "tho1"]
	wear("ao4")
	_check(nang.du_mau() == 5 and g("cong") == 20.0 + 4.0 + 8.0, "du nam mau")
	for i in 3:
		st["kham"][["riu4", "ao4", "com1"][i]] = ["tho3"]
	gear = {}
	_sum()
	_check(g("do") <= 60.0, "giam don khong qua 60%%: %d" % int(g("do")))
	st["kham"] = {}
	# che tao
	st["vl"] = {}
	_check(not nang.che("riu2"), "thieu vat lieu thi khong che duoc")
	st["vl"] = {"dong": 26, "go": 13, "hon": 4}
	var n0 := int(st["items"].get("riu2", 0))
	_check(nang.che("riu2") and int(st["items"]["riu2"]) == n0 + 1 and nang.n("vl", "dong") == 20 and nang.n("vl", "go") == 10, "che do Tot")
	for id in st["items"].keys():        # mon vua ghep ra co the la vu khi Quy khac
		if DO.all[id]["o"] == "vu" and DO.all[id]["cap"] == 3 and id != "gay3":
			st["items"].erase(id)
	wear("gay3")
	_check(not nang.du("gay4"), "phoi dang deo thi khong lay")
	wear("riu4")
	_check(nang.phoi("gay4") != "" and nang.che("gay4") and not st["items"].has("gay3") and nang.n("vl", "hon") == 0, "che do Than: mat phoi Quy va bon Hon Chuyen")
	st["cau"] = 9
	_check(nang.doi_cau() and not nang.doi_cau() and nang.n("vl", "hon") == 1, "doi Cau Ke lay Hon Chuyen")
	# bac vo
	_check(not nang.len_bac("hoa"), "chua du trang thi khong len bac")
	nang.add("trang", "hoa", 8)
	_check(nang.len_bac("hoa") and nang.bac("hoa") == 2 and nang.n("trang", "hoa") == 0, "len Tinh Thong")
	nang.add("trang", "hoa", 24)
	_check(nang.len_bac("hoa") and nang.bac("hoa") == 3 and not nang.len_duoc("hoa"), "len Thong Than, het duong len")
	# roi do
	var dem := {"da": 0, "trang": 0}
	st["trang"] = {}
	st["da"] = {}
	st["vl"] = {}
	for i in 200:
		nang.thu([["nang", "qua"]], "bay")
	for k in dem:
		for x in st[k]:
			dem[k] += int(st[k][x])
	print("  200 bay quai: da %d, trang %d, vat lieu %s" % [dem["da"], dem["trang"], st["vl"]])
	_check(dem["da"] > 38 and dem["da"] < 90 and dem["trang"] > 70 and dem["trang"] < 130 and not st["trang"].has("hoa"), "ti le roi, trang bo qua mon da toi dinh")
	# luu
	st["ai"] = ["da3"]
	st["kham"] = {"riu4": ["kim2"]}
	_save()
	var keep := JSON.stringify([st["kham"], st["bac"], st["ai"]])
	st = _new_state()
	_check(_load() and nang.bac("hoa") == 3 and nang.n("da", "kim1") >= 0 and JSON.stringify([st["kham"], st["ai"]]) == JSON.stringify([JSON.parse_string(keep)[0], JSON.parse_string(keep)[2]]), "luu va doc lai")
	var old := FileAccess.open(save_path, FileAccess.WRITE)
	old.store_string('{"stage": 16, "party": [], "call": [], "met": [], "vo": ["hoa","moc"], "mon": "moc", "room": "doi", "x": 480, "y": 100}')
	old.close()
	_check(_load() and nang.n("trang", "moc") == 16 and nang.len_duoc("moc") and st["ai"].is_empty(), "file luu cu: duoc bu bi kip")
	# giao dien bam that
	st["items"] = {}
	for id in DO.goc:
		st["items"][id] = 1
	st["wear"] = {"vu": "riu4", "ao": "ao4", "bua": "ngoc4", "nhan": "", "nhan2": "", "an": "nieu4"}
	st["da"] = {"kim1": 5, "hoa2": 3, "moc3": 1, "thuy1": 12}
	st["vl"] = {"go": 30, "dong": 60, "da": 9, "nep": 3, "hon": 5}
	st["cau"] = 20
	room = ""
	enter("doi", Vector2(480, 200))
	busy = false
	await _tap(KEY_TAB)
	await _shot("the_do")
	await _bam(_nut("Khảm đá"))
	_check(_nut("Khảm vào") == null and overlay != null, "the kham mo ra")
	nang.bang_kham("riu4", "kim1")
	await _bam(_nut("Khảm vào"))
	_check(st["kham"].get("riu4", []) == ["kim1"], "bam nut Kham vao")
	st["nung"]["kim1"] = 9               # vo nhieu lan roi: lan nay chac duoc
	await _bam(_nut("Ghép liều"))
	_check(nang.n("da", "kim2") == 1, "bam nut Ghep")
	nang.kham("riu4", "hoa2")
	nang.bang_kham("riu4", "hoa2")
	await get_tree().create_timer(0.1).timeout
	await _shot("the_kham")
	var loi := ""
	for id in DO.goc:
		if DO.goc[id]["o"] == "an":
			continue
		for s in ["", "moc3", "hoa2"]:
			nang.bang_kham(id, s)
			await get_tree().process_frame
			await get_tree().process_frame
			loi = tui.loi_bo_cuc() if loi == "" else loi
	_check(loi == "", "bang kham khong tran, khong de chu " + loi)
	await _bam(_nut("Chế tạo"))
	nang.bang_che("gay4")
	await get_tree().create_timer(0.1).timeout
	await _shot("the_che")
	for id in DO.goc:
		if tui._ds_che().has(id):
			nang.bang_che(id)
			await get_tree().process_frame
			await get_tree().process_frame
			loi = tui.loi_bo_cuc() if loi == "" else loi
	_check(loi == "", "bang che tao khong tran, khong de chu " + loi)
	nang.bang_che("dao3")
	var truoc := int(st["items"]["dao3"])
	var nut: Array = overlay.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "Chế tạo" and not b.is_queued_for_deletion())
	await _bam(nut[-1])
	_check(int(st["items"]["dao3"]) == truoc + 1, "bam nut Che tao")
	_close_overlay()
	st["mon"] = "moc"
	await _tap(KEY_V)
	await get_tree().create_timer(0.1).timeout
	await _shot("bang_vo")
	var cao: float = overlay.get_combined_minimum_size().y
	_check(cao + overlay.position.y <= 268.0, "bang vo vua man hinh: %d" % int(cao))
	await _bam(_nut("Nâng lên"))
	_check(nang.bac("moc") == 2 and overlay == null, "bam nut Nang bac")
	await get_tree().create_timer(0.45).timeout
	await _shot("len_bac")

func _moi_duong() -> void:
	# moi giai doan: dich co that, dung nguoi, va di duoc toi
	var hong := 0
	for s in 43:
		st["stage"] = s
		st["party"] = ["coc", "cua"] if s >= 7 else []
		st["call"] = ["ong", "gau", "cop"] if s >= 7 else []
		st["com"] = ["com1"] if s == 9 else []
		var d: Array = nang.dich("chinh")
		if d.is_empty() or not maps[d[0]]["spots"].has(d[1]):
			hong += 1
			print("  hong dich giai doan ", s, " ", d)
			continue
		room = ""
		enter(d[0], Vector2(maps[d[0]]["start"][0], maps[d[0]]["start"][1]))
		if not things.any(func(t: Dictionary) -> bool: return t["id"] == d[1]) or (s < 42 and s != 4 and not _wanted(d[1])):
			hong += 1
			print("  khong thay nguoi can gap, giai doan ", s, " ", d)
		# di tu moi vung sang: vung nao cung ra duong
		for r in maps:
			room = ""
			enter(r, Vector2(maps[r]["start"][0], maps[r]["start"][1]))
			nang.dan = "chinh"
			nang._line_t = -1.0
			var w: PackedVector2Array = nang.duong()
			if w.is_empty() or w[-1].distance_to(nang.dich_day()) > 60.0:
				hong += 1
				print("  khong co duong tu ", r, " giai doan ", s, " con ", w.size())
	_check(hong == 0, "24 giai doan x 12 vung deu chi dung duong")
	# bia ai: dung cho di duoc, khong de len ai
	st["stage"] = 23
	for k in nang.AI:
		room = ""
		enter(nang.AI[k]["room"], Vector2(maps[nang.AI[k]["room"]]["start"][0], maps[nang.AI[k]["room"]]["start"][1]))
		nang.dan = "ai:" + k
		nang._line_t = -1.0
		var w: PackedVector2Array = nang.duong()
		var dm: Array = nang._tran(k)[1].get("pts", [])
		for i in dm.size():
			for j in i:
				if dm[i].distance_to(dm[j]) < 18.0:
					print("  diem trung nhau ", k, " ", i, " ", j, " ", dm[i])
		var gan: Array = things.filter(func(t: Dictionary) -> bool: return t["id"] != "ai_" + k and Vector2(t["pos"]).distance_to(nang.AI[k]["pos"]) < 45.0)
		_check(not w.is_empty() and w[-1].distance_to(nang.AI[k]["pos"]) < 12.0 and gan.is_empty() and not blocked(nang.AI[k]["pos"]), "bia %s dat dung cho" % nang.AI[k]["ten"])
	# bam that: dong muc tieu -> bang nhiem vu -> chi duong
	nang.dan = ""
	st["stage"] = 22
	room = ""
	enter("nui", Vector2(300, 250))
	busy = false
	await get_tree().create_timer(0.2).timeout
	await _shot("hud_truoc")
	await _cham(hud.viec_box().get_center())
	_check(overlay != null and _nut("Chạy tới") != null, "bam dong muc tieu mo bang nhiem vu")
	await _shot("bang_viec")
	_check(overlay.get_combined_minimum_size().y + overlay.position.y <= 268.0, "bang nhiem vu vua man hinh")
	await _bam(_nut("Chạy tới"))
	_check(nang.dan == "chinh" and overlay == null and tu.chay, "bam nut Chi duong")
	await get_tree().create_timer(0.4).timeout
	await _shot("chi_duong")
	await _tap(KEY_M)
	await get_tree().create_timer(0.1).timeout
	await _shot("ban_do")
	_close_overlay()
	# di theo duong that su toi noi: Khoi buoc theo vet
	var t0 := clock
	var tre := 0.0
	while clock - t0 < 100.0 and room != "xom":
		await get_tree().process_frame
		if busy or arena.fighting:
			continue
		packs.clear()
		nang._line_t = -1.0
		var w: PackedVector2Array = nang.duong()
		if w.size() < 1:
			tre += 0.016
			continue
		var to: Vector2 = w[mini(1, w.size() - 1)]
		if w.size() > 2 and to.distance_to(arena.hero["pos"]) < 5.0:
			to = w[2]
		if w.size() <= 2:
			to = nang.dich_day()
		arena.hero["pos"] = arena.slide(arena.hero["pos"], (to - Vector2(arena.hero["pos"])).limit_length(3.0))
	_check(room == "xom" and tre < 1.0, "di theo vet sang tu Dinh Mu toi Xom Bep, dang o %s, %d giay" % [room, int(clock - t0)])
	await get_tree().create_timer(0.5).timeout
	await _shot("toi_noi")
	await _tap(KEY_N)
	await _bam(_nut("Tắt vệt"))
	_check(nang.dan == "", "tat chi duong")

func _moi_vo() -> void:
	enter("troi", Vector2(320, 230))
	busy = false
	lock = Rect2(_cam_at(Vector2(320, 230)), Vector2(480, 270))
	var a := arena
	for m in VO.ORDER:
		st["mon"] = m
		for i in 4:
			var ds: Array = []
			var tx: Array = []
			for b in [1, 2, 3]:
				st["bac"][m] = b
				_dummies()
				a.scd.clear()
				a.fx.clear()
				a.khi = 100.0
				a.hero["hp"] = 40.0
				a.hero["state"] = ""
				var v0: int = a.stats.get("vang", 0)
				await _tap([KEY_U, KEY_I, KEY_L, KEY_R][i], 0.01)
				if a.hero["sk"]["kind"] == "the":
					a.hit_hero(1.0, Vector2.RIGHT)
				await get_tree().create_timer(0.16 if a.hero["sk"]["kind"] != "luot" else 0.22).timeout
				a.pops.clear()
				await _shot("%s%d_%d" % [m, i, b])
				await get_tree().create_timer(1.4).timeout
				var mat := 0.0
				for f in a.foes:
					mat += 5000.0 - f["hp"]
				if a.hero["sk"]["kind"] == "ho":
					mat += (a.hero["hp"] - 40.0)
				ds.append(int(mat))
				tx.append(a.stats.get("vang", 0) - v0)
			_check(ds[0] < ds[1] and ds[1] < ds[2] and tx[0] == 0 and tx[1] == 0 and tx[2] == 1, "%s: %s, du chan %s" % [VO.MON[m]["sk"][i]["ten"], ds, tx])
	st["bac"] = {}
	a._end(false)

func _moi_khac() -> void:
	bot = true
	st["party"] = ["coc", "gau", "cop"]
	st["mon"] = "kim"
	for x in [["dong", "dua3", "han", "troi", Vector2(320, 250)], ["", "rua4", "ke", "loa", MID], ["", "riu4", "chan", "goc", spot_of("goc", "mieu")], ["", "to4", "dbang", "hang", spot_of("hang", "giua")]]:
		st["items"][x[1]] = 1
		var kq: Array = []
		for deo in [false, true]:
			st["wear"] = DO.DAU.duplicate()
			if deo:
				st["wear"][DO.all[x[1]]["o"]] = x[1]
			room = ""
			enter(x[3], x[4] + Vector2(20, 50))
			lock = Rect2(_cam_at(x[4]), Vector2(480, 270))
			arena.ROOM = Rect2(lock.position + Vector2(12, 34), Vector2(456, 218)).intersection(arena.ROOM)
			arena.stats["khac"] = 0
			arena.begin([[x[2]]])
			var t0 := clock
			var hp0: float = arena.foes[0]["hp"]
			var vuc0: int = arena.stats.get("vuc", 0)
			while arena.fighting and not arena.hoi and clock - t0 < 26.0:
				arena.hero["hp"] = maxf(arena.hero["hp"], 60.0)      # chi xem co che, khong can thang thua
				if int(clock / 5.0) != int((clock - 0.0167) / 5.0):
					arena.rice = 2
					arena.hero["hp"] = 60.0
					arena.eat()
				if arena.foes.size() > 0 and arena.foes[0]["hp"] > hp0 * 0.45:
					arena.foes[0]["hp"] = hp0 * 0.45
				await get_tree().process_frame
			kq.append(arena.stats["khac"])
			arena.hoi = false
			arena._end(false)
			lock = Rect2()
		_check(kq[0] == 0 and kq[1] >= 1, "%s khac %s: khong deo %d, deo %d lan" % [DO.all[x[1]]["ten"], arena.FOES[x[2]]["name"], kq[0], kq[1]])
	st["wear"] = DO.DAU.duplicate()
	var p1: float = arena.power({"kind": "bdao", "hp": 9.0, "max": 10.0}, 1000.0)
	st["wear"]["bua"] = "dao3b"
	var p2: float = arena.power({"kind": "bdao", "hp": 9.0, "max": 10.0}, 1000.0)
	var p3: float = arena.power({"kind": "ho", "hp": 9.0, "max": 10.0}, 1000.0)
	_check(p2 >= p1 * 1.49 and p3 < p2, "bua go dao: ma chiu dau hon")

func _moi_ai() -> void:
	bot = true
	st["party"] = ["giong", "sanh", "tam"]
	st["call"] = ["my", "cuoi", "lieu"]
	st["mon"] = "kim"
	st["bac"] = {"kim": 2}
	var ds: Array = nang.AI.keys()
	ds = {"moi5a": ds.slice(0, 2), "moi5b": ds.slice(2, 5), "moi6a": ds.slice(5, 7), "moi6b": ds.slice(7)}.get(part, [])
	_check(not ds.is_empty(), "co phan kiem ten " + part)      # go sai ten thi phai bao hong
	for k in ds:
		room = ""
		st["items"].erase(k)
		st["wear"] = {"vu": "riu1", "ao": "ao1", "bua": "", "nhan": "", "nhan2": "", "an": "com1"}
		var a: Dictionary = nang.AI[k]
		enter(a["room"], a["pos"] + Vector2(0, 16))
		packs.clear()
		auto_picks = []
		await _talk("ai_" + k)
		var chan: bool = not st["ai"].has(k) and not arena.fighting
		st["items"][k] = 1
		st["items"]["to3"] = 1
		if DO.all[k]["o"] != "ao":
			st["wear"]["ao"] = "to3"
		var t0 := clock
		var ph: int = arena.stats.get("phep", 0)
		var lan := 0
		get_tree().create_timer(4.2).timeout.connect(func() -> void: _shot("ai_" + k))
		var xem := func() -> void: print("   40s ", k, " job ", arena.job.get("hp", ""), " khoi ", arena.hero["pos"], " ", arena.foes.map(func(f: Dictionary) -> Array: return [f["kind"], f["pos"], f["hp"], f["state"], f["t"], f["stun"], f["stuck"]]))
		get_tree().create_timer(40.0).timeout.connect(xem)
		while not st["ai"].has(k) and lan < 4:
			lan += 1
			enter(a["room"], a["pos"] + Vector2(0, 16))
			busy = true
			await _talk("ai_" + k)
			busy = false
		_check(chan and st["ai"].has(k) and arena.stats.get("phep", 0) > ph and st["wear"][DO.all[k]["o"]] == k, "ai %s: %d lan, %d giay" % [a["ten"], lan, int(clock - t0)])
	print("  dau tich ", st["ai"].size(), " cong ", g("cong"), " mau ", g("mau"))

func _autotest() -> void:
	seed(7)
	save_path = "user://test_%s.json" % part
	if part.begins_with("pb"):        # pho ban choi mot minh
		await load("res://thu_pb.gd").new().chay(self, part)
		_finish()
		return
	if part.begins_with("phu"):       # thuoc, nuoi thu, hoi hom nay, dua thu
		await load("res://thu_phu.gd").new().chay(self, part)
		_finish()
		return
	if part.begins_with("mang"):      # choi online: can may chu dang mo, xem cong_cu/kiem_mang.sh
		var tm = load("res://thu_mang.gd").new()
		tm.g = self
		await tm.chay()
		mang.on = false
		save_path = "user://test_%s.json" % part      # _finish xoa file nay; ban luu online de lai cho bai sau
		_finish()
		return
	if part == "xem":        # chi chup hinh: man dau va tung ban do
		st = _new_state()
		st["stage"] = 8
		st["party"] = ["coc", "cua", "cop"]
		st["call"] = ["ong", "gau"]
		for k in [["lang", Vector2(530, 340)], ["lang", Vector2(700, 540)], ["troi", Vector2(320, 200)], ["dong", Vector2(600, 330)]]:
			enter(k[0], k[1])
			cam = _cam_goal()
			await get_tree().create_timer(0.3).timeout
			await _shot("xem_" + k[0] + str(shot_n))
		busy = false
		_open_book()
		(overlay.find_children("*", "ItemList", true, false)[0] as ItemList).item_selected.emit(23)
		_check(roster[23]["thevo"] == "Rìu Chém Chằn Tinh", "so gui co the vo")
		await get_tree().create_timer(0.2).timeout
		await _shot("so")
		_close_overlay()
		busy = true
		hud.visible = false
		auto = false
		_title()
		await get_tree().create_timer(0.3).timeout
		await _shot("xem_dau")
		_check(room == "", "man dau")
		_finish()
		return
	if part in ["hu", "hu2"]:
		await _hu_test()
		_finish()
		return
	if part == "do":
		await _do_test()
		_finish()
		return
	if part == "xem2":       # anh canh cua cac ban do chuong 2
		st["stage"] = 15
		st["party"] = ["coc", "giong", "gau"]
		st["call"] = ["son", "lieu", "vua", "ong", "cua", "cop"]
		for k in [["dam", Vector2(420, 400)], ["dam", Vector2(780, 440)], ["dam", Vector2(250, 190)], ["dao", Vector2(350, 280)], ["loa", Vector2(500, 360)], ["loa", Vector2(690, 660)]]:
			enter(k[0], k[1])
			cam = _cam_goal()
			await get_tree().create_timer(0.3).timeout
			await _shot("xem_" + k[0] + str(shot_n))
		st["stage"] = 9
		enter("lang", Vector2(380, 270))
		cam = _cam_goal()
		await get_tree().create_timer(0.3).timeout
		await _shot("xem_lang")
		_finish()
		return
	if part == "xem3":       # dung tung khoanh khac cua hai boss chuong 3
		st["stage"] = 21
		st["mon"] = "hoa"
		st["party"] = ["sanh", "tam", "so"]
		for k in [["goc", "mieu", "chan", "quat", "bao", 0.3], ["goc", "mieu", "chan", "an", "duoi", 2.0], ["goc", "mieu", "chan", "cuon", "siet", 3.0], ["hang", "giua", "dbang", "sa", "bong", 0.6], ["hang", "giua", "dbang", "sa", "dap", 0.5], ["hang", "giua", "dbang", "gio", "danh", 1.8]]:
			arena._end(false)
			enter(k[0], spot_of(k[0], k[1]) + Vector2(20, 40))
			busy = true
			var c := spot(k[1])
			lock = Rect2(_cam_at(c), Vector2(480, 270))
			arena.ROOM = Rect2(lock.position + Vector2(12, 34), Vector2(456, 218))
			cam = lock.position
			arena.begin([[k[2]]])
			arena.pops.clear()
			var f: Dictionary = arena.foes[0]
			f["pos"] = c + Vector2(-30, -10)
			f.merge({"move": k[3], "state": k[4], "t": k[5], "dir": Vector2.RIGHT, "phase": 3, "an": k[3] == "an", "vut": k[4] == "bong", "siet": 5.0, "lan": 0}, true)
			await get_tree().create_timer(0.5 if k[3] == "an" else 0.12).timeout
			await _shot("%s_%s" % [k[2], k[4]])
		arena._end(false)
		lock = Rect2()
		_finish()
		return
	if part == "du" or part == "duanh" or part.begins_with("dudo"):
		await load("res://thu_du.gd").new().chay(self, part)
		_finish()
		return
	if part.begins_with("kt"):
		await load("res://thu_kt.gd").new().chay(self, part)
		_finish()
		return
	if part.begins_with("cr"):
		await load("res://thu_cr.gd").new().chay(self, part)
		_finish()
		return
	if part == "luu":
		await load("res://thu_luu.gd").new().chay(self, part)
		_finish()
		return
	if part.begins_with("cap") or part.begins_with("bando"):
		await load("res://thu_cap.gd").new().chay(self, part)
		_finish()
		return
	if part.begins_with("gon"):
		await load("res://thu_gon.gd").new().chay(self, part)
		_finish()
		return
	if part.begins_with("gd"):
		await load("res://thu_gd.gd").new().chay(self, part)
		_finish()
		return
	if part.begins_with("nv"):
		await load("res://thu_nv.gd").new().chay(self, part)
		return
	if part.begins_with("cb"):
		await load("res://thu_cb.gd").new().chay(self, part)
		_finish()
		return
	if part.begins_with("pha"):
		await load("res://thu_pha.gd").new().chay(self, part)
		_finish()
		return
	if part.begins_with("bht") and part != "bhtc":
		await load("res://thu_bht.gd").new().chay(self, part)
		_finish()
		return
	if part.begins_with("giaitri"):
		await load("res://thu_giaitri.gd").new().chay(self, part)
		_finish()
		return
	if part.begins_with("rot") or part.begins_with("tui"):
		await load("res://thu_rot.gd").new().chay(self, part)
		_finish()
		return
	if part in ["kho", "kho2", "kho3", "kho4"]:
		var t = load("res://thu_kho.gd").new()
		t.g = self
		await t.chay(part)
		_finish()
		return
	if part.begins_with("tu"):
		await preload("res://thu_tu.gd").new().chay(self, part)
		_finish()
		return
	if part.begins_with("choi"):
		await load("res://thu_choi.gd").new().chay(self, part)
		_finish()
		return
	if part.begins_with("aib"):
		await load("res://thu_aib.gd").new().chay(self, part)
		_finish()
		return
	if part.begins_with("moi"):
		await _moi_test()
		_finish()
		return
	if part == "troi":
		await _troi_test()
		_finish()
		return
	if part == "ke":
		await _ke_test()
		_finish()
		return
	if part.begins_with("pl"):
		await _pl_test()
		_finish()
		return
	if part in ["thoat", "lop"]:
		await load("res://thu8.gd").new().chay(self, part)
		return
	if part.begins_with("ch9"):
		await load("res://thu_ch9.gd").new().chay(self, part)
		_finish()
		return
	if part.begins_with("ch8"):
		await load("res://thu_ch8.gd").new().chay(self, part)
		_finish()
		return
	if part.begins_with("ch7"):
		await load("res://thu7.gd").new().chay(self, part)
		_finish()
		return
	if part.begins_with("ch6"):
		await load("res://thu6.gd").new().chay(self, part)
		_finish()
		return
	if part.begins_with("ch5"):
		await _ch5_test()
		_finish()
		return
	if part.begins_with("ch4"):
		await _ch4_test()
		_finish()
		return
	if part.begins_with("ch3"):
		await _ch3_test()
		_finish()
		return
	if part.begins_with("ch2"):
		await _ch2_test()
		_finish()
		return
	if part == "vo":
		await _vo_test()
		_finish()
		return
	if part.begins_with("tap"):
		bot = true
		var wins := 0
		var ms: Array = ["hoa", "moc", "thuy"] if part == "tap" else ["tho", "kim"]
		for i in ms.size():
			var c0 := clock
			seed(i + 1)
			var w := await _training(ms[i], 4 if i == 0 else 0)
			wins += int(w)
			print("  phong tap ", ms[i], ": ", "thang" if w else "thua", " ", int(clock - c0), " giay")
		_check(wins == ms.size() and arena.stats["calls"] > 0, "phong tap thang duoc, co goi ban")   # ne dep: da thu chac chan o phan "do"
		_finish()
		return
	st = _new_state()
	enter("nui", Vector2(300, 250))
	busy = false
	await get_tree().create_timer(0.2).timeout
	var x0: float = arena.hero["pos"].x
	await _tap(KEY_D, 0.4)
	_check(arena.hero["pos"].x > x0 + 25, "D: chay")
	await _tap(KEY_J, 0.03)
	_check(arena.hero["state"] == "chem", "J: chem")
	await get_tree().create_timer(0.6).timeout
	await _tap(KEY_K, 0.03)
	_check(arena.hero["state"] == "ne", "K: ne")
	await get_tree().create_timer(0.4).timeout
	await _tap(KEY_G)
	_check(arena.mode == 1, "G: doi lenh")
	arena.mode = 0
	await _tap(KEY_T)
	_check(overlay != null, "T: mo doi")
	await _tap(KEY_ESCAPE)
	_check(overlay == null, "Esc: dong")
	await _touch_test()
	if part == "phim":
		var old := FileAccess.open(save_path, FileAccess.WRITE)
		old.store_string('{"stage": 1, "party": [], "call": [], "met": [], "room": "nui", "x": 206, "y": 180}')
		old.close()
		_check(_load() and st["x"] == 300 and st["seen"].is_empty(), "file luu cu khong ket trong nha")
		enter("nui", Vector2(st["x"], st["y"]))
		var lost := await fight([["dalan", "dacon", "dacon"]])
		_check(not lost and arena.foes.is_empty() and arena.hero["hp"] == arena.hero["max"], "dung yen -> thua, hoi lai")
		_finish()
		return
	arena.hero["pos"] = Vector2(300, 250)
	bot = true
	for id in ["ba", "suoi", "manh", "ba", ">rung", "gia", ">dong", "chai", "coc", "cua", "ong", "gau", "cop", ">troi"]:
		if id in ["manh", "cua", "ong", "cop"]:
			get_tree().create_timer(2.0).timeout.connect(func() -> void: _shot(id))
		var c0 := clock
		var tries := 0
		var before := JSON.stringify(st)
		while tries < 4 and (JSON.stringify(st) == before):
			tries += 1
			await _go(id)
		print("  sau ", id, " ", int(clock - c0), "s: giai doan ", st["stage"], " | lan thu ", tries, " | theo ", st["party"], " | goi ", st["call"])
	_check(st["party"].size() == 3 and st["call"].size() == 2, "toi da 3 ban theo, con lai trong danh sach")
	_swap("cop", "call", "party")
	_check(st["party"].size() == 3, "khong them duoc nguoi thu 4")
	_open_team()
	await get_tree().create_timer(0.1).timeout
	await _shot("doi")
	_swap("cua", "party", "call")
	_swap("cop", "call", "party")
	_check(st["party"].has("cop") and st["call"] == ["gau", "cua"], "doi nguoi")
	_close_overlay()
	var keep := JSON.stringify([st["party"], st["call"], st["stage"]])
	st = _new_state()
	_check(_load() and JSON.stringify([st["party"], st["call"], st["stage"]]) == keep, "luu va choi tiep")
	enter(st["room"], Vector2(st["x"], st["y"]))
	get_tree().create_timer(4.0).timeout.connect(func() -> void: _shot("boss"))
	get_tree().create_timer(9.0).timeout.connect(func() -> void: _shot("boss2"))
	var t0 := clock
	var n := 0
	while st["stage"] < 8 and n < 5:
		n += 1
		await _go("troi")
	print("  Han Than: ", n, " lan, tong ", int(clock - t0), " giay")
	await _go(">dong")
	await _go(">lang")
	await _go("ren")
	_check(st["vo"].size() == 5, "hoc du nam mon vo")
	print("  do nhat duoc: ", st["items"])
	_check(st["items"].has("riu4") and st["items"].size() >= 8, "danh va boss deu ra do")
	_check(room == "lang", "sang duoc Lang Giong")
	_check(st["stage"] == 8 and roster.size() == 119, "het cot truyen")
	_open_book()
	await get_tree().create_timer(0.1).timeout
	_check(overlay != null, "mo so gui")
	_close_overlay()
	_finish()
