extends RefCounted
# Bai tu kiem chuong 8. ch8 = kiem tung luat; ch8a..ch8e = may tu choi tung doan, doan cuoi la boss.

const VUNG := ["chuadem", "truongthi", "nuilao", "trangvuong"]
const BAN := {"thien": [42, "chuadem"], "chungquy": [43, "truongthi"], "thanhdanh": [43, "truongthi"], "vuongthat": [44, "nuilao"], "duoinien": [44, "nuilao"], "vuongsinh": [45, "trangvuong"]}
const QUAI := ["hondoi", "remo", "quytrao", "gachoi", "damuc", "hoabi"]
const DIEM := {"chuadem": ["thien", "molanh"], "truongthi": ["chungquy", "thanhdanh"], "nuilao": ["vuongthat", "duoinien"], "trangvuong": ["vuongsinh", "hoabi"]}
const DAY := {"chuadem": ["tru", 4], "nuilao": ["cua", 5], "trangvuong": ["guong", 4]}
const BUOC := 1.0 / 60.0
var g                            # main.gd
var a                            # arena
var v8                           # viec8.gd dang chay trong arena
var ket: Array = []              # ket qua cac tran: true thang, false thua

func chay(game, part: String) -> void:
	g = game
	a = game.arena
	g.st = g._new_state()
	g.st["stage"] = 42
	g.st["vo"] = g.VO.ORDER.duplicate()
	g.st["mon"] = "hoa"
	g.st["party"] = ["coc", "gau", "phuc"]
	g.st["call"] = ["ong", "cua", "cop", "giong", "son", "tiem", "vua", "my", "so", "tam", "sanh", "lieu", "chu", "tan", "su", "ly", "khoai", "vong", "cuoi", "hanh", "tolich", "thandc", "nguulang", "manhkh", "moclan", "banha", "truongchi", "bachxa", "chucanh", "nuong", "mye", "thuta", "damsan", "om", "dit", "ailac", "tho", "dnoi", "nuoa", "banco", "khoaphu", "haunghe", "tinhve", "daivu", "hinhthien", "congc"]
	g.st["items"].merge({"riu4": 1, "to4": 1, "chung2": 1}, true)
	g.st["wear"].merge({"vu": "riu4", "ao": "to4"}, true)
	if part != "ch8":
		await _choi(part)
		return
	g.st["wear"] = g.DO.DAU.duplicate()
	g.st["party"] = []
	v8 = a.get("v8")
	dat(v8 != null, "arena co viec8")
	g.busy = true
	g.set_process(false)
	var nghe := func(w: bool) -> void: ket.append(w)
	a.finished.connect(nghe)
	_ban_do()
	_ban_va_quai()
	if v8 != null:
		_domo()
		_soibong()
		_ganhcui()
		_batde()
		_nien()
		_guong()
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
	if j.get("kind", "") in ["domo"]:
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
			dat(q2.size() == DAY[r][1] and q2.all(func(q: Array) -> bool: return gan(da, q[0], q[1], 2)), "  %s: du %d cho %s va deu dung vao duoc" % [r, DAY[r][1], DAY[r][0]])
		for x in m["exits"]:
			var q: Array = x["rect"]
			var o: Dictionary = g.maps[x["to"]]
			var ve: bool = o["exits"].any(func(y: Dictionary) -> bool: return y["to"] == r)
			dat(ve and gan(da, q[0] + q[2] / 2.0, q[1] + q[3] / 2.0, 1) and gan(da, x["back"][0], x["back"][1], 0) and gan(loang(x["to"]), x["at"][0], x["at"][1], 0), "  loi %s sang %s: ra duoc, co loi ve" % [r, x["to"]])
		dat(g.troi.VUNG.has(r) and g.pl.BIMAT.has(r) and gan(da, g.pl.cho_bimat(r).x, g.pl.cho_bimat(r).y), "  %s: co thoi tiet, bi mat toi duoc" % r)
	var th := loang("tayho")
	var sang: Array = g.maps["tayho"]["exits"].filter(func(x: Dictionary) -> bool: return x["to"] == "chuadem")
	dat(sang.size() == 1 and gan(th, sang[0]["back"][0], sang[0]["back"][1], 0), "Tay Ho co loi sang Chua Dem")
	var ci := loang("chuadem")
	dat(g.maps["chuadem"]["lo"].all(func(q: Array) -> bool: return gan(ci, q[0], q[1], 0)), "duong doi mo thong tu chua toi mo lanh")

