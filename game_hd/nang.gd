extends RefCounted
# Kham da, che tao, bac vo hoc, chi duong va cac ai su tich.
var game

# ---------- da kham: nam mau nhu da va troi, moi mau ba bac ----------
const BAC_DA := ["", "Vụn", "Sáng", "Trời"]
const DA := {
	"kim": {"ten": "Đá Trắng", "he": "Kim", "so": "cong", "v": [0, 4, 8, 13]},
	"moc": {"ten": "Đá Xanh", "he": "Mộc", "so": "mau", "v": [0, 8, 16, 28]},
	"thuy": {"ten": "Đá Lam", "he": "Thủy", "so": "khi", "v": [0, 5, 10, 18]},
	"hoa": {"ten": "Đá Đỏ", "he": "Hỏa", "so": "chi", "v": [0, 3, 6, 10]},
	"tho": {"ten": "Đá Vàng", "he": "Thổ", "so": "do", "v": [0, 2, 4, 7]}}
const LO := [0, 1, 1, 2, 3]         # so lo kham theo cap do
const DO_MAX := 60.0                # giam don khong qua muc nay

# ---------- vat lieu va cong thuc ----------
const VL := {"go": "Gỗ Tre", "dong": "Đồng Thô", "da": "Da Lông", "nep": "Thóc Nếp", "hon": "Hồn Chuyện"}
const TU := {"go": ["khi", "san", "gian", "blua", "matroi", "ly", "bua", "loan", "bongr", "chudong", "rechu", "gianhan", "remo", "hoabi", "hoabi2"], "dong": ["dalan", "dacon", "linhan", "ambinh", "quyhang", "bdao", "ke", "han", "thu5", "hontron", "congcong", "caithanh", "giatran", "loiphong", "quytrao"],
	"nep": ["nang", "chuot", "song", "tom", "truy", "vlac", "phe", "songdu", "mtroi", "thuytoc", "damuc"]}          # con lai deu cho Da Long
const CAN := {"vu": ["dong", "go"], "ao": ["da", "go"], "bua": ["go", "dong"], "an": ["nep", "da"]}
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
	return game.st["wear"].values().has(id)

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

func ghep(s: String) -> String:
	var b := int(s.right(1))
	if game.arena.fighting or b >= 3 or n("da", s) < 3:
		return ""
	add("da", s, -3)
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
	if game.arena.fighting or game.DO.all[id]["cap"] < 2 or not du(id):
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

# ---------- vat roi sau tran ----------
func thu(waves: Array, kieu: String) -> void:      # kieu: bay | truyen | boss
	var dem := {}
	var ds: Array = []
	for w in waves:
		for k in w:
			ds.append(k)
	if ds.is_empty():               # viec khong co quai (hai co, dua thu) van co phan
		ds.append("gianhan")
	for k in ds:
		var vl := "da"
		for v in TU:
			if TU[v].has(k):
				vl = v
		dem[vl] = dem.get(vl, 0.0) + (4.0 if kieu == "boss" else 0.7)
	for v in dem:
		add("vl", v, ceili(dem[v]))
	if kieu == "boss" or randf() < (0.45 if kieu == "bay" else 0.75):
		var he: String = game.arena.FOES[ds.pick_random()]["he"]
		var m: String = DA.keys().filter(func(x: String) -> bool: return DA[x]["he"] == he)[0] if randf() < 0.5 else DA.keys().pick_random()
		add("da", m + ("2" if kieu == "boss" or randf() < 0.1 else "1"), 2 if kieu == "boss" else 1)
	if kieu == "boss":
		add("vl", "hon", 2)
	if not game.st["vo"].is_empty() and (kieu != "bay" or randf() < 0.5):
		trang({"bay": 1, "truyen": 2, "boss": 4}[kieu])
	nhac()
	game._save()

func trang(k: int) -> void:
	var m: String = game.st["mon"] if randf() < 0.7 else game.st["vo"].pick_random()
	if bac(m) == 3:                    # mon da toi dinh thi trang roi sang mon con hoc duoc
		var con: Array = game.st["vo"].filter(func(x: String) -> bool: return bac(x) < 3)
		if con.is_empty():
			return
		m = con.pick_random()
	add("trang", m, k)

