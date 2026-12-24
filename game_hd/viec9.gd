extends RefCounted
# Chuong 9: bay viec rieng cua Mien Tien va tran cuoi voi Lao Do.
# a = arena. Moi viec la mot "kind", cung cach goi nhu viec8.gd.

const VIEC := ["denben", "thansen", "namngon", "mongke", "cauca", "khaison", "donhon", "laodo"]
const SEN := ["ngosen", "lasen", "hoasen"]
const TEN_SEN := {"ngosen": "NGÓ SEN", "lasen": "LÁ SEN", "hoasen": "HOA SEN"}
const LOI_SEN := ["Ngó sen làm xương.", "Lá sen làm áo.", "Hoa sen làm mặt.", "Ngó sen nối tay chân.", "Lá sen che lưng.", "Bông cuối, đặt vào chỗ trái tim."]
const NGON := ["Ngón Cái", "Ngón Trỏ", "Ngón Giữa", "Ngón Áp Út", "Ngón Út"]
const DOI := ["Mười tám tuổi. Đi rồi về thật.", "Hai mươi. Có người đợi ở đầu dốc.", "Hai lăm. Đứa đầu lòng khóc cả đêm.", "Ba mươi. Dựng thêm gian bếp cho bà.", "Bốn mươi. Con bé hỏi: rồi sao nữa bố?", "Năm mươi. Tóc bạc, gùi treo trên vách.", "Bảy mươi. Chân đau, vẫn ra xem trời.", "Tám mươi. Bà vẫn ngồi đó, vẫn kể nửa chuyện."]
const KHE := 0.75                # nua goc ho cua khien chot nui
const DEN := 34.0                # quang den cua quy sai
const TEN_DOAN := ["Đoạn một: NHẠI", "Đoạn hai: XÓA HỒI KẾT", "Đoạn ba: NHỎ DẦN"]
# cau cuoi cua tung nguoi, doc len de giu chuyen lai
const CUOI := {"coc": "Rồi mưa về, đồng lại xanh.", "cua": "Rồi cua về hang, ruộng đầy nước.", "ong": "Rồi ong có hoa mà đậu.", "gau": "Rồi gấu ngủ một giấc hết mùa đông.", "cop": "Rồi cọp thôi gầm, ngồi nghe.",
	"giong": "Rồi Gióng cởi giáp, bay về trời.", "son": "Rồi nước rút, núi vẫn đứng.", "thien": "Rồi ta được nghe tiếng gà.", "chungquy": "Rồi bài nào cũng có người đọc hết.", "vuongthat": "Rồi ta về bổ củi cho vợ.", "vuongsinh": "Rồi ta soi gương, thấy mình.",
	"thanhdanh": "Rồi thằng bé tỉnh dậy, đòi ăn.", "duoinien": "Rồi cả xóm mở cửa chúc nhau.", "bachxa": "Rồi tháp đổ, ta về nhà.", "chucanh": "Rồi hai cánh bướm bay cùng.", "mato": "Rồi thuyền nào cũng thấy bến.", "natra": "Rồi ta tự đóng thân mình, tự đứng.",
	"ngokhong": "Rồi lão Tôn ra khỏi núi, đi thỉnh kinh.", "dongtan": "Rồi nồi kê chín, mời nhau ăn.", "khuongtn": "Rồi có người tới bờ sông, hỏi chuyện.", "tramhuong": "Rồi núi mở, mẹ bước ra.", "thietquai": "Rồi ta chống nạng, đi khắp thiên hạ."}
var a
var mau_cu := 0.0

func co() -> bool:
	return String(a.job.get("kind", "")) in VIEC

func h() -> Vector2:
	return a.hero["pos"]

func noi(p: Vector2, s: String, c: String, t := 1.2, k := 11) -> void:
	a.pop(p, s, Color(c), t, k)

func giua(s: String, c: String, t := 2.2, k := 12, y := 200.0) -> void:
	noi(a.game.cam + Vector2(204, y), s, c, t, k)      # lech trai cho khoi nam duoi nut chieu

func _o(p: Vector2) -> Vector2:          # o trong gan nhat trong san
	return a.v8._o(p)

func _cho_trong(xa := 0.0) -> Vector2:
	return a.v8._cho_trong(xa)

func _trung() -> bool:                   # Khoi vua mat mau nhip nay
	var x: float = a.stats.get("taken", 0.0)
	var r: bool = x > mau_cu
	mau_cu = x
	return r

func cham() -> float:                    # trong giac mong, gia dan nen di cham dan
	return 1.0 - 0.055 * a.job["i"] if a.job.get("kind", "") == "mongke" else 1.0

func bat() -> void:
	var j: Dictionary = a.job
	mau_cu = a.stats.get("taken", 0.0)
	match String(j.get("kind", "")):
		"denben": j.merge({"ve": 0, "need": 4, "mat": 0, "th": [], "nghi": 1.2, "tat": 0.0, "gio": 0.0, "gio_t": 2.0, "ra": 0})
		"thansen":
			j.merge({"done": 0, "need": 6, "cam": "", "heo": 0.0, "hong": 0, "loai": [], "song": [], "song_t": 3.0, "nhac": 0.0})
			_rai_sen()
		"namngon":
			j.merge({"vong": 0, "sai": 0, "ds": [], "st": "nghe", "t": 1.2, "i": 0, "sang": -1, "dung": 0.0, "o": -1, "cu": -1})
			_xep_ngon()
		"mongke": j.merge({"i": 0, "lo": 0, "pos": _cho_trong(90.0), "t": 9.0, "max": 9.0, "bong": Vector2(j["mid"]) + Vector2(-190, 60), "nghi": 0.0, "hoa": 2.0})
		"cauca": j.merge({"im": 0.0, "t": 2.4, "gia": [], "dong": 0, "n": 0, "ngoi": false, "that": 0.0})
		"khaison":
			j.merge({"pha": 0, "need": j["chot"].size(), "nhac": 0.0})
			for i in j["chot"].size():
				a._spawn("chotda", j["chot"][i])
				a.foes[-1].merge({"goc": TAU * i / 3.0, "cho9": j["chot"][i], "quay": [0.8, -0.95, 1.1][i % 3], "t": 2.0 + i, "no": 0.0}, true)
		"donhon":
			j.merge({"done": 0, "need": 3, "bi": 0, "soi": 0.0, "sai": []})
			for i in j["canh"].size():
				j["sai"].append({"pos": Vector2(j["canh"][i][0]), "k": 1, "dir": Vector2.DOWN, "nghi": 0.3 * i})
		"laodo": j.merge({"nhai": [], "nhai_t": 0.0, "st_cu": "", "xoa": 0.0, "xoa_t": 1.0, "cho": [], "lot": 0.0, "nhac": 0.0, "trang": 0.0, "hoi_t": 1.0, "hoi_n": 0})

func step(dt: float) -> void:
	match String(a.job["kind"]):
		"denben": _denben(dt)
		"thansen": _thansen(dt)
		"namngon": _namngon(dt)
		"mongke": _mongke(dt)
		"cauca": _cauca(dt)
		"khaison": _khaison(dt)
		"donhon": _donhon(dt)
		"laodo": _laodo(dt)

func _trong_khe(f: Dictionary, p: Vector2) -> bool:
	return absf(wrapf((p - Vector2(f["pos"])).angle() - f["goc"], -PI, PI)) < KHE

