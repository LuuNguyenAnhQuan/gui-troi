extends RefCounted
# Kham da, che tao, bac vo hoc, chi duong va cac ai su tich.
var game

# ---------- da kham: nam mau nhu da va troi, moi mau ba bac ----------
const BAC_DA := ["", "Vụn", "Sáng", "Trời", "Thánh"]
const DA_MAX := 4
const GHEP := [0, 3, 3, 5]            # may vien cung mau, cung bac thi ghep len bac tren
const GHEP_LOI := [0, 0, 0, 6]       # len bac Thanh con can them Loi Than
const GHEP_CHAC := [0, 4, 5, 8]      # bo chung nay vien thi chac an, khong so vo
const CO_GHEP := [0, 75, 60, 45]     # ghep lieu: it vien hon nhung co the vo
const DU_VO := 10                    # moi lan vo, lan ghep lieu sau cua dung loai do de them
const DA := {
	"kim": {"ten": "Đá Trắng", "he": "Kim", "so": "cong", "v": [0, 4, 8, 13, 18]},
	"moc": {"ten": "Đá Xanh", "he": "Mộc", "so": "mau", "v": [0, 8, 16, 28, 40]},
	"thuy": {"ten": "Đá Lam", "he": "Thủy", "so": "khi", "v": [0, 5, 10, 18, 25]},
	"hoa": {"ten": "Đá Đỏ", "he": "Hỏa", "so": "chi", "v": [0, 3, 6, 10, 13]},
	"tho": {"ten": "Đá Vàng", "he": "Thổ", "so": "do", "v": [0, 2, 4, 7, 9]}}
const LO := [0, 1, 1, 2, 3, 3]         # so lo kham theo cap do
const DO_MAX := 60.0                # giam don khong qua muc nay
# tran cac chi so khac: qua day thi chieu khong con thoi gian cho, don nao cung chi mang
const TRAN := {"do": DO_MAX, "chi": 75.0, "toc": 60.0, "hoi": 50.0, "goi": 60.0, "khi": 200.0}

# ---------- vat lieu va cong thuc ----------
const VL := {"go": "Gỗ Tre", "dong": "Đồng Thô", "da": "Da Lông", "nep": "Thóc Nếp", "hon": "Hồn Chuyện",
	"dava": "Đá Vá", "keo": "Keo Ngũ Sắc", "mai": "Đá Mài Thiêng", "loi": "Lõi Thần", "giu": "Bùa Giữ Cấp", "may": "Bùa May Mắn", "ho": "Bùa Hộ Mệnh", "luc": "Bùa Sức Voi", "manh": "Mảnh Thần Thoại",
	"thit": "Thịt Rừng", "ca": "Cá Tươi", "rau": "Rau Rừng", "nam": "Nấm Hương", "tieu": "Tiêu Rừng", "mat": "Mật Ong", "sen": "Hạt Sen"}
const VL_CHE := ["go", "dong", "da", "nep", "hon"]      # nam thu dung o the Che tao
const TU := {"go": ["khi", "san", "gian", "blua", "matroi", "ly", "bua", "loan", "bongr", "chudong", "rechu", "gianhan", "remo", "hoabi", "hoabi2", "khilong", "laodo"], "dong": ["dalan", "dacon", "linhan", "ambinh", "quyhang", "bdao", "ke", "han", "thu5", "hontron", "congcong", "caithanh", "giatran", "loiphong", "quytrao", "thienbinh", "chotda"],
	"nep": ["nang", "chuot", "song", "tom", "truy", "vlac", "phe", "songdu", "mtroi", "thuytoc", "damuc", "magio", "dodang"]}          # con lai deu cho Da Long
const CAN := {"vu": ["dong", "go"], "ao": ["da", "go"], "bua": ["go", "dong"], "nhan": ["dong", "da"], "an": ["nep", "da"]}
const GIA := [[], [], [6, 3, 0], [12, 6, 1], [20, 10, 4]]      # chinh, phu, hon
const DOI_CAU := 8                  # so Cau Ke doi mot Hon Chuyen

# ---------- bac vo hoc ----------
const BAC := ["", "Nhập Môn", "Tinh Thông", "Thông Thần"]
const TRANG := [0, 8, 24]           # so trang bi kip de len bac sau
const DAU := [1.0, 1.0, 1.2, 1.45]  # nhan sat thuong
const RONG := [1.0, 1.0, 1.15, 1.3] # nhan tam danh
const CHO := [1.0, 1.0, 0.92, 0.85] # nhan thoi gian cho

# ---------- mon do dung de khac boss ----------
const KHAC := {
	"dua3": ["han", "Khắc Hạn Thần: đeo thì không bị Bén Lửa; ăn một miếng, Hạn Thần dịu cơn choáng 2 giây"],
	"rua4": ["ke", "Khắc Bạch Kê Tinh: nó hít hơi định gáy thì nỏ thần bắn trúng cổ, tắt tiếng"],
	"riu4": ["chan", "Khắc Chằn Tinh: nó tàng hình thì sét đánh chỉ đúng chỗ nó nấp"],
	"to4": ["dbang", "Khắc Đại Bàng Tinh: vững như thành, gió quạt không đẩy nổi"],
	"dao3b": ["", "Trừ tà: ma, bóng, âm binh hiện rõ và chịu đau gấp rưỡi"]}
const MA := ["matroi", "ambinh", "quyhang", "bdao", "blua", "vlac", "bongr", "marung"]

