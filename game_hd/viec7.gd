extends RefCounted
# Chuong 7: bay viec rieng cua Tinh va Nghia va boss Thap Loi Phong.
# a = arena. Moi viec la mot "kind", cung cach goi nhu viec6.gd.

const VIEC := ["qua", "thanh", "dan", "cotien", "dotrang", "kieu", "tran", "thap"]
const TAM := 70.0               # hac canh nhin xa chung nay
const GOC := 0.62               # nua goc nhin
const VONG := 62.0              # vong lung ke lung voi Moc Lan
const CHAY := 3.4               # trong danh
const DUNG := 2.0               # trong dut
const TANG := ["chuong", "tuong", "den", "gach", "bat"]
const TEN_TANG := ["Tầng một: CHUÔNG rung", "Tầng hai: TƯỢNG quay mặt", "Tầng ba: ĐÈN rơi", "Tầng tư: GẠCH sập", "Tầng năm: BÁT VÀNG chụp"]
var a
var mau_cu := 0.0               # tong mau da mat toi nhip truoc, de biet Khoi vua trung don

func co() -> bool:
	return String(a.job.get("kind", "")) in VIEC

func h() -> Vector2:
	return a.hero["pos"]

func noi(p: Vector2, s: String, c: String, t := 1.2, k := 11) -> void:
	a.pop(p, s, Color(c), t, k)

func bat() -> void:
	var j: Dictionary = a.job
	mau_cu = a.stats.get("taken", 0.0)
	match String(j.get("kind", "")):
		"qua": j.merge({"done": 0, "need": 12, "chim": [], "duoi": 0, "vet": [h()]})
		"thanh": j.merge({"i": 0, "khoc": 0.0, "hp": 120.0, "max": 120.0, "pos": j["nguoi"], "roi": 0, "de": 1.0})
		"dan": j.merge({"vong": 0, "chuoi": [], "nghe": true, "t": 1.4, "k": 0, "sai": 0, "cho": 0.0, "sang": -1, "sang_t": 0.0})
		"cotien": j.merge({"xong": [false, false, false], "hai": 0.0, "thay": 0, "ngo": 0.0, "yen": 0.0, "hac": j["co"].map(func(q: Vector2) -> Dictionary: return {"pos": Vector2(maxf(q.x, a.ROOM.position.x + 72.0), q.y) + Vector2(-60, 36), "s": 1.0, "nghi": 0.8, "goc": Vector2(maxf(q.x, a.ROOM.position.x + 72.0), q.y)})})
		"dotrang": j.merge({"done": 0, "need": 4, "nut": 0, "dung": 0.0, "nguon": Vector2.INF, "not": []})
		"kieu": j.merge({"t": CHAY, "chay": true, "thay": 0, "tha": 0.0, "doan": range(6).map(func(i: int) -> Vector2: return Vector2(j["a"].x + 70.0 + i * 190.0, j["a"].y + (12.0 if i % 2 else -14.0)))})
		"tran": j.merge({"lan": j["mid"], "toi": j["mid"], "con": 90.0, "ra": 0, "need": 12, "done": 0})
		"thap": j.merge({"nuoc": 0.0, "kinh": 0.0, "kinh_t": 16.0, "tieu": [], "chem": 0.0})
	if j.get("kind", "") == "dotrang":
		_doi_nguon()
	if j.get("kind", "") == "thap":
		for i in 2:
			j["tieu"].append({"pos": Vector2(j["mid"]) + Vector2(-120 + 240 * i, 40), "toi": _cho_trong(), "nghi": 0.0})

func trung_don() -> bool:        # Khoi vua mat mau nhip nay
	var x: float = a.stats.get("taken", 0.0)
	var r: bool = x > mau_cu
	mau_cu = x
	return r

func _cho_trong(xa := 0.0) -> Vector2:
	for i in 40:
		var p := Vector2(randf_range(a.ROOM.position.x + 30, a.ROOM.end.x - 30), randf_range(a.ROOM.position.y + 30, a.ROOM.end.y - 24))
		if p.distance_to(h()) >= xa and not a.game.blocked(p) and a.can_reach(p):
			return p
	return a.grid.get_point_position(a._cell(a.ROOM.get_center()))

func step(dt: float) -> void:
	match String(a.job["kind"]):
		"qua": _qua(dt)
		"thanh": _thanh(dt)
		"dan": _dan(dt)
		"cotien": _cotien(dt)
		"dotrang": _dotrang(dt)
		"kieu": _kieu(dt)
		"tran": _tran(dt)
		"thap": _thap(dt)

# sat thuong Khoi va ban gay ra co doi theo luat cua viec khong; -1 = don nay khong tinh
func nhan(f: Dictionary) -> float:
	match String(a.job.get("kind", "")):
		"tran": return 1.6 if h().distance_to(a.job["lan"]) < VONG else 0.6
		"thap": return 2.0 if a.job["nuoc"] > 0.0 else (0.4 if a.job["kinh"] > 0.0 else 1.0)
		"thanh":
			if not f["state"] in ["bao", "danh"]:
				if not a.in_ally and f.get("nhac", 0.0) < a.clock:
					f["nhac"] = a.clock + 1.6
					noi(Vector2(f["pos"]) + Vector2(0, -26), "Đợi anh ta vung roi hãy đánh!", "#ffd8a8", 0.9, 9)
				return 0.12
			a.job["roi"] += 1
			a.foes.erase(f)
			a._fx("vong", f["pos"], 22.0, 0.3, {"col": Color("#ffe9a8")})
			noi(Vector2(f["pos"]) + Vector2(0, -26), ["Rơi roi! Anh lính thở phào, bỏ đi.", "“Tôi cũng muốn về nhà.”", "Roi gãy đôi. Anh lính quay lưng."].pick_random(), "#8fe08f", 1.6, 10)
			a.game.sfx("trung")
			return -1.0
	return 1.0

# ---------- dan qua ve bac cau ----------
func cho_duoi(i: int) -> Vector2:
	var v: Array = a.job["vet"]
	return v[mini(v.size() - 1, (i + 1) * 4)]

