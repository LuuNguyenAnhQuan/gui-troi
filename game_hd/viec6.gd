extends RefCounted
# Chuong 6: tam viec rieng cua Khai Thien Trung Hoa va boss Cong Cong Cuong.
# a = arena (noi giu Khoi, quai, job). Moi viec la mot "kind".

const VIEC := ["lo", "duoi", "lap", "khoi", "chong", "chin", "nhip", "cong"]
const NAM := ["Kim", "Mộc", "Thủy", "Hỏa", "Thổ"]
const TEN_DA := {"Kim": "đá trắng", "Mộc": "đá xanh lá", "Thủy": "đá xanh nước", "Hỏa": "đá đỏ", "Thổ": "đá vàng"}
const CHAN_SONG := 545.0        # song o bo bien chi leo toi day
const BO_NUOC := 652.0          # dung qua day thi nem da toi nuoc
const LECH := 0.17              # go lech nhip toi da
const GO := 31.0                # ban kinh go da cao
const QUET := 74.0
var a

func co() -> bool:
	return String(a.job.get("kind", "")) in VIEC

func bat() -> void:              # goi luc vao tran
	var j: Dictionary = a.job
	match String(j.get("kind", "")):
		"lo": j.merge({"done": 0, "need": 5, "da": [], "xong": [], "roi": "Rơi mất đá!"})
		"duoi": j.merge({"khat": 30.0, "nuoc": 0.0, "de": 3.0})
		"lap": j.merge({"done": 0, "need": 10, "ke": [], "chim": 9.0, "roi": "Rơi mất đá!"})
		"khoi": j.merge({"lu": 25.0, "mo": [0.0, 0.0, 0.0]})
		"chong": j.merge({"cao": [100.0, 82.0, 92.0, 70.0], "roi_n": 0, "con": 40.0})
		"chin": j.merge({"done": 0, "ra": 0, "tha": 3.5})
		"nhip": j.merge({"done": 0, "need": 12, "t": 2.0, "nhip": 1.15, "danh": false, "hut": 0})
		"cong": j.merge({"khoi": 0.0, "nghieng": Vector2.ZERO})

func step(dt: float) -> void:
	match String(a.job["kind"]):
		"lo": _lo(dt)
		"duoi": _duoi(dt)
		"lap": _lap(dt)
		"khoi": _khoi(dt)
		"chong": _chong(dt)
		"chin": _chin(dt)
		"nhip": _nhip(dt)
		"cong": _san(dt)

func h() -> Vector2:
	return a.hero["pos"]

func noi(p: Vector2, s: String, c: String, t := 1.2, k := 11) -> void:
	a.pop(p, s, Color(c), t, k)

# ---------- lo luyen da: nam con thu nam he, moi con nha mot vien da ----------
func he_khac(he: String, thu: String) -> float:
	return 1.6 if a.game.BEATS.get(he, "") == thu else 0.6

func roi_da(f: Dictionary) -> void:
	a.job["da"].append({"pos": a.grid.get_point_position(a._cell(f["pos"])), "he": f["he"], "t": 0.0})

func _lo(dt: float) -> void:
	var j: Dictionary = a.job
	for d in j["da"]:
		d["t"] = maxf(0.0, d["t"] - dt)
	if j.has("mang") and not a.carrying:          # trung don: vien da lan ra, nhat lai duoc
		j["da"].append({"pos": h(), "he": j["mang"], "t": 0.9})
		j.erase("mang")
	if a.carrying:
		if h().distance_to(j["pos"]) < 30.0:
			a.carrying = false
			j["done"] += 1
			j["xong"].append(j["mang"])
			a._sig("n_hoa", Vector2(j["pos"]) + Vector2(0, -50), 40.0, 0.7)
			noi(Vector2(j["pos"]) + Vector2(0, -70), "Lò nhận %s: %d/5" % [TEN_DA[j["mang"]], j["done"]], "#ffe9a8", 1.6, 12)
			j.erase("mang")
			a.game.sfx("goi")
			if j["done"] >= j["need"]:
				a._end(true)
				return
	else:
		for d in j["da"]:
			if d["t"] <= 0.0 and h().distance_to(d["pos"]) < 17.0:
				j["da"].erase(d)
				j["mang"] = d["he"]
				a.carrying = true
				noi(h() + Vector2(0, -28), "Mang %s về lò!" % TEN_DA[d["he"]], "#ffe9a8")
				break
	var thieu: Array = NAM.filter(func(x: String) -> bool: return not j["xong"].has(x) and j.get("mang", "") != x and not j["da"].any(func(d: Dictionary) -> bool: return d["he"] == x) and not a.foes.any(func(f: Dictionary) -> bool: return f["he"] == x))
	if not thieu.is_empty():
		var n: int = a.foes.size()
		a._them("thu5", 3, 2.2, dt)
		if a.foes.size() > n:
			a.foes[-1]["he"] = thieu[randi() % thieu.size()]

# ---------- duoi nang: dua nuoc cho Khoa Phu ----------
func bong_ong(p: Vector2) -> bool:
	return ((p - Vector2(a.job["ong"]) - Vector2(-42, 6)) * Vector2(1.0, 1.7)).length() < 52.0

