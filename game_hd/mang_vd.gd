extends RefCounted
# Vung Du: tranh doat nhieu nguoi (game.mang.vd). May chu tinh het (may_chu/mo_dun/index.js, muc VUNG DU); o day chi xin, ve va bao tieng.
# Hanh trang o day la hanh trang rieng tren may chu, khong dinh toi ban luu cot truyen.

const VANG := Color("#ffd86a")
const NHAT := Color("#c8bca4")
const DO_ := Color("#ff9a7a")
const XANH := Color("#9ff0a8")
const O := ["vu", "ao", "bua", "nhan", "nhan2"]
const SAN_SO := preload("res://san_so.gd")
const GIA := [0, 6, 20, 80, 350, 2000]
var game
var m                              # mang.gd
var ht := {}                       # hanh trang may chu tra ve
var ma := ""                       # tran dang o
var dang := false                  # dang xin vao, hoac dang choi: pho chung nhuong duong noi
var z := 0
var toi := {}                      # minh: so, p, hp, max...
var ng := {}
var q := {}
var dat := {}
var minh := {}
var lanh := 96.0
var pho = null                     # dang o pho ban: {p, chang, con, het, cho}
var ma_phong := ""
var _ma_vao := ""
var _bot := 0                      # hang "dong doi dang o" an bot chieu cao cua danh sach
var _theo := false                 # lan xin nay la di theo dong doi
var hang: Array = []               # hang boss tren map: {k, x, y, con}
var san: Control                   # man choi (la game.overlay khi dang choi)
var _bao: Label
var _kho: Control
var _tab := "vung"
var _chon := ""
var _gui_dang := false
var _cho_lai := 0.0

func trong() -> bool:              # dang choi (ke ca luc dang noi lai)
	return san != null and is_instance_valid(san)

# ---------- bang o pho ----------
func mo(tab := "vung") -> void:
	if trong() or not m.on:
		return
	_tab = tab
	var v: VBoxContainer = m.bang._moi("Vùng Dữ")
	var hop: Control = game.overlay
	v.add_child(m.bang._tho("Đang hỏi máy chủ...", 10, NHAT))
	var r: Dictionary = await m.rpc_goi("ht")
	if game.overlay != hop:
		return
	if r["ma"] != 200:
		v.get_child(1).text = r["loi"]
		return
	ht = r["d"]
	if ht.get("trong", false):      # lan truoc rot mang giua tran: than con dung trong do
		vao(0)
		return
	_ve_bang()

func _sach() -> VBoxContainer:
	var v: VBoxContainer = game.overlay.get_child(0)
	for c in v.get_children():
		v.remove_child(c)
		c.queue_free()
	var ds: Array = []
	for x in [["vung", "Vùng"], ["pho", "Phó bản"], ["do", "Hành trang"], ["tl", "Thế lực"], ["xh", "Xếp hạng"], ["luat", "Luật"]]:
		var b: Button = game._button(x[1], func() -> void:
			_tab = x[0]
			_ve_bang())
		if x[0] == _tab:
			game.gdn.nut(b, "sang")
		ds.append(b)
	game.gdn.dau(v, "Vùng Dữ", "", ds)
	return v

func _ve_bang(loi := "") -> void:
	var v := _sach()
	var cs: Dictionary = ht["cs"]
	v.add_child(m.bang._tho("Cấp %d  ·  Lực chiến %d  ·  %s xu  ·  Máu %d, đòn %d, giảm %d%%, chí mạng %d%%  ·  Hạ %d, ngã %d" % [int(ht["cap"]), int(ht["luc"]), game.bht.cham(int(ht["xu"])), int(cs["max"]), int(cs["don"]), int(cs["giam"] * 100), int(cs["chi"] * 100), int(ht["ha"]), int(ht["chet"])], 8, NHAT))
	var t = m.to.to
	_bot = 0
	if _tab in ["vung", "pho"] and t != null and t["vd"] != null and t["vd"]["ai"] != m.toi["id"]:
		_bot = 36
		var h := HBoxContainer.new()
		v.add_child(h)
		var l: Label = m.bang._tho("%s đang ở %s." % [m.to.ten(t["vd"]["ai"]), t["vd"]["ten"]], 10, m.to.NUOC)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		var b: Button = game._button("Vào cùng", vao_to)
		b.custom_minimum_size = Vector2(76, 22)
		h.add_child(b)
	match _tab:
		"vung": _ve_vung(v)
		"pho": _ve_pho(v)
		"do": _ve_do(v)
		"luat": _ve_luat(v)
		"tl": _ve_tl(v)
		"xh": _ve_xh(v)
	_bao = m.bang._tho(loi, 9, DO_)
	v.add_child(_bao)

func vung() -> Dictionary:
	return ht["vung"][z]

