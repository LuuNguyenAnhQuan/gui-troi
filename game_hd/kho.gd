extends RefCounted
# Loi cua dot Bao Hoang Thien: xu, dap do, he va bo he, do an tieu hao, bo do luu san, nguyen lieu moi.
var game
var r := RandomNumberGenerator.new()      # rieng, khong lam lech hat giong cua tran danh
var he_dem := {}                          # he -> so mon dang deo mang he ay
var hao: Array = []                       # he nao du nam mon thi co hao quang

const KHAC := {"kim": "moc", "moc": "tho", "tho": "thuy", "thuy": "hoa", "hoa": "kim"}
const PHAN_HE := {3: 4.0, 4: 5.0, 5: 7.0}      # moi mon dung he khac: them bay nhieu phan tram sat thuong
const TRAN_HE := 25.0
const BO_HE := {"kim": {"chi": 8.0}, "moc": {"mau": 45.0}, "thuy": {"khi": 18.0}, "hoa": {"cong": 10.0}, "tho": {"do": 8.0}}
const LOI_BO := {"kim": "Chí mạng +8%, thỉnh thoảng kiếm sáng chém quái gần", "moc": "Máu +45, cứ 3 giây hồi 1% máu", "thuy": "Khí đầy nhanh +18%, quái lại gần bị chậm",
	"hoa": "Sát thương +10%, quái lại gần bị bỏng", "tho": "Giảm đòn 8%, đá xoay quanh hất quái ra"}

# ---------- nguyen lieu moi ----------
const NL := {"dava": "Đá Vá", "keo": "Keo Ngũ Sắc", "mai": "Đá Mài Thiêng", "loi": "Lõi Thần", "giu": "Bùa Giữ Cấp", "may": "Bùa May Mắn", "ho": "Bùa Hộ Mệnh", "luc": "Bùa Sức Voi", "manh": "Mảnh Thần Thoại",
	"thit": "Thịt Rừng", "ca": "Cá Tươi", "rau": "Rau Rừng", "nam": "Nấm Hương", "tieu": "Tiêu Rừng", "mat": "Mật Ong", "sen": "Hạt Sen"}
const LOI_NL := {"manh": "Kể trọn một chuyện riêng của bạn đồng hành thì được một mảnh. Đủ mười lăm mảnh, bấm N chọn Ghép: đổi lấy một món Thần Thoại chưa có. Boss săn hai bậc cao nhất thỉnh thoảng cũng rơi.", "dava": "Mảnh đá vụn từ những chỗ trời đã vá. Vá mười món cùng cấp thành một món cấp trên thì cần nó.", "keo": "Nữ Oa nấu đá năm màu, phần đặc lại dưới đáy lò là thứ này. Dùng vá đồ Quý và đồ Thần.",
	"mai": "Mài một lần, đồ bén thêm một chút. Dùng đập đồ ở chỗ Lò Rèn Trời.", "giu": "Đập hỏng thì cấp vẫn còn nguyên. Mỗi lần đập dùng một lá.", "may": "Thêm 15% cơ hội đập thành công. Mỗi lần đập dùng một lá.",
	"loi": "Cái lõi còn nóng trong ngực boss dữ. Năm viên đá Trời cùng màu nung với sáu lõi thì thành đá Thánh. Chỉ boss có độ dữ ở Cổng Săn Thần mới rơi.",
	"ho": "Trận tới vào là có khiên đỡ 60 sát thương. Tự dùng khi gặp boss.", "luc": "Trận tới sát thương +12%. Tự dùng khi gặp boss.",
	"thit": "Thú rừng rơi ra. Nướng hay nấu đều ngon.", "ca": "Quái nước rơi ra, hoặc câu ở ao Vạn Giới.", "rau": "Quái cây cỏ rơi ra.", "nam": "Quái rừng và ma quỷ rơi ra.", "tieu": "Quái lửa và quái đá rơi ra.", "mat": "Chim chóc và tinh quái rơi ra.", "sen": "Hiếm, quái nào cũng có thể rơi. Trong đầm Bảo Hoàng Thiên cũng câu được."}
