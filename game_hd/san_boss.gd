extends RefCounted
# Vung san boss: 12 boss, luat don danh, vao ra vung, so san than. Bang chon nam o san_bang.gd, so lieu o san_so.gd.
# a = arena, g = main. Ban do san nam rieng o art.san, chi muon vao g.maps luc dang dung trong vung.
#
# Moi don cua boss la mot "vat" trong ds: {k, cho, bao, bao0, t, dmg, ...}. cho = chua hien, bao = dang bao truoc, t = dang danh.
#   vach a b w | tron p r | vanh p r0 r1 | quat p g goc r | song p v lo | vong p r v khe | bay p.. | tia p g v L w | san an | o le | hut p

const SO := preload("res://san_so.gd")
const DO_BAO := Color("#ff4a2a")
var a
var g
var ds: Array = []
var hoi := {}                    # boss -> g.clock luc hoi lai
var vung_cu := ""                # ban do san dang muon vao g.maps
var bang                         # san_bang.gd
var keo := 0.0                   # Khoi dang bi keo ve cho nao
var keo_ve := Vector2.ZERO
var dem := {"trung": 0, "don": 0, "ne": 0}
var rd := RandomNumberGenerator.new()
var pb = preload("res://pho_ban.gd").new()      # pho ban choi mot minh: 30 boss danh bang bo vat o day
var dang_du := 0                 # do du cua tran dang danh, 0 la boss thuong

func _init() -> void:
	rd.seed = 90210
	pb.s = self

func bo(id: String) -> Dictionary:      # so lieu mot boss, san than hay pho ban
	return pb.B[id] if pb.la(id) else SO.BOSS[id]

func nhap(foes: Dictionary) -> void:      # them quai cua vung san vao bang chung
	foes.merge(pb.B)
	foes.merge(SO.BOSS)
	foes.merge(SO.PHU)

# ---------- vung ----------
func o() -> bool:                       # dang o trong vung san
	return g != null and g.room != "" and g.room == vung_cu

func bac() -> int:
	return chi_so(g.room)

func chi_so(r: String) -> int:
	for i in SO.VUNG.size():
		if SO.VUNG[i]["id"] == r:
			return i
	return -1

func bac_cua(id: String) -> int:
	for i in SO.VUNG.size():
		if SO.VUNG[i]["boss"].has(id):
			return i
	return -1

func nap(r: String) -> void:            # goi truoc khi vao mot vung bat ky
	if vung_cu != "" and vung_cu != r:
		g.maps.erase(vung_cu)
		g.grounds.erase(vung_cu)
		vung_cu = ""
	if g.art.san.has(r):
		g.maps[r] = g.art.san[r]
		vung_cu = r

func nap_o(r: String) -> bool:
	return r == vung_cu

func ten_bac() -> String:
	return "Bậc %s · sức mạnh %s" % [g.cb.MOC[bac()]["ten"], khoang(bac())]

func khoang(b: int) -> String:
	var M: Array = g.cb.MOC
	return "dưới %d" % M[1]["tu"] if b == 0 else ("từ %d" % M[b]["tu"] if b == M.size() - 1 else "%d – %d" % [M[b]["tu"], M[b + 1]["tu"] - 1])

func duoc_mo() -> bool:                 # cong da mo chua
	return int(g.st["stage"]) >= SO.MO_TU and not g.training

func vao_duoc(b: int) -> bool:          # cao hon minh toi da mot bac
	return b <= g.cb.bac(g.pl.suc()) + 1

func vao(b: int) -> void:
	if g.busy or not duoc_mo() or not vao_duoc(b):
		return
	g.busy = true
	g.tu.dung()
	if not o():
		g.st["san_ve"] = [g.room, a.hero["pos"].x, a.hero["pos"].y]
	var r: String = SO.VUNG[b]["id"]
	var s: Array = g.art.san[r]["start"]
	await g.travel(r, Vector2(s[0], s[1]))
	g.busy = false

func ve() -> void:                      # ve dung cho cu
	if g.busy or not o():
		return
	g.busy = true
	g.tu.dung()
	var v = g.st.get("san_ve", [])
	var r := "nui"
	if typeof(v) == TYPE_ARRAY and v.size() == 3 and g.maps.has(str(v[0])) and str(v[0]) != vung_cu:
		r = str(v[0])
	var p := Vector2(g.maps[r]["start"][0], g.maps[r]["start"][1])
	if typeof(v) == TYPE_ARRAY and v.size() == 3 and r == str(v[0]):
		var q := Vector2(float(v[1]), float(v[2]))
		if not _tuong(r, q):
			p = q
	await g.travel(r, p)
	g.busy = false

func _tuong(r: String, p: Vector2) -> bool:
	var s: Array = g.maps[r]["solid"]
	var y := int(p.y + 7.0) >> 3
	var x := int(p.x) >> 3
	return y < 0 or y >= s.size() or x < 0 or x >= s[0].length() or s[y][x] == "1"

func bay() -> void:                     # goi trong enter(): cong va hai boss
	pb.bay()
	if not o() or g.training:
		return
	var m: Dictionary = g.maps[g.room]
	_vat_ban_do("congsan", "Cổng Săn Thần", m)
	for i in 2:
		_vat_ban_do("sanboss%d" % i, SO.BOSS[SO.VUNG[bac()]["boss"][i]]["name"], m)

func _vat_ban_do(id: String, ten: String, m: Dictionary) -> void:
	g._thing(id, ten, Vector2(m["spots"][id][0], m["spots"][id][1]) + (Vector2(0, 14) if id == "congsan" else Vector2.ZERO), "")

func muc_tieu() -> String:
	var b := bac()
	var con: Array = SO.VUNG[b]["boss"].filter(func(k: String) -> bool: return con_hoi(k) <= 0.0)
	if con.is_empty():
		return "Săn thần: hai boss đang hồi sức, còn %d giây" % ceili(minf(con_hoi(SO.VUNG[b]["boss"][0]), con_hoi(SO.VUNG[b]["boss"][1])))
	return "Săn thần: tới giữa sân thách " + " hoặc ".join(con.map(func(k: String) -> String: return SO.BOSS[k]["name"]))

func con_hoi(id: String) -> float:
	return maxf(0.0, float(hoi.get(id, 0.0)) - g.clock)

func con_het() -> Dictionary:            # de ghi vao file luu: boss -> con bao nhieu giay
	var d := {}
	for id in hoi:
		if con_hoi(id) > 0.0:
			d[id] = ceilf(con_hoi(id))
	return d

func nap_hoi(d) -> void:
	hoi.clear()
	if typeof(d) == TYPE_DICTIONARY:
		for id in d:
			if SO.BOSS.has(id):
				hoi[id] = g.clock + clampf(float(d[id]), 0.0, SO.HOI[bac_cua(id)])

func nhip() -> void:                    # moi khung hinh ngoai tran
	if o() and not a.fighting:
		g.goal = muc_tieu()
	pb.nhip()

# ---------- so san than ----------
func so() -> Dictionary:
	if typeof(g.st.get("san_than")) != TYPE_DICTIONARY:
		g.st["san_than"] = {}
	return g.st["san_than"]

func lan(id: String) -> int:
	return int(so().get(id, 0))

func sao(id: String) -> int:            # chien tich cua mot boss, 0..3 sao
	var n := lan(id)
	return SO.SAO.filter(func(x: int) -> bool: return n >= x).size()

func tong_sao() -> int:
	var t := 0
	for id in SO.BOSS:
		t += sao(id)
	return t

func cong_vao(gear: Dictionary) -> void:      # main._sum goi
	var t := tong_sao()
	if t > 0:
		for k in SO.MOI_SAO:
			gear[k] = gear.get(k, 0.0) + SO.MOI_SAO[k] * t
	var d := tong_dau()
	if d > 0:
		for k in SO.DAU:
			gear[k] = gear.get(k, 0.0) + SO.DAU[k] * d