func _ve_vung(v: VBoxContainer) -> void:
	var cu := ScrollContainer.new()
	cu.custom_minimum_size = Vector2(440, 172 - _bot)
	cu.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(cu)
	var trong_cu := VBoxContainer.new()
	trong_cu.add_theme_constant_override("separation", 5)
	trong_cu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cu.add_child(trong_cu)
	_ve_viec(trong_cu, ht["viec"]["ds"], "VIỆC HÔM NAY: mỗi việc +%s xu, +%s kinh nghiệm. Đủ ba việc thêm một món đồ." % [game.bht.cham(int(ht["viec"]["xu"])), game.bht.cham(int(ht["viec"]["exp"]))])
	var truoc := ""
	for i in ht["vung"].size():
		var x: Dictionary = ht["vung"][i]
		if x["loai"] == "pho":
			continue
		if (truoc == "") or (x["pk"] and truoc == "thuong"):
			trong_cu.add_child(m.bang._tho("MAP PK: người chơi đánh được nhau" if x["pk"] else "MAP THƯỜNG: không ai đánh được ai, chết không mất gì", 9, DO_ if x["pk"] else XANH))
		truoc = x["loai"]
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		trong_cu.add_child(h)
		var c := VBoxContainer.new()
		c.add_theme_constant_override("separation", 0)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(c)
		c.add_child(m.bang._tho("%s%s   từ cấp %d" % [x["ten"], {"farm": "  ·  farm đặc biệt", "boss": "  ·  có boss"}.get(x["loai"], ""), int(x["tu"])], 11, VANG if x["pk"] else Color.WHITE))
		if x["pk"]:
			var mo_ta: Label = m.bang._tho("%s Chết mất %d%% cấp, rơi túi nhặt được và %d món đang mặc." % ["Quái đông, rơi đồ gấp đôi." if x["loai"] == "farm" else ("Ba hang: %s." % ", ".join(x["hang"].map(ten_quai))) + (" Phạm Nhan ra sau %d phút." % ceili(float(x["tg"]) / 60.0) if int(x["tg"]) > 0 else ""), roundi(x["mat"] * 100), int(x["roi"])], 8, NHAT)
			mo_ta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			mo_ta.custom_minimum_size.x = 350
			c.add_child(mo_ta)
		var b: Button = game._button("Vào", vao.bind(i))
		b.name = "vao%d" % i
		b.custom_minimum_size = Vector2(64, 22)
		b.disabled = int(ht["cap"]) < int(x["tu"])
		h.add_child(b)

func _ve_viec(v: VBoxContainer, ds: Array, dau: String) -> void:      # viec trong ngay: xong la may chu tu tra thuong
	v.add_child(m.bang._tho(dau, 9, m.to.NUOC))
	for x in ds:
		var xong: bool = int(x["c"]) >= int(x["n"])
		var h := HBoxContainer.new()
		v.add_child(h)
		var l: Label = m.bang._tho(x["t"], 9, NHAT if xong else Color.WHITE)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		h.add_child(m.bang._tho("xong" if xong else "%d/%d" % [int(x["c"]), int(x["n"])], 9, XANH if xong else VANG))

func ten_quai(k: String) -> String:
	return game.arena.FOES[k]["name"] if game.arena.FOES.has(k) else SAN_SO.BOSS[k]["name"]

func _ve_pho(v: VBoxContainer) -> void:
	var h0 := HBoxContainer.new()
	h0.add_theme_constant_override("separation", 6)
	v.add_child(h0)
	var kl = ht.get("pbk")
	var l: Label = m.bang._tho("Đi 1 tới 4 người. Không ai đánh ai, ngã không mất đồ." + ("  Kỷ lục: %s, %d giây." % [_pho_ds()[int(kl[0]) - 1]["ten"], int(kl[1])] if kl != null else ""), 8, NHAT)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h0.add_child(l)
	var ma_o: LineEdit = m.bang._o_chu("mã phòng", "", false, 4)
	ma_o.custom_minimum_size.x = 64
	ma_o.size_flags_horizontal = Control.SIZE_SHRINK_END
	h0.add_child(ma_o)
	var c := _cuon(v, 158 - _bot)
	c.add_theme_constant_override("separation", 5)
	var nhan_ := {}
	for i in ht["vung"].size():
		var x: Dictionary = ht["vung"][i]
		if x["loai"] != "pho":
			continue
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 5)
		c.add_child(h)
		var t := VBoxContainer.new()
		t.add_theme_constant_override("separation", 0)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(t)
		var mo_: bool = int(ht["cap"]) >= int(x["tu"])
		var da := 0
		for b in 3:
			da += int(ht["pb"].has("%d:%d" % [_so_pho(i), b]))
		t.add_child(m.bang._tho("%s   cấp %d%s" % [x["ten"], int(x["tu"]), "   rương %d/3" % da if mo_ else ""], 10, VANG if mo_ else NHAT))
		nhan_[str(i)] = t.get_child(0)
		t.add_child(m.bang._tho(", ".join(x["boss"].map(func(b: Array) -> String: return b[0])), 8, Color.WHITE if mo_ else NHAT))
		for y in [["Tìm bạn", "tim%d" % i, m.to.tim_ban.bind(i, x["ten"])], ["Vào phòng", "phong%d" % i, func() -> void:
			if ma_o.text.strip_edges().length() != 4:
				_bao.text = "Gõ mã phòng bốn chữ vào ô ở trên đã."
				return
			_ma_vao = ma_o.text.strip_edges()
			vao(i)], ["Lập phòng", "lap%d" % i, func() -> void:
			_ma_vao = ""
			vao(i)]]:
			var b: Button = game._button(y[0], y[2])
			b.name = y[1]
			b.disabled = not mo_
			if y[0] == "Tìm bạn" and mo_:
				game.gdn.nut(b, "sang")
			h.add_child(b)
	var r: Dictionary = await m.rpc_goi("tim")      # pho ban nao dang co nguoi tim thi ghi ra cho de gap nhau
	if r["ma"] == 200:
		for k in r["d"]["dem"]:
			if nhan_.has(k) and is_instance_valid(nhan_[k]):
				nhan_[k].text += "   %d đang tìm" % int(r["d"]["dem"][k])
				nhan_[k].add_theme_color_override("font_color", XANH)