func _qua(dt: float) -> void:
	var j: Dictionary = a.job
	if j["vet"][0].distance_to(h()) > 4.0:
		j["vet"].push_front(h())
		if j["vet"].size() > 60:
			j["vet"].pop_back()
	if trung_don() and j["duoi"] > 0:
		for i in j["duoi"]:
			j["chim"].append({"pos": a.grid.get_point_position(a._cell(cho_duoi(i) + Vector2.from_angle(randf() * TAU) * 46.0)), "t": 1.0})
		noi(h() + Vector2(0, -36), "Đàn quạ tán loạn! Gom lại!", "#ff9a7a", 1.3, 12)
		j["duoi"] = 0
	for c in j["chim"].duplicate():
		c["t"] = maxf(0.0, c["t"] - dt)
		if c["t"] <= 0.0 and h().distance_to(c["pos"]) < 20.0:
			j["chim"].erase(c)
			j["duoi"] += 1
			noi(h() + Vector2(0, -28), "Quạ theo sau: %d" % j["duoi"], "#c8d8ff", 0.7, 10)
			a.game.sfx("goi")
	if j["chim"].size() + j["duoi"] + j["done"] < j["need"] and j["chim"].size() < 4:
		var p := _cho_trong(60.0)
		if p.distance_to(j["cau"]) > 70.0:
			j["chim"].append({"pos": p, "t": 0.4})
	if j["duoi"] > 0 and h().distance_to(j["cau"]) < 28.0:
		j["done"] += j["duoi"]
		noi(Vector2(j["cau"]) + Vector2(0, -34), "Cầu dài thêm: %d/%d%s" % [j["done"], j["need"], "  Cả đàn!" if j["duoi"] >= 5 else ""], "#8fe08f", 1.5, 12)
		a._sig("n_moc", j["cau"], 40.0, 0.6)
		if j["duoi"] >= 5:
			a._heal(15.0)
		j["duoi"] = 0
		a.game.sfx("goi")
		if j["done"] >= j["need"]:
			a._end(true)
			return
	a._them("saoroi", 3, 3.6, dt)

# ---------- cung Manh Khuong Nu toi chan thanh ----------
func _thanh(dt: float) -> void:
	var j: Dictionary = a.job
	var n: Vector2 = j["pos"]
	var dich: Vector2 = j["doan"][j["i"]]
	if n.distance_to(dich) > 3.0:
		j["pos"] = n.move_toward(dich, (46.0 if h().distance_to(n) < 150.0 else 14.0) * dt)
		j["khoc"] = 0.0
	else:
		if j["khoc"] == 0.0:
			noi(n + Vector2(0, -34), ["Chàng ơi, áo rét đây!", "Có phải chàng ở chỗ này không?", "Chàng trả lời thiếp đi!", "Chàng nằm ở đâu…"][j["i"]], "#c8e0ff", 2.2, 12)
		j["khoc"] += dt / 8.0
		if fmod(a.clock, 0.8) < dt:
			a._fx("vong", n + Vector2(0, -30), 40.0, 0.7, {"col": Color("#9fc4e8")})
		if j["khoc"] >= 1.0:
			j["i"] += 1
			j["khoc"] = 0.0
			j["hp"] = minf(j["max"], j["hp"] + 25.0)
			a.shake = 0.4
			a._sig("n_tho", dich + Vector2(0, -30), 60.0, 0.8)
			a.game.sfx("dau")
			noi(dich + Vector2(0, -50), "Một đoạn thành đổ! (%d/4)" % j["i"], "#ffe9a8", 1.8, 13)
			if j["i"] >= 4:
				a._end(true)
				return
	j["de"] -= dt
	if j["de"] <= 0.0 and a.foes.size() < 3:
		j["de"] = 3.2
		var p: Vector2 = Vector2(j["pos"]) + Vector2(150.0 if randf() < 0.65 else -150.0, randf_range(10, 90))
		a._spawn("caithanh", a.grid.get_point_position(a._cell(p.clamp(a.ROOM.position + Vector2(20, 20), a.ROOM.end - Vector2(20, 20)))))
		a.foes[-1]["side"] = 1.0 if j["i"] % 2 == 0 or randf() < 0.6 else -1.0
	for f in a.foes.duplicate():
		if absf(f["pos"].x - j["pos"].x) > 290.0:
			a.foes.erase(f)
	if j["hp"] <= 0.0:
		noi(Vector2(j["pos"]) + Vector2(0, -34), "Nàng ngã xuống bên tấm áo…", "#ff9a7a", 1.8, 12)
		a._end(false)

# ---------- nghe dan roi gay lai ----------
func _chuoi_moi() -> void:
	var j: Dictionary = a.job
	var c: Array = []
	for i in 3 + j["vong"]:
		var k := randi() % 5
		while not c.is_empty() and c[-1] == k:
			k = randi() % 5
		c.append(k)
	j["chuoi"] = c

func _nghe_lai(t: float) -> void:
	a.job["nghe"] = true
	a.job["k"] = 0
	a.job["t"] = t

func day_gan() -> int:
	var b := -1
	for i in 5:
		if h().distance_to(a.job["day"][i]) < 28.0 and (b < 0 or h().distance_to(a.job["day"][i]) < h().distance_to(a.job["day"][b])):
			b = i
	return b