# ---------- ai su tich: bia chi mo cho nguoi deo dung mon ----------
const AI := {
	"da3": {"ten": "Khe Trời Nứt", "room": "nui", "pos": Vector2(164, 108), "min": 8,
		"khac": "Trời nứt một khe, đá năm màu mới hàn được.",
		"luat": "Đi tới chỗ sáng, đặt từng viên đá. Hơi nóng lọt qua khe thành quái.", "phep": "Chuỗi đá che đòn cho Khôi từng đợt",
		"xong": "Khe trời khép lại. Người vá trời lần trước cũng từng đứng đúng chỗ này."},
	"dui4": {"ten": "Trống Gọi Làng", "room": "rung", "pos": Vector2(620, 444), "min": 8,
		"khac": "Trống nằm đây mà dùi thì mất. Ai có dùi, gõ lên cho làng nghe.",
		"luat": "Giữ mặt trống qua ba đợt thú dữ.", "phep": "Mỗi hồi trống làm cả bầy choáng",
		"xong": "Trống ngân qua bảy ngọn đồi. Dưới làng có tiếng đáp lại."},
	"kho4": {"ten": "Cầu Mây", "room": "troi", "pos": Vector2(404, 284), "min": 8,
		"khac": "Mây không đỡ chân người. Mây chỉ đỡ chân hạc.",
		"luat": "Bước qua sáu cụm mây sáng. Chim dữ chặn đường.", "phep": "Cánh hạc nhấc Khôi khỏi đòn đánh trong giây lát",
		"xong": "Đứng trên mây nhìn xuống, thấy chín chỗ trời thủng. Đã vá được mấy chỗ rồi."},
	"gay4": {"ten": "Đường Giặc Ân", "room": "lang", "pos": Vector2(860, 236), "min": 12,
		"khac": "Roi sắt gãy ở đây. Người ấy nhổ tre bên đường mà đánh tiếp.",
		"luat": "Tàn quân Ân quay lại, có tướng dẫn đầu.", "phep": "Tre đằng ngà quất vỡ khiên cả đám",
		"xong": "Đường làng lại yên. Bụi tre bên đường vẫn vàng như lúc ngựa sắt đi qua."},
	"dao4": {"ten": "Hồ Trả Gươm", "room": "dam", "pos": Vector2(540, 220), "min": 13,
		"khac": "Gươm mượn dưới nước thì việc xong phải trả về nước.",
		"luat": "Thuồng Luồng Chúa rình cướp gươm. Đánh lui nó.", "phep": "Gươm quét một vòng nước quanh hồ",
		"xong": "Mặt hồ sáng xanh. Rùa Vàng ngoi lên, gật đầu, cho Khôi mượn mảnh gươm thêm một mùa."},
	"ao4": {"ten": "Dấu Lông Ngỗng", "room": "loa", "pos": Vector2(788, 300), "min": 16,
		"khac": "Rắc lông làm dấu cho người thương. Kẻ thù cũng đọc được dấu ấy.",
		"luat": "Ba bóng truy binh đuổi theo. Nhặt lại tám chiếc lông, đừng đánh.", "phep": "Lông ngỗng tung lên làm bóng đuổi lạc hướng",
		"xong": "Không còn chiếc lông nào trên đường. Lần này không ai lần theo được nàng."},
	"ngoc4": {"ten": "Giếng Trọng Thủy", "room": "loa", "pos": Vector2(380, 172), "min": 16,
		"khac": "Ngọc rửa nước giếng này thì sáng. Người soi giếng này thì buồn.",
		"luat": "Giữ miệng giếng khỏi lũ ma kéo tới lúc nửa đêm.", "phep": "Ngọc sáng lên, đốt lũ ma và làm giếng trong lại",
		"xong": "Nước giếng trong veo. Có tiếng người thở ra rất nhẹ, như vừa được tha."},
	"lac3": {"ten": "Bãi Chim Lạc", "room": "doi", "pos": Vector2(852, 84), "min": 16,
		"khac": "Đàn chim trên mặt trống bay ngược chiều kim đồng hồ. Ai giữ lông thì gọi được đàn.",
		"luat": "Chim Sắt cướp bãi. Gọi đàn Lạc về đánh.", "phep": "Đàn chim Lạc sà xuống mổ ba con gần nhất",
		"xong": "Đàn chim lượn một vòng rồi bay về phía mặt trời."},
	"nieu4": {"ten": "Mười Tám Nước", "room": "xom", "pos": Vector2(556, 644), "min": 22,
		"khac": "Quân mười tám nước kéo tới đòi đánh. Người ấy chỉ bê ra một niêu cơm.",
		"luat": "Quân kéo tới năm đợt. Đánh cho mệt rồi mời ăn.", "phep": "Con nào dưới nửa máu được ăn no thì bỏ về",
		"xong": "Ăn mãi không hết. Mười tám nước lạy tạ, xếp giáo lại rồi về."},
	"dao4b": {"ten": "Động Đào Nguyên", "room": "hang", "pos": Vector2(500, 348), "min": 22,
		"khac": "Ở đây một ngày, dưới kia một đời. Cầm đào vào thì nhớ đường ra.",
		"luat": "Quỷ Hang canh cửa động, chúa của chúng ở đợt cuối.", "phep": "Hương đào hồi máu cho Khôi",
		"xong": "Hoa đào rụng đầy lối đi. Khôi quay ra, may sao ngoài kia vẫn là hôm nay."}}

var drops: Array = []               # vat vua nhat, ve o hud
var dan := ""                       # dang chi duong: "" | "chinh" | "ban:<id>" | "ai:<mon>"
var _line: PackedVector2Array = []
var _line_t := -1.0
var _grid := AStarGrid2D.new()
var _grid_room := ""

static func fresh() -> Dictionary:
	return {"da": {}, "kham": {}, "vl": {}, "trang": {}, "bac": {}, "ai": [], "cau_doi": 0}

func bac(m: String) -> int:
	return clampi(int(game.st["bac"].get(m, 1)), 1, 3)

func deo(id: String) -> bool:
	return game.st["wear"].values().any(func(x: String) -> bool: return x == id or game.DO.gid(x) == id)

func n(kho: String, id: String) -> int:
	return int(game.st[kho].get(id, 0))