func _pho_ds() -> Array:
	return ht["vung"].filter(func(x: Dictionary) -> bool: return x["loai"] == "pho")

func _so_pho(i: int) -> int:
	return i - (ht["vung"].size() - _pho_ds().size())

# ---------- the luc, xep hang ----------
var _xh := "luc"
func _cho_du_lieu(v: VBoxContainer, ten: String, d: Dictionary, ve: Callable) -> void:
	var o := VBoxContainer.new()
	o.add_theme_constant_override("separation", 3)
	v.add_child(o)
	o.add_child(m.bang._tho("Đang hỏi máy chủ...", 9, NHAT))
	var r: Dictionary = await m.rpc_goi(ten, d)
	if not is_instance_valid(o) or o.is_queued_for_deletion():
		return
	if r["ma"] != 200:
		o.get_child(0).text = r["loi"]
		return
	o.get_child(0).queue_free()
	ve.call(o, r["d"])

func _cuon(o: VBoxContainer, cao: float) -> VBoxContainer:
	var cu := ScrollContainer.new()
	cu.custom_minimum_size = Vector2(440, cao)
	cu.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	o.add_child(cu)
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", 2)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cu.add_child(c)
	return c

func _dong(o: Control, cot: Array, col: Color) -> HBoxContainer:      # cot: [[chu, rong]]; rong 0 la phan con lai
	var h := HBoxContainer.new()
	o.add_child(h)
	for x in cot:
		var l: Label = m.bang._tho(x[0], 9, col)
		l.custom_minimum_size.x = x[1]
		if x[1] == 0:
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
	return h

func _ve_xh(v: VBoxContainer) -> void:
	var h := HBoxContainer.new()
	v.add_child(h)
	for x in [["luc", "Lực chiến"], ["cap", "Cấp độ"], ["the_luc", "Thế lực"], ["pho_ban", "Phó bản"]]:
		var b: Button = game._button(x[1], func() -> void:
			_xh = x[0]
			_ve_bang())
		b.name = "xh_" + x[0]
		if x[0] == _xh:
			game.gdn.nut(b, "sang")
		h.add_child(b)
	var bang := _xh
	_cho_du_lieu(v, "xh", {"bang": bang}, func(o: VBoxContainer, d: Dictionary) -> void:
		var so := func(x: Dictionary) -> Array:
			if bang == "pho_ban":
				return [["%d." % int(x["h"]), 30], [str(x["ten"]), 0], [_pho_ds()[int(x["d"]) - 1]["ten"], 130], ["%d giây" % int(x["p"]), 60]]
			return [["%d." % int(x["h"]), 30], [str(x["ten"]), 0], ["" if bang == "cap" else ("%d người" if bang == "the_luc" else "cấp %d") % int(x["p"]), 80], [("cấp %d" % int(x["d"])) if bang == "cap" else game.bht.cham(int(x["d"])), 70]]
		var c := _cuon(o, 118)
		for x in d["ds"]:
			_dong(c, so.call(x), [VANG, Color("#e8e4f0"), Color("#e0a070")][int(x["h"]) - 1] if int(x["h"]) <= 3 else (XANH if d["toi"] != null and x["id"] == d["toi"]["id"] else Color.WHITE))
		if d["ds"].is_empty():
			c.add_child(m.bang._tho("Chưa có ai trên bảng.", 9, NHAT))
		if d["toi"] != null:
			_dong(o, so.call(d["toi"]), XANH)
		else:
			o.add_child(m.bang._tho("Vào một thế lực để có tên trên bảng này." if bang == "the_luc" else "Phá xong một phó bản là có tên trên bảng." if bang == "pho_ban" else "Vào Vùng Dữ một lần là có tên trên bảng.", 9, NHAT)))

func _ve_tl(v: VBoxContainer) -> void:
	_cho_du_lieu(v, "tl", {}, _ve_tl2)

func _tl_lam(d: Dictionary) -> void:
	if _gui_dang:
		return
	_gui_dang = true
	var hop: Control = game.overlay
	var r: Dictionary = await m.rpc_goi("tl", d)
	var r2: Dictionary = await m.rpc_goi("ht")
	_gui_dang = false
	if r2["ma"] == 200:
		ht = r2["d"]
	if game.overlay == hop and not trong():
		_ve_bang("" if r["ma"] == 200 else r["loi"])

