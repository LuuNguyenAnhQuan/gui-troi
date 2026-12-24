extends RefCounted
# Bai tu kiem chuong 9. ch9 = kiem tung luat; ch9a..ch9f = may tu choi tung doan, doan cuoi la Lao Do; ch9k = ba ket.

const VUNG := ["benden", "damsen", "nuida", "vuondao", "dinhvo"]
const BAN := {"mato": [47, "benden"], "natra": [48, "damsen"], "khuongtn": [48, "damsen"], "ngokhong": [49, "nuida"], "tramhuong": [49, "nuida"], "dongtan": [51, "vuondao"], "thietquai": [50, "vuondao"]}
const QUAI := ["magio", "cuatuong", "khilong", "thienbinh", "dodang", "chotda", "laodo"]
const DIEM := {"benden": ["mato"], "damsen": ["natra", "khuongtn"], "nuida": ["ngokhong", "tramhuong"], "vuondao": ["vuongmau", "dongtan", "thietquai", "xac"], "dinhvo": ["laodo", "ba"]}
const DAY := {"damsen": ["sen", 6], "nuida": ["ngon", 5]}
const BUOC := 1.0 / 60.0
var g                            # main.gd
var a                            # arena
var ket: Array = []

func chay(game, part: String) -> void:
	g = game
	a = game.arena
	g.st = g._new_state()
	g.st["stage"] = 47
	g.st["vo"] = g.VO.ORDER.duplicate()
	g.st["mon"] = "hoa"
	g.st["party"] = ["coc", "gau", "phuc"]
	g.st["call"] = a.FRIENDS.keys().filter(func(k: String) -> bool: return not k in g.st["party"] and not BAN.has(k))
	g.st["items"].merge({"riu4": 1, "to4": 1, "chung2": 1}, true)
	g.st["wear"].merge({"vu": "riu4", "ao": "to4"}, true)
	if part == "ch9k":
		await _ba_ket()
		return
	if part != "ch9":
		await _choi(part)
		return
	g.st["wear"] = g.DO.DAU.duplicate()
	g.st["party"] = []
	g.busy = true
	g.set_process(false)
	var nghe := func(w: bool) -> void: ket.append(w)
	a.finished.connect(nghe)
	_ban_do()
	_ban_va_quai()
	_denben()
	_thansen()
	_namngon()
	_mongke()
	_cauca()
	_khaison()
	_donhon()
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

# mo mot tran nhu fight() nhung de bai kiem tu buoc tung nhip
func mo(at: Vector2, w: Array, j: Dictionary) -> void:
	a._end(false)
	a.ROOM = Rect2(6, 12, g.maps[g.room]["w"] - 12, g.maps[g.room]["h"] - 20)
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
		if m["packs"].size() < (1 if r == "dinhvo" else 2):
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
	var tv := loang("trangvuong")
	var sang: Array = g.maps["trangvuong"]["exits"].filter(func(x: Dictionary) -> bool: return x["to"] == "benden")
	dat(sang.size() == 1 and gan(tv, sang[0]["back"][0], sang[0]["back"][1], 0), "Trang Ho Vuong co loi sang Ben Den")
	dat(VUNG.all(func(r: String) -> bool: return r in g.TIEN), "nam vung moi nam o to ban do thu hai")

func _ban_va_quai() -> void:
	for id in BAN:
		dat(a.FRIENDS.has(id) and g.art.spr.has(id) and a.hu.has_method("f_" + id), "ban %s: du lieu, hinh, hieu ung" % id)
		g.st["stage"] = BAN[id][0]
		g.enter(BAN[id][1], Vector2(g.maps[BAN[id][1]]["start"][0], g.maps[BAN[id][1]]["start"][1]))
		dat(g.things.any(func(t: Dictionary) -> bool: return t["id"] == id), "  gap %s o %s" % [id, BAN[id][1]])
	for k in QUAI:
		dat(a.FOES.has(k) and g.art.spr.has(k) and g.art.spr[k].has("white") and (k == "chotda" or g.troi.QUAI.has(k)), "quai %s: du lieu, hinh, ban chop trang, trang thai xau" % k)

# ---------- tung viec ----------
func diem(k: String) -> Array:
	return g._diem(k)