func add(kho: String, id: String, k: int, show := true) -> void:
	game.st[kho][id] = n(kho, id) + k
	if game.st[kho][id] <= 0:
		game.st[kho].erase(id)
	if k > 0 and kho == "vl":
		game.pl.cong("nhat", k, id)
	game.tien.ghi(kho, id, k)
	if k > 0 and show:
		bao(kho, id, k)

func bao(kho: String, id: String, k: int) -> void:      # dong "+2 Go Tre" o canh phai
	var ten := ten_cua(kho, id)
	for d in drops:
		if d["ten"] == ten:
			d["n"] += k
			d["t"] = 4.5
			return
	drops.append({"icon": hinh(kho, id), "ten": ten, "n": k, "t": 4.5})
	if drops.size() > 5:
		drops.pop_front()

func ten_cua(kho: String, id: String) -> String:
	match kho:
		"da": return "%s %s" % [DA[id.left(-1)]["ten"], BAC_DA[int(id.right(1))]]
		"vl": return VL[id]
	return "Trang bí kíp %s" % game.VO.MON[id]["ten"]

func hinh(kho: String, id: String) -> String:
	return {"da": "da_", "vl": "vl_", "trang": "trang_"}[kho] + id

func loi_da(id: String) -> String:
	var d: Dictionary = DA[id.left(-1)]
	return game.DO.CHI_SO[d["so"]] % d["v"][int(id.right(1))]

# ---------- cong vao chi so ----------
func cong_vao(gear: Dictionary) -> void:
	var mau := {}
	for o in game.DO.O:
		for s in game.st["kham"].get(game.st["wear"][o], []):
			var d: Dictionary = DA[String(s).left(-1)]
			gear[d["so"]] = gear.get(d["so"], 0.0) + float(d["v"][int(String(s).right(1))])
			mau[d["he"]] = true
	if mau.size() == 5:
		gear["cong"] = gear.get("cong", 0.0) + 8.0
		gear["mau"] = gear.get("mau", 0.0) + 15.0
	var k: int = game.st["ai"].size()
	if k > 0:
		gear["cong"] = gear.get("cong", 0.0) + 2.0 * k
		gear["mau"] = gear.get("mau", 0.0) + 4.0 * k
	gear["do"] = minf(gear.get("do", 0.0), DO_MAX)

func chan_tran(gear: Dictionary) -> void:      # goi sau khi cong het moi nguon
	for k in TRAN:
		if gear.has(k):
			gear[k] = minf(gear[k], TRAN[k])

func du_mau() -> int:
	var mau := {}
	for o in game.DO.O:
		for s in game.st["kham"].get(game.st["wear"][o], []):
			mau[String(s).left(-1)] = true
	return mau.size()

# ---------- kham, go, ghep ----------
# tra ve "" neu duoc, khong thi la ly do
func sao_khong(id: String, s: String) -> String:
	if s == "" or n("da", s) < 1:
		return "Chọn một viên đá đang có"
	if game.DO.all[id]["o"] == "an":
		return "Đồ ăn là đồ tiêu hao, không khảm được"
	var lo: Array = game.st["kham"].get(id, [])
	if lo.size() >= LO[game.DO.all[id]["cap"]]:
		return "Hết lỗ, gỡ bớt một viên trước"
	if lo.any(func(x: String) -> bool: return x.left(-1) == s.left(-1)):
		return "Món này đã có đá cùng màu"
	return ""

func kham(id: String, s: String) -> bool:
	if game.arena.fighting or int(game.st["items"].get(id, 0)) < 1 or sao_khong(id, s) != "":
		return false
	add("da", s, -1)
	if not game.st["kham"].has(id):
		game.st["kham"][id] = []
	game.st["kham"][id].append(s)
	_xong("goi")
	return true

func go(id: String, i: int) -> void:
	var lo: Array = game.st["kham"].get(id, [])
	if game.arena.fighting or i >= lo.size():
		return
	add("da", lo[i], 1, false)
	lo.remove_at(i)
	if lo.is_empty():
		game.st["kham"].erase(id)
	_xong("ne")

func ghep_duoc(s: String, chac := false) -> int:       # ghep duoc may vien bac tren
	var b := int(s.right(1))
	if b < 1 or b >= DA_MAX:
		return 0
	var k: int = n("da", s) / (GHEP_CHAC if chac else GHEP)[b]
	return k if GHEP_LOI[b] == 0 else mini(k, n("vl", "loi") / GHEP_LOI[b])

func co_ghep(s: String) -> int:
	return mini(100, CO_GHEP[int(s.right(1))] + DU_VO * int(game.st["nung"].get(s, 0)))

func ghep_loi(s: String) -> String:     # noi hai cach ghep
	var b := int(s.right(1))
	return "Ghép liều %d viên: %d%% được, hỏng thì vỡ còn một viên.\nGhép chắc %d viên: luôn được.%s" % [GHEP[b], co_ghep(s), GHEP_CHAC[b], "\nCách nào cũng cần %d Lõi Thần, vỡ thì mất một nửa." % GHEP_LOI[b] if GHEP_LOI[b] > 0 else ""]

# "" = khong ghep duoc, "vo" = da vo, con lai la vien moi
func ghep(s: String, chac := false, ep := -1.0) -> String:
	var b := int(s.right(1))
	if game.arena.fighting or ghep_duoc(s, chac) < 1:
		return ""
	if not chac and (ep if ep >= 0.0 else game.kho.r.randf() * 100.0) >= co_ghep(s):
		add("da", s, 1 - GHEP[b])
		if GHEP_LOI[b] > 0:
			add("vl", "loi", -GHEP_LOI[b] / 2)
		game.st["nung"][s] = int(game.st["nung"].get(s, 0)) + 1
		_xong("do")
		return "vo"
	add("da", s, -(GHEP_CHAC if chac else GHEP)[b])
	if GHEP_LOI[b] > 0:
		add("vl", "loi", -GHEP_LOI[b])
	if not chac:
		game.st["nung"].erase(s)
	var to := s.left(-1) + str(b + 1)
	add("da", to, 1)
	_xong("goi")
	return to