# nhac mot lan cho moi thu moi co
func nhac() -> void:
	for x in [["n_da", not game.st["da"].is_empty(), "Có đá khảm! Mở gùi (Tab), chọn Khảm đá."], ["n_bac", len_duoc(game.st["mon"]), "Đủ bí kíp rồi! Bấm V để nâng bậc võ."],
		["n_che", game.DO.all.keys().any(func(i: String) -> bool: return game.DO.all[i]["cap"] == 2 and du(i)), "Đủ vật liệu chế đồ! Mở gùi (Tab), chọn Chế tạo."]]:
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
	var con: Array = game.left_side()
	return [o_dau(con[0]), con[0]] if not con.is_empty() else []

func _gan(r: String, ids: Array) -> String:
	if ids.is_empty():
		return ""
	if game.room == r:
		ids.sort_custom(func(a: String, b: String) -> bool: return cho(r, a).distance_to(game.arena.hero["pos"]) < cho(r, b).distance_to(game.arena.hero["pos"]))
	return ids[0]

func cho(r: String, id: String) -> Vector2:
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
	if int(game.st["items"].get(k, 0)) < 1:
		await game.noi("", "Bia chỉ mở cho người đeo %s (đồ %s). Đánh quái, mở rương thì có thể gặp, hoặc vào gùi chọn Chế tạo." % [d["ten"], game.DO.CAP[d["cap"]]])
		return
	if not deo(k):
		if await game.choose(["Đeo %s." % d["ten"], "Để sau."]) == 1:
			return
		game.wear(k)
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
	if KHAC.has(id):
		return KHAC[id][1]
	if AI.has(id):
		return "Mở ải %s ở %s. Trong ải: %s" % [AI[id]["ten"], game.maps[AI[id]["room"]]["name"], AI[id]["phep"].left(1).to_lower() + AI[id]["phep"].substr(1)]
	return ""

# ---------- giao dien ----------
func _o_nho(icon: String, size: float, so: String, col: Color, cb: Callable, picked := false, mo := false) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(size, size)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	var s: StyleBoxFlat = game._style(Color("#1d1a26"))
	s.border_color = col if not mo else col.darkened(0.55)
	s.set_border_width_all(2 if picked else 1)
	s.set_content_margin_all(1)
	if picked:
		s.bg_color = Color("#5a4a70")
	for k in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(k, s)
	if icon != "":
		var pic := TextureRect.new()
		pic.texture = game.art.spr[icon]["tex"]
		pic.position = Vector2(size / 2.0 - 11, size / 2.0 - 11)
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pic.modulate.a = 0.3 if mo else 1.0
		b.add_child(pic)
	if so != "":
		var l: Label = game._label(so, 8)
		l.add_theme_color_override("font_outline_color", Color("#1d1a26"))
		l.add_theme_constant_override("outline_size", 4)
		l.position = Vector2(size - 5 - 5 * so.length(), size - 13)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(l)
	return b

func _trong() -> VBoxContainer:
	var v: VBoxContainer = game.overlay.get_child(0)
	for c in v.get_children():
		v.remove_child(c)
		c.queue_free()
	return v

func the(v: VBoxContainer, cur: String) -> HBoxContainer:
	var top := HBoxContainer.new()
	v.add_child(top)
	top.add_child(game._button("Đóng (Tab)", func() -> void: game._close_overlay()))
	for t in [["do", "Đồ"], ["kham", "Khảm đá"], ["che", "Chế tạo"]]:
		var k: String = t[0]
		var b: Button = game._button(t[1], func() -> void: _sang_the(k))
		if k == cur:
			b.add_theme_stylebox_override("normal", game._style(Color("#8a5a2c")))
		top.add_child(b)
	return top

func _sang_the(k: String) -> void:
	match k:
		"do": game._fill_bag(game.st["wear"]["vu"], 0)
		"kham": bang_kham(game.st["wear"]["vu"], "")
		"che": bang_che("")

func _hai_cot(v: VBoxContainer) -> Array:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	v.add_child(h)
	var l := VBoxContainer.new()
	l.custom_minimum_size = Vector2(262, 0)
	var r := VBoxContainer.new()
	r.custom_minimum_size = Vector2(178, 0)
	r.add_theme_constant_override("separation", 2)
	h.add_child(l)
	h.add_child(r)
	return [l, r]

