extends RefCounted
# Bai tu kiem chuong 7. main.gd goi: await load("res://thu7.gd").new().chay(self, part)
# ch7 = kiem tung luat; ch7a..ch7e = may tu choi tung doan, doan cuoi la boss.

const VUNG := ["benngan", "chanthanh", "bentrang", "tayho"]
const BAN := {"nguulang": [37, "benngan"], "manhkh": [38, "chanthanh"], "moclan": [38, "chanthanh"], "banha": [39, "bentrang"], "truongchi": [39, "bentrang"], "bachxa": [40, "tayho"], "chucanh": [40, "tayho"]}
const QUAI := ["saoroi", "caithanh", "gianhan", "thuytoc", "giatran", "loiphong"]
const DIEM := {"benngan": ["nguulang", "caudau"], "chanthanh": ["manhkh", "moclan"], "bentrang": ["banha", "truongchi"], "tayho": ["bachxa", "thap", "chucanh", "thu_b"]}
const DAY := {"chanthanh": ["doan", 4], "bentrang": ["day", 5], "tayho": ["co", 3]}
const BUOC := 1.0 / 60.0
var g                            # main.gd
var a                            # arena
var v7                           # viec7.gd dang chay trong arena
var ket: Array = []              # ket qua cac tran: true thang, false thua

func chay(game, part: String) -> void:
	g = game
	a = game.arena
	g.st = g._new_state()
	g.st["stage"] = 37
	g.st["vo"] = g.VO.ORDER.duplicate()
	g.st["mon"] = "hoa"
	g.st["party"] = ["coc", "gau", "phuc"]
	g.st["call"] = ["ong", "cua", "cop", "giong", "son", "tiem", "vua", "my", "so", "tam", "sanh", "lieu", "chu", "tan", "su", "ly", "khoai", "vong", "cuoi", "hanh", "tolich", "thandc", "nuong", "mye", "thuta", "damsan", "om", "dit", "ailac", "tho", "dnoi", "nuoa", "banco", "khoaphu", "haunghe", "tinhve", "daivu", "hinhthien", "congc"]
	g.st["items"].merge({"riu4": 1, "to4": 1, "chung2": 1}, true)
	g.st["wear"].merge({"vu": "riu4", "ao": "to4"}, true)
	if part != "ch7":
		await _choi(part)
		return
	g.st["wear"] = g.DO.DAU.duplicate()
	g.st["party"] = []
	v7 = a.get("v7")
	dat(v7 != null, "arena co viec7")
	g.busy = true
	g.set_process(false)
	var nghe := func(w: bool) -> void: ket.append(w)
	a.finished.connect(nghe)
	_ban_do()
	_ban_va_quai()
	if v7 != null:
		_qua()
		_thanh()
		_dan()
		_cotien()
		_dotrang()
		_kieu()
		_tran()
		_boss()
	_goi_ban()
	a._end(false)
	a.finished.disconnect(nghe)
	g.set_process(true)

func dat(ok: bool, s: String) -> void:
	g._check(ok, s)

func run(s: float) -> void:
	for i in maxi(1, roundi(s * 60.0)):
		a.step(BUOC)

# mo mot tran nhu fight() nhung de bai kiem tu buoc tung nhip
func mo(at: Vector2, w: Array, j: Dictionary) -> void:
	a._end(false)
	a.ROOM = Rect2(6, 12, g.maps[g.room]["w"] - 12, g.maps[g.room]["h"] - 20)
	if j.get("kind", "") in ["thanh", "kieu"]:
		g.lock = Rect2()
	else:
		g.lock = Rect2(g._cam_at(at), Vector2(480, 270))
		g.cam = g.lock.position
		a.ROOM = Rect2(g.lock.position + Vector2(12, 34), Vector2(456, 218)).intersection(a.ROOM)
	a.hero["pos"] = at + Vector2(0, 24)
	a.begin(w, j.duplicate(true))
	a.move = Vector2.ZERO
	tran()
	a.job["moi_t"] = 999.0            # khong cho quai keo toi them trong luc kiem
	ket.clear()

func viec(at: Vector2, j: Dictionary) -> void:       # mo viec roi don quai, chi con luat choi
	mo(at, [[]], j)
	a.foes.clear()

func bam() -> void:                   # bam danh mot cai
	tran()
	a.want_atk = 0.1
	a.step(BUOC)

