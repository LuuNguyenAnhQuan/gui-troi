extends RefCounted
# Tien ich cho nguoi choi: tu an, tu noi chuyen, tua thoai, toc do tu san, bao do manh hon,
# cham do, chay toi vung chon tren ban do, tong ket buoi san. Cai dat luu trong user://cai_dat.json.

var game

# ---------- cai dat ----------
const LUA := {                     # khoa: [ten, giai thich, [[gia tri, chu], ...]]
	"an": ["Tự ăn", "Máu xuống dưới ngưỡng thì Khôi tự ăn phần mang theo.", [[0, "tắt"], [1, "khi tự săn"], [2, "mọi trận"]]],
	"nguong": ["Ăn khi máu dưới", "Đặt cao thì an toàn hơn, nhưng đồ ăn hết nhanh hơn.", [[30, "30%"], [45, "45%"], [60, "60%"]]],
	"noi": ["Chạy tới nơi thì", "Chạy tới người cần gặp là nói chuyện luôn, khỏi bấm.", [[0, "đứng đợi"], [1, "tự nói chuyện"], [2, "nói rồi chạy tiếp"]]],
	"toc": ["Tốc độ tự săn", "Chỉ nhanh lên khi đang tự săn. Đánh boss vẫn như thường.", [[1.0, "1×"], [1.5, "1,5×"], [2.0, "2×"]]],
	"bao": ["Nhặt đồ mạnh hơn", "So với món đang đeo, tính cả đá khảm chuyển sang.", [[0, "không báo"], [1, "báo, có nút đeo"], [2, "đeo luôn"]]],
	"chieu": ["Giữ nút đánh", "Đánh quái nhỏ thì tự tung chiêu vừa hồi. Boss và tuyệt chiêu vẫn do bạn bấm.", [[0, "chỉ chém"], [1, "chém và ra chiêu"]]],
	"tua": ["Thoại đã đọc", "Câu nào đọc rồi thì lướt nhanh. Câu mới vẫn đợi bấm.", [[0, "đợi bấm"], [1, "tự tua"]]]}
var cd := {"an": 1, "nguong": 45, "noi": 1, "toc": 1.0, "bao": 1, "chieu": 1, "tua": 0}

func doc(d: Dictionary) -> void:   # doc tu file cai dat; gia tri la hoac file cu thi giu mac dinh
	var t = d.get("tien", {})
	if typeof(t) != TYPE_DICTIONARY:
		return
	for k in LUA:
		for x in LUA[k][2]:
			if t.has(k) and typeof(t[k]) in [TYPE_FLOAT, TYPE_INT] and is_equal_approx(float(t[k]), float(x[0])):
				cd[k] = x[0]

func chu(k: String) -> String:
	for x in LUA[k][2]:
		if x[0] == cd[k]:
			return x[1]
	return ""

func doi(k: String) -> void:       # bam mot cai la sang lua chon ke tiep
	var o: Array = LUA[k][2]
	for i in o.size():
		if o[i][0] == cd[k]:
			cd[k] = o[(i + 1) % o.size()][0]
			break
	game._ghi_cai_dat()

func bang(from_title := false) -> void:
	if game.overlay == null:
		return
	var v: VBoxContainer = game.nang._trong()
	v.add_theme_constant_override("separation", 3)
	game.gdn.dau(v, "Tiện ích", "", [game._button("‹ Cài đặt", func() -> void: game._fill_settings(from_title))])
	game.gdn.gon(448.0)
	for k in LUA:
		var id: String = k
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		v.add_child(h)
		var c := VBoxContainer.new()
		c.custom_minimum_size = Vector2(300, 0)
		c.add_theme_constant_override("separation", 0)
		c.add_child(game._label(LUA[k][0], 11))
		c.add_child(game._label(LUA[k][1], 8, Color("#b8aa90")))
		h.add_child(c)
		var b: Button = game._button(chu(k), func() -> void:
			doi(id)
			bang(from_title))
		b.custom_minimum_size = Vector2(134, 26)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(b)

# ---------- moi khung hinh, goi khi nguoi choi dang dieu khien ----------
var an_t := 0.0
var giu_t := 0.0                   # da giu nut danh bao lau; cham nhanh thi chi chem
var _boss_luc := false

