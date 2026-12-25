extends RefCounted
# Bang ve cua phan online: cua vao (tai khoan), tro chuyen, ban be, the nguoi choi. Chu do nguoi khac go luon dat thang vao .text
# hoac add_text (khong qua BBCode, khong qua _label) de khong ai chen duoc hinh, link, mau vao man hinh nguoi khac.

signal xong(kq: String)

const VANG := Color("#ffd86a")
const NHAT := Color("#c8bca4")
const DO := Color("#ff9a7a")
var game
var m                              # mang.gd
var kenh := "tg"                   # kenh dang xem; "ban" la muc ban be, "to" la to doi
var _hop: Control                  # bang tro chuyen dang mo
var _chu: RichTextLabel
var _o: LineEdit
var _bao: Label
var _ds: VBoxContainer
var _nhap := {}                    # kenh -> cau dang go do
var _cau_cua := []                 # dong chu -> cau, de bam vao ten

func mo() -> bool:
	return _hop != null and is_instance_valid(_hop) and game.overlay == _hop

func _o_chu(goi_y: String, chu := "", kin := false, dai := 40) -> LineEdit:
	var o := LineEdit.new()
	o.placeholder_text = goi_y
	o.text = chu
	o.secret = kin
	o.max_length = dai
	o.keep_editing_on_text_submit = true      # gui xong go tiep duoc ngay
	o.add_theme_font_size_override("font_size", 10)
	o.add_theme_stylebox_override("normal", game._style(Color("#1c1420")))
	o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	o.custom_minimum_size.y = 24
	if kin:
		o.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_PASSWORD
	return o

func _tho(s: String, co: int, col: Color) -> Label:      # nhan chu do nguoi choi dat
	var l: Label = game._label("", co, col)
	l.text = s
	return l

func _moi(ten: String) -> VBoxContainer:                  # bang moi, thay bang dang mo
	if game.overlay != null:
		game._close_overlay()
	game.hud.release_all()
	var v: VBoxContainer = game._window()
	v.add_theme_constant_override("separation", 5)
	game.gdn.dau(v, ten, "")
	return v

func bao_loi(s: String) -> void:
	if mo() and is_instance_valid(_bao):
		_bao.text = s
	else:
		game.tu.bao(s, 4.0)

func bao_to(s: String, ten := "Chơi online") -> void:                          # mot loi can doc, bam moi di tiep
	var v := _moi(ten)
	var l: Label = game._label(s, 11)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(440, 60)
	v.add_child(l)
	var b: Button = game._button("Đã hiểu", func() -> void: game._close_overlay())
	v.add_child(b)
	game._sang_nut.call_deferred(b)
	await game.closed

# ---------- cua vao: tra ve "" (thoi), "cu" (da co nhan vat), "moi" (chua co) ----------
var chao := ""
func vao_cua() -> String:
	if m._lai != "" and m.toi.get("ten", "") != "":
		_cua_quen()
	else:
		_cua_la(false)
	var dong := func() -> void: xong.emit("")
	game.closed.connect(dong, CONNECT_ONE_SHOT)
	var kq: String = await xong
	if game.closed.is_connected(dong):
		game.closed.disconnect(dong)
	if game.overlay != null:
		game._close_overlay()
	return kq

func _sach(ten: String) -> VBoxContainer:                 # doi noi dung bang, khong dong bang (dong la coi nhu thoi)
	var v: VBoxContainer
	if game.overlay == null:
		return _moi(ten)
	v = game.overlay.get_child(0)
	for c in v.get_children():
		v.remove_child(c)
		c.queue_free()
	game.gdn.dau(v, ten, "")
	return v

func _loi_dong(v: VBoxContainer) -> Label:
	var l: Label = game._label("", 9, DO)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(440, 24)
	v.add_child(l)
	return l

func _cua_quen() -> void:
	var v := _sach("Chơi online")
	v.add_child(_tho("Nhân vật: %s" % m.toi["ten"], 12, VANG))
	v.add_child(_tho("Máy chủ: %s" % m.may, 9, NHAT))
	var l := _loi_dong(v)
	var ds: Array = []
	var khoa := func(b: bool) -> void:
		for x in ds:
			if is_instance_valid(x):
				x.disabled = b
	var vao: Button = game._button("Vào chơi", func() -> void:
		khoa.call(true)
		l.text = "Đang vào..."
		await _lay(l)
		khoa.call(false))
	var khac: Button = game._button("Tài khoản khác", func() -> void:
		khoa.call(true)
		await m.quen()
		if game.overlay != null:
			_cua_la(false))
	var tk: Button = game._button("Đổi mật khẩu, xóa tài khoản", _cua_tk)
	ds = [vao, khac, tk]
	v.add_child(vao)
	v.add_child(khac)
	v.add_child(tk)
	game._sang_nut.call_deferred(vao)

