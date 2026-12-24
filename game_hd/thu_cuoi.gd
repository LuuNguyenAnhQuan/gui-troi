extends RefCounted
# Muoi thu cuoi. Cuoi thi di nhanh ngoai tran; vao tran thi xuong dat, nhung con dang cuoi van cho mot chut suc.
var game

# hinh c_<id>: hai khung chay. cao = yen cao bao nhieu; so = chi so cho Khoi
const DS := {
	"trau": {"ten": "Trâu Vàng Hồ Tây", "toc": 30, "so": {"mau": 10}, "cao": 9, "gia": 800, "loi": "Nghe tiếng chuông tưởng mẹ gọi, trâu chạy từ phương Bắc sang, giẫm sụt đất thành Hồ Tây.", "o": "Mua ở Chuồng Thú Trời"},
	"ga": {"ten": "Gà Chín Cựa", "toc": 35, "so": {"chi": 3}, "cao": 10, "gia": 1500, "loi": "Vua Hùng thứ mười tám đòi sính lễ một đôi. Con này trốn, không chịu đi hỏi vợ giùm ai.", "o": "Mua ở Chuồng Thú Trời"},
	"voi": {"ten": "Voi Chín Ngà", "toc": 28, "so": {"mau": 25, "do": 2}, "cao": 14, "gia": 3000, "loi": "Chín chiếc ngà, đi tới đâu cây rạp tới đó. Hiền, chỉ sợ mỗi con chuột.", "o": "Mua ở Chuồng Thú Trời"},
	"ngua": {"ten": "Ngựa Chín Hồng Mao", "toc": 50, "so": {"toc": 4}, "cao": 10, "gia": 4500, "loi": "Chín cái bờm đỏ như lửa. Sơn Tinh dắt tới trước lúc gà gáy nên cưới được Mỵ Nương.", "o": "Mua ở Chuồng Thú Trời"},
	"ho": {"ten": "Bạch Hổ", "toc": 50, "so": {"cong": 5}, "cao": 9, "gia": 0, "loi": "Thần giữ phương Tây, hệ Kim. Đi không nghe tiếng chân.", "o": "Lên tầng 10 Tháp Chín Tầng Mây"},
	"rua": {"ten": "Rùa Vàng", "toc": 32, "so": {"do": 5, "mau": 15}, "cao": 9, "gia": 0, "loi": "Ai bảo rùa chậm? Hồi An Dương Vương xây Loa Thành, nó từ phía đông bơi tới, vừa sáng đã có mặt.", "o": "Câu đủ 12 loài ở Ao Vạn Giới"},
	"sat": {"ten": "Ngựa Sắt Phù Đổng", "toc": 58, "so": {"cong": 4, "mau": 15}, "cao": 11, "gia": 0, "loi": "Phun lửa cháy vàng cả bụi tre. Gióng về trời rồi, ngựa nhớ đường làng nên quay lại.", "o": "Lên tầng 20 Tháp Chín Tầng Mây"},
	"lan": {"ten": "Kỳ Lân", "toc": 55, "so": {"goi": 8, "mau": 20}, "cao": 11, "gia": 0, "loi": "Không giẫm lên cỏ non, không giẫm lên sâu bọ. Chỉ hiện ra khi thiên hạ yên.", "o": "Trúng ô quý nhất ở Vòng Quay Trăng Sao"},
	"phuong": {"ten": "Phượng Hoàng Lửa", "toc": 65, "so": {"cong": 6, "khi": 8}, "cao": 12, "bay": true, "gia": 0, "loi": "Chỉ đậu cây ngô đồng, chỉ uống nước suối ngọt. Đậu xuống vai ai thì người ấy ấm cả mùa đông.", "o": "Hạ boss săn bậc 5, 6 (hiếm)"},
	"rong": {"ten": "Rồng Vàng Thăng Long", "toc": 75, "so": {"cong": 8, "mau": 30, "chi": 4}, "cao": 13, "bay": true, "gia": 0, "loi": "Vua Lý Thái Tổ dời đô, thuyền vừa cập bến thì thấy nó bay lên. Kinh đô từ đó tên là Thăng Long.", "o": "Lên tầng 30 Tháp Chín Tầng Mây"}}