func _luoi_o(cha: Control, cao: float) -> GridContainer:
	var g := GridContainer.new()
	g.columns = 8
	g.add_theme_constant_override("h_separation", 3)
	g.add_theme_constant_override("v_separation", 3)
	if cao > 0.0:
		var sc := ScrollContainer.new()
		sc.custom_minimum_size = Vector2(262, cao)
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		sc.add_child(g)
		cha.add_child(sc)
	else:
		cha.add_child(g)
	return g

func bang_kham(id: String, s: String) -> void:
	if game.overlay == null:
		return
	var v := _trong()
	the(v, "kham").add_child(game._label("  Đủ năm màu: %d/5" % du_mau(), 10, Color("#e0b04a")))
	var c := _hai_cot(v)
	c[0].add_child(game._label("Chọn món đồ (đang đeo xếp trước)", 8))
	var g := _luoi_o(c[0], 92)
	var ids: Array = game.st["items"].keys()
	ids.sort_custom(func(a: String, b: String) -> bool:
		if deo(a) != deo(b):
			return deo(a)
		return game.DO.all[a]["cap"] > game.DO.all[b]["cap"] if game.DO.all[a]["cap"] != game.DO.all[b]["cap"] else a < b)
	for k in ids:
		var i: String = k
		g.add_child(game._tile(i, 28, func() -> void: bang_kham(i, s), i == id))
	c[0].add_child(game._label("Chọn đá", 8))
	var g2 := _luoi_o(c[0], 0)
	g2.columns = 5
	for b in [1, 2, 3]:
		for m in DA:
			var x: String = m + str(b)
			g2.add_child(_o_nho("da_" + x, 26, str(n("da", x)) if n("da", x) > 0 else "", game.arena.MAU_HE[DA[m]["he"]], func() -> void: bang_kham(id, x), x == s, n("da", x) < 1))
	var r: VBoxContainer = c[1]
	var d: Dictionary = game.DO.all[id]
	r.add_child(game._label(d["ten"], 11, game.DO.MAU[d["cap"]]))
	r.add_child(game._label("%d lỗ khảm. Bấm vào viên đá để gỡ." % LO[d["cap"]], 8))
	var row := HBoxContainer.new()
	r.add_child(row)
	var lo: Array = game.st["kham"].get(id, [])
	for i in LO[d["cap"]]:
		var j: int = i
		if i < lo.size():
			row.add_child(_o_nho("da_" + lo[i], 30, "", game.arena.MAU_HE[DA[String(lo[i]).left(-1)]["he"]], func() -> void:
				go(id, j)
				bang_kham(id, s)))
		else:
			row.add_child(_o_nho("", 30, "", Color("#8a8494"), func() -> void: pass))
	for x in lo:
		r.add_child(game._label("%s: %s" % [ten_cua("da", x), loi_da(x)], 8, Color("#8fe08f")))
	if s != "":
		r.add_child(HSeparator.new())
		r.add_child(game._label("%s (có %d)" % [ten_cua("da", s), n("da", s)], 10, game.arena.MAU_HE[DA[s.left(-1)]["he"]]))
		r.add_child(game._label(loi_da(s), 9))
		var no := sao_khong(id, s)
		var b: Button = game._button("Khảm vào", func() -> void:
			kham(id, s)
			bang_kham(id, s))
		b.disabled = no != ""
		r.add_child(b)
		if no != "":
			r.add_child(game._wrap(no + ".", Color("#ffb27a")))
		if s.right(1) != "3":
			var to := s.left(-1) + str(int(s.right(1)) + 1)
			var b2: Button = game._button("Ghép 3 viên → 1 %s" % ten_cua("da", to), func() -> void:
				var got := ghep(s)
				bang_kham(id, got if got != "" else s))
			b2.disabled = n("da", s) < 3
			r.add_child(b2)
	else:
		r.add_child(game._wrap("Mỗi món chỉ nhận một viên mỗi màu. Gỡ ra không mất đá. Đeo đủ năm màu: sát thương +8%, máu +15.", Color("#b8aa90")))