func tick(dt: float) -> void:
	var a = game.arena
	an_t = maxf(0.0, an_t - dt)
	if a.fighting:
		var duoc_an: bool = cd["an"] == 2 or (cd["an"] == 1 and game.tu.danh and game.tu.duoc())
		if duoc_an and a.rice > 0 and an_t <= 0.0 and a.hero["hp"] > 0.0 and a.hero["hp"] < a.hero["max"] * cd["nguong"] / 100.0:
			an_t = 2.0
			a.eat()
		giu_t = giu_t + dt if a.hold_atk else 0.0
		if cd["chieu"] == 1 and giu_t > 0.4 and not game.tu.danh and game.tu.duoc():
			var f: Dictionary = a._nearest(a.hero["pos"], 999.0, true)
			if not f.is_empty() and f.get("khung", 0.0) <= 0.0:
				game.tu.sk_t -= dt
				game.tu.ra_chieu(f, a.hero["pos"].distance_to(f["pos"]) - f["r"], [1, 0, 2])
	else:
		if game.nang.dan == "vung:" + game.room:
			game.nang.dan = ""
			if game.tu.chay:
				game.tu.dung()
				game.am("tu")
				game.tu.bao("Tới %s rồi." % game.maps[game.room]["name"])
		if not game.busy:
			bo = false
			for t in the.duplicate():
				t["t"] -= dt
				if t["t"] <= 0.0 or int(game.st["items"].get(t["id"], 0)) < 1:
					the.erase(t)
			if cd["bao"] == 2 and not the.is_empty():
				deo_ngay()
	_phien()

# ---------- toc do ----------
func nhip() -> float:              # Engine.time_scale can co luc nay
	if game.room == "" or game.training or game.overlay != null or game.dlg.visible or game.arena.hoi or not game.tu.danh:
		return 1.0
	if game.arena.fighting:
		return cd["toc"] if game.tu.duoc() else 1.0
	return cd["toc"] if not game.busy else 1.0

func nut() -> Array:               # nut them tren man hinh, hud.buttons() goi
	if not game.tu.danh or game.training or (game.arena.fighting and not game.tu.duoc()):
		return []
	return [{"id": "toc", "pos": Vector2(108, 124), "r": 14.0, "icon": "i_tu", "chu": chu("toc"), "key": "Z", "hot": false}]

# ---------- tu noi chuyen khi chay toi noi ----------
var _tu_noi := []                  # [dich, so lan thua] luc bat dau noi

func toi_noi(id: String) -> bool:  # tu.gd goi khi vua toi; true = da tu noi chuyen
	var n: Dictionary = game._near()
	if cd["noi"] == 0 or n.is_empty() or n["id"] != id:
		return false
	_tu_noi = [game.nang.dich("chinh"), game.thua, game.nang.dan]
	game._interact()
	return true

func noi_xong() -> void:           # main._interact goi sau khi noi xong
	var x := _tu_noi
	_tu_noi = []
	if cd["noi"] == 2 and not x.is_empty() and x[2] == "chinh" and game.thua == x[1] and game.room != "" and game.nang.dich("chinh") != x[0]:
		game.nang.dan = "chinh"
		game.tu.bat_chay()

# ---------- tua thoai ----------
const GIU := ["Học được môn", "HẾT CHƯƠNG", "nhặt được Mảnh", "Khắc thêm"]      # bo qua cung van hien
var bo := false                    # dang bo qua toi het doan
var da := {}                       # cau da doc
var _da_moi := false
var nut_bo: Button

func mo() -> void:                 # goi mot lan khi dung giao dien
	nut_bo = game._button("Bỏ qua ▶▶" if game.touch_only else "Bỏ qua ▶▶ (X)", bo_qua)
	nut_bo.position = Vector2(372, 170)
	nut_bo.custom_minimum_size = Vector2(88, 24)
	nut_bo.focus_mode = Control.FOCUS_NONE
	nut_bo.visible = false
	game.ui.add_child(nut_bo)
	if game.auto:                  # bai thu cu tu bam noi chuyen
		cd["noi"] = 0
		return
	var l = JSON.parse_string(FileAccess.get_file_as_string("user://da_doc.json")) if FileAccess.file_exists("user://da_doc.json") else null
	if typeof(l) == TYPE_ARRAY:
		for x in l:
			da[int(x)] = true