func tran() -> void:                  # go bo moi lop che chan
	for x in ["inv", "safe", "stun", "guard", "armor", "tro", "flash"]:
		a.hero[x] = 0.0
	a.hero["knock"] = Vector2.ZERO
	a.hero["state"] = ""
	a.freeze = 0.0

func dung(p: Vector2) -> void:
	a.hero["pos"] = p
	a.hero["knock"] = Vector2.ZERO

func thang(s: String) -> void:
	dat(ket == [true] and not a.fighting, s + " %s" % [ket])

func thua(s: String) -> void:
	dat(ket == [false] and not a.fighting, s + " %s" % [ket])

func vao(r: String, k: String) -> Vector2:
	var p: Vector2 = g.spot_of(r, k)
	g.enter(r, p)
	return p

func ds(r: String) -> Array:          # doan tuong, day dan, co tien
	return g.maps[r][DAY[r][0]].map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))

func them(k: String, p: Vector2) -> Dictionary:       # tu goi mot con quai dung im
	a._spawn(k, p)
	var f: Dictionary = a.foes[-1]
	f["pos"] = p
	f["khungroi"] = true
	f["stun"] = 99.0
	return f

func trau(f: Dictionary) -> void:
	f["max"] = 99999.0
	f["hp"] = 99999.0

func do_don(f: Dictionary) -> float:  # suc mot don trung binh
	var t := 0.0
	for i in 12:
		var h0: float = f["hp"]
		a.hero["state"] = "chem"
		a._hurt(f, 100.0, "Kim", Vector2.ZERO)
		t += (h0 - f["hp"]) / 12.0
	a.hero["state"] = ""
	return t

# ---------- ban do ----------
func loang(r: String) -> Dictionary:       # moi o di toi duoc tu diem vao
	var m: Dictionary = g.maps[r]
	var s: Array = m["solid"]
	var c := Vector2i(int(m["start"][0]) >> 3, int(m["start"][1] + 7) >> 3)
	var da := {c: true}
	var cho: Array = [c]
	while not cho.is_empty():
		var q: Vector2i = cho.pop_back()
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n: Vector2i = q + d
			if n.x >= 0 and n.y >= 0 and n.y < s.size() and n.x < s[0].length() and s[n.y][n.x] != "1" and not da.has(n):
				da[n] = true
				cho.append(n)
	return da

func gan(da: Dictionary, x: float, y: float, r := 3) -> bool:
	var c := Vector2i(int(x) >> 3, int(y + 7.0) >> 3)
	for i in range(-r, r + 1):
		for j in range(-r, r + 1):
			if da.has(c + Vector2i(i, j)):
				return true
	return false

func _ban_do() -> void:
	for r in VUNG:
		dat(g.maps.has(r) and g.NODES.has(r), "co vung " + r)
		if not g.maps.has(r):
			continue
		var m: Dictionary = g.maps[r]
		var da := loang(r)
		var hong: Array = []
		for k in DIEM[r] + ["ruong1", "ruong2"]:
			if not m["spots"].has(k):
				hong.append("thieu diem " + k)
		for k in m["spots"]:
			if not gan(da, m["spots"][k][0], m["spots"][k][1]):
				hong.append(k)
			if k.begins_with("ruong") and not g.RUONG.has(r + k):
				hong.append(k + " khong co cap")
		if m["packs"].size() < 2:
			hong.append("chua du hai bai quai")
		for p in m["packs"]:
			if not gan(da, p["pos"][0], p["pos"][1], 0):
				hong.append("bai quai %s" % [p["pos"]])
			for w in p["waves"]:
				for k in w:
					if not a.FOES.has(k):
						hong.append("quai la " + k)
		dat(hong.is_empty(), "  %s: diem, ruong va bai quai deu toi duoc %s" % [r, hong])
		if DAY.has(r):
			var q2: Array = m.get(DAY[r][0], [])
			dat(q2.size() == DAY[r][1] and q2.all(func(q: Array) -> bool: return gan(da, q[0], q[1], 0)), "  %s: du %d cho %s va deu dung vao duoc" % [r, DAY[r][1], DAY[r][0]])
		for x in m["exits"]:
			var q: Array = x["rect"]
			var o: Dictionary = g.maps[x["to"]]
			var ve: bool = o["exits"].any(func(y: Dictionary) -> bool: return y["to"] == r)
			dat(ve and gan(da, q[0] + q[2] / 2.0, q[1] + q[3] / 2.0, 1) and gan(da, x["back"][0], x["back"][1], 0) and gan(loang(x["to"]), x["at"][0], x["at"][1], 0), "  loi %s sang %s: ra duoc, co loi ve" % [r, x["to"]])
		dat(g.troi.VUNG.has(r) and g.pl.BIMAT.has(r) and gan(da, g.pl.cho_bimat(r).x, g.pl.cho_bimat(r).y), "  %s: co thoi tiet, bi mat toi duoc" % r)
	var bc := loang("batchu")
	var sang: Array = g.maps["batchu"]["exits"].filter(func(x: Dictionary) -> bool: return x["to"] == "benngan")
	dat(sang.size() == 1 and gan(bc, sang[0]["back"][0], sang[0]["back"][1], 0), "Nui Bat Chu co loi sang Ben Song Ngan")
	if g.maps.has("tayho"):               # duong dua thu phai thong suot
		var th: Array = g.maps["tayho"]["solid"]
		var tac: Array = range(160, 1181, 8).filter(func(x: int) -> bool: return th[650 >> 3][x >> 3] == "1")
		dat(tac.is_empty(), "loi dua thu o Tay Ho thong tu dau toi cuoi %s" % [tac])
	dat(g.NODES.size() == 37, "ban do lon co 37 noi (%d)" % g.NODES.size())
	dat(g.pl.BIMAT.size() == 37, "co 37 bi mat (%d)" % g.pl.BIMAT.size())

