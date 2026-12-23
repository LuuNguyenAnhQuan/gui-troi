extends RefCounted
# Bai tu kiem chuong 6. main.gd goi: await preload("res://thu6.gd").new().chay(self, part)
# ch6 = kiem tung luat; ch6a..ch6e = may tu choi tung doan.

const VUNG := ["congmay", "dongnang", "bienbac", "batchu"]
const BAN := {"nuoa": [32, "congmay"], "banco": [33, "congmay"], "khoaphu": [33, "dongnang"], "haunghe": [34, "dongnang"], "tinhve": [34, "bienbac"], "daivu": [35, "batchu"], "hinhthien": [36, "batchu"], "congc": [36, "batchu"]}
const QUAI := ["thu5", "tphuong", "cungky", "songdu", "mtroi", "congcong"]
const BUOC := 1.0 / 60.0
var g                            # main.gd
var a                            # arena
var v6                           # viec6.gd dang chay trong arena
var ket: Array = []              # ket qua cac tran: true thang, false thua

func chay(game, part: String) -> void:
	g = game
	a = game.arena
	g.st = g._new_state()
	g.st["stage"] = 32
	g.st["vo"] = g.VO.ORDER.duplicate()
	g.st["mon"] = "hoa"
	g.st["party"] = ["coc", "gau", "phuc"]
	g.st["call"] = ["ong", "cua", "cop", "giong", "son", "tiem", "vua", "my", "so", "tam", "sanh", "lieu", "chu", "tan", "su", "ly", "khoai", "vong", "cuoi", "hanh", "tolich", "thandc", "nuong", "mye", "thuta", "damsan", "om", "dit", "ailac", "tho", "dnoi"]
	g.st["items"].merge({"riu4": 1, "to4": 1, "chung2": 1}, true)
	g.st["wear"].merge({"vu": "riu4", "ao": "to4"}, true)
	if part != "ch6":
		await _choi(part)
		return
	g.st["wear"] = g.DO.DAU.duplicate()
	g.st["party"] = []
	for p in a.get_property_list():
		var o: Variant = a.get(p["name"]) if p["type"] == TYPE_OBJECT or p["type"] == TYPE_NIL else null
		if o is RefCounted and o.has_method("khoi_dong"):
			v6 = o
	g._check(v6 != null, "arena co viec6")
	g.busy = true
	g.set_process(false)
	var nghe := func(w: bool) -> void: ket.append(w)
	a.finished.connect(nghe)
	_ban_do()
	_ban_va_quai()
	_go_ket()
	if v6 != null:
		_lo()
		_duoi()
		_lap()
		_khoi()
		_chong()
		_chin()
		_nhip()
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
	if j.get("kind", "") == "duoi":
		g.lock = Rect2()
	else:
		g.lock = Rect2(g._cam_at(at), Vector2(480, 270))
		g.cam = g.lock.position
		a.ROOM = Rect2(g.lock.position + Vector2(12, 34), Vector2(456, 218)).intersection(a.ROOM)
	a.hero["pos"] = at + Vector2(0, 24)
	a.begin(w, j)
	a.move = Vector2.ZERO
	tran()
	a.job["moi_t"] = 999.0            # khong cho quai keo toi them trong luc kiem
	ket.clear()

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
		var m: Dictionary = g.maps[r]
		var da := loang(r)
		var hong: Array = []
		for k in m["spots"]:
			if not gan(da, m["spots"][k][0], m["spots"][k][1]):
				hong.append(k)
			if k.begins_with("ruong") and not g.RUONG.has(r + k):
				hong.append(k + " khong co cap")
		for p in m["packs"]:
			if not gan(da, p["pos"][0], p["pos"][1], 0):
				hong.append("bai quai %s" % [p["pos"]])
			for w in p["waves"]:
				for k in w:
					if not a.FOES.has(k):
						hong.append("quai la " + k)
		dat(hong.is_empty(), "  %s: diem, ruong va bai quai deu toi duoc %s" % [r, hong])
		for x in m["exits"]:
			var q: Array = x["rect"]
			var o: Dictionary = g.maps[x["to"]]
			var ve: bool = o["exits"].any(func(y: Dictionary) -> bool: return y["to"] == r)
			dat(ve and gan(da, q[0] + q[2] / 2.0, q[1] + q[3] / 2.0, 1) and gan(da, x["back"][0], x["back"][1], 0) and gan(loang(x["to"]), x["at"][0], x["at"][1], 0), "  loi %s sang %s: ra duoc, co loi ve" % [r, x["to"]])
	var cd := loang("chudong")
	var len_may: Array = g.maps["chudong"]["exits"].filter(func(x: Dictionary) -> bool: return x["to"] == "congmay")
	dat(len_may.size() == 1 and gan(cd, len_may[0]["back"][0], len_may[0]["back"][1], 0) and gan(cd, len_may[0]["rect"][0] + 7, len_may[0]["rect"][1] + 40, 1), "Doi Chu Dong co loi len Cong May")
	dat(g.NODES.size() == 32, "ban do lon co 32 noi (%d)" % g.NODES.size())