func _cua_tk() -> void:                # nguoi choi tu doi mat khau hay xoa tai khoan, khong phai nho ai
	var v := _sach("Tài khoản")
	v.add_child(_tho("Nhân vật: %s" % m.toi["ten"], 12, VANG))
	var cu := _o_chu("mật khẩu đang dùng", "", true, 64)
	var moi := _o_chu("mật khẩu mới, ít nhất 8 ký tự", "", true, 64)
	v.add_child(cu)
	v.add_child(moi)
	var l := _loi_dong(v)
	var nut: Array = []
	var chac := [false]
	var chay := func(viec: Callable, xong_: Callable) -> void:
		for b in nut:
			b.disabled = true
		l.text = "Đang làm..."
		var loi: String = await viec.call()
		if not is_instance_valid(l) or game.overlay == null:
			return
		if loi == "":
			xong_.call()
			return
		l.text = loi
		for b in nut:
			b.disabled = false
	nut.append(game._button("Đổi mật khẩu", func() -> void:
		if moi.text.length() < 8:
			l.text = "Mật khẩu mới ít nhất 8 ký tự."
			return
		chay.call(func() -> String: return await m.doi_mk(cu.text, moi.text), func() -> void:
			_cua_quen()
			game.notice = ["Đã đổi mật khẩu. Máy khác phải đăng nhập lại.", 4.0])))
	nut.append(game._button("Xóa tài khoản", func() -> void:
		if not chac[0]:                    # bam hai lan moi xoa
			chac[0] = true
			nut[1].text = "Xóa thật, mất hết"
			l.text = "Mất nhân vật online, đồ và bạn bè, không lấy lại được. Ván chơi một mình vẫn còn. Gõ mật khẩu đang dùng rồi bấm lần nữa."
			return
		chay.call(func() -> String: return await m.xoa_tk(cu.text), func() -> void: _cua_la(false))))
	nut.append(game._button("Quay lại", _cua_quen))
	for b in nut:
		v.add_child(b)

func _cua_la(tao: bool) -> void:
	var v := _sach("Tạo tài khoản" if tao else "Đăng nhập")
	var hang := func(ten: String, o: Control) -> void:
		var h := HBoxContainer.new()
		var l: Label = game._label(ten, 10)
		l.custom_minimum_size.x = 104
		h.add_child(l)
		h.add_child(o)
		v.add_child(h)
	var o_dn := _o_chu("chữ thường không dấu, ví dụ: bom_quat", m.dn, false, 20)
	var o_mk := _o_chu("ít nhất 8 ký tự", "", true, 64)
	var o_ten := _o_chu("mọi người sẽ thấy tên này", "", false, 14)
	var o_may := _o_chu("địa chỉ máy chủ", m.may, false, 80)
	hang.call("Tên đăng nhập", o_dn)
	hang.call("Mật khẩu", o_mk)
	if tao:
		hang.call("Tên nhân vật", o_ten)
	hang.call("Máy chủ", o_may)
	var l := _loi_dong(v)
	l.text = "Nhớ kỹ mật khẩu: hiện chưa có cách tự lấy lại." if tao else ""
	var h2 := HBoxContainer.new()
	v.add_child(h2)
	var nut: Array = []
	var lam := func() -> void:
		if nut[0].disabled:
			return
		m.may = o_may.text.strip_edges() if o_may.text.strip_edges() != "" else m.MAY_CHU
		if not m.kin():
			l.text = "Máy chủ ngoài mạng nhà phải bắt đầu bằng https:// để không lộ mật khẩu."
			return
		if tao and o_ten.text.strip_edges() == "":
			l.text = "Đặt tên cho nhân vật đã."
			return
		nut[0].disabled = true
		nut[1].disabled = true
		l.text = "Đang vào..."
		var loi: String = await m.dang_nhap(o_dn.text, o_mk.text, o_ten.text if tao else "")
		if not is_instance_valid(l):
			return
		if loi == "":
			await _lay(l)
		else:
			l.text = loi
		if is_instance_valid(nut[0]):
			nut[0].disabled = false
			nut[1].disabled = false
	nut.append(game._button("Tạo và vào chơi" if tao else "Vào chơi", lam))
	nut.append(game._button("Đã có tài khoản" if tao else "Tạo tài khoản", func() -> void: _cua_la(not tao)))
	for b in nut:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h2.add_child(b)
	for o in [o_dn, o_mk, o_ten, o_may]:
		o.text_submitted.connect(func(_t: String) -> void: lam.call())
	if not game.touch_only:
		(o_dn if m.dn == "" else o_mk).edit.call_deferred()