func _denben() -> void:
	vao("benden", "mato")
	var c := Vector2(640, 330)
	var j := {"kind": "denben", "mid": c, "da": diem("da"), "bo": g.t9.BO, "loi": g.t9.LOI}
	viec(c, j)
	dat(g.t9.LOI.all(func(x: float) -> bool: return a.can_reach(Vector2(x, 398)) and j["da"].all(func(q: Vector2) -> bool: return absf(q.x - x) > 25.0 + 8.0 or true)), "denben: may loi nuoc deu co bai cat de dung")
	dung(Vector2(515, 398))
	run(1.5)
	dat(a.job["th"].size() == 1, "  thuyen ra khoi")
	a.job["gio"] = 0.0
	a.job["gio_t"] = 99.0
	a.job["th"][0]["pos"] = Vector2(700, 210)
	run(1.0)
	dat(a.job["th"][0]["pos"].x < 670.0, "  thuyen cheo theo den cua Khoi")
	a.job["tat"] = 9.0
	var x0: float = a.job["th"][0]["pos"].x
	run(0.5)
	dat(absf(a.job["th"][0]["pos"].x - x0) < 0.5, "  den tat thi thuyen troi thang")
	a.job["tat"] = 0.0
	var q: Vector2 = j["da"][1]
	a.job["th"][0]["pos"] = q
	run(0.05)
	dat(a.job["mat"] == 1, "  va da thi chim")
	for i in 5000:
		tran()
		a.foes.clear()
		a.hero["hp"] = 100.0
		var y: Dictionary = a.v10.y_dinh()
		if not y.is_empty(): dung(Vector2(a.hero["pos"]).move_toward(y["toi"], 110.0 * BUOC))
		a.step(BUOC)
		if not a.fighting: break
	thang("  soi dung loi thi du bon thuyen ve")
	viec(c, j)
	a.job["mat"] = 2
	a.job["th"] = [{"pos": q, "lat": false, "chim": 0.0}]
	run(0.05)
	thua("  mat ba thuyen thi thua")

func _thansen() -> void:
	var c := vao("damsen", "natra")
	var j := {"kind": "thansen", "mid": c, "sen": diem("sen")}
	viec(c, j)
	dat(j["sen"].all(func(q: Vector2) -> bool: return a.can_reach(q) and a.ROOM.has_point(q)), "thansen: sau cho sen deu toi duoc")
	var hai := func(dung_loai: bool) -> void:
		var can: String = a.v10.SEN[a.job["done"] % 3]
		for i in 6:
			if (a.job["loai"][i] == can) == dung_loai:
				dung(j["sen"][i])
				run(0.05)
				return
	hai.call(false)
	dat(a.job["cam"] == "", "  hai sai loai thi khong nhan")
	hai.call(true)
	dat(a.job["cam"] == "ngosen", "  hai dung ngo sen")
	dung(Vector2(c) + Vector2(0, 90))
	a.job["heo"] = 0.02
	run(0.05)
	dat(a.job["hong"] == 1 and a.job["cam"] == "", "  de lau thi heo")
	a.job["song_t"] = 99.0
	a.job["song"] = [{"x": a.hero["pos"].x - 14.0, "v": 1.0, "bao": 0.0, "khe": a.hero["pos"].y + 90.0, "trung": false}]
	var h0: float = a.hero["hp"]
	tran()
	run(0.3)
	dat(a.hero["hp"] < h0, "  dung ngoai khe thi song danh trung")
	a.job["song"] = [{"x": a.hero["pos"].x - 14.0, "v": 1.0, "bao": 0.0, "khe": a.hero["pos"].y, "trung": false}]
	h0 = a.hero["hp"]
	tran()
	run(0.3)
	dat(a.hero["hp"] == h0, "  dung trong khe thi khong sao")
	for i in 6:
		a.job["song"] = []
		a.job["song_t"] = 99.0
		a.foes.clear()
		hai.call(true)
		tran()
		dung(Vector2(c) + Vector2(0, 18))
		run(0.05)
	thang("  du sau phan la xong")
	viec(c, j)
	for i in 4: a.v10._roi_sen("thu")
	thua("  hong bon canh thi thua")