func xep() -> void:                # moi khung hinh: nut Bo qua va cac cau chon nam ngay tren khung thoai
	var tren: float = minf(194.0, 264.0 - game.dlg.size.y)
	nut_bo.visible = game.dlg.visible and dang_doi and game.overlay == null
	nut_bo.position.y = tren - 25.0
	if game.overlay == null and game.get_viewport().gui_get_focus_owner() == null:      # cau chon ma mat o sang thi phim khong chon duoc
		for b in game.choice_box.get_children():
			if not b.is_queued_for_deletion() and b.is_inside_tree():
				b.grab_focus()
				break
	if game.dlg.visible and not dang_doi and game.room != "":
		var c: VBoxContainer = game.choice_box
		var n: int = c.get_children().filter(func(b: Node) -> bool: return not b.is_queued_for_deletion()).size()
		if n > 0:
			c.size.y = 0.0
			c.position.y = minf(110.0, tren - 4.0 - c.get_combined_minimum_size().y)

func bo_qua() -> void:
	if game.dlg.visible and game.overlay == null and dang_doi:
		bo = true
		game.advance.emit()

var dang_doi := false              # dang doi bam o mot cau thoai
# thay cho `await advance` trong say(); true = khong hien cau nay
func luot(loi: String) -> bool:
	return bo and not GIU.any(func(x: String) -> bool: return loi.contains(x))

func doi_bam(loi: String) -> void:
	var h := loi.hash()
	var cu: bool = da.has(h)
	dang_doi = true
	if cu and cd["tua"] == 1:
		game.gdn.hien_het()
		var xong := [false]
		game.advance.connect(func() -> void: xong[0] = true, CONNECT_ONE_SHOT)
		var t := 0.3 + loi.length() * 0.004
		while not xong[0]:
			await game.get_tree().process_frame
			if not is_instance_valid(game):      # vua ve man hinh dau
				return
			if game.overlay == null:
				t -= game.get_process_delta_time()
				if t <= 0.0:
					game.advance.emit()
	else:
		await game.advance
	dang_doi = false
	if not cu:
		da[h] = true
		_da_moi = true