func _xong(tieng: String) -> void:
	game.loe(Color("#ffe14d"))
	game._sum()
	game.sfx(tieng)
	game._save()

# bot mot mon trong gui; het mon thi da kham tren no tro ve gui
func bot(id: String) -> void:
	var it: Dictionary = game.st["items"]
	it[id] = int(it[id]) - 1
	if it[id] > 0:
		return
	it.erase(id)
	game.st["dap"].erase(id)
	for k in ["hut", "nut", "khac"]:
		game.st[k].erase(id)
	for s in game.st["kham"].get(id, []):
		add("da", s, 1, false)
	game.st["kham"].erase(id)

# ---------- che tao ----------
func gia(id: String) -> Array:          # [[vat lieu, can], ...]
	var d: Dictionary = game.DO.all[id]
	var g: Array = GIA[d["cap"]]
	var c: Array = CAN[d["o"]]
	var out: Array = [[c[0], g[0]], [c[1], g[1]]]
	if g[2] > 0:
		out.append(["hon", g[2]])
	return out

# do Than can them mot mon Quy cung o, khong lay mon dang deo
func phoi(id: String) -> String:
	var d: Dictionary = game.DO.all[id]
	for x in game.spare(3):
		if game.DO.all[x]["o"] == d["o"]:
			return x
	return ""

func du(id: String) -> bool:
	return gia(id).all(func(x: Array) -> bool: return n("vl", x[0]) >= x[1]) and (game.DO.all[id]["cap"] < 4 or phoi(id) != "")

func che(id: String) -> bool:
	if game.arena.fighting or game.DO.all[id]["cap"] < 2 or game.DO.all[id]["cap"] > 4 or game.DO.all[id]["o"] == "an" or not du(id):
		return false
	if game.DO.all[id]["cap"] == 4:
		bot(phoi(id))
	for x in gia(id):
		add("vl", x[0], -x[1])
	game.give(id)
	return true

func cau_con() -> int:
	return int(game.st["cau"]) - int(game.st["cau_doi"])

func doi_cau() -> bool:
	if cau_con() < DOI_CAU:
		return false
	game.st["cau_doi"] = int(game.st["cau_doi"]) + DOI_CAU
	add("vl", "hon", 1)
	_xong("goi")
	return true

# ---------- vat roi sau tran: ban tinh o rot.gd ----------
func thu(waves: Array, kieu: String) -> void:      # kieu: bay | truyen | boss; cong thang vao gui, khong roi ra dat
	for p in game.rot.tinh(waves, kieu, false):
		for x in p["mon"]:
			add(x["loai"], x["id"], x["n"])
	nhac()
	game._save()

func trang(k: int) -> void:
	var x: Dictionary = game.rot.trang(k)
	if not x.is_empty():
		add("trang", x["id"], k)

# nhac mot lan cho moi thu moi co
func nhac() -> void:
	if game.cr.nhac():
		return
	for x in [["n_da", not game.st["da"].is_empty(), "Có đá khảm! Mở gùi (Tab), chọn Khảm đá."], ["n_bac", len_duoc(game.st["mon"]), "Đủ bí kíp rồi! Bấm V để nâng bậc võ."],
		["n_che", game.DO.goc.keys().any(func(i: String) -> bool: return game.DO.all[i]["cap"] == 2 and game.DO.all[i]["o"] != "an" and du(i)), "Đủ vật liệu chế đồ! Mở gùi (Tab), chọn Chế tạo."]]:
		if x[1] and not game.st["biet"].has(x[0]):
			game.st["biet"].append(x[0])
			game.notice = [x[2], 7.0]
			return

# ---------- nang bac vo ----------
func len_duoc(m: String) -> bool:
	return m != "" and game.st["vo"].has(m) and bac(m) < 3 and n("trang", m) >= TRANG[bac(m)]

func len_bac(m: String) -> bool:
	if game.arena.fighting or not len_duoc(m):
		return false
	add("trang", m, -TRANG[bac(m)])
	game.st["bac"][m] = bac(m) + 1
	_xong("goi")
	return true

# chieu da nhan theo bac
func chieu(m: String, i: int) -> Dictionary:
	var b := bac(m)
	var s: Dictionary = game.VO.MON[m]["sk"][i]
	if b == 1:
		return s
	s = s.duplicate()
	s["bac"] = b
	s["dmg"] = s.get("dmg", 0.0) * DAU[b]
	for k in ["r", "boom", "w"]:
		if s.has(k):
			s[k] *= RONG[b]
	if s.has("heal"):
		s["heal"] = roundf(s["heal"] * DAU[b])
	if s.has("cd"):
		s["cd"] *= CHO[b]
	return s

# ---------- chi duong ----------
func co_mon(k: String) -> bool:      # co mon goc nay, ke ca ban co he
	return not game.kho.dang_co(k).is_empty()

func co(id: String) -> bool:
	return game.st["party"].has(id) or game.st["call"].has(id)

func o_dau(id: String) -> String:
	for r in game.maps:
		if game.maps[r]["spots"].has(id) and game.LOOK.has(id):
			return r
	return ""