func _ve_tl2(o: VBoxContainer, d: Dictionary) -> void:
	if d["tl"] == null:
		o.add_child(m.bang._tho("Cùng thế lực thì ở map PK không đánh trúng nhau. Tối đa %d người." % int(d["da"]), 9, NHAT))
		var h := HBoxContainer.new()
		o.add_child(h)
		var ten: LineEdit = m.bang._o_chu("tên thế lực", "", false, 16)
		h.add_child(ten)
		h.add_child(game._button("Lập (cấp %d, %s xu)" % [int(d["cap"]), game.bht.cham(int(d["xu"]))], func() -> void: _tl_lam({"lam": "tao", "ten": ten.text})))
		o.add_child(m.bang._tho("Hoặc vào một thế lực đang có:", 9, NHAT))
		_cho_du_lieu(o, "xh", {"bang": "the_luc"}, func(o2: VBoxContainer, d2: Dictionary) -> void:
			var c := _cuon(o2, 84)
			for x in d2["ds"]:
				var hd := _dong(c, [[str(x["ten"]), 0], ["%d/%d người" % [int(x["p"]), int(d["da"])], 80], [game.bht.cham(int(x["d"])), 60]], Color.WHITE)
				var b: Button = game._button("Vào", _tl_lam.bind({"lam": "vao", "id": x["id"]}))
				b.disabled = int(x["p"]) >= int(d["da"])
				hd.add_child(b)
			if d2["ds"].is_empty():
				c.add_child(m.bang._tho("Chưa có thế lực nào. Lập cái đầu tiên đi!", 9, NHAT)))
		return
	var t: Dictionary = d["tl"]
	var h2 := HBoxContainer.new()
	o.add_child(h2)
	var l: Label = m.bang._tho("%s   ·   %d/%d người" % [t["ten"], t["ds"].size(), int(d["da"])], 11, VANG)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h2.add_child(l)
	h2.add_child(game._button("Giải tán" if t["ds"].size() == 1 else "Rời thế lực", func() -> void:
		_hoi("Giải tán thế lực %s? Không lấy lại xu được." % t["ten"] if t["ds"].size() == 1 else "Rời thế lực %s?" % t["ten"], {"lam": "roi"})))
	var c := _cuon(o, 126)
	for x in t["ds"]:
		var hd := _dong(c, [[("★ " if x["chu"] else "") + str(x["ten"]), 0], ["cấp %d" % int(x["cap"]), 50], [game.bht.cham(int(x["luc"])), 50], ["đang chơi" if x["on"] else "vắng", 60]], XANH if x["id"] == d["toi"] else Color.WHITE)
		if t["chu"] and x["id"] != d["toi"]:
			hd.add_child(game._button("Trao chức", func() -> void: _hoi("Trao chức chủ thế lực cho %s?" % x["ten"], {"lam": "trao", "id": x["id"]})))
			hd.add_child(game._button("Mời ra", func() -> void: _hoi("Mời %s ra khỏi thế lực?" % x["ten"], {"lam": "duoi", "id": x["id"]})))

func _hoi(s: String, d: Dictionary) -> void:      # viec kho lui lai: hoi mot cau
	var v := _sach()
	v.add_child(m.bang._tho(s, 11, Color.WHITE))
	var h := HBoxContainer.new()
	v.add_child(h)
	h.add_child(game._button("Thôi", _ve_bang))
	h.add_child(game._button("Đồng ý", _tl_lam.bind(d)))

func _ve_luat(v0: VBoxContainer) -> void:
	var v := _cuon(v0, 176)
	for s in ["Hành trang ở đây riêng, không dính tới đồ trong cốt truyện. Máy chủ giữ hết nên không ai tự cho mình đồ được.",
		"PK chỉ có ở map farm đặc biệt và map boss. Map thường thì cứ yên tâm cày.",
		"Vòng sáng quanh cổng là chỗ yên, máu hồi dần. Đứng trong đó, bấm Về phố rồi đợi 3 giây.",
		"Vừa đánh nhau xong thì phải đợi 5 giây mới về được. Tắt máy giữa chừng thì người còn đứng lại 15 giây.",
		"Boss: hạ đầu đàn thì ai góp công cũng có phần. Chúa hang trên map PK thì nửa chia theo công, nửa rơi xuống đất.",
		"Gùi Báu rơi từ chúa hang: gánh nó thì cả vùng thấy bạn và chạy chậm lại, về tới cổng mới mở được.",
		"Chưa có bạn đi cùng thì bấm Tìm bạn ở phó bản: đủ bốn người đi ngay, không thì đợi nửa phút rồi đi. Chưa đủ ba người thì trợ thủ máy vào giúp, có người thật tới thì nhường chỗ. Trợ thủ không lấy phần thưởng và không tính là đồng đội trong việc hôm nay.",
		"Việc hôm nay ghi ở đầu mục Vùng, cả máy chủ giống nhau, sang ngày lúc nửa đêm. Làm xong tự nhận thưởng. Bỏ ngày nào cũng không mất gì.",
		"Tổ đội tối đa bốn người: vào cùng bằng một nút, thấy máu và hướng của nhau. Cùng tổ hoặc cùng thế lực thì không đánh trúng nhau.",
		"Khế hồn một món: món đó chết cũng không rơi.",
		"Hạ người hơn mình thua mười cấp trở lên không được gì. Người bị kẻ mạnh hơn mười cấp hạ chỉ chịu phạt nhẹ.",
		"Hạ ba người liền thì bị treo thưởng: cả vùng nghe tên, ai hạ được có xu.",
		"Không bán sức mạnh bằng tiền thật."]:
		var l: Label = m.bang._tho("•  " + s, 9, Color.WHITE)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 424
		v.add_child(l)