# ---------- do du (sau khi ket truyen) ----------
# st["hung"] = boss -> do cao nhat da ha; st["du"] = do dang chon. Do mo toi dau thi tinh lai tu so, khong luu rieng.
func du_mo() -> bool:
	return int(g.st["stage"]) >= SO.DU_MO_TU

func hung(id: String) -> int:
	var d = g.st.get("hung")
	return clampi(int(d.get(id, 0)), 0, SO.DU_MAX) if typeof(d) == TYPE_DICTIONARY else 0

func so_da(l: int) -> int:              # may boss da ha o do l tro len
	return SO.BOSS.keys().filter(func(k: String) -> bool: return hung(k) >= l).size()

func du_cao() -> int:                   # do cao nhat dang mo
	if not du_mo():
		return 0
	var l := 1
	while l < SO.DU_MAX and so_da(l) >= SO.DU_LEN:
		l += 1
	return l

func du() -> int:                       # do dang chon
	return clampi(int(g.st.get("du", 0)), 0, du_cao())

func chon_du(l: int) -> void:
	g.st["du"] = clampi(l, 0, du_cao())

func du_suc(l: int) -> int:
	return SO.DU_SUC[0] + SO.DU_SUC[1] * (l - 1)

func du_he(l: int) -> Array:            # [mau, don] so voi boss bac cuoi luc thuong
	return [SO.DU_GOC[0] + SO.DU_THEM[0] * (l - 1), SO.DU_GOC[1] + SO.DU_THEM[1] * (l - 1)]

func du_loi(l: int) -> int:             # moi lan ha duoc may Loi Than
	return 1 + l / 3

func tong_dau() -> int:
	var t := 0
	for id in SO.BOSS:
		t += hung(id)
	return t

func noi_vat(id: String) -> void:       # bam E canh cong hoac boss
	if id == "congsan":
		mo_bang()
		return
	await thach(SO.VUNG[bac()]["boss"][int(id.right(1))])

func mo_bang() -> void:
	if bang == null:
		bang = load("res://san_bang.gd").new()
		bang.g = g
		bang.s = self
	bang.mo()

func giua_san(id: String) -> Vector2:
	var b := bac_cua(id)
	var p: Array = g.art.san[SO.VUNG[b]["id"]]["spots"]["sanboss%d" % SO.VUNG[b]["boss"].find(id)]
	return Vector2(p[0], p[1])

func thach(id: String) -> bool:
	if con_hoi(id) > 0.0:
		g.tu.bao("%s còn hồi sức %d giây nữa." % [SO.BOSS[id]["name"], ceili(con_hoi(id))])
		return false
	var b := bac_cua(id)
	var c := giua_san(id)
	if lan(id) == 0:
		await g.noi(SO.BOSS[id]["name"].to_upper(), SO.BOSS[id]["chao"])
	var p: Vector2 = c + Vector2(0, 74)
	if not g.auto:                       # lui ra lay da roi moi danh
		var tw: Tween = g.create_tween()
		tw.tween_method(func(q: Vector2) -> void: a.hero["pos"] = q, h(), p, 0.3)
		await tw.finished
	a.hero["pos"] = p
	g.chot_song = not g.chot.is_empty()
	dang_du = du()
	var l := dang_du
	if l > 0:
		g.lop.bang("%s · độ dữ %d" % [SO.BOSS[id]["name"], l], "Nên có sức mạnh %d, mình %d" % [du_suc(l), g.pl.suc()], Color("#ff9a6a"), 2.0)
	var won: bool = await g.fight([[id]], {"kind": "sanb", "id": id, "mid": c + Vector2(0, -16), "ra": c + Vector2(0, -12)})
	ds.clear()
	dang_du = 0
	if not won:
		var s: Array = g.maps[g.room]["start"]
		a.hero["pos"] = Vector2(s[0], s[1])
		return false
	hoi[id] = g.clock + SO.HOI[b]
	var dau: bool = lan(id) == 0
	var truoc := sao(id)
	so()[id] = lan(id) + 1
	if sao(id) > truoc:
		g._sum()
		if not dau:
			g.lop.bang("Chiến tích %s: %d sao" % [SO.BOSS[id]["name"], sao(id)], "Mỗi sao: mạnh thêm 1%, máu thêm 2, giữ mãi mãi", Color("#ffd23f"), 2.6)
	g.rot.boss(c, b if l == 0 else SO.VUNG.size() - 1)
	if l > 0:
		_thuong_du(id, l, c)
	if dau:                              # lan dau: thuong them
		g.lop.bang("Hạ được %s!" % SO.BOSS[id]["name"], "Lần đầu: thưởng thêm, được 1 sao chiến tích", Color("#ffd23f"), 2.6)
		var he: String = g.rot.da_he(SO.BOSS[id]["he"])
		g.rot.tha(c + Vector2(0, 20), [{"loai": "do", "id": g.rot.chon([2, 3, 3, 3, 4, 4][b]), "n": 1}, {"loai": "da", "id": he + ("1" if b < 1 else ("2" if b < 4 else "3")), "n": 1}, {"loai": "vl", "id": "hon", "n": 2 + b}])
	g._save()
	return true

func _thuong_du(id: String, l: int, c: Vector2) -> void:
	var moi := l > hung(id)
	var cao := du_cao()
	var n := du_loi(l)
	if moi:
		if typeof(g.st.get("hung")) != TYPE_DICTIONARY:
			g.st["hung"] = {}
		n += l - hung(id)
		g.st["hung"][id] = l
		g._sum()
	g.rot.tha(c + Vector2(0, 20), [{"loai": "vl", "id": "loi", "n": n}])
	if du_cao() > cao:
		g.lop.bang("Mở độ dữ %d!" % du_cao(), "Boss dữ hơn, Lõi Thần rơi nhiều hơn. Chọn ở Cổng Săn Thần", Color("#ffd23f"), 3.0)
	elif moi:
		g.lop.bang("%s: qua độ dữ %d" % [SO.BOSS[id]["name"], l], "Dấu săn thần %d/%d: mạnh thêm, giữ mãi mãi" % [tong_dau(), SO.BOSS.size() * SO.DU_MAX], Color("#ffd23f"), 2.6)

# ---------- trong tran ----------
func co() -> bool:
	return String(a.job.get("kind", "")) == "sanb"

func h() -> Vector2:
	return a.hero["pos"]

func bat() -> void:
	ds.clear()
	keo = 0.0
	dem = {"trung": 0, "don": 0, "ne": 0}

func lv(k: String) -> Array:            # he so mau, don cho quai sinh ra trong vung san; [] = tinh nhu thuong
	if SO.BOSS.has(k):
		var x: Array = SO.IT_BAN[clampi(g.st["party"].size(), 0, 3)]
		if dang_du < 1:
			return x
		var K: Array = SO.DU_KEO[bac_cua(k)]
		var D := du_he(dang_du)
		var R: Array = SO.DU_RIENG.get(k, [1.0, 1.0])
		return [x[0] * K[0] * D[0] * R[0], x[1] * K[1] * D[1] * R[1]]
	if not o():
		return pb.he_so(k) if pb.o() else []
	var v: Dictionary = SO.VUNG[bac()]
	if dang_du > 0:                      # quai theo hau cung keo len ngang bac cuoi
		var D := du_he(dang_du)
		var V: Dictionary = SO.VUNG[-1]
		return [V["mau"] * D[0], V["dmg"] * D[1]]
	return [v["mau"], v["dmg"]]

func con_boss() -> Dictionary:
	for f in a.foes:
		if f["ai"] == "sanb":
			return f
	return {}

