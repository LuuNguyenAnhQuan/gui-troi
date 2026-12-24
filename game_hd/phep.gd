extends RefCounted
# Loai vu khi, phep rieng cua do moi, hao quang bo he. arena.gd goi cac ham nay; he so danh nam ca o day.
var game

# tam: nhan tam danh; goc: nua goc quet; dau: nhan sat thuong; nhanh: nhan toc do ra don; day: nhan suc hat (am la keo lai); ban: vu khi ban
const KIEU := {
	"riu": {}, "gay": {}, "dao": {},
	"kiem": {"nhanh": 1.2, "dau": 0.9, "loi": "Kiếm: ra đòn nhanh"},
	"giao": {"tam": 1.55, "goc": 0.6, "dau": 1.1, "nhanh": 0.95, "loi": "Giáo: đâm xa, hẹp"},
	"chuy": {"nhanh": 0.8, "dau": 1.32, "day": 1.5, "goc": 1.4, "loi": "Chùy: chậm, rất đau, hất xa"},
	"no": {"ban": 105.0, "goc": 0.26, "dau": 0.84, "so": 2, "loi": "Nỏ: bắn từ xa, mỗi phát trúng hai con"},
	"cung": {"ban": 125.0, "goc": 0.36, "dau": 0.95, "nhanh": 0.85, "so": 3, "loi": "Cung: bắn rất xa, tên xuyên ba con"},
	"quat": {"goc": 1.9, "dau": 0.86, "day": 1.8, "loi": "Quạt: quét rộng, thổi bật quái"},
	"song": {"nhanh": 1.35, "dau": 0.8, "loi": "Song đao: ra đòn rất nhanh"},
	"lieu": {"goc": 1.55, "tam": 1.2, "day": -0.4, "loi": "Câu liêm: quét rộng, kéo quái lại gần"}}
const TIENG := {"riu": "v_riu3", "gay": "v_gay3", "dao": "v_dao3", "kiem": "v_dao4", "giao": "v_gay4", "chuy": "v_riu3", "no": "v_gay3", "cung": "v_gay3", "quat": "v_gay4", "song": "v_dao3", "lieu": "v_dao3"}