func _ten_mon(x: Dictionary) -> String:
	return game.DO.all[x["id"]]["ten"] + (" +%d" % int(x["d"]) if int(x["d"]) > 0 else "")

func _so_mon(x: Dictionary) -> String:       # may chu tinh theo vatpham.txt, moi cap dap them 4%
	var ds: Array = []
	var t := {"cong": "công", "mau": "máu", "do": "giảm đòn", "toc": "chạy", "chi": "chí mạng", "hoi": "hồi chiêu"}
	for k in t:
		var s: float = game.DO.all[x["id"]]["so"].get(k, 0.0)
		if s != 0.0:
			ds.append("%s %d" % [t[k], roundi(s * (1.0 + 0.04 * x["d"]))])
	return ", ".join(ds)

func _ve_do(v: VBoxContainer) -> void:
	var mac: Dictionary = ht["mac"]
	var tat: Array = []
	for o in O:
		if mac.get(o) != null:
			tat.append([mac[o], o])
	var kho: Array = ht["kho"].duplicate()
	kho.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return [game.DO.all[a["id"]]["cap"], a["d"], a["u"]] > [game.DO.all[b["id"]]["cap"], b["d"], b["u"]])
	for x in kho:
		tat.append([x, ""])
	var cu := ScrollContainer.new()
	cu.custom_minimum_size = Vector2(440, 122 if _chon == "" else 88)
	cu.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(cu)
	var g := GridContainer.new()
	g.columns = 12
	g.add_theme_constant_override("h_separation", 3)
	g.add_theme_constant_override("v_separation", 3)
	cu.add_child(g)
	var chon := {}
	var cho := ""
	for t in tat:
		var x: Dictionary = t[0]
		var b: Button = game._button("", func() -> void:
			_chon = x["u"]
			_ve_bang())
		b.custom_minimum_size = Vector2(33, 33)
		b.name = "mon_" + str(x["u"])
		var a := TextureRect.new()
		a.texture = game.art.spr["vp_" + x["id"]]["tex"]
		a.position = Vector2(5, 5)
		a.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(a)
		if int(x["d"]) > 0 or t[1] != "":
			var l: Label = m.bang._tho(("đeo " if t[1] != "" else "") + ("+%d" % int(x["d"]) if int(x["d"]) > 0 else ""), 7, XANH if t[1] != "" else VANG)
			l.position = Vector2(2, 21)
			l.add_theme_constant_override("outline_size", 3)
			l.add_theme_color_override("font_outline_color", Color.BLACK)
			b.add_child(l)
		if x["u"] == _chon:
			b.modulate = Color(1.5, 1.4, 0.9)
			chon = x
			cho = t[1]
		g.add_child(b)
	if chon.is_empty():
		v.add_child(m.bang._tho("Chọn một món để xem.  Kho %d/80." % kho.size(), 9, NHAT))
	else:
		var cap: int = game.DO.all[chon["id"]]["cap"]
		v.add_child(m.bang._tho("%s%s:  %s" % [_ten_mon(chon), " (khế hồn)" if ht["khoa"] == chon["u"] else "", _so_mon(chon)], 9, game.DO.MAU[cap]))
		var h := HBoxContainer.new()
		v.add_child(h)
		h.add_child(game._button("Tháo" if cho != "" else "Mặc", _lam.bind({"lam": "thao" if cho != "" else "mac", "u": chon["u"]})))
		h.add_child(game._button("Bỏ khế hồn" if ht["khoa"] == chon["u"] else "Khế hồn", _lam.bind({"lam": "khoa", "u": chon["u"]})))
		if cho == "":
			h.add_child(game._button("Bán (%s xu)" % game.bht.cham(GIA[cap] * (1 + int(chon["d"]))), _lam.bind({"lam": "ban", "u": chon["u"]})))
		if int(chon["d"]) < 10:
			_ve_lo(v, chon, cap)
	var hl := HBoxContainer.new()
	v.add_child(hl)
	hl.add_child(m.bang._tho("Luyện 5 món cùng cấp thành 1 món cấp trên:", 8, NHAT))
	for c in [1, 2, 3]:
		var us: Array = kho.filter(func(x: Dictionary) -> bool: return game.DO.all[x["id"]]["cap"] == c and int(x["d"]) == 0 and x["u"] != ht["khoa"]).map(func(x: Dictionary) -> String: return x["u"])
		var b: Button = game._button("%s %d/5" % [["", "Thường", "Tốt", "Hiếm"][c], mini(5, us.size())], _lam.bind({"lam": "luyen", "us": us.slice(-5)}))
		b.disabled = us.size() < 5
		hl.add_child(b)