func ghi_da() -> void:             # moi lan xong mot doan thi ghi, khong ghi tung cau
	if not _da_moi or game.auto:
		return
	_da_moi = false
	var f := FileAccess.open("user://da_doc.json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(da.keys()))

# ---------- do manh hon ----------
var the: Array = []                # the bao: {id, hon, t}

# suc manh neu deo id, da kham duoc chuyen sang theo
func suc_neu(id: String) -> int:
	var st: Dictionary = game.st
	var o: String = game.kho.cho_deo(id)
	var cu: String = st["wear"][o]
	if cu == id:
		return game.pl.suc()
	var g0: Dictionary = game.gear
	var r0: Array = game.rieng
	var k0: Dictionary = st["kham"]
	st["wear"][o] = id
	st["kham"] = k0.duplicate()
	st["kham"][id] = _da_sau(cu, id)
	st["kham"].erase(cu)
	var g := {}
	var r: Array = []
	for x in game.DO.O:
		var w: String = st["wear"][x]
		if w == "":
			continue
		var s1: Dictionary = game.kho.so(w)
		for k in s1:
			g[k] = g.get(k, 0.0) + s1[k]
		if game.DO.all[w]["rieng"] != "":
			r.append_array(game.DO.phep(w))
	game.nv.cong_vao(g)            # cung thu tu voi main._sum
	game.nang.cong_vao(g)
	game.kho.cong_vao(g)
	game.bht.cong_vao(g)
	game.arena.v9.cong_vao(g)
	game.nang.chan_tran(g)
	game.gear = g
	game.rieng = r
	var s: int = game.pl.suc()
	game.gear = g0
	game.rieng = r0
	st["kham"] = k0
	st["wear"][o] = cu
	game.kho.cong_vao({})          # tra lai so dem he cua bo dang mac
	return s

func _da_sau(cu: String, id: String) -> Array:      # da tren mon moi sau khi chuyen
	var lo: Array = game.st["kham"].get(id, []).duplicate()
	if game.DO.all[id]["o"] == "an":
		return lo
	for s in game.st["kham"].get(cu, []):
		if lo.size() < game.nang.LO[game.DO.all[id]["cap"]] and not lo.any(func(x: String) -> bool: return x.left(-1) == s.left(-1)):
			lo.append(s)
	return lo

func hon(id: String) -> int:       # manh hon mon dang deo bao nhieu; do an so bang mau hoi duoc
	var o: String = game.kho.cho_deo(id)
	var cu: String = game.st["wear"][o]
	if cu == id:
		return 0
	if o == "an":
		var m := func(x: String) -> float: return 0.0 if x == "" else float(game.DO.all[x]["so"].get("an", 0.0)) * float(game.DO.all[x]["so"].get("lan", 0.0))
		var hoi: int = int(m.call(id) - m.call(cu))
		return hoi if hoi > 0 and suc_neu(id) >= game.pl.suc() else 0
	return suc_neu(id) - game.pl.suc()

func co_do(id: String) -> void:    # main.give goi
	if cd["bao"] == 0 or game.training or game.room == "":
		return
	var h := hon(id)
	if h <= 0:
		return
	for t in the.duplicate():
		if game.DO.all[t["id"]]["o"] == game.DO.all[id]["o"]:
			if t["hon"] >= h and hon(t["id"]) > 0:
				return
			the.erase(t)
	the.push_front({"id": id, "hon": h, "t": 14.0})

func loc() -> void:                # vua doi do (o tui): bo cac the khong con manh hon nua
	the = the.filter(func(t: Dictionary) -> bool: return hon(t["id"]) > 0)

func deo_ngay() -> void:
	if the.is_empty() or game.arena.fighting:
		return
	var id: String = the.pop_front()["id"]
	var s0: int = game.pl.suc()
	var n := deo(id)
	game.sfx("goi")
	game.tu.bao("Đã đeo %s%s. Sức mạnh %d → %d." % [game.DO.all[id]["ten"], ", chuyển theo %d đá" % n if n > 0 else "", s0, game.pl.suc()], 4.0)

func deo(id: String) -> int:       # deo va chuyen da kham tu mon cu sang; tra ve so da da chuyen
	if game.arena.fighting or int(game.st["items"].get(id, 0)) < 1:
		return 0
	var cu: String = game.st["wear"][game.kho.cho_deo(id)]
	var k: Dictionary = game.st["kham"]
	var sau := _da_sau(cu, id)
	var n: int = sau.size() - k.get(id, []).size()
	if n > 0 and cu != id:
		var con: Array = k[cu].duplicate()
		for s in sau.slice(k.get(id, []).size()):
			con.erase(s)
		k[id] = sau
		if con.is_empty():
			k.erase(cu)
		else:
			k[cu] = con
	game.wear(id)
	return maxi(0, n) if cu != id else 0

const THE := Rect2(304, 142, 172, 54)
func co_the() -> bool:
	return not the.is_empty() and cd["bao"] == 1 and not game.arena.fighting and not game.busy and not game.training

func bam(p: Vector2) -> String:    # hud.at goi
	if not co_the() or not THE.has_point(p):
		return ""
	return "boqua_do" if p.x > THE.end.x - 26.0 else "deo_ngay"

func ve(h: Control) -> void:       # hud._draw goi
	if not co_the():
		return
	var t: Dictionary = the[0]
	var d: Dictionary = game.DO.all[t["id"]]
	var c: Color = game.DO.MAU[d["cap"]]
	h.draw_style_box(game.gdn.khung_san("gd_toi"), THE)
	h.draw_texture_rect(game.art.spr["vp_" + t["id"]]["tex"], Rect2(THE.position + Vector2(8, 9), Vector2(22, 22)), false)
	var w := THE.size.x - 60.0
	h.draw_string(game.font, THE.position + Vector2(34, 17), d["ten"], HORIZONTAL_ALIGNMENT_LEFT, w, 10, c)
	h.draw_string(game.font, THE.position + Vector2(34, 28), ("Hồi thêm %d máu mỗi trận" if d["o"] == "an" else "Mạnh hơn +%d sức mạnh") % t["hon"], HORIZONTAL_ALIGNMENT_LEFT, w + 4.0, 8, Color("#8fe08f"))
	var b := Rect2(THE.position + Vector2(34, 31), Vector2(110, 17))
	h.draw_style_box(game.gdn.khung_san("gd_nut_bam" if h.holding("deo_ngay") else "gd_nut_xanh"), b)
	var s := "Đeo ngay" if game.touch_only else "Đeo ngay (X)"
	h.draw_string(game.font, Vector2(b.position.x, b.position.y + 11.5), s, HORIZONTAL_ALIGNMENT_CENTER, b.size.x, 9, Color.WHITE)
	var q := Vector2(THE.end.x - 14.0, THE.position.y + 15.0)
	h.draw_line(q - Vector2(4, 4), q + Vector2(4, 4), Color("#b8aa90"), 2.0)
	h.draw_line(q + Vector2(-4, 4), q + Vector2(4, -4), Color("#b8aa90"), 2.0)
	h.draw_rect(Rect2(THE.position.x + 5, THE.end.y - 4, (THE.size.x - 10.0) * clampf(t["t"] / 14.0, 0.0, 1.0), 1), Color(c, 0.7))

# ---------- cham do: nut nao co viec lam duoc ----------
var _cham := {}
var _cham_t := -1.0
var _cham_dau := 0

# {"vo", "deo", "kham", "ghep", "che"}: moi khoa true neu lam duoc ngay
func viec() -> Dictionary:
	if game.clock < _cham_t:
		return _cham
	_cham_t = game.clock + 0.5
	var st: Dictionary = game.st
	var dau := str([st["items"], st["da"], st["vl"], st["wear"], st["kham"], st["trang"], st["bac"], st["mon"], st["vo"]]).hash()
	if dau == _cham_dau:
		return _cham
	_cham_dau = dau
	var n = game.nang
	var kham := false
	for id in st["wear"].values():
		for s in st["da"]:
			kham = kham or (id != "" and game.DO.all[id]["o"] != "an" and n.sao_khong(id, s) == "")
	var hon_do := false
	for id in st["items"]:
		hon_do = hon_do or hon(id) > 0
	var cap := func(o: String) -> int: return game.DO.all[st["wear"][o]]["cap"] if st["wear"][o] != "" else 0
	_cham = {"vo": st["vo"].any(func(m: String) -> bool: return n.len_duoc(m)), "deo": hon_do, "kham": kham,
		"che": game.DO.goc.keys().any(func(i: String) -> bool: return game.DO.all[i]["cap"] in [2, 3, 4] and game.DO.all[i]["o"] != "an" and game.DO.all[i]["cap"] > cap.call(game.DO.all[i]["o"]) and not st["items"].has(i) and n.du(i))}
	return _cham

func cham(nut_id: String) -> bool:
	if game.arena.fighting or game.training:
		return false
	match nut_id:
		"menu": return game.gon.co_viec()
		"vo": return viec().get("vo", false)
		"gui": return viec().get("deo", false) or viec().get("kham", false) or viec().get("che", false)
	return false

func ve_cham(h: Control, p: Vector2) -> void:
	h.draw_circle(p, 5.0, Color("#1d1a26"))
	h.draw_circle(p, 4.0, Color("#e8483a"))
	h.draw_circle(p - Vector2(1, 1), 1.3, Color(1, 1, 1, 0.8))

# ---------- ban do the gioi: chon di nhanh hay tu chay toi ----------
func bang_vung(pic: Control, r: String) -> void:
	var cu := pic.get_node_or_null("vung")
	if cu != null:
		cu.name = "vung_cu"
		cu.queue_free()
	var p := PanelContainer.new()
	p.name = "vung"
	p.add_theme_stylebox_override("panel", game.gdn.khung("gd_toi", 0.0, 13.0))
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	var v := VBoxContainer.new()
	p.add_child(v)
	var w: Array = game.nang.qua(r)
	v.add_child(game._label(game.maps[r]["name"], 12, Color("#ffd86a")))
	if w.size() > 1:
		v.add_child(game._label("Cách đây %d vùng%s" % [w.size() - 1, "" if w.size() < 3 else ", qua " + game.maps[w[1]]["name"] + ("…" if w.size() > 3 else "")], 8, Color("#d8e8ff")))
	var them: Array = []
	if game.pl.bat() and game.pl.BIMAT.has(r) and game.pl.mo_chua(r) and not game.st["bimat"].has(r):
		them.append("còn một bí mật ở %s" % game.pl.huong(r))
	if game.maps[r]["packs"].any(func(x: Dictionary) -> bool: return int(game.st["stage"]) >= int(x.get("min", 0))):
		them.append("có bãi quái")
	if not them.is_empty():
		v.add_child(game._label(them[0].left(1).to_upper() + "; ".join(them).substr(1), 8, Color("#9fe8c8")))
	var h := HBoxContainer.new()
	v.add_child(h)
	if w.size() > 1:
		h.add_child(game._button("Tự chạy tới", func() -> void: chay_toi(r)))
	h.add_child(game._button("Đi nhanh", func() -> void:
		game._close_overlay()
		game._jump(r)))
	h.add_child(game._button("✕", func() -> void: p.queue_free()))
	pic.add_child(p)
	var sz := p.get_combined_minimum_size()
	var at: Vector2 = game.NODES[r]
	var to := Vector2(at.x - sz.x / 2.0, at.y + 14.0)
	if to.y + sz.y > 184.0:
		to.y = at.y - 14.0 - sz.y
	p.position = to.clamp(Vector2(2, 2), Vector2(maxf(2.0, 438.0 - sz.x), maxf(2.0, 184.0 - sz.y)))

func chay_toi(r: String) -> void:
	game._close_overlay()
	game.nang.dan = "vung:" + r
	game.nang._line_t = -1.0
	game.tu.bat_chay()

# ---------- tong ket buoi san ----------
var phien := {}                    # dang tu san: {t, tran, quai, do: [], da: {}, vl: {}, trang, nga}
var tong := {}                     # buoi vua xong, doi luc ranh de hien

func thang(waves: Array) -> void:  # main.fight goi khi thang mot bay
	if phien.is_empty():
		return
	phien["tran"] += 1
	for w in waves:
		phien["quai"] += w.size()

func ghi(kho: String, id: String, k: int) -> void:      # nang.add va main.give goi; ghep, go, che trong bang thi khong tinh
	if phien.is_empty() or k <= 0 or game.overlay != null:
		return
	if kho == "do":
		phien["do"].append(id)
	elif kho == "trang":
		phien["trang"] += k
	else:
		phien[kho][id] = int(phien[kho].get(id, 0)) + k

func _phien() -> void:
	if game.tu.danh and phien.is_empty():
		phien = {"t": game.clock, "tran": 0, "quai": 0, "do": [], "da": {}, "vl": {}, "trang": 0, "thua": game.thua}
	elif not game.tu.danh and not phien.is_empty() and not game.arena.fighting:
		tong = phien
		phien = {}
		tong["t"] = game.clock - float(tong["t"])
		tong["nga"] = game.thua > int(tong["thua"])
	if tong.is_empty() or game.busy or game.arena.fighting or game.overlay != null or game.auto and not _thu:
		return
	if int(tong["tran"]) < 3:       # moi danh vai tran: chi nhac mot dong
		if int(tong["tran"]) > 0 and not tong["nga"]:
			game.tu.bao("Buổi săn: %d trận, hạ %d quái, được %d món đồ." % [tong["tran"], tong["quai"], tong["do"].size()], 4.0)
		tong = {}
		return
	bang_tong()

var _thu := false                  # bai thu muon xem bang

func _o(cha: Control, icon: String, chu_so: String, vien: Color, meo: String) -> void:
	var p := PanelContainer.new()
	var s: StyleBoxFlat = game._style(Color("#1d1a26"))
	s.border_color = vien
	s.set_content_margin_all(2)
	p.add_theme_stylebox_override("panel", s)
	p.custom_minimum_size = Vector2(142, 24)
	var h := HBoxContainer.new()
	p.add_child(h)
	var t := TextureRect.new()
	t.texture = game.art.spr[icon]["tex"]
	t.custom_minimum_size = Vector2(20, 20)
	t.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	h.add_child(t)
	var l: Label = game._label(meo, 9, vien.lightened(0.25))
	l.clip_text = true
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	h.add_child(game._label(chu_so, 10))
	cha.add_child(p)

func bang_tong() -> void:
	var x := tong
	tong = {}
	game.hud.release_all()
	var v: VBoxContainer = game._window()
	v.add_theme_constant_override("separation", 5)
	game.gdn.dau(v, "Tổng kết buổi săn", "")
	var gi := int(x["t"])
	v.add_child(game._label("%s%d trận thắng · hạ %d quái · %d phút %02d giây" % ["Khôi ngã nên dừng. " if x["nga"] else "", x["tran"], x["quai"], gi / 60, gi % 60], 10, Color("#ff9a7a") if x["nga"] else Color("#9fe8c8")))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(440, 150)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var g := GridContainer.new()
	g.columns = 3
	sc.add_child(g)
	var dem := {}
	for id in x["do"]:
		dem[id] = int(dem.get(id, 0)) + 1
	var ids: Array = dem.keys()
	ids.sort_custom(func(p: String, q: String) -> bool: return game.DO.all[p]["cap"] > game.DO.all[q]["cap"])
	for id in ids:
		_o(g, "vp_" + id, "×%d" % dem[id], game.DO.MAU[game.DO.all[id]["cap"]], game.DO.all[id]["ten"])
	for id in x["da"]:
		_o(g, game.nang.hinh("da", id), "×%d" % x["da"][id], Color("#7fd0ff"), game.nang.ten_cua("da", id))
	for id in x["vl"]:
		_o(g, game.nang.hinh("vl", id), "×%d" % x["vl"][id], Color("#a89a80"), game.nang.ten_cua("vl", id))
	if x["trang"] > 0:
		_o(g, game.nang.hinh("trang", game.st["mon"]), "×%d" % x["trang"], Color("#e0b04a"), "Trang bí kíp")
	var h := HBoxContainer.new()
	v.add_child(h)
	var dong: Button = game._nut("Đóng")
	if not x["nga"]:
		h.add_child(game._button("Săn tiếp", func() -> void:
			game._close_overlay()
			if not game.tu.danh:
				game.tu.bam_danh()))
	if viec()["deo"] or viec()["kham"] or viec()["che"]:
		h.add_child(game._button("Mở túi đồ", func() -> void:
			game._close_overlay()
			game._open_bag()))
	if not the.is_empty():
		h.add_child(game._button("Đeo đồ mạnh hơn (%d)" % the.size(), func() -> void:
			while not the.is_empty():
				deo_ngay()
			game._close_overlay()))
	if dong != null:
		game._sang_nut.call_deferred(dong)

# ---------- cau chu theo may: dien thoai khong co phim, may tinh khong co nut NE ----------
const CHAM := [["bấm 1 trong trận để gọi giúp", "trong trận bấm hình bạn ấy ở mép phải để gọi giúp"], [" (bấm T)", " (Menu, mục Bạn đi cùng)"], ["Bấm T để", "Mở Menu, chọn Bạn đi cùng để"],
	["bấm U, I, L để tung chiêu", "bấm ba nút quanh nút đánh để tung chiêu"], ["bấm R ra tuyệt chiêu", "bấm nút tuyệt chiêu"], ["Bấm V để", "Mở Menu, chọn Võ học để"], ["Bấm Tab để đeo", "Mở gùi để đeo"],
	["Bấm 1, 2, 3 gọi bạn tới", "Bấm mặt bạn ở mép phải gọi tới"], ["(ba người đầu là phím 1, 2, 3)", "(ba người đầu có nút gọi trong trận)"], ["Gọi bạn (1, 2, 3)", "Gọi bạn"], ["E: kể nốt    J: chém tiếp", "Nút hình nói: kể nốt    Nút rìu: chém tiếp"],
	["chiêng bấm E", "chiêng, bấm nút trống"], ["trống bấm E để gõ", "trống, bấm nút trống để gõ"], ["bấm E", "bấm nút trống"],
	[" (Tab)", ""], [" (M)", ""], [" (N)", ""], [" (V)", ""], [" (T)", ""]]
const PHIM := [["bấm NÉ", "bấm K"], ["Bấm NÉ", "Bấm K"]]
var _nho := {}

func theo_may(s: String) -> String:
	if _nho.has(s):
		return _nho[s]
	var r := s
	for x in (CHAM if game.touch_only else PHIM):
		r = r.replace(x[0], x[1])
	if _nho.size() > 400:          # cau co so dem doi lien tuc
		_nho.clear()
	_nho[s] = r
	return r