# sat thuong co doi theo luat cua viec khong; -1 = don nay khong tinh
func nhan(f: Dictionary) -> float:
	var j: Dictionary = a.job
	match String(j.get("kind", "")):
		"khaison":
			if f["kind"] == "chotda":
				if a.in_ally:
					return 0.2
				if _trong_khe(f, h()):
					return 1.3
				if a.clock > j["nhac"]:
					j["nhac"] = a.clock + 1.1
					a.game.sfx("trung")
					noi(Vector2(f["pos"]) + Vector2(0, -40), "Keng! Khiên chặn. Vòng qua KHE HỞ!", "#ff9a7a", 1.1, 11)
				return -1.0
		"laodo":
			if f["kind"] != "laodo":
				return 1.0
			if j["xoa"] > 0.0:
				if not a.in_ally and a.clock > j["nhac"]:
					j["nhac"] = a.clock + 1.5
					noi(Vector2(f["pos"]) + Vector2(0, -44), "Chữ vừa viết đã bị xóa. Đi giữ CÂU CUỐI trước!", "#ff9a7a", 1.4, 11)
				return -1.0
			return 1.6 if j["lot"] > 0.0 else 1.0
	return 1.0

# ---------- Ma To: cam den dan thuyen ve ben ----------
func _denben(dt: float) -> void:
	var j: Dictionary = a.job
	j["tat"] = maxf(0.0, j["tat"] - dt)
	if _trung():
		j["tat"] = 1.4
		noi(h() + Vector2(0, -34), "Đèn chao, tắt mất!", "#ff9a7a", 1.0, 11)
	j["gio_t"] -= dt
	if j["gio_t"] <= 0.0:
		j["gio_t"] = randf_range(2.2, 3.6)
		j["gio"] = randf_range(-12.0, 12.0)
	j["nghi"] -= dt
	if j["nghi"] <= 0.0 and j["th"].size() < (1 if j["ve"] < 2 else 2):
		j["nghi"] = 5.0
		j["ra"] += 1
		j["th"].append({"pos": Vector2(clampf(h().x + randf_range(-130.0, 130.0), a.ROOM.position.x + 50, a.ROOM.end.x - 50), a.ROOM.position.y - 26.0), "lat": false, "chim": 0.0})
	for t in j["th"].duplicate():
		if t["chim"] > 0.0:
			t["chim"] -= dt
			if t["chim"] <= 0.0:
				j["th"].erase(t)
			continue
		var p: Vector2 = t["pos"]
		var x: float = p.x + j["gio"] * dt
		if j["tat"] <= 0.0:
			var x2 := move_toward(x, h().x, 46.0 * dt)
			t["lat"] = x2 < x
			x = x2
		t["pos"] = Vector2(clampf(x, a.ROOM.position.x + 10, a.ROOM.end.x - 10), p.y + 20.0 * dt)
		for q in j["da"]:
			if Vector2(t["pos"]).distance_to(q) < 22.0:
				t["chim"] = 1.6
				j["mat"] += 1
				a.shake = 0.25
				a.game.sfx("dau")
				noi(q + Vector2(0, -30), "Thuyền va đá ngầm! (%d/3)" % j["mat"], "#ff9a7a", 1.6, 12)
				if j["mat"] >= 3:
					a._end(false)
					return
				break
		if t["chim"] <= 0.0 and t["pos"].y > j["bo"]:
			j["th"].erase(t)
			j["ve"] += 1
			a._sig("n_hoa", t["pos"], 50.0, 0.8)
			a.game.sfx("goi")
			noi(Vector2(t["pos"]) + Vector2(0, -34), ["Một thuyền. Hai anh em ôm nhau trên cát.", "Hai thuyền. Người ta gọi tên nhau trong mưa.", "Ba thuyền. Còn thuyền của cha.", "Đủ cả! Thuyền của cha về rồi!"][j["ve"] - 1] + " (%d/4)" % j["ve"], "#ffe9a8", 2.0, 12)
			if j["ve"] >= j["need"]:
				a._end(true)
				return
	a._them("magio", 1 if j["ve"] < 2 else 2, 7.0, dt)

# ---------- Na Tra: than sen ----------
func _rai_sen() -> void:                 # moi loai hai cho, doi cho sau moi lan dat len ban tho
	var ds := SEN + SEN
	ds.shuffle()
	a.job["loai"] = ds

func _roi_sen(s: String) -> bool:
	var j: Dictionary = a.job
	j["cam"] = ""
	j["hong"] += 1
	a.game.sfx("dau")
	noi(h() + Vector2(0, -34), "%s (%d/4)" % [s, j["hong"]], "#ff9a7a", 1.4, 11)
	if j["hong"] >= 4:
		a._end(false)
		return true
	return false

func _thansen(dt: float) -> void:
	var j: Dictionary = a.job
	var can: String = SEN[j["done"] % 3]
	if j["cam"] == "":
		for i in j["sen"].size():
			if h().distance_to(j["sen"][i]) < 20.0:
				if j["loai"][i] == can:
					j["cam"] = can
					j["heo"] = 6.5
					a.game.sfx("nhat")
					noi(h() + Vector2(0, -30), "Hái được %s! Đem về bàn thờ, kẻo héo." % TEN_SEN[can].to_lower(), "#8fe08f", 1.2, 11)
				elif a.clock > j["nhac"]:
					j["nhac"] = a.clock + 1.2
					noi(h() + Vector2(0, -30), "Đây là %s. Lúc này cần %s." % [TEN_SEN[j["loai"][i]].to_lower(), TEN_SEN[can]], "#ffe9a8", 1.2, 11)
	else:
		j["heo"] -= dt
		if j["heo"] <= 0.0 and _roi_sen("Sen héo mất rồi! Hái lại."):
			return
		elif j["cam"] != "" and h().distance_to(j["mid"]) < 26.0:
			j["cam"] = ""
			noi(Vector2(j["mid"]) + Vector2(0, -44), LOI_SEN[j["done"]] + " (%d/6)" % (j["done"] + 1), "#ffb0c8", 1.9, 12)
			j["done"] += 1
			a._sig("n_moc", j["mid"], 40.0, 0.7)
			a.game.sfx("goi")
			if j["done"] >= j["need"]:
				a._end(true)
				return
			_rai_sen()
	j["song_t"] -= dt
	if j["song_t"] <= 0.0:                # song Long Vuong: mot buc tuong nuoc co mot khe ho
		j["song_t"] = maxf(3.4, 5.4 - 0.35 * j["done"])
		var tr: bool = randf() < 0.5
		j["song"].append({"x": a.ROOM.position.x if tr else a.ROOM.end.x, "v": 1.0 if tr else -1.0, "bao": 1.0, "khe": randf_range(a.ROOM.position.y + 45, a.ROOM.end.y - 45), "trung": false})
	for s in j["song"].duplicate():
		if s["bao"] > 0.0:
			s["bao"] -= dt
			continue
		s["x"] += s["v"] * 105.0 * dt
		if not s["trung"] and absf(h().x - s["x"]) < 11.0 and absf(h().y - s["khe"]) > 34.0:
			s["trung"] = true
			var ne: bool = a.hero["state"] == "ne"
			a.hit_hero(11.0, Vector2(s["v"], 0), "")
			if not ne and j["cam"] != "" and _roi_sen("Sóng cuốn mất cành sen!"):
				return
		if s["x"] < a.ROOM.position.x - 8.0 or s["x"] > a.ROOM.end.x + 8.0:
			j["song"].erase(s)
	a._them("cuatuong", 1, 6.5, dt)

# ---------- Ngo Khong: nam ngon tay da ----------
func _xep_ngon() -> void:
	var j: Dictionary = a.job
	j["ds"] = []
	for i in 3 + j["vong"]:
		var k := randi() % 5
		while not j["ds"].is_empty() and k == j["ds"][-1]:
			k = randi() % 5
		j["ds"].append(k)
	_nghe_lai()

func _nghe_lai() -> void:
	a.job.merge({"st": "nghe", "t": 1.0, "i": 0, "sang": -1, "dung": 0.0, "o": -1, "cu": -1}, true)

