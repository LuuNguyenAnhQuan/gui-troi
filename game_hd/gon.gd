extends RefCounted
# Choi cho gon: bang Menu gom cac nut it dung, bang Manh len (viec nao lam duoc ngay thi co nut lam ngay),
# tu ghep va kham da cho do dang deo.

var game

# ---------- bang Menu ----------
func muc() -> Array:               # [{id, ten, icon, mo: chua mo thi ghi vi sao, cham, lam}]
	var st: Dictionary = game.st
	var thu: String = st["cuoi"] if st["cuoi"] != "" else ("" if st["thu"].is_empty() else st["thu"][-1])
	var bht = game.bht
	var v9 = game.arena.v9
	var ds := [
		{"id": "manh", "ten": "Mạnh lên", "icon": "vl_mai", "mo": "", "cham": co_viec(), "lam": bang_manh},
		{"id": "cap", "ten": "Cấp độ", "icon": "i_cap", "mo": "", "cham": game.capdo.con_diem() > 0, "lam": game.capdo.mo_bang},
		{"id": "gui", "ten": "Túi đồ", "icon": "i_gui", "mo": "", "cham": game.tien.cham("gui"), "lam": game._open_bag},
		{"id": "vo", "ten": "Võ học", "icon": "i_vo", "mo": "Chưa học môn nào" if st["vo"].is_empty() else "", "cham": game.tien.cham("vo"), "lam": game._open_vo},
		{"id": "viec", "ten": "Nhiệm vụ", "icon": "i_viec", "mo": "", "lam": game.nang.mo_viec},
		{"id": "doi", "ten": "Bạn đi cùng", "icon": "i_doi", "mo": "", "lam": game._open_team},
		{"id": "cuoithu", "ten": "Thú cưỡi", "icon": "c_" + (thu if thu != "" else "trau"), "mo": "Mua ở phố chợ" if thu == "" else "", "lam": func() -> void: game.cuoi.ke()},
		{"id": "doibo", "ten": "Đổi bộ đồ", "icon": "vp_ao3", "mo": "Cần lưu hai bộ" if st["bo"].size() < 2 else "", "lam": func() -> void: game.kho.bo_ke()},
		{"id": "bando", "ten": "Bản đồ", "icon": "i_bando", "mo": "", "lam": game._open_map},
		{"id": "san", "ten": "Săn thần", "icon": "i_san", "mo": "" if v9.duoc_mo() else con_may(v9.SO.MO_TU), "lam": v9.mo_bang},
		{"id": "phoban", "ten": "Phó bản", "icon": "i_danh", "mo": "" if v9.pb.duoc_mo() else con_may(v9.pb.MO_TU[0]), "lam": v9.pb.mo_bang},
		{"id": "pho", "ten": "Rời phố chợ" if bht.o() else "Phố chợ", "icon": "i_ve" if bht.o() else "vl_xu", "mo": "" if bht.duoc_mo() else con_may(bht.MO_TU), "lam": bht.ve if bht.o() else bht.vao},
		{"id": "so", "ten": "Trợ thủ", "icon": "i_lenh", "mo": "", "lam": game._open_book},
		{"id": "cai", "ten": "Cài đặt", "icon": "i_cai", "mo": "", "lam": game._open_settings}]
	if game.mang.on:
		ds.insert(ds.size() - 1, {"id": "chat", "ten": "Trò chuyện", "icon": "i_noi", "mo": "", "cham": game.mang.so_chua_doc() > 0, "lam": game.mang.bang.mo_chat})
		ds.push_front({"id": "vungdu", "ten": "Vùng Dữ", "icon": "i_danh", "mo": "", "lam": game.mang.vd.mo})
	return ds

func con_may(tu: int) -> String:    # con may doan truyen nua thi mo
	var n: int = tu - int(game.st["stage"])
	return "Còn %d đoạn truyện" % n if n > 0 else "Chưa vào được"

func bao_mo(cu: int, moi: int) -> void:      # truyen vua sang doan moi: co gi mo thi bao mot cau
	var v9 = game.arena.v9
	for i in v9.pb.MO_TU.size():
		if cu < v9.pb.MO_TU[i] and moi >= v9.pb.MO_TU[i] and v9.pb.duoc_mo() and v9.pb.khoa(i) == "":
			game.tu.bao("Mở phó bản %s: vào Menu, chọn Phó bản. Nên có %d sức mạnh." % [v9.pb.DS[i]["ten"], v9.pb.SUC[i]], 6.0)
			return