# lo ren: cung luat voi kho.gd ban offline, chi khac la tra bang xu
const DAP := [100, 100, 90, 75, 60, 45, 34, 25, 18, 12]
const TAY := [["Vừa tay", 1.0, 1.0], ["Nhẹ tay", 0.6, 1.0], ["Mạnh tay", 1.4, 1.3]]
var _tay := 0
var _giu := false
func _ve_lo(v: VBoxContainer, x: Dictionary, cap: int) -> void:
	var d := int(x["d"])
	var goc := 30 * cap * cap * (d + 1)
	var moc := int(x.get("a", 0)) if x.get("a") != null else 0
	var nut := x.get("n") != null and int(x["n"]) > 0
	var h := HBoxContainer.new()
	v.add_child(h)
	if nut:
		h.add_child(game._button("Vá nứt (%s xu)" % game.bht.cham(goc * 2), _lam.bind({"lam": "va", "u": x["u"]})))
		h.add_child(m.bang._tho("Món nứt: phần đập còn một nửa, chưa đập tiếp được.", 8, DO_))
		return
	var giu := _giu and d >= 4 and _tay == 0 and d > moc
	var hut := int(x["h"]) if x.get("h") != null else 0
	var ti := 100 if DAP[d] >= 100 else mini(100, int((DAP[d] + mini(24, 3 * hut)) * TAY[_tay][1]))
	h.add_child(game._button("Đập +%d  %d%%  (%s xu)" % [d + 1, ti, game.bht.cham(roundi(goc * TAY[_tay][2] * (3 if giu else 1)))], _lam.bind({"lam": "dap", "u": x["u"], "tay": _tay, "giu": giu})))
	h.add_child(game._button(TAY[_tay][0], func() -> void:
		_tay = (_tay + 1) % 3
		_ve_bang()))
	if d >= 4 and _tay == 0 and d > moc:
		h.add_child(game._button("☑ Giữ cấp ×3 xu" if _giu else "☐ Giữ cấp ×3 xu", func() -> void:
			_giu = not _giu
			_ve_bang()))
	if d in [4, 7] and moc < d:
		h.add_child(game._button("Khắc ấn (%s xu)" % game.bht.cham(goc * (12 if d == 7 else 6)), _lam.bind({"lam": "khac", "u": x["u"]})))
	h.add_child(m.bang._tho("Hụt không tụt" if d < 4 or _tay == 1 or giu else "Đã khắc +%d" % moc if moc >= d else "Hụt là tụt" + (", dễ nứt" if d >= 7 or _tay == 2 else ""), 8, XANH if d < 4 or _tay == 1 or giu or moc >= d else DO_))

func _lam(d: Dictionary) -> void:
	if _gui_dang:
		return
	_gui_dang = true
	var hop: Control = game.overlay
	var r: Dictionary = await m.rpc_goi("ht", d)
	_gui_dang = false
	if r["ma"] == 200:
		ht = r["d"]
	if game.overlay != hop or trong():
		return
	var kq := str(ht.get("kq", "")) if r["ma"] == 200 else ""
	if kq in ["truot", "giu", "tut", "nut"]:
		game.sfx("trung")
	_ve_bang(r["loi"] if r["ma"] != 200 else {"truot": "Hụt rồi, không mất cấp.", "giu": "Hụt, nhưng đã giữ cấp.", "tut": "Hụt, tụt cấp rồi.", "nut": "Nứt rồi! Vá lại mới đập tiếp được.", "khac": "Đã khắc ấn: không tụt dưới mốc này nữa.", "va": "Vá lành rồi."}[kq] if kq in ["truot", "giu", "tut", "nut", "khac", "va"] else "Đập lên rồi!" if kq == "len" else "Luyện được: " + game.DO.all[kq]["ten"] if game.DO.all.has(kq) else "")

# ---------- vao, ra ----------
func vao(vung: int) -> void:
	if dang:
		return
	dang = true                    # pho chung thay vay thi tu roi tran pho
	z = vung
	if _bao != null and is_instance_valid(_bao):
		_bao.text = "Đang vào..."
	var loi := await _xin()
	if loi != "":
		dang = false
		if game.overlay != null and not trong():
			if ht.get("trong", false):
				m.bang.bao_to(loi)
			else:
				_ve_bang(loi)

func dang_mo() -> bool:            # bang Vung Du dang mo, da co du lieu
	return not ht.is_empty() and _bao != null and is_instance_valid(_bao) and game.overlay != null and game.overlay.is_ancestor_of(_bao)

func vao_to() -> void:             # vao dung cho dong doi dang o, may chu biet la phong nao
	_theo = true
	_ma_vao = ""
	vao(0)

