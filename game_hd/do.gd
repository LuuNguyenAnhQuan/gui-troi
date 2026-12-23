extends RefCounted
# Vat pham: 4 cap theo mau, 4 o deo. Du lieu o vatpham.txt.

const CAP := ["", "Thường", "Tốt", "Quý", "Thần"]
const MAU := [Color.WHITE, Color("#e8e4da"), Color("#6fd16a"), Color("#c58bff"), Color("#ffd23f")]
const NEN := [Color.BLACK, Color("#4a4852"), Color("#244a2c"), Color("#43285e"), Color("#6b4a10")]
const O := ["vu", "ao", "bua", "an"]
const TEN_O := {"vu": "Vũ khí", "ao": "Áo", "bua": "Bùa", "an": "Đồ ăn"}
const CHI_SO := {"cong": "Sát thương +%d%%", "mau": "Máu tối đa +%d", "do": "Giảm đòn %d%%", "toc": "Chạy nhanh +%d%%", "hoi": "Chờ chiêu -%d%%",
	"khi": "Khí đầy nhanh +%d%%", "chi": "%d%% đánh đau gấp rưỡi", "goi": "Chờ gọi bạn -%d%%", "an": "Ăn hồi %d máu", "lan": "Mang %d phần mỗi trận"}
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
	"nieu": "Hết mỗi đợt quái lại đầy thêm một phần",
	"dao": "Ăn xong không trúng đòn trong 2 giây"}
# ti le roi (phan tram) theo cap 1..4
const ROI := {"bay": [60, 30, 9, 1], "truyen": [35, 45, 18, 2], "boss": [0, 0, 80, 20]}
const XUI := 8          # qua chung nay lan khong ra Tim hoac Vang thi lan sau chac chan ra
const DAU := {"vu": "riu1", "ao": "ao1", "bua": "", "an": "com1"}

static var all := {}

static func read() -> void:
	for l in FileAccess.get_file_as_string("res://vatpham.txt").split("\n"):
		l = l.strip_edges()
		if l == "" or l.begins_with("#"):
			continue
		var c := l.split("|")
		var stats := {}
		for s in c[6].split(","):
			stats[s.get_slice(" ", 0)] = float(s.get_slice(" ", 1))
		all[c[0]] = {"id": c[0], "ten": c[1], "o": c[2], "cap": int(c[3]), "so": stats, "rieng": c[7], "goc": c[8]}

static func lines(id: String) -> Array:
	var d: Dictionary = all[id]
	var out: Array = []
	for k in d["so"]:
		out.append(CHI_SO[k] % int(d["so"][k]))
	return out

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
static func roll_item(cap: int, have: Dictionary) -> String:
	var pool: Array = all.keys().filter(func(k: String) -> bool: return all[k]["cap"] == cap)
	var fresh: Array = pool.filter(func(k: String) -> bool: return not have.has(k))
	if not fresh.is_empty() and randf() < 0.7:
		pool = fresh
	return pool.pick_random()