func _namngon(dt: float) -> void:
	var j: Dictionary = a.job
	if j["st"] == "nghe":
		if not a.foes.is_empty():
			j["t"] = 0.8
			j["sang"] = -1
			j["i"] = 0
			return
		j["t"] -= dt
		if j["t"] > 0.0:
			return
		if j["sang"] >= 0:                # tat giua hai nhip
			j["sang"] = -1
			j["i"] += 1
			j["t"] = 0.22
			if j["i"] >= j["ds"].size():
				j["st"] = "cham"
				j["i"] = 0
				giua("Tới lượt mình: đi lại đúng thứ tự vừa sáng.", "#8fe08f", 2.0, 12)
			return
		j["sang"] = j["ds"][j["i"]]
		j["t"] = 0.62
		a.game.sfx("goi")
		noi(Vector2(j["ngon"][j["sang"]]) + Vector2(0, -34), "%d" % (j["i"] + 1), "#ffd86a", 0.6, 16)
		return
	var o := -1
	for i in 5:
		if h().distance_to(j["ngon"][i]) < 22.0:
			o = i
	if o != j["o"]:
		j["o"] = o
		j["dung"] = 0.0
		if o < 0:
			j["cu"] = -1
	if o < 0 or o == j["cu"]:
		return
	j["dung"] += dt
	if j["dung"] < 0.38:
		return
	j["dung"] = 0.0
	j["cu"] = o
	if o == j["ds"][j["i"]]:
		j["i"] += 1
		a._fx("vong", j["ngon"][o], 30.0, 0.4, {"col": Color("#ffd86a")})
		a.game.sfx("nhat")
		noi(Vector2(j["ngon"][o]) + Vector2(0, -34), "%s! %d/%d" % [NGON[o], j["i"], j["ds"].size()], "#ffd86a", 0.9, 12)
		if j["i"] < j["ds"].size():
			return
		j["vong"] += 1
		a._sig("n_kim", j["mid"], 70.0, 0.9)
		if j["vong"] >= 3:
			a._end(true)
			return
		giua(["“Còn nghe được đấy. Lão Tôn kể tiếp đây.”", "“Chưa ai nghe tới đoạn này. Đoạn này… lão thua.”"][j["vong"] - 1], "#ffe9a8", 2.4, 13)
		a._spawn("khilong", _cho_trong(90.0))
		_xep_ngon()
		return
	j["sai"] += 1
	a.game.sfx("dau")
	giua("Nhầm rồi! “Ngươi không nghe lão Tôn nói!” (%d/4)" % j["sai"], "#ff9a7a", 1.8, 12)
	if j["sai"] >= 4:
		a._end(false)
		return
	for i in 2:
		a._spawn("khilong", _cho_trong(80.0))
	_nghe_lai()

# ---------- La Dong Tan: giac mong ke vang ----------
func _mongke(dt: float) -> void:
	var j: Dictionary = a.job
	j["nghi"] = maxf(0.0, j["nghi"] - dt)
	j["t"] -= dt
	if h().distance_to(j["pos"]) < 20.0:
		noi(h() + Vector2(0, -36), DOI[j["i"]], "#ffe9a8", 2.4, 12)
		j["i"] += 1
		a._sig("n_tho", j["pos"], 30.0, 0.6)
		a.game.sfx("goi")
		if j["i"] >= DOI.size():
			a._end(true)
			return
		_nho_moi()
	elif j["t"] <= 0.0:
		j["lo"] += 1
		noi(Vector2(j["pos"]) + Vector2(0, -24), "Quên mất một đoạn đời… (%d/3)" % j["lo"], "#ff9a7a", 1.8, 12)
		if j["lo"] >= 3:
			a._end(false)
			return
		_nho_moi()
	var v: Vector2 = h() - Vector2(j["bong"])      # bong chieu duoi theo, khong danh duoc
	if j["nghi"] <= 0.0:
		j["bong"] = Vector2(j["bong"]) + v.normalized() * (40.0 + 1.5 * j["i"]) * dt
		if v.length() < 24.0:
			j["nghi"] = 1.8
			a.hit_hero(12.0, v, "")
			noi(h() + Vector2(0, -36), "Bóng chiều chạm vào vai, lạnh.", "#c9b8ff", 1.2, 11)
	j["hoa"] -= dt
	if j["hoa"] <= 0.0:
		j["hoa"] = 2.1 - 0.1 * j["i"]
		a.zones.append({"pos": h(), "r": 22.0, "t": 0.95, "max": 0.95, "dmg": 8.0, "col": Color("#c88aa8"), "after": 0.3})

func _nho_moi() -> void:
	var j: Dictionary = a.job
	j["pos"] = _cho_trong(110.0)
	j["max"] = 8.0 + 0.35 * j["i"]
	j["t"] = j["max"]

# ---------- Khuong Tu Nha: cau luoi thang ----------
func _cauca(dt: float) -> void:
	var j: Dictionary = a.job
	var ngoi: bool = h().distance_to(j["cho"]) < 18.0
	var im: bool = ngoi and a.move.length() < 0.1 and a.hero["state"] == ""
	if im:
		j["im"] = minf(100.0, j["im"] + 4.6 * dt)
	if j["ngoi"] and not ngoi and j["that"] <= 0.0:      # bo cho khi khong co gi nguy hiem
		j["dong"] += 1
		j["im"] = maxf(0.0, j["im"] - 12.0)
		noi(h() + Vector2(0, -34), "“Chưa có gì mà đã đứng dậy.” Mất kiên nhẫn!", "#ff9a7a", 1.4, 11)
	j["ngoi"] = ngoi
	j["that"] = maxf(0.0, j["that"] - dt)
	for g in j["gia"].duplicate():
		g["t"] -= dt
		if g["t"] <= 0.0:
			j["gia"].erase(g)
	j["t"] -= dt
	if j["t"] <= 0.0:
		j["n"] += 1
		j["t"] = randf_range(1.9, 2.8)
		if j["n"] % 3 == 0 or randf() < 0.25:      # ca lon quay that
			j["that"] = 1.9
			a.zones.append({"pos": Vector2(j["cho"]), "r": 27.0, "t": 1.0, "max": 1.0, "dmg": 15.0, "col": Color("#ff4a3a"), "after": 0.3})
			a.game.sfx("vung")
			noi(Vector2(j["cho"]) + Vector2(0, -44), "Vòng ĐỎ: cá quẫy thật! Né!", "#ff7a5a", 0.9, 12)
		else:
			j["gia"].append({"t": 1.1, "max": 1.1})
	if j["im"] >= 100.0:
		a._end(true)

# ---------- Tram Huong: ba chot nui ----------
func _khaison(dt: float) -> void:
	var j: Dictionary = a.job
	var con: int = a.foes.filter(func(f: Dictionary) -> bool: return f["kind"] == "chotda").size()
	if j["need"] - con > j["pha"]:
		j["pha"] = j["need"] - con
		a.shake = 0.4
		a.game.am("no")
		giua(["Chốt thứ nhất vỡ! Đèn của mẹ lóe lên trong núi.", "Chốt thứ hai vỡ! Nghe thấy tiếng người gọi.", "Chốt cuối vỡ! Núi nứt làm đôi!"][j["pha"] - 1], "#8fe08f", 2.0, 13)
		if con == 0:
			a._end(true)
			return
	a._them("thienbinh", 1 + con, 7.0, dt)

# ---------- Ly Thiet Quai: dua hon ve xac ----------
func _soi_den(s: Dictionary) -> Vector2:
	return Vector2(s["pos"]) + Vector2(s["dir"]) * 22.0