func _duoi(dt: float) -> void:
	var j: Dictionary = a.job
	var o: Vector2 = j["ong"]
	j["ong"] = o + Vector2(44.0, sin(o.x / 130.0) * 6.0) * dt
	j["khat"] += 3.3 * dt
	var ao: bool = j["ao"].any(func(q: Vector2) -> bool: return h().distance_to(q) < 32.0)
	if ao:
		if j["nuoc"] < 100.0 and j["nuoc"] + 190.0 * dt >= 100.0:
			noi(h() + Vector2(0, -28), "Đầy bầu! Đuổi theo ông!", "#9fe8ff")
			a.game.sfx("goi")
		j["nuoc"] = minf(100.0, j["nuoc"] + 190.0 * dt)
	elif h().distance_to(o) < 26.0 and j["nuoc"] > 12.0:
		j["khat"] = maxf(0.0, j["khat"] - 0.5 * j["nuoc"])
		a.stats["uong"] = a.stats.get("uong", 0) + 1
		noi(o + Vector2(0, -50), "Mát ruột! Chạy tiếp!" if j["nuoc"] > 55.0 else "Còn có ngần này thôi à?", "#8fe08f", 1.4, 12)
		j["nuoc"] = 0.0
		a._sig("n_thuy", o, 34.0, 0.6)
		a.game.sfx("goi")
	else:
		j["nuoc"] = maxf(0.0, j["nuoc"] - (2.5 if bong_ong(h()) else 11.0) * dt)
	if j["khat"] > 75.0 and fmod(a.clock, 2.2) < dt:
		noi(o + Vector2(0, -50), "Nước… Đưa nước!", "#ff9a7a", 1.2, 12)
	j["de"] -= dt
	if j["de"] <= 0.0 and a.foes.size() < 2:
		j["de"] = 5.5
		a._spawn("nang", a.grid.get_point_position(a._cell(h() + Vector2(190.0, randf_range(-60, 60)))))
	for f in a.foes.duplicate():
		if absf(f["pos"].x - h().x) > 270.0:
			a.foes.erase(f)
	if j["khat"] >= 100.0:
		noi(o + Vector2(0, -50), "Ông gục xuống vì khát…", "#ff9a7a", 1.6, 12)
		a._end(false)
	elif o.x >= j["b"].x:
		a._end(true)

# ---------- lap bien: muoi vien da, nem luc nuoc rut ----------
func song_x() -> float:          # mep song; vo cuc khi nuoc rut
	var t := fmod(a.clock, 7.0) - 3.5
	return INF if t < 0.0 else lerpf(CHAN_SONG, 800.0, absf(t / 1.75 - 1.0))

func ke_chan(y: float) -> bool:
	return a.job["ke"].any(func(q: Vector2) -> bool: return absf(q.y - y) < 17.0)

func _tha(p: Vector2, ai: String) -> bool:
	var j: Dictionary = a.job
	j["done"] += 1
	j["ke"].append(p)
	a._sig("n_thuy", p, 26.0, 0.6)
	noi(p + Vector2(-20, -24), "%s: %d/%d" % [ai, j["done"], j["need"]], "#8fe08f", 1.2, 12)
	a.game.sfx("goi")
	if j["done"] < j["need"]:
		return false
	a._end(true)
	return true

func _lap(dt: float) -> void:
	var j: Dictionary = a.job
	if a.carrying and h().x > BO_NUOC:
		if a.low_tide():
			a.carrying = false
			if _tha(Vector2(706, h().y), "Tõm"):
				return
		else:
			a.pop(h() + Vector2(randf_range(-4, 4), -30), "Nước đang lên, đợi rút!", Color("#9fe8ff"), 0.06)
	elif not a.carrying:
		for q in j["dong"]:
			if h().distance_to(q) < 17.0:
				a.carrying = true
				noi(h() + Vector2(0, -28), "Ôm một viên!", "#ffe9a8", 0.8, 10)
				break
	j["chim"] -= dt
	if j["chim"] <= 0.0:         # Tinh Ve cung tha da, khong nghi
		j["chim"] = 13.0
		if _tha(Vector2(706, randf_range(a.ROOM.position.y + 24, a.ROOM.end.y - 24)), "Tinh Vệ"):
			return
	var x := song_x()
	if h().x > x and not ke_chan(h().y) and a.hero["inv"] <= 0.0:
		a.stats["song6"] = a.stats.get("song6", 0) + 1
		a.hit_hero(9.0, Vector2(-1, 0), "songdu")
		a.hero["knock"] = Vector2(-240, 0)
	a._them("songdu", 2, 6.0, dt)

# ---------- khoi ba nhanh song: dan nuoc di, dung chan ----------
func vung_lu() -> float:
	return 34.0 + a.job["lu"] * 1.25