func nhan(f: Dictionary) -> float:
	if f["ai"] != "sanb":
		return 1.0
	if pb.la(f["kind"]):
		return pb.nhan(f)
	if f.get("an", false):               # lan duoi nuoc, tang hinh: khong danh trung
		return -1.0
	if f["kind"] == "nhaptrang" and a.foes.any(func(x: Dictionary) -> bool: return x["kind"] == "linhmieu"):
		return 0.4
	if f["kind"] == "phamnhan" and f.get("mat_dau", 0.0) > 0.0:
		return 1.6
	return 1.0

func pha(f: Dictionary) -> void:
	if f["phase"] == 1 and f["hp"] < f["max"] * (0.5 + 0.02 * dang_du):      # cang du cang noi gian som
		f["phase"] = 2
		f["i"] = 0
		if not f["state"] in ["bao", "danh"]:
			f["t"] = 0.9
		a.shake = 0.3
		noi(Vector2(f["pos"]) + Vector2(0, -cao(f) - 6.0), "NỔI GIẬN!", "#ff6a4a", 1.8, 14)

func ha(f: Dictionary) -> void:          # boss guc: tan ca dan theo hau
	if pb.la(f["kind"]) and pb.ha(f):
		return
	g.rot.cuoi = f["pos"]
	g.am("no")
	a.shake = 0.35
	g.lop.cham = 0.5
	g.lop.hien("hoa_giai", f["pos"], 1.6, {"r": f["r"], "kind": bo(f["kind"]).get("hinh", f["kind"]), "he": f["he"], "col": a.MAU_HE[f["he"]]})
	g.lop.tren_man("ha_xong", 0.35)
	ds.clear()
	a.shots.clear()
	a.foes.clear()

func meo_chet(f: Dictionary) -> void:    # ha linh mieu: quy nhap trang nga
	if f["kind"] != "linhmieu" or not co() or a.foes.any(func(x: Dictionary) -> bool: return x["kind"] == "linhmieu"):
		return
	var b := con_boss()
	if not b.is_empty():
		ds.clear()
		b["state"] = "rest"
		b["t"] = 1.0
		b["stun"] = 3.0
		b["choang"] = 3.0
		noi(Vector2(b["pos"]) + Vector2(0, -70), "Quỷ NGÃ! Chém đi!", "#8fe08f", 1.8, 13)

func noi(p: Vector2, s: String, c: String, t := 1.0, k := 11) -> void:
	a.pop(p, s, Color(c), t, k)

func chu_viec() -> Array:
	var f := con_boss()
	if f.is_empty():
		return ["", "", "#d8e8ff", -1.0, ""]
	if pb.la(f["kind"]):
		return pb.chu_viec()
	if f["stun"] > 0.3:
		return ["", "Nó đang choáng: chém đi!", "#8fe08f", -1.0, ""]
	if f["state"] in ["bao", "danh"] and SO.TEN_DON.has(f["move"]):
		return ["", "%s %s" % SO.TEN_DON[f["move"]], "#ffd86a", -1.0, ""]
	return ["", "Nó đang nghỉ: áp vào chém", "#8fe08f", -1.0, ""]

# khung nhin: dau boss khong chui vao thanh mau, nguoi choi van con trong man
func khung_y(y: float) -> float:
	var f := con_boss()
	if f.is_empty():
		return y
	return maxf(minf(y, f["pos"].y - minf(cao(f), 78.0) - 84.0), h().y - 226.0)

func cao(f: Dictionary) -> float:
	if pb.la(f["kind"]):
		return pb.cao(f)
	return g.art.spr[f["kind"]]["h"] * 0.82

# ---------- dat don ----------
func them(k: String, bao: float, t: float, dmg: float, m := {}) -> Dictionary:
	var v := {"k": k, "cho": 0.0, "bao": bao, "bao0": bao, "t": t, "t0": t, "dmg": dmg, "nghi": 0.0, "tuoi": 0.0}
	v.merge(m, true)
	ds.append(v)
	v["cn"] = a.vs.ra[0]
	v["cm"] = a.vs.ra[1] if a.vs.ra[1] != "" else k
	return v

func vach(p: Vector2, q: Vector2, w: float, bao: float, dmg: float, m := {}) -> Dictionary:
	return them("vach", bao, 0.16, dmg, {"a": p, "b": q, "w": w}.merged(m, true))

func tron(p: Vector2, r: float, bao: float, dmg: float, m := {}) -> Dictionary:
	return them("tron", bao, 0.16, dmg, {"p": p, "r": r}.merged(m, true))

func quat(p: Vector2, goc: float, mo: float, r: float, bao: float, dmg: float, m := {}) -> Dictionary:
	return them("quat", bao, 0.16, dmg, {"p": p, "g": goc, "goc": mo, "r": r}.merged(m, true))

func vong(p: Vector2, v: float, r: float, dmg: float, m := {}) -> Dictionary:
	return them("vong", 0.32, r / v, dmg, {"p": p, "r": 14.0, "v": v, "rm": r}.merged(m, true))

func song(p: Vector2, v: Vector2, lo: Array, dmg: float, m := {}) -> Dictionary:       # lo = [[vi tri doc theo tuong nuoc, nua be rong]]
	var dai: float = a.ROOM.size.x if absf(v.x) > absf(v.y) else a.ROOM.size.y
	return them("song", 0.0, (dai + 40.0) / v.length(), dmg, {"p": p, "v": v, "lo": lo}.merged(m, true))

func ria(p: Vector2, d: Vector2) -> Vector2:       # tu p theo huong d toi mep san
	var r: Rect2 = a.ROOM.grow(-10.0)
	var t := 600.0
	if d.x != 0.0:
		t = minf(t, ((r.end.x if d.x > 0.0 else r.position.x) - p.x) / d.x)
	if d.y != 0.0:
		t = minf(t, ((r.end.y if d.y > 0.0 else r.position.y) - p.y) / d.y)
	return p + d * maxf(0.0, t)

func trong_san(p: Vector2, le := 26.0) -> Vector2:
	return p.clamp(a.ROOM.position + Vector2(le, le), a.ROOM.end - Vector2(le, le))

# ---------- vat: chay, cham ----------
func step(dt: float) -> void:
	pb.buoc(dt)
	if keo > 0.0:
		keo -= dt
		var d: Vector2 = keo_ve - h()
		if d.length() > 30.0:
			a.hero["pos"] = a.slide(h(), d.normalized() * 230.0 * dt)
	for v in ds.duplicate():
		if v["cho"] > 0.0:
			v["cho"] -= dt
			continue
		v["tuoi"] += dt
		v["nghi"] = maxf(0.0, v["nghi"] - dt)
		if v["bao"] > 0.0:
			v["bao"] -= dt
			if v.has("theo") and v["bao"] > v["theo"]:
				v["p"] = trong_san(h(), 10.0)
			if v["bao"] <= 0.0:
				_no(v)
			else:
				continue
		v["t"] -= dt
		match v["k"]:
			"song": v["p"] += Vector2(v["v"]) * dt
			"vong": v["r"] += v["v"] * dt
			"bay": _di_bay(v)
			"tia": v["g"] += v["v"] * dt
			"hut":
				var d: Vector2 = Vector2(v["p"]) - h()
				if d.length() > 8.0 and a.hero["state"] != "ne":
					a.hero["pos"] = a.slide(h(), d.normalized() * v["v"] * dt)
		if v["dmg"] > 0.0 and v["nghi"] <= 0.0 and cham(v, h(), 5.0):
			v["nghi"] = 0.7 if v["t0"] > 0.5 else 9.0
			var mau: float = a.hero["hp"]
			a.vs.sap(v["cn"], v["cm"])
			a.hit_hero(v["dmg"], _huong(v), a.job.get("id", ""))
			if a.hero["hp"] < mau:
				dem["trung"] += 1
				pb.trung(v)
				if v.has("keo"):
					keo = 0.55
					keo_ve = v["keo"]
				if v.has("choang"):
					a.hero["stun"] = maxf(a.hero["stun"], v["choang"])
			elif a.hero["state"] == "ne":
				dem["ne"] += 1
		if v["t"] <= 0.0:
			ds.erase(v)

