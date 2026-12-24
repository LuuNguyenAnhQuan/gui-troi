extends RefCounted
# Chuong 8: sau viec rieng cua Nui Yeu Ma va boss Hoa Bi.
# a = arena. Moi viec la mot "kind", cung cach goi nhu viec7.gd.

const VIEC := ["domo", "soibong", "ganhcui", "batde", "nien", "guong", "hoabi"]
const SANG := 92.0              # vung sang day dau cua den long
const TRANG := 4.6              # trang to
const MAY := 1.7                # may che
const LUOT := [1, 2, 2, 1]      # so quy tron trong tung luot thi
const TEN_DOAN := ["Đoạn một: NGƯỜI ĐẸP", "Đoạn hai: BA TỜ DA, một con thật", "Đoạn ba: MẶT NGƯỜI QUEN"]
var a
var mau_cu := 0.0

func co() -> bool:
	return String(a.job.get("kind", "")) in VIEC

func h() -> Vector2:
	return a.hero["pos"]

func noi(p: Vector2, s: String, c: String, t := 1.2, k := 11) -> void:
	a.pop(p, s, Color(c), t, k)

func giua(s: String, c: String, t := 2.2, k := 12, y := 200.0) -> void:
	noi(a.game.cam + Vector2(240, y), s, c, t, k)

func bat() -> void:
	var j: Dictionary = a.job
	mau_cu = a.stats.get("taken", 0.0)
	match String(j.get("kind", "")):
		"domo": j.merge({"pos": h() + Vector2(24, 0), "i": 0, "sang": SANG, "lanh": 0.0, "den": j["tru"].map(func(_q: Vector2) -> bool: return false), "thap": 0.0, "quat": 1.5, "di": false})
		"soibong":
			j.merge({"luot": 0, "bat": 0, "need": 6, "sai": 0, "trang": true, "t": TRANG, "cho": 0.0, "ts": []})
			_xep_thi()
		"ganhcui": j.merge({"done": 0, "need": 5, "da": [], "de": 1.2, "roi": "Rơi mất bó củi! Quay lại ôm bó khác."})
		"batde": j.merge({"done": 0, "need": 3, "dau": 0, "pos": _cho_trong(110.0), "nghi": 1.0, "z": 0.0, "tu": Vector2.ZERO, "chem": 0.0, "moi": 0.0})
		"nien": j.merge({"so": 0, "need": 5, "pos": Vector2(j["mid"]) + Vector2(150, -20), "st": "di", "t": 1.2, "dir": Vector2.LEFT, "dan": j["cua"].map(func(_q: Vector2) -> float: return 0.0), "trung": false})
		"guong": j.merge({"mo": j["guong"].map(func(_q: Vector2) -> float: return 0.0), "nghi": j["guong"].map(func(_q: Vector2) -> float: return 0.0), "pos": Vector2(j["mid"]) + Vector2(0, -70), "choang": 1.5, "lo": 0.0})
		"hoabi": j.merge({"mat": 0.0, "mat_t": 1.0, "phan_t": 0.6, "phan": 0.0, "lot": 0.0, "nhac": 0.0})

func trung_don() -> bool:        # Khoi vua mat mau nhip nay
	var x: float = a.stats.get("taken", 0.0)
	var r: bool = x > mau_cu
	mau_cu = x
	return r

func _o(p: Vector2) -> Vector2:          # o trong gan nhat trong san
	return a.grid.get_point_position(a._cell(p.clamp(a.ROOM.position + Vector2(20, 20), a.ROOM.end - Vector2(20, 20))))

func _cho_trong(xa := 0.0) -> Vector2:
	for i in 40:
		var p := Vector2(randf_range(a.ROOM.position.x + 30, a.ROOM.end.x - 30), randf_range(a.ROOM.position.y + 30, a.ROOM.end.y - 24))
		if p.distance_to(h()) >= xa and not a.game.blocked(p) and a.can_reach(p):
			return p
	return _o(a.ROOM.get_center())

func step(dt: float) -> void:
	match String(a.job["kind"]):
		"domo": _domo(dt)
		"soibong": _soibong(dt)
		"ganhcui": _ganhcui(dt)
		"batde": _batde(dt)
		"nien": _nien(dt)
		"guong": _guong(dt)
		"hoabi": _hoabi(dt)

# sat thuong co doi theo luat cua viec khong; -1 = don nay khong tinh
func nhan(f: Dictionary) -> float:
	var j: Dictionary = a.job
	match String(j.get("kind", "")):
		"domo": return 1.5 if Vector2(f["pos"]).distance_to(j["pos"]) < j["sang"] else 0.5
		"hoabi":
			if f["kind"] == "hoabi2":
				if a.in_ally:            # ban dong hanh khong lam vo to da
					return -1.0
				a.foes.erase(f)
				a.stats["nham"] = a.stats.get("nham", 0) + 1
				a.zones.append({"pos": f["pos"], "r": 30.0, "t": 0.45, "max": 0.45, "dmg": 11.0, "col": Color("#2a2438"), "after": 0.4, "de": "hoabi"})
				noi(Vector2(f["pos"]) + Vector2(0, -34), "Chỉ là tờ giấy! Mực bắn, tránh ra!", "#ff9a7a", 1.3, 11)
				return -1.0
			if f["kind"] != "hoabi":
				return 1.0
			if j["mat"] > 0.0:
				if not a.in_ally and a.clock > j["nhac"]:
					j["nhac"] = a.clock + 1.3
					a.hero["hp"] = maxf(1.0, a.hero["hp"] - 5.0)
					a.hero["flash"] = 0.1
					a.stats["nham_ba"] = a.stats.get("nham_ba", 0) + 1
					noi(Vector2(f["pos"]) + Vector2(0, -44), "“Cháu đánh bà à?” Đánh TẤM DA kìa!", "#ff9a7a", 1.3, 11)
				return -1.0
			return 1.6 if j["lot"] > 0.0 else 1.0
	return 1.0