func _ban_va_quai() -> void:
	for id in BAN:
		dat(a.FRIENDS.has(id) and g.art.spr.has(id) and a.hu.has_method("f_" + id), "ban %s: du lieu, hinh, hieu ung" % id)
		g.st["stage"] = BAN[id][0]
		g.enter(BAN[id][1], Vector2(g.maps[BAN[id][1]]["start"][0], g.maps[BAN[id][1]]["start"][1]))
		dat(g.things.any(func(t: Dictionary) -> bool: return t["id"] == id), "  gap %s o %s" % [id, BAN[id][1]])
	g.st["stage"] = 36
	dat(a.FRIENDS.size() == 55, "du 55 ban (%d)" % a.FRIENDS.size())
	for k in QUAI:
		dat(a.FOES.has(k) and g.art.spr.has(k) and g.art.spr[k].has("white"), "quai %s: du lieu, hinh, ban chop trang" % k)

# quai bi danh lot vao tuong thi phai duoc keo ra, khong thi tran khong bao gio het
func _go_ket() -> void:
	g.enter("loa", Vector2(300, 520))
	mo(Vector2(300, 520), [["ambinh"]], {})
	var ok := 0
	var thu := 0
	for y in range(int(a.ROOM.position.y) + 24, int(a.ROOM.end.y) - 24, 32):
		for x in range(int(a.ROOM.position.x) + 24, int(a.ROOM.end.x) - 24, 32):
			if not g.blocked(Vector2(x, y)) and a.can_reach(Vector2(x, y)):
				continue
			thu += 1
			var f: Dictionary = a.foes[0]
			f["pos"] = Vector2(x, y)
			f["stun"] = 9.0
			a.hero["safe"] = 9.0
			for i in 120:
				a.step(BUOC)
			if not g.blocked(f["pos"]) and a.can_reach(f["pos"]):
				ok += 1
	dat(thu > 3 and ok == thu, "quai lot vao tuong duoc keo ra (%d/%d cho)" % [ok, thu])
	a._end(false)