func _dan(dt: float) -> void:
	var j: Dictionary = a.job
	if j["chuoi"].is_empty():
		_chuoi_moi()
	j["sang_t"] = maxf(0.0, j["sang_t"] - dt)
	j["cho"] = maxf(0.0, j["cho"] - dt)
	if j["nghe"]:
		j["t"] -= dt
		if j["t"] <= 0.0:
			if j["k"] >= j["chuoi"].size():
				j["nghe"] = false
				j["k"] = 0
				noi(a.game.cam + Vector2(240, 110), "Tới lượt cậu gảy!", "#8fe08f", 1.1, 13)
				return
			j["sang"] = j["chuoi"][j["k"]]
			j["sang_t"] = 0.5
			j["k"] += 1
			j["t"] = 0.72
			a.game.sfx("goi")
		return
	a._them("thuytoc", 1, 7.0, dt)
	if a.hero["state"] == "chem" and a.hero["t"] == 0.0 and j["cho"] <= 0.0:
		var k := day_gan()
		if k < 0:
			return
		j["cho"] = 0.28
		j["sang"] = k
		j["sang_t"] = 0.3
		if k == j["chuoi"][j["k"]]:
			j["k"] += 1
			a.game.sfx("goi")
			a._sig("n_kim", j["day"][k], 22.0, 0.4)
			if j["k"] >= j["chuoi"].size():
				j["vong"] += 1
				noi(a.game.cam + Vector2(240, 110), ["Ông ngẩng đầu lên.", "“Núi cao vời vợi…”", "“Nước chảy mênh mang…”", "Dây đàn ngân mãi."][j["vong"] - 1], "#ffe9a8", 2.0, 13)
				if j["vong"] >= 4:
					a._end(true)
					return
				_chuoi_moi()
				_nghe_lai(1.6)
		else:
			j["sai"] += 1
			a.game.sfx("dau")
			noi(Vector2(j["day"][k]) + Vector2(0, -26), "Lạc điệu! (%d/4) Nghe lại nhé." % j["sai"], "#ff9a7a", 1.4, 11)
			if j["sai"] >= 4:
				a._end(false)
				return
			_nghe_lai(1.4)

# ---------- hai co tien, tranh hac canh ----------
func thay(c: Dictionary, p: Vector2) -> bool:
	var v := p - Vector2(c["pos"])
	return v.length() < TAM and absf(Vector2(c["s"], 0.0).angle_to(v)) < GOC

func _cotien(dt: float) -> void:
	var j: Dictionary = a.job
	for c in j["hac"]:
		if c["nghi"] > 0.0:
			c["nghi"] -= dt
			if c["nghi"] <= 0.0:
				c["s"] = 1.0 if c["pos"].x < c["goc"].x else -1.0
			continue
		c["pos"].x += c["s"] * 30.0 * dt
		if absf(c["pos"].x - c["goc"].x) >= 60.0:
			c["pos"].x = c["goc"].x + c["s"] * 60.0
			c["nghi"] = 1.3
	if j["hac"].any(func(c: Dictionary) -> bool: return thay(c, h())):
		j["ngo"] += dt * 1.4
		if j["ngo"] >= 1.0:
			j["ngo"] = 0.0
			j["hai"] = 0.0
			j["thay"] += 1
			a.game.sfx("dau")
			noi(h() + Vector2(0, -34), "Quạc! Hạc thấy rồi! (%d/3)" % j["thay"], "#ff9a7a", 1.6, 12)
			if j["thay"] >= 3:
				a._end(false)
				return
			a.hero["pos"] = Vector2(j["ve"])
			return
	else:
		j["ngo"] = maxf(0.0, j["ngo"] - dt)
	j["yen"] = j["yen"] + dt if a.move == Vector2.ZERO and a.hero["state"] in ["", "noi"] else 0.0
	var gan := -1
	for i in 3:
		if not j["xong"][i] and h().distance_to(j["co"][i]) < 18.0:
			gan = i
	if gan >= 0 and j["yen"] > 0.1:
		j["hai"] += dt / 1.2
		if j["hai"] >= 1.0:
			j["hai"] = 0.0
			j["xong"][gan] = true
			a._sig("n_moc", j["co"][gan], 26.0, 0.6)
			a.game.sfx("goi")
			noi(h() + Vector2(0, -30), "Được một nhánh cỏ tiên!" if j["xong"].has(false) else "Đủ ba nhánh! Về với cô Bạch!", "#8fe08f", 1.5, 12)
	else:
		j["hai"] = 0.0
	if not j["xong"].has(false) and h().distance_to(j["ve"]) < 30.0:
		a._end(true)

# ---------- lan theo tieng hat ----------
func _doi_nguon() -> void:
	a.job["nguon"] = _cho_trong(130.0)
	a.job["dung"] = 0.0

func _dotrang(dt: float) -> void:
	var j: Dictionary = a.job
	if trung_don():
		j["nut"] += 1
		noi(h() + Vector2(0, -36), "Chén ngọc nứt thêm một đường! (%d/4)" % j["nut"], "#ff9a7a", 1.4, 12)
		if j["nut"] >= 4:
			a._end(false)
			return
	if fmod(a.clock, 0.42) < dt:
		j["not"].append({"pos": Vector2(j["nguon"]), "v": (h() - Vector2(j["nguon"])).normalized().rotated(randf_range(-0.35, 0.35)) * 88.0, "t": 1.5, "k": randi() % 3})
	for n in j["not"].duplicate():
		n["t"] -= dt
		n["pos"] += Vector2(n["v"]) * dt
		if n["t"] <= 0.0:
			j["not"].erase(n)
	if h().distance_to(j["nguon"]) < 24.0:
		j["dung"] += dt
		if j["dung"] >= 1.0:
			j["done"] += 1
			a._sig("n_thuy", j["nguon"], 40.0, 0.7)
			a.game.sfx("goi")
			noi(h() + Vector2(0, -36), ["“Đêm nằm ở dưới bóng trăng…”", "“Thương cha nhớ mẹ không bằng nhớ em…”", "Tiếng hát gần hơn rồi.", "Con đò hiện ra trong sương."][j["done"] - 1], "#c8d8ff", 2.2, 12)
			if j["done"] >= j["need"]:
				a._end(true)
				return
			_doi_nguon()
	else:
		j["dung"] = maxf(0.0, j["dung"] - dt)
	a._them("thuytoc", 2, 4.6, dt)

# ---------- dua thu: trong danh thi chay, trong dut thi nap sau kieu ----------
func nap(p: Vector2) -> bool:
	return a.job["doan"].any(func(q: Vector2) -> bool: return p.distance_to(q) < 30.0)