func _huong(v: Dictionary) -> Vector2:
	if v["k"] == "song":
		return v["v"]
	if v["k"] == "vach":
		return (h() - Geometry2D.get_closest_point_to_segment(h(), v["a"], v["b"])) + Vector2(0.1, 0.1)
	return h() - Vector2(v.get("p", h())) + Vector2(0.1, 0.1)

func _no(v: Dictionary) -> void:         # het bao truoc, don giang xuong
	if v.has("xong"):
		v["xong"].call()
	pb.no(v)
	if v["dmg"] > 0.0 and v["k"] in ["vach", "tron", "quat", "vanh", "san", "o"]:
		a.shake = maxf(a.shake, 0.12)
		g.am("no" if v["k"] in ["san", "o"] else "vung")
		if v["k"] == "tron":
			g.lop.hien("no_dat", v["p"], 0.4, {"r": v["r"], "col": a.MAU_HE[bo(a.job["id"])["he"]]})

func _di_bay(v: Dictionary) -> void:     # vat bay ra roi ve, hoac bay vong
	var k: float = 1.0 - v["t"] / v["t0"]
	if v.has("tam"):
		v["p"] = Vector2(v["tam"]) + Vector2.from_angle(v["g0"] + v["chieu"] * TAU * k) * v["rv"]
	else:
		var u: float = clampf(k / 0.4, 0.0, 1.0) if k < 0.58 else clampf((1.0 - k) / 0.42, 0.0, 1.0)
		var ve_dau: Vector2 = v["a"]
		if k >= 0.58 and v.has("chu") and a.foes.has(v["chu"]):
			ve_dau = v["chu"]["pos"]
		v["p"] = ve_dau.lerp(v["b"], u)

func le_o(p: Vector2) -> int:            # o ban co
	var q: Vector2 = p - a.ROOM.position
	return (int(q.x / 57.0) + int(q.y / 54.5)) % 2

func cham(v: Dictionary, p: Vector2, le: float) -> bool:
	match v["k"]:
		"vach": return p.distance_to(Geometry2D.get_closest_point_to_segment(p, v["a"], v["b"])) < v["w"] + le
		"tron", "bay": return p.distance_to(v["p"]) < v["r"] + le
		"vanh": return p.distance_to(v["p"]) < v["r1"] + le and p.distance_to(v["p"]) > v["r0"] - le
		"quat":
			var d: Vector2 = p - Vector2(v["p"])
			return d.length() < v["r"] + le and (d.length() < 12.0 or absf(angle_difference(v["g"], d.angle())) < v["goc"] + le / maxf(12.0, d.length()))
		"song":
			var n: Vector2 = Vector2(v["v"]).normalized()
			if absf((p - Vector2(v["p"])).dot(n)) > 5.0 + le:
				return false
			var s: float = p.y if absf(n.x) > absf(n.y) else p.x
			return not v["lo"].any(func(l: Array) -> bool: return absf(s - l[0]) < l[1])
		"vong":
			var d: Vector2 = p - Vector2(v["p"])
			return absf(d.length() - v["r"]) < 3.0 + le and not (v.has("khe") and absf(angle_difference(v["khe"], d.angle())) < v["mo"])
		"tia":
			var d: Vector2 = Vector2.from_angle(v["g"])
			return p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(v["p"]) + d * 14.0, Vector2(v["p"]) + d * v["L"])) < v["w"] + le
		"san": return not v["an"].any(func(q: Vector2) -> bool: return p.distance_to(q) < v["r"] - le * 0.4)
		"o": return le_o(p) == v["le"]
	return false

# ---------- bo nao boss ----------
func boss(f: Dictionary, dt: float) -> void:
	if pb.la(f["kind"]):
		pb.boss(f, dt)
		return
	var p: Vector2 = f["pos"]
	var to: Vector2 = h() - p
	f["mat_dau"] = maxf(0.0, f.get("mat_dau", 0.0) - dt)
	f["choang"] = maxf(0.0, f.get("choang", 0.0) - dt)
	f["di"] = false
	var d: Dictionary = SO.BOSS[f["kind"]]
	match f["state"]:
		"rest":
			f["qua"] = to.x < 0.0
			var gan: float = d["gan"]
			if f["spd"] > 0.0 and to.length() > gan + 8.0 and f["t"] > 0.15:
				f["di"] = true
				if f["kind"] == "nhaptrang" and fmod(a.clock, 0.5) < 0.18:       # xac nhay, khong di
					pass
				else:
					f["pos"] += to.normalized() * f["spd"] * dt
			if f["t"] <= 0.0:
				var ls: Array = d["gian"] if f["phase"] == 2 else d["don"]
				var m: String = ls[int(f.get("i", 0)) % ls.size()]
				f["i"] = int(f.get("i", 0)) + 1
				_lay_da(f, _hop(f, m, to))
		"bao":
			if f["t"] <= 0.0:
				f["state"] = "danh"
				f["t"] = 0.2
				_ra_don(f, f["move"])
		"danh":
			_dang(f, f["move"], dt)
			if f["t"] <= 0.0 and f["state"] == "danh":
				f["state"] = "rest"
				f["an"] = false
				f["vt"] = Vector2.ZERO
				f["t"] = d["nghi"][f["phase"] - 1] * (1.0 - 0.03 * dang_du)
	if f.get("vt", Vector2.ZERO) != Vector2.ZERO:
		f["qua"] = f["vt"].x < 0.0
		f["pos"] = trong_san(Vector2(f["pos"]) + Vector2(f["vt"]) * dt, 20.0)
		if f["cham_nghi"] <= 0.0 and h().distance_to(f["pos"]) < f["r"] + 6.0:
			f["cham_nghi"] = 0.6
			var mau: float = a.hero["hp"]
			a.vs.sap(a.vs.ra[0], a.vs.ra[1] if a.vs.ra[1] != "" else "than")
			a.hit_hero(roundf(f["dmg"] * 1.1), f["vt"], f["kind"])
			dem["trung"] += int(a.hero["hp"] < mau)
	f["cham_nghi"] = maxf(0.0, f.get("cham_nghi", 0.0) - dt)
	if f["kind"] == "ngutinh":           # than keo theo sau dau
		_than_ca(f)

func theo_hau(k: String) -> int:
	return a.foes.filter(func(x: Dictionary) -> bool: return x["kind"] == k).size()

func _hop(f: Dictionary, m: String, to: Vector2) -> String:      # don khong hop luc nay thi doi don khac
	match m:
		"goi": return m if theo_hau({"bamuoi": "matranh", "quychua": "quynho"}[f["kind"]]) == 0 else ("vo" if f["kind"] == "bamuoi" else "mong")
		"meo": return m if theo_hau("linhmieu") == 0 else "vuot"
		"cao": return m if to.length() < 95.0 else "vo"
		"quat": return m if to.length() < 100.0 else ("re" if f["kind"] == "moctinh" else "mong")
	return m

