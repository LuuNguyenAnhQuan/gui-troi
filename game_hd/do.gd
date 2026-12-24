extends RefCounted
# Vat pham: 5 cap theo mau, 6 o deo. Du lieu o vatpham.txt.
# all = moi mon ke ca ban co he (id dang "ao4.hoa", "ao4.hoa.tho"); goc = chi mon goc. Muon duyet het cac mon thi duyet goc.

const CAP := ["", "Thường", "Tốt", "Quý", "Thần", "Thần Thoại"]
const MAU := [Color.WHITE, Color("#e8e4da"), Color("#6fd16a"), Color("#c58bff"), Color("#ffd23f"), Color("#ff5a4a")]
const NEN := [Color.BLACK, Color("#4a4852"), Color("#244a2c"), Color("#43285e"), Color("#6b4a10"), Color("#6b1a16")]
const O := ["vu", "ao", "bua", "nhan", "nhan2", "an"]      # sau cho deo
const LOAI := ["vu", "ao", "bua", "nhan", "an"]            # nam loai do
const O_HE := ["vu", "ao", "bua", "nhan", "nhan2"]         # nam cho tinh bo he
const TEN_O := {"vu": "Vũ khí", "ao": "Áo", "bua": "Bùa", "nhan": "Nhẫn", "nhan2": "Nhẫn 2", "an": "Đồ ăn"}
const CHI_SO := {"cong": "Sát thương +%d%%", "mau": "Máu tối đa +%d", "do": "Giảm đòn %d%%", "toc": "Chạy nhanh +%d%%", "hoi": "Chờ chiêu -%d%%",
	"khi": "Khí đầy nhanh +%d%%", "chi": "%d%% đánh đau gấp rưỡi", "goi": "Chờ gọi bạn -%d%%", "an": "Mỗi phần hồi %d máu", "lan": "Tối đa %d phần mỗi trận"}
const RIENG := {
	"set": "Cứ 5 nhát trúng, sét giáng 3 con gần nhất",
	"tre": "Nhát thứ ba quét tròn, tầm xa hơn",
	"guom": "Quái dưới 30% máu chịu đau gấp rưỡi",
	"lach": "Né đẹp thì hồi 8 máu",
	"gai": "Bị đánh trúng thì hất và làm đau quái quanh mình",
	"song": "Mỗi trận một lần, gục thì đứng dậy với 40% máu",
	"dem": "Vào trận có sẵn nửa thanh Khí",
	"vuot": "Tuyệt chiêu đau thêm 30%",
	"ban": "Bạn đồng hành đánh đau thêm 40%",
	"nieu": "Một nửa số lần ăn không mất phần, hết mỗi đợt quái được ăn thêm một phần",
	"dao": "Ăn xong không trúng đòn trong 2 giây",
	"lienchau": "Cứ 4 nhát trúng, ba mũi tên bay vào ba con gần nhất",
	"kiemkhi": "Nhát thứ ba phóng một luồng kiếm khí xuyên thẳng",
	"chan": "Nhát thứ ba dậm đất, quái quanh mình choáng một nhịp",
	"chay": "Quái trúng đòn bị cháy 3 giây",
	"dongbang": "Quái trúng đòn chậm lại 2 giây",
	"nhuy": "Khí trên nửa thì đòn thường vươn dài gấp rưỡi",
	"batieu": "Cứ 6 nhát trúng, gió quạt thổi bật quái trước mặt",
	"haunghe": "Boss chịu đau thêm 12%",
	"giapsat": "Cứ 9 giây đỡ hẳn một đòn",
	"casa": "Dưới 30% máu thì đòn trúng mình nhẹ đi một nửa",
	"tanghinh": "Né đẹp thì tàng hình, 1,2 giây không trúng đòn",
	"longbao": "Mỗi lần ra chiêu hồi 3 máu",
	"sachuoc": "Hạ một quái có 15% dùng lại được ngay mọi chiêu",
	"danthan": "Vào trận, tiếng đàn làm cả bầy choáng",
	"holo": "Cứ 8 giây hồi 4% máu",
	"guongyeu": "Boss chịu đau thêm 10%",
	"rong": "Chí mạng đau gấp đôi thay vì gấp rưỡi",
	"mua": "Tuyệt chiêu xong còn giữ lại 30 Khí",
	"caong": "Vào trận có khiên nước đỡ 40 sát thương",
	"mattrong": "Quái rơi xu gấp rưỡi"}