# hinh khi kich hoat cua tung mon moi: [kieu, hat, loi]
const HIEU := {
	"no3": ["tia", "sao", "ba vệt tên đồng"], "kiem3": ["trang", "canh", "cánh đào rơi theo lưỡi kiếm"], "giao3": ["tia", "bui", "mũi đồng lóe thẳng"], "chuy3": ["no", "da", "đá vụn văng tròn"], "quat3": ["xoay", "canh", "gió cuốn cánh hoa"],
	"cung3": ["tia", "la", "lá tre bay theo tên"], "dao3s": ["trang", "sao", "hai vầng bạc đuổi nhau"], "lieu3": ["trang", "hat", "trăng non và hạt lúa"], "than3": ["xoay", "canh", "tà áo xoay"], "lac3a": ["vong", "lac", "chim Lạc bay quanh giáp"],
	"cong3": ["len", "long", "lông công xòe lên"], "co3": ["len", "la", "lá cọ úp che"], "coi3": ["vong", "bui", "tiếng còi lan ra"], "dia3": ["no", "sao", "xu vàng nảy tung"], "thuoc3": ["len", "la", "khói lá thuốc"], "voi3": ["vong", "da", "đất rung theo lục lạc"],
	"ngoc3n": ["vong", "giot", "ánh ngọc xanh"], "dong3n": ["tia", "sao", "mười hai cánh sao"], "trau3n": ["xoay", "la", "lá trầu quấn thân cau"], "phach3n": ["len", "bui", "giọt hổ phách"],
	"no4": ["tia", "lua", "chùm tên lửa vàng"], "kiem4": ["trang", "giot", "nước hồ dựng theo lưỡi gươm"], "chuy4": ["no", "lua", "tàn lửa ngựa sắt"], "dao4s": ["trang", "lua", "hai vầng mặt trời"], "giao4": ["tia", "giot", "ba luồng sóng"], "gay4n": ["xoay", "sao", "gậy xoay thành vòng vàng"],
	"quat4": ["xoay", "la", "gió xanh cuộn"], "cung4": ["tia", "lua", "chín vệt lửa"], "sat4": ["no", "da", "sắt nung lóe sáng"], "casa4": ["vong", "canh", "vòng sen cam"], "hinh4": ["len", "sao", "người mờ đi như sương"], "long4": ["xoay", "giot", "vảy rồng nước"],
	"uoc4": ["len", "sao", "chữ vàng bay khỏi trang"], "dan4": ["vong", "sao", "từng vòng tiếng đàn"], "lo4": ["len", "bui", "khói thuốc từ hồ lô"], "yeu4": ["tia", "sao", "gương hắt sáng tám phía"],
	"ly4n": ["xoay", "sao", "rồng nhỏ mười hai khúc"], "mua4n": ["len", "giot", "mưa rơi ngược"], "caong4n": ["vong", "giot", "sóng đỡ mạn thuyền"], "trong4n": ["vong", "lac", "mặt trống ngân"],
	"riu5": ["no", "lua", "trời nứt làm đôi"], "kiem5": ["trang", "sao", "rùa vàng nâng gươm"], "no5": ["tia", "lua", "vạn tên Cổ Loa"], "giao5": ["tia", "da", "cột chống trời dựng lên"], "rong5": ["xoay", "lua", "rồng đỏ quấn quanh"], "auco5": ["len", "long", "lông tiên và năm mươi đốm sáng"],
	"da5": ["no", "sao", "năm màu bùng ra"], "trong5": ["vong", "lac", "đàn Lạc bay khỏi mặt trống"], "nhat5": ["tia", "lua", "mặt trời thứ mười"], "nguyet5": ["trang", "sao", "trăng rằm"],
	"nam3": ["len", "la", "khói nấm thơm"], "pho3": ["len", "bui", "khói phở nghi ngút"], "cakho3": ["no", "lua", "than hồng dưới niêu"], "che3": ["vong", "canh", "cánh sen quanh bát chè"], "giay4": ["xoay", "hat", "gạo trắng xoay tròn"], "yen4": ["no", "canh", "hoa đào rơi đầy tiệc"]}

var dem := {}
var giap := 0.0             # giap sat: con bao lau moi do lai duoc
var ho_t := 0.0
var hao_t := {}
var dang_no := false        # phep dang goi _hurt: khong de no goi chong nhau
var luc := 1.0              # bua suc voi

func kieu() -> Dictionary:
	var id: String = game.st["wear"]["vu"]
	return KIEU.get(game.DO.all[id]["hinh"], {}) if id != "" else {}

func phan_an() -> int:      # so phan duoc an trong tran nay
	return int(game.g("lan")) if game.training else mini(int(game.g("lan")), game.kho.phan())

func tieng(id: String) -> String:
	var g: String = game.DO.gid(id)
	return "v_" + g if game.sounds.has("v_" + g) else TIENG.get(game.DO.all[id]["hinh"], "vung")

# ---------- hinh cua do ----------
func sang_do(id: String, t: float, stay: bool) -> void:
	var a = game.arena
	var g: String = game.DO.gid(id)
	if HIEU.has(g):
		a.stats["hu"]["i_" + g] = a.stats["hu"].get("i_" + g, 0) + 1
		a._fx("do_moi", a.hero["pos"], 0.0, t, {"g": g, "col": game.DO.all[id]["col"], "he": game.DO.all[id]["he"], "cap": game.DO.all[id]["cap"]})
	else:
		a._sig("i_" + g, a.hero["pos"], 0.0, t, {"theo": stay or g in ["ao3", "to3", "to4", "kho4"]})