const NAU := ["thit", "ca", "rau", "nam", "tieu", "mat", "sen", "nep"]

static func fresh() -> Dictionary:
	return {"xu": 0, "dap": {}, "hut": {}, "nut": {}, "khac": {}, "nung": {}, "bo": [], "thu": [], "cuoi": "", "bht": {}, "thap": 0, "ca": {}, "xui_do": 0, "duoi": 0}

func _init() -> void:
	r.randomize()

# file luu tu ngoai vao co the thieu, thua, sai kieu: dua ve dung khuon truoc khi dung. Da tren mon khong con thi tra ve gui.
# moi = trang thai moi tinh (de biet kieu va gia tri mac dinh)
func don(moi: Dictionary) -> void:
	var st: Dictionary = game.st
	var DO = game.DO
	for k in moi:
		var a := typeof(moi[k])
		var b := typeof(st[k])
		if a in [TYPE_INT, TYPE_FLOAT]:
			if b == TYPE_STRING and String(st[k]).is_valid_float():
				st[k] = String(st[k]).to_float()
			elif not b in [TYPE_INT, TYPE_FLOAT]:
				st[k] = moi[k]
		elif a != b:
			st[k] = moi[k]
	st["stage"] = maxi(0, int(st["stage"]))
	var da_giu := {}                         # mon la: thu ve mon goc (he da bo), khong co nua thi thoi
	for id in st["items"].keys():
		var n := _so(st["items"][id])
		st["items"].erase(id)
		var to: String = id if DO.all.has(id) else DO.gid(id)
		if n > 0 and DO.all.has(to):
			da_giu[to] = int(da_giu.get(to, 0)) + n
	st["items"].merge(da_giu, true)
	for x in [["da", func(i: String) -> bool: return _la_da(i)], ["vl", func(i: String) -> bool: return game.nang.VL.has(i)], ["trang", func(i: String) -> bool: return game.VO.MON.has(i)],
		["bac", func(i: String) -> bool: return game.VO.MON.has(i)], ["dap", func(i: String) -> bool: return st["items"].has(i)], ["hut", func(i: String) -> bool: return st["items"].has(i)], ["nut", func(i: String) -> bool: return st["items"].has(i)], ["khac", func(i: String) -> bool: return st["items"].has(i)], ["nung", func(i: String) -> bool: return _la_da(i)], ["ca", func(_i: String) -> bool: return true]]:
		for i in st[x[0]].keys():
			var n := _so(st[x[0]][i])
			if n <= 0 or not x[1].call(i):
				st[x[0]].erase(i)
			else:
				st[x[0]][i] = mini(n, DAP_MAX) if x[0] == "dap" else n
	for id in st["kham"].keys():
		var ds: Array = st["kham"][id] if typeof(st["kham"][id]) == TYPE_ARRAY else []
		var lo: Array = []
		var to: String = id if st["items"].has(id) else DO.gid(id)
		st["kham"].erase(id)
		var cho: int = game.nang.LO[DO.all[to]["cap"]] if st["items"].has(to) and DO.all[to]["o"] != "an" and not st["kham"].has(to) else 0
		for s in ds:
			if typeof(s) != TYPE_STRING or not _la_da(s):
				continue
			if lo.size() < cho and not lo.any(func(y: String) -> bool: return y.left(-1) == s.left(-1)):
				lo.append(s)
			else:
				st["da"][s] = int(st["da"].get(s, 0)) + 1
		if not lo.is_empty():
			st["kham"][to] = lo
	_loc_ds("vo", game.VO.MON)
	_loc_ds("thu", game.cuoi.DS)
	_loc_ds("ai", game.nang.AI)
	_loc_ds("party", game.arena.FRIENDS)
	_loc_ds("call", game.arena.FRIENDS)
	st["call"] = st["call"].filter(func(k: String) -> bool: return not st["party"].has(k))
	if not st["vo"].has(st["mon"]):
		st["mon"] = st["vo"][0] if not st["vo"].is_empty() else ""
	st["wear"] = _bo_sach(st["wear"], true)
	var bs: Array = []
	for b in st["bo"]:
		if typeof(b) == TYPE_DICTIONARY and bs.size() < SO_BO:
			bs.append({"ten": str(b.get("ten", "Bộ %d" % (bs.size() + 1))), "wear": _bo_sach(b.get("wear"), false)})
	st["bo"] = bs
	var h = st["bht"].get("hang")            # sap hang hiem ghi hong thi bay lai
	if h != null and (typeof(h) != TYPE_DICTIONARY or typeof(h.get("ds")) != TYPE_ARRAY or not h.has("ngay") or not h["ds"].all(func(x: Variant) -> bool: return typeof(x) == TYPE_DICTIONARY and x.has_all(["loai", "id", "n", "gia", "het"]) and (x["loai"] != "do" or DO.all.has(x["id"])))):
		st["bht"].erase("hang")