func _kieu(dt: float) -> void:
	var j: Dictionary = a.job
	for i in j["doan"].size():
		j["doan"][i].x += 24.0 * dt
		if j["doan"][i].x > j["b"].x + 30.0:
			j["doan"][i].x -= 1140.0
	j["t"] -= dt
	j["tha"] = maxf(0.0, j["tha"] - dt)
	if j["t"] <= 0.0:
		j["chay"] = not j["chay"]
		j["t"] = CHAY if j["chay"] else DUNG
		if not j["chay"]:
			noi(h() + Vector2(0, -36), "Trống DỨT! Nấp!", "#ff9a7a", 0.8, 12)
	if not j["chay"] and j["t"] < DUNG - 0.35 and j["tha"] <= 0.0 and not nap(h()) and h().x > j["a"].x + 34.0:
		j["tha"] = 2.6
		j["thay"] += 1
		noi(h() + Vector2(0, -36), "“Ai kia? Đưa thư gì đấy?” (%d/4)" % j["thay"], "#ff9a7a", 1.5, 12)
		a.game.sfx("dau")
		if j["thay"] >= 4:
			a._end(false)
			return
		if a.foes.size() < 2:
			a._spawn("gianhan", a.grid.get_point_position(a._cell(h() + Vector2(110, 0))))
	for f in a.foes.duplicate():
		if absf(f["pos"].x - h().x) > 260.0:
			a.foes.erase(f)
	if h().x >= j["b"].x - 12.0:
		a._end(true)

# ---------- tap tran voi Moc Lan ----------
func _tran(dt: float) -> void:
	var j: Dictionary = a.job
	j["con"] -= dt
	if Vector2(j["lan"]).distance_to(j["toi"]) < 4.0:
		j["toi"] = _cho_trong()
	j["lan"] = Vector2(j["lan"]).move_toward(j["toi"], 26.0 * dt)
	var n: int = a.foes.size()
	if j["ra"] < j["need"]:
		a._them("giatran", 3, 1.5, dt)
		j["ra"] += a.foes.size() - n
	j["done"] = j["ra"] - a.foes.size()
	if j["done"] >= j["need"]:
		a._end(true)
	elif j["con"] <= 0.0:
		noi(h() + Vector2(0, -36), "Hết giờ tập! Xếp hàng lại từ đầu.", "#ff9a7a", 1.8, 12)
		a._end(false)

# ---------- boss Thap Loi Phong ----------
func dang_nuoc() -> void:                # Bach To Trinh duoc goi
	if String(a.job.get("kind", "")) != "thap":
		return
	a.job["nuoc"] = 8.0
	a.job["kinh"] = 0.0
	a.stats["nuoc"] = a.stats.get("nuoc", 0) + 1
	noi(a.game.cam + Vector2(240, 200), "Nước hồ dâng! Tám giây chân tháp mềm ra: đánh đau GẤP ĐÔI!", "#9fe8ff", 2.2, 12)

func _thap(dt: float) -> void:
	var j: Dictionary = a.job
	j["nuoc"] = maxf(0.0, j["nuoc"] - dt)
	j["kinh"] = maxf(0.0, j["kinh"] - dt)
	j["chem"] = maxf(0.0, j["chem"] - dt)
	if a.foes.is_empty() or a.foes[0].has("quy"):
		return
	var f: Dictionary = a.foes[0]
	var ra: Vector2 = h() - Vector2(f["pos"])
	if ra.length() < 30.0:           # chan thap la gach dac, khong dung vao trong duoc
		var q: Vector2 = Vector2(f["pos"]) + (ra.normalized() if ra.length() > 1.0 else Vector2.DOWN) * 31.0
		q.y = maxf(q.y, a.ROOM.position.y + 4.0)
		if not a.game.blocked(q):
			a.hero["pos"] = q
	if f["phase"] >= 2 and j["nuoc"] <= 0.0 and j["kinh"] <= 0.0:
		j["kinh_t"] -= dt
		if j["kinh_t"] <= 0.0:
			j["kinh_t"] = 15.0
			j["kinh"] = 6.0
			noi(a.game.cam + Vector2(240, 200), "Chữ vàng phủ kín tháp: đánh ít đau. Gọi Bạch Tố Trinh dâng nước!", "#ffe14d", 2.2, 12)
	for t in j["tieu"]:
		_chem_nham(t)
		if t["nghi"] > 0.0:
			t["nghi"] -= dt
			continue
		var dich: Vector2 = t["toi"]
		if j["nuoc"] > 0.0:           # nuoc dang thi cac chu tieu chay ra ria san
			dich = Vector2(a.ROOM.position.x + 16.0 if t["pos"].x < j["mid"].x else a.ROOM.end.x - 16.0, t["pos"].y)
		t["pos"] = Vector2(t["pos"]).move_toward(dich, 42.0 * dt)
		if t["pos"].distance_to(t["toi"]) < 4.0:
			t["toi"] = _cho_trong()
			t["nghi"] = randf_range(0.3, 1.2)

func _chem_nham(t: Dictionary) -> void:
	var v: Vector2 = Vector2(t["pos"]) - h()
	if a.hero["state"] != "chem" or a.job["chem"] > 0.0 or v.length() > 30.0 or Vector2(a.hero["dir"]).dot(v.normalized()) < 0.35:
		return
	a.job["chem"] = 1.2
	t["nghi"] = 1.0
	a.hero["hp"] -= 8.0
	a.hero["flash"] = 0.1
	a.stats["tieu"] = a.stats.get("tieu", 0) + 1
	noi(Vector2(t["pos"]) + Vector2(0, -28), "Đừng chém người! Chém gạch thôi!", "#ff9a7a", 1.2, 11)
	a.game.sfx("dau")

func cot_x(i: int) -> float:             # san chia sau cot gach
	return a.ROOM.position.x + a.ROOM.size.x * (i + 0.5) / 6.0