func _lay_da(f: Dictionary, m: String) -> void:
	dem["don"] += 1
	var p: Vector2 = f["pos"]
	var to: Vector2 = h() - p
	var g0 := to.angle()
	var hd := to.normalized()
	var D: float = f["dmg"]
	var gi: bool = f["phase"] == 2
	f["move"] = m
	if SO.TEN_DON.has(m):
		a.vs.ra = [String(SO.TEN_DON[m][0]).trim_suffix("!"), String(SO.TEN_DON[m][1]).left(1).to_lower() + String(SO.TEN_DON[m][1]).substr(1)]
	f["state"] = "bao"
	f["t"] = 0.8
	f["n"] = 0
	f["g"] = g0
	f["dir"] = hd
	f["vt"] = Vector2.ZERO
	f["cham_nghi"] = 0.0
	f["qua"] = to.x < 0.0
	match m:
		"vung":
			f["t"] = 0.85
			tron(p, 60.0, 0.85, D * 1.1)
			if gi:
				them("vanh", 1.55, 0.16, D * 1.1, {"p": p, "r0": 60.0, "r1": 112.0})
		"nem":
			f["t"] = 0.5
			for i in (5 if gi else 3):
				tron(trong_san(h() + (Vector2.ZERO if i == 0 else Vector2.from_angle(rd.randf() * TAU) * rd.randf_range(26.0, 64.0)), 14.0), 25.0, 0.85 + 0.22 * i, D, {"hinh": "bi", "tu": p + Vector2(0, -30)})
		"chup":
			f["t"] = 0.7
			quat(p, g0, 0.42, 88.0, 0.7, D * 0.7, {"choang": 0.8})
		"mat":
			f["t"] = 0.9
			f["khe"] = g0 + rd.randf_range(-0.5, 0.5)
			them("khe", 0.9, 0.9, 0.0, {"p": p, "g": f["khe"], "mo": 0.34})
		"vo":
			f["t"] = 0.65
			f["n"] = 3 if gi else 2
			_nham(f, 0.65, 0.0)
		"cao":
			f["t"] = 0.6
			quat(p, g0, 0.75, 72.0, 0.6, D)
		"gam":
			f["t"] = 0.8
		"goi":
			f["t"] = 0.7
		"tay":
			f["t"] = 0.4
			for i in (8 if gi else 6):
				tron(h(), 19.0, 0.8, D * 0.8, {"cho": 0.36 * i, "theo": 0.42, "hinh": "tay"})
		"toc":
			f["t"] = 0.8
			for i in ([-1, 0, 1] if gi else [0]):
				vach(p + hd.rotated(i * 0.42) * 12.0, p + hd.rotated(i * 0.42) * 225.0, 9.0, 0.8, D * 0.9, {"keo": p, "hinh": "toc"})
		"lan":
			f["t"] = 0.35
			f["n"] = 2 if gi else 1
		"tap":
			f["t"] = 0.6
			f["n"] = 2
			quat(p, g0, 0.55, 86.0, 0.6, D)
		"duoi":
			f["t"] = 0.8
			if gi:
				tron(p, 82.0, 0.8, D * 1.1)
			else:
				quat(p, g0 + PI, 1.75, 92.0, 0.8, D * 1.1)
		"xoay":
			f["t"] = 0.8
			_nham(f, 0.8, 0.0, true)
		"lua":
			f["t"] = 0.6
			for i in 9:
				them("dom", 0.7 + 0.2 * i, 0.05, 0.0, {"p": p, "i": i, "chu": f})
		"xoe":
			f["t"] = 0.95
			var l := g0 + PI / 9.0 * (1.0 if rd.randf() < 0.5 else -1.0)
			for i in 9:
				vach(p, p + Vector2.from_angle(l + TAU * i / 9.0) * 250.0, 9.0, 0.95, D, {"hinh": "duoi"})
				if gi:
					vach(p, p + Vector2.from_angle(l + TAU * (i + 0.5) / 9.0) * 250.0, 9.0, 0.75, D, {"hinh": "duoi", "cho": 0.95})
		"re":
			f["t"] = 0.9
			for i in ([-2, -1, 0, 1, 2] if gi else [-1, 0, 1]):
				vach(p + hd.rotated(i * 0.36) * 20.0, p + hd.rotated(i * 0.36) * 260.0, 11.0, 0.9, D, {"hinh": "re"})
		"la":
			f["t"] = 0.7
		"quat":
			f["t"] = 0.75
			tron(p, 70.0, 0.75, D)
		"gai", "datquy":
			f["t"] = 0.6
			var an: Array = []
			var so_an := (2 if gi else 3)
			for i in 60:
				var q := trong_san(h() + Vector2.from_angle(rd.randf() * TAU) * rd.randf_range(30.0, 105.0 if an.is_empty() else 200.0), 34.0)
				if q.distance_to(p) > f["r"] + 34.0 and an.all(func(x: Vector2) -> bool: return x.distance_to(q) > 90.0):
					an.append(q)
				if an.size() >= so_an:
					break
			them("san", 1.7, 0.25, D * 1.2, {"an": an, "r": 30.0, "neu": m == "datquy"})
			f["t"] = 1.7
		"lao":
			f["t"] = 0.75
			f["n"] = 3 if gi else 2
			_nham(f, 0.75, 0.0, true)
		"phun":
			f["t"] = 0.6
		"hut":
			f["t"] = 0.6
			them("hut", 0.6, 2.3, 0.0, {"p": p, "v": 52.0, "r": 150.0})
			tron(p, 54.0, 2.9, D * 1.2)
		"dinhba":
			f["t"] = 0.75
			_dinh(f, p, h())
			if gi:
				_dinh(f, bong(f), h())
		"giam":
			f["t"] = 0.8
			f["den"] = trong_san(h(), 34.0)
			tron(f["den"], 44.0, 0.8, D * 1.1)
			if gi:
				tron(trong_san(Vector2(a.ROOM.get_center()) * 2.0 - Vector2(f["den"]), 34.0), 44.0, 0.8, D * 1.1)
		"songt":
			f["t"] = 0.8
		"nhay":
			f["t"] = 0.35
			f["n"] = 5 if gi else 3
		"vuot":
			f["t"] = 0.6
			quat(p, g0 + 0.5, 0.95, 82.0, 0.6, D)
			quat(p, g0 - 0.7, 0.95, 82.0, 0.95, D)
		"meo":
			f["t"] = 0.7
		"khoi":
			f["t"] = 0.6
			for i in 4:
				tron(trong_san(h() + (Vector2.ZERO if i == 0 else Vector2.from_angle(TAU * i / 3.0 + g0) * 66.0), 20.0), 27.0, 0.9, D * 0.5, {"t": 3.6, "t0": 3.6, "hinh": "khoi"})
		"kiem":
			f["t"] = 0.9
			var ngang := rd.randf() < 0.5
			_mua_kiem(ngang, 0.0, 0.9, D)
			_mua_kiem(ngang if not gi else not ngang, 0.5, 0.75, D, 0.95)
		"dau":
			f["t"] = 0.7
			var b := p + hd * minf(190.0, to.length() + 60.0)
			vach(p, b, 12.0, 0.7, 0.0, {"t": 0.5})
			f["den"] = trong_san(b, 12.0)
		"an":
			f["t"] = 0.35
			f["n"] = 2 if gi else 1
		"bamat":
			f["t"] = 0.8
			for i in [-1, 0, 1]:
				vach(p, p + hd.rotated(i * 0.62) * 240.0, 8.0, 0.8, 0.0, {"t": 1.1})
		"set":
			f["t"] = 1.0
			var le: int = 1 - le_o(h()) if rd.randf() < 0.25 else le_o(h())
			them("o", 1.05, 0.2, D, {"le": le})
			them("o", 0.8, 0.2, D, {"le": 1 - le, "cho": 1.05})
			if gi:
				them("o", 0.7, 0.2, D, {"le": le, "cho": 1.85})
		"bua":
			f["t"] = 0.7
			var c := p.lerp(h(), 0.5)
			var rv := clampf(to.length() / 2.0, 42.0, 84.0)
			for i in 2:
				them("bay", 0.7, 1.5, D, {"p": p, "r": 11.0, "tam": c, "rv": rv, "g0": (p - c).angle() if to.length() > 1.0 else 0.0, "chieu": 1.0 if i == 0 else -1.0, "hinh": "bua", "chu": f})
		"trong":
			f["t"] = 0.8
		"zic":
			f["t"] = 0.95
			var q := p
			f["loi"] = []
			for i in 5:
				var x := h() if i == 0 else trong_san(h() + Vector2.from_angle(rd.randf() * TAU) * rd.randf_range(60.0, 120.0), 24.0)
				if i == 0:
					x = ria(p, hd)
				vach(q, x, 13.0, 0.95 + 0.27 * i, 0.0, {"t": 0.2})
				f["loi"].append(x)
				q = x
		"mong":
			f["t"] = 0.9
			var c := h()
			for i in 4:
				vach(c, c + Vector2.from_angle(PI / 2.0 * i) * 170.0, 13.0, 0.9, D, {"hinh": "mong"})
				vach(c, c + Vector2.from_angle(PI / 2.0 * i + PI / 4.0) * 170.0, 13.0, 0.7, D, {"hinh": "mong", "cho": 0.9})
			if gi:
				tron(c, 24.0, 0.7, D, {"cho": 1.6, "theo": 0.4})
		"luaq":
			f["t"] = 0.9
			var ch := 0.72 * (1.0 if rd.randf() < 0.5 else -1.0)
			for i in 3:
				them("tia", 0.9, 3.4, D * 0.9, {"p": p, "g": g0 + PI / 3.0 + TAU * i / 3.0, "v": ch, "L": 230.0, "w": 7.0})