func dich(gi := "chinh") -> Array:      # [vung, vat] hoac []
	if gi.begins_with("vung:"):          # chon tren ban do
		return [gi.substr(5), "vung"]
	if gi.begins_with("ban:"):
		return [] if co(gi.substr(4)) else [o_dau(gi.substr(4)), gi.substr(4)]
	if gi.begins_with("cr:"):
		return game.cr.dich(gi.substr(3))
	if gi.begins_with("ai:"):
		return [AI[gi.substr(3)]["room"], "ai_" + gi.substr(3)]
	if gi.begins_with("san:"):
		var i := int(gi.substr(4))
		return [game.st["san"][i]["vung"], "bay"] if i < game.st["san"].size() else []
	if gi == "":
		return []
	match int(game.st["stage"]):
		0, 3: return ["nui", "ba"]
		1: return ["nui", "suoi"]
		2: return ["nui", "manh"]
		4, 5: return ["dong", "coc"]
		6: return ["dong", _gan("dong", game.HELPERS.filter(func(k: String) -> bool: return not co(k)))]
		7: return ["troi", "troi"]
		8, 10: return ["lang", "me"]
		9: return ["lang", _gan("lang", ["com1", "com2", "com3", "com4", "com5"].filter(func(k: String) -> bool: return not game.st["com"].has(k)))]
		11: return ["lang", "xe"]
		12: return ["dam", "son"]
		13: return ["dao", "tiem"]
		14: return ["loa", "vua"]
		15: return ["loa", "my"]
		16: return ["doi", "so"]
		17: return ["xom", "tam"]
		18, 22: return ["xom", "lythong"]
		19: return ["goc", "sanh"]
		20: return ["goc", "mieu"]
		21: return ["hang", "sanh"]
		23: return ["duong", "hanh"]
		24: return ["songto", "tolich"]
		25: return ["dongco", "thandc"]
		26: return ["duong", "phuc"]
		27: return ["muong", "thuta"]
		28: return ["sapden", "damsan"]
		29: return ["aobaom", "om"]
		30: return ["chudong", "dit"]
		31: return ["chudong", "trai"]
		32: return ["congmay", "nuoa"]
		33: return ["dongnang", "khoaphu"]
		34: return ["bienbac", "tinhve"]
		35: return ["batchu", "daivu"]
		36: return ["batchu", "congc"]
		37: return ["benngan", "nguulang"]
		38: return ["chanthanh", "manhkh"]
		39: return ["bentrang", "banha"]
		40: return ["tayho", "bachxa"]
		41: return ["tayho", "thap"]
		42: return ["chuadem", "thien"]
		43: return ["truongthi", "chungquy"]
		44: return ["nuilao", "vuongthat"]
		45: return ["trangvuong", "vuongsinh"]
		46: return ["trangvuong", "hoabi"]
		47: return ["benden", "mato"]
		48: return ["damsen", "natra"]
		49: return ["nuida", "ngokhong"]
		50: return ["vuondao", "vuongmau"]
		51: return ["vuondao", "dongtan"]
		52: return ["dinhvo", "laodo"]
	var con: Array = game.left_side()
	return [o_dau(con[0]), con[0]] if not con.is_empty() else []

func _gan(r: String, ids: Array) -> String:
	if ids.is_empty():
		return ""
	if game.room == r:
		ids.sort_custom(func(a: String, b: String) -> bool: return cho(r, a).distance_to(game.arena.hero["pos"]) < cho(r, b).distance_to(game.arena.hero["pos"]))
	return ids[0]

func cho(r: String, id: String) -> Vector2:
	if id.begins_with("cr_") or id.begins_with("crv_"):
		return game.cr.cho_vat(id)
	if id.begins_with("ai_"):
		return AI[id.substr(3)]["pos"]
	if id == "bay":                      # bay quai gan nhat trong vung
		var gan := Vector2.INF
		for p in (game.packs if r == game.room else []):
			var q := Vector2(p["pos"][0], p["pos"][1])
			if int(game.st["stage"]) >= int(p.get("min", 0)) and (gan == Vector2.INF or q.distance_to(game.arena.hero["pos"]) < gan.distance_to(game.arena.hero["pos"])):
				gan = q
		return gan
	if id == "vung":
		return Vector2(game.maps[r]["start"][0], game.maps[r]["start"][1])
	if not game.maps[r]["spots"].has(id):
		return Vector2.INF
	var p: Array = game.maps[r]["spots"][id]
	return Vector2(p[0], p[1])

func ten_dich(d: Array) -> String:
	if d[1].begins_with("cr_") or d[1].begins_with("crv_"):
		return game.cr.ten_vat(d[1])
	if d[1] == "bay":
		return "bãi săn"
	if d[1] == "vung":
		return game.maps[d[0]]["name"]
	return AI[d[1].substr(3)]["ten"] if d[1].begins_with("ai_") else game.LOOK[d[1]][0]

# cac vung phai di qua, tinh ca vung dang dung
func qua(r: String) -> Array:
	var q: Array = [[game.room]]
	var vis := {game.room: true}
	while not q.is_empty():
		var c: Array = q.pop_front()
		if c[-1] == r:
			return c
		for x in game.maps[c[-1]]["exits"]:
			if not vis.has(x["to"]):
				vis[x["to"]] = true
				q.append(c + [x["to"]])
	return []

func bat(gi: String) -> void:
	dan = "" if dan == gi else gi
	_line_t = -1.0
	var d := dich(dan)
	if d.is_empty():
		dan = ""
		return
	var w := qua(d[0]).map(func(r: String) -> String: return game.maps[r]["name"])
	game.notice = ["Theo vệt sáng tới %s%s." % [ten_dich(d), "" if w.size() < 2 else ". Đường đi: " + " → ".join(w)], 6.0]

