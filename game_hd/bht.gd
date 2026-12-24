extends RefCounted
# Bao Hoang Thien: pho cho tren may. File nay lo vao ra, nguoi trong pho, gia ca, mua ban, nau an, thuoc. Bang ve o bht_bang.gd.
# Ban do nam rieng o `ban`, chi muon vao game.maps luc dang dung trong pho (giong vung san than), nen cac cho duyet maps khong thay no.
var game
var ban := {}                    # ban do pho, spots da doi ten thanh bht_<id>
var bang                         # bht_bang.gd
var _danh := false               # dang trong tran, de dem thang thuoc

const PHONG := "baohoang"
const MO_TU := 4
# id -> ten bien hieu, nguoi dung quan, viec lam duoc, cau chao
const NOI := {
	"loren": ["Lò Rèn Trời", "Lư Cao Sơn", "Đập đồ, chuyển cấp, đổi hệ", ["Sắt nguội thì đập gãy. Người nguội thì đập không kêu. Vào đây cho nóng!", "Tay búa nhà này rèn từ thời còn đào quặng bằng sừng trâu.", "Đừng nói trước là sẽ hỏng. Lửa nó nghe thấy đấy."]],
	"tiemda": ["Tiệm Đá Ngũ Sắc", "Cô Hàng Đá", "Mua, bán, ghép đá", ["Nữ Oa vá trời xong còn dư ít vụn. Nhà em quét về bán.", "Đá xanh nhớ rừng, đá lam nhớ biển. Anh chọn viên nào nhớ mình ấy.", "Ba viên nhỏ nấu ra một viên to. Nấu ở đây không lấy công."]],
	"tiembua": ["Tiệm Bùa Ông Đồ", "Ông Đồ", "Bùa giữ cấp, may mắn", ["Chữ này ta viết lúc gà gáy. Ma đọc không ra, người đọc cũng không.", "Mực tàu, giấy đỏ, thêm một chút tin.", "Bùa không thay được tay chân đâu nhé."]],
	"nhabuon": ["Sạp Phú Ông", "Phú Ông", "Bán đồ, đổi vật, hàng hiếm", ["Cái quạt mo ấy ta đổi ba bò chín trâu nó còn không chịu.", "Thuận mua vừa bán. Đổi rồi thì đừng ngoái lại.", "Hôm qua thằng Bờm qua đây, đổi được nắm xôi mà cười suốt buổi."]],
	"thaythuoc": ["Nhà Thuốc Nam", "Thầy Lang", "Bắt mạch, uống thuốc", ["Thuốc Nam chữa người Nam. Lá sau vườn quý hơn sâm ngoài chợ.", "Đưa tay đây. Ừ, mạch này đi bộ nhiều, ngủ ít.", "Đánh nhau cho lắm vào, rồi lại về đây xin thuốc."]],
	"daubep": ["Bếp Ông Táo", "Ông Táo", "Nấu ăn, mua rau cỏ", ["Ta cưỡi cá chép về trời báo cáo xong là phải xuống nấu cơm ngay.", "Lửa to thì khê, lửa nhỏ thì sượng. Ở đời cũng vậy.", "Ai ăn xong cũng khen, không ai chịu rửa niêu."]],
	"chuongthu": ["Chuồng Thú Trời", "Chú Mục Đồng", "Xem, mua, chọn thú cưỡi", ["Con nào cũng hiền. Trừ lúc đói.", "Đừng đứng sau con voi. Cháu dặn thật.", "Thổi sáo cho nó nghe thì nó đi êm hơn."]],
	"vongquay": ["Vòng Quay Trăng Sao", "", "Quay thử vận may", []],
	"aocau": ["Ao Vạn Giới", "", "Câu cá, làm sổ cá", []],
	"choide": ["Sới Chọi Dế", "", "Nuôi dế, chọi dế", []],
	"dapnieu": ["Sân Đập Niêu", "", "Bịt mắt đập niêu", []],
	"oanquan": ["Chiếu Ô Ăn Quan", "", "Rải sỏi, ăn quan", []],
	"thap": ["Tháp Chín Tầng Mây", "", "Leo tháp, đánh boss", []],
	"ve": ["Cổng Về", "", "Về chỗ cũ dưới trần", []]}