func vao_ma(vung: int, ma_: String) -> void:      # may chu da ghep xong: vao thang phong do
	await mo("pho")
	if not trong() and not dang and dang_mo():
		_ma_vao = ma_
		vao(vung)

func dong_doi(a: Dictionary) -> bool:
	return pho != null or a["to"] != "" and a["to"] == toi["to"]

func _xin() -> String:
	if not m.song:
		return "Đang mất mạng, chờ chút nhé."
	if m.pho.ma != "":
		m.gui({"match_leave": {"match_id": m.pho.ma}})
		m.pho.dut()
	var r: Dictionary = await m.rpc_goi("vd", {"z": z, "ma": _ma_vao, "to": 1} if _theo else {"z": z, "ma": _ma_vao})
	_theo = false
	if r["ma"] != 200:
		return r["loi"] if r["loi"] != "" else "Chưa vào được."
	if r["d"].has("ma"):
		_ma_vao = str(r["d"]["ma"])
	var kq := {"loi": "", "xong": false}
	m.gui({"match_join": {"match_id": r["d"]["id"]}}, func(t: Dictionary) -> void:
		if t.has("match"):
			ma = str(t["match"]["match_id"])
		else:
			kq["loi"] = "Chưa vào được, thử lại nhé."
		kq["xong"] = true)
	var han := Time.get_ticks_msec() + 6000
	while not kq["xong"] and Time.get_ticks_msec() < han:
		await game.get_tree().process_frame
	return kq["loi"] if kq["xong"] else "Máy chủ chưa trả lời, thử lại nhé."

func dut() -> void:                # rot mang: giu man choi, noi lai duoc thi vao tiep
	ma = ""
	_cho_lai = 1.0

func thoat() -> void:              # ve man hinh dau, hoac bi day ra
	if ma != "":
		m.gui({"match_leave": {"match_id": ma}})
	ma = ""
	dang = false
	if trong():
		var s := san
		san = null
		if game.overlay == s:
			game.overlay = null
			game.closed.emit()
		s.queue_free()

func gui(op: int, d) -> void:
	if ma != "" and m.song:
		m.gui({"match_data_send": {"match_id": ma, "op_code": str(op), "data": Marshalls.utf8_to_base64(JSON.stringify(d))}})

func nhip(dt: float) -> void:      # mang._process goi
	if not trong():
		return
	if game.overlay != san or game.room == "":
		thoat()
		return
	if ma == "" and m.song:
		_cho_lai -= dt
		if _cho_lai <= 0.0:
			_cho_lai = 1e9
			var r := await _xin()
			if r != "":
				_cho_lai = 3.0
				if trong():
					san.noi(r, DO_)

func _nguoi(d: Dictionary) -> Dictionary:
	var nv: String = d["nv"] if game.nv.DS.has(d["nv"]) else "khoi"
	var p := Vector2(float(d["x"]), float(d["y"]))
	return {"so": int(d["so"]), "ten": str(d["ten"]), "nv": nv, "cap": int(d["cap"]), "p": p, "toi": p, "h": int(d["h"]), "di": bool(d["di"]), "hp": float(d["hp"]), "max": float(d["max"]), "chuoi": int(d["chuoi"]), "tl": str(d.get("tl", "")), "to": str(d.get("to", "")), "ch": 0.0, "ne": 0.0, "gui": bool(d.get("gui", 0))}

func _quai(d: Dictionary) -> Dictionary:
	var p := Vector2(float(d["x"]), float(d["y"]))
	var k := str(d["k"])
	var b := int(d["b"])
	var bo = d.get("bo")
	if k == "phamnhan" and not bool(d.get("h2", 0)):
		k = "phamnhan0"
	var to := 1.7 if b == 1 else 1.0
	if bo != null:
		k = str(bo["h"])
		to = float(bo["to"])
	return {"k": k, "ten": str(bo["ten"]) if bo != null else ("Đầu đàn " if b == 1 else "") + ten_quai(str(d["k"])), "to": to, "bo": bo != null, "bong": bo != null and bool(bo["bong"]), "he": str(d["he"]) if d.get("he") != null else "", "tt": {"khien": san.hieu.t + 6.0} if trong() and bool(d.get("kh", 0)) else {}, "cap": int(d["c"]), "p": p, "toi": p, "hp": float(d["hp"]), "max": float(d["max"]), "b": b, "ch": 0.0, "trai": false}

