extends RefCounted
# To doi (game.mang.to): moi, nhan, roi, di cung mot nut. May chu giu danh sach (index.js, muc TO DOI); o day chi xin va ve.
# The loi moi hien goc phai khi dang ranh tay; dang danh, dang mo bang thi doi, xong moi hien.

const NUOC := Color("#7fe0ff")     # mau cua dong doi o moi noi
const HOI_LAI := 20.0
var game
var m                              # mang.gd
var to = null                      # {chu, ds: [{id, ten, cap, on, o}], vd: {z, ten, tu, ai, pho}} hoac null
var da := 4
var the: Array = []                # the dang cho: {k: moi|vd, id, ten, chu, han}
var _hop: PanelContainer
var _chu: Label
var _nut: Array = []
var _t := 0.0
var _hoi := false
var tim := {}                      # dang tim ban danh: {z, ten, tu, n, hoi, ma, han}

func dung() -> void:               # bang.dung goi
	_hop = PanelContainer.new()
	_hop.add_theme_stylebox_override("panel", game._style(Color(0.11, 0.08, 0.13, 0.94)))
	_hop.position = Vector2(236, 48)
	_hop.size = Vector2(236, 0)
	_hop.visible = false
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	_hop.add_child(v)
	_chu = m.bang._tho("", 10, Color.WHITE)
	_chu.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_chu.custom_minimum_size.x = 224
	v.add_child(_chu)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(h)
	for x in [["Thôi", _bo], ["Vào tổ", _nhan]]:
		var b: Button = game._button(x[0], x[1])
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(76, 26)
		h.add_child(b)
		_nut.append(b)
	game.ui.add_child(_hop)
	game.ui.move_child(_hop, game.hud.get_index() + 1)

func sach() -> void:
	to = null
	the.clear()
	tim = {}
	_t = 0.0

func ranh() -> bool:
	return m.on and game.room != "" and game.overlay == null and not game.dlg.visible and not game.busy and not game.arena.fighting and game.hud.visible

func nhip(dt: float) -> void:      # mang._process goi
	var gio := Time.get_ticks_msec()
	the = the.filter(func(x: Dictionary) -> bool: return x["han"] > gio)
	if _hop != null:
		_hop.visible = not (the.is_empty() and tim.is_empty()) and ranh()
		var s: String = the[0]["chu"] if not the.is_empty() else _chu_tim(gio) if not tim.is_empty() else ""
		if _hop.visible and _chu.text != s:
			_chu.text = s
			_nut[1].text = "Đi trước" if the.is_empty() else "Vào tổ" if the[0]["k"] == "moi" else "Vào cùng"
			_hop.size.y = 0
	if not tim.is_empty():
		_nhip_tim(gio)
	_t += dt
	if to != null and _t > HOI_LAI and m.song and not m.vd.trong():
		tai()

func o_to(id: String) -> bool:
	return to != null and to["ds"].any(func(x: Dictionary) -> bool: return x["id"] == id)

func moi_duoc(id: String) -> bool:
	return id != m.toi.get("id", "") and not o_to(id) and (to == null or to["ds"].size() < da)

func ten(id: String) -> String:
	for x in to["ds"] if to != null else []:
		if x["id"] == id:
			return x["ten"]
	return "Bạn"

func _nhan_ve(r: Dictionary) -> String:      # ghi ban moi tu may chu; tra ve loi, "" la duoc
	if r["ma"] != 200:
		return r["loi"] if r["loi"] != "" else "Máy chủ chưa trả lời, thử lại nhé."
	to = r["d"]["to"]
	da = int(r["d"]["da"])
	if to == null or to["vd"] == null:
		the = the.filter(func(x: Dictionary) -> bool: return x["k"] != "vd")
	m.doi_ban.emit()
	return ""

func tai() -> void:
	_t = 0.0
	if _hoi:
		return
	_hoi = true
	_nhan_ve(await m.rpc_goi("to"))
	_hoi = false

func lam(viec: String, id := "") -> String:
	_t = 0.0
	return _nhan_ve(await m.rpc_goi("to", {"lam": viec, "id": id}))

func moi(id: String) -> void:
	var loi: String = await lam("moi", id)
	m.bang.bao_loi(loi if loi != "" else "Đã mời. Chờ bạn ấy trả lời nhé.")

func lam_bao(viec: String, id := "") -> void:      # nut trong bang
	var loi: String = await lam(viec, id)
	if loi != "":
		m.bang.bao_loi(loi)

# ---------- tim ban danh: xep hang cho may chu ghep, trong luc cho van di lai duoc ----------
func tim_ban(z: int, ten_pho: String) -> void:
	thoi_tim()
	tim = {"z": z, "ten": ten_pho, "tu": Time.get_ticks_msec(), "n": 1, "hoi": 0, "ma": "", "han": 0, "di": false}
	if game.overlay != null:
		game._close_overlay()

func thoi_tim() -> void:
	if tim.is_empty():
		return
	if m.song:
		m.rpc_goi("tim", {"z": tim["z"], "thoi": 1})
	tim = {}

func _chu_tim(gio: int) -> String:
	if tim["ma"] != "":
		return "Đã ghép xong, đang vào %s..." % tim["ten"]
	var giay: int = (gio - int(tim["tu"])) / 1000
	if giay >= 30 and tim["n"] < 2:
		return "Chưa có ai tìm %s (%d giây). Bấm Đi trước: người tìm sau sẽ được đưa vào cùng." % [tim["ten"], giay]
	return "Đang tìm bạn đi %s\nCó %d người, đã đợi %d giây" % [tim["ten"], int(tim["n"]), giay]