func _khoi(dt: float) -> void:
	var j: Dictionary = a.job
	var mo: int = j["mo"].filter(func(v: float) -> bool: return v >= 1.0).size()
	j["lu"] = maxf(0.0, j["lu"] + [2.3, 1.7, 1.1, -30.0][mo] * dt)
	a.job["lun"] = 0.2 if h().distance_to(j["pos"]) < vung_lu() else maxf(0.0, j.get("lun", 0.0) - dt)
	for i in 3:
		if j["mo"][i] >= 1.0 or h().distance_to(j["cua"][i]) > 24.0 or not a.hero["state"] in ["", "noi"] or a.hero["flash"] > 0.0:
			continue
		j["mo"][i] += dt / 4.5
		if fmod(a.clock, 0.5) < dt:
			a._fx("vong", j["cua"][i], 18.0, 0.3, {"col": Color("#c8a070")})
			a.game.sfx("vung")
		if j["mo"][i] >= 1.0:
			j["mo"][i] = 1.0
			j["lu"] = maxf(0.0, j["lu"] - 24.0)
			a.shake = 0.2
			a._sig("n_thuy", j["cua"][i], 50.0, 0.7)
			noi(Vector2(j["cua"][i]) + Vector2(0, -34), ["Nhánh thứ nhất thông rồi!", "Nhánh thứ hai thông rồi!", "Ba nhánh cùng chảy!"][mo], "#9fe8ff", 1.6, 12)
			a.game.sfx("goi")
			return
	if mo == 3:
		a.foes.clear()
		if j["lu"] <= 0.0:
			a._end(true)
		return
	if j["lu"] > 74.0 and fmod(a.clock, 2.2) < dt:
		noi(Vector2(j["pos"]) + Vector2(0, -20), "Nước sắp tràn! Mở cửa đi!", "#ff9a7a", 1.2, 12)
	a._them("tom" if j.get("moi_n", 0) % 3 == 2 else "songdu", 3, 4.2, dt)
	if j["lu"] >= 100.0:
		noi(h() + Vector2(0, -34), "Lũ tràn qua hết rồi!", "#ff9a7a", 1.6, 12)
		a._end(false)

# ---------- chong troi voi Ban Co ----------
func _chong(dt: float) -> void:
	var j: Dictionary = a.job
	j["con"] -= dt
	for i in 4:
		var q: Vector2 = j["goc4"][i]
		var duoi: bool = h().distance_to(q) < 26.0
		j["cao"][i] = minf(100.0, j["cao"][i] + (44.0 if duoi else -[3.8, 4.7, 3.3, 5.1][i]) * dt)
		if j["cao"][i] <= 0.0:
			j["cao"][i] = 60.0
			j["roi_n"] += 1
			a.shake = 0.35
			a._fx("vong", q, 60.0, 0.5, {"col": Color("#c8d8ff")})
			noi(q + Vector2(0, -30), "Một góc trời sụp! (%d/3)" % j["roi_n"], "#ff9a7a", 1.6, 12)
			a.game.sfx("dau")
			if h().distance_to(q) < 60.0:
				a.hit_hero(14.0, h() - q)
	a._them("thu5" if j.get("moi_n", 0) % 3 != 2 else "cungky", 2, 6.0, dt)
	if j["roi_n"] >= 3:
		a._end(false)
	elif j["con"] <= 0.0:
		a._end(true)

# ---------- chin mat troi: ban chin, chua mot ----------
func _chin(dt: float) -> void:
	var j: Dictionary = a.job
	if j["done"] < 9:
		if j["ra"] < 9:
			var n: int = a.foes.size()
			a._them("mtroi", 3, 1.5, dt)
			j["ra"] += a.foes.size() - n
		return
	if not j.has("cuoi"):
		j["cuoi"] = 0
		a.shots.clear()
		a.zones.clear()
		var p: Vector2 = a.grid.get_point_position(a._cell(a.ROOM.get_center() + Vector2(0, -40)))
		a._spawn("mtroi", p)
		a.foes[-1]["xin"] = true
		noi(p + Vector2(0, -44), "Đừng bắn… Còn mỗi mình em thôi.", "#ffe9a8", 3.0, 12)
		a.game.sfx("goi")
	j["tha"] -= dt
	if j["tha"] <= 0.0:
		a._end(true)

func danh_con_cuoi(f: Dictionary) -> void:       # Khoi lo tay chem con xin tha
	var j: Dictionary = a.job
	if a.in_ally or not a.hero["state"] in ["chem", "chieu"] or f.get("nhan", 0.0) > a.clock:
		return
	f["nhan"] = a.clock + 0.6
	j["cuoi"] += 1
	if j["cuoi"] == 1:
		j["tha"] = 3.0
		noi(Vector2(f["pos"]) + Vector2(0, -44), "Dừng tay! Phải để lại một mặt trời!", "#ff9a7a", 2.0, 12)
		return
	noi(Vector2(f["pos"]) + Vector2(0, -44), "Trời tối sầm…", "#c9b8ff", 2.0, 13)
	a._end(false)