const TRO := ["vongquay", "aocau", "choide", "dapnieu", "oanquan", "thap"]

# ---------- gia ca (xu) ----------
# mua cua tiem theo gia nay, ban lai chi duoc mot phan nam: khong co vong nao ra loi
const GIA_VL := {"go": 12, "dong": 12, "da": 12, "nep": 12, "hon": 90, "dava": 40, "keo": 120, "mai": 45, "loi": 400, "manh": 2000, "giu": 240, "may": 90, "ho": 80, "luc": 80,
	"thit": 14, "ca": 14, "rau": 10, "nam": 12, "tieu": 10, "mat": 16, "sen": 45}
const BUA := ["giu", "may", "ho", "luc"]                 # bua ve cho ai nguoi nay giu, khong mua lai
const GIA_DA := [0, 60, 170, 480, 0]                    # da Thanh khong ban o tiem
const BAN_DA := [0, 12, 36, 110, 600]
const GIA_DO := [0, 0, 160, 800, 3800, 0]                # hang hiem o sap Phu Ong
const BAN_DO := [0, 10, 25, 90, 380, 1800]
const BAN_AN := [0, 1, 3, 8, 20, 20]                     # mot phan
const KHONG_BAN := ["riu1", "ao1", "com1"]               # do ba La dua luc ra di
const DOI := ["go", "dong", "da", "nep", "thit", "ca", "rau", "nam", "tieu", "mat", "sen", "mai", "dava", "hon", "keo"]

# ---------- bep ----------
const MOI_NOI := 3               # mot noi duoc ba phan
const CONG_THUC := {
	"com1": [["nep", 2]], "khoai1": [["rau", 2], ["nep", 1]],
	"xoi2": [["nep", 3], ["mat", 1]], "chung2": [["nep", 3], ["thit", 2], ["rau", 1]], "canh2": [["ca", 2], ["rau", 2], ["tieu", 1]], "nuong2": [["thit", 3], ["rau", 1], ["tieu", 1]],
	"can3": [["nep", 5], ["mat", 2], ["nam", 1]], "nam3": [["nam", 4], ["rau", 2], ["thit", 1]], "pho3": [["thit", 3], ["nep", 2], ["tieu", 2]], "cakho3": [["ca", 4], ["tieu", 2], ["mat", 1]], "che3": [["sen", 2], ["mat", 3]],
	"nieu4": [["nep", 8], ["ca", 4], ["thit", 4], ["sen", 2]], "giay4": [["nep", 10], ["sen", 3], ["mat", 3]], "yen4": [["thit", 5], ["ca", 5], ["nam", 4], ["sen", 4]]}

# ---------- thuoc ----------
const THUOC := {
	"gan": {"ten": "Thang Bổ Gân", "gia": 90, "so": {"cong": 6.0}, "hinh": "vl_tieu", "loi": "Ngải cứu, dây đau xương, một nhúm tiêu rừng. Uống vào, tay búa chắc hẳn."},
	"huyet": {"ten": "Thang Bổ Huyết", "gia": 90, "so": {"mau": 35.0}, "hinh": "vl_mat", "loi": "Hà thủ ô chín lần đồ, chín lần phơi. Người xưa uống mà tóc bạc đen lại."},
	"mat": {"ten": "Thang Mát Gan", "gia": 90, "so": {"khi": 18.0}, "hinh": "vl_rau", "loi": "Rau má, nhân trần, lá vối. Bụng nhẹ thì khí đi thông."},
	"than": {"ten": "Thang An Thần", "gia": 90, "so": {"hoi": 8.0}, "hinh": "vl_sen", "loi": "Tim sen sao vàng hạ thổ. Đầu óc tĩnh, chiêu ra nhanh."},
	"cam": {"ten": "Thang Cầm Máu", "vl": [["rau", 4], ["sen", 2]], "so": {"do": 4.0}, "hinh": "vl_rau", "loi": "Cỏ mực giã với lá sen. Đứt tay đắp vào là se, uống thì da thịt chắc lại."},
	"sang": {"ten": "Thang Sáng Mắt", "vl": [["ca", 3], ["sen", 2]], "so": {"chi": 4.0}, "hinh": "vl_ca", "loi": "Gan cá hấp hoa cúc. Nhìn con ruồi đậu bên kia sông cũng rõ."},
	"cuoc": {"ten": "Thang Khỏe Chân", "vl": [["thit", 3], ["tieu", 3]], "so": {"toc": 6.0}, "hinh": "vl_thit", "loi": "Gừng, quế, tiêu, hầm với gân. Phu khiêng kiệu ngày xưa uống trước khi lên đèo."},
	"hiep": {"ten": "Thang Hiệp Khí", "vl": [["nam", 3], ["mat", 2]], "so": {"goi": 8.0}, "hinh": "vl_nam", "loi": "Nấm lim ngâm mật. Cả bọn uống chung một bát, gọi nhau nghe liền."}}