func _ban_va_quai() -> void:
	for id in BAN:
		dat(a.FRIENDS.has(id) and g.art.spr.has(id) and a.hu.has_method("f_" + id), "ban %s: du lieu, hinh, hieu ung" % id)
		g.st["stage"] = BAN[id][0]
		g.enter(BAN[id][1], Vector2(g.maps[BAN[id][1]]["start"][0], g.maps[BAN[id][1]]["start"][1]))
		dat(g.things.any(func(t: Dictionary) -> bool: return t["id"] == id), "  gap %s o %s" % [id, BAN[id][1]])
	for k in QUAI:
		dat(a.FOES.has(k) and g.art.spr.has(k) and g.art.spr[k].has("white") and g.troi.QUAI.has(k), "quai %s: du lieu, hinh, ban chop trang, trang thai xau" % k)

# ---------- tung viec ----------
func diem(k: String) -> Array:
	return g._diem(k)

func _domo() -> void:
	var p := vao("chuadem", "thien")
	var j := {"kind": "domo", "mid": p, "lo": diem("lo"), "tru": diem("tru")}
	viec(p, j)
	run(0.5)
	dat(a.job["pos"].distance_to(p) > 8.0, "domo: den long di khi Khoi dung trong vung sang")
	var s0: float = a.job["sang"]
	run(1.0)
	dat(a.job["sang"] < s0 - 5.0, "  den nho dan")
	var q: Vector2 = a.job["pos"]
	dung(q + Vector2(0, 160))
	run(1.0)
	dat(a.job["pos"].distance_to(q) < 1.0 and a.job["lanh"] > 10.0, "  ra khoi vung sang: den dung, lanh dan len")
	a.job["pos"] = Vector2(j["tru"][0]) + Vector2(-50, 0)
	dung(a.job["pos"])
	a.job["sang"] = 60.0
	run(0.5)
	dat(a.job["pos"].distance_to(j["tru"][0]) > 48.0, "  gap den da chua thap thi dung lai")
	dung(Vector2(j["tru"][0]) + Vector2(0, 18))
	run(1.3)
	dat(a.job["den"][0] and a.job["sang"] > 85.0, "  dung canh thi thap duoc, den long sang lai")
	var f := them("remo", a.job["pos"])
	trau(f)
	var gan_den := do_don(f)
	f["pos"] = Vector2(a.job["pos"]) + Vector2(0, 150)
	dat(gan_den > do_don(f) * 2.0, "  danh trong vung sang dau hon")
	a.foes.clear()
	for i in 4500:                 # di het duong
		tran()
		var k := -1
		for n in 4:
			if not a.job["den"][n] and a.job["pos"].distance_to(j["tru"][n]) < 64.0: k = n
		dung(a.job["pos"] if k < 0 else Vector2(j["tru"][k]) + Vector2(0, 16))
		a.hero["hp"] = 100.0
		a.step(BUOC)
		if not a.fighting: break
	thang("  theo den toi mo lanh la xong")
	viec(p, j)
	dung(p + Vector2(0, 200))
	for i in 700:
		tran()
		a.hero["hp"] = 100.0
		a.step(BUOC)
		if not a.fighting: break
	thua("  dung ngoai toi lau qua thi thua")