# ---------- go bua theo nhip voi Hinh Thien ----------
func _nhip(dt: float) -> void:
	var j: Dictionary = a.job
	var gan: bool = h().distance_to(j["pos"]) < 70.0
	if not gan:
		j["t"] = maxf(j["t"], 0.9)
		return
	j["t"] -= dt
	if a.hero["state"] == "chem" and a.hero["t"] == 0.0 and not j["danh"]:
		j["danh"] = true
		if absf(j["t"]) <= LECH:
			j["done"] += 1
			a._fx("vong", (h() + Vector2(j["pos"])) / 2.0, 34.0, 0.35, {"col": Color("#ffd86a")})
			a._sig("n_kim", (h() + Vector2(j["pos"])) / 2.0, 26.0, 0.4)
			noi((h() + Vector2(j["pos"])) / 2.0 + Vector2(0, -30), "CHOANG!  %d/%d" % [j["done"], j["need"]], "#ffe14d", 0.8, 13)
			a.game.sfx("trung")
		else:
			_lo_nhip("Sớm quá!")
	if j["t"] < -LECH:
		if not j["danh"]:
			_lo_nhip("Lỡ nhịp!")
		j["danh"] = false
		j["nhip"] = 1.15 if j["done"] < 6 else 0.9
		j["t"] += j["nhip"]
	if a.fighting and j["done"] >= j["need"]:
		a._end(true)

func _lo_nhip(s: String) -> void:
	a.job["hut"] += 1
	noi(h() + Vector2(0, -40), s, "#ff9a7a", 0.7, 11)
	a.hero["hp"] -= 7.0
	a.hero["flash"] = 0.1
	a.game.sfx("dau")

# ---------- boss Cong Cong Cuong ----------
func tren_go(p: Vector2) -> bool:
	return a.job.get("go", []).any(func(q: Vector2) -> bool: return ((p + Vector2(0, 7) - q) * Vector2(1.0, 1.35)).length() < GO)

func go_gan(p: Vector2) -> Vector2:
	var b: Vector2 = a.job["go"][0]
	for q in a.job["go"]:
		if p.distance_to(q) < p.distance_to(b):
			b = q
	return b + Vector2(0, -7)

func _san(dt: float) -> void:            # san nghieng: cang mat mau cang troi manh, doi huong deu deu
	var j: Dictionary = a.job
	j["khoi"] = maxf(0.0, j["khoi"] - dt)
	if a.foes.is_empty():
		return
	var n: int = a.foes[0]["phase"] - 1
	var huong: Vector2 = [Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0), Vector2(0, -1)][int(a.clock / 5.0) % 4]
	j["nghieng"] = huong * [0.0, 15.0, 25.0, 34.0][n] if j["khoi"] <= 0.0 else Vector2.ZERO
	a.hero["pos"] = a.slide(h(), Vector2(j["nghieng"]) * dt)

func khoi_dong() -> void:               # Dai Vu duoc goi: 10 giay khong song, khong troi
	if String(a.job.get("kind", "")) != "cong":
		return
	a.job["khoi"] = 10.0
	a.stats["khoi"] = a.stats.get("khoi", 0) + 1
	for f in a.foes:
		if f["ai"] == "cong" and f["move"] == "song" and f["state"] in ["bao", "danh"]:
			f["state"] = "rest"
			f["t"] = 1.2
	noi(a.game.cam + Vector2(240, 96), "Nước rút theo ba nhánh. Mười giây đất đứng yên!", "#9fe8ff", 2.2, 12)

func song_boss(f: Dictionary) -> float:         # mep con song dang quet ngang san
	var k: float = 1.0 - f["t"] / 1.7
	var s: float = f["ben"]
	return lerpf(a.ROOM.position.x - 20.0, a.ROOM.end.x + 20.0, k if s > 0.0 else 1.0 - k)