# Hai thang ngam cung luc: vi nao sinh ra vi kia thi ca hai manh len, khac nhau thi ca hai yeu di
const VI := {"gan": "moc", "hiep": "moc", "huyet": "hoa", "cuoc": "hoa", "than": "tho", "cam": "kim", "mat": "thuy", "sang": "thuy"}
const TEN_VI := {"moc": "Mộc (chua)", "hoa": "Hỏa (đắng)", "tho": "Thổ (ngọt)", "kim": "Kim (cay)", "thuy": "Thủy (mặn)"}
const SINH := {"moc": "hoa", "hoa": "tho", "tho": "kim", "kim": "thuy", "thuy": "moc"}
const KHAC_VI := {"moc": "tho", "tho": "thuy", "thuy": "hoa", "hoa": "kim", "kim": "moc"}
const DAC := 1.6                 # sac dac: ton gap ba, manh gap chung nay
const TRAN_THUOC := 8

static func cham(n: int) -> String:         # 12500 -> "12.500"
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "." + s.right(3) + out
		s = s.left(-3)
	return ("-" if n < 0 else "") + s + out

# ---------- vao ra ----------
func lay() -> void:              # main._ready goi sau khi doc hinh: rut ban do pho ra khoi maps
	for kho in [game.art.maps, game.art.san]:
		if kho.has(PHONG):
			ban = kho[PHONG]
			kho.erase(PHONG)
	if ban.is_empty():
		return
	var cu: Dictionary = ban["spots"]
	var sp := {}
	for k in NOI:
		if cu.has(k):
			sp["bht_" + k] = cu[k]
	ban["spots"] = sp
	ban["packs"] = []
	ban["exits"] = []
	ban["troi"] = {"quang": 1}       # tren may troi luc nao cung quang

func o() -> bool:
	return game.room == PHONG

func du() -> Dictionary:         # so tay rieng cua pho trong file luu
	if typeof(game.st.get("bht")) != TYPE_DICTIONARY:
		game.st["bht"] = {}
	return game.st["bht"]

func duoc_mo() -> bool:
	return not ban.is_empty() and int(game.st["stage"]) >= MO_TU and not game.training

func nap(r: String) -> void:     # truoc khi vao mot vung bat ky, va luc mo file luu
	if r == PHONG and not ban.is_empty():
		game.maps[PHONG] = ban
	elif game.maps.has(PHONG):
		game.maps.erase(PHONG)
		game.grounds.erase(PHONG)
		if String(game.nang.dan).begins_with("ban:bht_"):
			game.nang.dan = ""
	var v = game.st.get("san_ve", [])      # di san than tu trong pho: luc ve thi ve cho cu duoi tran
	if r != PHONG and typeof(v) == TYPE_ARRAY and v.size() == 3 and str(v[0]) == PHONG and du().has("ve"):
		game.st["san_ve"] = du()["ve"].duplicate()