# ---------- tung viec ----------
func _lo() -> void:
	var c := Vector2(395, 412)
	vao("congmay", "nuoa")
	mo(c, [["thu5"]], {"kind": "lo", "pos": c})
	a._spawn("thu5", c + Vector2(110, 0))      # viec nay tu goi quai, khong theo dot
	var f: Dictionary = a.foes[0]
	f["stun"] = 99.0
	f["khungroi"] = true
	f["pos"] = c + Vector2(110, 0)
	f["he"] = "Thổ"
	f["max"] = 99999.0
	f["hp"] = 99999.0
	var do_don := func(he: String) -> float:
		var t := 0.0
		for i in 12:
			var h0: float = f["hp"]
			a._hurt(f, 100.0, he, Vector2.ZERO)
			t += (h0 - f["hp"]) / g.troi.boost(he) / 12.0
		return t
	var dung_he: float = do_don.call("Mộc")
	var sai_he: float = do_don.call("Kim")
	dat(absf(dung_he - 160.0) < 14.0 and absf(sai_he - 60.0) < 7.0, "lo: dung he an 1,6 lan, sai he con 0,6 (%.0f va %.0f)" % [dung_he, sai_he])
	f["hp"] = 1.0
	a._hurt(f, 100.0, "Mộc", Vector2.ZERO)
	dat(a.job["da"].size() == 1 and a.job["da"][0]["he"] == "Thổ", "  con thu tan thi nha da dung he")
	if a.job["da"].is_empty():
		return
	tran()
	dung(a.job["da"][0]["pos"])
	run(0.05)
	dat(a.carrying and a.job.get("mang", "") == "Thổ", "  buoc qua thi om da")
	dung(c + Vector2(100, 20))
	tran()
	a.hit_hero(3.0, Vector2.RIGHT)
	run(0.15)
	dat(not a.carrying and a.job["da"].size() == 1, "  trung don thi roi da, da van con")
	run(1.2)
	if not a.carrying:
		dung(a.job["da"][0]["pos"])
		run(0.05)
	dat(a.carrying, "  nhat lai duoc")
	dung(c)
	run(0.05)
	dat(a.job["done"] == 1 and not a.carrying, "  ve lo thi tinh mot vien")
	a.job["done"] = 4
	a.job["da"] = [{"pos": c + Vector2(80, 10), "he": "Kim", "t": 0.0}]
	dung(c + Vector2(80, 10))
	run(0.05)
	dung(c)
	run(0.05)
	thang("  du nam vien thi thang")

func _duoi() -> void:
	var o := vao("dongnang", "khoaphu")
	var ao: Array = g.maps["dongnang"]["goc"].map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
	var j := {"kind": "duoi", "ong": o, "b": g.spot_of("dongnang", "het"), "ao": ao}
	mo(o, [["nang"]], j)
	a.foes.clear()
	a.job["de"] = 999.0
	dat(ao.size() == 5 and ao.all(func(q: Vector2) -> bool: return not g.blocked(q)), "duoi: nam vung nuoc deu dung vao duoc")
	dung(ao[0])
	run(0.7)
	dat(a.job["nuoc"] >= 99.0, "  dung o vung nuoc thi day bau")
	a.job["nuoc"] = 50.0
	dung(Vector2(a.job["ong"]) + Vector2(110, 40))
	run(0.5)
	var nang: float = 50.0 - a.job["nuoc"]
	a.job["nuoc"] = 50.0
	dung(Vector2(a.job["ong"]) + Vector2(-42, 6))
	run(0.5)
	var bong: float = 50.0 - a.job["nuoc"]
	dat(bong > 0.0 and nang > bong * 3.0, "  di trong bong ong nuoc can cham (%.1f so voi %.1f)" % [bong, nang])
	a.job["nuoc"] = 100.0
	a.job["khat"] = 80.0
	dung(a.job["ong"])
	run(0.05)
	dat(a.job["khat"] < 35.0 and a.job["nuoc"] == 0.0, "  dua nuoc thi ong bot khat")
	a.job["ong"] = a.job["b"]
	run(0.05)
	thang("  ong toi rung dao thi thang")
	mo(o, [["nang"]], j)
	a.job["khat"] = 99.99
	run(0.1)
	thua("  khat day 100 thi thua")