func boss(f: Dictionary, dt: float) -> void:
	var to: Vector2 = h() - Vector2(f["pos"])
	match String(f["state"]):
		"rest":
			if f["t"] <= 0.0:
				f["state"] = "duoi"
				f["t"] = 1.8
				f["n"] += 1
				var seq: Array = [["huc", "quet"], ["song", "huc", "quet"], ["huc", "song", "huc"], ["song", "huc", "quet", "huc"]][f["phase"] - 1]
				f["move"] = seq[f["n"] % seq.size()]
				if f["move"] == "song" and a.job["khoi"] > 0.0:
					f["move"] = "huc"
		"duoi":
			var can: float = 70.0 if f["move"] == "quet" else 190.0
			if to.length() > can and f["t"] > 0.0:
				f["pos"] += a._way(f, h()) * f["spd"] * dt
				return
			f["state"] = "bao"
			f["did"] = false
			f["dir"] = to.normalized()
			f["t"] = {"huc": 0.95, "quet": 0.85, "song": 1.9}[f["move"]]
			if f["move"] == "song":
				f["ben"] = 1.0 if h().x > a.ROOM.get_center().x else -1.0
				noi(a.game.cam + Vector2(240, 96), "Sóng dâng! Chạy lên GÒ ĐÁ CAO!", "#9fe8ff", 1.9, 13)
		"bao":
			if f["move"] == "huc" and f["t"] > 0.4:       # con ngam theo; 0.4 giay cuoi thi khoa huong
				f["dir"] = to.normalized()
			if f["t"] <= 0.0:
				f["state"] = "danh"
				f["t"] = {"huc": 1.1, "quet": 0.3, "song": 1.7}[f["move"]]
				a.game.sfx("vung")
				if f["move"] == "quet":
					a._fx("vong", f["pos"], QUET, 0.35, {"col": Color("#5ac8f0")})
		"danh":
			match String(f["move"]):
				"huc":
					var cu: Vector2 = f["pos"]
					var di: Vector2 = Vector2(f["dir"]) * 430.0 * dt
					var moi: Vector2 = a.slide(cu, di)
					if not f["did"] and to.length() < f["r"] + 10.0:
						f["did"] = true
						a.hit_hero(f["dmg"], f["dir"], f["kind"])
					var nui: bool = moi.distance_to(cu) < di.length() * 0.75
					var da: bool = a.job["go"].any(func(q: Vector2) -> bool: return Vector2(cu).distance_to(q) < 24.0) and f["t"] < 0.95
					if nui or da:
						var troi_: bool = nui and cu.y < a.job["chan_nui"] and absf(cu.x - a.job["nui"].x) < 150.0
						f["state"] = "rest"
						f["t"] = 0.8
						f["stun"] = 3.6 if troi_ else 2.0
						f["lo"] = f["stun"]
						f["nga"] = f["stun"] if troi_ else 0.0
						a.shake = 0.4
						a.stats["huc"] = a.stats.get("huc", 0) + 1
						a._sig("n_tho", f["pos"], 60.0, 0.7)
						noi(Vector2(f["pos"]) + Vector2(0, -66), "Húc trúng núi Bất Chu! Đánh đau GẤP ĐÔI!" if troi_ else "Húc vào đá, choáng rồi! Chém đi!", "#8fe08f", 1.8, 12)
						a.game.sfx("dau")
						if nui and not troi_:
							f["stun"] = 1.3
						return
					f["pos"] = moi
				"quet":
					if not f["did"] and to.length() < QUET + 4.0:
						f["did"] = true
						a.hit_hero(f["dmg"] * 0.9, to, f["kind"])
				"song":
					var x := song_boss(f)
					if not f["did"] and (h().x - x) * f["ben"] < 0.0:
						f["did"] = true
						if tren_go(h()):
							noi(h() + Vector2(0, -34), "Sóng vỡ dưới chân!", "#8fe08f", 1.0, 11)
							a.stats["gokho"] = a.stats.get("gokho", 0) + 1
						else:
							a.hit_hero(f["dmg"] * 1.2, Vector2(f["ben"], 0), f["kind"])
							a.hero["knock"] = Vector2(f["ben"] * 300.0, 0)
			if f["t"] <= 0.0:
				f["state"] = "rest"
				f["t"] = [1.1, 1.0, 0.85, 0.7][f["phase"] - 1]

func pha(f: Dictionary) -> void:
	var n: int = 1 + clampi(int((1.0 - f["hp"] / f["max"]) * 4.0), 0, 3)
	if n <= f["phase"]:
		return
	f["phase"] = n
	a.shake = 0.4
	noi(a.game.cam + Vector2(240, 112), ["Đất nghiêng! Coi chừng trôi chân!", "Đất nghiêng thêm một nấc! Gọi Đại Vũ khơi nước!", "Cột trời rung! Ông ta húc liền tay!"][n - 2], "#ffb27a", 2.4, 12)
	noi(a.game.cam + Vector2(240, 215), ["LÃO DỞ: Nghiêng thế mới có dáng!", "LÃO DỞ: Đừng dựng lại. Phí đi!", "LÃO DỞ: Một cú nữa thôi, một cú nữa!"][n - 2], "#d8c8ff", 3.0, 10)

# ---------- goi y cho may tu choi: di dau, co dung yen khong ----------
func y_dinh() -> Dictionary:             # {} = cu danh nhu thuong
	var j: Dictionary = a.job
	var p := h()
	var gan := func(ds: Array) -> Vector2:
		var b: Vector2 = ds[0]
		for q in ds:
			if p.distance_to(q) < p.distance_to(b):
				b = q
		return b
	match String(j.get("kind", "")):
		"lo":
			if a.carrying:
				return {"toi": j["pos"]}
			var ds: Array = j["da"].map(func(d: Dictionary) -> Vector2: return d["pos"])
			if not ds.is_empty():
				return {"toi": gan.call(ds)}
		"duoi":
			if j["nuoc"] < 60.0:
				var ds: Array = j["ao"].filter(func(q: Vector2) -> bool: return q.x > j["ong"].x - 130.0)
				if not ds.is_empty() and ds[0].x - j["ong"].x < 330.0:
					return {"toi": ds[0]}
			if j["nuoc"] > 60.0 and j["khat"] > 25.0:
				return {"toi": j["ong"]}
			return {"toi": Vector2(j["ong"]) + Vector2(-40, 8)}
		"lap":
			if a.carrying:
				return {"toi": Vector2(BO_NUOC + 8.0 if a.low_tide() and fmod(a.clock, 7.0) < 2.6 or p.x > BO_NUOC - 30.0 and a.low_tide() else CHAN_SONG - 12.0, p.y)}
			if a.foes.is_empty() or p.distance_to(gan.call(j["dong"])) < 60.0 or song_x() < 800.0:
				return {"toi": gan.call(j["dong"])}
		"khoi":
			var ds: Array = []
			for i in 3:
				if j["mo"][i] < 1.0:
					ds.append(j["cua"][i])
			if not ds.is_empty() and not a.foes.any(func(f: Dictionary) -> bool: return p.distance_to(f["pos"]) < 80.0):
				return {"toi": gan.call(ds)}
		"chong":
			var k := 0
			for i in 4:
				if j["cao"][i] - (14.0 if p.distance_to(j["goc4"][i]) < 26.0 else 0.0) < j["cao"][k] - (14.0 if p.distance_to(j["goc4"][k]) < 26.0 else 0.0):
					k = i
			if j["cao"][k] < 72.0:
				return {"toi": j["goc4"][k]}
		"chin":
			if j.has("cuoi"):
				return {"toi": p}
		"nhip":
			return {"toi": Vector2(j["pos"]) + Vector2(-30, 6), "danh": absf(j["t"]) < 0.06 and not j["danh"]}
		"cong":
			for f in a.foes:
				if f["ai"] == "cong" and f["move"] == "song" and f["state"] in ["bao", "danh"]:
					return {"toi": go_gan(p)}
	return {}