func _so(x: Variant) -> int:
	return int(x) if typeof(x) in [TYPE_INT, TYPE_FLOAT] else (int(String(x).to_float()) if typeof(x) == TYPE_STRING else 0)

func _la_da(s: String) -> bool:
	return s.length() > 1 and game.nang.DA.has(s.left(-1)) and s.right(1) in ["1", "2", "3", "4"]

func _loc_ds(k: String, co: Dictionary) -> void:
	var out: Array = []
	for x in game.st[k]:
		if typeof(x) == TYPE_STRING and co.has(x) and not out.has(x):
			out.append(x)
	game.st[k] = out

func _bo_sach(w: Variant, an: bool) -> Dictionary:      # bo deo: chi giu cho deo that, mon that, dung loai
	var out := {}
	if typeof(w) != TYPE_DICTIONARY:
		return out
	for o in game.DO.O:
		if not w.has(o) or o == "an" and not an:
			continue
		var id: String = w[o] if typeof(w[o]) == TYPE_STRING else ""
		if id != "" and not game.DO.all.has(id):
			id = game.DO.gid(id)
		if id != "" and (not game.DO.all.has(id) or game.DO.all[id]["o"] != game.DO.loai(o)):
			id = ""
		out[o] = id
	return out

func nap(d: Dictionary) -> void:             # sau khi doc file luu; d = du lieu goc trong file
	var st: Dictionary = game.st
	for k in ["xu", "thap", "xui_do", "duoi"]:
		st[k] = maxi(0, int(st[k]))
	for k in ["dap", "hut", "nut", "khac", "nung", "ca"]:
		for i in st[k]:
			st[k][i] = int(st[k][i])
	if not d.has("xu"):                      # file luu truoc dot nay: moi mon an cu doi thanh nhieu phan
		st["xu"] = 300
		for id in st["items"]:
			if game.DO.all[id]["o"] == "an":
				st["items"][id] = int(st["items"][id]) * 8
	for id in st["kham"].keys():             # do an khong kham da duoc nua: da tro ve gui
		if game.DO.all.has(id) and game.DO.all[id]["o"] == "an":
			for s in st["kham"][id]:
				st["da"][s] = int(st["da"].get(s, 0)) + 1
			st["kham"].erase(id)
	for id in st["dap"].keys():
		if not st["items"].has(id):
			st["dap"].erase(id)
	if not game.cuoi.DS.has(st["cuoi"]) or not st["thu"].has(st["cuoi"]):
		st["cuoi"] = ""
	if st["wear"].get("nhan", "") != "" and st["wear"]["nhan"] == st["wear"].get("nhan2", ""):
		st["wear"]["nhan2"] = ""

# ---------- xu ----------
func xu() -> int:
	return int(game.st["xu"])

func them_xu(k: int, bao := true) -> void:
	game.st["xu"] = maxi(0, xu() + k)
	if k > 0 and bao:
		_bao("Xu Trời", "vl_xu", k)

func _bao(ten: String, icon: String, k: int) -> void:
	for d in game.nang.drops:
		if d["ten"] == ten:
			d["n"] += k
			d["t"] = 4.5
			return
	game.nang.drops.append({"icon": icon, "ten": ten, "n": k, "t": 4.5})
	if game.nang.drops.size() > 5:
		game.nang.drops.pop_front()