# ---------- cam hu cot theo den long ----------
func _domo(dt: float) -> void:
	var j: Dictionary = a.job
	var p: Vector2 = j["pos"]
	j["sang"] = maxf(38.0, j["sang"] - 6.5 * dt)
	var trong: bool = h().distance_to(p) < j["sang"]
	var tat := -1                    # tru den chua thap nam ngay tren duong
	for k in j["tru"].size():
		if not j["den"][k] and p.distance_to(j["tru"][k]) < 64.0:
			tat = k
	j["di"] = false
	if tat < 0 and h().distance_to(p) < j["sang"] + 6.0:
		j["di"] = true
		j["pos"] = p.move_toward(j["lo"][j["i"]], 42.0 * dt)
		if Vector2(j["pos"]).distance_to(j["lo"][j["i"]]) < 2.0:
			j["i"] += 1
			if j["i"] >= j["lo"].size():
				a._end(true)
				return
	if tat >= 0 and h().distance_to(j["tru"][tat]) < 30.0:
		j["thap"] += dt / 1.1
		if j["thap"] >= 1.0:
			j["thap"] = 0.0
			j["den"][tat] = true
			j["sang"] = SANG
			j["lanh"] = maxf(0.0, j["lanh"] - 40.0)
			a._sig("n_hoa", j["tru"][tat], 60.0, 0.8)
			a.game.sfx("goi")
			noi(Vector2(j["tru"][tat]) + Vector2(0, -44), "Đèn đá sáng! Rễ co lại rồi. (%d/%d)" % [j["den"].count(true), j["den"].size()], "#ffe9a8", 1.8, 12)
	else:
		j["thap"] = maxf(0.0, j["thap"] - dt)
	if trong:
		j["lanh"] = maxf(0.0, j["lanh"] - 14.0 * dt)
	else:
		j["lanh"] += 13.0 * dt
		j["quat"] -= dt
		if j["quat"] <= 0.0:
			j["quat"] = 1.7
			a.zones.append({"pos": h(), "r": 20.0, "t": 0.7, "max": 0.7, "dmg": 8.0, "col": Color("#4a3a44"), "after": 0.3, "de": "remo"})
		if j["lanh"] >= 100.0:
			noi(h() + Vector2(0, -36), "Rễ cây lôi cả hũ cốt vào đất!", "#ff9a7a", 1.8, 12)
			a._end(false)
			return
	a._them("remo", 2, 4.2, dt)
	for f in a.foes.duplicate():
		if Vector2(f["pos"]).distance_to(p) < j["sang"]:
			f["cham"] = 0.2
		if absf(f["pos"].x - h().x) > 280.0:
			a.foes.erase(f)

# ---------- tim nguoi khong co bong ----------
func _xep_thi() -> void:
	var j: Dictionary = a.job
	var quy := range(8)
	quy.shuffle()
	quy = quy.slice(0, LUOT[j["luot"]])
	j["ts"] = []
	for i in 8:
		var o := Vector2(j["mid"]) + Vector2(-150.0 + 100.0 * (i % 4), -38.0 + 84.0 * int(i / 4.0))
		j["ts"].append({"pos": o, "o": o, "toi": o, "nghi": randf_range(0.2, 1.6), "quy": i in quy, "so": 0.0})

func _soibong(dt: float) -> void:
	var j: Dictionary = a.job
	j["cho"] = maxf(0.0, j["cho"] - dt)
	j["t"] -= dt
	if j["t"] <= 0.0:
		j["trang"] = not j["trang"]
		j["t"] = TRANG if j["trang"] else MAY
	for t in j["ts"]:
		t["so"] = maxf(0.0, t["so"] - dt)
		if t["nghi"] > 0.0:
			t["nghi"] -= dt
			continue
		t["pos"] = Vector2(t["pos"]).move_toward(t["toi"], 24.0 * dt)
		if Vector2(t["pos"]).distance_to(t["toi"]) < 2.0:
			t["toi"] = Vector2(t["o"]) + Vector2(randf_range(-34, 34), randf_range(-24, 24))
			t["nghi"] = randf_range(0.6, 1.8)
	if a.hero["state"] == "chem" and j["cho"] <= 0.0:
		var b := {}
		for t in j["ts"]:
			var v: Vector2 = Vector2(t["pos"]) - h()
			if v.length() < 30.0 and (v.length() < 10.0 or Vector2(a.hero["dir"]).dot(v.normalized()) > 0.3) and (b.is_empty() or v.length() < h().distance_to(b["pos"])):
				b = t
		var gan: bool = a.foes.any(func(f: Dictionary) -> bool: return h().distance_to(f["pos"]) < 46.0)
		if not b.is_empty() and (b["quy"] or not gan):       # dang danh quy ma quet trung nguoi thi khong tinh
			j["cho"] = 0.7
			if b["quy"]:
				j["ts"].erase(b)
				a._spawn("quytrao", b["pos"])
				a.foes[-1]["thi"] = true
				a.shake = 0.15
				a.game.sfx("trung")
				noi(Vector2(b["pos"]) + Vector2(0, -30), "Không có bóng! Quỷ lộ mặt!", "#8fe08f", 1.4, 12)
			else:
				j["sai"] += 1
				b["so"] = 1.4
				a.game.sfx("dau")
				noi(Vector2(b["pos"]) + Vector2(0, -30), ["Oan quá! Tôi thi thật mà!", "Bóng tôi đây này!", "Ông chấm thi ơi, cứu!", "Thi mười năm, ăn đòn một gậy…"][j["sai"] - 1] + " (%d/4)" % j["sai"], "#ff9a7a", 1.6, 11)
				if j["sai"] >= 4:
					a._end(false)
					return
	var con: int = j["ts"].filter(func(t: Dictionary) -> bool: return t["quy"]).size()
	var ra := 0
	for i in j["luot"] + 1:
		ra += LUOT[i]
	j["bat"] = ra - con - a.foes.filter(func(f: Dictionary) -> bool: return f.has("thi")).size()
	if con == 0 and a.foes.is_empty():
		if j["luot"] + 1 >= LUOT.size():
			a._end(true)
			return
		j["luot"] += 1
		_xep_thi()
		giua("Đổi chỗ ngồi! Còn quỷ trà trộn.", "#ffe9a8", 1.5, 13, 110.0)

# ---------- ganh cui len doc ----------
func _ganhcui(dt: float) -> void:
	var j: Dictionary = a.job
	if not a.carrying and h().distance_to(j["a"]) < 20.0:
		a.carrying = true
		noi(h() + Vector2(0, -28), "Lên vai! Nhìn khúc gỗ mà tránh.", "#ffe9a8", 1.1, 10)
	elif a.carrying and h().distance_to(j["b"]) < 22.0:
		a.carrying = false
		j["done"] += 1
		a._sig("n_moc", j["b"], 34.0, 0.6)
		a.game.sfx("goi")
		noi(h() + Vector2(0, -34), ["Một gánh. “Bao giờ thì học xuyên tường?”", "Hai gánh. “Mai học được chưa thầy?”", "Ba gánh. Anh ta thôi hỏi.", "Bốn gánh. Vai hết đau rồi.", "Năm gánh. Đủ!"][j["done"] - 1], "#8fe08f", 1.9, 11)
		if j["done"] >= j["need"]:
			a._end(true)
			return
	j["de"] -= dt
	if j["de"] <= 0.0:
		j["de"] = maxf(0.62, 1.25 - 0.13 * j["done"])
		var x: float = clampf(h().x + randf_range(-40, 40), a.ROOM.position.x + 24, a.ROOM.end.x - 24) if randf() < 0.45 else randf_range(a.ROOM.position.x + 24, a.ROOM.end.x - 24)
		j["da"].append({"pos": Vector2(x, a.ROOM.position.y + 6.0), "bao": 0.65, "v": 104.0 + 9.0 * j["done"]})
	for d in j["da"].duplicate():
		if d["bao"] > 0.0:
			d["bao"] -= dt
			continue
		d["pos"].y += d["v"] * dt
		if absf(h().x - d["pos"].x) < 19.0 and absf(h().y - d["pos"].y) < 11.0:
			a.hit_hero(9.0, Vector2(0, 1), "")
		if d["pos"].y > a.ROOM.end.y + 10.0:
			j["da"].erase(d)