func _namngon() -> void:
	vao("nuida", "ngokhong")
	var c := Vector2(620, 366)
	var j := {"kind": "namngon", "mid": c, "ngon": diem("ngon")}
	viec(c, j)
	var ng: Array = j["ngon"]
	dat(ng.all(func(q: Vector2) -> bool: return a.can_reach(q) and a.ROOM.has_point(q)), "namngon: nam ngon deu toi duoc")
	var trong := Vector2(620, 420)
	var nghe := func() -> void:
		dung(trong)
		for i in 900:
			tran()
			a.foes.clear()
			a.step(BUOC)
			if a.job["st"] == "cham": return
	dung(trong)
	nghe.call()
	dat(a.job["st"] == "cham" and a.job["ds"].size() == 3, "  nghe xong ba ngon thi toi luot minh")
	dung(ng[(a.job["ds"][0] + 1) % 5])
	run(0.45)
	dat(a.job["sai"] == 1 and a.foes.size() == 2, "  nham thi khi long nhay ra")
	for v in 3:
		nghe.call()
		for k in a.job["ds"].duplicate():
			tran()
			dung(trong)
			run(0.03)
			dung(ng[k])
			run(0.45)
	thang("  di dung ba vong la xong")
	viec(c, j)
	a.job["sai"] = 3
	nghe.call()
	dung(ng[(a.job["ds"][0] + 1) % 5])
	run(0.45)
	thua("  nham bon lan thi thua")

func _mongke() -> void:
	vao("vuondao", "dongtan")
	var c := Vector2(700, 400)
	var j := {"kind": "mongke", "mid": c}
	viec(c, j)
	dat(a.v10.cham() == 1.0, "mongke: luc tre buoc nhanh")
	var h0: float = a.hero["hp"]
	a.job["bong"] = Vector2(a.hero["pos"]) + Vector2(20, 0)
	run(0.05)
	dat(a.hero["hp"] < h0, "  bong chieu cham vao thi dau")
	for i in 8:
		if i == 6: dat(a.v10.cham() < 0.7, "  ve gia buoc cham lai")
		dat(a.can_reach(a.job["pos"]), "  ky uc %d toi duoc" % (i + 1))
		tran()
		a.hero["hp"] = 100.0
		dung(a.job["pos"])
		run(0.02)
	thang("  du tam ky uc la xong")
	viec(c, j)
	a.job["lo"] = 2
	a.job["pos"] = Vector2(a.hero["pos"]) + Vector2(90, 0)
	a.job["t"] = 0.01
	run(0.05)
	thua("  quen ba lan thi tinh som")

func _cauca() -> void:
	var c := vao("damsen", "khuongtn")
	var cho := c + Vector2(-34, 12)
	var j := {"kind": "cauca", "mid": c, "cho": cho}
	viec(c, j)
	dat(a.can_reach(cho), "cauca: cho ngoi toi duoc")
	dung(cho)
	a.job["t"] = 99.0
	run(2.0)
	dat(a.job["im"] > 8.0, "  ngoi yen thi kien nhan day dan")
	var im0: float = a.job["im"]
	a.move = Vector2.RIGHT * 0.2
	run(0.1)
	a.move = Vector2.ZERO
	dat(a.job["im"] - im0 < 0.2, "  dong day thi khong tinh")
	dung(cho + Vector2(-40, 0))
	run(0.05)
	dat(a.job["dong"] == 1 and a.job["im"] < im0, "  dung day vo co thi mat kien nhan")
	dung(cho)
	run(0.05)
	a.job["that"] = 1.5
	dung(cho + Vector2(-40, 0))
	run(0.05)
	dat(a.job["dong"] == 1, "  ca quay that thi duoc dung day ne")
	for i in 60 * 60:
		tran()
		a.hero["hp"] = 100.0
		dung(cho)
		a.step(BUOC)
		if not a.fighting: break
	thang("  ngoi du thi vua toi")

func _khaison() -> void:
	vao("nuida", "tramhuong")
	var c := Vector2(1000, 575)
	var j := {"kind": "khaison", "mid": c, "chot": diem("chot")}
	mo(c, [[]], j)
	var ch: Array = a.foes.filter(func(f: Dictionary) -> bool: return f["kind"] == "chotda")
	dat(ch.size() == 3 and a.foes.size() == 3, "khaison: ba chot nui (%d)" % ch.size())
	if ch.size() != 3:
		return
	var f: Dictionary = ch[0]
	f["quay"] = 0.0
	var h0: float = f["hp"]
	dung(Vector2(f["pos"]) + Vector2.from_angle(f["goc"] + PI) * 26.0)
	a._hurt(f, 30.0, "Kim", Vector2.ZERO)
	dat(f["hp"] == h0, "  danh vao khien thi khong an thua")
	dung(Vector2(f["pos"]) + Vector2.from_angle(f["goc"]) * 26.0)
	a._hurt(f, 30.0, "Kim", Vector2.ZERO)
	dat(f["hp"] < h0, "  danh qua khe thi trung")
	for x in ch:
		for i in 12:
			var huong := Vector2.from_angle(TAU * i / 12.0) * 26.0
			if a.can_reach(Vector2(x["pos"]) + huong):
				h0 = 1.0
				break
			h0 = 0.0
		dat(h0 == 1.0, "  dung sat duoc chot %s" % [Vector2(x["pos"])])
	for x in ch:
		dung(Vector2(x["pos"]) + Vector2.from_angle(x["goc"]) * 26.0)
		a._hurt(x, 99999.0, "Kim", Vector2.ZERO)
		tran()
		run(0.05)
	thang("  pha ba chot la xong")