func _lap() -> void:
	var c := vao("bienbac", "bobien")
	var dong := [Vector2(500, 270), Vector2(494, 350), Vector2(500, 430)]
	mo(c, [["songdu"]], {"kind": "lap", "dong": dong})
	a.foes.clear()
	dat(dong.all(func(q: Vector2) -> bool: return a.ROOM.has_point(q) and a.can_reach(q) and not g.blocked(q)) and a.can_reach(Vector2(v6.BO_NUOC + 6.0, 350)), "lap: ba dong da va mep nuoc deu toi duoc")
	a.job["chim"] = 999.0
	a.clock = 4.9
	dung(dong[0])
	run(0.05)
	dat(a.carrying, "  toi dong da thi om duoc")
	a.clock = 3.6
	dung(Vector2(v6.BO_NUOC + 6.0, 300))
	run(0.05)
	dat(a.carrying and a.job["done"] == 0, "  nuoc len thi chua nem duoc")
	a.clock = 0.0
	run(0.05)
	dat(not a.carrying and a.job["done"] == 1, "  nuoc rut thi nem duoc")
	a.job["ke"] = []
	tran()
	a.clock = 5.2
	dung(Vector2(610, 400))
	var h0: float = a.hero["hp"]
	run(0.05)
	dat(a.hero["hp"] < h0, "  song danh trung nguoi dung ngoai bai")
	a.job["ke"] = [Vector2(706, 400)]
	tran()
	a.clock = 5.2
	dung(Vector2(610, 400))
	h0 = a.hero["hp"]
	run(0.05)
	dat(a.hero["hp"] == h0, "  nap sau vien da da nem thi khong sao")
	a.job["chim"] = 0.01
	a.job["done"] = 3
	run(0.05)
	dat(a.job["done"] == 4, "  Tinh Ve cung tha mot vien")
	a.job["chim"] = 999.0
	a.job["done"] = 9
	a.carrying = true
	a.clock = 0.0
	dung(Vector2(v6.BO_NUOC + 6.0, 300))
	run(0.05)
	thang("  du muoi vien thi thang")

func _khoi() -> void:
	vao("batchu", "daivu")
	var cua := [Vector2(140, 440), Vector2(262, 474), Vector2(388, 436)]
	var j := {"kind": "khoi", "pos": Vector2(262, 334), "cua": cua, "mid": Vector2(265, 440)}
	mo(j["mid"], [["songdu"]], j)
	a.foes.clear()
	dat(cua.all(func(q: Vector2) -> bool: return a.ROOM.has_point(q) and a.can_reach(q) and not g.blocked(q)), "khoi: ba cua nhanh deu toi duoc")
	a.job["lu"] = 60.0
	dung(cua[0])
	run(4.0)
	dat(a.job["mo"][0] > 0.5 and a.job["mo"][0] < 1.0 and a.job["lu"] > 60.0, "  dang dao thi lu van dang")
	run(1.0)
	dat(a.job["mo"][0] >= 1.0 and a.job["lu"] < 55.0, "  thong mot nhanh thi lu ha")
	dung(cua[1])
	a.hero["state"] = "chem"
	a.hero["t"] = -9.0
	run(0.5)
	dat(a.job["mo"][1] == 0.0, "  dang danh thi khong dao duoc")
	a.hero["state"] = ""
	a.job["mo"] = [1.0, 1.0, 1.0]
	run(3.0)
	thang("  ba nhanh cung chay thi thang")
	mo(j["mid"], [["songdu"]], j)
	a.job["lu"] = 99.99
	run(0.1)
	thua("  lu day thi thua")

func _chong() -> void:
	var c := vao("congmay", "banco")
	var goc4 := [c + Vector2(-120, -32), c + Vector2(120, -32), c + Vector2(-95, 53), c + Vector2(95, 53)]
	var j := {"kind": "chong", "pos": c, "goc4": goc4}
	mo(c, [["thu5"]], j)
	a.foes.clear()
	dat(goc4.all(func(q: Vector2) -> bool: return a.ROOM.has_point(q) and a.can_reach(q)), "chong: bon goc troi deu toi duoc")
	a.job["cao"] = [80.0, 50.0, 80.0, 80.0]
	dung(goc4[1])
	run(1.0)
	dat(a.job["cao"][1] > 85.0 and a.job["cao"][0] < 78.0, "  dung duoi thi goc ay len, goc khac ha")
	a.job["cao"] = [0.02, 100.0, 100.0, 100.0]
	run(0.05)
	dat(a.fighting and a.job["roi_n"] == 1 and a.job["cao"][0] > 50.0, "  mot goc sup thi chua thua")
	a.job["roi_n"] = 2
	a.job["cao"] = [0.02, 100.0, 100.0, 100.0]
	tran()
	run(0.05)
	thua("  goc thu ba sup thi thua")
	mo(c, [["thu5"]], j)
	a.job["con"] = 0.01
	run(0.05)
	thang("  du gio thi thang")