func _soibong() -> void:
	vao("truongthi", "chungquy")
	var c := Vector2(430, 345)
	var j := {"kind": "soibong", "mid": c}
	viec(c, j)
	dat(a.job["ts"].size() == 8 and a.job["ts"].filter(func(t: Dictionary) -> bool: return t["quy"]).size() == 1, "soibong: tam nguoi, luot dau mot quy")
	var danh := func(quy: bool) -> void:
		for t in a.job["ts"]:
			if t["quy"] == quy:
				t["nghi"] = 9.0
				dung(Vector2(t["pos"]) + Vector2(-16, 0))
				a.hero["dir"] = Vector2.RIGHT
				a.job["cho"] = 0.0
				a.hero["cd"] = 0.0
				bam()
				run(0.05)
				return
	danh.call(false)
	dat(a.job["sai"] == 1, "  danh nham hoc tro thi bi nhac")
	danh.call(true)
	dat(a.foes.size() == 1 and a.foes[0]["kind"] == "quytrao" and a.job["bat"] == 0, "  danh trung ke khong bong thi quy lo mat")
	a.foes.clear()
	run(0.05)
	dat(a.job["luot"] == 1 and a.job["bat"] == 1, "  ha xong thi sang luot hai (%d)" % a.job["bat"])
	var troi0: bool = a.job["trang"]
	run(a.job["t"] + 0.1)
	dat(a.job["trang"] != troi0, "  trang va may thay phien")
	for i in 5:
		danh.call(true)
		a.foes.clear()
		run(0.05)
	thang("  du sau quy la xong")
	viec(c, j)
	for i in 4: danh.call(false)
	thua("  danh nham bon lan thi thua")

func _ganhcui() -> void:
	vao("nuilao", "vuongthat")
	var c := Vector2(400, 240)
	var j := {"kind": "ganhcui", "mid": c, "a": Vector2(250, 330), "b": Vector2(560, 160)}
	viec(c, j)
	dat(a.can_reach(j["a"]) and a.can_reach(j["b"]) and a.ROOM.has_point(j["a"]) and a.ROOM.has_point(j["b"]), "ganhcui: dong cui va bep deu toi duoc")
	a.job["de"] = 999.0
	dung(j["a"])
	run(0.05)
	dat(a.carrying, "  buoc vao dong cui thi om duoc")
	dung(c)
	run(0.02)
	a.job["da"] = [{"pos": c + Vector2(0, -20), "bao": 0.0, "v": 110.0}]
	tran()
	run(0.4)
	dat(not a.carrying and a.hero["hp"] < a.hero["max"], "  trung khuc go thi roi cui")
	a.job["da"] = []
	run(1.0)
	for i in 5:
		tran()
		dung(j["a"])
		run(0.05)
		dung(j["b"])
		run(0.05)
	thang("  du nam chuyen la xong")

func _batde() -> void:
	vao("truongthi", "thanhdanh")
	var c := Vector2(850, 545)
	viec(c, {"kind": "batde", "mid": c})
	run(0.1)
	a.job["pos"] = c
	a.job["nghi"] = 0.0
	dung(c + Vector2(-38, 0))
	run(0.1)
	dat(a.job["pos"].distance_to(c) > 30.0, "batde: toi gan thi de nhay di")
	dat(a.job["nghi"] > 0.5, "  nhay xong thi nghi")
	run(0.4)
	a.job["nghi"] = 9.0
	dung(a.job["pos"])
	run(0.05)
	dat(a.job["done"] == 1, "  cham vao luc no nghi thi bat duoc")
	run(0.5)
	dung(Vector2(a.job["pos"]) + Vector2(-20, 0))
	a.job["nghi"] = 9.0
	bam()
	run(0.05)
	dat(a.job["dau"] == 1, "  chem gan thi de dau")
	run(1.2)
	var f := them("gachoi", a.job["pos"])
	f["stun"] = 0.0
	dung(c + Vector2(-150, 60))
	a.job["pos"] = f["pos"]
	a.job["z"] = 0.0
	run(0.05)
	dat(a.job["dau"] == 2 and f["stun"] > 0.5, "  ga mo trung de")
	a.foes.clear()
	for i in 2:
		run(1.2)
		a.job["nghi"] = 9.0
		dung(a.job["pos"])
		tran()
		run(0.05)
	thang("  bat duoc ba lan la xong")
	viec(c, {"kind": "batde", "mid": c})
	a.job["dau"] = 3
	a.v8._de_dau("thu")
	thua("  de dau bon lan thi thua")