func _lay(l: Label) -> void:
	var r: Dictionary = await m.lay_nhan_vat()
	if not is_instance_valid(l) or game.overlay == null:
		return
	if r.has("loi"):
		l.text = r["loi"]
		if m._lai == "":
			_cua_la(false)
		return
	chao = r["chao"]
	if r["khac"]:
		m.loi_cho = "Máy khác đã chơi tiếp nhân vật này, nên máy này theo bản trên máy chủ. Phần chưa kịp gửi được cất riêng trong máy."
	xong.emit("cu" if r["co"] else "moi")

# ---------- tro chuyen ----------
func mo_chat(k := "") -> void:
	if not m.on or game.room == "" or game.dlg.visible or game.arena.fighting or (game.busy and game.overlay == null):
		return
	if k != "":
		kenh = k
	var v := _moi("Trò chuyện")
	_hop = game.overlay
	var tab := HBoxContainer.new()
	tab.name = "Tab"
	v.add_child(tab)
	var than := VBoxContainer.new()
	than.name = "Than"
	than.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(than)
	if not m.doi_chat.is_connected(_co_cau):
		m.doi_chat.connect(_co_cau)
		m.doi_ban.connect(_co_ban)
	_ve_chat()

func _co_cau(k: String) -> void:
	if not mo():
		return
	if k == kenh:
		_do_cau()
	else:
		_ve_tab()

func _co_ban() -> void:
	if mo():
		_ve_tab()
		if kenh in ["ban", "to"] and is_instance_valid(_ds):
			_do_ban()

func _doi_kenh(k: String) -> void:
	if kenh != "to" and is_instance_valid(_o):
		_nhap[kenh] = _o.text
	kenh = k
	_ve_chat()

func _ve_tab() -> void:
	var tab: HBoxContainer = _hop.get_child(0).get_node("Tab")
	for c in tab.get_children():
		tab.remove_child(c)
		c.queue_free()
	var ds := [["tg", "Thế giới"], ["khu", "Phố chợ"], ["ban", "Bạn bè"], ["to", "Tổ đội"]]
	var rieng: Array = m.chat.keys().filter(func(k: String) -> bool: return not k in ["tg", "khu"] and (k == kenh or int(m.chua_doc.get(k, 0)) > 0 or not m.chat[k].is_empty()))
	rieng.sort_custom(func(a: String, b: String) -> bool: return int(a == kenh) * 100 + int(m.chua_doc.get(a, 0)) > int(b == kenh) * 100 + int(m.chua_doc.get(b, 0)))
	for k in rieng.slice(0, 2):
		ds.append([k, m.ten_kenh.get(k, m.ten_ban(k))])
	for d in ds:
		var n: int = (m.to.to["ds"].size() if m.to.to != null else 0) if d[0] == "to" else int(m.chua_doc.get(d[0], 0)) if d[0] != "ban" else m.ban_be.filter(func(b: Dictionary) -> bool: return b["tt"] == 2).size()
		var b: Button = game._button("", _doi_kenh.bind(d[0]))
		b.text = String(d[1]).left(12) + (" (%d)" % n if n > 0 else "")
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(66, 22)
		if d[0] == kenh:
			game.gdn.nut(b, "go" if game.art.spr.has("gd_nut_go") else "xanh")
			b.add_theme_color_override("font_color", VANG)
		tab.add_child(b)