func vao() -> void:
	if game.busy or not duoc_mo() or o() or game.arena.fighting:
		return
	game.busy = true
	game.tu.dung()
	game.tu.san = false
	var h: Vector2 = game.arena.hero["pos"]
	var v = game.st.get("san_ve", [])
	du()["ve"] = v.duplicate() if game.arena.v9.o() and typeof(v) == TYPE_ARRAY and v.size() == 3 else [game.room, h.x, h.y]
	await game.travel(PHONG, Vector2(ban["start"][0], ban["start"][1]))
	game.busy = false

func ve() -> void:               # ve dung cho cu
	if game.busy or not o():
		return
	game.busy = true
	game.tu.dung()
	var c := cho_cu()
	await game.travel(c[0], c[1])
	game.busy = false

func cho_cu() -> Array:          # [vung, cho dung]
	var v = du().get("ve", [])
	var r := "nui"
	if typeof(v) == TYPE_ARRAY and v.size() == 3 and str(v[0]) != PHONG and game.maps.has(str(v[0])):
		r = str(v[0])
	var p := Vector2(game.maps[r]["start"][0], game.maps[r]["start"][1])
	if typeof(v) == TYPE_ARRAY and v.size() == 3 and r == str(v[0]) and not game.arena.v9._tuong(r, Vector2(float(v[1]), float(v[2]))):
		p = Vector2(float(v[1]), float(v[2]))
	return [r, p]

func bay() -> void:              # goi trong enter()
	if not o():
		return
	game.packs.clear()
	for k in ban["spots"]:
		var id: String = String(k).substr(4)
		game._thing(k, NOI[id][0], Vector2(ban["spots"][k][0], ban["spots"][k][1]), id if NOI[id][1] != "" and game.art.spr.has(id) else "")

func nhip() -> void:             # moi khung hinh, main._process goi
	var a = game.arena
	if a.fighting != _danh:
		if _danh and not game.training:
			_het_tran()
		_danh = a.fighting
	if o() and not a.fighting:
		var t := thuoc()
		_di_tiep()
		game.goal = "Phố chợ trên mây" if t.is_empty() else "Phố chợ trên mây  ·  %s còn %d trận" % [THUOC[t["id"]]["ten"], int(t["con"])]

func _di_tiep() -> void:         # bam "Di" o bang nhiem vu luc dang trong pho: ve cho cu roi chay tiep toi do
	if not game.tu.chay or game.busy:
		return
	var d: Array = game.nang.dich(game.nang.dan)
	if d.is_empty() or d[0] == "" or d[0] == PHONG:
		return
	await ve()
	if not o():
		game.tu.bat_chay()

func noi_vat(id: String) -> void:      # bam noi chuyen canh mot nguoi
	mo(id.substr(4))

func mo(id: String) -> void:
	if id == "ve":
		ve.call_deferred()
		return
	if id in TRO:
		if game.bht_choi != null:
			game.bht_choi.mo(id)
		else:
			game.tu.bao("%s đang dựng, mai ghé lại nhé." % NOI[id][0], 3.5)
		return
	_bang().mo(id)

func mo_ds() -> void:            # bang chi duong
	if o() and not game.arena.fighting:
		_bang().mo("ds")

func _bang():
	if bang == null:
		bang = load("res://bht_bang.gd").new()
		bang.game = game
		bang.b = self
	return bang

func chay_toi(id: String) -> void:     # tu chay toi, toi noi thi tu mo bang
	game.nang.dan = "ban:bht_" + id
	game.nang._line_t = -1.0
	game.tu.bat_chay()

# ---------- gui ----------
func co(loai: String, id: String) -> int:
	return int(game.st["items"].get(id, 0)) if loai == "do" else game.nang.n(loai, id)

func them(loai: String, id: String, n: int) -> void:
	if loai != "do":
		game.nang.add(loai, id, n)
		return
	if not game.st["items"].has(id):
		game.tui.moi[id] = true
	game.st["items"][id] = co("do", id) + n
	if game.DO.all[id]["o"] == "an" and game.st["wear"].get("an", "") == "":
		game.st["wear"]["an"] = id
	game._sum()