func ve_do(e: Dictionary, k: float) -> void:           # arena._draw_fx goi
	var hu = game.arena.hu
	var p: Vector2 = e["pos"]
	var x: Array = HIEU[e["g"]]
	var col: Color = e["col"]
	var hat: Color = game.DO.HE_MAU[e["he"][0]] if not e["he"].is_empty() else col.lightened(0.35)
	var to := 1.0 + 0.18 * (int(e["cap"]) - 3)
	var d := Vector2(e["dir"]).angle()
	match x[0]:
		"tia":
			for i in 3 + 2 * (int(e["cap"]) - 3):
				var z := d + (i - 1.0 - (int(e["cap"]) - 3)) * 0.22
				var q: Vector2 = p + hu.u(z) * (14.0 + 46.0 * k * to)
				game.arena.draw_line(q - hu.u(z) * 13.0, q, hu.fade(col, k), 2.4)
				hu.spr(x[1], q, z, 1.2 * to, hu.fade(hat, k))
		"trang":
			for i in 2:
				hu.moon(p, d + (k * 2.4 - 1.2) * (1.0 if i == 0 else -1.0), 0.9, (34.0 + 6.0 * i) * to, 6.0, hu.fade(col if i == 0 else hat, k))
			hu.burst(x[1], p + Vector2(e["dir"]) * 24.0, 6, 26.0 * to, k, hat, 1.1)
		"no":
			hu.ring(p + Vector2(0, 8), 40.0 * to * k, hu.fade(col, k), 3.0, 0.5)
			hu.burst(x[1], p, 10, 44.0 * to, k, hat, 1.3)
		"xoay":
			hu.spiral(p, 30.0 * to, 6.0, k * 9.0, hu.fade(col, k), 2.4)
			hu.burst(x[1], p, 7, 34.0 * to, k, hat, 1.2)
		"len":
			hu.up(x[1], p + Vector2(0, 10), 10, 40.0 * to, 46.0, k, hat, 1.3)
			hu.ring(p + Vector2(0, 10), 18.0 * to, hu.fade(col, k), 2.0, 0.4)
		"vong":
			for i in 3:
				var q := clampf(k * 1.5 - i * 0.22, 0.0, 1.0)
				if q > 0.0:
					hu.ring(p + Vector2(0, 8), 44.0 * to * q, hu.fade(col, q), 2.4, 0.5)
			hu.burst(x[1], p, 6, 34.0 * to, k, hat, 1.1)

func ve_ten(e: Dictionary, k: float) -> void:          # mui ten, luong kiem khi
	var hu = game.arena.hu
	var c: CanvasItem = hu.c
	var d: Vector2 = Vector2(e["dir"]).normalized()
	var p: Vector2 = Vector2(e["pos"]) + d * (10.0 + (float(e["r"]) - 10.0) * minf(1.0, k * 1.35))
	var col: Color = e["hat"]
	var al := clampf((1.0 - k) * 2.5, 0.0, 1.0)
	if e["kind"] == "kiemkhi":
		for i in 3:
			hu.moon(p - d * i * 9.0, d.angle(), 1.1, 19.0 - i * 4.0, 5.0, Color(col, al * (0.9 - 0.28 * i)))
		return
	var to := 1.5 if e.get("to", false) else 1.0
	c.draw_line(p - d * 30.0 * to, p, Color(col, 0.35 * al), 3.5 * to)
	c.draw_line(p - d * 13.0, p, Color("#8a5a34", al), 2.0)
	c.draw_colored_polygon(PackedVector2Array([p + d * 6.0 * to, p + d.orthogonal() * 3.2 * to, p - d.orthogonal() * 3.2 * to]), Color(col.lightened(0.3), al))
	for s in [-1.0, 1.0]:
		c.draw_line(p - d * 13.0, p - d * 17.0 + d.orthogonal() * 3.0 * s, Color(1, 1, 1, al), 1.4)