func _luoi() -> void:
	_grid_room = game.room
	var g: Array = game.maps[game.room]["solid"]
	_grid = AStarGrid2D.new()
	_grid.region = Rect2i(0, 0, g[0].length(), g.size())
	_grid.cell_size = Vector2(8, 8)
	_grid.offset = Vector2(4, 1)
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()
	_bay_cu.clear()
	for y in g.size():
		for x in g[0].length():
			if g[y][x] == "1":
				_grid.set_point_solid(Vector2i(x, y))
			else:
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var q: Vector2i = Vector2i(x, y) + d
					if not _grid.region.has_point(q) or g[q.y][q.x] == "1":
						_grid.set_point_weight_scale(Vector2i(x, y), 3.0)     # dung di sat tuong
	for q in game.arena.cols:
		for i in range(-1, 2):
			for j in range(-1, 2):
				var o := Vector2i((int(q.x) >> 3) + i, (int(q.y + 7.0) >> 3) + j)
				if _grid.region.has_point(o):
					_grid.set_point_solid(o)

# di vong qua cac bay quai dang dung giua duong
var _bay_cu := {}
func _ne_bay(tranh: bool) -> void:
	for o in _bay_cu:
		_grid.set_point_weight_scale(o, _bay_cu[o])
	_bay_cu.clear()
	if not tranh:
		return
	for p in game.packs:
		if int(game.st["stage"]) < int(p.get("min", 0)):
			continue
		var c := Vector2i(int(p["pos"][0]) >> 3, int(p["pos"][1] + 7.0) >> 3)
		for i in range(-9, 10):
			for j in range(-9, 10):
				var o := c + Vector2i(i, j)
				if i * i + j * j <= 82 and _grid.region.has_point(o) and not _bay_cu.has(o):
					_bay_cu[o] = _grid.get_point_weight_scale(o)
					_grid.set_point_weight_scale(o, 14.0)

func tim_duong(tu: Vector2, to: Vector2, tranh: bool) -> PackedVector2Array:
	if _grid_room != game.room:
		_luoi()
	_ne_bay(tranh)
	return _grid.get_point_path(_o(tu), _o(to), true)

func _o(p: Vector2) -> Vector2i:
	var hi := _grid.region.size - Vector2i.ONE
	var c := Vector2i(int(p.x) >> 3, int(p.y + 7.0) >> 3).clamp(Vector2i.ZERO, hi)
	for r in 7:
		for i in range(-r, r + 1):
			for j in range(-r, r + 1):
				var q := (c + Vector2i(i, j)).clamp(Vector2i.ZERO, hi)
				if maxi(absi(i), absi(j)) == r and not _grid.is_point_solid(q):
					return q
	return c

# diem can di toi trong vung dang dung: nguoi can gap, hoac loi ra dung huong
func dich_day() -> Vector2:
	var d := dich(dan)
	if d.is_empty() or d[0] == "":
		return Vector2.INF
	if d[0] == game.room:
		return cho(d[0], d[1])
	var w := qua(d[0])
	if w.size() < 2:
		return Vector2.INF
	for x in game.maps[game.room]["exits"]:
		if x["to"] == w[1]:
			var q: Array = x["rect"]
			return Vector2(q[0] + q[2] / 2.0, q[1] + q[3] / 2.0)
	return Vector2.INF

func duong() -> PackedVector2Array:
	if dan == "" or game.room == "":
		return PackedVector2Array()
	if game.clock < _line_t and _grid_room == game.room:
		return _line
	_line_t = game.clock + 0.3
	if _grid_room != game.room:
		_luoi()
	var to := dich_day()
	_line = PackedVector2Array()
	if to != Vector2.INF:
		_line = tim_duong(game.arena.hero["pos"], to, true)
	elif dich(dan).is_empty():
		dan = ""
	return _line

# vet buoc chan sang tren dat
func ve_duong(c: CanvasItem) -> void:
	if game.arena.fighting or game.training or dan == "":
		return
	var w := duong()
	if w.size() < 2:
		return
	var con := 22.0 - fmod(game.clock * 26.0, 16.0)
	var xa := 0.0
	var trai := 1.0
	for i in range(1, w.size()):
		var a := w[i - 1]
		var l := a.distance_to(w[i])
		while con <= l:
			var p := a.lerp(w[i], con / l)
			var d := (w[i] - a).normalized()
			var al := clampf(1.0 - (xa + con - 120.0) / 260.0, 0.0, 1.0)
			if al > 0.0:
				var q := p + d.orthogonal() * 3.0 * trai + Vector2(0, 7)
				c.draw_circle(q, 4.2, Color(0.12, 0.1, 0.15, 0.45 * al))
				c.draw_circle(q, 3.0, Color(1, 0.84, 0.35, 0.95 * al))
				c.draw_circle(q - d, 1.3, Color(1, 1, 0.85, al))
			trai = -trai
			con += 16.0
		con -= l
		xa += l
	var end := dich_day()
	if end == Vector2.INF:
		return
	for i in 2:
		c.draw_arc(end, 13.0 + fmod(game.clock * 14.0 + i * 8.0, 16.0), 0, TAU, 28, Color(1, 0.84, 0.35, 1.0 - fmod(game.clock * 14.0 + i * 8.0, 16.0) / 16.0), 2.0)

# mui ten nho quay quanh Khoi, chi huong di
func ve_mui(c: CanvasItem) -> void:
	if game.arena.fighting or game.training or dan == "" or _line.size() < 4:
		return
	var h: Vector2 = game.arena.hero["pos"]
	var to := _line[mini(7, _line.size() - 1)] - h
	if to.length() < 12.0:
		return
	var d := to.normalized()
	var p := h + d * (25.0 + sin(game.clock * 6.0) * 2.0)
	var pts := PackedVector2Array([p + d * 9.0, p + d.orthogonal() * 6.0 - d * 4.0, p - d * 1.0, p - d.orthogonal() * 6.0 - d * 4.0])
	c.draw_colored_polygon(pts, Color("#ffd23f"))
	pts.append(pts[0])
	c.draw_polyline(pts, Color("#1d1a26"), 1.5)