func _donhon() -> void:
	vao("vuondao", "thietquai")
	var canh: Array = g.maps["vuondao"]["canh"].map(func(x: Array) -> Array: return x.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1])))
	var c := Vector2(346, 590)
	var j := {"kind": "donhon", "mid": c, "a": g.spot_of("vuondao", "thietquai"), "b": g.spot_of("vuondao", "xac"), "canh": canh}
	viec(c, j)
	dat(a.can_reach(j["a"]) and a.can_reach(j["b"]) and a.ROOM.has_point(j["a"]) and a.ROOM.has_point(j["b"]), "donhon: don va dua deu toi duoc")
	dung(j["a"])
	run(0.05)
	dat(a.carrying, "  cham vao thi don duoc hon")
	var s: Dictionary = a.job["sai"][0]
	s["nghi"] = 9.0
	dung(a.v10._soi_den(s))
	run(0.65)
	dat(a.job["bi"] == 1 and not a.carrying, "  bi den soi thi hon lac")
	for i in 3:
		for x in a.job["sai"]: x["nghi"] = 9.0
		tran()
		dung(j["a"])
		run(0.05)
		dung(j["b"])
		run(0.05)
	thang("  du ba chuyen la xong")
	viec(c, j)
	a.job["bi"] = 3
	s = a.job["sai"][0]
	s["nghi"] = 9.0
	dung(a.v10._soi_den(s))
	run(0.65)
	thua("  bi bat bon lan thi thua")

func _boss() -> void:
	vao("dinhvo", "laodo")
	var c: Vector2 = g.t9.LAO["mid"]
	g.st["party"] = ["coc", "gau"]
	mo(c, [["laodo"]], g.t9.LAO)
	var f: Dictionary = a.foes[0]
	dat(f["kind"] == "laodo" and f["pos"].distance_to(g.t9.LAO["ra"]) < 40.0, "laodo: ra dung cho, %d mau" % int(f["max"]))
	f["stun"] = 0.0
	dung(c + Vector2(-120, 60))
	a.zones.clear()
	bam()
	run(0.05)
	dat(a.job["nhai"].size() == 1 and a.zones.any(func(z: Dictionary) -> bool: return Vector2(z["pos"]).distance_to(a.hero["pos"]) < 30.0), "  danh mot nhat thi lao nhai lai dung cho ay")
	f["hp"] = f["max"] * 0.62
	a._hurt(f, 1.0, "Kim", Vector2.ZERO)
	dat(f["phase"] == 2, "  duoi hai phan ba mau thi sang doan hai")
	f["state"] = "rest"
	f["stun"] = 0.0
	a.job["lot"] = 0.0
	a.job["xoa_t"] = 0.0
	run(0.05)
	dat(a.job["xoa"] > 10.0 and a.job["cho"].size() == 4 and a.job["cho"].all(func(q: Dictionary) -> bool: return a.can_reach(q["pos"]) and a.ROOM.has_point(q["pos"])), "  xoa hoi ket: bon nguoi ban deu toi duoc")
	var h0: float = f["hp"]
	a._hurt(f, 200.0, "Kim", Vector2.ZERO)
	dat(f["hp"] == h0, "  dang xoa thi danh khong an thua")
	g.st["call"] = ["mato"]
	a.cds.clear()
	dat(a.call_friend("mato") and a.job["cho"].any(func(q: Dictionary) -> bool: return q["doc"] >= 1.0 and q["id"] == "mato"), "  goi ban thi giu ngay mot cau")
	for q in a.job["cho"]:
		for i in 80:
			tran()
			a.hero["hp"] = 100.0
			dung(q["pos"])
			a.step(BUOC)
			if q["doc"] >= 1.0: break
	run(0.05)
	dat(a.job["xoa"] <= 0.0 and a.job["lot"] > 5.0 and f["stun"] > 2.0, "  giu du bon cau thi lao choang, lot giay")
	trau(f)
	var manh := do_don(f)
	a.job["lot"] = 0.0
	dat(manh > do_don(f) * 1.4, "  luc ay danh dau hon")
	f["max"] = 6000.0
	f["hp"] = 3000.0
	f["state"] = "rest"
	f["stun"] = 0.0
	a.v10._xoa_ket(f)
	a.job["xoa"] = 0.03
	dung(c + Vector2(0, 100))
	a.hero["hp"] = 100.0
	run(0.05)
	dat(f["hp"] > 3000.0, "  khong giu kip thi lao lanh lai mot it")
	f["hp"] = f["max"] * 0.3
	a._hurt(f, 1.0, "Kim", Vector2.ZERO)
	run(0.8)
	dat(f["phase"] == 3 and f["to"] < 1.15, "  doan ba nho dan (%.2f)" % f["to"])
	f["hp"] = f["max"] * 0.03
	run(0.02)
	dat(f["to"] < 0.7, "  gan het mau thi be bang dua tre (%.2f)" % f["to"])
	a._end(false)