func boss(f: Dictionary, _dt: float) -> void:
	var p: Vector2 = f["pos"]
	var to := h() - p
	match String(f["state"]):
		"rest", "duoi":
			if f["t"] > 0.0:
				return
			f["n"] += 1
			f["move"] = TANG[f["phase"] - 1] if f["n"] % 2 == 1 else TANG[randi() % int(f["phase"])]
			f["state"] = "bao"
			f["did"] = false
			f["t"] = {"chuong": 0.9, "tuong": 1.0, "den": 0.5, "gach": 1.35, "bat": 1.7}[f["move"]]
			match String(f["move"]):
				"chuong": f["ho"] = to.angle() + randf_range(0.5, 0.9) * (1.0 if randf() < 0.5 else -1.0)
				"tuong":
					f["quay"] = 1.0 if randf() < 0.5 else -1.0
					f["goc"] = to.angle() - f["quay"] * 0.9
				"gach":
					var c := range(6)
					c.shuffle()
					f["cot"] = c.slice(0, 3 if f["phase"] < 5 else 4)
				"bat": f["dich"] = h()
		"bao":
			if f["move"] == "bat" and f["t"] > 0.45:       # bat bay theo, 0.45 giay cuoi thi khoa cho
				f["dich"] = Vector2(f["dich"]).lerp(h(), 0.09)
			if f["t"] > 0.0:
				return
			f["state"] = "danh"
			f["t"] = {"chuong": 1.6, "tuong": 1.9, "den": 0.3, "gach": 0.3, "bat": 0.35}[f["move"]]
			a.game.sfx("vung")
			match String(f["move"]):
				"den":
					for i in 5 + f["phase"]:
						var q := h() if i == 0 else _cho_trong()
						var t: float = 0.95 + i * 0.12
						a.zones.append({"pos": q, "r": 21.0, "t": t, "max": t, "dmg": f["dmg"] * 0.8, "col": Color("#ffb03a"), "after": 0.3, "de": f["kind"]})
				"gach":
					a.shake = 0.3
					for i in f["cot"]:
						if absf(h().x - cot_x(i)) < a.ROOM.size.x / 12.0:
							a.hit_hero(f["dmg"], Vector2(0, 1), f["kind"])
				"bat":
					a.shake = 0.25
					a._fx("vong", f["dich"], 40.0, 0.35, {"col": Color("#ffe14d")})
					if h().distance_to(f["dich"]) < 32.0:
						var mau: float = a.hero["hp"]
						a.hit_hero(f["dmg"], Vector2.ZERO, f["kind"])
						if a.hero["hp"] < mau:
							a.hero["stun"] = maxf(a.hero["stun"], 0.9)
							noi(h() + Vector2(0, -34), "Bị úp bát!", "#ffe14d", 1.0, 11)
		"danh":
			if f["move"] == "chuong" and not f["did"]:
				var r := song_chuong(f)
				if absf(to.length() - r) < 9.0 and absf(angle_difference(to.angle(), f["ho"])) > 0.5:
					f["did"] = true
					a.hit_hero(f["dmg"], to, f["kind"])
			elif f["move"] == "tuong" and not f["did"]:
				for s in [0.0, PI]:
					var d := Vector2.from_angle(goc_tuong(f) + s)
					if to.dot(d) > 0.0 and absf(to.cross(d)) < 12.0:
						f["did"] = true
						a.hit_hero(f["dmg"], d.orthogonal() * f["quay"], f["kind"])
						break
			if f["t"] <= 0.0:
				f["state"] = "rest"
				f["t"] = [1.5, 1.35, 1.2, 1.05, 0.9][f["phase"] - 1]

func song_chuong(f: Dictionary) -> float:
	return 24.0 + (1.6 - f["t"]) * 165.0

func goc_tuong(f: Dictionary) -> float:
	return f["goc"] + f["quay"] * (1.9 - f["t"]) * 1.05 if f["state"] == "danh" else f["goc"]

func pha(f: Dictionary) -> void:
	var n: int = 1 + clampi(int((1.0 - f["hp"] / f["max"]) * 5.0), 0, 4)
	if n <= f["phase"]:
		return
	f["phase"] = n
	f["n"] = 0
	a.shake = 0.45
	a._sig("n_tho", f["pos"], 70.0, 0.9)
	noi(a.game.cam + Vector2(240, 200), "Một tầng đổ xuống! " + TEN_TANG[n - 1], "#ffb27a", 2.4, 13)