# ---------- bat de ----------
func _nhay(tu: Vector2, xa: float) -> void:
	var j: Dictionary = a.job
	var p: Vector2 = j["pos"]
	var v := (p - tu).normalized() if p.distance_to(tu) > 1.0 else Vector2.RIGHT
	var b := p
	for i in 9:                          # thu lech dan, toi khi co cho dap
		var q: Vector2 = (p + v.rotated((i + 1) / 2 * 0.35 * (1.0 if i % 2 else -1.0)) * xa).clamp(a.ROOM.position + Vector2(16, 16), a.ROOM.end - Vector2(16, 16))
		if not a.game.blocked(q) and a.can_reach(q) and q.distance_to(tu) > b.distance_to(tu):
			b = q
		if b.distance_to(p) > xa * 0.7:
			break
	j["tu"] = p
	j["pos"] = b
	j["z"] = 0.3
	j["nghi"] = maxf(0.66, 0.8 - 0.07 * j["done"])

func _de_dau(s: String) -> bool:
	var j: Dictionary = a.job
	j["dau"] += 1
	a.game.sfx("dau")
	noi(Vector2(j["pos"]) + Vector2(0, -24), "%s (%d/4)" % [s, j["dau"]], "#ff9a7a", 1.5, 11)
	if j["dau"] >= 4:
		a._end(false)
		return true
	return false

func _batde(dt: float) -> void:
	var j: Dictionary = a.job
	j["nghi"] = maxf(0.0, j["nghi"] - dt)
	j["z"] = maxf(0.0, j["z"] - dt)
	j["chem"] = maxf(0.0, j["chem"] - dt)
	j["moi"] = maxf(0.0, j["moi"] - dt)
	a._them("gachoi", 1 + int(j["done"] > 0), 5.0, dt)
	if j["z"] > 0.0:
		return
	var d := h().distance_to(j["pos"])
	if a.hero["state"] == "chem" and j["chem"] <= 0.0 and d < 34.0 and a._nearest(h(), 44.0).is_empty():
		j["chem"] = 1.0
		if _de_dau("Đừng đánh! Nó bé bằng đốt tay thôi."):
			return
		_nhay(h(), 90.0)
		return
	if d < 15.0 and j["moi"] <= 0.0 and a.hero["state"] != "ne":
		j["done"] += 1
		a._sig("n_moc", j["pos"], 24.0, 0.5)
		a.game.sfx("goi")
		if j["done"] >= j["need"]:
			noi(h() + Vector2(0, -32), "Nó tự bò vào lòng bàn tay.", "#8fe08f", 1.8, 12)
			a._end(true)
			return
		noi(h() + Vector2(0, -32), ["Được rồi! …Ơ, chui qua kẽ tay mất!", "Lần này nằm im được một lúc, rồi lại nhảy."][j["done"] - 1] + " (%d/3)" % j["done"], "#8fe08f", 1.8, 11)
		j["moi"] = 1.0
		_nhay(h(), 110.0)
		return
	if a.hero["state"] == "ne" and d < 80.0 and j["nghi"] < 0.9:      # vo thang thi no nhay xa
		_nhay(h(), 95.0)
	elif d < 46.0 and j["nghi"] <= 0.0:
		_nhay(h(), 62.0)
	for f in a.foes:                     # ga chi nham con de
		if f["stun"] > 0.0 or f.get("khung", 0.0) > 0.0:
			continue
		if h().distance_to(f["pos"]) > 60.0 and f["state"] in ["rest", "duoi"]:
			f["pos"] = a.slide(f["pos"], (Vector2(j["pos"]) - Vector2(f["pos"])).normalized() * 42.0 * dt)
		if Vector2(f["pos"]).distance_to(j["pos"]) < 18.0:
			f["stun"] = 1.4
			if _de_dau("Gà mổ trúng con dế!"):
				return
			_nhay(f["pos"], 80.0)
			return

# ---------- duoi con Nien ----------
func _nien(dt: float) -> void:
	var j: Dictionary = a.job
	for i in j["cua"].size():
		if j["dan"][i] < 1.0 and h().distance_to(j["cua"][i]) < 24.0:
			j["dan"][i] = minf(1.0, j["dan"][i] + dt / 0.8)
			if j["dan"][i] >= 1.0:
				a.game.sfx("goi")
				noi(Vector2(j["cua"][i]) + Vector2(0, -50), "Đã dán giấy đỏ, treo pháo!", "#ff8a6a", 1.2, 11)
	j["t"] -= dt
	var p: Vector2 = j["pos"]
	match String(j["st"]):
		"di":
			var v := h() - p
			if v.length() > 40.0:
				j["pos"] = a.slide(p, v.normalized() * (50.0 + 5.0 * j["so"]) * dt)
			if absf(v.x) > 2.0:
				j["dir"] = v.normalized()
			if j["t"] <= 0.0:
				j["st"] = "bao"
				j["t"] = 0.85
				j["dir"] = v.normalized()
		"bao":
			if j["t"] > 0.35:
				j["dir"] = (h() - p).normalized()
			elif j["t"] <= 0.0:
				j["st"] = "lao"
				j["t"] = 0.95
				j["trung"] = false
				a.game.sfx("vung")
		"lao":
			j["pos"] = (p + Vector2(j["dir"]) * 235.0 * dt).clamp(a.ROOM.position + Vector2(20, 16), a.ROOM.end - Vector2(20, 14))
			if not j["trung"] and h().distance_to(j["pos"]) < 24.0:
				j["trung"] = true
				a.hit_hero(14.0, j["dir"], "")
			for i in j["cua"].size():
				if j["dan"][i] >= 1.0 and Vector2(j["pos"]).distance_to(j["cua"][i]) < 40.0:
					j["dan"][i] = 0.0
					j["so"] += 1
					j["st"] = "so"
					j["t"] = 2.0
					a.shake = 0.4
					a._sig("n_hoa", j["cua"][i], 70.0, 0.9)
					a._fx("vong", j["cua"][i], 60.0, 0.5, {"col": Color("#ff5a3a")})
					a.game.sfx("dau")
					noi(Vector2(j["cua"][i]) + Vector2(0, -56), ["ĐÙNG! Con Niên giật mình.", "ĐOÀNG! Nó cụp tai.", "ĐÙNG ĐOÀNG! Nó lùi rồi!", "Cả làng gõ nồi: ĐÙNG! ĐÙNG!", "Con Niên quắp đuôi chạy!"][j["so"] - 1] + " (%d/5)" % j["so"], "#ffd86a", 1.9, 12)
					if j["so"] >= j["need"]:
						a._end(true)
						return
					break
			if j["st"] == "lao" and j["t"] <= 0.0:
				j["st"] = "di"
				j["t"] = randf_range(1.2, 1.9)
		"so":
			var v := p - h()
			if v.length() < 150.0:
				j["pos"] = a.slide(p, v.normalized() * 60.0 * dt)
			if j["t"] <= 0.0:
				j["st"] = "di"
				j["t"] = 1.4
	j["pos"] = Vector2(j["pos"]).clamp(a.ROOM.position + Vector2(20, 16), a.ROOM.end - Vector2(20, 14))