func _ve_chat() -> void:
	m.chua_doc.erase(kenh)
	_ve_tab()
	var than: VBoxContainer = _hop.get_child(0).get_node("Than")
	for c in than.get_children():
		than.remove_child(c)
		c.queue_free()
	# o go nam tren cung: ban phim dien thoai che nua duoi man hinh
	if kenh == "to":
		_bao = _tho("" if m.song else "Đang mất mạng, tự nối lại...", 8, DO)
		than.add_child(_bao)
		_cuon_ds(than, 166)
		_do_ban()
		m.tai_ban()
		m.to.tai()
		return
	var h := HBoxContainer.new()
	than.add_child(h)
	_o = _o_chu("Tên người muốn kết bạn" if kenh == "ban" else "Nói gì đó... (mọi người trong game đều thấy)" if kenh == "tg" else "Nói với người trong phố..." if kenh == "khu" else "Nhắn riêng...", _nhap.get(kenh, ""), false, 20 if kenh == "ban" else 120)
	h.add_child(_o)
	var gui: Button = game._button("Mời" if kenh == "ban" else "Gửi", _gui)
	gui.custom_minimum_size = Vector2(56, 24)
	gui.focus_mode = Control.FOCUS_NONE
	h.add_child(gui)
	_o.text_submitted.connect(func(_t: String) -> void: _gui())
	if not game.touch_only:
		_o.edit.call_deferred()
	_bao = _tho("" if m.song else "Đang mất mạng, tự nối lại...", 8, DO)
	than.add_child(_bao)
	if kenh == "ban":
		_cuon_ds(than, 138)
		_do_ban()
		m.tai_ban()
		return
	_chu = RichTextLabel.new()
	_chu.bbcode_enabled = false
	_chu.scroll_following = true
	_chu.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_chu.custom_minimum_size = Vector2(440, 138)
	_chu.add_theme_font_size_override("normal_font_size", 10)
	_chu.add_theme_stylebox_override("normal", game._style(Color("#1c1420")))
	_chu.meta_underlined = false
	_chu.meta_clicked.connect(func(x) -> void:
		var i := int(x)
		if i >= 0 and i < _cau_cua.size() and _cau_cua[i]["id"] != m.toi["id"]:
			mo_the(_cau_cua[i]["id"], _cau_cua[i]["n"], _cau_cua[i]["t"]))
	than.add_child(_chu)
	_do_cau()

func _cuon_ds(than: VBoxContainer, cao: float) -> void:
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.custom_minimum_size = Vector2(440, cao)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	than.add_child(sc)
	_ds = VBoxContainer.new()
	_ds.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ds.add_theme_constant_override("separation", 2)
	sc.add_child(_ds)

func _do_cau() -> void:
	m.chua_doc.erase(kenh)
	_chu.clear()
	_cau_cua = m.chat.get(kenh, []).duplicate()
	if _cau_cua.is_empty():
		_chu.push_color(NHAT)
		_chu.add_text("Vào phố chợ trên mây thì mới có người nghe." if kenh == "khu" and not m.pho.trong() else "Chưa ai nói gì. Mở lời đi!")
		_chu.pop()
	for i in _cau_cua.size():
		var c: Dictionary = _cau_cua[i]
		_chu.push_meta(i)
		_chu.push_color(Color("#8ff0ff") if c["id"] == m.toi["id"] else Color("#9ff0a8") if m.tinh(c["id"]) == 0 else VANG)
		_chu.add_text(c["n"] + ": ")
		_chu.pop()
		_chu.pop()
		_chu.add_text(c["t"] + "\n")

func _gui() -> void:
	var t: String = _o.text.strip_edges()
	if t == "":
		return
	if kenh == "ban":
		_bao.text = "Đang gửi lời mời..."
		var loi: String = await m.ket_ban("", t)
		if mo() and is_instance_valid(_o):
			_bao.text = loi if loi != "" else "Đã gửi lời mời."
			if loi == "":
				_o.text = ""
		return
	var k := kenh
	_o.text = ""
	_bao.text = ""
	m.noi_cau(k, t, func(loi: String) -> void:
		if loi != "":
			bao_loi(loi)
			if mo() and kenh == k and is_instance_valid(_o) and _o.text == "":
				_o.text = t)       # chua gui duoc thi tra lai cau vua go