func ten(loai: String, id: String) -> String:
	return game.kho.ten(id) if loai == "do" else game.nang.ten_cua(loai, id)

# ---------- mua ----------
func gia_mua(loai: String, id: String) -> int:
	return GIA_VL[id] if loai == "vl" else GIA_DA[int(id.right(1))]

func mua(loai: String, id: String, n: int) -> bool:
	if n < 1 or game.arena.fighting or not game.kho.tra(gia_mua(loai, id) * n):
		return false
	them(loai, id, n)
	game._save()
	return true

# ---------- ban ----------
func gia_ban(loai: String, id: String) -> int:       # gia mot cai; 0 la khong mua
	match loai:
		"vl": return 0 if id in BUA or id in ["loi", "manh"] else maxi(1, GIA_VL.get(id, 0) / 5)
		"da": return BAN_DA[int(id.right(1))]
		"do":
			var d: Dictionary = game.DO.all[id]
			if d["gid"] in KHONG_BAN:
				return 0
			return BAN_AN[d["cap"]] if d["o"] == "an" else int(BAN_DO[d["cap"]] * (1.0 + 0.4 * d["he"].size()))
	return 0

func deo(id: String) -> bool:
	return game.st["wear"].values().has(id)

func ban_duoc(loai: String, id: String) -> int:      # ban duoc nhieu nhat bao nhieu; mon dang deo thi giu lai mot
	if gia_ban(loai, id) <= 0:
		return 0
	var n := co(loai, id)
	return maxi(0, n - 1) if loai == "do" and game.DO.all[id]["o"] != "an" and deo(id) else n

func can_hoi(loai: String, id: String, n: int) -> String:      # loi nhac truoc khi ban; "" la ban luon
	if loai == "da" and id.right(1) == "4":
		return "Đá Thánh phải nung bằng Lõi Thần, tiệm không bán lại."
	if loai != "do" or n < co("do", id):
		return ""
	var d: Dictionary = game.DO.all[id]
	if game.kho.cap_dap(id) > 0:
		return "Món này đã đập tới +%d. Bán là mất luôn cấp đập." % game.kho.cap_dap(id)
	if d["o"] != "an" and game.kho.giu_lai(id):
		return "Món này có hệ hoặc đang nằm trong bộ đồ lưu sẵn."
	if _giu_truyen(id):
		return "Món này dùng để mở ải sự tích hoặc khắc boss. Bán rồi khó kiếm lại."
	return "Đây là món cuối cùng, cấp %s." % game.DO.CAP[d["cap"]] if d["cap"] >= 3 else ""

func ban_di(loai: String, id: String, n: int) -> int:      # tra ve so xu nhan duoc
	n = mini(n, ban_duoc(loai, id))
	if n < 1 or game.arena.fighting:
		return 0
	var xu := gia_ban(loai, id) * n
	if loai == "do":
		for i in n:
			game.nang.bot(id)
		if deo(id) and co("do", id) < 1:      # chi do an: het thi doi mon khac
			game.kho.doi_mon()
	else:
		game.nang.add(loai, id, -n)
	game.kho.them_xu(xu, false)
	game._sum()
	game.tien.loc()
	game._save()
	return xu

func _giu_truyen(id: String) -> bool:
	var g: String = game.DO.gid(id)
	return game.nang.AI.has(g) and not game.st["ai"].has(g) or game.nang.KHAC.has(g)

# do du mot cap de ban ca loat: khong dung mon dang deo, da dap, co he, trong bo luu san, mon mo ai, mon manh hon do dang mang
func du_ban(cap: int) -> Array:
	var con := {}
	return game.spare(cap).filter(func(id: String) -> bool:
		con[id] = int(con.get(id, 0)) + 1
		if gia_ban("do", id) <= 0:
			return false
		var cuoi_cung: bool = con[id] >= co("do", id) and not deo(id)
		return not cuoi_cung or not _giu_truyen(id) and game.tien.hon(id) <= 0)

func gia_loat(cap: int) -> int:
	return du_ban(cap).reduce(func(t: int, id: String) -> int: return t + gia_ban("do", id), 0)