# ---------- bon tam guong ----------
func _guong(dt: float) -> void:
	var j: Dictionary = a.job
	var n: int = j["mo"].filter(func(x: float) -> bool: return x >= 1.0).size()      # dem truoc: mo theo thu tu nao cung phai du
	for i in j["guong"].size():
		j["nghi"][i] = maxf(0.0, j["nghi"][i] - dt)
		if j["mo"][i] >= 1.0:
			continue
		elif h().distance_to(j["guong"][i]) < 26.0:
			j["mo"][i] += dt / 1.3
			if j["mo"][i] >= 1.0:
				n += 1
				a._sig("n_kim", j["guong"][i], 50.0, 0.8)
				a.game.sfx("goi")
				noi(Vector2(j["guong"][i]) + Vector2(0, -48), ["Gương sáng! Trong gương nàng không có mặt.", "Trong gương, tay nàng cầm bút.", "Trong gương, mép da bong ra.", "Bốn gương cùng sáng!"][n - 1], "#e8f6ff", 2.0, 11)
				if n >= 4:
					a._end(true)
					return
		else:
			j["mo"][i] = maxf(0.0, j["mo"][i] - dt * 0.4)
	j["lo"] = maxf(0.0, j["lo"] - dt)
	j["choang"] = maxf(0.0, j["choang"] - dt)
	if j["choang"] <= 0.0:
		var v: Vector2 = h() - Vector2(j["pos"])
		j["pos"] = a.slide(j["pos"], v.normalized() * (52.0 + 7.0 * n) * dt)
		if v.length() < 17.0:
			j["choang"] = 1.6
			a.hit_hero(13.0, v, "hoabi")
			noi(Vector2(j["pos"]) + Vector2(0, -34), ["“Công tử đi đâu mà vội?”", "“Tay cậu ấm thật.”", "“Đứng yên cho thiếp vẽ.”"].pick_random(), "#ffb0c8", 1.5, 11)
	for i in j["guong"].size():
		if j["mo"][i] >= 1.0 and j["nghi"][i] <= 0.0 and Vector2(j["pos"]).distance_to(j["guong"][i]) < 44.0:
			j["nghi"][i] = 6.0
			j["choang"] = 2.4
			j["lo"] = 2.4
			a.game.sfx("trung")
			noi(Vector2(j["pos"]) + Vector2(0, -34), "Gương soi trúng! Nàng che mặt lại.", "#8fe08f", 1.4, 11)
	a._them("damuc", 1, 5.5, dt)

# ---------- boss Hoa Bi ----------
func lot_mat() -> void:                  # Vuong Sinh duoc goi
	if String(a.job.get("kind", "")) != "hoabi":
		return
	a.stats["lot"] = a.stats.get("lot", 0) + 1
	var j: Dictionary = a.job
	if j["mat"] > 0.0 or j["phan"] > 0.0:      # dung luc no dang doi lot thi an to
		_rach("Vẩy mực! Mặt vẽ trôi tuột: tám giây đánh đau hơn!", 8.0)
	else:
		j["lot"] = maxf(j["lot"], 4.0)
		giua("Mực làm nhòe phấn. Đợi nó ĐỘI LỐT hẵng gọi!", "#9fe8ff", 2.0, 11)

func _boss() -> Dictionary:
	for f in a.foes:
		if f["kind"] == "hoabi":
			return f
	return {}

func _don_gia() -> void:                 # xoa to da, tam da dang bay
	for f in a.foes.duplicate():
		if f["kind"] in ["hoabi2", "tamda"]:
			a.foes.erase(f)

func _rach(s: String, lau: float) -> void:
	var j: Dictionary = a.job
	var f := _boss()
	if f.is_empty() or f.has("quy"):
		return
	_don_gia()
	j["mat"] = 0.0
	j["phan"] = 0.0
	j["mat_t"] = 9.0
	j["phan_t"] = 12.0
	j["lot"] = lau
	f["hinh"] = "hoabi"
	f["state"] = "rest"
	f["t"] = 1.0
	f["stun"] = 2.6
	a.shake = 0.3
	a._sig("n_thuy", f["pos"], 60.0, 0.8)
	a.game.sfx("trung")
	giua(s, "#9fe8ff")

func _hoabi(dt: float) -> void:
	var j: Dictionary = a.job
	var f := _boss()
	j["lot"] = maxf(0.0, j["lot"] - dt)
	if f.is_empty() or f.has("quy"):
		return
	if j["mat"] > 0.0:
		j["mat"] -= dt
		if not a.foes.any(func(x: Dictionary) -> bool: return x["kind"] == "tamda"):
			_rach("Tấm da rách! Mặt bà tan như khói. Đánh đi!", 5.0)
		elif j["mat"] <= 0.0:
			_don_gia()
			f["hinh"] = "hoabi"
			j["mat_t"] = 8.0
	elif j["phan"] > 0.0:
		j["phan"] -= dt
		if j["phan"] <= 0.0 or not a.foes.any(func(x: Dictionary) -> bool: return x["kind"] == "hoabi2"):
			j["phan"] = 0.0
			j["phan_t"] = 9.0
			_don_gia()
	elif f["stun"] <= 0.0 and f["state"] == "rest":
		if f["phase"] >= 3:
			j["mat_t"] -= dt
			if j["mat_t"] <= 0.0:
				_deo_mat(f)
				return
		if f["phase"] >= 2:
			j["phan_t"] -= dt
			if j["phan_t"] <= 0.0:
				_phan_than(f)