func duoc() -> bool:
	return not (game.busy or game.dlg.visible or game.room == "" or game.arena.fighting or game.training)

func mo_menu() -> void:
	if game.overlay != null:
		game._close_overlay()
		return
	if not duoc():
		return
	game.hud.release_all()
	var v: VBoxContainer = game._window()
	game.gdn.dau(v, "Menu", "Q")
	var g := GridContainer.new()
	g.columns = 5
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	v.add_child(g)
	for m in muc():
		var lam: Callable = m["lam"]
		var b: Button = game._button("", func() -> void:
			game._close_overlay()
			lam.call())
		b.name = "m_" + m["id"]
		b.custom_minimum_size = Vector2(84, 64)
		b.disabled = m["mo"] != ""
		g.add_child(b)
		var h := TextureRect.new()
		var hinh := AtlasTexture.new()       # hinh thu cuoi la mot dai nhieu khung: lay khung dau
		hinh.atlas = game.art.spr[m["icon"]]["tex"]
		hinh.region = Rect2(0, 0, game.art.spr[m["icon"]]["w"], game.art.spr[m["icon"]]["h"])
		h.texture = hinh
		h.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		h.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		h.position = Vector2(28, 6)
		h.size = Vector2(28, 28)
		h.modulate.a = 0.45 if b.disabled else 1.0
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(h)
		_chu(b, m["ten"], 36, 10, Color("#fff2d0") if not b.disabled else Color("#b8aa90"))
		if b.disabled:
			_chu(b, m["mo"], 49, 7, Color("#d8c8a8"))
		if m.get("cham", false):
			var c := Cham.new()
			c.t = game.tien
			c.position = Vector2(74, 11)
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(c)
	v.add_child(game._label("Chấm đỏ: có việc làm được ngay.", 8, Color("#b8aa90")))
	game._sang_nut.call_deferred(g.get_child(0))

class Cham extends Control:
	var t
	func _draw() -> void:
		t.ve_cham(self, Vector2.ZERO)

func _chu(b: Control, s: String, y: float, co: int, col: Color) -> void:
	var l: Label = game._label(s, co, col)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(l)
	l.position = Vector2(1, y)
	l.size = Vector2(82, 14)

# ---------- tu kham: do du mau truoc, roi toi bac cao; vien nao khong con cho thi ghep len va thay vien thap ----------
const UU := ["kim", "hoa", "tho", "moc", "thuy"]

func tinh_kham() -> Dictionary:    # chi tinh, chua dong vao gui: {da, kham, vao: so vien kham moi hoac thay, ghep}
	var DO = game.DO
	var da: Dictionary = game.st["da"].duplicate()
	var kham: Dictionary = game.st["kham"].duplicate(true)
	var deo: Array = []
	for id in game.st["wear"].values():
		if id != "" and DO.all[id]["o"] != "an" and not deo.has(id):
			deo.append(id)
	deo.sort_custom(func(x: String, y: String) -> bool: return DO.all[x]["cap"] > DO.all[y]["cap"] if DO.all[x]["cap"] != DO.all[y]["cap"] else x < y)
	var out := {"vao": 0, "ghep": 0}
	var loi: int = game.nang.n("vl", "loi")
	var cao := func(m: String) -> int:
		for b in [4, 3, 2, 1]:
			if int(da.get(m + str(b), 0)) > 0:
				return b
		return 0
	for vong in 40:
		var doi := false
		for id in deo:                       # lap cho trong
			while kham.get(id, []).size() < game.nang.LO[DO.all[id]["cap"]]:
				var mau := {}
				for x in deo:
					for s in kham.get(x, []):
						mau[s.left(-1)] = true
				var tot := ""
				var diem := 0
				for i in UU.size():
					var b: int = cao.call(UU[i])
					if b == 0 or kham.get(id, []).any(func(s: String) -> bool: return s.left(-1) == UU[i]):
						continue
					var d: int = (0 if mau.has(UU[i]) else 100) + b * 10 + 5 - i
					if d > diem:
						diem = d
						tot = UU[i] + str(b)
				if tot == "":
					break
				if not kham.has(id):
					kham[id] = []
				kham[id].append(tot)
				da[tot] = int(da[tot]) - 1
				out["vao"] += 1
				doi = true
		for b in [1, 2, 3]:                  # het cho cho vien thap: ghep len
			for m in UU:
				var k: int = int(da.get(m + str(b), 0)) / game.nang.GHEP[b]
				var gl: int = game.nang.GHEP_LOI[b]
				if gl > 0:                   # da Thanh: moi luot mot vien, de lo thieu mau nao con kham mau do
					k = mini(1, mini(k, loi / gl))
					if not _can_thanh(deo, kham, da, m):
						k = 0
				if k > 0:
					loi -= gl * k
					da[m + str(b)] = int(da[m + str(b)]) - game.nang.GHEP[b] * k
					da[m + str(b + 1)] = int(da.get(m + str(b + 1), 0)) + k
					out["ghep"] += k
					doi = true
		for id in deo:                       # co vien cung mau cao hon thi thay
			var lo: Array = kham.get(id, [])
			for i in lo.size():
				var m: String = lo[i].left(-1)
				var b: int = cao.call(m)
				if b > int(lo[i].right(1)):
					da[lo[i]] = int(da.get(lo[i], 0)) + 1
					lo[i] = m + str(b)
					da[lo[i]] = int(da[lo[i]]) - 1
					out["vao"] += 1
					doi = true
		if not doi:
			break
	for k in da.keys():
		if int(da[k]) <= 0:
			da.erase(k)
	out["loi"] = loi
	out["da"] = da
	out["kham"] = kham
	return out