# ---------- ai su tich ----------
func bay_bia() -> void:                 # goi trong enter()
	for k in AI:
		if AI[k]["room"] == game.room and int(game.st["stage"]) >= AI[k]["min"]:
			game._thing("ai_" + k, AI[k]["ten"], AI[k]["pos"], "bia_xong" if game.st["ai"].has(k) else ("bia_sang" if int(game.st["items"].get(k, 0)) > 0 else "bia"))

func _tran(k: String) -> Array:         # [dot quai, nhiem vu]
	var p: Vector2 = AI[k]["pos"]
	var j := {"pos": p, "phep": k, "ten": AI[k]["ten"]}
	match k:
		"da3":
			j.merge({"kind": "long", "done": 0, "pts": _diem(p, [Vector2(-70, 20), Vector2(60, 40), Vector2(90, -20), Vector2(0, 70), Vector2(-20, -20)]), "hinhs": ["da_kim2", "da_moc2", "da_thuy2", "da_hoa2", "da_tho2"],
				"loi": ["Viên trắng!", "Viên xanh!", "Viên lam!", "Viên đỏ!", "Viên vàng!"], "dot": [["nang", "nang"], ["qua", "nang"], ["nang", "nang", "nang"], ["qua", "qua"], ["nang", "qua", "nang", "nang"]]})
			return [[["nang", "nang"]], j]
		"dui4":
			j.merge({"kind": "giu", "hinh": "bia_sang", "hp": 180.0, "max": 180.0, "tuong": "ho", "ten_tuong": "Ông Ba Mươi"})
			return [[["khi", "khi", "ran"], ["ho", "khi", "khi"], ["ran", "khi"]], j]
		"kho4":
			j.merge({"kind": "long", "done": 0, "pts": _diem(p, [Vector2(-60, 30), Vector2(-120, -10), Vector2(-60, -60), Vector2(20, -50), Vector2(60, 20), Vector2(0, 60)]), "hinhs": ["hu_canhhac", "hu_canhhac", "hu_canhhac", "hu_canhhac", "hu_canhhac", "hu_canhhac"],
				"loi": ["Một bước!", "Hai bước!", "Ba bước!", "Bốn bước!", "Năm bước!", "Tới rồi!"], "dot": [["haiau"], ["haiau", "haiau"], ["qua", "haiau"], ["haiau", "haiau", "haiau"], ["qua", "qua"], ["haiau", "haiau", "qua"]]})
			return [[["haiau", "haiau"]], j]
		"gay4":
			j.merge({"tuong": "linhan", "ten_tuong": "Tướng Ân"})
			return [[["linhan", "linhan"], ["linhan", "linhan", "linhan"], ["linhan", "linhan"]], j]
		"dao4":
			j.merge({"tuong": "luong", "ten_tuong": "Thuồng Luồng Chúa"})
			return [[["song", "song", "tom"], ["tom", "luong", "song"], ["song", "song"]], j]
		"ao4":
			j.merge({"kind": "long", "done": 0, "pts": _diem(p, [Vector2(-80, 0), Vector2(120, 10), Vector2(-40, 70), Vector2(60, -40), Vector2(-130, 60), Vector2(50, 50), Vector2(-110, -40), Vector2(130, 60)])})
			return [[["truy", "truy", "truy"]], j]
		"ngoc4":
			j.merge({"kind": "giu", "hinh": "gieng", "hp": 180.0, "max": 180.0, "tuong": "ambinh", "ten_tuong": "Âm Tướng"})
			return [[["matroi", "matroi", "ambinh"], ["ambinh", "ambinh", "matroi"], ["matroi", "ambinh"]], j]
		"lac3":
			j.merge({"tuong": "haiau", "ten_tuong": "Chim Sắt"})
			return [[["haiau", "haiau", "haiau"], ["qua", "haiau", "haiau"], ["haiau", "qua"]], j]
		"nieu4":
			j.merge({"tuong": "gian", "ten_tuong": "Tướng Mười Tám Nước"})
			return [[["linhan", "gian", "gian"], ["gian", "gian", "gian", "linhan"], ["san", "san", "linhan"], ["linhan", "linhan", "gian", "gian"], ["linhan", "gian"]], j]
	j.merge({"tuong": "quyhang", "ten_tuong": "Chúa Quỷ Hang"})
	return [[["quyhang", "quyhang"], ["quyhang", "ran", "ran"], ["quyhang", "quyhang", "ran"], ["quyhang"]], j]

# keo cac diem ve cho di duoc quanh bia
func _diem(p: Vector2, off: Array) -> Array:
	if _grid_room != game.room:
		_luoi()
	var home := _o(p)
	var full: Rect2 = game.arena.ROOM
	var box := Rect2(game._cam_at(p) + Vector2(30, 50), Vector2(420, 190)).intersection(full.grow(-14))
	var khung := Rect2(game._cam_at(p) + Vector2(16, 38), Vector2(448, 210))      # ca duong di cung phai nam trong khung tran
	return off.map(func(v: Vector2) -> Vector2:
		for xoay in [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6, 2.3, -2.3, PI]:
			for k in [1.0, 0.8, 0.6]:
				var q := _o((p + v.rotated(xoay) * k).clamp(box.position, box.end))
				var w := _grid.get_point_path(home, q)
				if w.size() > 3 and Array(w).all(func(x: Vector2) -> bool: return khung.has_point(x)):
					return w[-1]
		return p)