func _donhon(dt: float) -> void:
	var j: Dictionary = a.job
	if not a.carrying and h().distance_to(j["a"]) < 22.0:
		a.carrying = true
		noi(h() + Vector2(0, -30), "Đốm hồn đậu vào lòng tay. Khẽ thôi.", "#9fe8ff", 1.2, 11)
	elif a.carrying and h().distance_to(j["b"]) < 24.0:
		a.carrying = false
		j["done"] += 1
		a._sig("n_thuy", j["b"], 34.0, 0.7)
		a.game.sfx("goi")
		noi(Vector2(j["b"]) + Vector2(0, -34), ["Ngón tay khẽ động.", "Ngực phập phồng rồi.", "Mắt mở ra!"][j["done"] - 1] + " (%d/3)" % j["done"], "#8fe08f", 1.8, 12)
		if j["done"] >= j["need"]:
			a._end(true)
			return
	var thay := false
	for i in j["sai"].size():
		var s: Dictionary = j["sai"][i]
		if s["nghi"] > 0.0:
			s["nghi"] -= dt
		else:
			var dich: Vector2 = j["canh"][i][s["k"]]
			s["dir"] = (dich - Vector2(s["pos"])).normalized()
			s["pos"] = Vector2(s["pos"]).move_toward(dich, (38.0 + 4.0 * j["done"]) * dt)
			if Vector2(s["pos"]).distance_to(dich) < 1.0:
				s["k"] = 1 - s["k"]
				s["nghi"] = 0.7
				s["dir"] = (Vector2(j["canh"][i][s["k"]]) - dich).normalized()
		if h().distance_to(_soi_den(s)) < DEN and a.hero["state"] != "ne":
			thay = true
	j["soi"] = minf(1.0, j["soi"] + dt / 0.55) if thay else maxf(0.0, j["soi"] - dt * 2.0)
	if j["soi"] < 1.0:
		return
	j["soi"] = 0.0
	j["bi"] += 1
	a.carrying = false
	a.game.sfx("dau")
	a.game.lop.hien("tan", h(), 0.5, {"kind": "", "r": 16.0, "he": "Thủy", "col": Color("#9fe8ff")})
	a.hero["pos"] = Vector2(j["a"]) + Vector2(-4, 26)
	noi(h() + Vector2(0, -34), "“Hồn lạc! Quay về chỗ cũ!” (%d/4)" % j["bi"], "#ff9a7a", 1.8, 12)
	if j["bi"] >= 4:
		a._end(false)

# ---------- tran cuoi: Lao Do ----------
func _boss() -> Dictionary:
	for f in a.foes:
		if f["kind"] == "laodo":
			return f
	return {}

func _ban() -> Array:                    # bon nguoi doc cau cuoi: ban di theo truoc, roi toi danh sach goi
	var ds: Array = a.game.st["party"] + a.game.st["call"].filter(func(k: String) -> bool: return CUOI.has(k))
	for k in ["coc", "gau", "cop", "cua"]:
		if not k in ds:
			ds.append(k)
	return ds.slice(0, 4)

func cau_cuoi(id: String) -> String:
	return CUOI.get(id, "Rồi %s được về nhà." % a.FRIENDS[id]["name"])

func goi(id: String) -> void:            # goi ban trong luc hoi ket dang bi xoa: ban ay giu ho mot cau
	if String(a.job.get("kind", "")) != "laodo" or a.job["xoa"] <= 0.0:
		return
	for c in a.job["cho"]:
		if c["doc"] < 1.0:
			c["id"] = id
			c["doc"] = 1.0
			_giu(c)
			return

func _giu(c: Dictionary) -> void:
	a.stats["giu"] = a.stats.get("giu", 0) + 1
	a._sig("k_noi", c["pos"], 34.0, 0.8)
	a.game.sfx("goi")
	noi(Vector2(c["pos"]) + Vector2(0, -40), "“%s”" % cau_cuoi(c["id"]), "#ffe9a8", 2.6, 11)

func _xoa_ket(f: Dictionary) -> void:
	var j: Dictionary = a.job
	j["xoa"] = 14.0
	j["nhai"] = []
	j["trang"] = 0.0
	f["pos"] = _o(Vector2(j["mid"]) + Vector2(0, -30))
	f["state"] = "rest"
	f["t"] = 1.0
	j["cho"] = []
	var ds := _ban()
	for i in ds.size():
		j["cho"].append({"id": ds[i], "pos": _o(Vector2(j["mid"]) + [Vector2(-160, -46), Vector2(160, -46), Vector2(-150, 72), Vector2(150, 72)][i]), "doc": 0.0})
	a.stats["xoa"] = a.stats.get("xoa", 0) + 1
	a.shake = 0.3
	giua(["“Chuyện nào chẳng thế, bỏ câu cuối đi là không ai phải khóc.”", "“Xóa đi. Để mai kể tiếp.”", "“Đừng đọc nữa. Đọc hết là hết đấy.”"][(a.stats["xoa"] - 1) % 3], "#e8dcc0", 2.6, 13, 180.0)
	noi(a.game.cam + Vector2(204, 204), "Đứng cạnh từng NGƯỜI BẠN giữ câu cuối, hoặc GỌI BẠN!", "#ff9a7a", 2.6, 11)

func _laodo(dt: float) -> void:
	var j: Dictionary = a.job
	var f := _boss()
	j["lot"] = maxf(0.0, j["lot"] - dt)
	j["nhai_t"] = maxf(0.0, j["nhai_t"] - dt)
	if f.is_empty() or f.has("quy"):
		j["nhai"] = []
		return
	f["to"] = [1.25, 1.15, 0.0][f["phase"] - 1] if f["phase"] < 3 else lerpf(0.6, 1.1, clampf(f["hp"] / f["max"] * 3.0, 0.0, 1.0))
	# nhai: don nao cua Khoi cung duoc lam lai, dung cho Khoi vua dung
	var st: String = a.hero["state"]
	if st in ["chem", "chieu"] and j["st_cu"] != st and j["nhai_t"] <= 0.0 and j["xoa"] <= 0.0 and f["stun"] <= 0.0 and j["lot"] <= 0.0:
		j["nhai_t"] = [1.5, 2.2, 1.8][f["phase"] - 1]
		j["nhai"].append({"pos": h(), "dir": Vector2(a.hero["dir"]), "t": 0.9})
		a.zones.append({"pos": h() + Vector2(a.hero["dir"]) * 12.0, "r": 27.0, "t": 0.9, "max": 0.9, "dmg": f["dmg"] * 0.75, "col": Color("#b8a8d8"), "after": 0.3, "de": "laodo"})
		a.stats["nhai"] = a.stats.get("nhai", 0) + 1
	j["st_cu"] = st
	for n in j["nhai"].duplicate():
		n["t"] -= dt
		if n["t"] <= -0.25:
			j["nhai"].erase(n)
	if j["xoa"] > 0.0:
		_dang_xoa(f, dt)
	elif f["phase"] >= 2 and f["stun"] <= 0.0 and f["state"] == "rest" and j["lot"] <= 0.0:
		j["xoa_t"] -= dt
		if j["xoa_t"] <= 0.0:
			_xoa_ket(f)
	if f["phase"] >= 3:
		j["hoi_t"] -= dt
		if j["hoi_t"] <= 0.0:
			j["hoi_t"] = 6.5
			j["hoi_n"] += 1
			noi(Vector2(f["pos"]) + Vector2(0, -44), ["“Hết rồi thì ta đi đâu?”", "“Ta chỉ sống ở đoạn giữa.”", "“Kể chậm thôi. Chậm thôi…”", "“Cậu không sợ hết à?”"][(j["hoi_n"] - 1) % 4], "#e8dcc0", 2.4, 12)

func _dang_xoa(f: Dictionary, dt: float) -> void:
	var j: Dictionary = a.job
	j["xoa"] -= dt
	var du := true
	for c in j["cho"]:
		if c["doc"] >= 1.0:
			continue
		if h().distance_to(c["pos"]) < 26.0:
			c["doc"] = minf(1.0, c["doc"] + dt / 0.95)
			if c["doc"] >= 1.0:
				_giu(c)
				continue
		else:
			c["doc"] = maxf(0.0, c["doc"] - dt * 0.4)
		du = false
	j["trang"] -= dt
	if j["trang"] <= 0.0:
		j["trang"] = 1.15
		a.zones.append({"pos": h(), "r": 21.0, "t": 0.85, "max": 0.85, "dmg": f["dmg"] * 0.6, "col": Color("#f4ecd8"), "after": 0.3, "de": "laodo"})
	if du:
		j["xoa"] = 0.0
		j["xoa_t"] = 13.0
		j["lot"] = 6.0
		f["stun"] = 3.0
		f["state"] = "rest"
		f["t"] = 1.0
		a.shake = 0.35
		giua("Đủ bốn câu cuối! Trang trắng lại có chữ. Đánh đi!", "#8fe08f", 2.2, 13)
	elif j["xoa"] <= 0.0:
		j["xoa"] = 0.0
		j["xoa_t"] = 11.0
		f["hp"] = minf(f["max"], f["hp"] + f["max"] * 0.07)
		a.shake = 0.4
		a.hit_hero(f["dmg"] * 1.3, h() - Vector2(f["pos"]), "laodo")
		giua("Câu cuối bị xóa mất. Lão cười, vết thương liền lại.", "#ff9a7a", 2.0, 12)