func ban_loat(cap: int) -> int:
	if game.arena.fighting:
		return 0
	var ds := du_ban(cap)
	var xu := 0
	for id in ds:
		xu += gia_ban("do", id)
		game.nang.bot(id)
	game.kho.them_xu(xu, false)
	game._sum()
	game._save()
	return xu

# ---------- hang hiem moi ngay ----------
func ngay() -> int:
	return int(game.st.get("ngay", 1))

func hang() -> Array:            # doi moi moi ngay trong game; cung mot ngay thi hang khong doi
	var d := du()
	if typeof(d.get("hang")) == TYPE_DICTIONARY and int(d["hang"]["ngay"]) == ngay():
		return d["hang"]["ds"]
	if not d.has("mam"):
		d["mam"] = game.kho.r.randi() % 1000000
	var r := RandomNumberGenerator.new()
	r.seed = hash("%d/%d" % [int(d["mam"]), ngay()])
	var ds: Array = []
	var s := int(game.st["stage"])
	for cap in [3, 3, 4 if s >= 12 and r.randf() < 0.5 else 2]:
		var pool: Array = game.DO.goc.keys().filter(func(k: String) -> bool: return game.DO.goc[k]["cap"] == cap and game.DO.goc[k]["o"] != "an" and not ds.any(func(x: Dictionary) -> bool: return game.DO.gid(x["id"]) == k))
		var id: String = game.DO.gieo_he(pool[r.randi() % pool.size()], r, 2.0)
		ds.append({"loai": "do", "id": id, "n": 1, "gia": int(GIA_DO[cap] * (1.0 + 0.45 * game.DO.all[id]["he"].size()) * r.randf_range(0.9, 1.15) / 10.0) * 10, "het": false})
	var he: Array = game.DO.HE.keys()
	ds.append({"loai": "da", "id": he[r.randi() % 5] + "3", "n": 1, "gia": 420, "het": false})
	var vl: Array = [["hon", 3, 230], ["keo", 2, 200], ["giu", 2, 400], ["mai", 6, 220], ["sen", 5, 180]]
	for i in 2:
		var x: Array = vl.pop_at(r.randi() % vl.size())
		ds.append({"loai": "vl", "id": x[0], "n": x[1], "gia": x[2], "het": false})
	if game.st["vo"].size() > 0:
		ds.append({"loai": "trang", "id": game.st["vo"][r.randi() % game.st["vo"].size()], "n": 3, "gia": 150, "het": false})
	d["hang"] = {"ngay": ngay(), "ds": ds}
	return ds

func mua_hiem(i: int) -> bool:
	var ds := hang()
	if i < 0 or i >= ds.size() or ds[i]["het"] or game.arena.fighting or not game.kho.tra(int(ds[i]["gia"])):
		return false
	ds[i]["het"] = true
	them(ds[i]["loai"], ds[i]["id"], int(ds[i]["n"]))
	game._save()
	return true

# ---------- doi vat ----------
func ti_le(dua: String, lay: String) -> Array:       # [dua bao nhieu, duoc bao nhieu]; Phu Ong an mot phan ba
	var a := float(GIA_VL[dua])
	var c := float(GIA_VL[lay]) * 1.5
	return [1, int(a / c)] if a >= c else [ceili(c / a), 1]

func doi(dua: String, lay: String, lan: int) -> bool:
	if dua == lay or lan < 1 or game.arena.fighting or not dua in DOI or not lay in DOI:
		return false
	var t := ti_le(dua, lay)
	if co("vl", dua) < t[0] * lan:
		return false
	game.nang.add("vl", dua, -t[0] * lan)
	game.nang.add("vl", lay, t[1] * lan)
	game._save()
	return true

# ---------- nau an ----------
func noi_duoc(id: String) -> int:                    # du nguyen lieu cho bao nhieu noi
	return CONG_THUC[id].reduce(func(m: int, x: Array) -> int: return mini(m, co("vl", x[0]) / int(x[1])), 99)