func _phan_than(f: Dictionary) -> void:
	var j: Dictionary = a.job
	j["phan"] = 9.0
	var g := randf() * TAU
	var c: Vector2 = a.ROOM.get_center() + Vector2(0, 14)
	for i in 3:
		var p := _o(c + Vector2.from_angle(g + TAU * i / 3.0) * Vector2(130, 62))
		if i == 0:
			f["pos"] = p
		else:
			a._spawn("hoabi2", p)
			a.foes[-1].merge({"hinh": "hoabi", "t": randf_range(0.8, 1.6)}, true)
	f["t"] = 1.2
	a._sig("n_thuy", c, 80.0, 0.7)
	giua("Ba người giống hệt! Con thật KHÔNG CÓ BÓNG.", "#ffb0c8", 2.4, 13)

func _deo_mat(f: Dictionary) -> void:
	var j: Dictionary = a.job
	j["mat"] = 11.0
	f["hinh"] = "ba"
	f["state"] = "rest"
	f["t"] = 1.4
	a._spawn("tamda", _o(Vector2(f["pos"]) + Vector2(90.0 if f["pos"].x < a.ROOM.get_center().x else -90.0, 20)))
	a.foes[-1].merge({"hp": 420.0, "max": 420.0, "goc": randf() * TAU}, true)
	var n: int = a.stats.get("deo", 0)
	a.stats["deo"] = n + 1
	giua(["“Về đi cháu. Đừng đi nữa.”", "“Bà kể nửa chuyện cho nghe.”", "“Ngoài kia lạnh lắm. Vào đây với bà.”"][n % 3], "#ffe9a8", 2.6, 14, 180.0)
	noi(a.game.cam + Vector2(240, 204), "Đừng đánh người mặt quen. Đánh TẤM DA đang bay!", "#ff9a7a", 2.6, 11)

func boss(f: Dictionary, dt: float) -> void:
	var j: Dictionary = a.job
	var p: Vector2 = f["pos"]
	var to := h() - p
	if f["kind"] == "tamda":             # tam da: luon vong quanh san, khong danh
		f["goc"] += dt * 0.8
		var q: Vector2 = a.ROOM.get_center() + Vector2(cos(f["goc"]) * 150.0, 8.0 + sin(f["goc"] * 2.0) * 60.0)
		f["pos"] = p.move_toward(q, 58.0 * dt)
		return
	if j["mat"] > 0.0 and f["kind"] == "hoabi":      # mang mat ba: di cham toi om
		f["dir"] = to.normalized()
		f["state"] = "rest"
		if f["t"] > 0.0:
			return
		f["pos"] = a.slide(p, to.normalized() * 46.0 * dt)
		if to.length() < 24.0:
			f["t"] = 1.6
			a.hit_hero(f["dmg"], to, "hoabi")
			noi(h() + Vector2(0, -36), "Vòng tay lạnh ngắt!", "#c9b8ff", 1.2, 11)
		return
	match String(f["state"]):
		"rest", "duoi":
			f["dir"] = to.normalized()
			if to.length() > 110.0:
				f["pos"] = a.slide(p, to.normalized() * f["spd"] * dt)
			if f["t"] > 0.0:
				return
			f["n"] += 1
			var ds: Array = ["toc", "kim", "lua"] + (["muc"] if f["phase"] >= 2 else [])
			f["move"] = "kim" if f["kind"] == "hoabi2" or j["phan"] > 0.0 else ds[(f["n"] - 1) % ds.size()]
			f["state"] = "bao"
			f["did"] = false
			f["t"] = {"toc": 0.85, "kim": 0.7, "lua": 0.8, "muc": 0.6}[f["move"]]
			if f["move"] == "lua":
				f["dich"] = a.slide(p, to.limit_length(170.0) * 1.15)
		"bao":
			if f["move"] in ["toc", "kim"] and f["t"] > 0.3:
				f["dir"] = to.normalized()
			if f["t"] > 0.0:
				return
			f["state"] = "danh"
			f["t"] = {"toc": 0.35, "kim": 0.3, "lua": 0.45, "muc": 0.3}[f["move"]]
			a.game.sfx("vung")
			if f["move"] == "kim":
				var so := 3 if f["kind"] == "hoabi2" else (5 if f["phase"] < 3 else 7)
				for i in so:
					a.shots.append({"pos": p, "v": Vector2(f["dir"]).rotated((i - (so - 1) / 2.0) * 0.24) * 135.0, "dmg": roundf(f["dmg"] * 0.7), "t": 1.8, "de": "hoabi"})
			elif f["move"] == "muc":
				for i in 5 + f["phase"]:
					var q := h() if i == 0 else _cho_trong()
					var t: float = 0.9 + i * 0.1
					a.zones.append({"pos": q, "r": 22.0, "t": t, "max": t, "dmg": f["dmg"] * 0.8, "col": Color("#2a2438"), "after": 0.5, "de": "hoabi"})
		"danh":
			if f["move"] == "toc" and not f["did"] and to.length() < 122.0 and absf(Vector2(f["dir"]).angle_to(to)) < 0.5:
				f["did"] = true
				a.hit_hero(f["dmg"], to, "hoabi")
			elif f["move"] == "lua":
				var q: Vector2 = p.move_toward(f["dich"], 420.0 * dt)
				f["pos"] = a.slide(p, q - p)
				if not f["did"] and to.length() < 24.0:
					f["did"] = true
					a.hit_hero(f["dmg"], to, "hoabi")
			if f["t"] <= 0.0:
				f["state"] = "rest"
				f["t"] = ([1.4, 1.2, 1.05][f["phase"] - 1] if f["kind"] == "hoabi" else 1.7)

func pha(f: Dictionary) -> void:
	if f["kind"] != "hoabi":
		return
	var n: int = 1 + clampi(int((1.0 - f["hp"] / f["max"]) * 3.0), 0, 2)
	if n <= f["phase"]:
		return
	f["phase"] = n
	f["n"] = 0
	a.shake = 0.4
	giua(TEN_DOAN[n - 1], "#ffb0c8", 2.2, 13, 176.0)

# ---------- goi y cho may tu choi ----------
func _xa_quai(p: Vector2, r: float) -> bool:
	return not a.foes.any(func(f: Dictionary) -> bool: return p.distance_to(f["pos"]) < r)