func boss(f: Dictionary, dt: float) -> void:
	var j: Dictionary = a.job
	if f["kind"] == "chotda":            # chot nui: dung yen, khien xoay, thinh thoang giam dat
		f["pos"] = f["cho9"]
		f["goc"] = wrapf(f["goc"] + f["quay"] * dt, -PI, PI)
		if f["t"] <= 0.0:
			f["t"] = 3.4
			if h().distance_to(f["pos"]) < 90.0:
				a.zones.append({"pos": Vector2(f["pos"]) + (h() - Vector2(f["pos"])).limit_length(34.0), "r": 27.0, "t": 0.8, "max": 0.8, "dmg": f["dmg"], "col": Color("#ffb04a"), "after": 0.3})
		return
	var p: Vector2 = f["pos"]
	var to := h() - p
	if j["xoa"] > 0.0:
		f["state"] = "rest"
		f["t"] = 1.0
		f["dir"] = to.normalized()
		return
	match String(f["state"]):
		"rest", "duoi":
			f["dir"] = to.normalized()
			if to.length() > 100.0:
				f["pos"] = a.slide(p, to.normalized() * f["spd"] * (1.0 if f["phase"] < 3 else 1.25) * dt)
			if f["t"] > 0.0:
				return
			f["n"] += 1
			var ds: Array = [["quat", "trang", "gap"], ["gap", "chu", "quat", "trang"], ["trang", "quat", "chu", "gap", "nghi"]][f["phase"] - 1]
			f["move"] = ds[(f["n"] - 1) % ds.size()]
			f["did"] = false
			if f["move"] == "nghi":      # ngoi thup xuong mot luc: cho de danh
				f["state"] = "rest"
				f["t"] = 2.6
				noi(p + Vector2(0, -40), "Lão ngồi thụp xuống, ôm quyển sách.", "#c9b8ff", 1.6, 11)
				return
			f["state"] = "bao"
			f["t"] = {"quat": 0.8, "trang": 0.7, "gap": 0.95, "chu": 0.6}[f["move"]]
			if f["move"] == "gap":
				f["dich"] = h()
		"bao":
			if f["move"] in ["quat", "trang"] and f["t"] > 0.3:
				f["dir"] = to.normalized()
			if f["t"] > 0.0:
				return
			f["state"] = "danh"
			f["t"] = 0.32
			a.game.sfx("vung")
			match String(f["move"]):
				"trang":
					var so: int = 5 + f["phase"]
					for i in so:
						a.shots.append({"pos": p, "v": Vector2(f["dir"]).rotated((i - (so - 1) / 2.0) * 0.26) * (120.0 + 10.0 * f["phase"]), "dmg": roundf(f["dmg"] * 0.65), "t": 2.0, "de": "laodo"})
				"chu":
					for i in 5 + f["phase"]:
						var t: float = 0.85 + i * 0.12
						a.zones.append({"pos": h() if i == 0 else _cho_trong(), "r": 22.0, "t": t, "max": t, "dmg": f["dmg"] * 0.8, "col": Color("#3a3058"), "after": 0.4, "de": "laodo"})
		"danh":
			if not f["did"]:
				var o: Vector2 = h() - Vector2(f.get("dich", p))
				if f["move"] == "quat" and to.length() < 108.0 and absf(Vector2(f["dir"]).angle_to(to)) < 0.55 or f["move"] == "gap" and (absf(o.x) < 17.0 or absf(o.y) < 17.0):
					f["did"] = true
					a.hit_hero(f["dmg"], to, "laodo")
			if f["t"] <= 0.0:
				f["state"] = "rest"
				f["t"] = [1.35, 1.2, 1.15][f["phase"] - 1]

func pha(f: Dictionary) -> void:
	if f["kind"] != "laodo":
		return
	var n: int = 1 + clampi(int((1.0 - f["hp"] / f["max"]) * 3.0), 0, 2)
	if n <= f["phase"]:
		return
	f["phase"] = n
	f["n"] = 0
	if n == 2:
		a.job["xoa_t"] = 0.8
	a.shake = 0.4
	giua(TEN_DOAN[n - 1], "#e8dcc0", 2.2, 13, 176.0)