# ---------- ve ----------
func chu_viec() -> Array:                # [dong to, dong nho, mau dong nho, thanh 0..1 hoac -1, mau thanh]
	var j: Dictionary = a.job
	match String(j["kind"]):
		"lo": return ["Đá năm màu về lò: %d/5" % j["done"], "Đang ôm %s: chạy về lò" % TEN_DA[j["mang"]] if j.has("mang") else "Mỗi con thú một hệ: đánh bằng hệ khắc nó mới đau", "#d8e8ff", -1.0, ""]
		"duoi": return ["Còn %d bước tới rừng đào" % maxi(0, int((j["b"].x - j["ong"].x) / 10.0)), "Bầu nước %d%%. %s" % [int(j["nuoc"]), "Đưa cho ông!" if j["nuoc"] > 40.0 else "Múc ở vũng nước, đi trong bóng ông cho khỏi cạn"], "#9fe8ff", j["khat"] / 100.0, "#ff8a4a"]
		"lap": return ["Lấp biển: %d/%d viên" % [j["done"], j["need"]], "Nước RÚT: ném đi!" if a.low_tide() else "Sóng lên: lùi vào bờ, hoặc nấp sau viên đá đã ném", "#8fe08f" if a.low_tide() else "#ff9a7a", -1.0, ""]
		"khoi": return ["Mở ba nhánh sông: %d/3" % j["mo"].filter(func(v: float) -> bool: return v >= 1.0).size(), "Đứng YÊN ở cửa nhánh mà đào. Quái tới thì đuổi đã", "#d8e8ff", j["lu"] / 100.0, "#4a9ae8"]
		"chong": return ["Chống trời: còn %d giây" % ceili(maxf(0.0, j["con"])), "Đứng dưới góc trời sắp sụp để đẩy nó lên. Đã sụp %d/3" % j["roi_n"], "#d8e8ff" if j["roi_n"] < 2 else "#ff9a7a", -1.0, ""]
		"chin": return ["Mặt trời đã tắt: %d/9" % j["done"], "DỪNG TAY! Chừa lại một" if j.has("cuoi") else "Bắn chín, chừa một", "#ffd86a", -1.0, ""]
		"nhip": return ["Nhịp búa: %d/%d" % [j["done"], j["need"]], "Bấm ĐÁNH đúng lúc vòng sáng chạm vòng vàng", "#ffd86a", -1.0, ""]
		"cong":
			if j["khoi"] > 0.0: return ["", "Nước đã rút: đất đứng yên %d giây" % ceili(j["khoi"]), "#8fe08f", -1.0, ""]
			if j["nghieng"] != Vector2.ZERO: return ["", "Đất nghiêng về phía " + {Vector2i(1, 0): "PHẢI", Vector2i(-1, 0): "TRÁI", Vector2i(0, 1): "DƯỚI", Vector2i(0, -1): "TRÊN"}[Vector2i(Vector2(j["nghieng"]).normalized().round())], "#ff9a7a", -1.0, ""]
			return ["", "Đứng trước vách núi, đợi ông ta húc thì né ngang", "#d8e8ff", -1.0, ""]
	return ["", "", "#ffffff", -1.0, ""]

func _elip(p: Vector2, r: Vector2, c: Color) -> void:
	a.draw_set_transform(p, 0.0, Vector2(1.0, r.y / r.x))
	a.draw_circle(Vector2.ZERO, r.x, c)
	a.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func vien_da(p: Vector2, he: String, k := 1.0) -> void:
	var c: Color = a.MAU_HE[he]
	a.draw_circle(p + Vector2(0, 2), 7.0 * k, Color("#1d1a26"))
	a.draw_circle(p, 6.0 * k, c)
	a.draw_circle(p - Vector2(2, 2) * k, 2.2 * k, c.lightened(0.6))