func _ban_va_quai() -> void:
	for id in BAN:
		dat(a.FRIENDS.has(id) and g.art.spr.has(id) and a.hu.has_method("f_" + id), "ban %s: du lieu, hinh, hieu ung" % id)
		g.st["stage"] = BAN[id][0]
		g.enter(BAN[id][1], Vector2(g.maps[BAN[id][1]]["start"][0], g.maps[BAN[id][1]]["start"][1]))
		dat(g.things.any(func(t: Dictionary) -> bool: return t["id"] == id), "  gap %s o %s" % [id, BAN[id][1]])
	g.st["stage"] = 41
	g.enter("tayho", g.spot_of("tayho", "bachxa"))
	dat(g.things.any(func(t: Dictionary) -> bool: return t["id"] == "thap"), "buoc 41 co thap o Tay Ho")
	dat(a.FRIENDS.size() == 62, "du 62 ban (%d)" % a.FRIENDS.size())
	for k in QUAI:
		dat(a.FOES.has(k) and g.art.spr.has(k) and g.art.spr[k].has("white") and g.troi.QUAI.has(k), "quai %s: du lieu, hinh, ban chop trang, trang thai xau" % k)

# ---------- tung viec ----------
func _qua() -> void:
	vao("benngan", "nguulang")
	var c := Vector2(520, 340)
	var cau: Vector2 = g.spot_of("benngan", "caudau")
	viec(c, {"kind": "qua", "mid": c, "cau": cau})
	dat(a.ROOM.has_point(cau) and a.can_reach(cau) and a.job["need"] == 12, "qua: dau cau toi duoc, can 12 con")
	run(0.1)
	dat(a.job["chim"].size() == 4, "  co bon con qua dau trong san (%d)" % a.job["chim"].size())
	var om := func(n: int) -> void:       # cham vao n con qua, dung xa dau cau
		for i in n:
			tran()
			dung(c + Vector2(0, 70))
			a.job["chim"].push_front({"pos": a.hero["pos"], "t": 0.0})
			a.step(BUOC)
	om.call(3)
	dat(a.job["duoi"] == 3, "  cham vao thi qua bay theo thanh duoi")
	var tong: int = a.job["chim"].size()
	tran()
	a.hit_hero(8.0, Vector2.RIGHT)
	run(0.12)              # con khung lai mot chop
	dat(a.job["duoi"] == 0 and a.job["chim"].size() >= tong + 3, "  trung don thi ca dan tan, qua van con trong san")
	om.call(5)
	a.hero["hp"] = 50.0
	run(0.05)
	dung(cau)
	run(0.05)
	dat(a.job["done"] == 5 and a.job["duoi"] == 0 and a.hero["hp"] > 60.0, "  dan nam con ve dau cau thi duoc tinh va hoi mau")
	a.job["done"] = 11
	om.call(1)
	dung(cau)
	run(0.05)
	thang("  du muoi hai con thi thang")