# ---------- goi y cho may tu choi ----------
func y_dinh() -> Dictionary:
	var j: Dictionary = a.job
	var p := h()
	match String(j.get("kind", "")):
		"denben":
			var t := {}                  # thuyen gan bai nhat ma chua qua het da ngam
			for x in j["th"]:
				if x["chim"] <= 0.0 and x["pos"].y < 342.0 and (t.is_empty() or x["pos"].y > t["pos"].y):
					t = x
			var giua_da: bool = not t.is_empty() and t["pos"].y > 215.0      # dang luon qua da: dung yen trong loi, ma toi gan moi danh
			for f in a.foes:
				var gan: float = p.distance_to(f["pos"])
				if gan < (30.0 if giua_da else 52.0):
					return {"toi": p if giua_da else Vector2(f["pos"]), "danh": gan < 32.0}
			if t.is_empty():
				return {"toi": Vector2(j["mid"].x, j["bo"] + 26.0)}
			var b := 0.0
			for x in j["loi"]:
				if b == 0.0 or absf(x - t["pos"].x) < absf(b - t["pos"].x):
					b = x
			return {"toi": Vector2(b, j["bo"] + 26.0)}
		"thansen":
			for s in j["song"]:
				if (s["x"] - p.x) * s["v"] < 6.0 and absf(s["x"] - p.x) < 95.0 and absf(p.y - s["khe"]) > 24.0:
					return {"toi": Vector2(p.x, s["khe"])}
			if j["cam"] != "":
				return {"toi": Vector2(j["mid"]) + Vector2(0, 14)}
			for f in a.foes:
				if p.distance_to(f["pos"]) < 50.0:
					return {"toi": f["pos"], "danh": p.distance_to(f["pos"]) < 34.0}
			var b := Vector2.INF
			for i in 6:
				if j["loai"][i] == SEN[j["done"] % 3] and p.distance_to(j["sen"][i]) < p.distance_to(b):
					b = j["sen"][i]
			return {"toi": b}
		"namngon":
			if not a.foes.is_empty():
				return {}
			if j["st"] == "nghe":
				return {"toi": Vector2(j["mid"]) + Vector2(0, 30)}
			return {"toi": j["ngon"][j["ds"][j["i"]]]}      # nam ngon xep vong cung, di thang khong vuong ngon khac
		"mongke":
			if p.distance_to(j["bong"]) < 44.0 and p.distance_to(j["pos"]) > 40.0:
				var v := (p - Vector2(j["bong"])).normalized()
				var w := (Vector2(j["pos"]) - p).normalized()
				if v.dot(w) < 0.2:
					return {"toi": p + (v + v.orthogonal() * signf(v.orthogonal().dot(w) + 0.01)).normalized() * 40.0}
			return {"toi": j["pos"]}
		"cauca":
			for z in a.zones:
				if p.distance_to(z["pos"]) < z["r"] + 10.0 and z["dmg"] > 0.0 and z["t"] > 0.0:
					return {"toi": p + Vector2(-46, 0)}
			if j["that"] > 0.0 and p.distance_to(j["cho"]) > 30.0 and a.zones.any(func(z: Dictionary) -> bool: return z["t"] > 0.0):
				return {"toi": p}
			return {"toi": j["cho"]} if p.distance_to(j["cho"]) > 8.0 else {"toi": p}
		"khaison":
			var b := {}
			for f in a.foes:
				if f["kind"] != "chotda" and p.distance_to(f["pos"]) < 60.0:
					return {}
				if f["kind"] == "chotda" and (b.is_empty() or p.distance_to(f["pos"]) < p.distance_to(b["pos"])):
					b = f
			if not b.is_empty():
				var g: float = b["goc"] + b["quay"] * 0.25
				var goc := (p - Vector2(b["pos"])).angle()
				var lech := wrapf(g - goc, -PI, PI)
				if absf(lech) < 0.5 and p.distance_to(b["pos"]) < 42.0:
					return {"toi": b["pos"], "danh": true}
				return {"toi": Vector2(b["pos"]) + Vector2.from_angle(goc + clampf(lech, -0.9, 0.9)) * 34.0}
		"donhon":
			var dich: Vector2 = j["b"] if a.carrying else j["a"]
			var s := signf(dich.x - p.x)
			var y: float = j["canh"][0][0].y + 126.0
			var truoc := {}
			for x in j["sai"]:
				var dx: float = (x["pos"].x - p.x) * s
				if dx > -DEN - 2.0 and (truoc.is_empty() or dx < (truoc["pos"].x - p.x) * s):
					truoc = x
			if truoc.is_empty() or absf(p.x - dich.x) < 40.0:
				return {"toi": dich}
			var dx: float = absf(truoc["pos"].x - p.x)
			var trong: bool = dx < DEN + 1.0
			var o: Vector2 = _soi_den(truoc)
			var xa: float = p.y - o.y
			if absf(p.y - y) > 8.0 and not trong:
				return {"toi": Vector2(p.x, y)}
			if trong:                     # da vao thi di cho qua
				return {"toi": Vector2(p.x + s * 40.0, y)}
			if (truoc["dir"].y < 0.0 and xa > 46.0) or (truoc["nghi"] > 0.3 and xa > 90.0):      # quy vua quay lung di len
				return {"toi": Vector2(p.x + s * 40.0, y)}
			return {"toi": Vector2(truoc["pos"].x - s * (DEN + 7.0), y)} if dx > DEN + 9.0 else {"toi": p}
		"laodo":
			var f := _boss()
			if f.is_empty():
				return {}
			for n in j["nhai"]:
				var o: Vector2 = Vector2(n["pos"]) + Vector2(n["dir"]) * 12.0
				if n["t"] > 0.0 and n["t"] < 0.6 and p.distance_to(o) < 34.0:
					return {"toi": p + ((p - o).normalized() if p.distance_to(o) > 2.0 else Vector2.RIGHT) * 44.0}
			if j["xoa"] > 0.0:
				var b := {}
				for c in j["cho"]:
					if c["doc"] < 1.0 and (b.is_empty() or p.distance_to(c["pos"]) < p.distance_to(b["pos"])):
						b = c
				return {"toi": b["pos"]} if not b.is_empty() else {}
			if f["state"] == "bao" and f["move"] == "gap":
				var o: Vector2 = p - Vector2(f["dich"])
				return {"toi": Vector2(f["dich"]) + Vector2(32.0 if o.x >= 0.0 else -32.0, 32.0 if o.y >= 0.0 else -32.0)}
			if f["state"] in ["bao", "danh"] and f["move"] == "quat" and p.distance_to(f["pos"]) < 112.0:
				var v: Vector2 = p - Vector2(f["pos"])
				return {"toi": Vector2(f["pos"]) + v.rotated(1.2 if Vector2(f["dir"]).cross(v) >= 0.0 else -1.2)}
	return {}

# ---------- chu tren man hinh ----------
func chu_viec() -> Array:                # [dong to, dong nho, mau dong nho, thanh 0..1 hoac -1, mau thanh]
	var j: Dictionary = a.job
	match String(j["kind"]):
		"denben": return ["Đèn bến: %d/4 thuyền về · mất %d/3" % [j["ve"], j["mat"]], "Đèn tắt rồi, đợi nhen lại!" if j["tat"] > 0.0 else "Chạy dọc bờ: thuyền chèo theo ĐÈN, tránh đá ngầm", "#ff9a7a" if j["tat"] > 0.0 else "#ffe9a8", -1.0, ""]
		"thansen":
			if j["cam"] != "": return ["Thân sen: %d/6 · hỏng %d/4" % [j["done"], j["hong"]], "Đem về BÀN THỜ trước khi héo", "#8fe08f", j["heo"] / 6.5, "#ffb0c8"]
			return ["Thân sen: %d/6 · hỏng %d/4" % [j["done"], j["hong"]], "Tìm hái: %s. Sóng tới thì đứng vào khe hở" % TEN_SEN[SEN[j["done"] % 3]], "#ffb0c8", -1.0, ""]
		"namngon": return ["Nghe chuyện: vòng %d/3 · nhầm %d/4" % [mini(3, j["vong"] + 1), j["sai"]], "Dẹp khỉ đã, rồi lão kể lại" if not a.foes.is_empty() else ("Nhìn ngón nào sáng trước, ngón nào sáng sau" if j["st"] == "nghe" else "Đứng vào từng ngón, đúng thứ tự (%d/%d)" % [j["i"], j["ds"].size()]), "#ffd86a", -1.0, ""]
		"mongke": return ["Một đời người: %d/8 · quên %d/3" % [j["i"], j["lo"]], "Tới chỗ KÝ ỨC sáng. Bóng chiều đuổi phía sau", "#ffe9a8", j["t"] / j["max"], "#ffd86a"]
		"cauca": return ["Câu lưỡi thẳng", "Vòng XANH là gió: kệ nó. Vòng ĐỎ: né ra rồi ngồi lại" if j["ngoi"] else "Về chỗ ngồi cạnh ông, buông tay ra", "#9fe8ff", j["im"] / 100.0, "#8fd0ff"]
		"khaison": return ["Mở núi: %d/3 chốt" % j["pha"], "Khiên xoay quanh chốt. Đứng ở KHE HỞ mà đánh", "#ffb04a", -1.0, ""]
		"donhon": return ["Đưa hồn: %d/3 chuyến · bị bắt %d/4" % [j["done"], j["bi"]], "Tránh QUẦNG ĐÈN của quỷ sai" if a.carrying else "Về chỗ ông lão đón đốm hồn", "#9fe8ff", -1.0 if j["soi"] <= 0.0 else j["soi"], "#ff7a5a"]
		"laodo":
			if j["xoa"] > 0.0: return ["", "Giữ câu cuối: %d/%d, còn %d giây. Gọi bạn cũng giữ được" % [j["cho"].filter(func(c: Dictionary) -> bool: return c["doc"] >= 1.0).size(), j["cho"].size(), ceili(j["xoa"])], "#ffe9a8", -1.0, ""]
			if j["lot"] > 0.0: return ["", "Lão lạc mất mạch chuyện: đánh đau hơn, còn %d giây" % ceili(j["lot"]), "#8fe08f", -1.0, ""]
			var f := _boss()
			return ["", TEN_DOAN[f["phase"] - 1] + ["Đánh xong thì bước đi: lão làm lại y hệt", "Giữ câu cuối của từng người bạn", "Lão ngồi thụp xuống là lúc đánh"][f["phase"] - 1].insert(0, ". ") if not f.is_empty() else "", "#d8e8ff", -1.0, ""]
	return ["", "", "#ffffff", -1.0, ""]

# ---------- ve ----------
func _ve(n: String, p: Vector2, k := 0, lat := false, to := 1.0, c := Color.WHITE) -> void:
	if a.game.art.spr.has(n):
		a.game.art.draw(a, n, p, k, 0, lat, false, to, c)