func y_dinh() -> Dictionary:
	var j: Dictionary = a.job
	var p := h()
	match String(j.get("kind", "")):
		"domo":
			for k in j["tru"].size():
				if not j["den"][k] and Vector2(j["pos"]).distance_to(j["tru"][k]) < 64.0:
					return {"toi": Vector2(j["tru"][k]) + Vector2(0, 16)}
			if p.distance_to(j["pos"]) > j["sang"] * 0.6 or _xa_quai(p, 60.0):
				return {"toi": Vector2(j["pos"]) + Vector2(-16, 12)}
		"soibong":
			if not a.foes.is_empty() or not j["trang"]:
				return {} if not a.foes.is_empty() else {"toi": p}
			for t in j["ts"]:
				if t["quy"]:
					var v: Vector2 = Vector2(t["pos"]) - p
					var quang: bool = j["ts"].any(func(x: Dictionary) -> bool: return not x["quy"] and p.distance_to(x["pos"]) < v.length() and p.distance_to(x["pos"]) < 30.0)
					return {"toi": t["pos"], "danh": v.length() < 22.0 and not quang and Vector2(a.hero["dir"]).dot(v.normalized()) > 0.5}
		"ganhcui":
			var dich: Vector2 = j["b"] if a.carrying else j["a"]
			for d in j["da"]:
				var y: float = p.y - d["pos"].y
				if absf(d["pos"].x - p.x) < 27.0 and y > -10.0 and y < 74.0:
					var s := 1.0 if p.x > d["pos"].x else -1.0
					if p.x + s * 40.0 > a.ROOM.end.x or p.x + s * 40.0 < a.ROOM.position.x:
						s = -s
					return {"toi": p + Vector2(s * 34.0, 0)}
			return {"toi": dich}
		"batde":
			for f in a.foes:
				if Vector2(f["pos"]).distance_to(j["pos"]) < 90.0 or p.distance_to(f["pos"]) < 50.0:
					return {"toi": f["pos"], "danh": p.distance_to(f["pos"]) < 32.0 and p.distance_to(j["pos"]) > 36.0}
			return {"toi": j["pos"]}
		"nien":
			var b := -1                      # giay da dan thi dung sau no ma nhu, khong thi di dan
			for i in j["cua"].size():
				if j["dan"][i] >= 1.0 and (b < 0 or p.distance_to(j["cua"][i]) < p.distance_to(j["cua"][b])):
					b = i
			if j["st"] == "lao" and Vector2(j["pos"]).distance_to(p) < 90.0:
				return {"toi": p + Vector2(j["dir"]).orthogonal() * (40.0 if Vector2(j["dir"]).cross(p - Vector2(j["pos"])) > 0.0 else -40.0)}
			if b >= 0 and (j["st"] in ["di", "bao", "lao"]):
				var v: Vector2 = Vector2(j["cua"][b]) - Vector2(j["pos"])
				return {"toi": Vector2(j["cua"][b]) + v.normalized() * 24.0}
			for i in j["cua"].size():
				if j["dan"][i] < 1.0 and (b < 0 or p.distance_to(j["cua"][i]) < p.distance_to(j["cua"][b])):
					b = i
			return {"toi": Vector2(j["cua"][b]) + Vector2(0, 10)}
		"guong":
			var nang: Vector2 = j["pos"]
			if p.distance_to(nang) < 46.0 and j["choang"] <= 0.0:       # bi duoi sat thi chay vong
				var v := (p - nang).normalized()
				var q := p + v * 50.0
				if not a.ROOM.grow(-14).has_point(q):
					q = p + v.orthogonal() * (60.0 if v.cross(a.ROOM.get_center() - p) > 0.0 else -60.0)
				return {"toi": q}
			var b := -1
			var diem := -INF
			for i in j["guong"].size():
				if j["mo"][i] < 1.0:
					var x: float = nang.distance_to(j["guong"][i]) - p.distance_to(j["guong"][i]) + 60.0 * j["mo"][i]
					if x > diem:
						diem = x
						b = i
			if b >= 0:
				return {"toi": Vector2(j["guong"][b]) + Vector2(0, 14)}
		"hoabi":
			var f := _boss()
			if f.is_empty():
				return {}
			if j["mat"] > 0.0:
				if p.distance_to(f["pos"]) < 44.0:
					return {"toi": p + (p - Vector2(f["pos"])).normalized().rotated(0.6) * 50.0}
				for x in a.foes:
					if x["kind"] == "tamda":
						return {"toi": x["pos"], "danh": p.distance_to(x["pos"]) < 36.0}
			if j["phan"] > 0.0:
				var gia: bool = a.foes.any(func(x: Dictionary) -> bool: return x["kind"] == "hoabi2" and p.distance_to(x["pos"]) < 40.0)
				return {"toi": f["pos"], "danh": p.distance_to(f["pos"]) < 36.0 and not gia}
			if f["state"] in ["bao", "danh"] and f["move"] == "toc" and p.distance_to(f["pos"]) < 126.0:
				var v: Vector2 = p - Vector2(f["pos"])
				return {"toi": Vector2(f["pos"]) + v.rotated(1.1 if Vector2(f["dir"]).cross(v) >= 0.0 else -1.1)}
	return {}

# ---------- chu tren man hinh ----------
func chu_viec() -> Array:                # [dong to, dong nho, mau dong nho, thanh 0..1 hoac -1, mau thanh]
	var j: Dictionary = a.job
	match String(j["kind"]):
		"domo":
			var ngoai: bool = h().distance_to(j["pos"]) >= j["sang"]
			var tat := false
			for k in j["tru"].size():
				tat = tat or not j["den"][k] and Vector2(j["pos"]).distance_to(j["tru"][k]) < 66.0
			return ["Dời mộ: đèn đá %d/%d" % [j["den"].count(true), j["den"].size()], "Ra khỏi vùng sáng rồi! Về cạnh đèn lồng" if ngoai else ("Đứng cạnh ĐÈN ĐÁ để thắp" if tat else "Theo đèn lồng, đừng ra khỏi vùng sáng"), "#ff9a7a" if ngoai else "#ffe9a8", j["lanh"] / 100.0, "#8fb8d0"]
		"soibong": return ["Soi bóng: %d/%d quỷ · đánh nhầm %d/4" % [j["bat"], j["need"], j["sai"]], "Trăng sáng: ai KHÔNG CÓ BÓNG là quỷ" if j["trang"] else "Mây che trăng, đợi chút đã", "#e8f0ff" if j["trang"] else "#a8a4c8", -1.0, ""]
		"ganhcui": return ["Gánh củi: %d/%d chuyến" % [j["done"], j["need"]], "Lên bếp ở đầu dốc, tránh khúc gỗ lăn" if a.carrying else "Xuống ĐỐNG CỦI ôm một bó", "#ffe9a8", -1.0, ""]
		"batde": return ["Bắt dế: %d/3 · dế đau %d/4" % [j["done"], j["dau"]], "Dồn nó vào GÓC. Đừng lăn, đừng chém gần nó", "#8fe08f", -1.0, ""]
		"nien": return ["Con Niên: sợ %d/5" % j["so"], "Đứng SAU cửa có giấy đỏ, nhử nó lao tới" if j["dan"].any(func(x: float) -> bool: return x >= 1.0) else "Đứng cạnh cửa nhà để dán giấy đỏ", "#ffd86a", -1.0, ""]
		"guong": return ["Mở gương: %d/4" % j["mo"].filter(func(x: float) -> bool: return x >= 1.0).size(), "Đứng cạnh gương để xoay. Đừng để nàng chạm vào", "#ffb0c8", -1.0, ""]
		"hoabi":
			if j["mat"] > 0.0: return ["", "Không phải bà! Đánh TẤM DA đang bay, còn %d giây" % ceili(j["mat"]), "#ff9a7a", -1.0, ""]
			if j["phan"] > 0.0: return ["", "Con thật KHÔNG CÓ BÓNG. Đánh nhầm là mực bắn", "#ffb0c8", -1.0, ""]
			if j["lot"] > 0.0: return ["", "Mặt vẽ trôi rồi: đánh đau hơn, còn %d giây" % ceili(j["lot"]), "#8fe08f", -1.0, ""]
			var f := _boss()
			return ["", TEN_DOAN[f["phase"] - 1] + (". Đợi nó đội lốt rồi gọi Vương Sinh" if f["phase"] > 1 else ". Né tóc, né lụa") if not f.is_empty() else "", "#d8e8ff", -1.0, ""]
	return ["", "", "#ffffff", -1.0, ""]