func _thanh() -> void:
	var o := vao("chanthanh", "manhkh")
	var j := {"kind": "thanh", "mid": o, "doan": ds("chanthanh"), "nguoi": o}
	viec(o, j)
	a.job["de"] = 999.0
	var f := them("caithanh", o + Vector2(40, 30))
	f["max"] = 1000.0
	f["hp"] = 1000.0
	f["state"] = "rest"
	a.hero["state"] = "chem"
	a._hurt(f, 100.0, "Hỏa", Vector2.ZERO)
	dat(a.foes.has(f) and f["hp"] > 970.0, "thanh: linh chua vung roi thi danh gan nhu khong an thua (%.0f)" % f["hp"])
	f["state"] = "bao"
	a.hero["state"] = "chem"
	a._hurt(f, 100.0, "Hỏa", Vector2.ZERO)
	dat(not a.foes.has(f) and a.job["roi"] == 1, "  danh dung luc vung roi thi linh bo roi ma di")
	tran()
	dung(Vector2(a.job["pos"]) + Vector2(20, 20))
	var x0: float = a.job["pos"].x
	run(1.0)
	var gan_: float = a.job["pos"].x - x0
	dung(Vector2(a.job["pos"]) + Vector2(260, 60))
	x0 = a.job["pos"].x
	run(1.0)
	dat(gan_ > 30.0 and a.job["pos"].x - x0 < gan_ * 0.6, "  di canh thi nang di nhanh, bo xa thi nang di cham")
	a.job["i"] = 0
	a.job["pos"] = j["doan"][0]
	a.job["khoc"] = 0.0
	run(4.0)
	dat(a.job["i"] == 0 and a.job["khoc"] > 0.4, "  dung khoc o doan tuong")
	run(4.3)
	dat(a.job["i"] == 1, "  khoc tam giay thi do mot doan")
	a.job["hp"] = 100.0
	f = them("caithanh", Vector2(a.job["pos"]) + Vector2(30, 10))
	f["stun"] = 0.0
	f["side"] = 1.0
	for i in 60 * 14:
		if a.job["hp"] < 100.0:
			break
		dung(Vector2(a.job["pos"]) + Vector2(-90, 80))
		a.hero["safe"] = 1.0
		a.step(BUOC)
	dat(a.job["hp"] < 100.0, "  linh toi sat thi nang nan long")
	a.foes.clear()
	a.job["i"] = 3
	a.job["pos"] = j["doan"][3]
	a.job["khoc"] = 0.99
	run(0.3)
	thang("  do doan thu tu thi thang")
	viec(o, j)
	a.job["hp"] = 0.0
	run(0.05)
	thua("  long nang ve 0 thi thua")

func _dan() -> void:
	vao("bentrang", "banha")
	var c := Vector2(300, 280)
	var day := ds("bentrang")
	var j := {"kind": "dan", "mid": c, "day": day}
	viec(c, j)
	dat(day.all(func(q: Vector2) -> bool: return a.ROOM.has_point(q) and a.can_reach(q)), "dan: nam day deu toi duoc")
	var cho_nghe := func() -> void:       # doi gay mau xong
		for i in 60 * 12:
			if not a.fighting or not a.job["nghe"]:
				return
			a.step(BUOC)
	var gay := func(k: int) -> void:      # toi canh mot day roi bam DANH
		tran()
		dung(day[k])
		run(0.35)
		if a.fighting:
			bam()
	run(0.1)
	var dau: Array = a.job["chuoi"].duplicate()
	gay.call(dau[0])
	dat(a.job["sai"] == 0 and a.job["nghe"], "  dang gay mau ma bam thi khong tinh")
	cho_nghe.call()
	dat(not a.job["nghe"], "  gay mau xong thi toi luot Khoi")
	gay.call(dau[0])
	dat(a.job["k"] == 1 and a.job["sai"] == 0, "  gay dung day thi di tiep")
	gay.call((int(dau[1]) + 1) % 5)
	dat(a.job["sai"] == 1 and a.job["nghe"] and a.job["chuoi"] == dau, "  gay sai thi tinh mot lan, nghe lai chuoi cu")
	for v in 4:
		cho_nghe.call()
		if not a.fighting:
			break
		var ch: Array = a.job["chuoi"].duplicate()
		dat(ch.size() == 3 + v, "  chuoi thu %d co %d tieng" % [v + 1, ch.size()])
		for k in ch:
			gay.call(k)
	thang("  dung ca bon chuoi thi thang")
	viec(c, j)
	cho_nghe.call()
	a.job["sai"] = 3
	gay.call((int(a.job["chuoi"][0]) + 1) % 5)
	thua("  sai bon lan thi thua")