# con mon dang deo nao mang vien mau nay ma chua phai bac Thanh thi moi dang nung them
func _can_thanh(deo: Array, kham: Dictionary, da: Dictionary, m: String) -> bool:
	if int(da.get(m + "4", 0)) > 0:
		return false
	return deo.any(func(id: String) -> bool: return kham.get(id, []).any(func(s: String) -> bool: return s.left(-1) == m and s.right(1) != "4"))

func tu_kham() -> int:
	if game.arena.fighting:
		return 0
	var x := tinh_kham()
	if x["vao"] < 1:                       # khong kham them duoc gi thi de yen da trong gui
		return 0
	game.st["da"] = x["da"]
	game.nang.add("vl", "loi", int(x["loi"]) - game.nang.n("vl", "loi"), false)
	game.st["kham"] = x["kham"]
	game._sum()
	game._save()
	return x["vao"]

# ---------- viec lam duoc ngay ----------
var _nho := []
var _dau := 0
var _luc := -1.0

func viec() -> Array:              # [{icon, ten, phu, nut, lam}], viec dang lam truoc dung truoc
	if game.clock >= _luc and game.clock < _luc + 0.6 and _luc >= 0.0:
		return _nho
	_luc = game.clock
	var st: Dictionary = game.st
	var dau := str([st["items"], st["da"], st["vl"], st["wear"], st["kham"], st["dap"], st["trang"], st["bac"], st["mon"], st["vo"], st["xu"], st["stage"], game.bht.o()]).hash()
	if dau == _dau:
		return _nho
	_dau = dau
	_nho = _tim()
	return _nho

func co_viec() -> bool:
	return not game.training and not viec().is_empty()