func _vong(p: Vector2, r: float, c: String, al := 0.9, w := 1.6) -> void:
	a.draw_arc(p, r + sin(a.clock * 5.0) * 1.5, 0, TAU, 30, Color(c, al), w)

func _dem(p: Vector2, r: float, x: float, c: String) -> void:
	if x > 0.0 and x < 1.0:
		a.draw_arc(p, r, -PI / 2, -PI / 2 + TAU * x, 30, Color(c), 3.2)

func ve_duoi() -> void:
	var j: Dictionary = a.job
	var t: float = a.clock
	match String(j.get("kind", "")):
		"denben":
			for q in j["da"]:            # vung nguy hiem quanh da ngam
				a.draw_arc(q, 24.0, 0, TAU, 28, Color(1, 0.45, 0.3, 0.5), 1.4)
			if j["tat"] <= 0.0:
				var p := h()
				a.draw_colored_polygon(PackedVector2Array([p + Vector2(-5, -8), p + Vector2(5, -8), Vector2(p.x + 34, a.ROOM.position.y - 20), Vector2(p.x - 34, a.ROOM.position.y - 20)]), Color(1, 0.86, 0.45, 0.13))
				a.draw_circle(p, 34.0, Color(1, 0.86, 0.45, 0.16))
		"thansen":
			_vong(j["mid"], 25.0, "#ffb0c8", 0.9 if j["cam"] != "" else 0.4)
			_ve("daisen", Vector2(j["mid"]) + Vector2(0, 12))
			for i in j["sen"].size():
				var can: bool = j["loai"][i] == SEN[j["done"] % 3] and j["cam"] == ""
				if can:
					a.draw_circle(j["sen"][i], 17.0, Color(1, 0.7, 0.8, 0.2))
				_vong(j["sen"][i], 16.0, "#8fe08f" if can else "#d8e8e0", 0.95 if can else 0.35)
				_ve(j["loai"][i], Vector2(j["sen"][i]) + Vector2(0, 7.0 + sin(t * 3.0 + i)))
			for s in j["song"]:
				if s["bao"] > 0.0:
					var x: float = s["x"] - (4.0 if s["v"] < 0.0 else 0.0)
					a.draw_rect(Rect2(x, a.ROOM.position.y, 5.0, s["khe"] - 34.0 - a.ROOM.position.y), Color(1, 0.3, 0.2, 0.35 + 0.3 * sin(t * 18.0)))
					a.draw_rect(Rect2(x, s["khe"] + 34.0, 5.0, a.ROOM.end.y - s["khe"] - 34.0), Color(1, 0.3, 0.2, 0.35 + 0.3 * sin(t * 18.0)))
		"namngon":
			for i in 5:
				var q: Vector2 = j["ngon"][i]
				var sang: bool = j["sang"] == i
				a.draw_circle(q, 20.0, Color(1, 0.85, 0.4, 0.75 if sang else 0.14))
				a.draw_arc(q, 21.0, 0, TAU, 30, Color("#fff4c8" if sang else "#b8884a"), 3.0 if sang else 1.6)
				if j["o"] == i and j["st"] == "cham" and j["cu"] != i:
					_dem(q, 21.0, j["dung"] / 0.38, "#8fe08f")
				if sang:
					for k in 8:
						var u := Vector2.from_angle(TAU * k / 8.0 + t)
						a.draw_line(q + u * 24.0, q + u * 31.0, Color("#ffe9a8"), 2.0)
		"mongke":
			var q: Vector2 = j["pos"]
			var x: float = j["t"] / j["max"]
			a.draw_circle(q, 24.0, Color(1, 0.88, 0.5, 0.2))
			_vong(q, 20.0, "#ffe9a8", 0.6)
			_dem(q, 20.0, x, "#ffd86a")
		"cauca":
			_vong(j["cho"], 17.0, "#8fe08f" if j["ngoi"] else "#ffe9a8")
			_ve("lasen", Vector2(j["cho"]) + Vector2(0, 8))
			for g in j["gia"]:
				var k: float = 1.0 - g["t"] / g["max"]
				a.draw_circle(j["cho"], 30.0 * k + 6.0, Color(0.35, 0.7, 1.0, 0.18))
				for i in 2:
					a.draw_arc(j["cho"], (30.0 - i * 9.0) * k + 6.0, 0, TAU, 30, Color("#5ab8ff", 0.9 * (1.0 - k)), 2.2)
		"khaison":
			for f in a.foes:
				if f["kind"] == "chotda":
					a.draw_circle(f["pos"], 31.0, Color(1, 0.7, 0.25, 0.10))
					var ps := PackedVector2Array([f["pos"]])
					for i in 9:
						ps.append(Vector2(f["pos"]) + Vector2.from_angle(f["goc"] - KHE + KHE * 2.0 * i / 8.0) * 40.0)
					a.draw_colored_polygon(ps, Color(0.5, 1.0, 0.55, 0.24))
		"donhon":
			_vong(j["b"] if a.carrying else j["a"], 21.0, "#9fe8ff")
			for i in j["sai"].size():
				var s: Dictionary = j["sai"][i]
				a.draw_dashed_line(j["canh"][i][0], j["canh"][i][1], Color(0.7, 0.9, 1.0, 0.22), 1.0, 5.0)
				a.draw_circle(_soi_den(s), DEN, Color(1.0, 0.5, 0.35, 0.22 + 0.2 * j["soi"]) if j["soi"] > 0.0 else Color(0.6, 1.0, 0.95, 0.24))
				a.draw_arc(_soi_den(s), DEN, 0, TAU, 36, Color("#ff7a5a" if j["soi"] > 0.0 else "#9ff0ff", 0.8), 1.4)
		"laodo":
			if j["xoa"] > 0.0:
				for c in j["cho"]:
					var x: float = c["doc"]
					a.draw_circle(c["pos"], 25.0, Color(1, 0.88, 0.5, 0.28 if x >= 1.0 else 0.10))
					_vong(c["pos"], 25.0, "#ffd86a" if x >= 1.0 else "#fff4d8")
					_dem(c["pos"], 25.0, x, "#ffd86a")

func ve_bao(f: Dictionary) -> void:
	var p: Vector2 = f["pos"]
	if f["kind"] == "chotda":            # khien chi ho mot khe
		var g: float = f["goc"]
		a.draw_arc(p + Vector2(0, -4), 30.0, g + KHE, g + TAU - KHE, 40, Color("#5a3a20"), 6.0)
		a.draw_arc(p + Vector2(0, -4), 30.0, g + KHE, g + TAU - KHE, 40, Color("#ffd07a"), 3.4)
		return
	if f["state"] == "bao":
		match String(f["move"]):
			"quat": a.draw_colored_polygon(_quat(p, f["dir"], 108.0), Color(1, 0.2, 0.1, 0.3))
			"trang":
				for i in 5:
					a.draw_line(p, p + Vector2(f["dir"]).rotated((i - 2) * 0.3) * 120.0, Color(1, 0.4, 0.3, 0.4), 1.6)
			"gap":
				var q: Vector2 = f["dich"]
				var x: float = 0.2 + 0.2 * (1.0 - f["t"] / 0.95)
				a.draw_rect(Rect2(q.x - 16.0, a.ROOM.position.y, 32.0, a.ROOM.size.y), Color(1, 0.2, 0.1, x))
				a.draw_rect(Rect2(a.ROOM.position.x, q.y - 16.0, a.ROOM.size.x, 32.0), Color(1, 0.2, 0.1, x))
			"chu": a.draw_arc(p, 28.0 + sin(a.clock * 20.0) * 3.0, 0, TAU, 30, Color("#3a3058"), 4.0)
	elif f["state"] == "danh":
		var k: float = 1.0 - f["t"] / 0.32
		if f["move"] == "quat":
			a.draw_colored_polygon(_quat(p, f["dir"], 108.0 * minf(1.0, 0.4 + k)), Color(0.95, 0.9, 0.75, 0.75 * (1.0 - k)))
			for i in 7:
				a.draw_line(p, p + Vector2(f["dir"]).rotated(-0.55 + 1.1 * i / 6.0) * 108.0 * minf(1.0, 0.4 + k), Color("#6a5a48", 1.0 - k), 1.4)
		elif f["move"] == "gap":
			var q: Vector2 = f["dich"]
			a.draw_rect(Rect2(q.x - 16.0 * (1.0 - k), a.ROOM.position.y, 32.0 * (1.0 - k), a.ROOM.size.y), Color("#f8f0dc", 0.9))
			a.draw_rect(Rect2(a.ROOM.position.x, q.y - 16.0 * (1.0 - k), a.ROOM.size.x, 32.0 * (1.0 - k)), Color("#f8f0dc", 0.9))