func tra(k: int) -> bool:                    # tra tien
	if xu() < k:
		return false
	them_xu(-k)
	return true

# ---------- cap dap, chi so ----------
const DAP_MAX := 10
const MOI_CAP := 0.04
const DAP_TT := [1.0, 1.4, 2.2, 3.3, 4.2, 5.2, 5.8, 6.1, 6.4, 6.5]      # do Than Thoai: cang len cao cang ton, de du bo mat chung 70 gio
const CO_DAP := [100, 100, 90, 75, 60, 45, 34, 25, 18, 12]      # phan tram len cap thu i+1
const BUA_GIU := [0, 0, 0, 0, 1, 1, 1, 2, 2, 3]      # so Bua Giu Cap mot nhat; duoi +4 hong khong tut nen khong can
const VE_GIU := 4                            # tu day tro len dap hong moi tut
const DE_VO := 7                             # tu day hong co the tut hai cap va nut mon
const DU_HONG := 3                           # moi lan hong lan sau de them chung nay phan tram
const DU_TRAN := 24
const THEM_MAY := 10
# tay bua: [ten, nhan ti le, nhan xu, loi]
const TAY := [["Vừa tay", 1.0, 1.0, "Tỉ lệ thường."], ["Nhẹ tay", 0.6, 1.0, "Khó lên hơn, nhưng hỏng không tụt, không nứt."], ["Mạnh tay", 1.4, 1.3, "Dễ lên hơn, hỏng thì tụt thêm một cấp và nứt. Bùa Giữ Cấp vô ích."]]
const MOC_KHAC := {4: [["loi", 1], ["keo", 2]], 7: [["loi", 3], ["keo", 6]]}      # Khac An: tu do ve sau khong tut duoi moc nay
const VA_NUT := [["dava", 3], ["keo", 1]]

func cap_dap(id: String) -> int:
	return int(game.st["dap"].get(id, 0))

func ten(id: String) -> String:
	var n := cap_dap(id)
	return game.DO.all[id]["ten"] + (" +%d" % n if n > 0 else "")

func so(id: String) -> Dictionary:           # chi so mot mon da tinh cap dap
	var s: Dictionary = game.DO.all[id]["so"].duplicate()
	var n := cap_dap(id)
	if nut(id):                              # mon nut: phan cong them cua dap do con mot nua
		n = n / 2
	if n > 0:
		for k in s:
			s[k] = roundf(s[k] * (1.0 + MOI_CAP * n)) + (1.0 if n >= 5 else 0.0)
	return s

func dap_duoc(id: String) -> bool:
	return id != "" and game.DO.all[id]["o"] != "an" and int(game.st["items"].get(id, 0)) > 0 and cap_dap(id) < DAP_MAX

func nut(id: String) -> bool:
	return int(game.st["nut"].get(id, 0)) > 0

func san_cap(id: String) -> int:             # moc da Khac An
	return int(game.st["khac"].get(id, 0))

func _du(can: Array) -> bool:
	return can.all(func(x: Array) -> bool: return game.nang.n("vl", x[0]) >= x[1])

func khac_duoc(id: String) -> bool:
	return MOC_KHAC.has(cap_dap(id)) and san_cap(id) < cap_dap(id) and not nut(id) and _du(MOC_KHAC[cap_dap(id)])

func khac_an(id: String) -> bool:
	if game.arena.fighting or not khac_duoc(id):
		return false
	for x in MOC_KHAC[cap_dap(id)]:
		game.nang.add("vl", x[0], -x[1])
	game.st["khac"][id] = cap_dap(id)
	game._save()
	return true

func va_nut(id: String) -> bool:
	if game.arena.fighting or not nut(id) or not _du(VA_NUT):
		return false
	for x in VA_NUT:
		game.nang.add("vl", x[0], -x[1])
	game.st["nut"].erase(id)
	game._sum()
	game._save()
	return true

func gia_dap(id: String, tay := 0) -> Array:           # [xu, so Da Mai]
	var n := cap_dap(id)
	return [int(gia_mot(game.DO.all[id]["cap"], n) * TAY[tay][2]), 1 + n / 2]