func anh_do(id: String, p: Vector2, t: float) -> void:      # anh sang luon co quanh do Than, Than Thoai
	if id == "":
		return
	var g: String = game.DO.gid(id)
	var d: Dictionary = game.DO.all[id]
	var hu = game.arena.hu
	if not HIEU.has(g):
		hu.ve("a_" + g, {"pos": p}, t)
	elif d["cap"] >= 4:
		var hat: Color = game.DO.HE_MAU[d["he"][0]] if not d["he"].is_empty() else Color(d["col"]).lightened(0.3)
		var pha: float = {"vu": 0.0, "ao": 2.1, "bua": 4.2}.get(d["o"], 1.0)
		for i in d["cap"] - 2:
			var a: float = t * (1.3 if d["o"] != "ao" else -1.1) + pha + TAU * i / (d["cap"] - 2.0)
			hu.spr(HIEU[g][1], p + Vector2(cos(a) * 17.0, 3.0 + sin(a) * 7.0), a, 0.85, Color(hat, 0.75))

# ---------- vao tran, moi khung hinh ----------
func vao_tran() -> void:
	var a = game.arena
	dem.clear()
	giap = 0.0
	ho_t = 0.0
	hao_t.clear()
	luc = 1.0
	if game.has("caong"):
		a.hero["tro"] = maxf(a.hero["tro"], 40.0)
	var boss: bool = a.foes.any(func(f: Dictionary) -> bool: return f["ai"] in a.BOSS)
	if boss and not game.training:           # bua dung mot lan, tu dung khi gap boss
		if game.nang.n("vl", "ho") > 0:
			game.nang.add("vl", "ho", -1)
			a.hero["tro"] += 60.0
			a.pop(Vector2(a.hero["pos"]) + Vector2(0, -44), "Bùa Hộ Mệnh!", Color("#ffe14d"), 1.6, 12)
		if game.nang.n("vl", "luc") > 0:
			game.nang.add("vl", "luc", -1)
			luc = 1.12
			a.pop(Vector2(a.hero["pos"]) + Vector2(0, -58), "Bùa Sức Voi!", Color("#ff9a5a"), 1.6, 12)
	if game.has("danthan"):
		for f in a.foes:
			a._daze(f, 1.6)
		a._fx("vong", a.hero["pos"], 120.0, 0.7, {"col": Color("#ffd86a")})

func nhip(dt: float) -> void:
	var a = game.arena
	giap = maxf(0.0, giap - dt)
	if game.has("holo"):
		ho_t += dt
		if ho_t >= 8.0:
			ho_t = 0.0
			if a.hero["hp"] < a.hero["max"]:
				a._heal(roundf(a.hero["max"] * 0.04))
	for h in game.kho.hao:
		hao_t[h] = hao_t.get(h, 0.0) + dt
		match h:
			"moc":
				if hao_t[h] >= 3.0:
					hao_t[h] = 0.0
					if a.hero["hp"] < a.hero["max"]:
						a._heal(maxf(1.0, roundf(a.hero["max"] * 0.01)))
			"thuy":
				for f in a.foes:
					if Vector2(f["pos"]).distance_to(a.hero["pos"]) < 58.0:
						f["cham"] = maxf(f.get("cham", 0.0), 0.5)
			"hoa":
				if hao_t[h] >= 1.0:
					hao_t[h] = 0.0
					_quanh(52.0, 6.0, "Hỏa", 0.0)
			"kim":
				if hao_t[h] >= 1.6:
					hao_t[h] = 0.0
					var f: Dictionary = a._nearest(a.hero["pos"], 70.0)
					if not f.is_empty():
						a._fx("vong", f["pos"], 16.0, 0.25, {"col": Color("#eef2ff")})
						_no(f, 11.0, "Kim", Vector2.ZERO)
			"tho":
				if hao_t[h] >= 2.4:
					hao_t[h] = 0.0
					_quanh(40.0, 8.0, "Thổ", 190.0)

func _no(f: Dictionary, dmg: float, he: String, day: Vector2) -> void:
	dang_no = true
	game.arena._hurt(f, dmg * (1.0 + game.g("cong") / 100.0), he, day)
	dang_no = false

