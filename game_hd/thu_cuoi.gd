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

var hien := false            # dang ngoi tren lung

func dang() -> String:
	return game.st.get("cuoi", "")

func co(id: String) -> bool:
	return game.st["thu"].has(id)

func cong_vao(gear: Dictionary) -> void:
	if dang() != "":
		for k in DS[dang()]["so"]:
			gear[k] = gear.get(k, 0.0) + float(DS[dang()]["so"][k])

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
	return 1.0 + DS[dang()]["toc"] / 100.0 if bat() else 1.0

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