func _tim() -> Array:
	var out: Array = []
	var st: Dictionary = game.st
	var kho = game.kho
	var DO = game.DO
	var n: int = game.tui.manh_nhat().size()
	var k: int = tinh_kham()["vao"]
	if n > 0 or k > 0:
		var s: Array = []
		if n > 0:
			s.append("%d món mạnh hơn món đang đeo" % n)
		if k > 0:
			s.append("%d viên đá khảm được" % k)
		out.append({"id": "deo", "icon": "i_gui", "ten": "Đeo đồ, khảm đá", "phu": "Có " + ", ".join(s) + ".", "nut": "Làm giúp", "lam": deo_kham})
	for m in st["vo"]:
		if game.nang.len_duoc(m):
			out.append({"id": "vo", "icon": "i_vo", "ten": "Nâng võ học", "phu": "Đủ trang bí kíp để nâng môn %s." % game.VO.MON[m]["ten"], "nut": "Mở võ", "lam": func() -> void:
				game._window()
				game._fill_vo(m)})
			break
	for cap in [3, 2, 1]:
		if kho.du_va(cap):
			var c: int = cap
			out.append({"id": "va", "icon": "vl_keo" if cap > 1 else "vl_dava", "ten": "Vá mười món ra một", "phu": "Đủ đồ %s dư để vá ra một món %s." % [DO.CAP[cap], DO.CAP[cap + 1]], "nut": "Xem", "lam": func() -> void:
				game._open_bag()
				game.tui.xem_do(st["wear"]["vu"], c)})
			break
	if game.bht.duoc_mo():
		var id := mon_dap()
		if id != "":
			var c: int = kho.cap_dap(id)
			out.append({"id": "dap", "icon": "vl_mai", "ten": "Đập đồ", "phu": "%s lên +%d%s." % [kho.ten(id), c + 1, ", chắc chắn được" if kho.CO_DAP[c] >= 100 else ", hỏng không tụt" if c < kho.VE_GIU else ", đã có Bùa Giữ Cấp"], "nut": "Tới lò rèn", "lam": func() -> void: toi_quan("loren", id)})
		if kho.tong_an() < 3:
			out.append({"id": "an", "icon": "i_com", "ten": "Sắp hết đồ ăn", "phu": "Còn %d phần. Nấu thêm ở Bếp Ông Táo." % kho.tong_an(), "nut": "Tới bếp", "lam": func() -> void: toi_quan("daubep")})
		var xu := 0
		for cap in [1, 2, 3]:
			xu += game.bht.gia_loat(cap)
		if xu >= 200:
			out.append({"id": "ban", "icon": "vl_xu", "ten": "Bán đồ dư", "phu": "Đồ trùng, đồ yếu bán được %s xu." % game.bht.cham(xu), "nut": "Tới Phú Ông", "lam": func() -> void: toi_quan("nhabuon")})
	return out

# ---------- thua boss ----------
func boss_cua(waves: Array) -> String:      # con boss trong tran nay, "" neu tran quai thuong
	for w in waves:
		for k in w:
			if game.arena.FOES[k]["ai"] in game.arena.BOSS:
				return k
	return ""

func suc_can(k: String) -> int:         # suc manh nen co de danh con boss nay, 0 la khong ro
	var v9 = game.arena.v9
	if v9.pb.la(k):
		return v9.pb.SUC[v9.pb.muc() if v9.pb.o() else int(k.substr(2, 1))]
	if v9.SO.BOSS.has(k):
		return v9.du_suc(v9.dang_du) if v9.dang_du > 0 else (game.cb.MOC[v9.bac_cua(k)]["tu"] if game.bht_choi.dang_leo < 1 else 0)
	return int(game.pl.BOSS[game.pl.BOSS_QUAI[k]][1]) if game.pl.BOSS_QUAI.has(k) else 0

# loi nhac sau moi hai lan thua lien: noi ro lam duoc gi ngay, khong chi bao "manh len di"
func loi_thua(k: String, n: int) -> String:
	var s := "Thua %s %d lần rồi." % [game.arena.FOES[k]["name"], n]
	var can := suc_can(k)
	var suc: int = game.pl.suc()
	if can > suc:
		s += " Sức mạnh mình %d, trận này nên có %d." % [suc, can]
	var ds: Array = viec().filter(func(x: Dictionary) -> bool: return x["id"] in ["deo", "vo", "va", "dap", "an"])
	if not ds.is_empty():
		return s + " Trong gùi còn việc chưa làm: %s. Bấm nút Mạnh lên để làm luôn." % ", ".join(ds.slice(0, 3).map(func(x: Dictionary) -> String: return String(x["ten"]).to_lower()))
	return s + (" Đi Cổng Săn Thần kiếm thêm đồ rồi quay lại nhé." if game.arena.v9.duoc_mo() else " Đánh quái quanh đây kiếm thêm đồ rồi quay lại nhé.")

# mon dang deo dang dap nhat: duoi +4 chac chan len; tu +4 thi chi nhac khi da co bua giu cap. Mon cap cao truoc, cap dap thap truoc
func mon_dap() -> String:
	var kho = game.kho
	var tot := ""
	var diem := -1.0
	for id in game.st["wear"].values():
		if not kho.dap_duoc(id) or game.DO.all[id]["cap"] < 3:
			continue
		var c: int = kho.cap_dap(id)
		var g: Array = kho.gia_dap(id)
		if c >= 7 or kho.xu() < g[0] or game.nang.n("vl", "mai") < g[1] or kho.nut(id) or game.nang.n("vl", "giu") < kho.can_giu(id):
			continue
		var d: float = game.DO.all[id]["cap"] * 10.0 - c
		if d > diem:
			diem = d
			tot = id
	return tot