const TOI_DA := 10
const MOI_CAP := 0.06        # moi cap them chung nay phan suc goc
const NO := [10, 4]          # an mon thich, an mon thuong
# mon thich va net rieng (cap 5 mot lan, cap 10 gap doi)
const NUOI := {
	"trau": ["rau", "Lì đòn", {"mau": 8}], "ga": ["nep", "Mắt tinh", {"chi": 1}], "voi": ["mat", "Da dày", {"do": 1}], "ngua": ["nep", "Bền sức", {"hoi": 2}],
	"ho": ["thit", "Vồ mồi", {"cong": 2}], "rua": ["ca", "Mai cứng", {"do": 1}], "sat": ["dong", "Phun lửa", {"cong": 2}], "lan": ["nam", "Điềm lành", {"goi": 3}],
	"phuong": ["tieu", "Lông lửa", {"khi": 4}], "rong": ["sen", "Uy rồng", {"chi": 2}]}

var hien := false            # dang ngoi tren lung

func dang() -> String:
	return game.st.get("cuoi", "")

func co(id: String) -> bool:
	return game.st["thu"].has(id)

func _nuoi(id: String) -> Array:             # [cap, no]
	if typeof(game.st.get("thu_nuoi")) != TYPE_DICTIONARY:
		game.st["thu_nuoi"] = {}
	var a = game.st["thu_nuoi"].get(id)
	return [clampi(int(a[0]), 0, TOI_DA), maxi(0, int(a[1]))] if typeof(a) == TYPE_ARRAY and a.size() == 2 else [0, 0]

func cap(id: String) -> int:
	return _nuoi(id)[0]

func no(id: String) -> int:
	return _nuoi(id)[1]

func can(id: String) -> int:                 # can an chung nay de len cap ke
	return 40 + 40 * cap(id)

func chi_so(id: String, c := -1) -> Dictionary:       # chi so o cap c (mac dinh: cap dang co)
	c = cap(id) if c < 0 else c
	var ra := {}
	for k in DS[id]["so"]:
		ra[k] = DS[id]["so"][k] * (1.0 + MOI_CAP * c)
	if c >= 5:
		for k in NUOI[id][2]:
			ra[k] = ra.get(k, 0.0) + NUOI[id][2][k] * (2 if c >= TOI_DA else 1)
	return ra

func toc(id: String) -> int:
	return DS[id]["toc"] + cap(id)

func them_no(id: String, n: int) -> int:     # tra ve so cap vua len
	var a := _nuoi(id)
	var len := 0
	a[1] += n
	while a[0] < TOI_DA and a[1] >= 40 + 40 * a[0]:
		a[1] -= 40 + 40 * a[0]
		a[0] += 1
		len += 1
	if a[0] >= TOI_DA:
		a[1] = 0
	game.st["thu_nuoi"][id] = a
	if len > 0:
		game._sum()
	return len

func an_duoc(id: String) -> Array:           # mon thich dung dau
	var ds: Array = game.kho.NAU.duplicate()
	ds.erase(NUOI[id][0])
	ds.push_front(NUOI[id][0])
	return ds

func cho_an(id: String, vl: String, n: int) -> int:      # -1: khong cho duoc; con lai: so cap vua len
	var moi: int = NO[0] if vl == NUOI[id][0] else NO[1]
	if not co(id) or cap(id) >= TOI_DA or not an_duoc(id).has(vl) or game.arena.fighting:
		return -1
	var du := 0
	for c in range(cap(id), TOI_DA):
		du += 40 + 40 * c
	n = mini(mini(n, game.nang.n("vl", vl)), ceili(float(du - no(id)) / moi))
	if n < 1:
		return -1
	game.nang.add("vl", vl, -n)
	var len := them_no(id, moi * n)
	game.bht_choi.viec("nuoi", n)
	game._save()
	return len