func _quanh(r: float, dmg: float, he: String, day: float) -> void:
	var a = game.arena
	for f in a.foes.duplicate():
		var v: Vector2 = Vector2(f["pos"]) - Vector2(a.hero["pos"])
		if v.length() < r + f["r"]:
			_no(f, dmg, he, v.normalized() * day)

# ---------- don danh ----------
func nhan(f: Dictionary) -> float:           # nhan them vao power()
	var k: float = (1.0 + game.kho.khac(f.get("he", "")) / 100.0) * luc
	if f.get("ai", "") in game.arena.BOSS:
		if game.has("haunghe"):
			k *= 1.12
		if game.has("guongyeu"):
			k *= 1.10
	return k

func chi_mang() -> float:
	return 2.0 if game.has("rong") else 1.5

func tam() -> float:
	var k := kieu()
	return float(k.get("tam", 1.0)) * (1.5 if game.has("nhuy") and game.arena.khi > 50.0 else 1.0)

func nhip_don() -> float:
	return float(kieu().get("nhanh", 1.0))

func nham() -> float:                        # tu quay mat vao con quai cach bao xa
	var k := kieu()
	return float(k["ban"]) + 10.0 if k.has("ban") else maxf(60.0, 46.0 * tam())

func trong_tam(f: Dictionary, last: bool, wide: bool) -> bool:      # nhat nay co cham con quai khong
	var h: Dictionary = game.arena.hero
	var k := kieu()
	var v: Vector2 = Vector2(f["pos"]) - Vector2(h["pos"])
	if k.has("ban"):
		if h["hit"].size() >= int(k["so"]) + (1 if last else 0):
			return false
		if v.length() > k["ban"] + f["r"]:
			return false
		return v.length() <= f["r"] + 14.0 or absf(Vector2(h["dir"]).angle_to(v)) < maxf(k["goc"], atan2(f["r"] + 5.0, v.length()))
	if v.length() > (60.0 if wide else (40.0 if last else 32.0)) * tam() + f["r"]:
		return false
	return wide or v.length() <= f["r"] or absf(Vector2(h["dir"]).angle_to(v)) <= maxf(float(k.get("goc", 1.3)), atan2(f["r"], v.length()))

func xep_gan(ds: Array) -> Array:            # vu khi ban: con gan trung truoc
	if kieu().has("ban"):
		var p: Vector2 = game.arena.hero["pos"]
		ds.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return p.distance_squared_to(x["pos"]) < p.distance_squared_to(y["pos"]))
	return ds

func ra_don(last: bool) -> void:             # luc luoi vu khi quet qua
	var a = game.arena
	var k := kieu()
	if k.has("ban"):
		a._fx("ten", a.hero["pos"], k["ban"], 0.22, {"hat": Color("#fff0c0") if game.st["wear"]["vu"] == "" else game.DO.all[game.st["wear"]["vu"]]["col"], "to": last})
	if not last:
		return
	if game.has("kiemkhi"):
		var d: Vector2 = a.hero["dir"]
		a._fx("kiemkhi", a.hero["pos"], 120.0, 0.35, {"hat": Color("#bfe8ff")})
		for f in a.foes.duplicate():
			var v: Vector2 = Vector2(f["pos"]) - Vector2(a.hero["pos"])
			if v.dot(d) > 0.0 and v.length() < 120.0 + f["r"] and absf(d.cross(v)) < 14.0 + f["r"]:
				_no(f, 14.0, a.he_now(), d * 90.0)
	if game.has("chan"):
		a._fx("vong", a.hero["pos"], 52.0, 0.3, {"col": Color("#e0b04a")})
		for f in a.foes:
			if Vector2(f["pos"]).distance_to(a.hero["pos"]) < 52.0 + f["r"]:
				_choang(f, 0.55)

func _choang(f: Dictionary, t: float) -> void:      # boss chi khung lai mot lan moi 4 giay
	if f["ai"] in game.arena.BOSS:
		if game.arena.clock < f.get("het_lo", -9.0):
			return
		f["het_lo"] = game.arena.clock + 4.0
	game.arena._daze(f, t)