# ---------- goi y cho may tu choi ----------
func y_dinh() -> Dictionary:
	var j: Dictionary = a.job
	var p := h()
	match String(j.get("kind", "")):
		"qua":
			if j["duoi"] >= 4 or j["duoi"] > 0 and j["chim"].is_empty():
				return {"toi": j["cau"]}
			var b := Vector2.INF
			for c in j["chim"]:
				if p.distance_to(c["pos"]) < p.distance_to(b) or b == Vector2.INF:
					b = c["pos"]
			if b != Vector2.INF and not a.foes.any(func(f: Dictionary) -> bool: return p.distance_to(f["pos"]) < 55.0):
				return {"toi": b}
		"thanh":
			var gan := {}
			for f in a.foes:
				if gan.is_empty() or p.distance_to(f["pos"]) < p.distance_to(gan["pos"]):
					gan = f
			if gan.is_empty() or Vector2(gan["pos"]).distance_to(j["pos"]) > 130.0:
				return {"toi": Vector2(j["pos"]) + Vector2(34, 22)}
			return {"toi": Vector2(gan["pos"]) if p.distance_to(gan["pos"]) > 26.0 else p, "danh": gan["state"] in ["bao", "danh"] and p.distance_to(gan["pos"]) < 44.0}
		"dan":
			if j["nghe"]:
				return {"toi": p}
			var q: Vector2 = j["day"][j["chuoi"][j["k"]]]
			return {"toi": q, "danh": p.distance_to(q) < 9.0 and j["cho"] <= 0.0}
		"cotien":
			var b := -1
			for i in 3:
				if not j["xong"][i] and (b < 0 or p.distance_to(j["co"][i]) < p.distance_to(j["co"][b])):
					b = i
			if b < 0:
				return {"toi": j["ve"]}
			var q: Vector2 = j["co"][b]
			var c: Dictionary = j["hac"][b]
			var qua: bool = (c["pos"].x - q.x) * c["s"] > -4.0        # hac da di qua bui co
			if p.distance_to(q) < 14.0:
				return {"toi": p if qua else q + Vector2(0, -34)}
			return {"toi": q if qua and (c["pos"].x - q.x) * c["s"] < 25.0 and p.distance_to(q) < 60.0 else q + Vector2(0, -34)}
		"dotrang":
			if not a.foes.any(func(f: Dictionary) -> bool: return p.distance_to(f["pos"]) < 60.0) or p.distance_to(j["nguon"]) < 40.0:
				return {"toi": j["nguon"]}
		"kieu":
			var b := Vector2.INF
			var xa := Vector2.INF
			for q in j["doan"]:
				if b == Vector2.INF or p.distance_to(q) < p.distance_to(b):
					b = q
				if q.x > p.x + 34.0 and (xa == Vector2.INF or q.x < xa.x) and q.x <= j["b"].x:
					xa = q
			if j["chay"]:
				var dich: Vector2 = xa if xa != Vector2.INF else Vector2(j["b"])
				if j["b"].x - p.x < 95.0 * (j["t"] - 0.2):
					return {"toi": j["b"]}
				if p.distance_to(dich) / 72.0 < j["t"] - 0.1:
					return {"toi": dich}
			return {"toi": b}
		"tran":
			if p.distance_to(j["lan"]) > VONG - 14.0:
				return {"toi": j["lan"]}
		"thap":
			if a.foes.is_empty():
				return {}
			var f: Dictionary = a.foes[0]
			var o: Vector2 = f["pos"]
			if f["state"] in ["bao", "danh"]:
				match String(f["move"]):
					"chuong":
						if f["state"] == "bao" or song_chuong(f) < p.distance_to(o) + 9.0:
							return {"toi": o + Vector2.from_angle(f["ho"]) * 70.0}
					"gach":
						if f["state"] == "bao":
							var b := -1
							for i in 6:
								if not i in f["cot"] and (b < 0 or absf(cot_x(i) - p.x) < absf(cot_x(b) - p.x)):
									b = i
							return {"toi": Vector2(cot_x(b), clampf(p.y, o.y + 50.0, a.ROOM.end.y - 20.0))}
					"bat":
						if p.distance_to(f["dich"]) < 46.0 and f["state"] == "bao":
							return {"toi": p + Vector2(60.0 if p.x < j["mid"].x else -60.0, 14.0)}
					"tuong":
						var d := p - o
						if absf(angle_difference(goc_tuong(f), d.angle())) < 0.6 or absf(angle_difference(goc_tuong(f) + PI, d.angle())) < 0.6:
							return {"toi": o + d.rotated(f["quay"] * 0.6).limit_length(60.0)}
	return {}

# ---------- chu tren man hinh ----------
func chu_viec() -> Array:                # [dong to, dong nho, mau dong nho, thanh 0..1 hoac -1, mau thanh]
	var j: Dictionary = a.job
	match String(j["kind"]):
		"qua": return ["Bắc cầu Ô Thước: %d/%d con" % [j["done"], j["need"]], "Đang dẫn %d con: đưa về đầu cầu, đừng để trúng đòn" % j["duoi"] if j["duoi"] > 0 else "Chạm vào quạ để nó bay theo", "#c8d8ff", -1.0, ""]
		"thanh": return ["Chân thành: %d/4 đoạn" % j["i"], "Đợi lính VUNG ROI rồi đánh: rơi roi là bỏ đi", "#ffe9a8", j["hp"] / j["max"], "#9fc4e8"]
		"dan": return ["Khúc đàn: %d/4 · lạc điệu %d/4" % [j["vong"], j["sai"]], "Nghe và nhớ thứ tự dây sáng" if j["nghe"] else "Đứng cạnh dây, bấm ĐÁNH để gảy: %d/%d" % [j["k"], j["chuoi"].size()], "#d8e8ff" if j["nghe"] else "#8fe08f", -1.0, ""]
		"cotien": return ["Cỏ tiên: %d/3 · bị thấy %d/3" % [j["xong"].count(true), j["thay"]], "Mang về cho Bạch Tố Trinh" if not j["xong"].has(false) else "Lẻn sau lưng hạc, đứng YÊN mà hái", "#8fe08f", minf(1.0, j["ngo"]) if j["ngo"] > 0.0 else -1.0, "#ff6a4a"]
		"dotrang":
			var x: float = h().distance_to(j["nguon"])
			return ["Tìm tiếng hát: %d/%d · chén nứt %d/4" % [j["done"], j["need"], j["nut"]], "Ngay đây! Đứng lại nghe" if x < 24.0 else ("Rất gần" if x < 80.0 else ("Gần hơn rồi" if x < 160.0 else "Đi ngược dòng nốt nhạc")), "#c8d8ff", clampf(1.0 - x / 300.0, 0.0, 1.0), "#8fb8ff"]
		"kieu": return ["Đưa thư: còn %d bước · bị thấy %d/4" % [maxi(0, int((j["b"].x - h().x) / 10.0)), j["thay"]], "Trống đánh: CHẠY!" if j["chay"] else "Trống dứt: NẤP sát kiệu!", "#8fe08f" if j["chay"] else "#ff9a7a", j["t"] / (CHAY if j["chay"] else DUNG), "#8fe08f" if j["chay"] else "#ff6a4a"]
		"tran": return ["Tập trận: %d/%d · còn %d giây" % [j["done"], j["need"], ceili(maxf(0.0, j["con"]))], "Lưng kề lưng: đòn mạnh hơn!" if h().distance_to(j["lan"]) < VONG else "Ra ngoài vòng rồi: về cạnh Mộc Lan", "#8fe08f" if h().distance_to(j["lan"]) < VONG else "#ff9a7a", -1.0, ""]
		"thap":
			if j["nuoc"] > 0.0: return ["", "Nước dâng: đánh đau gấp đôi, còn %d giây" % ceili(j["nuoc"]), "#8fe08f", -1.0, ""]
			if j["kinh"] > 0.0: return ["", "Chữ vàng che tháp %d giây: gọi Bạch Tố Trinh!" % ceili(j["kinh"]), "#ffe14d", -1.0, ""]
			return ["", TEN_TANG[a.foes[0]["phase"] - 1] + ". Đánh gạch, tránh các chú tiểu" if not a.foes.is_empty() else "", "#d8e8ff", -1.0, ""]
	return ["", "", "#ffffff", -1.0, ""]