func _nien() -> void:
	vao("nuilao", "duoinien")
	var c := Vector2(760, 568)
	viec(c, {"kind": "nien", "mid": c, "cua": diem("cua")})
	var cua: Array = a.job["cua"]
	dat(cua.all(func(q: Vector2) -> bool: return a.can_reach(q + Vector2(0, 12)) and a.ROOM.has_point(q)), "nien: nam cua nha deu toi duoc trong san")
	for i in 5:
		a.job["t"] = 99.0
		a.job["st"] = "di"
		a.job["pos"] = c + Vector2(180, 40)
		tran()
		dung(Vector2(cua[i]) + Vector2(0, 10))
		a.job["pos"] = dung_xa(cua[i])
		run(0.9)
		if i == 0: dat(a.job["dan"][0] >= 1.0, "  dung canh cua mot nhip thi dan duoc giay do")
		a.job["pos"] = Vector2(cua[i]) + Vector2(0, 90)
		a.job["dir"] = Vector2.UP
		a.job["st"] = "lao"
		a.job["t"] = 0.9
		run(0.6)
		if i == 0:
			dat(a.job["so"] == 1 and a.job["dan"][0] < 1.0, "  con Nien lao qua thi phao no, phai dan lai")
			var p0: Vector2 = a.job["pos"]
			dung(p0 + Vector2(30, 0))
			run(0.5)
			dat(a.job["pos"].distance_to(a.hero["pos"]) > 34.0, "  dang so thi no chay")
	thang("  doa nam lan la xong")

func dung_xa(q: Vector2) -> Vector2:
	return q + Vector2(170.0 if q.x < 760.0 else -170.0, 40.0)

func _guong() -> void:
	vao("trangvuong", "vuongsinh")
	var c := Vector2(820, 395)
	viec(c, {"kind": "guong", "mid": c, "guong": diem("guong")})
	var gs: Array = a.job["guong"]
	dat(gs.all(func(q: Vector2) -> bool: return a.can_reach(q + Vector2(0, 14)) and a.ROOM.has_point(q)), "guong: bon guong deu toi duoc")
	a.job["choang"] = 0.0
	a.job["pos"] = c
	dung(c + Vector2(12, 0))
	var h0: float = a.hero["hp"]
	run(0.1)
	dat(a.hero["hp"] < h0, "  nang cham vao thi mat mau")
	for i in 4:
		a.job["pos"] = c
		a.job["choang"] = 9.0
		tran()
		dung(Vector2(gs[i]) + Vector2(0, 14))
		run(1.4)
		if i == 0:
			dat(a.job["mo"][0] >= 1.0, "  dung canh mot nhip thi guong mo")
			a.job["choang"] = 0.0
			a.job["pos"] = Vector2(gs[0]) + Vector2(20, 0)
			run(0.05)
			dat(a.job["choang"] > 1.5, "  guong soi trung thi nang phai dung lai")
	thang("  mo du bon guong la xong")
	for cuoi in 4:                           # mo theo thu tu nao cung phai xong
		viec(c, {"kind": "guong", "mid": c, "guong": diem("guong")})
		for k in 4:
			var i: int = (cuoi + 1 + k) % 4
			a.job["pos"] = c
			a.job["choang"] = 9.0
			tran()
			dung(Vector2(gs[i]) + Vector2(0, 14))
			run(1.4)
		thang("  mo guong %d sau cung van xong" % (cuoi + 1))