func trung(f: Dictionary) -> void:           # moi nhat danh thuong trung
	var a = game.arena
	if game.has("chay"):
		f["chay"] = maxf(f.get("chay", 0.0), 3.0)
	if game.has("dongbang"):
		f["cham"] = maxf(f.get("cham", 0.0), 2.0)
	if game.has("lienchau") and a.hits % 4 == 0:
		var gan: Array = a.foes.duplicate()
		gan.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return Vector2(x["pos"]).distance_to(a.hero["pos"]) < Vector2(y["pos"]).distance_to(a.hero["pos"]))
		for g in gan.slice(0, 3):
			var v: Vector2 = Vector2(g["pos"]) - Vector2(a.hero["pos"])
			a._fx("ten", a.hero["pos"], minf(150.0, v.length()), 0.25, {"dir": v.normalized(), "hat": Color("#ffd23f"), "to": false})
			_no(g, 13.0, "Kim", Vector2.ZERO)
	if game.has("batieu") and a.hits % 6 == 0:
		a._fx("vong", a.hero["pos"], 80.0, 0.35, {"col": Color("#8fe8a0")})
		for g in a.foes.duplicate():
			var v: Vector2 = Vector2(g["pos"]) - Vector2(a.hero["pos"])
			if v.length() < 80.0 and Vector2(a.hero["dir"]).dot(v) > 0.0:
				_no(g, 10.0, "Mộc", v.normalized() * 320.0)

func ra_chieu(i: int) -> void:
	var a = game.arena
	if game.has("longbao") and a.hero["hp"] < a.hero["max"]:
		a._heal(3.0)
	if i == 3 and game.has("mua"):
		a.khi = maxf(a.khi, 30.0)

func ha() -> void:                           # vua ha mot con
	var a = game.arena
	if game.has("sachuoc") and game.kho.r.randf() < 0.15:
		a.scd.clear()
		a.pop(Vector2(a.hero["pos"]) + Vector2(0, -44), "Ước gì được nấy!", Color("#ffe9a8"), 1.2, 11)

# ---------- luc trung don ----------
func do_het() -> bool:                       # giap sat do han don nay
	if game.has("giapsat") and giap <= 0.0:
		var a = game.arena
		giap = 9.0
		a.hero["inv"] = 0.5
		a.pop(Vector2(a.hero["pos"]) + Vector2(0, -30), "Giáp đỡ!", Color("#cfd8e8"), 0.9, 11)
		a._fx("vong", a.hero["pos"], 26.0, 0.3, {"col": Color("#cfd8e8")})
		return true
	return false

func nhe() -> float:
	return 0.5 if game.has("casa") and game.arena.hero["hp"] < game.arena.hero["max"] * 0.3 else 1.0

func ne_dep() -> void:
	if game.has("tanghinh"):
		game.arena.hero["safe"] = maxf(game.arena.hero["safe"], 1.2)

# ---------- hao quang bo he: nam mon cung he ----------
func ve_hao(c: CanvasItem, p: Vector2, t: float, tren: bool, to := 1.0) -> void:      # tren = lop phu truoc nguoi
	var i := 0
	for h in game.kho.hao:
		ve_mot_hao(c, h, p, t + i * 0.7, tren, to * (1.0 + 0.16 * i))
		i += 1

