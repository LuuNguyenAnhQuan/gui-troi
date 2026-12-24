extends RefCounted
# Tu chay toi cho nhiem vu, tu san va danh quai nho. Boss va cac viec co luat rieng thi nguoi choi tu tay lam.

var game
var chay := false          # dang tu chay theo chi duong
var danh := false          # vao tran quai nho thi danh ho
var san := false           # tu di tim bay quai
var tay_t := 0.0           # nguoi choi vua dung tay: nhuong mot lat
var ket := 0.0
var go_t := 0.0            # dang go vuong
var go_v := Vector2.ZERO
var cu := Vector2.INF
var _w: PackedVector2Array = []
var _to := Vector2.INF
var _t := -1.0
var _phong := ""
var _loi := {}             # duong di trong tran
var an_t := 0.0
var sk_t := 0.0
var goi_t := 4.0
var da_bao := false
var dem := {"tran": 0, "ne": 0, "toi": 0}      # cho bai thu
var rd := RandomNumberGenerator.new()          # rieng, khong lam lech hat giong cua tran

func bao(s: String, t := 3.0) -> void:
	game.notice = [s, t]

func tat() -> void:
	chay = false
	danh = false
	san = false

# ---------- nut bam ----------
func bam_chay() -> void:
	if chay:
		dung("Dừng lại rồi.")
		return
	if game.busy or game.arena.fighting or game.training or game.overlay != null:
		return
	if game.arena.v9.pb.o():
		bao("Đang ở phó bản: đi theo mũi tên vàng tới vòng sáng.")
		return
	if game.arena.v9.o():
		bao("Đang ở vùng săn. Bấm Trở về để đi tiếp cốt truyện.")
		return
	if game.nang.dan == "" or game.nang.dich(game.nang.dan).is_empty():
		game.nang.dan = ""
		game.nang.bat("chinh")
	bat_chay()

func bat_chay() -> void:
	var d: Array = game.nang.dich(game.nang.dan)
	if d.is_empty() or d[0] == "" or d[1] == "":
		bao("Không còn chỗ nào phải tới.")
		return
	chay = true
	san = false
	ket = 0.0
	_t = -1.0
	tay_t = 0.0
	game.am("tu")
	bao("Đang tự chạy tới %s. Tự bước đi là dừng." % game.nang.ten_dich(d), 4.0)

func dung(s := "") -> void:
	if chay and s != "":
		bao(s)
	chay = false

func bam_danh() -> void:
	if game.training:
		return
	if danh and not san and not game.arena.fighting and co_bay():      # vua tu chay xong: bam la san tiep
		san = true
		chay = false
		bao("Săn tiếp.")
		return
	danh = not danh
	san = danh
	if danh:
		chay = false
		da_bao = false
		game.am("tu")
		bao("Tự săn quái: BẬT. Gặp boss thì tự tay đánh." if co_bay() else "Tự đánh: BẬT. Vùng này không có bãi quái, sang vùng khác sẽ tự săn.", 4.0)
	else:
		bao("Tự săn quái: TẮT.")

func co_bay() -> bool:
	if game.room == "":
		return false
	return game.maps[game.room]["packs"].any(func(p: Dictionary) -> bool: return int(game.st["stage"]) >= int(p.get("min", 0)))

# tran nay co duoc danh ho khong
func duoc() -> bool:
	var a = game.arena
	if not a.job.is_empty() or game.training:
		return false
	for f in a.foes:
		if f["ai"] in a.BOSS or f["ai"] == "truy" or f.has("to"):
			return false
	for w in a.waves:
		for k in w:
			if a.FOES[k]["ai"] in a.BOSS:
				return false
	return true

func vao_tran() -> void:
	_loi = {"pos": Vector2.ZERO}
	an_t = 0.0
	sk_t = 0.6
	goi_t = 4.0
	tay_t = 0.0
	if danh:
		if duoc():
			dem["tran"] += 1
		else:
			var boss: bool = game.arena.foes.any(func(f: Dictionary) -> bool: return f["ai"] in game.arena.BOSS)
			game.arena.pop(game.cam + Vector2(240, 104), "Boss! Trận này anh em mình tự tay đánh." if boss else "Việc này phải tự tay làm.", Color("#9fe8ff"), 2.4, 12)

func thua() -> void:
	if danh or chay:
		tat()
		bao("Khôi ngã nên đã tắt tự động. Nâng đồ rồi thử lại.", 5.0)