func _chin() -> void:
	vao("dongnang", "haunghe")
	var c := Vector2(2400, 250)
	var j := {"kind": "chin", "pos": c, "mid": c}
	mo(c, [["mtroi"]], j)
	a._spawn("mtroi", c + Vector2(90, 0))
	var f: Dictionary = a.foes[0]
	a.hero["safe"] = 999.0
	f["hp"] = 1.0
	a._hurt(f, 90.0, "Thủy", Vector2.ZERO)
	dat(a.job["done"] == 1, "chin: tat mot mat troi thi tinh mot")
	for lan in 2:
		if lan == 1:
			mo(c, [["mtroi"]], j)
		a.foes.clear()
		a.job["done"] = 9
		tran()
		run(0.05)
		dat(a.foes.size() == 1 and a.foes[0].has("xin"), "  con thu muoi hien ra xin tha")
		if a.foes.is_empty():
			return
		f = a.foes[0]
		a.in_ally = true
		a._hurt(f, 500.0, "Thủy", Vector2.ZERO)
		a.in_ally = false
		dat(a.foes.has(f) and a.fighting and a.job["cuoi"] == 0, "  don cua ban khong dung toi no")
		if lan == 0:
			run(3.7)
			thang("  dung tay cho thi thang")
			continue
		a.hero["state"] = "chem"
		a._hurt(f, 500.0, "Thủy", Vector2.ZERO)
		dat(a.fighting and a.foes.has(f) and a.job["cuoi"] == 1, "  lo tay mot nhat thi duoc nhac")
		a.clock += 1.0
		a.hero["state"] = "chem"
		a._hurt(f, 500.0, "Thủy", Vector2.ZERO)
		thua("  nhat thu hai thi troi toi, thua")

func bam() -> void:                   # bam danh mot cai
	tran()
	a.want_atk = 0.1
	a.step(BUOC)

func _nhip() -> void:
	var c := vao("batchu", "hinhthien")
	mo(c, [[]], {"kind": "nhip", "pos": c})
	dung(c + Vector2(-30, 6))
	var h0: float = a.hero["hp"]
	a.job["t"] = 0.8
	bam()
	dat(a.job["hut"] == 1 and a.hero["hp"] < h0 and a.job["done"] == 0, "nhip: bam som thi mat mau")
	a.job["danh"] = false
	a.job["t"] = 0.05
	bam()
	dat(a.job["done"] == 1 and a.job["hut"] == 1, "  bam dung nhip thi duoc tinh")
	a.job["danh"] = false
	a.job["t"] = 0.0
	h0 = a.hero["hp"]
	run(0.3)
	dat(a.job["hut"] == 2 and a.hero["hp"] < h0, "  bo lo nhip cung mat mau")
	a.job["done"] = 6
	a.job["danh"] = true
	a.job["t"] = 0.0
	run(0.25)
	dat(a.job["nhip"] < 1.0, "  qua sau nhip thi nhanh hon")
	a.job["done"] = 11
	a.job["danh"] = false
	a.job["t"] = 0.05
	bam()
	thang("  du muoi hai nhip thi thang")
	mo(c, [[]], {"kind": "nhip", "pos": c})
	dung(c + Vector2(-30, 6))
	a.hero["hp"] = 3.0
	a.job["t"] = 0.0
	run(0.3)
	thua("  het mau thi thua")