func _cotien() -> void:
	var ve := vao("tayho", "bachxa")
	var c := Vector2(320, 180)
	var co := ds("tayho")
	var j := {"kind": "cotien", "mid": c, "co": co, "ve": ve}
	viec(c, j)
	dat(a.job["hac"].size() == 3 and co.all(func(q: Vector2) -> bool: return a.ROOM.has_point(q) and a.can_reach(q)), "cotien: ba con hac, ba khom co deu toi duoc")
	a.job["hac"] = []
	dung(co[0])
	run(0.8)
	dat(not a.job["xong"][0], "  chua dung du lau thi chua hai duoc")
	run(0.7)
	dat(a.job["xong"][0], "  dung yen hon mot giay thi hai duoc")
	for k in [1, 2]:
		dung(co[k])
		run(1.5)
	dat(not a.job["xong"].has(false) and a.fighting and a.foes.is_empty(), "  du ba khom thi con phai mang ve, khong co quai")
	dung(ve)
	run(0.05)
	thang("  mang ve cho Bach To Trinh thi thang")
	viec(c, j)
	var dung_truoc := func(giay: float, lech: float) -> void:      # dung truoc mat (1) hoac sau lung (-1) con hac dau
		for i in roundi(giay * 60.0):
			if not a.fighting:
				return
			var x: Dictionary = a.job["hac"][0]
			a.job["hac"] = [x]
			dung(Vector2(x["pos"]) + Vector2(x["s"] * 28.0 * lech, 0))
			a.step(BUOC)
	dung_truoc.call(0.7, -1.0)
	dat(a.job["thay"] == 0 and a.job["ngo"] == 0.0, "  dung sau lung hac thi khong sao")
	dung_truoc.call(0.8, 1.0)
	dat(a.job["thay"] == 1 and a.fighting, "  dung truoc mat nua giay thi bi thay")
	a.job["thay"] = 2
	a.job["ngo"] = 0.0
	dung_truoc.call(1.0, 1.0)
	thua("  bi thay ba lan thi thua")

func _dotrang() -> void:
	vao("bentrang", "truongchi")
	var c := Vector2(720, 430)
	var j := {"kind": "dotrang", "mid": c}
	viec(c, j)
	dat(a.ROOM.has_point(a.job["nguon"]) and a.can_reach(a.job["nguon"]), "dotrang: cho tieng hat toi duoc")
	run(1.0)
	dat(not a.job["not"].is_empty(), "  not nhac bay ra tu cho tieng hat")
	for lan in 4:
		var n0: Vector2 = a.job["nguon"]
		tran()
		dung(n0)
		run(0.6)
		if lan == 0:
			dat(a.job["done"] == 0, "  moi dung nua giay thi chua gap")
		run(0.45)
		if lan < 3:
			dat(a.job["done"] == lan + 1 and Vector2(a.job["nguon"]) != n0, "  gap lan %d thi tieng hat doi cho" % (lan + 1))
	thang("  gap bon lan thi thang")
	viec(c, j)
	a.hit_hero(8.0, Vector2.RIGHT)
	run(0.12)              # con khung lai mot chop
	dat(a.job["nut"] == 1 and a.fighting, "  trung don thi chen nut mot vet")
	a.job["nut"] = 3
	tran()
	a.hit_hero(8.0, Vector2.RIGHT)
	run(0.12)              # con khung lai mot chop
	thua("  nut bon lan thi vo chen, thua")

func _kieu() -> void:
	var o := vao("tayho", "chucanh")
	var b: Vector2 = g.spot_of("tayho", "thu_b")
	var j := {"kind": "kieu", "mid": o, "a": o, "b": b}
	viec(o, j)
	dat(g.lock == Rect2() and a.job["doan"].size() == 6 and a.job["chay"], "kieu: khong khoa khung, sau kieu hoa, mo dau la trong danh")
	var dung_o := func(giay: float, lech: float) -> void:
		for i in roundi(giay * 60.0):
			if not a.fighting:
				return
			a.foes.clear()
			dung(Vector2(a.job["doan"][0]) + Vector2(lech, 0))
			a.step(BUOC)
	dung_o.call(3.2, 95.0)
	dat(a.job["thay"] == 0, "  trong danh thi dung ngoai trong khong sao")
	dung_o.call(2.6, 0.0)
	dat(a.job["thay"] == 0 and a.job["chay"], "  trong dut ma nap sat kieu thi khong ai thay")
	dung_o.call(4.9, 95.0)
	dat(a.job["thay"] == 1, "  trong dut ma dung ngoai trong thi bi thay mot lan")
	a.job["thay"] = 3
	dung_o.call(6.0, 95.0)
	thua("  bi thay bon lan thi thua")
	viec(o, j)
	dung(b)
	run(0.05)
	thang("  dua thu toi noi thi thang")