func nau(id: String, noi: int) -> int:               # tra nguyen lieu, nhan ngay phan co ban; thuong canh lua cong sau
	if noi < 1 or noi > noi_duoc(id) or game.arena.fighting:
		return 0
	for x in CONG_THUC[id]:
		game.nang.add("vl", x[0], -x[1] * noi)
	them("do", id, MOI_NOI * noi)
	game.bht_choi.viec("nau", noi)
	du()["nau"] = int(du().get("nau", 0)) + noi
	game._save()
	return MOI_NOI * noi

func thuong_lua(id: String, noi: int, trung: int) -> int:     # canh lua trung hai nhip: them mot phan moi noi, ca ba: them hai
	var n := noi * maxi(0, trung - 1)
	if n > 0:
		them("do", id, n)
		game._save()
	return n

# ---------- thay thuoc ----------
func _thang(o: String) -> Dictionary:
	var t = du().get(o, {})
	return t if typeof(t) == TYPE_DICTIONARY and THUOC.has(t.get("id", "")) and int(t.get("con", 0)) > 0 else {}

func thuoc() -> Dictionary:
	return _thang("thuoc")

func ds_thuoc() -> Array:                            # cac thang dang ngam, nhieu nhat hai
	return ["thuoc", "thuoc2"].map(_thang).filter(func(t: Dictionary) -> bool: return not t.is_empty())

static func hop(a: String, c: String) -> int:        # 1 hop vi, -1 ky nhau, 0 khong lien quan
	var x: String = VI[a]
	var y: String = VI[c]
	return 1 if SINH[x] == y or SINH[y] == x else (-1 if KHAC_VI[x] == y or KHAC_VI[y] == x else 0)

func he_thuoc() -> float:
	var t := ds_thuoc()
	return [0.5, 1.0, 1.25][hop(t[0]["id"], t[1]["id"]) + 1] if t.size() == 2 else 1.0

func gia_thuoc(id: String, dac := false) -> Array:   # [[loai, ma, so]...]
	var k := 3 if dac else 1
	var t: Dictionary = THUOC[id]
	return t["vl"].map(func(x: Array) -> Array: return ["vl", x[0], x[1] * k]) if t.has("vl") else [["xu", "xu", t["gia"] * k]]

func du_thuoc(id: String, dac := false) -> bool:
	return gia_thuoc(id, dac).all(func(x: Array) -> bool: return (game.kho.xu() if x[0] == "xu" else co("vl", x[1])) >= x[2])

func o_uong(id: String) -> String:                   # uong vao cho nao: thang dang ngam, cho trong, hay thang sap het
	var a := _thang("thuoc")
	var c := _thang("thuoc2")
	if a.get("id", "") == id or a.is_empty() and c.get("id", "") != id:
		return "thuoc"
	if c.is_empty() or c["id"] == id:
		return "thuoc2"
	return "thuoc" if int(a["con"]) <= int(c["con"]) else "thuoc2"

func uong(id: String, dac := false) -> bool:
	if game.arena.fighting or not du_thuoc(id, dac):
		return false
	for x in gia_thuoc(id, dac):
		if x[0] == "xu":
			game.kho.tra(x[2])
		else:
			game.nang.add("vl", x[1], -x[2])
	du()[o_uong(id)] = {"id": id, "con": TRAN_THUOC, "dac": dac}
	game._sum()
	game._save()
	return true

func so_thuoc(t: Dictionary) -> Dictionary:          # chi so that cua mot thang dang ngam
	var ra := {}
	for k in THUOC[t["id"]]["so"]:
		ra[k] = THUOC[t["id"]]["so"][k] * (DAC if t.get("dac", false) else 1.0) * he_thuoc()
	return ra

func cong_vao(gear: Dictionary) -> void:             # main._sum goi
	for t in ds_thuoc():
		var so := so_thuoc(t)
		for k in so:
			gear[k] = gear.get(k, 0.0) + so[k]