# ---------- ve ----------
func _ve(n: String, p: Vector2, k := 0, lat := false, to := 1.0, c := Color.WHITE) -> void:
	if a.game.art.spr.has(n):
		a.game.art.draw(a, n, p, k, 0, lat, false, to, c)

func khong_bong(f: Dictionary) -> bool:      # ban than Hoa Bi luc phan than; hon doi bay thi van co bong mo
	return f["kind"] == "hoabi" and a.job.get("kind", "") == "hoabi" and a.job.get("phan", 0.0) > 0.0

func bong_dai(p: Vector2, k := 1.0, al := 0.55) -> void:      # bong trang do dai xuong goc phai
	a.draw_set_transform(p + Vector2(13.0 * k, 11.0 * k), 0.5, Vector2(1.0, 0.34))
	a.draw_circle(Vector2.ZERO, 19.0 * k, Color(0.03, 0.02, 0.1, al))
	a.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _toi_quanh(p: Vector2, r: float, al: float) -> void:      # phu toi ca khung, chua vung sang tron
	var c := Color(0.02, 0.02, 0.09, al)
	a.draw_arc(p, r + 300.0, 0, TAU, 72, c, 600.0)
	a.draw_arc(p, r, 0, TAU, 60, Color("#ffd86a", 0.5), 2.0)

func ve_duoi() -> void:
	var j: Dictionary = a.job
	var t: float = a.clock
	match String(j.get("kind", "")):
		"domo":
			a.draw_circle(j["pos"], j["sang"], Color(1, 0.85, 0.45, 0.13))
			for k in j["tru"].size():
				var q: Vector2 = j["tru"][k]
				if j["den"][k]:
					a.draw_circle(q, 44.0, Color(1, 0.85, 0.45, 0.16))
				else:
					a.draw_arc(q, 30.0 + sin(t * 5.0) * 1.5, 0, TAU, 28, Color("#ffe9a8", 0.8), 1.5)
				_ve("trusang" if j["den"][k] else "trudat", q + Vector2(0, 8))
			a.draw_arc(j["lo"][-1], 22.0 + sin(t * 5.0) * 2.0, 0, TAU, 28, Color("#8fe08f"), 2.0)
		"soibong":
			if j["trang"]:
				bong_dai(h())
				for x in j["ts"]:
					if not x["quy"]:
						bong_dai(x["pos"])
		"ganhcui":
			_ve("dongcui", Vector2(j["a"]) + Vector2(0, 8))
			_ve("bepnui", Vector2(j["b"]) + Vector2(0, 2))
			a.draw_arc(j["b"] if a.carrying else j["a"], 21.0 + sin(t * 5.0) * 2.0, 0, TAU, 28, Color("#ffe9a8"), 2.0)
			for d in j["da"]:
				if d["bao"] > 0.0:
					a.draw_rect(Rect2(d["pos"].x - 17.0, a.ROOM.position.y, 34.0, a.ROOM.size.y), Color(1, 0.3, 0.1, 0.10 + 0.12 * (0.65 - d["bao"])))
		"batde":
			var q: Vector2 = j["pos"]
			a.draw_arc(q, 13.0 + sin(t * 6.0) * 1.5, 0, TAU, 24, Color("#8fe08f", 0.9), 1.5)
		"nien":
			for i in j["cua"].size():
				var q: Vector2 = j["cua"][i]
				var x: float = j["dan"][i]
				if x >= 1.0:
					for s in [-1.0, 1.0]:
						a.draw_rect(Rect2(q + Vector2(s * 21.0 - 3.0, -40.0), Vector2(6, 20)), Color("#e8302a"))
						a.draw_rect(Rect2(q + Vector2(s * 21.0 - 1.0, -37.0), Vector2(2, 14)), Color("#ffd86a"))
					a.draw_arc(q, 40.0, 0, TAU, 32, Color("#ff5a3a", 0.75), 2.0)
				else:
					a.draw_arc(q, 24.0, 0, TAU, 28, Color("#ffe9a8", 0.55), 1.5)
					if x > 0.0:
						a.draw_arc(q, 24.0, -PI / 2, -PI / 2 + TAU * x, 28, Color("#ff8a6a"), 3.5)
			if j["st"] == "bao":
				a.draw_line(j["pos"], Vector2(j["pos"]) + Vector2(j["dir"]) * 220.0, Color(1, 0.2, 0.1, 0.3), 36.0)
		"guong":
			for i in j["guong"].size():
				var q: Vector2 = j["guong"][i]
				var x: float = j["mo"][i]
				if x >= 1.0:
					a.draw_circle(q, 44.0, Color(0.8, 0.95, 1.0, 0.22 if j["nghi"][i] <= 0.0 else 0.08))
				else:
					a.draw_arc(q, 26.0, 0, TAU, 28, Color("#ffe9a8", 0.7), 1.5)
					if x > 0.0:
						a.draw_arc(q, 26.0, -PI / 2, -PI / 2 + TAU * x, 28, Color("#e8f6ff"), 3.5)
				_ve("guongsang" if x >= 1.0 else "guongup", q + Vector2(0, 8))
		"hoabi":
			if j["phan"] > 0.0:
				bong_dai(h())
				for f in a.foes:
					if f["kind"] == "hoabi2":
						bong_dai(f["pos"], 1.3)