func _boss() -> void:
	vao("batchu", "congc")
	var mid := Vector2(780, 322)
	var go := [Vector2(620, 332), Vector2(780, 408), Vector2(940, 332)]
	var j := {"kind": "cong", "pos": mid, "mid": mid, "go": go, "nui": Vector2(780, 262), "chan_nui": 300.0, "lado": Vector2(640, 285)}
	mo(mid, [["congcong"]], j)
	dat(a.foes.size() == 1 and a.foes[0]["kind"] == "congcong", "boss Cong Cong hien ra")
	if a.foes.is_empty():
		return
	var f: Dictionary = a.foes[0]
	dat(go.all(func(q: Vector2) -> bool: return a.ROOM.has_point(q) and a.can_reach(q + Vector2(0, -7)) and v6.tren_go(q + Vector2(0, -7))), "  ba go da cao deu len duoc")
	# huc nui
	var huc := func(p: Vector2, d: Vector2) -> void:
		f["pos"] = p
		f["stun"] = 0.0
		f["nga"] = 0.0
		f.merge({"dir": d, "state": "danh", "move": "huc", "did": false, "t": 1.1}, true)
	dung(Vector2(600, 440))
	huc.call(Vector2(780, 330), Vector2.UP)
	run(0.5)
	dat(f["stun"] > 2.5 and f["nga"] > 2.5, "  huc trung nui thi choang lau, an don gap doi")
	tran()
	huc.call(Vector2(700, 340), Vector2.LEFT)
	run(0.5)
	dat(f["stun"] > 1.0 and f["nga"] <= 0.0, "  huc trung go da thi choang ngan")
	tran()
	dung(Vector2(700, 390))
	huc.call(Vector2(780, 390), Vector2.LEFT)
	var h0: float = a.hero["hp"]
	run(0.4)
	dat(a.hero["hp"] < h0, "  dung yen giua duong huc thi trung don")
	# song
	var song := func() -> void:
		tran()
		f["pos"] = Vector2(900, 440)
		f["stun"] = 0.0
		f.merge({"state": "danh", "move": "song", "did": false, "t": 1.7, "ben": 1.0}, true)
	song.call()
	dung(go[0] + Vector2(0, -7))
	h0 = a.hero["hp"]
	run(1.6)
	dat(a.hero["hp"] == h0 and f["did"], "  song quet: dung tren go cao thi khong sao")
	song.call()
	dung(Vector2(700, 390))
	h0 = a.hero["hp"]
	run(1.6)
	dat(a.hero["hp"] < h0, "  dung duoi dat thi bi cuon")
	# bon hoi, moi hoi mat mot phan tu mau
	var hoi := [f["phase"]]
	for k in [0.76, 0.74, 0.49, 0.24]:
		f["hp"] = f["max"] * k
		a._hurt(f, 1.0, "Thổ", Vector2.ZERO)
		hoi.append(f["phase"])
	dat(hoi == [1, 1, 2, 3, 4], "  cu mat mot phan tu mau thi len mot hoi %s" % [hoi])
	# san nghieng va Dai Vu
	f["stun"] = 99.0
	tran()
	a.hero["safe"] = 999.0
	dung(Vector2(700, 390))
	run(0.6)
	dat(a.job["nghieng"] != Vector2.ZERO and Vector2(a.hero["pos"]).distance_to(Vector2(700, 390)) > 8.0, "  san nghieng keo Khoi troi di")
	f.merge({"state": "bao", "move": "song", "ben": 1.0, "t": 1.0}, true)
	g.st["call"] = ["daivu", "ong"]
	a.cds.clear()
	dat(a.call_friend("daivu") and a.job["khoi"] > 9.0 and f["state"] == "rest", "  goi Dai Vu thi con song dang dang tan ngay")
	dung(Vector2(700, 390))
	run(0.6)
	dat(a.job["nghieng"] == Vector2.ZERO and Vector2(a.hero["pos"]).distance_to(Vector2(700, 390)) < 1.0, "  dat dung yen")
	f["state"] = "rest"
	f["t"] = 0.01
	f["stun"] = 0.0
	var co_song := false
	for i in 60 * 8:
		a.step(BUOC)
		co_song = co_song or f["move"] == "song" and f["state"] in ["bao", "danh"]
	dat(not co_song, "  tam giay lien khong co song nao")
	run(3.0)
	dat(a.job["khoi"] <= 0.0, "  het muoi giay thi nuoc tro lai")
	f["hp"] = 2.0
	a._hurt(f, 90.0, "Thổ", Vector2.ZERO)
	dat(f.has("quy") and a.hoi, "  het mau thi quy, hoi Roi sao nua")
	a.answer(f, false)
	dat(a.foes.has(f) and not a.hoi and absf(f["hp"] - f["max"] * 0.2) < 2.0, "  tra loi sai thi dung day voi 20% mau")
	f["hp"] = 2.0
	a._hurt(f, 90.0, "Thổ", Vector2.ZERO)
	a.answer(f, true)
	run(0.1)
	thang("  tra loi dung thi thang")
	dat(g.HOI.has("congcong") and g.pl.BOSS_QUAI.has("congcong"), "  boss co cau hoi va muc suc manh")