func _boss() -> void:
	vao("trangvuong", "vuongsinh")
	var c := Vector2(820, 395)
	var j := {"kind": "hoabi", "mid": c, "ra": Vector2(820, 350)}
	mo(c, [["hoabi"]], j)
	var f: Dictionary = a.foes[0]
	dat(f["kind"] == "hoabi" and f["pos"].distance_to(j["ra"]) < 40.0, "hoabi: boss ra dung cho, %d mau" % int(f["max"]))
	dat(not a.v8.khong_bong(f), "  binh thuong thi van co bong duoi chan")
	f["hp"] = f["max"] * 0.62
	a._hurt(f, 1.0, "Kim", Vector2.ZERO)
	dat(f["phase"] == 2, "  con duoi hai phan ba mau thi sang doan hai")
	a.job["phan_t"] = 0.0
	f["state"] = "rest"
	f["stun"] = 0.0
	tran()
	run(0.05)
	var gia: Array = a.foes.filter(func(x: Dictionary) -> bool: return x["kind"] == "hoabi2")
	dat(gia.size() == 2 and a.v8.khong_bong(f) and not a.v8.khong_bong(gia[0]), "  tach lam ba, con that khong co bong")
	var h0: float = f["hp"]
	a._hurt(gia[0], 10.0, "Kim", Vector2.ZERO)
	dat(not a.foes.has(gia[0]) and a.zones.size() > 0 and f["hp"] == h0, "  danh nham to da thi muc ban, boss khong mat mau")
	a.in_ally = true
	a._hurt(gia[1], 10.0, "Kim", Vector2.ZERO)
	a.in_ally = false
	dat(a.foes.has(gia[1]), "  ban dong hanh khong lam vo to da")
	a._hurt(gia[1], 10.0, "Kim", Vector2.ZERO)
	run(0.05)
	dat(a.job["phan"] <= 0.0 and a.job["phan_t"] > 5.0, "  het to da thi het phan than")
	f["hp"] = f["max"] * 0.3
	a._hurt(f, 1.0, "Kim", Vector2.ZERO)
	dat(f["phase"] == 3, "  con duoi mot phan ba mau thi sang doan ba")
	a.zones.clear()
	a.shots.clear()
	a.job["mat_t"] = 0.0
	f["state"] = "rest"
	f["stun"] = 0.0
	tran()
	run(0.05)
	var da: Array = a.foes.filter(func(x: Dictionary) -> bool: return x["kind"] == "tamda")
	dat(da.size() == 1 and f["hinh"] == "ba" and a.job["mat"] > 5.0, "  deo mat ba, tam da bay ra")
	tran()
	dung(c + Vector2(0, 90))
	h0 = f["hp"]
	var mau: float = a.hero["hp"]
	a._hurt(f, 200.0, "Kim", Vector2.ZERO)
	dat(f["hp"] == h0 and a.hero["hp"] < mau, "  danh mat ba thi boss khong sao, Khoi dau")
	a._hurt(da[0], 99999.0, "Kim", Vector2.ZERO)
	run(0.05)
	dat(a.job["mat"] <= 0.0 and a.job["lot"] > 3.0 and f["stun"] > 1.0 and f["hinh"] == "hoabi", "  tam da rach thi mat tan, boss choang")
	f["max"] = 99999.0
	f["hp"] = 99999.0
	f["phase"] = 3
	var manh := do_don(f)
	a.job["lot"] = 0.0
	f["hp"] = 99999.0
	dat(manh > do_don(f) * 1.4, "  luc lot mat thi an don dau hon")
	a.job["mat_t"] = 0.0
	f["state"] = "rest"
	f["stun"] = 0.0
	run(0.05)
	a.cds.clear()
	g.st["call"] = ["vuongsinh"]
	dat(a.job["mat"] > 0.0 and a.call_friend("vuongsinh") and a.job["mat"] <= 0.0 and a.job["lot"] > 7.0, "  goi Vuong Sinh thi lot mat ngay")
	a._end(false)

# ---------- ban be ----------
func goi(id: String, c: Vector2) -> bool:
	mo(c, [["quytrao", "quytrao"]], {})
	for f in a.foes:
		trau(f)
		f["stun"] = 0.0
	a.hero["max"] = 200.0
	a.hero["hp"] = 100.0
	g.st["call"] = [id, "ong"]
	a.cds.clear()
	return a.call_friend(id)