# ---------- ve ----------
func _ve(n: String, p: Vector2, k := 0, lat := false, to := 1.0, c := Color.WHITE) -> void:
	if a.game.art.spr.has(n):
		a.game.art.draw(a, n, p, k, 0, lat, false, to, c)

func ve_duoi() -> void:
	var j: Dictionary = a.job
	var t: float = a.clock
	match String(j.get("kind", "")):
		"qua":
			var c: Vector2 = j["cau"]
			a.draw_arc(c, 24.0 + sin(t * 5.0) * 2.0, 0, TAU, 28, Color("#ffe9a8") if j["duoi"] > 0 else Color("#ffe9a8", 0.4), 2.0)
			for i in j["done"]:
				_ve("othuoc", c + Vector2(-14.0 + 14.0 * (i % 3), -14.0 - 13.0 * int(i / 3)), int(t * 6.0 + i) % 2)
			for q in j["chim"]:
				a.draw_arc(q["pos"], 12.0 + sin(t * 5.0) * 1.5, 0, TAU, 20, Color("#c8d8ff", 0.8), 1.5)
				_ve("othuoc", Vector2(q["pos"]) + Vector2(0, 6), int(t * 5.0) % 2)
		"thanh":
			for i in j["i"]:
				_ve("tuongdo", Vector2(j["doan"][i]) + Vector2(0, -26))
			if j["i"] < 4:
				a.draw_arc(j["doan"][j["i"]], 20.0 + sin(t * 4.0) * 2.0, 0, TAU, 28, Color("#9fc4e8", 0.8), 2.0)
		"dan":
			for i in 5:
				var q: Vector2 = j["day"][i]
				var c := Color.from_hsv(i / 5.0, 0.45, 1.0)
				var on: bool = j["sang"] == i and j["sang_t"] > 0.0
				if on:
					a.draw_circle(q, 27.0, Color(c, 0.45))
				_ve("danda", q + Vector2(0, 10))
				a.draw_arc(q, 20.0, 0, TAU, 28, c if on else Color(c, 0.55), 4.0 if on else 2.0)
			if not j["nghe"] and day_gan() >= 0:
				a.draw_arc(j["day"][day_gan()], 25.0, 0, TAU, 30, Color.WHITE, 1.5)
		"cotien":
			for i in 3:
				if not j["xong"][i]:
					_ve("colinh", Vector2(j["co"][i]) + Vector2(0, 8))
					a.draw_arc(j["co"][i], 15.0 + sin(t * 4.0) * 1.5, 0, TAU, 24, Color("#8fe08f"), 1.5)
			for c in j["hac"]:
				var ps := PackedVector2Array([c["pos"]])
				for i in 13:
					ps.append(Vector2(c["pos"]) + Vector2(c["s"], 0).rotated(lerpf(-GOC, GOC, i / 12.0)) * TAM)
				a.draw_colored_polygon(ps, Color(1, 0.4, 0.2, 0.34) if thay(c, h()) else Color(1, 0.95, 0.5, 0.24))
			if not j["xong"].has(false):
				a.draw_arc(j["ve"], 24.0 + sin(t * 5.0) * 2.0, 0, TAU, 28, Color("#ffe9a8"), 2.0)
		"dotrang":
			if j["dung"] > 0.0:
				a.draw_arc(j["nguon"], 22.0, -PI / 2, -PI / 2 + TAU * minf(1.0, j["dung"]), 28, Color("#c8d8ff"), 3.0)
		"kieu":
			a.draw_arc(j["b"], 20.0 + sin(t * 5.0) * 2.0, 0, TAU, 28, Color("#ffe9a8"), 2.0)
			for q in j["doan"]:
				a.draw_arc(q, 30.0, 0, TAU, 28, Color("#8fe08f", 0.75 if not j["chay"] else 0.25), 1.5)
				_ve("kieu", Vector2(q) + Vector2(0, 6 + sin(t * 8.0 + q.y)))
		"tran":
			var o: Vector2 = j["lan"]
			var trong: bool = h().distance_to(o) < VONG
			a.draw_circle(o, VONG, Color(0.5, 1, 0.5, 0.10) if trong else Color(1, 0.5, 0.3, 0.10))
			a.draw_arc(o, VONG, 0, TAU, 44, Color("#8fe08f") if trong else Color("#ff9a7a"), 2.0)
		"thap":
			if j["nuoc"] > 0.0:
				var y: float = a.ROOM.position.y - 34.0
				a.draw_rect(Rect2(a.ROOM.position.x - 14.0, y, a.ROOM.size.x + 28.0, a.ROOM.size.y + 48.0), Color(0.25, 0.6, 0.9, 0.26 * minf(1.0, j["nuoc"])))
				for i in 16:
					var q: Vector2 = a.ROOM.position + Vector2(fposmod(i * 89.0 + t * 26.0, a.ROOM.size.x), fposmod(i * 53.0, a.ROOM.size.y))
					a.draw_line(q, q + Vector2(14, 0), Color(0.85, 0.97, 1.0, 0.5), 1.5)