func _tran() -> void:
	var c := vao("chanthanh", "moclan")
	var j := {"kind": "tran", "mid": c}
	viec(c, j)
	var f := them("giatran", c + Vector2(20, 0))
	trau(f)
	dung(a.job["lan"])
	var trong := do_don(f)
	dung(Vector2(a.job["lan"]) + Vector2(v7.VONG + 30.0, 0))
	var ngoai := do_don(f)
	dat(absf(trong / maxf(1.0, ngoai) - 2.67) < 0.4, "tran: dung trong vong manh 1,6, ra ngoai con 0,6 (%.0f va %.0f)" % [trong, ngoai])
	a.hero["safe"] = 999.0
	var xa := 0.0
	var trong_san := true
	for i in 60 * 6:
		a.step(BUOC)
		xa = maxf(xa, Vector2(a.job["lan"]).distance_to(c))
		trong_san = trong_san and a.ROOM.has_point(a.job["lan"])
	dat(xa > 15.0 and trong_san, "  vong tron di chuyen, van nam trong san")
	a.foes.clear()
	f = them("giatran", Vector2(a.job["lan"]) + Vector2(20, 0))
	a.job["ra"] = 12
	run(0.05)
	dat(a.job["need"] == 12 and a.job["done"] == 11 and a.fighting, "  can ha 12 quan tap")
	f["hp"] = 1.0
	a._hurt(f, 90.0, "Hỏa", Vector2.ZERO)
	run(0.1)
	thang("  du muoi hai quan thi thang")
	viec(c, j)
	a.job["con"] = 0.01
	run(0.05)
	thua("  het gio tap thi thua")

