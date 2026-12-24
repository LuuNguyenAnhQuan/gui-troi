extends RefCounted
# Vi sao nga: nho nhung don da lam mat mau trong tran, thua thi noi don nao ha minh va ne no the nao.

const CACH := {
	"tron": "vòng đỏ đầy dần thì nổ, bước hẳn ra ngoài vòng", "vach": "vệt đỏ là đường nó đánh, bước sang ngang", "bay": "vật rơi xuống chỗ có vòng, cứ đi liên tục",
	"vanh": "chỗ an toàn ở sát chân nó hoặc ở thật xa", "quat": "vòng ra sau lưng nó", "song": "tìm khe hở giữa sóng, hoặc lăn xuyên qua",
	"vong": "vòng lan tới thì lăn xuyên qua", "tia": "chạy vòng theo chiều tia quay, đừng chạy ngược", "san": "cả sân sắp nổ, chạy vào chỗ còn sáng",
	"o": "đứng vào ô không đỏ", "hut": "nó hút vào thì lăn ngược ra", "than": "nó đang lao, tránh sang bên, đừng lùi thẳng",
	"dan": "dọn đàn con trước, rồi mới đánh con to", "nong": "đứng sát là bỏng, chém vài nhát rồi lùi ra", "doi": "lúc nó đỏ rực thì ngưng chém", "gan": "nó vung tay thì lăn né ngay rồi chém lại"}
const BI := {"te": "sét", "uot": "nước lạnh", "chay": "lửa", "doc": "khí độc"}

var a
var don := {}              # nhan -> [so lan trung, tong mau mat, kieu]
var cuoi := ""
var ra := ["", ""]         # don boss dang ra: [ten, cach ne]; "" thi theo kieu vung no
var _ten := ""
var _kieu := ""

func moi() -> void:
	don.clear()
	ra = ["", ""]
	cuoi = ""

func sap(ten: String, kieu: String) -> void:      # goi ngay truoc hit_hero de biet ten don
	_ten = ten
	_kieu = kieu

func trung(dmg: float, de: String) -> void:
	var ten := _ten
	var kieu := _kieu if _kieu != "" else "gan"
	_ten = ""
	_kieu = ""
	var f: Dictionary = a.v9.con_boss()
	if ten == "" and not f.is_empty():
		if de == f["kind"] and ra[0] != "":      # dan bay, lua roi: van la don boss dang ra
			ten = ra[0]
			kieu = ra[1] if ra[1] != "" else "gan"
		elif a.FOES.has(de) and de != f["kind"]:
			kieu = "dan"
	if ten == "":
		ten = "đòn của " + a.FOES[de]["name"] if a.FOES.has(de) else String(BI.get(de, "đòn lạ"))
	var x: Array = don.get(ten, [0, 0.0, kieu])
	don[ten] = [int(x[0]) + 1, float(x[1]) + dmg, kieu]
	cuoi = ten

func loi() -> String:      # "" neu khong ro
	if cuoi == "":
		return ""
	var nang := cuoi       # don lay nhieu mau nhat trong tran
	for k in don:
		if don[k][1] > don[nang][1]:
			nang = k
	var s := "Gục vì %s." % cuoi if nang == cuoi else "Gục vì %s, nhưng mất máu nhiều nhất là do %s." % [cuoi, nang]
	if int(don[nang][0]) > 1:
		s += " Trúng %d lần, mất %d máu." % [don[nang][0], roundi(don[nang][1])]
	return s + " Mẹo: " + CACH.get(don[nang][2], String(don[nang][2])) + "."      # boss san than co san cau nhac rieng