func co_dap(id: String, may: bool, tay := 0) -> int:
	var n := cap_dap(id)
	return clampi(int((CO_DAP[n] + mini(DU_TRAN, DU_HONG * int(game.st["hut"].get(id, 0))) + (THEM_MAY if may else 0)) * (TAY[tay][1] if CO_DAP[n] < 100 else 1.0)), 1, 100)

func can_giu(id: String, tay := 0) -> int:   # nhat nay can may la Bua Giu Cap; 0 = khong can hoac khong dung duoc
	return BUA_GIU[cap_dap(id)] if tay == 0 and cap_dap(id) > san_cap(id) else 0

# "" = khong dap duoc; "len", "truot" (hong, khong mat cap), "giu", "tut", "nut" (tut va nut mon)
func dap(id: String, giu: bool, may: bool, ep := -1.0, tay := 0) -> String:
	if not dap_duoc(id) or nut(id) or game.arena.fighting:
		return ""
	var g := gia_dap(id, tay)
	var nang = game.nang
	var bua := can_giu(id, tay) if giu else 0
	if xu() < g[0] or nang.n("vl", "mai") < g[1] or nang.n("vl", "giu") < bua or may and nang.n("vl", "may") < 1:
		return ""
	var n := cap_dap(id)
	var co := co_dap(id, may, tay)
	tra(g[0])
	nang.add("vl", "mai", -g[1])
	if may and CO_DAP[n] < 100:
		nang.add("vl", "may", -1)
	var x := ep if ep >= 0.0 else r.randf() * 100.0
	var kq := "len"
	if x < co:
		game.st["dap"][id] = n + 1
		game.st["hut"].erase(id)
	else:
		game.st["hut"][id] = int(game.st["hut"].get(id, 0)) + 1
		if n < VE_GIU or tay == 1:
			kq = "truot"
		elif bua > 0:
			nang.add("vl", "giu", -bua)
			kq = "giu"
		else:
			var mat := 1 + int(n >= DE_VO and r.randf() < 0.5) + int(tay == 2)
			game.st["dap"][id] = maxi(maxi(san_cap(id), VE_GIU - 1), n - mat)
			kq = "tut" if int(game.st["dap"][id]) < n else "truot"
			if tay == 2 or n >= DE_VO and r.randf() < 0.35:
				game.st["nut"][id] = 1
				kq = "nut"
	game._sum()
	game._save()
	return kq

# chuyen cap dap tu mon cu sang mon moi cung loai, hao mot cap
func chuyen(tu: String, sang: String) -> bool:
	var n := cap_dap(tu) - 1
	if tu == sang or n < 1 or nut(tu) or nut(sang) or game.arena.fighting or not dap_duoc(sang) or game.DO.all[tu]["o"] != game.DO.all[sang]["o"] or n <= cap_dap(sang) or not tra(gia_chuyen(tu, sang)):
		return false
	game.st["dap"].erase(tu)
	for k in ["hut", "khac"]:
		game.st[k].erase(tu)
		game.st[k].erase(sang)
	game.st["dap"][sang] = n
	game._sum()
	game._save()
	return true

# mon moi cap cao hon thi bu phan chenh gia dap; khong thi dap mon Thuong len +10 cho re roi chuyen sang mon Than
func gia_chuyen(tu: String, sang := "") -> int:
	var g := 60 * cap_dap(tu)
	if sang != "":
		var cs: int = game.DO.all[sang]["cap"]
		var hon: int = cs - int(game.DO.all[tu]["cap"])
		for i in range(cap_dap(sang), cap_dap(tu) - 1):
			g += maxi(0, int((gia_mot(cs, i) - gia_mot(cs - hon, i)) * 100.0 / CO_DAP[i]))
	return g

func gia_mot(cap: int, n: int) -> float:      # xu cho mot nhat dap tu +n, mon cap nay
	return 25.0 * cap * (n + 1) * (1.0 + n * 0.12) * (1.5 if n >= 7 else 1.0) * (DAP_TT[n] if cap == 5 else 1.0)