func _nham(f: Dictionary, bao: float, cho: float, xa := false) -> void:       # ve vet lao va nho huong
	var hd: Vector2 = (h() - Vector2(f["pos"])).normalized()
	f["dir"] = hd
	f["den"] = ria(f["pos"], hd) if xa else trong_san(Vector2(f["pos"]) + hd * minf(210.0, h().distance_to(f["pos"]) + 70.0), 20.0)
	vach(f["pos"], f["den"], f["r"] * 0.75, bao, 0.0, {"t": 0.35, "cho": cho})

func _dinh(f: Dictionary, p: Vector2, q: Vector2) -> void:
	var b := p + (q - p).normalized() * minf(230.0, p.distance_to(q) + 80.0)
	b = trong_san(b, 10.0)
	vach(p, b, 9.0, 0.75, 0.0, {"t": 0.4})
	them("bay", 0.75, 1.5, f["dmg"], {"p": p, "a": p, "b": b, "r": 9.0, "hinh": "dinhba"})

func bong(_f: Dictionary) -> Vector2:      # quy bien noi gian: bong doi xung qua giua san
	return trong_san(a.ROOM.get_center() * 2.0 - Vector2(_f["pos"]), 24.0)

func _mua_kiem(ngang: bool, lech: float, bao: float, dmg: float, cho := 0.0) -> void:
	var r: Rect2 = a.ROOM
	var buoc := 46.0
	var n := int((r.size.y if ngang else r.size.x) / buoc) + 1
	for i in n:
		var s := (i + lech) * buoc + 14.0
		if ngang and s < r.size.y:
			vach(Vector2(r.position.x, r.position.y + s), Vector2(r.end.x, r.position.y + s), 8.0, bao, dmg, {"cho": cho, "hinh": "kiem"})
		elif not ngang and s < r.size.x:
			vach(Vector2(r.position.x + s, r.position.y), Vector2(r.position.x + s, r.end.y), 8.0, bao, dmg, {"cho": cho, "hinh": "kiem"})

func dan(p: Vector2, goc: float, v: float, dmg: float, de: String) -> void:
	a.shots.append({"pos": p, "v": Vector2.from_angle(goc) * v, "dmg": roundf(dmg), "t": 3.0, "de": de})

func _ra_don(f: Dictionary, m: String) -> void:
	var p: Vector2 = f["pos"]
	var D: float = f["dmg"]
	var gi: bool = f["phase"] == 2
	match m:
		"mat":
			f["t"] = 0.9
			f["dem"] = 0.0
		"vo", "zic", "lao", "xoay":
			f["vt"] = (Vector2(f["den"] if m != "zic" else f["loi"][0]) - p).normalized() * {"vo": 330.0, "zic": 460.0, "lao": 340.0, "xoay": 270.0}[m]
			f["t"] = 2.5
			g.am("ne")
		"gam":
			vong(p, 125.0, 260.0, D * 0.8, {"hinh": "gam"})
			if gi:
				vong(p, 125.0, 260.0, D * 0.8, {"hinh": "gam", "cho": 0.75})
			f["t"] = 0.9
		"goi":
			for i in ((3 if gi else 2)):
				a._spawn("matranh" if f["kind"] == "bamuoi" else "quynho", trong_san(p + Vector2.from_angle(TAU * i / 3.0 + 0.5) * 48.0))
		"tay": f["t"] = 1.6
		"lan":
			f["an"] = true
			f["t"] = 9.0
			f["w"] = 0.75
		"tap":
			f["n"] -= 1
			f["vt"] = Vector2.from_angle(f["g"]) * 90.0
			f["t"] = 0.18
		"lua": f["t"] = 2.2
		"xoe": f["t"] = 1.2 if gi else 0.5
		"la":
			f["t"] = 2.0
			for i in (4 if gi else 3):
				vong(p, 78.0, 250.0, D * 0.9, {"hinh": "la", "cho": 0.75 * i, "khe": f["g"] + rd.randf_range(-0.5, 0.5) + (0.55 if i % 2 else -0.35), "mo": 0.42})
		"gai", "datquy": f["t"] = 0.4
		"phun":
			f["t"] = 2.6
			f["dem"] = 0.0
			f["xoan"] = 1.0 if rd.randf() < 0.5 else -1.0
		"hut":
			f["t"] = 2.5
			f["dem"] = 0.3
		"dinhba": f["t"] = 1.5
		"giam":
			f["pos"] = f["den"]
			vong(f["den"], 130.0, 130.0, D * 0.7)
			if gi:
				vong(bong(f), 130.0, 130.0, D * 0.7)
			f["t"] = 0.6
		"songt":
			f["t"] = 1.8
			var trai: bool = p.x > a.ROOM.get_center().x
			var y := h().y
			for i in (3 if gi else 2):
				y = clampf(y + rd.randf_range(38.0, 62.0) * (1.0 if y < a.ROOM.get_center().y else -1.0), a.ROOM.position.y + 34.0, a.ROOM.end.y - 34.0)
				song(Vector2(a.ROOM.position.x - 6.0 if trai else a.ROOM.end.x + 6.0, a.ROOM.get_center().y), Vector2(135.0 if trai else -135.0, 0), [[y, 27.0]], D, {"cho": 1.05 * i})
		"nhay":
			f["t"] = 9.0
			f["w"] = 0.0
		"vuot": f["t"] = 0.55
		"meo":
			a._spawn("linhmieu", trong_san(p + Vector2(44.0 if h().x > p.x else -44.0, 0)))
			noi(p + Vector2(0, -cao(f)), "Meo…", "#c8b0ff", 1.0, 11)
		"kiem": f["t"] = 1.3
		"dau":
			f["t"] = 1.5
			f["mat_dau"] = 1.5
			them("bay", 0.0, 1.5, D * 1.1, {"p": p, "a": p + Vector2(0, -6), "b": f["den"], "r": 13.0, "hinh": "dau", "chu": f})
			if gi:
				them("bay", 0.0, 1.5, D * 1.1, {"p": p, "a": p + Vector2(0, -6), "b": trong_san(p + (Vector2(f["den"]) - p).rotated(0.6), 12.0), "r": 13.0, "hinh": "dau", "chu": f})
				them("bay", 0.0, 1.5, D * 1.1, {"p": p, "a": p + Vector2(0, -6), "b": trong_san(p + (Vector2(f["den"]) - p).rotated(-0.6), 12.0), "r": 13.0, "hinh": "dau", "chu": f})
		"an":
			f["an"] = true
			f["t"] = 9.0
			f["w"] = 0.9
			if theo_hau("dia") < 2:
				for i in 2:
					a._spawn("dia", trong_san(p + Vector2(18.0 - 36.0 * i, 6)))
		"bamat":
			f["t"] = 1.1
			f["dem"] = 0.0
		"set": f["t"] = 1.6 if gi else 0.9
		"bua": f["t"] = 1.5
		"trong":
			f["t"] = 2.4
			for i in 3:
				vong(p, 150.0, 270.0, D * 0.8, {"hinh": "sam", "cho": 0.85 * i})
			if gi:
				tron(h(), 24.0, 0.9, D, {"theo": 0.45, "cho": 0.3, "hinh": "set"})
		"mong": f["t"] = 1.7 if gi else 0.9
		"luaq": f["t"] = 3.4