func vao_ai(k: String) -> void:
	var a: Dictionary = AI[k]
	var d: Dictionary = game.DO.all[k]
	await game.noi("", "Chữ khắc trên bia: “%s”" % a["khac"])
	if not co_mon(k):
		await game.noi("", "Bia chỉ mở cho người đeo %s (đồ %s). Đánh quái, mở rương thì có thể gặp, hoặc vào gùi chọn Chế tạo." % [d["ten"], game.DO.CAP[d["cap"]]])
		return
	if not deo(k):
		if await game.choose(["Đeo %s." % d["ten"], "Để sau."]) == 1:
			return
		game.wear(game.kho.dang_co(k)[0])
	await game.noi("", "%s rung lên, chữ trên bia sáng dần. %s" % [d["ten"], a["luat"]])
	if await game.choose(["Vào ải.", "Để sau."]) == 1:
		return
	var lan_dau: bool = not game.st["ai"].has(k)
	var t := _tran(k)
	if not await game.fight(t[0], t[1]):
		return
	await game.noi("", a["xong"])
	if lan_dau:
		game.st["ai"].append(k)
		add("vl", "hon", 3)
		add("da", DA.keys().pick_random() + "3", 1)
		trang(6)
		game._sum()
		await game.noi("", "Khắc thêm một dấu tích vào gùi (%d/%d): sát thương +2%%, máu +4, giữ mãi." % [game.st["ai"].size(), AI.size()])
	else:
		add("vl", "hon", 1)
	game._save()
	game.enter(game.room, game.arena.hero["pos"])

func tich(id: String) -> String:        # dong "cong dung theo su tich" trong gui
	id = game.DO.gid(id)
	if KHAC.has(id):
		return KHAC[id][1]
	if AI.has(id):
		return "Mở ải %s ở %s. Trong ải: %s" % [AI[id]["ten"], game.maps[AI[id]["room"]]["name"], AI[id]["phep"].left(1).to_lower() + AI[id]["phep"].substr(1)]
	return ""

# ---------- giao dien: the kham va the che nam trong tui.gd ----------
func bang_kham(id: String, s: String) -> void:
	game.tui.xem_kham(id, s)

func bang_che(id: String) -> void:
	game.tui.xem_che(id)

func _trong() -> VBoxContainer:
	var v: VBoxContainer = game.overlay.get_child(0)
	for c in v.get_children():
		v.remove_child(c)
		c.queue_free()
	return v

# bang nhiem vu: moi viec mot nut chi duong
func mo_viec() -> void:
	if game.overlay != null:
		game._close_overlay()
		return
	if game.busy or game.dlg.visible or game.room == "" or game.arena.fighting:
		return
	game._window()
	bang_viec()

func bang_viec() -> void:
	if game.overlay == null:
		return
	var v := _trong()
	game.gdn.dau(v, "Nhiệm vụ", "N", [game._label(game.nv.ten_vao("Bấm Chạy tới là Khôi tự chạy đến nơi."), 9)])
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(448, 208)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var l := VBoxContainer.new()
	sc.add_child(l)
	l.add_child(game._label("Việc chính" if game.pl.bat() else "Cốt truyện", 10, Color("#ffd86a")))
	_viec(l, "chinh", game.goal.trim_prefix("Mục tiêu: "), "")
	game.cr.bang(l)
	if game.pl.bat():
		game.pl.bang(l)
	var ban: Array = game.left_side().filter(func(k: String) -> bool: return game._show(k, game.st["stage"]) and game.st["seen"].has(o_dau(k)))
	if not ban.is_empty():
		l.add_child(game._label("Bạn chưa rủ", 10, Color("#8fe08f")))
		for k in ban:
			_viec(l, "ban:" + k, "Rủ %s" % game.LOOK[k][0], "")
	var ai: Array = AI.keys().filter(func(k: String) -> bool: return int(game.st["stage"]) >= AI[k]["min"] and game.st["seen"].has(AI[k]["room"]))
	if not ai.is_empty():
		l.add_child(game._label("Ải sự tích: đã khắc %d/%d dấu tích" % [game.st["ai"].size(), AI.size()], 10, Color("#c58bff")))
		for k in ai:
			var co_do: bool = co_mon(k)
			_viec(l, "ai:" + k, ("✓ " if game.st["ai"].has(k) else "") + AI[k]["ten"], "cần %s%s" % [game.DO.all[k]["ten"], " (đã có)" if co_do else " (chưa có)"])
	l.add_child(game._label("Đồ khắc boss", 10, Color("#ff9a7a")))
	for k in KHAC:
		var co_do: bool = co_mon(k)
		var x: Label = game._wrap("%s%s. %s." % [game.DO.all[k]["ten"], " (đã có)" if co_do else "", KHAC[k][1]], game.DO.MAU[game.DO.all[k]["cap"]] if co_do else Color("#9a94a4"))
		x.custom_minimum_size.x = 430
		l.add_child(x)

func _viec(l: VBoxContainer, gi: String, ten: String, them: String) -> void:
	var d := dich(gi)
	var h := HBoxContainer.new()
	l.add_child(h)
	var o := ""
	if not d.is_empty():
		var w := qua(d[0]).size() - 1
		o = "  %s%s" % [game.maps[d[0]]["name"], " (ngay đây)" if w == 0 else (" (cách %d vùng)" % w if w > 0 else "")]
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	box.custom_minimum_size = Vector2(286, 0)
	var a: Label = game._label(ten, 10)
	a.clip_text = true
	a.custom_minimum_size.x = 286
	box.add_child(a)
	var b: Label = game._label((o + ("; " if o != "" and them != "" else "") + them).strip_edges(), 8, Color("#b8aa90"))
	b.clip_text = true
	b.custom_minimum_size.x = 286
	box.add_child(b)
	h.add_child(box)
	if d.is_empty():
		return
	if dan == gi:
		h.add_child(game._button("Tắt vệt", func() -> void:
			bat(gi)
			game.tu.dung()
			game._close_overlay()))
	h.add_child(game._button("Chạy tới", func() -> void:
		if dan != gi:
			bat(gi)
		game._close_overlay()
		game.tu.bat_chay()))
	if d[0] != game.room and game.st["seen"].has(d[0]):
		h.add_child(game._button("Đi nhanh", func() -> void:
			if dan != gi:
				bat(gi)
			game._close_overlay()
			game._jump(d[0])))