# ---------- boss ----------
func _boss() -> void:
	vao("tayho", "thap")
	var mid := Vector2(940, 345)
	var j := {"kind": "thap", "mid": mid, "thap": Vector2(940, 300)}
	mo(mid, [["loiphong"]], j)
	dat(a.foes.size() == 1 and a.foes[0]["kind"] == "loiphong", "boss Thap Loi Phong hien ra")
	if a.foes.is_empty():
		return
	var f: Dictionary = a.foes[0]
	var p0: Vector2 = f["pos"]
	dat(range(-160, 161, 40).all(func(x: int) -> bool: return a.can_reach(mid + Vector2(x, 20))), "  san truoc thap trong suot be ngang")
	# nam tang, moi tang mat mot phan nam mau
	a.hero["safe"] = 999.0
	var tang := [f["phase"]]
	for k in [0.81, 0.79, 0.59, 0.39, 0.19]:
		f["hp"] = f["max"] * k
		a._hurt(f, 1.0, "Mộc", Vector2.ZERO)
		tang.append(f["phase"])
	dat(tang == [1, 1, 2, 3, 4, 5], "  cu mat mot phan nam mau thi len mot tang %s" % [tang])
	# moi tang deu co bay, dung lau thi trung don
	for t in 5:
		mo(mid, [["loiphong"]], j)
		f = a.foes[0]
		f["max"] = 99999.0
		f["hp"] = f["max"] * (0.99 - 0.2 * t)
		f["phase"] = t + 1
		a.hero["max"] = 9999.0
		a.hero["hp"] = 9999.0
		var bay := {}
		for i in 60 * 14:
			if not a.fighting:
				break
			bay[f["move"]] = true
			a.hero["db"].clear()
			dung(mid + Vector2(0, 10))
			a.step(BUOC)
		dat(a.fighting and bay.has(v7.TANG[t]) and a.hero["hp"] < 9999.0, "  tang %d: co bay %s, dung yen thi trung don (mat %.0f)" % [t + 1, v7.TANG[t], 9999.0 - a.hero["hp"]])
	dat(Vector2(f["pos"]).distance_to(p0) < 2.0, "  thap dung mot cho")
	# tieu tang
	mo(mid, [["loiphong"]], j)
	f = a.foes[0]
	f["stun"] = 99.0
	dat(a.job["tieu"].size() == 2, "  co hai chu tieu trong san")
	dung(mid + Vector2(0, 50))
	a.hero["dir"] = Vector2.UP
	a.hero["safe"] = 9.0
	a.job["tieu"][0].merge({"pos": Vector2(a.hero["pos"]) + Vector2(0, -18), "nghi": 9.0}, true)
	var h0: float = a.hero["hp"]
	a.want_atk = 0.1
	run(0.2)
	dat(a.hero["hp"] < h0, "  chem nham chu tieu thi minh mat mau")
	# chu vang phu thap
	var thuong := 0.0
	trau(f)
	thuong = do_don(f)
	a.job["kinh"] = 6.0
	var yeu := do_don(f)
	dat(absf(yeu / maxf(1.0, thuong) - 0.4) < 0.1, "  chu vang phu thap thi don con 0,4 (%.0f va %.0f)" % [thuong, yeu])
	# goi Bach To Trinh
	mo(mid, [["loiphong"]], j)
	f = a.foes[0]
	f["stun"] = 99.0
	f["max"] = 99999.0
	f["hp"] = 99999.0
	a.job["kinh"] = 6.0
	g.st["call"] = ["bachxa", "ong"]
	a.cds.clear()
	dat(a.call_friend("bachxa") and a.job["nuoc"] > 7.0 and a.job["kinh"] == 0.0, "  goi Bach To Trinh thi nuoc dang, chu vang troi mat")
	f["hp"] = 99999.0
	var gap := do_don(f)
	dat(absf(gap / maxf(1.0, thuong) - 2.0) < 0.3, "  nuoc dang thi thap chiu don gap doi (%.0f va %.0f)" % [thuong, gap])
	a.hero["safe"] = 999.0
	run(4.0)
	dat(a.job["tieu"].all(func(t: Dictionary) -> bool: return absf(t["pos"].x - mid.x) > 120.0), "  nuoc dang thi cac chu tieu tranh ra ria")
	run(4.2)
	dat(a.job["nuoc"] <= 0.0, "  het tam giay thi nuoc rut")
	f["hp"] = 2.0
	f["phase"] = 5
	a._hurt(f, 90.0, "Mộc", Vector2.ZERO)
	dat(f.has("quy") and a.hoi, "  het mau thi hoi Roi sao nua")
	a.answer(f, false)
	dat(a.foes.has(f) and not a.hoi and f["hp"] > 2.0, "  tra loi sai thi thap dung lai")
	f["hp"] = 2.0
	a._hurt(f, 90.0, "Mộc", Vector2.ZERO)
	a.answer(f, true)
	run(0.1)
	thang("  thap do thi thang")
	dat(g.pl.BOSS_QUAI.get("loiphong", 0) == 41 and g.pl.BOSS.has(41), "  boss co muc suc manh")

# ---------- goi giup va the vo ----------
func goi(id: String, c: Vector2) -> bool:
	mo(c, [["giatran", "giatran"]], {})
	for f in a.foes:
		trau(f)
		f["stun"] = 0.0
	a.hero["max"] = 200.0
	a.hero["hp"] = 100.0
	g.st["call"] = [id, "ong"]
	a.cds.clear()
	return a.call_friend(id)