func _do_ban() -> void:
	for c in _ds.get_children():
		_ds.remove_child(c)
		c.queue_free()
	if kenh == "to":
		m.to.ve(_ds)
		return
	for b in m.ban_be:
		var id: String = b["id"]
		var nut: Array = []
		match b["tt"]:
			0: nut = [["Nhắn", _nhan_rieng.bind(id, b["ten"])], ["Xem", mo_the.bind(id, b["ten"])]] + ([["Mời vào tổ", m.to.moi.bind(id)]] if b["on"] and m.to.moi_duoc(id) else [])
			1: nut = [["Rút lời mời", m.bo_ban.bind(id)]]
			2: nut = [["Nhận lời", m.ket_ban.bind(id)], ["Từ chối", m.bo_ban.bind(id)]]
			3: nut = [["Bỏ chặn", m.bo_ban.bind(id)]]
		_hang(b["ten"], ["đang chơi" if b["on"] else "vắng mặt", "chờ trả lời", "muốn kết bạn", "đã chặn"][b["tt"]], Color("#9ff0a8") if b["tt"] == 0 and b["on"] else VANG if b["tt"] == 2 else NHAT, nut)
	var quanh: Array = m.pho.ng.values().filter(func(a: Dictionary) -> bool: return m.tinh(a["id"]) < 0)
	if not quanh.is_empty():
		_ds.add_child(game._label("Đang ở phố chợ, kênh %d" % m.pho.kenh, 9, VANG))
		for a in quanh:
			_hang(a["ten"], "cấp %d" % a["cap"], Color.WHITE, [["Kết bạn", _moi_ban.bind(a["id"])], ["Xem", mo_the.bind(a["id"], a["ten"])]])
	if _ds.get_child_count() == 0:
		_ds.add_child(game._label("Chưa có bạn nào. Gõ tên nhân vật ở trên, hoặc ghé phố chợ.", 9, NHAT))

func _hang(ten: String, phu: String, col: Color, nut: Array) -> void:
	var h := HBoxContainer.new()
	var l := _tho(ten, 10, col)
	l.custom_minimum_size.x = 120
	h.add_child(l)
	var p := _tho(phu, 8, NHAT)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(p)
	for n in nut:
		var b: Button = game._button(n[0], n[1])
		b.custom_minimum_size = Vector2(66, 22)
		h.add_child(b)
	_ds.add_child(h)

func _moi_ban(id: String) -> void:
	var loi: String = await m.ket_ban(id)
	bao_loi(loi if loi != "" else "Đã gửi lời mời.")

func _nhan_rieng(id: String, ten: String) -> void:
	m.mo_rieng(id, ten)
	mo_chat(id)

# ---------- the nguoi choi ----------
func mo_the(id: String, ten: String, cau := "") -> void:
	if id == m.toi["id"] or game.arena.fighting or game.dlg.visible:
		return
	var v := _moi("Người chơi")
	var hop: Control = game.overlay
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	h.custom_minimum_size.y = 92
	v.add_child(h)
	h.add_child(_tho(ten, 13, VANG))
	var l := _tho("", 9, DO)
	v.add_child(l)
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 6)
	v.add_child(g)
	var tt: int = m.tinh(id)
	var ds := [["Nhắn riêng", _nhan_rieng.bind(id, ten)]]
	if tt != 3 and m.to.moi_duoc(id):
		ds.append(["Mời vào tổ", func() -> void:
			var loi: String = await m.to.lam("moi", id)
			if is_instance_valid(l):
				l.text = loi if loi != "" else "Đã mời vào tổ."])
	if tt < 0:
		ds.append(["Kết bạn", func() -> void:
			var loi: String = await m.ket_ban(id)
			if is_instance_valid(l):
				l.text = loi if loi != "" else "Đã gửi lời mời."])
	elif tt == 2:
		ds.append(["Nhận lời kết bạn", func() -> void:
			await m.ket_ban(id)
			mo_chat("ban")])
	elif tt == 0:
		ds.append(["Thôi làm bạn", func() -> void:
			await m.bo_ban(id)
			mo_chat("ban")])
	ds.append(["Bỏ chặn" if tt == 3 else "Chặn", func() -> void:
		if tt == 3:
			await m.bo_ban(id)
		else:
			await m.chan(id)
		mo_chat("ban")])
	for x in [["Báo xấu: nói tục", "tuc"], ["Báo xấu: lừa đảo", "lua"], ["Báo xấu: gian lận", "gianlan"]]:
		ds.append([x[0], func() -> void:
			var r: Dictionary = await m.rpc_goi("bao_xau", {"id": id, "vi": x[1], "cau": cau})
			if is_instance_valid(l):
				l.text = "Đã gửi cho người quản trị. Cảm ơn nhé." if r["ma"] == 200 else r["loi"]])
	for x in ds:
		var b: Button = game._button(x[0], x[1])
		b.custom_minimum_size = Vector2(106, 24)
		g.add_child(b)
	v.add_child(game._button("Về trò chuyện", func() -> void: mo_chat()))
	var r: Dictionary = await m.rpc_goi("xem", {"id": id})
	if not is_instance_valid(h) or game.overlay != hop:
		return
	if r["ma"] != 200:
		l.text = r["loi"]
		return
	_ve_the(h, r["d"])