func ve_bao(f: Dictionary) -> void:
	var p: Vector2 = f["pos"]
	if f["state"] == "bao":
		match String(f["move"]):
			"toc": a.draw_colored_polygon(_quat(p, f["dir"], 122.0), Color(1, 0.2, 0.1, 0.3))
			"kim": a.draw_line(p, p + Vector2(f["dir"]) * 150.0, Color(1, 0.4, 0.3, 0.45), 2.0)
			"lua": a.draw_line(p, f["dich"], Color(1, 0.2, 0.3, 0.32), 30.0)
			"muc": a.draw_arc(p, 30.0 + sin(a.clock * 20.0) * 3.0, 0, TAU, 30, Color("#2a2438"), 4.0)
	elif f["state"] == "danh" and f["move"] == "toc":
		for i in 9:                              # toc xoa ra nhu quat
			var g: float = Vector2(f["dir"]).angle() + (i - 4) * 0.12
			var ps := PackedVector2Array()
			for k in 9:
				ps.append(p + Vector2(0, -20) + Vector2.from_angle(g + sin(k * 1.1 + a.clock * 14.0 + i) * 0.07) * (k * 15.0))
			a.draw_polyline(ps, Color("#120e18"), 3.0)
	elif f["state"] == "danh" and f["move"] == "lua":
		a.draw_line(p, p - (Vector2(f["dich"]) - p).normalized() * 60.0, Color("#f05a80", 0.6), 12.0)

func _quat(p: Vector2, d: Vector2, r: float) -> PackedVector2Array:
	var ps := PackedVector2Array([p])
	for i in 13:
		ps.append(p + d.rotated(lerpf(-0.5, 0.5, i / 12.0)) * r)
	return ps

func ve_tren() -> void:
	var j: Dictionary = a.job
	var t: float = a.clock
	match String(j.get("kind", "")):
		"domo":
			var o: Vector2 = j["pos"]
			a.game.art.draw(a, "thien", o + Vector2(0, 14), int(t * 6.0) if j["di"] else 0, 1, j["i"] < j["lo"].size() and j["lo"][j["i"]].x < o.x)
			_ve("hucot", h() + Vector2(0, -14))
			if j["thap"] > 0.0:
				a.draw_arc(h(), 18.0, -PI / 2, -PI / 2 + TAU * j["thap"], 28, Color("#ffd86a"), 3.0)
			_toi_quanh(o, j["sang"], 0.5)
			for f in a.foes:                 # trong toi chi thay doi mat xanh
				if Vector2(f["pos"]).distance_to(o) > j["sang"]:
					for s in [-3.5, 3.5]:
						a.draw_circle(Vector2(f["pos"]) + Vector2(s, -2), 1.6, Color("#8fe06a"))
		"soibong":
			var ds: Array = j["ts"].duplicate()
			ds.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x["pos"].y < y["pos"].y)
			for x in ds:
				var di: bool = x["nghi"] <= 0.0
				a.game.art.draw(a, "thisinh", Vector2(x["pos"]) + Vector2(sin(t * 50.0) * 1.5 if x["so"] > 0.0 else 0.0, 14), int(t * 5.0) if di else 0, 1 if di else 0, di and x["toi"].x < x["pos"].x)
			if not j["trang"]:
				a.draw_rect(Rect2(a.game.cam, Vector2(480, 270)), Color(0.03, 0.03, 0.12, 0.42 * minf(1.0, minf(j["t"], MAY - j["t"]) * 5.0)))
		"ganhcui":
			for d in j["da"]:
				var q: Vector2 = d["pos"]
				if d["bao"] <= 0.0:
					a.game.shadow(a, q + Vector2(0, 7), 1.8)
				a.draw_rect(Rect2(q + Vector2(-18, -7), Vector2(36, 14)), Color("#2a1a14"))
				a.draw_rect(Rect2(q + Vector2(-17, -6), Vector2(34, 12)), Color("#8a5c34"))
				for i in 3:
					a.draw_line(q + Vector2(-13, -4.0 + fposmod(i * 4.0 + q.y * 0.4, 11.0) - 1.0), q + Vector2(13, -4.0 + fposmod(i * 4.0 + q.y * 0.4, 11.0) - 1.0), Color("#5a3a20"), 1.2)
				for s in [-17.0, 17.0]:
					a.draw_circle(q + Vector2(s, 0), 5.0, Color("#e0bc88"))
					a.draw_circle(q + Vector2(s, 0), 2.2, Color("#a8743a"))
		"batde":
			var q: Vector2 = j["pos"]
			if j["z"] > 0.0:
				var k: float = 1.0 - j["z"] / 0.3
				q = Vector2(j["tu"]).lerp(q, k) + Vector2(0, -22.0 * sin(PI * k))
			_ve("conde", q + Vector2(0, 6), 0, int(t * 2.0) % 2 == 0, 1.3)
		"nien":
			var q: Vector2 = j["pos"]
			var tr: bool = j["dir"].x < 0.0
			var ps := q + Vector2(sin(t * 60.0) * 1.5 if j["st"] in ["bao", "so"] else 0.0, 20)
			a.game.shadow(a, q + Vector2(0, 16), 2.6)
			_ve("nien", ps, int(t * (12.0 if j["st"] == "lao" else 5.0)) % 2, tr, 1.15, Color(0.75, 0.8, 1.0) if j["st"] == "so" else Color.WHITE)
			a.draw_string(a.game.font, q + Vector2(-4, -26), "!" if j["st"] == "bao" else ("…" if j["st"] == "so" else ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#ff5a2a"))
		"guong":
			var q: Vector2 = j["pos"]
			a.game.shadow(a, q + Vector2(0, 8))
			if j["lo"] > 0.0:
				_ve("tamda", q + Vector2(sin(t * 50.0), 16), int(t * 8.0) % 2)
			else:
				a.game.art.draw(a, "hoabi", q + Vector2(0, 14), int(t * 6.0) if j["choang"] <= 0.0 else 0, 1 if absf(h().x - q.x) > absf(h().y - q.y) else (0 if h().y > q.y else 2), h().x < q.x and absf(h().x - q.x) > absf(h().y - q.y))
		"hoabi":
			if j["lot"] > 0.0:
				var f := _boss()
				if not f.is_empty():
					for i in 5:
						var k := fposmod(t * 0.9 + i * 0.2, 1.0)
						a.draw_circle(Vector2(f["pos"]) + Vector2(-10.0 + i * 5.0, -22.0 + 34.0 * k), 2.6 * (1.0 - k), Color("#2a2438", 0.9))