func _goi_ban() -> void:
	var c := Vector2(940, 420)
	g.enter("tayho", c)
	dat(goi("nguulang", c) and a.hero["hp"] >= 119.0, "goi nguulang: hoi 20 mau")
	var h0: float = a.hero["hp"]
	a.hit_hero(8.0, Vector2.RIGHT)
	dat(a.hero["hp"] >= h0, "  vua duoc keo di thi khong trung don")
	goi("ong", c)
	a.foes[0]["khien"] = true
	g.st["call"] = ["manhkh"]
	dat(a.call_friend("manhkh") and not a.foes[0].has("khien"), "goi manhkh: vo khien")
	dat(goi("manhkh", c) and a.foes.all(func(f: Dictionary) -> bool: return f["stun"] > 1.2), "  moi quai choang")
	dat(goi("truongchi", c) and a.foes.all(func(f: Dictionary) -> bool: return f["stun"] > 2.5), "goi truongchi: moi quai dung nghe 3 giay")
	mo(c, [["giatran"]], {})
	var thuong: float = a.power(a.foes[0], 100.0)
	dat(goi("banha", c), "goi banha duoc")
	var manh: float = a.power(a.foes[0], 100.0)
	dat(absf(manh / maxf(1.0, thuong) - 1.3) < 0.12, "  don cua Khoi manh 1,3 (%.0f va %.0f)" % [thuong, manh])
	dat(goi("chucanh", c), "goi chucanh duoc")
	run(0.2)
	h0 = a.hero["hp"]
	a.hit_hero(8.0, Vector2.RIGHT)
	dat(a.hero["hp"] >= h0, "  hoa buom thi khong trung don")
	for id in ["bachxa", "moclan"]:
		var ok := goi(id, c)
		run(1.2)
		dat(ok and a.foes.any(func(f: Dictionary) -> bool: return f["hp"] < f["max"]), "goi %s: quai trung don" % id)
	for id in BAN:
		mo(c, [["giatran"]], {})
		var f: Dictionary = a.foes[0]
		h0 = f["hp"]
		a._friend_move({"id": id, "pos": Vector2(f["pos"]) + Vector2(-20, 0), "the": "", "col": Color.WHITE, "he": "Kim"}, f)
		dat(a.foes.is_empty() or f["hp"] < h0, "  the vo cua " + id)

# ---------- may tu choi ----------
func _choi(part: String) -> void:
	# buoc dau, ban chuong 7 da co, vung dung, vung se sang (dung ngay truoc loi ay), viec, buoc cuoi
	var leg: Array = {
		"ch7a": [37, [], "batchu", "benngan", [">benngan", "nguulang"], 38],
		"ch7b": [38, ["nguulang"], "benngan", "chanthanh", [">chanthanh", "manhkh", "moclan"], 39],
		"ch7c": [39, ["nguulang", "manhkh", "moclan"], "chanthanh", "bentrang", [">bentrang", "banha", "truongchi"], 40],
		"ch7d": [40, ["nguulang", "manhkh", "moclan", "banha", "truongchi"], "bentrang", "tayho", [">tayho", "bachxa", "chucanh"], 41],
		"ch7e": [41, ["bachxa", "nguulang", "manhkh", "moclan", "banha", "truongchi", "chucanh"], "tayho", "", ["thap"], 42]}[part]
	g.st["stage"] = leg[0]
	g.st["call"] = leg[1] + g.st["call"]      # may goi ba nguoi dau danh sach
	var cho: Vector2 = g.spot_of("tayho", "bachxa") + Vector2(40, 40)
	for x in g.maps[leg[2]]["exits"]:
		if x["to"] == leg[3]:
			cho = Vector2(x["back"][0], x["back"][1])
	g.enter(leg[2], cho)
	g.bot = true
	g.busy = false
	var loi := {}                     # loi thoai da hien trong luc choi
	var nghe := func() -> void: loi[g.dlg_text.text] = true
	g.get_tree().process_frame.connect(nghe)
	var now := func() -> String: return JSON.stringify([g.st["stage"], g.st["party"], g.st["call"], g.room])
	for id in leg[4]:
		var c0: float = g.clock
		var tries := 0
		var before: String = now.call()
		while tries < 4 and now.call() == before:
			tries += 1
			if not id.begins_with(">"):
				for w in [2.0, 5.0, 9.0, 14.0, 20.0, 28.0, 38.0, 50.0]:
					g.get_tree().create_timer(w).timeout.connect(func() -> void:
						if g.arena.fighting:
							g._shot("tran_" + id))
			await g._go(id)
		dat(now.call() != before, "%s: %d giay, thu %d lan, giai doan %d" % [id, int(g.clock - c0), tries, g.st["stage"]])
		if id.begins_with(">"):
			await g._shot("vung_" + g.room)
	g.get_tree().process_frame.disconnect(nghe)
	dat(g.st["stage"] == leg[5], "%s: xong o giai doan %d" % [part, g.st["stage"]])
	if part == "ch7e":
		var co := func(s: String) -> bool: return loi.keys().any(func(x: String) -> bool: return x.contains(s))
		dat(co.call("Mảnh Ngọc"), "nhat duoc Manh Ngoc")
		dat(co.call("HẾT CHƯƠNG 7"), "co loi ket chuong 7")
		var n: int = g.st["party"].size() + g.st["call"].size()
		dat(n == 49 and g.left_side().is_empty(), "du 49 ban (%d)" % n)
		await g._shot("ket_chuong_7")