# doi he: mon da co he, doi mot he sang he khac
func gia_he(id: String) -> Array:            # [xu, da bac Troi cua he moi]
	return [400 * int(game.DO.all[id]["cap"]), 3]

func doi_he(id: String, cu: String, moi: String) -> String:
	if game.arena.fighting or int(game.st["items"].get(id, 0)) < 1:      # bam hai lan lien: mon cu da doi roi
		return ""
	var d: Dictionary = game.DO.all[id]
	var hs: Array = d["he"].duplicate()
	var g := gia_he(id)
	if not hs.has(cu) or hs.has(moi) or game.nang.n("da", moi + "3") < g[1] or xu() < g[0]:
		return ""
	hs[hs.find(cu)] = moi
	var thu_tu: Array = game.DO.HE.keys().filter(func(h: String) -> bool: return hs.has(h))
	var to: String = d["gid"] + "." + ".".join(thu_tu)
	tra(g[0])
	game.nang.add("da", moi + "3", -g[1])
	_doi_id(id, to)
	return to

func _doi_id(tu: String, to: String) -> void:      # mot mon tu id nay sang id khac, giu cap dap, da kham, cho dang deo
	var st: Dictionary = game.st
	var con := int(st["items"][tu]) - 1
	var da_co: bool = st["items"].has(to)
	st["items"][to] = int(st["items"].get(to, 0)) + 1
	if con > 0:
		st["items"][tu] = con
	else:
		st["items"].erase(tu)
		if not da_co or cap_dap(tu) > cap_dap(to):
			for k in ["dap", "nut", "khac"]:
				st[k].erase(to)
				if st[k].has(tu):
					st[k][to] = st[k][tu]
		for k in ["dap", "hut", "nut", "khac"]:
			st[k].erase(tu)
		if st["kham"].has(tu):
			if st["kham"].has(to):
				for s in st["kham"][tu]:
					game.nang.add("da", s, 1, false)
			else:
				st["kham"][to] = st["kham"][tu]
			st["kham"].erase(tu)
		for o in st["wear"]:
			if st["wear"][o] == tu:
				st["wear"][o] = "" if st["wear"].values().has(to) else to
		for b in st["bo"]:
			for o in b["wear"]:
				if b["wear"][o] == tu:
					b["wear"][o] = to
	game._sum()
	game._save()

# ---------- cong vao chi so ----------
func dem_he(wear: Dictionary) -> Dictionary:
	var d := {}
	for o in game.DO.O_HE:
		var id: String = wear.get(o, "")
		if id != "":
			for h in game.DO.all[id]["he"]:
				d[h] = d.get(h, 0) + 1
	return d

func cong_vao(gear: Dictionary) -> void:
	he_dem = dem_he(game.st["wear"])
	hao = he_dem.keys().filter(func(h: String) -> bool: return he_dem[h] >= 5)
	for h in hao:
		for k in BO_HE[h]:
			gear[k] = gear.get(k, 0.0) + BO_HE[h][k]
	var t := 0
	for h in he_dem:
		t += he_dem[h]
	gear["he"] = float(t)
	game.cuoi.cong_vao(gear)
	gear["do"] = minf(gear.get("do", 0.0), game.nang.DO_MAX)

# phan tram them khi danh quai he f_he ("Kim", "Moc"...)
func khac(f_he: String) -> float:
	var t := 0.0
	for o in game.DO.O_HE:
		var id: String = game.st["wear"].get(o, "")
		if id != "":
			for h in game.DO.all[id]["he"]:
				if game.DO.HE[KHAC[h]] == f_he:
					t += PHAN_HE[game.DO.all[id]["cap"]]
	return minf(t, TRAN_HE)

# ---------- do an tieu hao ----------
func phan() -> int:                          # con bao nhieu phan mon dang mang
	var id: String = game.st["wear"]["an"]
	return int(game.st["items"].get(id, 0)) if id != "" else 0