func _nhip_tim(gio: int) -> void:
	if m.vd.trong() or m.vd.dang:      # da vao noi khac bang duong khac
		thoi_tim()
		return
	if tim["ma"] != "":
		if game.room != "" and not game.dlg.visible and not game.busy and not game.arena.fighting:
			var x := tim
			tim = {}
			game.sfx("nhat")
			m.vd.vao_ma(int(x["z"]), x["ma"])
		elif gio > int(tim["han"]):    # dang danh do trong truyen qua lau
			tim = {}
			bao("Lỡ lượt ghép phòng vì đang bận tay. Tìm lại nhé.")
		return
	if gio < int(tim["hoi"]) or not m.song:
		return
	tim["hoi"] = gio + 2500
	var t := tim
	var d := {"z": t["z"]}
	if t["di"]:
		d["di"] = 1
	var r: Dictionary = await m.rpc_goi("tim", d)
	if not is_same(tim, t):            # da bam Thoi trong luc cho tra loi
		return
	if r["ma"] == 200 and r["d"].has("ma"):
		tim["ma"] = str(r["d"]["ma"])
		tim["han"] = Time.get_ticks_msec() + 45000
	elif r["ma"] == 200:
		tim["n"] = int(r["d"]["cho"])
	elif not r["ma"] in [0, 429, 500, 503] and r["loi"] != "":
		tim = {}
		bao(r["loi"])

func _bo() -> void:
	if the.is_empty():
		thoi_tim()
		return
	var x: Dictionary = the.pop_front()
	if x["k"] == "moi":
		lam("tu", x["id"])

func _nhan() -> void:
	if the.is_empty():
		if not tim.is_empty():
			tim["di"] = true
			tim["hoi"] = 0
		return
	var x: Dictionary = the.pop_front()
	if x["k"] == "vd":
		vao_cung()
		return
	var loi: String = await lam("nhan", x["id"])
	game.tu.bao(loi if loi != "" else "Đã vào tổ của %s. Xem ở Trò chuyện, mục Tổ đội." % x["ten"], 5.0)

func vao_cung() -> void:           # toi cho dong doi dang o
	if m.vd.trong() or m.vd.dang:
		return
	await m.vd.mo("pho")
	if not m.vd.trong() and not m.vd.dang and m.vd.dang_mo():
		m.vd.vao_to()

func bao(t: String) -> void:
	if m.vd.trong():
		m.vd.san.noi(t, NUOC)
	else:
		game.tu.bao(t, 5.0)

func tin(ma: int, d: Dictionary) -> void:      # thong bao 120..124
	match ma:
		120:
			var t: String = d["ten"]
			the = the.filter(func(x: Dictionary) -> bool: return x["id"] != str(d["id"]))
			the.append({"k": "moi", "id": str(d["id"]), "ten": t, "chu": "%s mời bạn vào tổ đội." % t, "han": Time.get_ticks_msec() + 110000})
			if not ranh():
				bao("%s mời bạn vào tổ đội." % t)
		121:
			the = the.filter(func(x: Dictionary) -> bool: return x["k"] != "vd")
			var s := "%s vừa vào %s." % [d["ten"], d["v"]]
			the.append({"k": "vd", "id": "", "ten": d["ten"], "chu": s, "han": Time.get_ticks_msec() + 90000})
			if not ranh():
				bao(s)
			tai()
		_:
			if ma == 124:
				to = null
			if ma != 123 or not m.vd.trong():
				bao(str(d.get("t", "")))
			tai()

# ---------- muc To doi trong bang tro chuyen ----------
func ve(v: VBoxContainer) -> void:
	var b = m.bang
	if to == null or to["ds"].size() < 2:
		var l: Label = b._tho("Chưa có tổ. Mời bạn ở dưới: cùng vào phó bản một nút, thấy máu và hướng của nhau, ở map PK không đánh trúng nhau." if to == null else "Tổ mới có mình bạn, chờ bạn bè nhận lời.", 9, b.NHAT)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 420
		v.add_child(l)
	if to != null:
		if to["vd"] != null and to["vd"]["ai"] != m.toi["id"]:
			b._hang(ten(to["vd"]["ai"]), "đang ở %s, từ cấp %d" % [to["vd"]["ten"], int(to["vd"]["tu"])], NUOC, [["Vào cùng", vao_cung]])
		for x in to["ds"]:
			var minh: bool = x["id"] == m.toi["id"]
			var nut: Array = [["Rời tổ", lam_bao.bind("roi")]] if minh else [["Trao chức", lam_bao.bind("trao", x["id"])], ["Mời ra", lam_bao.bind("duoi", x["id"])]] if to["chu"] == m.toi["id"] else [["Xem", b.mo_the.bind(x["id"], x["ten"])]]
			b._hang(x["ten"], "%scấp %d, %s" % ["tổ trưởng, " if x["id"] == to["chu"] else "", int(x["cap"]), "ở " + x["o"] if x["o"] != "" else "đang chơi" if x["on"] else "vắng mặt"], NUOC if x["on"] else b.NHAT, nut)
	if to != null and to["ds"].size() >= da:
		return
	var ds: Array = []
	for x in m.ban_be:
		if x["tt"] == 0 and x["on"] and moi_duoc(x["id"]):
			ds.append([x["id"], x["ten"], "bạn bè"])
	for x in m.pho.ng.values():
		if m.tinh(x["id"]) != 0 and moi_duoc(x["id"]):
			ds.append([x["id"], x["ten"], "đang ở phố chợ"])
	v.add_child(game._label("Mời thêm người" if not ds.is_empty() else "Không có ai để mời: bạn bè đang vắng, phố chợ chưa có người lạ.", 9, b.VANG if not ds.is_empty() else b.NHAT))
	for x in ds:
		b._hang(x[1], x[2], Color.WHITE, [["Mời", moi.bind(x[0])]])