func _goi_ban() -> void:
	var c := Vector2(700, 420)
	g.enter("batchu", c)
	var xem := func() -> Array: return [a.hero["armor"], a.hero["tro"], a.hero["nhanh"], a.hero["dkr"], a.foes.map(func(x: Dictionary) -> Array: return [x["hp"], x["stun"], x.get("lo", 0.0), x.get("chay", 0.0)])]
	for id in BAN:
		mo(c, [["cungky", "cungky"]], {})
		g.st["call"] = [id, "ong"]
		a.cds.clear()
		var x0: Array = xem.call()
		dat(a.call_friend(id) and xem.call() != x0, "goi %s co tac dung" % id)
		mo(c, [["cungky"]], {})
		var f: Dictionary = a.foes[0]
		var h0: float = f["hp"]
		a._friend_move({"id": id, "pos": Vector2(f["pos"]) + Vector2(-20, 0), "the": "", "col": Color.WHITE, "he": "Kim"}, f)
		dat(a.foes.is_empty() or f["hp"] < h0, "  the vo cua " + id)

# ---------- may tu choi ----------
func _choi(part: String) -> void:
	var leg: Array = {
		"ch6a": [32, [], "chudong", Vector2(960, 330), [">congmay", "nuoa", "banco"], 33],
		"ch6b": [33, ["nuoa", "banco"], "congmay", Vector2(900, 452), [">dongnang", "khoaphu", "haunghe"], 34],
		"ch6c": [34, ["nuoa", "banco", "khoaphu", "haunghe"], "dongnang", Vector2(2560, 250), [">bienbac", "tinhve"], 35],
		"ch6d": [35, ["nuoa", "banco", "khoaphu", "haunghe", "tinhve"], "bienbac", Vector2(310, 640), [">batchu", "daivu", "hinhthien"], 36],
		"ch6e": [36, ["nuoa", "banco", "khoaphu", "haunghe", "tinhve", "daivu", "hinhthien"], "batchu", Vector2(560, 400), ["congc"], 37]}[part]
	g.st["stage"] = leg[0]
	g.st["call"] = leg[1] + g.st["call"]
	if part == "ch6e":                # may goi ba nguoi dau danh sach
		g.st["call"].erase("daivu")
		g.st["call"].push_front("daivu")
	g.enter(leg[2], leg[3])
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
	if part == "ch6e":
		var co := func(s: String) -> bool: return loi.keys().any(func(x: String) -> bool: return x.contains(s))
		dat(co.call("Mảnh Sắt"), "nhat duoc Manh Sat")
		dat(co.call("HẾT CHƯƠNG 6"), "co loi ket chuong 6")
		var n: int = g.st["party"].size() + g.st["call"].size()
		dat(n == 42, "du 42 ban (%d)" % n)
		await g._shot("ket_chuong_6")