func bang_che(id: String) -> void:
	if game.overlay == null:
		return
	var v := _trong()
	var top := the(v, "che")
	var bc: Button = game._button("%d Câu Kể → 1 Hồn Chuyện" % DOI_CAU, func() -> void:
		doi_cau()
		bang_che(id))
	bc.disabled = cau_con() < DOI_CAU
	top.add_child(bc)
	top.add_child(game._label("có %d" % cau_con(), 8))
	var c := _hai_cot(v)
	var row := HBoxContainer.new()
	c[0].add_child(row)
	for k in VL:
		row.add_child(_o_nho("vl_" + k, 30, str(n("vl", k)), Color("#a8702c"), func() -> void: pass, false, n("vl", k) < 1))
	c[0].add_child(game._label("Món sáng là đủ vật liệu", 8))
	var g := _luoi_o(c[0], 142)
	var ids: Array = game.DO.all.keys().filter(func(k: String) -> bool: return game.DO.all[k]["cap"] >= 2)
	ids.sort_custom(func(a: String, b: String) -> bool:
		var x: Dictionary = game.DO.all[a]
		var y: Dictionary = game.DO.all[b]
		return x["cap"] < y["cap"] if x["cap"] != y["cap"] else game.DO.O.find(x["o"]) < game.DO.O.find(y["o"]))
	if id == "":
		for k in ids:
			if du(k):
				id = k
		if id == "":
			id = ids[0]
	for k in ids:
		var i: String = k
		var t: Button = game._tile(i, 28, func() -> void: bang_che(i), i == id)
		if not du(i):
			t.modulate = Color(1, 1, 1, 0.42 if i != id else 0.8)
		g.add_child(t)
	var r: VBoxContainer = c[1]
	var d: Dictionary = game.DO.all[id]
	r.add_child(game._label(d["ten"], 11, game.DO.MAU[d["cap"]]))
	r.add_child(game._label("%s · %s · đang có %d" % [game.DO.CAP[d["cap"]], game.DO.TEN_O[d["o"]], int(game.st["items"].get(id, 0))], 8))
	r.add_child(game._wrap(", ".join(game.DO.lines(id)), Color("#efe3c6")))
	if tich(id) != "":
		r.add_child(game._wrap("◆ " + tich(id) + ".", Color("#ffb27a")))
	for x in gia(id):
		var ok: bool = n("vl", x[0]) >= x[1]
		var h := HBoxContainer.new()
		var pic := TextureRect.new()
		pic.texture = game.art.spr["vl_" + x[0]]["tex"]
		pic.custom_minimum_size = Vector2(16, 16)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		h.add_child(pic)
		h.add_child(game._label("%s %d/%d" % [VL[x[0]], n("vl", x[0]), x[1]], 9, Color("#8fe08f") if ok else Color("#ff9a7a")))
		r.add_child(h)
	if d["cap"] == 4:
		var p := phoi(id)
		r.add_child(game._wrap("Phôi: " + (game.DO.all[p]["ten"] if p != "" else "cần một món Quý cùng loại, không đang đeo"), Color("#8fe08f") if p != "" else Color("#ff9a7a")))
	var b: Button = game._button("Chế tạo", func() -> void:
		che(id)
		bang_che(id))
	b.disabled = not du(id)
	r.add_child(b)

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
	var top := HBoxContainer.new()
	v.add_child(top)
	top.add_child(game._button("Đóng (N)", func() -> void: game._close_overlay()))
	top.add_child(game._label("  Nhiệm vụ. Bấm Chạy tới là Khôi tự chạy đến nơi.", 10, Color("#e0b04a")))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(448, 208)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var l := VBoxContainer.new()
	sc.add_child(l)
	l.add_child(game._label("Việc chính" if game.pl.bat() else "Cốt truyện", 10, Color("#ffd86a")))
	_viec(l, "chinh", game.goal.trim_prefix("Mục tiêu: "), "")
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
			var co_do: bool = int(game.st["items"].get(k, 0)) > 0
			_viec(l, "ai:" + k, ("✓ " if game.st["ai"].has(k) else "") + AI[k]["ten"], "cần %s%s" % [game.DO.all[k]["ten"], " (đã có)" if co_do else " (chưa có)"])
	l.add_child(game._label("Đồ khắc boss", 10, Color("#ff9a7a")))
	for k in KHAC:
		var co_do: bool = int(game.st["items"].get(k, 0)) > 0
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
		o = "  %s%s" % [game.maps[d[0]]["name"], " (ngay đây)" if w == 0 else " (cách %d vùng)" % w]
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