func an_mot() -> void:                       # vua an xong mot phan
	if game.training or game.st["wear"]["an"] == "":
		return
	if game.has("nieu") and r.randf() < 0.5:
		return
	var id: String = game.st["wear"]["an"]
	game.st["items"][id] = phan() - 1
	if phan() <= 0:
		game.st["items"].erase(id)
		doi_mon()

func doi_mon() -> void:                      # het mon dang mang thi lay mon khac trong gui
	var tot := ""
	for x in game.st["items"]:
		if game.DO.all[x]["o"] == "an" and (tot == "" or game.DO.all[x]["so"]["an"] > game.DO.all[tot]["so"]["an"]):
			tot = x
	game.st["wear"]["an"] = tot
	game._sum()
	if tot != "":
		game.tu.bao("Hết phần, chuyển sang %s (còn %d)." % [game.DO.all[tot]["ten"], phan()], 3.0)
	else:
		game.tu.bao("Hết sạch đồ ăn. Về Bảo Hoàng Thiên nấu hoặc mua thêm.", 4.0)

func tong_an() -> int:
	var n := 0
	for x in game.st["items"]:
		if game.DO.all[x]["o"] == "an":
			n += int(game.st["items"][x])
	return n

func ba_goi() -> void:                       # ve nha ma het com thi ba La goi cho
	if game.training or tong_an() >= 5:
		return
	var k := 5 - tong_an()
	game.st["items"]["com1"] = int(game.st["items"].get("com1", 0)) + k
	if game.st["wear"]["an"] == "":
		game.st["wear"]["an"] = "com1"
	game.tu.bao("Bà Lả gửi thêm cho %d phần cơm lam." % k, 3.5)

# ---------- va do: muoi mon cung cap + nguyen lieu -> mot mon cap tren ----------
const VA_CAN := 10
const GIA_VA := {1: [["dava", 2]], 2: [["dava", 4], ["keo", 1]], 3: [["dava", 6], ["keo", 3]]}

func giu_lai(id: String) -> bool:            # mon khong duoc tu dem di va: co he, da dap, nam trong bo luu san
	return not game.DO.all[id]["he"].is_empty() or cap_dap(id) > 0 or game.st["bo"].any(func(b: Dictionary) -> bool: return b["wear"].values().has(id))

func du_va(cap: int) -> bool:
	return GIA_VA.has(cap) and game.spare(cap).size() >= VA_CAN and GIA_VA[cap].all(func(x: Array) -> bool: return game.nang.n("vl", x[0]) >= x[1])

# ---------- bo do luu san ----------
const SO_BO := 5

func bo(i: int) -> Dictionary:
	return game.st["bo"][i] if i < game.st["bo"].size() else {}

func luu_bo(i: int) -> void:
	while game.st["bo"].size() <= i:
		game.st["bo"].append({"ten": "Bộ %d" % (game.st["bo"].size() + 1), "wear": {}})
	var w: Dictionary = game.st["wear"].duplicate()
	w.erase("an")                            # do an la do tieu hao, khong tinh vao bo
	game.st["bo"][i]["wear"] = w
	game._save()

func mac_bo(i: int) -> int:                  # tra ve so mon mac duoc; -1 la bo trong
	var b := bo(i)
	if b.is_empty() or b["wear"].is_empty() or game.arena.fighting:
		return -1
	var k := 0
	for o in b["wear"]:
		var id: String = b["wear"][o]
		if id == "" or int(game.st["items"].get(id, 0)) > 0:
			game.st["wear"][o] = id
			k += 1
	if game.st["wear"]["nhan"] != "" and game.st["wear"]["nhan"] == game.st["wear"]["nhan2"]:
		game.st["wear"]["nhan2"] = ""
	game._sum()
	game.tien.loc()
	game._update_goal()
	game._save()
	game.loe(Color("#ffe14d"))
	game.sfx("goi")
	return k

func dang_mac(i: int) -> bool:
	var b := bo(i)
	return not b.is_empty() and not b["wear"].is_empty() and b["wear"].keys().all(func(o: String) -> bool: return game.st["wear"].get(o, "") == b["wear"][o])