func ve_duoi() -> void:
	var j: Dictionary = a.job
	var t: float = a.clock
	match String(j.get("kind", "")):
		"lo":
			for d in j["da"]:
				a.draw_arc(d["pos"], 13.0 + sin(t * 5.0) * 2.0, 0, TAU, 24, Color("#ffe9a8"), 1.5)
				vien_da(d["pos"], d["he"])
			if a.carrying:
				a.draw_arc(j["pos"], 26.0 + sin(t * 5.0) * 2.0, 0, TAU, 28, Color("#ffe9a8"), 2.0)
		"duoi":
			_elip(Vector2(j["ong"]) + Vector2(-42, 8), Vector2(52, 28), Color(0.1, 0.08, 0.2, 0.42))
			for q in j["ao"]:
				if j["nuoc"] < 60.0:
					a.draw_arc(q, 30.0 + sin(t * 5.0) * 2.0, 0, TAU, 28, Color("#9fe8ff"), 2.0)
		"lap":
			for q in j["dong"]:
				a.game.art.draw(a, "dacuoi", Vector2(q) + Vector2(0, 8))
				if not a.carrying:
					a.draw_arc(q, 15.0 + sin(t * 5.0) * 2.0, 0, TAU, 24, Color("#ffe9a8"), 1.5)
			for q in j["ke"]:
				a.game.art.draw(a, "dacuoi", Vector2(q) + Vector2(0, 8), 0, 0, false, false, 1.3)
			var x := song_x()
			if x < 800.0:
				var y: float = a.ROOM.position.y - 20.0
				while y < a.ROOM.end.y + 20.0:
					var x2 := maxf(x, 694.0) if ke_chan(y) else x
					a.draw_rect(Rect2(x2, y, 830.0 - x2, 8.0), Color(0.22, 0.52, 0.82, 0.72))
					a.draw_rect(Rect2(x2 - 3.0 + sin(y * 0.3 + t * 5.0) * 2.0, y, 6.0, 8.0), Color(1, 1, 1, 0.85))
					y += 8.0
		"khoi":
			for i in 3:
				var l: Array = a.game.maps[a.game.room]["lach"][i]
				if j["mo"][i] >= 1.0:
					for n in range(1, l.size()):
						a.draw_line(Vector2(l[n - 1][0], l[n - 1][1]), Vector2(l[n][0], l[n][1]), Color("#3f8ac8"), 17.0)
					for n in range(1, l.size()):
						var p0 := Vector2(l[n - 1][0], l[n - 1][1])
						var p1 := Vector2(l[n][0], l[n][1])
						for m in 4:
							var q := p0.lerp(p1, fmod(t * 0.9 + m * 0.25, 1.0))
							a.draw_line(q, q + (p1 - p0).normalized() * 9.0, Color("#d8f4ff"), 2.0)
			_elip(j["pos"], Vector2(vung_lu(), vung_lu() * 0.8), Color(0.2, 0.5, 0.82, 0.5))
			for i in 3:
				if j["mo"][i] < 1.0:
					var q: Vector2 = j["cua"][i]
					a.game.art.draw(a, "dacuoi", q + Vector2(0, 7), 0, 0, false, false, 1.5)
					a.draw_arc(q, 22.0, 0, TAU, 28, Color("#ffe9a8"), 2.0)
					if j["mo"][i] > 0.0:
						a.draw_arc(q, 22.0, -PI / 2, -PI / 2 + TAU * j["mo"][i], 28, Color("#5ac8f0"), 4.0)
		"chong":
			for i in 4:
				var q: Vector2 = j["goc4"][i]
				var k: float = j["cao"][i] / 100.0
				_elip(q + Vector2(0, 8), Vector2(34.0 - 10.0 * k, 17.0 - 5.0 * k), Color(0.12, 0.12, 0.3, 0.65 - 0.4 * k))
				a.draw_arc(q, 26.0, 0, TAU, 30, Color("#ff7a5a") if k < 0.35 else Color("#ffe9a8", 0.7), 2.0)
		"nhip":
			var o: Vector2 = (h() + Vector2(j["pos"])) / 2.0
			a.draw_arc(o, 24.0, 0, TAU, 36, Color("#ffd23f"), 3.0)
			var r: float = 24.0 + maxf(-0.17, j["t"]) * 62.0
			a.draw_arc(o, r, 0, TAU, 40, Color("#8fe08f") if absf(j["t"]) <= LECH else Color(1, 1, 1, 0.8), 2.5)
		"cong":
			for q in j["go"]:
				var song: bool = a.foes.any(func(f: Dictionary) -> bool: return f["ai"] == "cong" and f["move"] == "song" and f["state"] in ["bao", "danh"])
				a.game.art.draw(a, "goda", Vector2(q) + Vector2(0, 26))
				if song:
					_elip(q, Vector2(GO + 3.0, (GO + 3.0) * 0.72), Color(0.4, 1.0, 0.5, 0.3 + 0.15 * sin(t * 8.0)))
			if j["nghieng"] != Vector2.ZERO:
				var d := Vector2(j["nghieng"]).normalized()
				for i in 18:
					var q: Vector2 = a.ROOM.position + Vector2(fposmod(i * 97.0 + d.x * t * 60.0, a.ROOM.size.x), fposmod(i * 61.0 + d.y * t * 60.0, a.ROOM.size.y))
					a.draw_line(q, q - d * 12.0, Color(0.75, 0.9, 1.0, 0.45), 2.0)