func deo_kham() -> void:
	if game.arena.fighting:
		return
	var s0: int = game.pl.suc()
	var n: int = game.tui.manh_nhat().size()
	for o in 3:                            # deo xong co the lo ra mon hop hon
		if game.tui.deo_manh_nhat() == 0:
			break
	var k := tu_kham()
	game.sfx("goi")
	var viec_: Array = []
	if n > 0:
		viec_.append("đeo %d món" % n)
	if k > 0:
		viec_.append("khảm %d viên đá" % k)
	_xong = "" if viec_.is_empty() else "Đã %s. Sức mạnh %d → %d." % [", ".join(viec_), s0, game.pl.suc()]
	bang_manh()

func toi_quan(id: String, mon := "") -> void:
	game._close_overlay()
	if not game.bht.o():
		await game.bht.vao()
	if not game.bht.o():
		return
	game.bht.mo(id)
	if mon != "" and game.bht.bang != null and game.overlay != null:
		game.bht.bang.chon = {"loai": "do", "id": mon}
		game.bht.bang.dung()

# ---------- bang Manh len ----------
var _xong := ""

func bang_manh() -> void:
	if game.overlay != null:
		game._close_overlay()
	if not duoc():
		return
	game.hud.release_all()
	var v: VBoxContainer = game._window()
	v.add_theme_constant_override("separation", 5)
	game.gdn.dau(v, "Mạnh lên", "")
	var suc: int = game.pl.suc()
	var sau: int = game.cb.moc_sau(suc)
	v.add_child(game._label("Sức mạnh %d · %s%s" % [suc, game.cb.moc(suc)["ten"], ". Còn %d nữa là lên %s." % [sau - suc, game.cb.moc(sau)["ten"]] if sau > 0 else ". Bậc cao nhất rồi!"], 10, Color("#ffe9a8")))
	if _xong != "":
		v.add_child(game._label(_xong, 9, Color("#8fe08f")))
		_xong = ""
	_luc = -1.0
	var ds := viec()
	if ds.is_empty():
		v.add_child(game._label("Đồ, đá, võ đều đã dùng hết cỡ những gì đang có.", 10))
		v.add_child(game._label("Muốn mạnh thêm thì đi kiếm đồ mới:", 9, Color("#d8c8a8")))
		if game.arena.v9.duoc_mo():
			_hang(v, {"id": "san", "icon": "i_san", "ten": "Săn thần", "phu": "Boss rơi đồ tốt nhất, đánh lại được sau hơn một phút." if game.arena.v9.du_cao() < 1 else "Chọn độ dữ để rơi Lõi Thần, nung đá Thánh. Đang mở tới độ %d." % game.arena.v9.du_cao(), "nut": "Chọn boss", "lam": game.arena.v9.mo_bang})
		if game.tu.co_bay():
			_hang(v, {"id": "tu", "icon": "i_tu", "ten": "Tự săn quái", "phu": "Khôi tự đi đánh quái quanh đây, bạn chỉ việc nhặt đồ.", "nut": "Săn luôn", "lam": func() -> void:
				if not game.tu.danh:
					game.tu.bam_danh()})
	for x in ds.slice(0, 5):
		_hang(v, x)

func _hang(v: Control, x: Dictionary) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	v.add_child(h)
	var t := TextureRect.new()
	t.texture = game.art.spr[x["icon"]]["tex"]
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(26, 26)
	h.add_child(t)
	var c := VBoxContainer.new()
	c.custom_minimum_size = Vector2(296, 0)
	c.add_theme_constant_override("separation", 0)
	c.add_child(game._label(x["ten"], 11))
	var p: Label = game._label(x["phu"], 8, Color("#d8c8a8"))
	p.clip_text = true
	p.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	p.custom_minimum_size = Vector2(296, 12)
	c.add_child(p)
	h.add_child(c)
	var lam: Callable = x["lam"]
	var b: Button = game._button(x["nut"], func() -> void:
		game._close_overlay()
		lam.call())
	b.custom_minimum_size = Vector2(98, 28)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(b)