func het_tran() -> void:                     # danh xong mot tran: con dang cuoi cung khon them
	if dang() != "":
		them_no(dang(), 2)

func cong_vao(gear: Dictionary) -> void:
	if dang() != "":
		var so := chi_so(dang())
		for k in so:
			gear[k] = gear.get(k, 0.0) + so[k]

func them(id: String) -> bool:               # duoc mot con moi
	if co(id):
		return false
	game.st["thu"].append(id)
	if dang() == "":
		game.st["cuoi"] = id
	game._sum()
	game._save()
	return true

func chon(id: String) -> void:               # "" la di bo
	if game.arena.fighting or id != "" and not co(id):
		return
	game.st["cuoi"] = id
	game._sum()
	game._save()

func bat() -> bool:                          # luc nay co dang cuoi khong
	var a = game.arena
	return dang() != "" and not a.fighting and not game.training and not a.cuoi() and game.room != ""

func nhanh() -> float:
	return 1.0 + toc(dang()) / 100.0 if bat() else 1.0

func ke() -> void:                           # nut ngoai man hinh: len lung hoac xuong
	if game.st["thu"].is_empty():
		game.tu.bao("Chưa có thú cưỡi. Chuồng Thú Trời ở Phố Chợ Mây có bán.", 3.0)
		return
	if dang() != "":
		game.st["cuoi_cu"] = dang()
		chon("")
	else:
		var c: String = game.st.get("cuoi_cu", "")
		chon(c if co(c) else game.st["thu"][-1])
	game.sfx("ne")

# ve thu duoi chan Khoi; goi tu arena._draw_hero, tra ve do cao cho ngoi
func ve(c: CanvasItem, p: Vector2, trai: bool, di: bool, t: float) -> float:
	return ve_con(c, dang(), p, trai, di, t)

func ve_con(c: CanvasItem, id: String, p: Vector2, trai: bool, di: bool, t: float) -> float:
	var d: Dictionary = DS[id]
	var nay := 0.0
	if d.has("bay"):
		nay = 5.0 + sin(t * 4.0) * 2.0
	elif di:
		nay = absf(sin(t * 11.0)) * 1.5
	game.shadow(c, p + Vector2(0, 12), 1.8 if nay < 4.0 else 1.4)
	if cap(id) >= TOI_DA:                    # nuoi toi cap cuoi: vong sang duoi chan
		for i in 8:
			var g := t * 1.6 + i * TAU / 8.0
			c.draw_circle(p + Vector2(cos(g) * 24.0, 13.0 + sin(g) * 7.0), 1.6, Color(1, 0.88, 0.45, 0.55 + 0.4 * sin(t * 5.0 + i)))
	game.art.draw(c, "c_" + id, p + Vector2(0, 17.0 - nay), int(t * (9.0 if di else 2.5)), 0, trai)
	return d["cao"] + nay

func ve_truoc(_c: CanvasItem, _p: Vector2, _trai: bool, _di: bool, _t: float) -> void:      # cho con nao can phan che truoc chan
	pass

func ve_vet(c, p: Vector2, trai: bool, di: bool, t: float) -> void:      # vet sau chan, moi con mot kieu
	if not di:
		return
	var s := 1.0 if trai else -1.0
	for i in 4:
		var k := fposmod(t * 2.2 + i * 0.25, 1.0)
		var q := p + Vector2(s * (14.0 + 22.0 * k), 12.0 - 8.0 * k * (0.5 + 0.5 * sin(i * 2.0)))
		var kieu: Array = {"sat": ["lua", Color("#ff9a3a")], "phuong": ["lua", Color("#ffb03a")], "ngua": ["lua", Color("#ff6a4a")], "rong": ["sao", Color("#ffe27a")], "lan": ["sao", Color("#8ff0d0")], "ho": ["sao", Color("#dfe8ff")], "rua": ["giot", Color("#8fdcff")]}.get(dang(), ["bui", Color("#cbb894")])
		c.hu.spr(kieu[0], q, k * 4.0 + i, 0.9 - 0.4 * k, Color(kieu[1], 0.8 * (1.0 - k)))