func _dang(f: Dictionary, m: String, dt: float) -> void:
	var p: Vector2 = f["pos"]
	var D: float = f["dmg"]
	var gi: bool = f["phase"] == 2
	match m:
		"mat":
			f["dem"] -= dt
			if f["dem"] <= 0.0:
				f["dem"] = 0.42
				f["n"] += 1
				for i in 18:
					var x := TAU * i / 18.0 + (0.17 if int(f["n"]) % 2 else 0.0)
					if absf(angle_difference(f["khe"], x)) > 0.36:
						dan(p, x, 120.0, D * 0.7, f["kind"])
		"vo", "lao", "xoay":
			if p.distance_to(f["den"]) < 16.0 or f["t"] <= 0.0 or (p - Vector2(f["den"])).dot(f["vt"]) > 0.0:
				f["vt"] = Vector2.ZERO
				if m == "xoay":
					var ngang: bool = absf(f["dir"].x) > absf(f["dir"].y)
					for s in [-1.0, 1.0]:
						var lo := (h().x if ngang else h().y) + rd.randf_range(-60.0, 60.0)
						song(p if ngang else p, Vector2(0, s * 88.0) if ngang else Vector2(s * 88.0, 0), [[lo, 26.0], [lo + 130.0, 24.0], [lo - 130.0, 24.0]], D * 0.8, {"bao": 0.55, "bao0": 0.55})
					f["t"] = 0.6
					f["move"] = "xoay_"
					return
				f["n"] -= 1
				if f["n"] > 0:
					f["state"] = "bao"
					f["am_st"] = "bao"
					f["t"] = 0.5 if m == "vo" else 0.6
					_nham(f, f["t"], 0.0, m == "lao")
				else:
					f["t"] = 0.0
		"zic":
			if p.distance_to(f["loi"][0]) < 16.0 or (p - Vector2(f["loi"][0])).dot(f["vt"]) > 0.0:
				f["loi"].pop_front()
				f["vt"] = Vector2.ZERO
				if f["loi"].is_empty():
					f["t"] = 0.0
				else:
					f["vt"] = (Vector2(f["loi"][0]) - p).normalized() * 460.0
		"lan", "an":
			f["w"] -= dt
			if f["w"] > 0.0:
				f["pos"] = p.move_toward(h(), 150.0 * dt)
			elif not f.get("nhu", false):
				f["nhu"] = true
				f["w"] = 0.0
				if m == "lan" and f["kind"] == "hotinh":
					f["pos"] = trong_san(h() - Vector2(a.hero["dir"]) * 34.0)
				elif m == "an":
					f["pos"] = trong_san(h() + Vector2(54.0 if rd.randf() < 0.5 else -54.0, 0))
				p = f["pos"]
				f["g"] = (h() - p).angle()
				if m == "an":
					quat(p, f["g"], 0.8, 90.0, 0.65, D * 1.1)
					f["an"] = false
				else:
					tron(p, 40.0, 0.75, D * 1.1)
					if f["kind"] == "hotinh" or gi:
						tron(p, 30.0, 0.8, D * 0.5, {"t": 2.6, "t0": 2.6, "hinh": "lua" if f["kind"] == "hotinh" else "nuoc"})
					f["an"] = f["kind"] == "mada"
				f["w"] = -0.001
				f["cho_nhu"] = 0.75
			else:
				f["cho_nhu"] -= dt
				if f["cho_nhu"] <= 0.0:
					f["nhu"] = false
					f["an"] = false
					f["n"] -= 1
					if f["n"] > 0:
						f["an"] = true
						f["w"] = 0.7
					else:
						f["t"] = 0.0
		"tap":
			if f["t"] <= 0.0 and f["n"] > 0:
				f["vt"] = Vector2.ZERO
				f["g"] = (h() - p).angle()
				f["qua"] = h().x < p.x
				f["state"] = "bao"
				f["am_st"] = "bao"
				f["t"] = 0.48
				quat(p, f["g"], 0.55, 86.0, 0.48, D)
		"phun", "hut":
			f["dem"] -= dt
			if f["dem"] <= 0.0 and (m == "phun" or gi):
				f["dem"] = 0.13 if m == "phun" else 0.5
				f["n"] += 1
				if m == "phun":
					for i in (3 if gi else 2):
						dan(p, f["g"] + 0.6 + f["xoan"] * f["n"] * 0.16 + TAU * i / (3 if gi else 2), 115.0, D * 0.6, f["kind"])
				else:
					for i in 6:
						dan(p, TAU * i / 6.0 + f["n"] * 0.4, 90.0, D * 0.5, f["kind"])
		"nhay":
			f["w"] -= dt
			if f["w"] <= 0.0:
				if f.get("dap", false):
					f["dap"] = false
					f["pos"] = f["den"]
					f["n"] -= 1
				if f["n"] <= 0:
					f["t"] = 0.0
				else:
					f["dap"] = true
					f["w"] = 0.62 if not gi else 0.54
					f["air"] = 0.35
					f["den"] = trong_san(h())
					f["qua"] = h().x < p.x
					tron(f["den"], 30.0, f["w"], D)
			else:
				f["pos"] = p.lerp(f["den"], minf(1.0, dt * 6.0)) if f.get("dap", false) else p
		"bamat":
			f["dem"] -= dt
			if f["dem"] <= 0.0:
				f["dem"] = 0.24
				for i in [-1, 0, 1]:
					dan(p + Vector2(0, -8), f["g"] + i * 0.62, 170.0, D * 0.7, f["kind"])

# nhung dom lua ma cua Ho Tinh: quay quanh roi bay ra tung dom
func dom(v: Dictionary) -> Vector2:
	var c: Vector2 = v["chu"]["pos"] if a.foes.has(v["chu"]) else v["p"]
	return c + Vector2.from_angle(TAU * v["i"] / 9.0 + a.clock * 2.6) * Vector2(38, 26) + Vector2(0, -14)

func sau_buoc() -> void:                 # sau moi nhip: dom lua het gio thi ban
	for v in ds:
		if v["k"] == "dom" and v["bao"] <= 0.02 and not v.has("ban"):
			v["ban"] = true
			dan(dom(v), (h() - dom(v)).angle(), 165.0, SO.BOSS["hotinh"]["dmg"] * 0.6, "hotinh")

func _than_ca(f: Dictionary) -> void:
	var v: Array = f.get("vet", [])
	if v.is_empty() or Vector2(v[0]).distance_to(f["pos"]) > 3.0:
		v.push_front(f["pos"])
		if v.size() > 60:
			v.pop_back()
	f["vet"] = v
	if f.get("vt", Vector2.ZERO) != Vector2.ZERO and f["cham_nghi"] <= 0.0:       # luc lao, ca than cung quet
		for i in range(1, 6):
			if h().distance_to(khuc(f, i)) < 15.0:
				f["cham_nghi"] = 0.6
				a.vs.sap(a.vs.ra[0], a.vs.ra[1] if a.vs.ra[1] != "" else "than")
				a.hit_hero(roundf(f["dmg"] * 0.8), f["vt"], f["kind"])
				break