func _goi_ban() -> void:
	var c := Vector2(430, 345)
	g.enter("truongthi", c)
	a.shots.append({"pos": c, "v": Vector2.ZERO, "dmg": 1.0, "t": 9.0, "de": ""})
	dat(goi("thien", c) and a.shots.is_empty() and a.foes.all(func(f: Dictionary) -> bool: return f["stun"] > 1.5), "goi thien: quai hoang so, tan dan")
	mo(c, [["quytrao", "quytrao"]], {})
	a.foes[0]["hp"] = a.foes[0]["max"] * 0.35
	trau(a.foes[1])
	g.st["call"] = ["chungquy"]
	a.cds.clear()
	dat(a.call_friend("chungquy") and a.foes.size() == 1 and a.foes[0]["hp"] < 99999.0, "goi chungquy: thu gon quai yeu, con khoe bi dau")
	mo(c, [["quytrao"]], {})
	trau(a.foes[0])
	a.foes[0]["khien"] = true
	a.foes[0]["state"] = "duoi"
	a.foes[0]["dir"] = (Vector2(a.hero["pos"]) - Vector2(a.foes[0]["pos"])).normalized()
	var thuong := do_don(a.foes[0])
	g.st["call"] = ["vuongthat"]
	a.cds.clear()
	var ok: bool = a.call_friend("vuongthat")
	dat(ok and a.hero["xuyen"] > 4.0 and do_don(a.foes[0]) > thuong * 3.0, "goi vuongthat: danh xuyen khien")
	run(5.2)
	dat(a.hero["xuyen"] <= 0.0, "  het 5 giay thi thoi")
	dat(goi("vuongsinh", c) and a.foes.all(func(f: Dictionary) -> bool: return f["lo"] > 5.0), "goi vuongsinh: quai chiu dau them")
	for id in ["thanhdanh", "duoinien"]:
		dat(goi(id, c) and a.foes.any(func(f: Dictionary) -> bool: return f["hp"] < f["max"]), "goi %s: quai trung don" % id)
	for id in BAN:
		mo(c, [["quytrao"]], {})
		var f: Dictionary = a.foes[0]
		var h0: float = f["hp"]
		a._friend_move({"id": id, "pos": Vector2(f["pos"]) + Vector2(-20, 0), "the": "", "col": Color.WHITE, "he": "Kim"}, f)
		dat(a.foes.is_empty() or f["hp"] < h0, "  the vo cua " + id)

# ---------- may tu choi ----------
func _choi(part: String) -> void:
	# buoc dau, ban chuong 8 da co, vung dung, vung se sang (dung ngay truoc loi ay), viec, buoc cuoi
	var leg: Array = {
		"ch8a": [42, [], "tayho", "chuadem", [">chuadem", "thien"], 43],
		"ch8b": [43, ["thien"], "chuadem", "truongthi", [">truongthi", "chungquy", "thanhdanh"], 44],
		"ch8c": [44, ["thien", "chungquy", "thanhdanh"], "truongthi", "nuilao", [">nuilao", "vuongthat", "duoinien"], 45],
		"ch8d": [45, ["thien", "chungquy", "thanhdanh", "vuongthat", "duoinien"], "nuilao", "trangvuong", [">trangvuong", "vuongsinh"], 46],
		"ch8e": [46, ["vuongsinh", "thien", "chungquy", "thanhdanh", "vuongthat", "duoinien"], "trangvuong", "", ["hoabi"], 47]}[part]
	g.st["stage"] = leg[0]
	g.st["call"] = leg[1] + g.st["call"]      # may goi ba nguoi dau danh sach
	var cho: Vector2 = g.spot_of("trangvuong", "vuongsinh") + Vector2(40, 40)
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
	if part == "ch8e":
		var co := func(s: String) -> bool: return loi.keys().any(func(x: String) -> bool: return x.contains(s))
		dat(co.call("Mảnh Bóng"), "nhat duoc Manh Bong")
		dat(co.call("HẾT CHƯƠNG 8"), "co loi ket chuong 8")
		var n: int = g.st["party"].size() + g.st["call"].size()
		dat(n == 55 and g.left_side().is_empty(), "du 55 ban (%d)" % n)
		await g._shot("ket_chuong_8")