func ve_bao(f: Dictionary) -> void:
	var p: Vector2 = f["pos"]
	var bao: bool = f["state"] == "bao"
	if not bao and f["state"] != "danh":
		return
	match String(f["move"]):
		"chuong":
			var r := 24.0 + 10.0 * sin(a.clock * 20.0) if bao else song_chuong(f)
			var g: float = f["ho"]
			a.draw_arc(p, r, g + 0.5, g + TAU - 0.5, 56, Color(1, 0.8, 0.2, 0.9), 7.0 if not bao else 3.0)
			for s in [-0.5, 0.5]:
				a.draw_line(p + Vector2.from_angle(g + s) * 34.0, p + Vector2.from_angle(g + s) * 150.0, Color(0.5, 1, 0.5, 0.5), 1.5)
		"tuong":
			for s in [0.0, PI]:
				var d := Vector2.from_angle(goc_tuong(f) + s)
				a.draw_line(p, p + d * 420.0, Color(1, 0.3, 0.15, 0.35) if bao else Color(1, 0.75, 0.3, 0.75), 5.0 if bao else 22.0)
				if not bao:
					a.draw_line(p, p + d * 420.0, Color(1, 1, 0.8, 0.9), 7.0)
			if bao:
				a.draw_arc(p, 60.0, f["goc"], f["goc"] + f["quay"] * 1.2, 20, Color("#ffe9a8"), 3.0)
		"gach":
			for i in f["cot"]:
				var w: float = a.ROOM.size.x / 6.0
				a.draw_rect(Rect2(cot_x(i) - w / 2.0 + 2.0, a.ROOM.position.y, w - 4.0, a.ROOM.size.y), Color(1, 0.2, 0.1, 0.16 + 0.16 * (1.35 - f["t"]) if bao else 0.55))
		"bat":
			var q: Vector2 = f["dich"]
			a.draw_circle(q, 32.0, Color(1, 0.8, 0.1, 0.25 if f["t"] > 0.45 else 0.42))
			a.draw_arc(q, 32.0, 0, TAU, 36, Color("#ffe14d") if f["t"] > 0.45 else Color("#ff5a3a"), 2.5)

func _bat_vang(p: Vector2) -> void:
	var ps := PackedVector2Array()
	for i in 13:
		ps.append(p + Vector2(cos(PI + PI * i / 12.0) * 24.0, sin(PI + PI * i / 12.0) * 22.0))
	a.draw_colored_polygon(ps, Color("#e8b030"))
	a.draw_rect(Rect2(p + Vector2(-26, -2), Vector2(52, 5)), Color("#ffe14d"))
	a.draw_line(p + Vector2(-13, -9), p + Vector2(-7, -16), Color("#fff4c0"), 3.0)

func ve_tren() -> void:
	var j: Dictionary = a.job
	var t: float = a.clock
	match String(j.get("kind", "")):
		"qua":
			for i in j["duoi"]:
				_ve("othuoc", cho_duoi(i) + Vector2(0, -6 + sin(t * 8.0 + i) * 3.0), int(t * 8.0 + i) % 2)
		"thanh":
			var o: Vector2 = j["pos"]
			var di: bool = j["i"] < 4 and o.distance_to(j["doan"][j["i"]]) > 3.0
			a.game.art.draw(a, "manhkh", o + Vector2(0, 14), int(t * 6.0) if di else 0, 1 if di else 2)
			a.draw_rect(Rect2(o + Vector2(-18, -30), Vector2(36, 5)), Color("#1d1a26"))
			a.draw_rect(Rect2(o + Vector2(-17, -29), Vector2(34.0 * clampf(j["hp"] / j["max"], 0.0, 1.0), 3)), Color("#9fc4e8"))
			if j["khoc"] > 0.0:
				a.draw_arc(o, 20.0, -PI / 2, -PI / 2 + TAU * j["khoc"], 28, Color("#ffe9a8"), 3.0)
		"cotien":
			for c in j["hac"]:
				_ve("hac7", Vector2(c["pos"]) + Vector2(0, 8), int(t * 3.0) % 2 if c["nghi"] <= 0.0 else 0, c["s"] < 0.0)
			if j["hai"] > 0.0:
				a.draw_arc(h(), 18.0, -PI / 2, -PI / 2 + TAU * j["hai"], 28, Color("#8fe08f"), 3.0)
		"dotrang":
			for n in j["not"]:
				var q: Vector2 = Vector2(n["pos"]) + Vector2(0, sin(t * 6.0 + n["k"] * 2.0) * 4.0)
				var c := Color("#c8d8ff", minf(1.0, n["t"]))
				a.draw_circle(q, 3.2, c)
				a.draw_line(q + Vector2(3, 0), q + Vector2(3, -10), c, 1.5)
				a.draw_line(q + Vector2(3, -10), q + Vector2(8, -7), c, 1.5)
			var c2 := h() + Vector2(0, -24)
			a.draw_circle(c2, 5.0, Color("#8fe0c0"))
			a.draw_rect(Rect2(c2 + Vector2(-5, -5), Vector2(10, 4)), Color("#d8fff0"))
			for i in j["nut"]:
				a.draw_line(c2 + Vector2(-3 + i * 2, -3), c2 + Vector2(-2 + i * 2, 4), Color("#2a4a44"), 1.0)
		"kieu":
			a.draw_rect(Rect2(h() + Vector2(-5, -29), Vector2(10, 7)), Color("#fff4d8"))
			a.draw_rect(Rect2(h() + Vector2(-1, -27), Vector2(3, 3)), Color("#d8402a"))
		"tran":
			a.game.art.draw(a, "moclan", Vector2(j["lan"]) + Vector2(0, 14), int(t * 6.0), 1, j["toi"].x < j["lan"].x)
		"thap":
			for q in j["tieu"]:
				a.game.art.draw(a, "chutieu", Vector2(q["pos"]) + Vector2(0, 14), int(t * 6.0) if q["nghi"] <= 0.0 else 0, 1, q["toi"].x < q["pos"].x)
			for f in a.foes:
				if f["state"] in ["bao", "danh"] and f["move"] == "bat":
					_bat_vang(Vector2(f["dich"]) + Vector2(0, 10.0 - (90.0 * clampf(f["t"] / 0.45, 0.0, 1.0) if f["state"] == "bao" else 0.0)))
			if j["kinh"] > 0.0 and not a.foes.is_empty():
				var p: Vector2 = a.foes[0]["pos"]
				for i in 12:
					var g: float = t * 1.2 + i * TAU / 12.0
					a.draw_rect(Rect2(p + Vector2(cos(g) * 46.0, -44.0 + sin(g) * 12.0 + (i % 3) * 22.0), Vector2(5, 8)), Color("#ffe14d", 0.9))