func _het_tran() -> void:
	du()["tran"] = int(du().get("tran", 0)) + 1
	game.cuoi.het_tran()
	for o in ["thuoc", "thuoc2"]:
		var t := _thang(o)
		if t.is_empty():
			continue
		t["con"] = int(t["con"]) - 1
		if t["con"] <= 0:
			du().erase(o)
			game.tu.bao("%s đã hết tác dụng." % THUOC[t["id"]]["ten"], 3.0)
			game._sum()

const PHAT_TRAN := 3             # giua hai lan phat phai danh chung nay tran, khoi ngu lien tuc de lay bua

func phat_duoc() -> bool:
	return not du().has("phat") or int(du()["phat"]) != ngay() and int(du().get("tran", PHAT_TRAN)) >= PHAT_TRAN

func cho_phat() -> String:       # chu tren nut khi chua nhan duoc
	return "Mai quay lại nhận tiếp" if int(du()["phat"]) == ngay() else "Đánh thêm %d trận nữa" % (PHAT_TRAN - int(du().get("tran", 0)))

func phat() -> bool:             # moi ngay mot la bua ho menh, doi bung thi them ba phan com
	if not phat_duoc():
		return false
	du()["phat"] = ngay()
	du()["tran"] = 0
	them("vl", "ho", 1)
	if game.kho.tong_an() < 6:
		them("do", "com1", 3)
	game._save()
	return true

func bat_mach() -> Array:        # [[tot hay khong, loi], ...]: nhin nguoi ma khuyen
	var st: Dictionary = game.st
	var w: Dictionary = st["wear"]
	var out: Array = []
	var trong: Array = game.DO.O.filter(func(k: String) -> bool: return w.get(k, "") == "" and k != "an")
	if not trong.is_empty():
		out.append([false, "Chưa đeo gì ở ô %s. Có là hơn không." % ", ".join(trong.map(func(k: String) -> String: return String(game.DO.TEN_O[k]).to_lower()))])
	var hon: Dictionary = game.tui.manh_nhat()
	hon.erase("an")
	if not hon.is_empty():
		out.append([false, "Trong gùi có %d món tốt hơn đồ đang mang. Mở Túi đồ, bấm “Đeo đồ mạnh nhất”." % hon.size()])
	var an: int = game.kho.tong_an()
	if an < 8:
		out.append([false, "Còn %d phần ăn. Qua bếp Ông Táo nấu vài nồi đã." % an])
	var lo := 0
	for k in game.DO.O_HE:
		if w.get(k, "") != "":
			lo += game.nang.LO[game.DO.all[w[k]]["cap"]] - st["kham"].get(w[k], []).size()
	if lo > 0:
		out.append([false, "Đồ đang mang còn %d lỗ khảm trống. Ghé tiệm đá xem sao." % lo])
	if game.nang.du_mau() < 5:
		out.append([false, "Mới có %d/5 màu đá. Đủ năm màu: sát thương +8%%, máu +15." % game.nang.du_mau()])
	var yeu := ""
	for k in game.DO.O_HE:
		if w.get(k, "") != "" and game.DO.all[w[k]]["cap"] >= 2 and game.kho.cap_dap(w[k]) < 4 and (yeu == "" or game.kho.cap_dap(w[k]) < game.kho.cap_dap(yeu)):
			yeu = w[k]
	if yeu != "":
		out.append([false, "%s mới +%d. Dưới +4 hụt cũng không tụt, cứ yên tâm đập." % [game.DO.all[yeu]["ten"], game.kho.cap_dap(yeu)]])
	if co("vl", "ho") + co("vl", "luc") < 1:
		out.append([false, "Trong gùi không có Bùa Hộ Mệnh hay Bùa Sức Voi. Gặp boss dễ thiệt."])
	if out.is_empty():
		out.append([true, "Mạch khỏe, đồ đủ, bụng no. Không có gì để chữa."])
	return out

# ---------- thu cuoi ----------
func mua_thu(id: String) -> bool:
	var g: int = game.cuoi.DS[id]["gia"]
	if g <= 0 or game.cuoi.co(id) or game.arena.fighting or not game.kho.tra(g):
		return false
	return game.cuoi.them(id)