func ve_mot_hao(c: CanvasItem, h: String, p: Vector2, t: float, tren: bool, to := 1.0) -> void:
	var col: Color = game.DO.HE_MAU[h]
	var hu = game.arena.hu
	var cu: CanvasItem = hu.c
	hu.c = c
	if not tren:                             # vong sang duoi dat va cot sang sau lung
		var chan := p + Vector2(0, 10) * to
		var tho := 0.8 + 0.2 * sin(t * 3.0)
		c.draw_set_transform(chan, 0.0, Vector2(to, 0.45 * to))
		c.draw_circle(Vector2.ZERO, 25.0, Color(col, 0.26 * tho))
		c.draw_circle(Vector2.ZERO, 17.0, Color(col, 0.32 * tho))
		c.draw_arc(Vector2.ZERO, 25.0, 0, TAU, 40, Color(col, 0.85), 2.0)
		c.draw_arc(Vector2.ZERO, 20.0, t * 1.2, t * 1.2 + 4.4, 30, Color(col.lightened(0.5), 0.8), 1.6)
		var canh: int = {"kim": 4, "moc": 5, "thuy": 6, "hoa": 3, "tho": 8}[h]
		var v := PackedVector2Array()
		for i in canh + 1:
			v.append(Vector2.from_angle(TAU * i / canh - t * 0.8) * 18.0)
		c.draw_polyline(v, Color(col.lightened(0.3), 0.7), 1.4)
		c.draw_set_transform(Vector2.ZERO)
		for i in 9:                          # luoi sang boc len sau lung
			var x := (i - 4.0) * 5.2 * to
			var cao := (38.0 + 13.0 * sin(t * 5.0 + i * 1.9) - absf(i - 4.0) * 4.0) * to
			var a := chan + Vector2(x, 0)
			c.draw_polygon(PackedVector2Array([a + Vector2(-4.0 * to, 0), a + Vector2(4.0 * to, 0), a + Vector2(sin(t * 4.0 + i) * 3.0, -cao)]), PackedColorArray([Color(col, 0.75), Color(col, 0.75), Color(col.lightened(0.4), 0.05)]))
	match h:
		"hoa":
			if tren:
				for i in 7:
					var k := fposmod(t * 1.3 + i * 0.143, 1.0)
					hu.spr("lua", p + Vector2(cos(i * 2.4 + t) * 17.0, 12.0 - 44.0 * k) * to, 0.0, (1.1 - 0.7 * k) * to, Color(1, 0.8, 0.5, 1.0 - k))
		"thuy":
			for i in 6:
				var a := t * 2.0 + TAU * i / 6.0
				if (sin(a) > 0.0) == tren:
					hu.spr("giot", p + Vector2(cos(a) * 22.0, 2.0 + sin(a) * 8.0) * to, a + PI, 1.3 * to, Color("#a8e4ff"))
			if tren:
				c.draw_arc(p + Vector2(0, 2) * to, 23.0 * to, t * 2.4, t * 2.4 + 1.8, 18, Color(col.lightened(0.5), 0.6), 1.6)
		"moc":
			for i in 8:
				var k := fposmod(t * 0.45 + i * 0.125, 1.0)
				var a := k * TAU * 1.5 + i
				if (sin(a) > 0.0) == tren:
					hu.spr("la" if i % 3 else "canh", p + Vector2(cos(a) * (12.0 + 10.0 * k), 12.0 - 40.0 * k) * to, a * 2.0, 1.1 * to, Color(Color("#a8f07a") if i % 3 else Color("#ffb8d0"), sin(PI * k)))
		"kim":
			for i in 5:
				var a := t * 1.7 + TAU * i / 5.0
				if (sin(a) > 0.0) == tren:
					var q := p + Vector2(cos(a) * 23.0, -2.0 + sin(a) * 7.0) * to
					c.draw_colored_polygon(PackedVector2Array([q + Vector2(0, -11) * to, q + Vector2(2.6, 2) * to, q + Vector2(-2.6, 2) * to]), Color("#f4f7ff", 0.95))
					c.draw_line(q + Vector2(-3.5, 2.5) * to, q + Vector2(3.5, 2.5) * to, Color("#ffd86a"), 1.6)
					c.draw_line(q + Vector2(0, 3) * to, q + Vector2(0, 7) * to, Color("#a8804a"), 1.6)
		"tho":
			for i in 5:
				var a := -t * 1.2 + TAU * i / 5.0
				if (sin(a) > 0.0) == tren:
					hu.spr("da", p + Vector2(cos(a) * 23.0, 1.0 + sin(a) * 8.0 + sin(t * 3.0 + i) * 2.0) * to, a, (1.0 + 0.25 * (i % 2)) * to, Color("#ffe0a0"))
	hu.c = cu