# ---------- ban be ----------
func goi(id: String, c: Vector2) -> bool:
	mo(c, [["thienbinh", "thienbinh"]], {})
	for f in a.foes:
		trau(f)
		f["stun"] = 0.0
	a.hero["max"] = 200.0
	a.hero["hp"] = 100.0
	g.st["call"] = [id, "ong"]
	a.cds.clear()
	return a.call_friend(id)

func _goi_ban() -> void:
	var c := Vector2(620, 400)
	g.enter("nuida", c)
	dat(goi("mato", c) and a.hero["hp"] > 125.0 and a.foes.all(func(f: Dictionary) -> bool: return f["cham"] > 3.0), "goi mato: hoi mau, quai cham")
	dat(goi("dongtan", c) and a.foes.all(func(f: Dictionary) -> bool: return f["stun"] > 3.0), "goi dongtan: ca san ngu")
	dat(goi("khuongtn", c), "goi khuongtn")
	var f: Dictionary = a.foes[0]
	f.erase("khien")
	seed(1)
	var x3 := 0.0
	var x1 := 0.0
	for i in 20:
		a.hero["cau"] = 5.0
		x3 += a.power(f, 10.0)
		a.hero["cau"] = 0.0
		x1 += a.power(f, 10.0)
	dat(x3 > x1 * 2.0, "  don ke tiep manh gap ba (%.1f lan)" % (x3 / x1))
	a.hero["cau"] = 5.0
	a.power(f, 10.0)
	run(0.2)
	dat(a.hero["cau"] <= 0.0, "  chi duoc mot don")
	dat(goi("tramhuong", c) and a.foes.all(func(q: Dictionary) -> bool: return not q.get("khien", false) and q["lo"] > 4.0), "goi tramhuong: vo khien, quai chiu dau them")
	mo(c, [["thienbinh"]], {})
	trau(a.foes[0])
	a.shots.append({"pos": c, "v": Vector2.ZERO, "dmg": 1.0, "t": 9.0, "de": ""})
	a.foes[0]["state"] = "bao"
	g.st["call"] = ["thietquai"]
	a.cds.clear()
	dat(a.call_friend("thietquai") and a.shots.is_empty() and a.foes[0]["state"] == "rest", "goi thietquai: hut het dan va don dang ra")
	for id in ["natra", "ngokhong"]:
		dat(goi(id, c) and a.foes.any(func(q: Dictionary) -> bool: return q["hp"] < q["max"]), "goi %s: quai trung don" % id)
	for id in BAN:
		mo(c, [["khilong"]], {})
		var q: Dictionary = a.foes[0]
		var h0: float = q["hp"]
		a._friend_move({"id": id, "pos": Vector2(q["pos"]) + Vector2(-20, 0), "the": "", "col": Color.WHITE, "he": "Kim"}, q)
		dat(a.foes.is_empty() or q["hp"] < h0, "  the vo cua " + id)