func _quat(p: Vector2, d: Vector2, r: float) -> PackedVector2Array:
	var ps := PackedVector2Array([p])
	for i in 13:
		ps.append(p + d.rotated(lerpf(-0.55, 0.55, i / 12.0)) * r)
	return ps

func ve_tren() -> void:
	var j: Dictionary = a.job
	var t: float = a.clock
	match String(j.get("kind", "")):
		"denben":
			for x in j["th"]:
				var p: Vector2 = x["pos"]
				if x["chim"] > 0.0:
					_ve("thuyenchai", p + Vector2(0, 14.0 * (1.6 - x["chim"])), 0, false, 1.0, Color(1, 1, 1, x["chim"] / 1.6))
				else:
					a.draw_arc(p + Vector2(0, 11), 17.0, 0.2, PI - 0.2, 14, Color(0.85, 0.95, 1.0, 0.7), 1.6)
					_ve("thuyenchai", p + Vector2(0, 13.0 + sin(t * 3.0) * 1.5), int(t * 3.0) % 2, x["lat"])
			var d := h() + Vector2(9, -14)
			if j["tat"] <= 0.0:
				a.draw_circle(d, 7.0 + sin(t * 9.0), Color(1, 0.8, 0.4, 0.4))
				a.draw_circle(d, 3.4, Color("#fff0b8"))
			else:
				a.draw_circle(d, 3.0, Color("#5a4438"))
			for i in 34:                 # mua xien
				var q: Vector2 = a.game.cam + Vector2(fposmod(i * 97.0 - t * 150.0 + j["gio"] * 3.0, 500.0), fposmod(i * 61.0 + t * 330.0, 290.0) - 10.0)
				a.draw_line(q, q + Vector2(-3, 8), Color(0.75, 0.88, 1.0, 0.35), 1.0)
		"thansen":
			for s in j["song"]:
				if s["bao"] > 0.0:
					continue
				for ph in [[a.ROOM.position.y, s["khe"] - 34.0], [s["khe"] + 34.0, a.ROOM.end.y]]:
					if ph[1] <= ph[0]:
						continue
					a.draw_rect(Rect2(s["x"] - 9.0, ph[0], 18.0, ph[1] - ph[0]), Color(0.16, 0.45, 0.78, 0.72))
					var y: float = ph[0]
					while y < ph[1]:
						a.draw_circle(Vector2(s["x"] + s["v"] * (8.0 + sin(t * 9.0 + y * 0.2) * 2.0), y), 5.0, Color(0.85, 0.96, 1.0, 0.9))
						y += 8.0
			if j["cam"] != "":
				_ve(j["cam"], h() + Vector2(0, -20), 0, false, 0.9, Color.WHITE.lerp(Color("#8a7a50"), 1.0 - j["heo"] / 6.5))
		"mongke":
			var q: Vector2 = j["pos"]
			for i in 5:
				var g := t * 1.4 + TAU * i / 5.0
				a.draw_circle(q + Vector2(cos(g) * 13.0, -8.0 + sin(g) * 6.0), 2.2, Color("#fff0b8"))
			a.draw_circle(q + Vector2(0, -8), 5.0 + sin(t * 4.0), Color("#ffd86a"))
			var b: Vector2 = j["bong"]
			for i in 7:
				a.draw_circle(b + Vector2(sin(t * 2.0 + i * 1.9) * 12.0, -10.0 + cos(t * 1.7 + i * 2.3) * 11.0), 11.0, Color(0.14, 0.08, 0.26, 0.5))
			for s in [-4.0, 4.0]:
				a.draw_circle(b + Vector2(s, -12), 1.8, Color("#ffb07a"))
			var k: float = j["i"] / 8.0
			if k > 0.3:                  # toc bac dan
				a.draw_arc(h() + Vector2(0, -12), 6.5, PI + 0.3, TAU - 0.3, 10, Color(0.95, 0.95, 1.0, k), 2.4)
			a.draw_rect(Rect2(a.game.cam, Vector2(480, 270)), Color(1.0, 0.72, 0.35, 0.10 + 0.14 * k))
		"donhon":
			_ve("xacmay", Vector2(j["b"]) + Vector2(0, 10), 0, false, 1.0, Color(0.7, 0.75, 0.9).lerp(Color.WHITE, j["done"] / 3.0))
			for s in j["sai"]:
				var d: Vector2 = s["dir"]
				a.game.shadow(a, Vector2(s["pos"]) + Vector2(0, 8))
				a.game.art.draw(a, "quysai", Vector2(s["pos"]) + Vector2(0, 14), int(t * 5.0) if s["nghi"] <= 0.0 else 0, 0 if d.y >= 0.0 else 2)
			var q: Vector2 = h() + Vector2(0, -20) if a.carrying else Vector2(j["a"]) + Vector2(0, -6)
			_ve("hondom", q + Vector2(0, sin(t * 4.0) * 2.0), int(t * 6.0) % 2)
		"laodo":
			for n in j["nhai"]:          # hinh nhai lai cua Khoi
				var k: float = clampf(1.0 - n["t"] / 0.9, 0.0, 1.0)
				var d: Vector2 = n["dir"]
				a.game.art.draw(a, "khoi", Vector2(n["pos"]) + Vector2(0, 14), 0, 1 if absf(d.x) > absf(d.y) else (0 if d.y > 0.0 else 2), d.x < 0.0 and absf(d.x) > absf(d.y), false, 1.0, Color(0.62, 0.5, 0.95, 0.35 + 0.45 * k))
				if n["t"] <= 0.0:
					a.draw_arc(n["pos"], 30.0, d.angle() - 1.1, d.angle() + 1.1, 16, Color("#d8c8ff"), 5.0)
			if j["xoa"] > 0.0:
				for c in j["cho"]:
					var x: float = c["doc"]
					a.game.art.draw(a, c["id"], Vector2(c["pos"]) + Vector2(0, 12), 0, 0, false, false, 1.0, Color(1, 1, 1, 0.35 + 0.65 * x))
				var al: float = 0.16 * (1.0 - j["cho"].filter(func(c: Dictionary) -> bool: return c["doc"] >= 1.0).size() / float(maxi(1, j["cho"].size())))
				a.draw_rect(Rect2(a.game.cam, Vector2(480, 270)), Color(1.0, 0.97, 0.88, al))
				var f := _boss()
				if not f.is_empty():
					for i in 6:          # vong trang giay che than lao
						var g := t * 1.5 + TAU * i / 6.0
						a.draw_set_transform(Vector2(f["pos"]) + Vector2(cos(g) * 26.0, -6.0 + sin(g) * 13.0), g)
						a.draw_rect(Rect2(-6, -8, 12, 16), Color("#f8f0dc"))
						a.draw_rect(Rect2(-6, -8, 12, 16), Color("#8a7a68"), false, 1.0)
					a.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			elif j["lot"] > 0.0:
				var f := _boss()
				if not f.is_empty():
					for i in 5:
						var k := fposmod(t * 0.8 + i * 0.2, 1.0)
						a.draw_string(a.game.font, Vector2(f["pos"]) + Vector2(-16.0 + i * 8.0, -14.0 - 26.0 * k), ["r", "ồ", "i", "s", "ao"][i], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#ffe9a8", 1.0 - k))