func khuc(f: Dictionary, i: int) -> Vector2:       # vi tri khuc than thu i, cach deu 17 diem doc theo vet
	var con := 26.0 + 17.0 * (i - 1)
	var v: Array = f.get("vet", [])
	var q: Vector2 = f["pos"]
	for x in v:
		var d := q.distance_to(x)
		if d >= con:
			return q.lerp(x, con / maxf(d, 0.01))
		con -= d
		q = x
	return q + Vector2(con * (1.0 if f.get("qua", false) else -1.0), 0)

# ---------- may choi thu (cho bai kiem va robot) ----------
# khon: 1 = nhin bao truoc ma ne (tre 0.22 giay nhu nguoi), 0 = chi biet lao vao chem
func nguy(p: Vector2, khi_nao := 0.0) -> float:
	var x := 0.0
	for v in ds:
		if v["cho"] > 0.0 or v["tuoi"] < 0.22 or v["k"] in ["dom", "hut"]:
			continue
		var con: float = maxf(0.0, v["bao"] - khi_nao)
		if v["k"] == "khe":
			var d: Vector2 = p - Vector2(v["p"])
			x += clampf(absf(angle_difference(v["g"], d.angle())) - 0.2, 0.0, 1.0) * 4.0
			continue
		if v["k"] in ["song", "vong"]:
			var t: float = ((p - Vector2(v["p"])).dot(Vector2(v["v"]).normalized()) / Vector2(v["v"]).length()) if v["k"] == "song" else (p.distance_to(v["p"]) - v["r"]) / v["v"]
			if t > -0.1 and t < 1.3:
				if v["k"] == "song":
					var s: float = p.y if absf(v["v"].x) > absf(v["v"].y) else p.x
					var gan := INF
					for l in v["lo"]:
						gan = minf(gan, maxf(0.0, absf(s - l[0]) - l[1] + 7.0))
					x += gan * 0.16 + (2.0 if gan > 0.0 else 0.0)
				elif v.has("khe"):
					var q: float = maxf(0.0, absf(angle_difference(v["khe"], (p - Vector2(v["p"])).angle())) - v["mo"] + 0.12)
					x += q * 6.0 + (2.0 if q > 0.0 else 0.0)
			continue
		if v["k"] == "bay" and v.has("tam"):
			if absf(p.distance_to(v["tam"]) - v["rv"]) < v["r"] + 11.0:
				x += 5.0
			continue
		if v["k"] == "tia":
			var d: Vector2 = p - Vector2(v["p"])
			var l: float = angle_difference(v["g"], d.angle()) * signf(v["v"])
			if l > -0.12 and l < 0.75:
				x += 6.0 * (0.95 - l)
			continue
		if v["k"] == "bay":
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p, v["a"], v["b"])) < v["r"] + 9.0:
				x += 6.0
			continue
		if cham(v, p, 9.0):
			x += 9.0 / (0.35 + con)
		elif v["k"] == "san":
			x -= 1.0
		if v["k"] == "san":                    # bi keo ve vong xanh gan nhat
			var gan := INF
			for q in v["an"]:
				gan = minf(gan, p.distance_to(q))
			x += maxf(0.0, gan - 18.0) * 0.12
	for s in a.shots:
		var d: Vector2 = p - Vector2(s["pos"])
		var t: float = d.dot(Vector2(s["v"])) / Vector2(s["v"]).length_squared()
		if t > 0.0 and t < 0.7 and (Vector2(s["pos"]) + Vector2(s["v"]) * t).distance_to(p) < 15.0:
			x += 3.0
	return x

var khon := 1.0                          # -1 = dung im
var chi_ne := false
func lai_bot() -> void:
	var f := con_boss()
	a.move = Vector2.ZERO
	a.hold_atk = false
	if f.is_empty() or khon < 0.0:
		return
	var moi: Dictionary = f
	for x in a.foes:                     # tay chan sat ben thi don truoc; meo thi luc nao cung don truoc
		if x != f and (x["kind"] == "linhmieu" or h().distance_to(x["pos"]) < 44.0):
			moi = x
	var to: Vector2 = Vector2(moi["pos"]) - h()
	var tam: float = moi["r"] + 20.0
	var muon := to.normalized() if to.length() > tam else Vector2.ZERO
	var day := nguy(h())
	if khon > 0.0 and (day > 0.6 or nguy(h() + muon * 24.0) > day + 0.6):
		var tot := INF
		for i in 17:
			var d := Vector2.ZERO if i == 16 else Vector2.from_angle(TAU * i / 16.0)
			var c := 0.0
			for b in [14.0, 34.0, 58.0]:
				var q: Vector2 = h() + d * b
				if not a.ROOM.grow(-8).has_point(q) or g.blocked(q):
					c += 9.0
				c += nguy(q, b / 95.0) * (1.0 if b > 20.0 else 0.6)
				if f["state"] == "bao" and f["move"] in ["vo", "zic", "lao", "xoay"] and q.distance_to(f["pos"]) < f["r"] + 26.0:
					c += 6.0                 # boss sap lao: dung chui vao mieng no
			c += (h() + d * 40.0).distance_to(moi["pos"]) * 0.006
			if c < tot:
				tot = c
				muon = d
	if khon > 0.0 and ds.any(func(x: Dictionary) -> bool: return x["k"] == "dom") and day < 5.0:      # lua ma ngam vao cho dang dung: cu di vong
		muon = (h() - Vector2(f["pos"])).normalized().orthogonal() + (h() - Vector2(f["pos"])).normalized() * (0.3 if h().distance_to(f["pos"]) < 80.0 else -0.3)
	if khon > 0.0:                       # don sap giang ma chua ra kip: ne; vong lan toi: ne xuyen vao trong
		for v in ds:
			if v["cho"] > 0.0 or v["dmg"] <= 0.0 or v["tuoi"] < 0.22 or a.hero["cd"] > 0.0:
				continue
			if v["k"] == "vong":
				if absf(h().distance_to(v["p"]) - v["r"]) < 13.0 and cham(v, h(), 13.0):
					muon = (Vector2(v["p"]) - h()).normalized()
					a.want_dodge = 0.1
			elif (v["bao"] < 0.12 or v["k"] == "bay" and h().distance_to(v["p"]) < v["r"] + 24.0) and cham(v, h(), 24.0 if v["k"] in ["bay", "song"] else 7.0):
				a.want_dodge = 0.1
		if a.shots.any(func(x: Dictionary) -> bool: return h().distance_to(x["pos"]) < 24.0 and Vector2(x["v"]).dot(h() - Vector2(x["pos"])) > 0.0) and a.hero["cd"] <= 0.0 and day > 2.0:
			a.want_dodge = 0.1
		if f.get("vt", Vector2.ZERO) != Vector2.ZERO and h().distance_to(f["pos"]) < f["r"] + 40.0 and a.hero["cd"] <= 0.0:
			var n: Vector2 = Vector2(f["vt"]).normalized().orthogonal()
			muon = n * (1.0 if n.dot(h() - Vector2(f["pos"])) > 0.0 else -1.0)
			a.want_dodge = 0.1
	a.move = muon
	if chi_ne:
		return
	if to.length() < tam + 8.0 and not f.get("an", false):
		a.want_atk = 0.1
		if muon == Vector2.ZERO:
			a.hero["dir"] = to.normalized()
		if not a.hero["state"] in ["chieu", "ne"]:
			for i in [3, 0, 1, 2]:
				if a.ready_sk(i):
					a.ask(i)
					break
	if a.hero["hp"] < a.hero["max"] * 0.45:
		a.eat()
	for id in g.st["call"].slice(0, 3):
		a.call_friend(id)

# ---------- ve ----------
var ve_san = preload("res://san_ve.gd").new()

func ve_duoi() -> void:
	if co():
		ve_san.duoi(self)

func ve_tren() -> void:
	if co():
		ve_san.tren(self)