func bo_ke() -> void:                        # nut ngoai man hinh: sang bo ke tiep
	var tu := -1
	for i in SO_BO:
		if dang_mac(i):
			tu = i
	for j in range(1, SO_BO + 1):
		var i := (tu + j) % SO_BO
		if not bo(i).is_empty() and not bo(i)["wear"].is_empty() and i != tu:
			mac_bo(i)
			game.tu.bao("Đã đổi sang %s. Sức mạnh %d." % [bo(i)["ten"], game.pl.suc()], 3.0)
			return
	game.tu.bao("Chưa lưu bộ đồ nào khác. Mở gùi, thẻ Bộ đồ để lưu.", 3.0)

# ---------- cho deo ----------
func cho_deo(id: String) -> String:          # mon nay se vao o nao
	var o: String = game.DO.all[id]["o"]
	if o != "nhan":
		return o
	var w: Dictionary = game.st["wear"]
	if w["nhan"] == id or w["nhan"] == "":
		return "nhan" if w["nhan2"] != id else "nhan2"
	if w["nhan2"] == id or w["nhan2"] == "":
		return "nhan2"
	return "nhan" if game.tui.diem(w["nhan"]) <= game.tui.diem(w["nhan2"]) else "nhan2"      # thay chiec yeu hon

func dang_co(gid: String) -> Array:          # moi ban cua mon goc dang co trong gui
	return game.st["items"].keys().filter(func(k: String) -> bool: return game.DO.gid(k) == gid)

# ---------- roi them ----------
const HO_AN := {"go": ["rau", "nam", "tieu"], "dong": ["tieu", "nam", "thit"], "da": ["thit", "mat", "thit"], "nep": ["ca", "ca", "rau"]}

func roi(f: Dictionary, kieu: String) -> Array:      # mot con vua nga: tra ve vat lieu roi ra, xu vao thang tui
	if game.training:
		return []
	var ta: bool = f.has("ta")
	var x := 4 + r.randi() % 5 + int(game.st["stage"]) / 8
	if f["ai"] in game.arena.BOSS:
		x = 120 + 4 * int(game.st["stage"])
	elif ta:
		x *= 6
	if game.has("mattrong"):
		x = x * 3 / 2
	them_xu(x)
	var mon: Array = []
	if kieu == "":
		return mon
	if f["ai"] in game.arena.BOSS:
		mon += [{"loai": "vl", "id": "mai", "n": 3}, {"loai": "vl", "id": "dava", "n": 3}, {"loai": "vl", "id": "keo", "n": 1}, {"loai": "vl", "id": "sen", "n": 1}]
		return mon
	var h: String = game.rot.ho(f["kind"])
	if r.randf() < (0.8 if ta else 0.22):
		mon.append({"loai": "vl", "id": "sen" if r.randf() < 0.08 else HO_AN[h][r.randi() % 3], "n": 1})
	if r.randf() < (0.5 if ta else 0.06):
		mon.append({"loai": "vl", "id": "mai", "n": 1})
	if r.randf() < (0.5 if ta else 0.07):
		mon.append({"loai": "vl", "id": "dava", "n": 1})
	return mon

# do Than Thoai: chi boss san hai bac cao nhat, Lao Do va dinh Thap Chin Tang
const CO_DO := {4: 0.8, 5: 1.5, 9: 3.0}
const XUI_DO := 80
const CO_MANH := 5.0                         # hai bac cao nhat con roi le mot Manh Than Thoai (phan tram): di san lau thi chac chan du

func gieo_do(bac: int) -> String:            # "" neu khong ra
	if not CO_DO.has(bac):
		return ""
	game.st["xui_do"] = int(game.st["xui_do"]) + 1
	if r.randf() * 100.0 >= CO_DO[bac] and int(game.st["xui_do"]) < XUI_DO:
		return ""
	game.st["xui_do"] = 0
	var pool: Array = game.DO.goc.keys().filter(func(k: String) -> bool: return game.DO.goc[k]["cap"] == 5)
	var moi: Array = pool.filter(func(k: String) -> bool: return dang_co(k).is_empty())
	if not moi.is_empty():
		pool = moi
	return game.DO.gieo_he(pool[r.randi() % pool.size()], r)