# ---------- he ----------
const HE := {"kim": "Kim", "moc": "Mộc", "thuy": "Thủy", "hoa": "Hỏa", "tho": "Thổ"}
const HE_MAU := {"kim": Color("#e6ebf7"), "moc": Color("#7ade6a"), "thuy": Color("#5ab8ff"), "hoa": Color("#ff7a3a"), "tho": Color("#f0b83a")}
const RA_HE := {3: [12.0, 0.0], 4: [5.0, 0.8], 5: [14.0, 4.0]}      # phan tram ra mot he, hai he; do Vang co y de thap
# ti le roi (phan tram) theo cap 1..4
const ROI := {"bay": [60, 30, 9, 1], "truyen": [35, 45, 18, 2], "boss": [0, 0, 86, 14]}
const XUI := 8          # qua chung nay lan khong ra Tim hoac Vang thi lan sau chac chan ra
const DAU := {"vu": "riu1", "ao": "ao1", "bua": "", "nhan": "", "nhan2": "", "an": "com1"}

static var all := {}
static var goc := {}

static func read() -> void:
	all = {}
	goc = {}
	for l in FileAccess.get_file_as_string("res://vatpham.txt").split("\n"):
		l = l.strip_edges()
		if l == "" or l.begins_with("#"):
			continue
		var c := l.split("|")
		var stats := {}
		for s in c[6].split(","):
			stats[s.get_slice(" ", 0)] = float(s.get_slice(" ", 1))
		goc[c[0]] = {"id": c[0], "gid": c[0], "ten": c[1], "o": c[2], "cap": int(c[3]), "hinh": c[4], "col": Color(c[5]), "so": stats, "rieng": c[7], "goc": c[8], "he": []}
	all = goc.duplicate()
	var hs: Array = HE.keys()
	for id in goc:
		if goc[id]["cap"] < 3 or goc[id]["o"] == "an":
			continue
		for i in 5:
			_ban(id, [hs[i]])
			for j in range(i + 1, 5):
				if goc[id]["cap"] >= 4:
					_ban(id, [hs[i], hs[j]])

static func _ban(id: String, he: Array) -> void:
	var d: Dictionary = goc[id].duplicate()
	d["id"] = id + "." + ".".join(he)
	d["he"] = he
	d["ten"] = "%s · %s" % [d["ten"], " ".join(he.map(func(h: String) -> String: return HE[h]))]
	all[d["id"]] = d

static func gid(id: String) -> String:       # id mon goc
	return id.get_slice(".", 0)

static func loai(o: String) -> String:       # cho deo -> loai do
	return "nhan" if o == "nhan2" else o

static func phep(id: String) -> Array:       # cac phep rieng cua mon
	return Array(String(all[id]["rieng"]).split("+", false))

static func loi_phep(id: String) -> String:
	return ". ".join(phep(id).map(func(k: String) -> String: return RIENG[k]))

static func lines(id: String) -> Array:
	var d: Dictionary = all[id]
	var out: Array = []
	for k in d["so"]:
		out.append(CHI_SO[k] % int(d["so"][k]))
	return out

# gieo he cho mon vua roi; hon = nhan ti le (boss manh thi cao hon chut)
static func gieo_he(id: String, r: RandomNumberGenerator, hon := 1.0) -> String:
	var d: Dictionary = all[id]
	if d["o"] == "an" or not RA_HE.has(d["cap"]) or not d["he"].is_empty():
		return id
	var t: Array = RA_HE[d["cap"]]
	var x := r.randf() * 100.0
	var hs: Array = HE.keys()
	var a: int = r.randi() % 5
	if x < t[1] * hon:
		var b: int = (a + 1 + r.randi() % 4) % 5
		return "%s.%s.%s" % [id, hs[mini(a, b)], hs[maxi(a, b)]]
	if x < (t[0] + t[1]) * hon:
		return "%s.%s" % [id, hs[a]]
	return id

# chon cap theo ti le; xui = so lan lien tiep chua ra do Tim
static func roll_cap(kind: String, xui: int) -> int:
	var r := randf() * 100.0
	var cap := 4
	for i in 4:
		r -= ROI[kind][i]
		if r < 0.0:
			cap = i + 1
			break
	return maxi(cap, 3) if xui >= XUI else cap

# trong mot cap, 7 phan 10 la mon chua co
static func roll_item(cap: int, have: Dictionary, an := true) -> String:
	var pool: Array = goc.keys().filter(func(k: String) -> bool: return goc[k]["cap"] == cap and (an or goc[k]["o"] != "an"))
	var fresh: Array = pool.filter(func(k: String) -> bool: return not have.has(k))
	if not fresh.is_empty() and randf() < 0.7:
		pool = fresh
	return pool.pick_random()