# ---------- moi khung hinh, sau khi doc phim ----------
func lai(dt: float) -> void:
	var a = game.arena
	var tay: bool = a.move != Vector2.ZERO or a.hold_atk
	if tay:
		tay_t = 0.6 if a.fighting else 1.5
	else:
		tay_t = maxf(0.0, tay_t - dt)
	if a.fighting:
		if danh and tay_t <= 0.0 and duoc():
			_danh(dt)
		return
	if tay and chay:
		dung("Dừng tự chạy.")
	if chay:
		_chay(dt)
	elif san and tay_t <= 0.0:
		_san(dt)

func _chay(dt: float) -> void:
	var d: Array = game.nang.dich(game.nang.dan)
	var to: Vector2 = game.nang.dich_day()
	if d.is_empty() or to == Vector2.INF:
		dung("Không có đường tới đó." if d.is_empty() or d[1] != "bay" else "Bãi quái đang trống, đợi một lát.")
		return
	var me: Vector2 = game.arena.hero["pos"]
	if d[0] == game.room and d[1] != "bay":
		var n: Dictionary = game._near()
		if me.distance_to(to) < 20.0 or (not n.is_empty() and n["id"] == d[1] and me.distance_to(to) < 27.0):
			chay = false
			dem["toi"] += 1
			game.arena.hero["dir"] = (to - me).normalized()
			game.am("tu")
			if game.tien.toi_noi(d[1]):
				return
			bao("Tới nơi rồi." + (" Bấm nút nói chuyện." if not n.is_empty() else ""), 3.0)
			return
	_di(to, dt, d[1] != "bay" or d[0] != game.room)

# khong con quai: dung cho o xa de bay quai kip quay lai
func _san(dt: float) -> void:
	if not co_bay():
		return
	var me: Vector2 = game.arena.hero["pos"]
	var q: Vector2 = game.nang.cho(game.room, "bay")
	if q == Vector2.INF:
		var bai: Array = game.cho_ve.map(func(x: Array) -> Vector2: return Vector2(x[0]["pos"][0], x[0]["pos"][1]))
		if bai.is_empty() or bai.all(func(b: Vector2) -> bool: return b.distance_to(me) > 178.0):
			return
		var xa := INF
		for p in game.maps[game.room]["spots"].values() + [game.maps[game.room]["start"]]:
			var c := Vector2(p[0], p[1])
			if bai.all(func(b: Vector2) -> bool: return b.distance_to(c) > 185.0) and c.distance_to(me) < xa:
				xa = c.distance_to(me)
				q = c
		if q == Vector2.INF:
			return
		if me.distance_to(q) < 24.0:
			return
	_di(q, dt, false)

# ---------- di duong ----------
func _trong(p: Vector2) -> bool:
	return not (game.blocked(p) or game.blocked(p + Vector2(4, 0)) or game.blocked(p - Vector2(4, 0)) or game.blocked(p + Vector2(0, 3)) or game.blocked(p - Vector2(0, 3)))

func _thang(a: Vector2, b: Vector2) -> bool:
	var n := maxi(1, int(a.distance_to(b) / 5.0))
	for i in range(1, n + 1):
		if not _trong(a.lerp(b, float(i) / n)):
			return false
	return true

func _di(to: Vector2, dt: float, tranh: bool) -> void:
	var a = game.arena
	var me: Vector2 = a.hero["pos"]
	if _phong != game.room or _to.distance_to(to) > 4.0:
		_phong = game.room
		_to = to
		_t = -1.0
		cu = me
	if game.clock >= _t:
		_t = game.clock + 0.5
		_w = game.nang.tim_duong(me, to, tranh)
	# vuong: dem thoi gian gan nhu dung yen
	ket = ket + dt if me.distance_to(cu) < 22.0 * dt else maxf(0.0, ket - dt * 2.0)
	cu = me
	if ket > 5.0:
		ket = 0.0
		if chay:
			dung("Vướng đường rồi, đi giúp một đoạn nhé.")
		else:
			san = false
			bao("Vướng đường, ngừng đi săn. Bấm lại để săn tiếp.")
		return
	if go_t > 0.0:
		go_t -= dt
		a.move = go_v
		return
	if ket > 0.5 and int(ket * 10.0) % 5 == 0:
		go_t = 0.22
		go_v = Vector2.from_angle(rd.randf() * TAU)
		_t = -1.0
	while _w.size() > 1 and me.distance_to(_w[0]) < 7.0:
		_w.remove_at(0)
	for i in range(mini(6, _w.size() - 1), 0, -1):          # cat goc cho muot
		if _thang(me, _w[i]):
			_w = _w.slice(i)
			break
	var dich := to
	if _w.size() > 1 or (_w.size() == 1 and me.distance_to(_w[0]) > 7.0):
		dich = _w[0]
	a.move = (dich - me).normalized() if dich.distance_to(me) > 1.5 else Vector2.ZERO