func ve_bao(f: Dictionary) -> void:            # bao don cua Cong Cong
	var p: Vector2 = f["pos"]
	if f["state"] == "bao":
		if f["move"] == "huc":
			a.draw_line(p, p + Vector2(f["dir"]) * 330.0, Color(1, 0.2, 0.1, 0.36 if f["t"] < 0.4 else 0.2), 42.0)
		elif f["move"] == "quet":
			a.draw_circle(p, QUET, Color(1, 0.2, 0.1, 0.16))
			a.draw_circle(p, QUET * (1.0 - f["t"] / 0.85), Color(1, 0.2, 0.1, 0.18))
			a.draw_arc(p, QUET, 0, TAU, 40, Color(1, 0.35, 0.2, 0.8), 2.0)
		else:
			var x: float = a.ROOM.position.x if f["ben"] > 0.0 else a.ROOM.end.x
			a.draw_rect(Rect2(x - 12.0, a.ROOM.position.y, 24.0, a.ROOM.size.y), Color(0.3, 0.7, 1.0, 0.35 + 0.2 * sin(a.clock * 14.0)))

func ve_tren() -> void:
	var j: Dictionary = a.job
	var t: float = a.clock
	match String(j.get("kind", "")):
		"lo", "lap":
			if a.carrying:
				if j.has("mang"):
					vien_da(h() + Vector2(0, -22), j["mang"])
				else:
					a.game.art.draw(a, "dacuoi", h() + Vector2(0, -14))
			if j["kind"] == "lap" and j["chim"] < 1.6:
				var k: float = 1.0 - j["chim"] / 1.6
				a.game.beast(a, "tinhve", Vector2(520.0 + 190.0 * k, a.ROOM.get_center().y - 60.0 * sin(PI * k)), t * 3.0)
		"duoi":
			var o: Vector2 = j["ong"]
			a.game.art.draw(a, "khoaphu", o + Vector2(0, 14), int(t * 8.0), 1, false, false, 1.8)
			a.draw_rect(Rect2(o + Vector2(-18, -42), Vector2(36, 5)), Color("#1d1a26"))
			a.draw_rect(Rect2(o + Vector2(-17, -41), Vector2(34.0 * clampf(j["khat"] / 100.0, 0.0, 1.0), 3)), Color("#ff6a3a"))
			a.draw_rect(Rect2(h() + Vector2(-10, -26), Vector2(20, 4)), Color("#1d1a26"))
			a.draw_rect(Rect2(h() + Vector2(-9, -25), Vector2(18.0 * j["nuoc"] / 100.0, 2)), Color("#6fd0ff"))
			var m: Vector2 = a.game.cam + Vector2(446, 92 + sin(t) * 3.0)      # mat troi chay truoc mat
			for i in 10:
				a.draw_line(m + Vector2.from_angle(t * 0.4 + i * TAU / 10.0) * 20.0, m + Vector2.from_angle(t * 0.4 + i * TAU / 10.0) * 27.0, Color("#ffb03a"), 3.0)
			a.draw_circle(m, 17.0, Color("#ffd84a"))
			a.draw_circle(m - Vector2(3, 3), 11.0, Color("#fff0a0"))
		"chong":
			for i in 4:
				var k: float = j["cao"][i] / 100.0
				var q: Vector2 = Vector2(j["goc4"][i]) + Vector2(0, -26.0 - 52.0 * k)
				a.game.art.draw(a, "may1" if i % 2 else "may2", q + Vector2(sin(t * 30.0) if k < 0.35 else 0.0, 16), 0, 0, false, false, 1.35, Color(1.0, 0.72, 0.66, 0.92) if k < 0.35 else Color(0.8, 0.86, 1.0, 0.8))
				a.draw_rect(Rect2(Vector2(j["goc4"][i]) + Vector2(-16, 26), Vector2(32, 4)), Color("#1d1a26"))
				a.draw_rect(Rect2(Vector2(j["goc4"][i]) + Vector2(-15, 27), Vector2(30.0 * k, 2)), Color("#ff7a5a") if k < 0.35 else Color("#9fc8ff"))
		"cong":
			for f in a.foes:
				if f["ai"] == "cong" and f["move"] == "song" and f["state"] == "danh":
					var x := song_boss(f)
					var s: float = f["ben"]
					for i in 5:
						a.draw_rect(Rect2(x - s * (i * 13.0) - 7.0, a.ROOM.position.y - 12.0, 14.0, a.ROOM.size.y + 24.0), Color(0.2, 0.5, 0.85, 0.66 - i * 0.12))
					var y: float = a.ROOM.position.y - 12.0
					while y < a.ROOM.end.y + 12.0:
						a.draw_circle(Vector2(x + s * 5.0 + sin(y * 0.4 + t * 9.0) * 3.0, y), 5.0, Color(1, 1, 1, 0.85))
						y += 9.0