func nhan(op: int, d) -> void:
	if op == 20:
		z = int(d["z"])
		lanh = float(d["lanh"])
		pho = d["pho"]
		if pho != null:
			pho["xong"] = false
		ma_phong = str(d["ma"])
		hang = d["hang"]
		toi = _nguoi(d["toi"])
		ng = {}
		q = {}
		dat = {}
		for x in d["ds"]:
			ng[int(x["so"])] = _nguoi(x)
		for x in d["q"]:
			q[int(x["i"])] = _quai(x)
		for x in d["dat"]:
			dat[int(x["i"])] = x
		if not trong():
			_mo_san()
		return
	if not trong():
		return
	match op:
		21:
			ng[int(d["so"])] = _nguoi(d)
			san.noi("%s (cấp %d) vừa vào vùng." % [d["ten"], int(d["cap"])], NHAT)
		22:
			for x in d:
				ng.erase(int(x))
		23:
			for x in d["p"]:
				var a: Dictionary = toi if int(x[0]) == toi["so"] else ng.get(int(x[0]), {})
				if a.is_empty():
					continue
				a["toi"] = Vector2(float(x[1]), float(x[2]))
				if int(x[0]) != toi["so"]:
					a["h"] = int(x[3])
					a["di"] = bool(x[4])
				a["hp"] = float(x[5])
				a["max"] = float(x[6])
				a["chuoi"] = int(x[7])
			for x in d["q"]:
				if q.has(int(x[0])):
					q[int(x[0])]["toi"] = Vector2(float(x[1]), float(x[2]))
					q[int(x[0])]["hp"] = float(x[3])
		24:
			for e in d:
				san.su_kien(e)
		25:
			minh = d
			toi["hp"] = float(d["hp"])
			toi["max"] = float(d["max"])
			if d["keo"] != null:
				toi["p"] = Vector2(float(d["keo"][0]), float(d["keo"][1]))
		26:
			_ket(d)
		27:
			san.noi(str(d["t"]), VANG if d.has("to") else DO_)

func ai(so: int) -> Dictionary:
	return toi if not toi.is_empty() and so == toi["so"] else ng.get(so, {})

func _mo_san() -> void:
	if game.overlay != null:
		game._close_overlay()
	game.hud.release_all()
	game.tu.dung()
	san = load("res://mang_vd_san.gd").new()
	san.v = self
	san.game = game
	minh = {}
	game.overlay = san
	game.ui.add_child(san)

func _ket(d: Dictionary) -> void:
	thoat()
	var ten := func(ds: Array) -> String: return ", ".join(ds.map(_ten_mon))
	var v: VBoxContainer = m.bang._moi("Phá xong phó bản!" if d["ly"] == "xong" else "Hết giờ" if d["ly"] == "het_gio" else "Về phố" if d["ly"] == "ve" else "Bạn đã ngã xuống")
	var ds: Array = []
	if d["ly"] != "chet":
		if d.has("gui"):
			ds.append(["Mở Gùi Báu: %d món!" % int(d["gui"]), VANG])
		ds.append(["Mang về %d món: %s." % [d["duoc"].size(), ten.call(d["duoc"])] if not d["duoc"].is_empty() else "Lần này về tay không.", XANH])
		if int(d["thua"]) > 0:
			ds.append(["Kho đầy, %d món đã tự bán lấy xu." % int(d["thua"]), VANG])
	else:
		game.sfx("trung")
		ds.append(["%s đã hạ bạn." % d["boi"], DO_])
		if int(d["c1"]) < int(d["c0"]):
			ds.append(["Cấp %d còn %d." % [int(d["c0"]), int(d["c1"])], DO_])
		if not d["mat"].is_empty():
			ds.append(["Rơi mất: %s." % ten.call(d["mat"]), DO_])
		if int(d["c1"]) == int(d["c0"]) and d["mat"].is_empty():
			ds.append(["Map này chết không mất gì. Đồ nhặt được vẫn vào kho.", XANH])
	var o := _cuon(v, 172)      # do nhieu, dong doi dong thi cuon, hai nut duoi luon thay
	var an: Array = []
	if int(d.get("xu", 0)) > 0:
		an.append("+%s xu" % game.bht.cham(int(d["xu"])))
	if int(d.get("exp", 0)) > 0:
		an.append("+%s kinh nghiệm" % game.bht.cham(int(d["exp"])))
	an.append("hạ %d quái" % int(d["ha"]))
	an.append("%d phút %02d giây" % [int(d["giay"]) / 60, int(d["giay"]) % 60])
	ds.append(["  ·  ".join(an), Color.WHITE])
	for x in ds:
		var l: Label = m.bang._tho(x[0], 10, x[1])
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 424
		o.add_child(l)
	if d.has("cong") and d["cong"].size() > 1:      # di chung: ai gop bao nhieu suc
		var tong := 0.0
		for x in d["cong"]:
			tong += float(x["st"])
		d["cong"].sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["st"] > b["st"])
		var g := GridContainer.new()
		g.columns = 2
		g.add_theme_constant_override("h_separation", 14)
		o.add_child(g)
		for x in d["cong"]:
			g.add_child(m.bang._tho("%s: góp %d%% sức, hạ %d quái" % [x["ten"], roundi(100.0 * float(x["st"]) / maxf(1.0, tong)), int(x["ha"])], 9, m.to.NUOC if x["ten"] == m.toi["ten"] else NHAT))
	_ve_viec(o, d["viec"], "VIỆC HÔM NAY")
	var h := HBoxContainer.new()
	v.add_child(h)
	h.add_child(game._button("Vùng Dữ", mo))
	h.add_child(game._button("Hành trang", mo.bind("do")))