# ---------- danh ho ----------
func _danh(dt: float) -> void:
	var a = game.arena
	var h: Dictionary = a.hero
	var me: Vector2 = h["pos"]
	a.move = Vector2.ZERO
	a.hold_atk = false
	an_t -= dt
	sk_t -= dt
	goi_t -= dt
	if h["state"] == "noi" or a.foes.is_empty():
		return
	# tranh vung nguy hiem
	for z in a.zones:
		if z["dmg"] > 0.0 and z["t"] > 0.0 and me.distance_to(z["pos"]) < z["r"] + 9.0:
			a.move = (me - Vector2(z["pos"]) + Vector2(0.1, 0.1)).normalized()
			return
	for s in game.troi.strikes:
		if s["t"] < 0.85 and me.distance_to(s["pos"]) < 32.0:
			a.move = (me - Vector2(s["pos"]) + Vector2(0.1, 0.1)).normalized()
			return
	for s in a.shots:
		var v: Vector2 = me - Vector2(s["pos"])
		if v.length() < 40.0 and Vector2(s["v"]).normalized().dot(v.normalized()) > 0.8 and h["cd"] <= 0.0:
			_ne(Vector2(s["v"]).orthogonal())
			return
	for f in a.foes:
		if f["state"] != "bao":
			f.erase("tu_ne")
		elif f["t"] < 0.15 and not f.has("tu_ne") and me.distance_to(f["pos"]) < 120.0:
			f["tu_ne"] = true
			if rd.randf() < 0.75 and h["cd"] <= 0.0:
				_ne(Vector2(f["dir"]).orthogonal())
				return
	if h["db"].has("bong") and h["cd"] <= 0.0:
		_ne(h["dir"])
		return
	if not a.can_tell().is_empty():
		a.want_tell = 0.3
		return
	var f: Dictionary = a._nearest(me, 999.0, true)
	if f.is_empty() or f.get("khung", 0.0) > 0.0:           # chi con con dang khung: lai gan de ke not
		f = a._nearest(me, 999.0)
	if f.is_empty():
		return
	var to: Vector2 = Vector2(f["pos"]) - me
	var xa: float = to.length() - f["r"]
	if f.get("khung", 0.0) > 0.0:
		if xa > 14.0:
			a.move = _loi_toi(f["pos"])
		return
	if f.has("khien") and f["state"] != "rest" and f["stun"] <= 0.0 and Vector2(f["dir"]).dot(-to) > 0.0 and xa < 46.0:
		a.move = (to.orthogonal() + to * 0.3).normalized()
		return
	if xa > 20.0:
		a.move = _loi_toi(f["pos"])
	else:
		a.hold_atk = true
	ra_chieu(f, xa, [3, 1, 0, 2])
	if goi_t <= 0.0 and (a.foes.size() >= 3 or h["hp"] < h["max"] * 0.4):
		for id in game.st["call"].slice(0, 3):
			if a.cds.get(id, 0.0) <= 0.0 and a.call_friend(id):
				goi_t = 7.0
				break

# tung mot chieu da hoi, vua tam con f; dung chung cho tu danh va cho giu nut danh
func ra_chieu(f: Dictionary, xa: float, thu_tu: Array) -> void:
	var a = game.arena
	var h: Dictionary = a.hero
	if sk_t > 0.0 or not h["state"] in ["", "chem"] or a.mon().is_empty():
		return
	for i in thu_tu:
		var sk: Dictionary = a.sk_of(i)
		if not a.ready_sk(i) or sk["kind"] == "the" or xa > float(sk["r"]) * 0.8 or (sk["kind"] == "ho" and h["hp"] > h["max"] * 0.7):
			continue
		if i == 3 and a.foes.size() < 3 and a.waves.is_empty() and f["hp"] < f["max"] * 0.5:      # de danh tuyet chieu
			continue
		a.ask(i)
		sk_t = 0.7
		return

func _ne(v: Vector2) -> void:
	var a = game.arena
	var n := v.normalized()
	if n == Vector2.ZERO:
		n = Vector2.RIGHT
	var me: Vector2 = a.hero["pos"]
	if not a.ROOM.grow(-8).has_point(me + n * 40.0) or game.blocked(me + n * 30.0):
		n = -n
	a.move = n
	a.want_dodge = 0.15
	dem["ne"] += 1

func _loi_toi(p: Vector2) -> Vector2:
	_loi["pos"] = game.arena.hero["pos"]
	return game.arena._way(_loi, p)