func _ve_the(h: HBoxContainer, d: Dictionary) -> void:
	for c in h.get_children():
		h.remove_child(c)
		c.queue_free()
	var nv: String = d["nv"] if game.nv.DS.has(d["nv"]) else "khoi"
	var mat := TextureRect.new()
	mat.texture = game.art.spr["mat_" + nv]["tex"]
	mat.custom_minimum_size = Vector2(64, 80)
	h.add_child(mat)
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", 2)
	c.custom_minimum_size.x = 150
	h.add_child(c)
	c.add_child(_tho(str(d["ten"]), 13, VANG))
	c.add_child(_tho("Cấp %d · %s" % [int(d["cap"]), "đang chơi" if d["online"] else "vắng mặt"], 9, Color("#9ff0a8") if d["online"] else NHAT))
	var moc: Dictionary = game.cb.moc(int(d["suc"]))
	c.add_child(_tho("Sức mạnh %d · %s" % [int(d["suc"]), moc["ten"]], 9, moc["col"]))
	if game.cuoi.DS.has(d["cuoi"]):
		c.add_child(_tho("Cưỡi " + game.cuoi.DS[d["cuoi"]]["ten"], 9, NHAT))
	var o := VBoxContainer.new()
	o.add_theme_constant_override("separation", 1)
	h.add_child(o)
	for k in ["vu", "ao", "bua", "nhan", "nhan2"]:
		var id := str(d["wear"].get(k, ""))
		if game.DO.all.has(id):
			var x: Dictionary = game.DO.all[id]
			o.add_child(_tho("%s: %s" % [game.DO.TEN_O[k], x["ten"]], 9, game.DO.MAU[x["cap"]]))

# ---------- chu chay tren man hinh khi dang choi ----------
class Lop extends Control:
	var m
	var game
	func _process(_dt: float) -> void:
		queue_redraw()
	func _chu(p: Vector2, s: String, co: int, col: Color) -> void:
		draw_string_outline(game.font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, co, 4, Color(0.11, 0.1, 0.15, col.a))
		draw_string(game.font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, co, col)
	func _vua(s: String, co: int, w: float) -> String:      # cat bot cho vua be ngang
		if game.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, co).x <= w:
			return s
		while s != "" and game.font.get_string_size(s + "...", HORIZONTAL_ALIGNMENT_LEFT, -1, co).x > w:
			s = s.left(-1)
		return s + "..."
	func _draw() -> void:
		if not m.on or game.room == "" or game.fade.modulate.a > 0.5:
			return
		if not m.tin.is_empty() and game.overlay == null and not game.dlg.visible:      # thong bao: dai chu chay ngang
			var s: String = m.tin[0]["t"]
			var w: float = game.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
			var y := 88.0 if game.arena.fighting else 70.0
			var al: float = minf(1.0, minf(m.tin_t, 9.0 - m.tin_t) * 3.0)
			draw_rect(Rect2(0, y, 480, 16), Color(0.09, 0.07, 0.13, 0.72 * al))
			var x: float = 240.0 - w / 2.0 if w < 470.0 else lerpf(8.0, 472.0 - w, clampf((m.tin_t - 1.5) / 6.0, 0.0, 1.0))
			_chu(Vector2(x, y + 12), s, 10, Color(Color("#ff9a7a") if m.tin[0]["loai"] == "do" else Color("#ffe14d"), al))
		if game.arena.fighting or not game.hud.visible:
			return
		var y2 := 262.0
		for i in range(m.dong.size() - 1, -1, -1):
			var d: Dictionary = m.dong[i]
			var al2: float = minf(1.0, d["con"])
			var dau: String = ("" if d["kenh"] in ["tg", "khu"] else "(riêng) ") + d["n"] + ": "
			var wd: float = game.font.get_string_size(dau, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
			_chu(Vector2(100, y2), dau, 8, Color(Color("#ffb0e0") if d["kenh"].length() > 3 else Color("#ffd86a") if d["kenh"] == "tg" else Color("#9fe8ff"), al2))
			_chu(Vector2(100 + wd, y2), _vua(d["t"], 8, 258.0 - wd), 8, Color(1, 1, 1, al2))
			y2 -= 11.0
		if not m.song:
			_chu(Vector2(300, 46), "Mất mạng, đang nối lại", 8, Color("#ff9a7a"))

func dung() -> void:               # main goi cuoi _build_ui
	var l := Lop.new()
	l.m = m
	l.game = game
	l.size = Vector2(480, 270)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	game.ui.add_child(l)
	game.ui.move_child(l, game.hud.get_index() + 1)
	m.to.dung()