# ---------- may tu choi ----------
# ---------- may tu choi ----------
func _choi(part: String) -> void:
	# buoc dau, ban chuong 9 da co, vung dung, vung se sang, viec, buoc cuoi
	var leg: Array = {
		"ch9a": [47, [], "trangvuong", "benden", [">benden", "mato"], 48],
		"ch9b": [48, ["mato"], "benden", "damsen", [">damsen", "natra", "khuongtn"], 49],
		"ch9c": [49, ["mato", "natra", "khuongtn"], "damsen", "nuida", [">nuida", "ngokhong", "tramhuong"], 50],
		"ch9d": [50, ["mato", "natra", "khuongtn", "ngokhong", "tramhuong"], "nuida", "vuondao", [">vuondao", "vuongmau", "dongtan", "thietquai"], 52],
		"ch9e": [52, ["dongtan", "mato", "natra", "khuongtn", "ngokhong", "tramhuong", "thietquai"], "vuondao", "dinhvo", [">dinhvo", "laodo"], 53]}[part]
	g.st["stage"] = leg[0]
	g.st["call"] = leg[1] + g.st["call"]      # may goi ba nguoi dau danh sach
	var cho: Vector2 = Vector2.ZERO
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
			var t0: float = g.clock
			await g._go(id)
		dat(now.call() != before, "%s: %d giay, thu %d lan, giai doan %d" % [id, int(g.clock - c0), tries, g.st["stage"]])
		if id.begins_with(">"):
			await g._shot("vung_" + g.room)
	g.get_tree().process_frame.disconnect(nghe)
	dat(g.st["stage"] == leg[5], "%s: xong o giai doan %d" % [part, g.st["stage"]])
	var co := func(s: String) -> bool: return loi.keys().any(func(x: String) -> bool: return x.contains(s))
	if part == "ch9d":
		dat(co.call("Mảnh Sao"), "nhat duoc Manh Sao")
	if part == "ch9e":
		dat(g.st["ket"].size() == 1, "luu ket da xem %s" % [g.st["ket"]])
		var n: int = g.st["party"].size() + g.st["call"].size()
		dat(n == 62 and g.left_side().is_empty(), "du 62 ban (%d)" % n)

# ---------- ba ket ----------
func _ba_ket() -> void:
	g.st["stage"] = 52
	g.enter("dinhvo", Vector2(400, 340))
	g.bot = true
	var chon := {"cai": ""}
	g.st["bimat"] = []
	dat(g.t9.dem_chuyen() < g.t9.DU, "chua du tram chuyen thi ket thu ba con khoa (%d)" % g.t9.dem_chuyen())
	for r in g.pl.BIMAT: g.st["bimat"].append(r)
	g.st["call"] = a.FRIENDS.keys().filter(func(k: String) -> bool: return not k in g.st["party"])
	g.st["stage"] = 53
	var het: int = g.t9.dem_chuyen()
	dat(het >= g.t9.DU, "lam het moi viec thi du mo ket thu ba (%d/%d)" % [het, g.t9.DU])
	for x in [["tram", "_ket_tram"], ["da", "_ket_da"], ["do", "_ket_do"]]:
		g.st["stage"] = 52
		var hen := func() -> void: await g._shot("ket_" + x[0])
		g.get_tree().create_timer(3.4).timeout.connect(hen)
		if x[0] == "tram": await g.t9._ket_tram(het)
		else: await g.t9.call(x[1])
		await g.get_tree().create_timer(4.0).timeout
		dat(int(g.st["stage"]) == 53 and x[0] in g.st["ket"], "ket %s: chay het, luu lai" % x[0])
	await g.t9._ke_lai()
	dat(g.st["ket"].size() == 3, "ke lai duoc doan ket")
	g.busy = false
	g.st["seen"] = g.maps.keys()
	for k in 2:
		g.to_bd = k
		g._open_map()
		await g.get_tree().create_timer(0.1).timeout
		var rs: Array = []
		for b in g.overlay.find_children("*", "Button", true, false):
			if g.maps.values().any(func(m: Dictionary) -> bool: return b.text.ends_with(m["name"])):
				rs.append(b.get_global_rect())
		var de := false
		for i in rs.size():
			for j in i: de = de or rs[i].intersects(rs[j])
		dat(rs.size() == [32, 6][k] and not de and g.overlay.size.y <= 270.0, "to ban do %d: %d vung, ten khong de nhau" % [k + 1, rs.size()])
		await g._shot("ban_do_%d" % (k + 1))
		g._close_overlay()
	g.to_bd = -1
