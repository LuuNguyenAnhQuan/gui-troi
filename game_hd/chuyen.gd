extends RefCounted
# Chuyện riêng (game.cr): mỗi bạn đồng hành đã rủ có một chuỗi 5 hồi. Chỉ có ở chế độ chơi một mình.
#   hồi 0 săn quái quanh nhà · 1 lần theo dấu ở vùng thứ hai · 2 biến cố (giữ, đưa, vác) · 3 hạ bốn đầu đàn · 4 trùm, rồi về nghe kết
# Lời kể nằm trong chuyen_rieng.txt. Tiến độ: st["cr"][id] = [hồi, bước, đếm]; bước 0 chưa nhận, 1 đang làm, 2 về trả.
# Mảnh Thần Thoại (vl "manh"): xong một chuyện được một mảnh, đủ GHEP mảnh thì chọn một món Thần Thoại chưa có.
var game
var ds := {}                       # id -> {ten, v2, vat, trum, quai, nho, dau, bien, noi, ket}
var tran: Array = []               # [máu, đòn] nhân thêm cho trận của chuyện; rỗng là trận thường
var bat_thu := false               # bài tự kiểm cũ không có chuyện riêng xen vào
var _vung := {}                    # vùng -> các ô đi bộ tới được
var _cho := {}

const HOI := 5
const MO_CUNG := 3                 # mỗi lúc theo nhiều nhất ba chuyện
const GHEP := 15                   # số mảnh đổi một món Thần Thoại
const SAN := [40, 70]              # số quái phải hạ ở hồi 0: chuyện đầu .. chuyện cuối
const DAU := 7
const DAN := 4
const MANH := [1.6, 0.8]           # chuyện cuối cùng: quái thêm chừng này máu, đòn
const DUA := ["phuc", "moclan", "nguulang", "cop", "tho", "su", "ly", "chu"]
const VAC := ["khoaphu", "ailac", "congc", "cua", "dnoi", "khuongtn", "nuong", "tiem", "chungquy"]
const HUONG := [["góc tây bắc", "phía bắc", "góc đông bắc"], ["phía tây", "giữa vùng", "phía đông"], ["góc tây nam", "phía nam", "góc đông nam"]]

func lay() -> void:
	for l in FileAccess.get_file_as_string("res://chuyen_rieng.txt").split("\n", false):
		if l.begins_with("#"):
			continue
		var p := l.split("|")
		if p.size() == 11:
			ds[p[0]] = {"ten": p[1], "v2": p[2], "vat": p[3], "trum": p[4], "quai": p[5], "nho": p[6], "dau": p[7], "bien": p[8], "noi": p[9], "ket": p[10]}

func bat() -> bool:
	return not game.mang.on and not game.training and (not game.auto or bat_thu)

# ---------- tiến độ ----------
func hoi(id: String) -> int:
	return int(game.st["cr"].get(id, [0, 0, 0])[0])

func buoc(id: String) -> int:
	return int(game.st["cr"].get(id, [0, 0, 0])[1])

func dem(id: String) -> int:
	return int(game.st["cr"].get(id, [0, 0, 0])[2])

func dat(id: String, h: int, b: int, n := 0) -> void:
	game.st["cr"][id] = [h, b, n]

func xong(id: String) -> bool:
	return hoi(id) >= HOI

func so_hoi() -> int:
	var t := 0
	for id in game.st["cr"]:
		t += hoi(id)
	return t

func so_chuyen() -> int:
	return game.st["cr"].keys().filter(xong).size()

func nha(id: String) -> String:
	return "lang" if id == "giong" else game.nang.o_dau(id)

func mo(id: String) -> bool:              # đã rủ và đã từng tới cả hai vùng của chuyện
	return bat() and ds.has(id) and game.nang.co(id) and game.st["seen"].has(nha(id)) and game.st["seen"].has(ds[id]["v2"])

func dang() -> Array:                     # chuyện đang theo: đã nhận hồi nào đó mà chưa kể xong
	return game.st["cr"].keys().filter(func(id: String) -> bool: return not xong(id) and (hoi(id) > 0 or buoc(id) > 0) and mo(id))

func vung(id: String) -> String:          # nơi phải tới cho bước đang làm
	return nha(id) if buoc(id) != 1 or hoi(id) in [0, 2] else ds[id]["v2"]

func can(id: String) -> int:
	match hoi(id):
		0: return roundi(lerpf(SAN[0], SAN[1], so_hoi() / float(HOI * ds.size())))
		1: return DAU
		3: return DAN
	return 1

func he() -> Array:
	var t := clampf(so_hoi() / float(HOI * maxi(1, ds.size())), 0.0, 1.0)
	return [1.0 + MANH[0] * t, 1.0 + MANH[1] * t]

func san_day() -> String:                 # chuyện đang cần săn quái ở vùng này
	if bat():
		for id in dang():
			if hoi(id) == 0 and buoc(id) == 1 and nha(id) == game.room:
				return id
	return ""

func he_tran() -> Array:                  # gọi trong arena._spawn
	return tran if not tran.is_empty() else (he() if game.loot_kind == "bay" and san_day() != "" else [])

func diet(n: int) -> void:                # thắng một bầy quái ngoài bãi
	var id := san_day()
	if id == "":
		return
	var c := can(id)
	var k := mini(dem(id) + n, c)
	dat(id, 0, 2 if k >= c else 1, k)
	game.notice = ["%s: đã hạ %d/%d%s" % [ds[id]["ten"], k, c, ". Về kể cho %s" % ten(id) if k >= c else ""], 5.0]
	if k >= c:
		game.lop.hien("xong_viec", game.arena.hero["pos"], 1.0)
		_dan(id)

func ten(id: String) -> String:
	return game.arena.FRIENDS[id]["name"]

func _dan(id: String) -> void:            # vệt sáng chuyển theo bước mới
	if game.nang.dan == "" or game.nang.dan.begins_with("cr:"):
		game.nang.dan = "cr:" + id
		game.nang._line_t = -1.0

# ---------- chỗ đứng: chỉ chọn nơi đi bộ tới được, lúc nào cũng giống nhau ----------
func _o(r: String) -> Array:
	if _vung.has(r):
		return _vung[r]
	var m: Dictionary = game.maps[r]
	var g: Array = m["solid"]
	var dau := Vector2i(int(m["start"][0]) >> 3, int(m["start"][1] + 7) >> 3)
	var vis := {dau: true}
	var q: Array = [dau]
	var i := 0
	while i < q.size():
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var c: Vector2i = q[i] + d
			if not vis.has(c) and c.x >= 0 and c.y >= 0 and c.y < g.size() and c.x < g[0].length() and g[c.y][c.x] != "1":
				vis[c] = true
				q.append(c)
		i += 1
	var out: Array = []
	for c in q:
		var p := Vector2(c) * 8.0 + Vector2(4, -3)
		if p.x < 40 or p.y < 50 or p.x > m["w"] - 40 or p.y > m["h"] - 40:
			continue
		var thoang := true
		for x in range(-2, 3):
			for y in range(-1, 2):
				thoang = thoang and vis.has(c + Vector2i(x, y))
		if thoang:
			out.append(p)
	_vung[r] = out
	return out

func _tranh(r: String) -> Array:          # người, vật, cửa ra, bia ải: đừng đặt đè lên
	var m: Dictionary = game.maps[r]
	var out: Array = []
	for k in m["spots"]:
		out.append(Vector2(m["spots"][k][0], m["spots"][k][1]))
	for e in m["exits"]:
		out.append(Vector2(e["rect"][0] + e["rect"][2] / 2.0, e["rect"][1] + e["rect"][3] / 2.0))
	for k in game.nang.AI:
		if game.nang.AI[k]["room"] == r:
			out.append(game.nang.AI[k]["pos"])
	return out

func cho_diem(id: String, h: int) -> Array:      # n chỗ của hồi h, rải xa nhau
	var kh := "%s%d" % [id, h]
	if _cho.has(kh):
		return _cho[kh]
	var r: String = ds[id]["v2"] if h in [1, 3, 4] else nha(id)
	var o := _o(r)
	var tr := _tranh(r)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("chuyen" + kh)
	var out: Array = []
	for n in [0, DAU, 1, DAN, 1][h]:
		var best: Vector2 = o[0]
		var diem := -1.0
		for i in 60:
			var p: Vector2 = o[rng.randi() % o.size()]
			var gan := 260.0
			for q in tr:
				gan = minf(gan, p.distance_to(q) * 2.0)
			for q in out:
				gan = minf(gan, p.distance_to(q))
			if gan > diem:
				diem = gan
				best = p
		out.append(best)
	_cho[kh] = out
	return out

func cho_nha(id: String) -> Vector2:
	if id != "giong":
		var p: Array = game.maps[nha(id)]["spots"][id]
		return Vector2(p[0], p[1])
	return cho_diem("giong", 2)[0]

func huong(r: String, p: Vector2) -> String:
	return HUONG[clampi(int(p.y * 3.0 / game.maps[r]["h"]), 0, 2)][clampi(int(p.x * 3.0 / game.maps[r]["w"]), 0, 2)]

# ---------- bày lên bản đồ, gọi trong enter() ----------
func bay() -> void:
	game.things = game.things.filter(func(t: Dictionary) -> bool: return not t["id"].begins_with("cr_") and not t["id"].begins_with("crv_"))
	if not bat():
		return
	for id in ds:
		if xong(id) or not mo(id):
			continue
		if nha(id) == game.room:
			var theo: bool = game.st["party"].has(id)          # bạn đang đi theo thì để lại tay nải ở chỗ cũ
			game._thing("cr_" + id, ("Tay nải của %s" if theo else "%s") % ten(id), cho_nha(id), "tui" if theo else game.LOOK[id][1] if game.LOOK.has(id) else "giong")
		if buoc(id) != 1 or ds[id]["v2"] != game.room:
			continue
		match hoi(id):
			1: game._thing("crv_" + id, ds[id]["vat"], cho_diem(id, 1)[dem(id)], "")
			3: game._thing("crv_" + id, "Đầu đàn %s" % game.arena.FOES[quai_vung(id)[0]]["name"], cho_diem(id, 3)[dem(id)], quai_vung(id)[0])
			4: game._thing("crv_" + id, ds[id]["trum"], cho_diem(id, 4)[0], ds[id]["quai"])

func can_goi(tid: String) -> bool:        # dấu ! trên đầu
	return tid.begins_with("crv_") or tid.begins_with("cr_") and (buoc(tid.substr(3)) != 1 or hoi(tid.substr(3)) == 2)

func ve(c: CanvasItem, t: Dictionary) -> bool:      # dấu vết chỉ lóe khi lại gần; trả về true nếu đã tự vẽ
	if not t["id"].begins_with("crv_") or t["look"] != "":
		return false
	game.pl.ve_bimat(c, t["pos"])
	return true

# ---------- quái ----------
func quai_vung(id: String) -> Array:      # các loài thường gặp của vùng làm bước này
	var r: String = ds[id]["v2"] if hoi(id) in [1, 3, 4] else nha(id)
	var out: Array = []
	for p in game.maps[r]["packs"]:
		for w in p["waves"]:
			for k in w:
				if not out.has(k) and not game.arena.FOES[k]["ai"] in game.arena.BOSS:
					out.append(k)
	return out if not out.is_empty() else [ds[id]["quai"]]

func _dot(id: String, so: Array) -> Array:       # so = [3, 4, 5]: mỗi đợt mấy con
	var q := quai_vung(id)
	var out: Array = []
	for i in so.size():
		var w: Array = []
		for j in so[i]:
			w.append(q[(i + j) % q.size()])
		out.append(w)
	return out

func _danh(waves: Array, job := {}) -> bool:
	tran = he()
	if job.has("tuong"):                  # trùm đứng trên bản đồ bước vào trận: khỏi hiện hai con
		game.things = game.things.filter(func(t: Dictionary) -> bool: return not t["id"].begins_with("crv_"))
	var ok: bool = await game.fight(waves, job)
	tran = []
	if not ok:
		game.enter(game.room, game.arena.hero["pos"])
	return ok

# ---------- nói chuyện ----------
func noi_vat(tid: String) -> void:
	if tid.begins_with("crv_"):
		await _lam(tid.substr(4))
	else:
		await _nguoi(tid.substr(3))

func _nguoi(id: String) -> void:
	var d: Dictionary = ds[id]
	var t: String = ten(id).to_upper()
	if buoc(id) == 2:
		await _tra(id)
		return
	if buoc(id) == 1:
		if hoi(id) == 2:
			await _bien_co(id)
			return
		await game.noi(t, viec(id) + ". Cậu cứ thong thả.")
		if await game.choose(["Tớ đi đây.", "Để chuyện này lại sau."]) == 1:
			dat(id, hoi(id), 0, dem(id))      # tạm gác: số đã đếm vẫn còn
			game.nang.dan = "" if game.nang.dan == "cr:" + id else game.nang.dan
			game.enter(game.room, game.arena.hero["pos"])
		return
	if dang().filter(func(x: String) -> bool: return buoc(x) > 0 and x != id).size() >= MO_CUNG:
		await game.noi("KHÔI", "Mình đang dở %d chuyện rồi. Kể xong bớt đã." % MO_CUNG)
		return
	match hoi(id):
		0: await game.noi(t, d["nho"])
		1: await game.noi(t, "Quanh đây yên rồi. Giờ sang %s, lần theo %s giúp." % [game.maps[d["v2"]]["name"], d["vat"].left(1).to_lower() + d["vat"].substr(1)])
		2: await game.noi(t, d["bien"])
		3: await game.noi(t, "Đứng sau chuyện này là %s. Muốn gặp nó phải hạ bốn con đầu đàn ở %s đã." % [d["trum"], game.maps[d["v2"]]["name"]])
		4: await game.noi(t, "%s ra mặt rồi. Lần này là lần cuối." % d["trum"])
	if await game.choose(["Tớ giúp.", "Để sau."]) == 1:
		return
	if hoi(id) == 2:
		dat(id, 2, 1)
		await _bien_co(id)
		return
	_nhan(id)

func _nhan(id: String) -> void:
	dat(id, hoi(id), 1, dem(id))
	if hoi(id) == 0 and nha(id) == game.room and game.packs.is_empty() and game.cho_ve.is_empty():      # bãi đã sạch từ trước: quái kéo về
		game.packs = game.maps[game.room]["packs"].duplicate(true)
		game.yen_den = game.clock + 3.0
	game.nang.dan = "cr:" + id
	game.nang._line_t = -1.0
	_nhac(id)
	game.enter(game.room, game.arena.hero["pos"])

func _nhac(id: String) -> void:
	game.notice = [viec(id), 7.0]

func viec(id: String) -> String:          # một dòng việc đang làm
	var d: Dictionary = ds[id]
	var v: String = game.maps[vung(id)]["name"]
	if buoc(id) == 0:
		return "Gặp %s ở %s" % [ten(id), v]
	if buoc(id) == 2:
		return "Về %s kể lại cho %s" % [v, ten(id)]
	match hoi(id):
		0: return "Hạ quái ở %s: %d/%d" % [v, dem(id), can(id)]
		1: return "Tìm %s ở %s, %s: %d/%d" % [d["vat"].left(1).to_lower() + d["vat"].substr(1), huong(d["v2"], cho_diem(id, 1)[dem(id)]), v, dem(id), DAU]
		2: return "Giúp %s qua cơn nguy ở %s" % [ten(id), v]
		3: return "Hạ đầu đàn ở %s: %d/%d" % [v, dem(id), DAN]
	return "Hạ %s ở %s" % [d["trum"], v]

func _tien(id: String) -> void:           # xong một phần việc ngoài đường
	var n := dem(id) + 1
	dat(id, hoi(id), 2 if n >= can(id) else 1, n)
	_dan(id)
	_nhac(id)
	game.enter(game.room, game.arena.hero["pos"])

func _lam(id: String) -> void:
	var d: Dictionary = ds[id]
	match hoi(id):
		1:
			var n := dem(id)
			if n % 2 == 1:
				await game.noi("", "Vừa cúi xuống thì có tiếng động sau lưng. Có kẻ canh sẵn!")
				if not await _danh(_dot(id, [4, 4, 5])):
					return
			await game.noi("", d["dau"] if n == DAU - 1 else "Nhặt được: %s. Dấu còn mới, kẻ kia đi chưa xa." % d["vat"])
			_tien(id)
		3:
			if await _danh(_dot(id, [4, 5]) + [[quai_vung(id)[0], quai_vung(id)[-1], quai_vung(id)[0]]], {"tuong": quai_vung(id)[0], "ten_tuong": "Đầu Đàn " + game.arena.FOES[quai_vung(id)[0]]["name"], "nhan": 5.0}):
				_tien(id)
		4:
			await game.noi(d["trum"].to_upper(), d["noi"])
			if await game.choose(["Đánh.", "Chưa phải lúc."]) == 1:
				return
			if await _danh(_dot(id, [4, 5]) + [_dot(id, [2])[0]], {"tuong": d["quai"], "ten_tuong": d["trum"], "nhan": 16.0}):
				_tien(id)

func _bien_co(id: String) -> void:
	var o := cho_nha(id)
	var hinh: String = "tui" if game.st["party"].has(id) else (game.LOOK[id][1] if game.LOOK.has(id) else "giong")
	var m: float = 600.0 * he()[1] * (1.0 + 0.02 * minf(float(game.st["stage"]), 53.0))
	var job := {}
	var xa := _xa(o)
	var w := _dot(id, [3, 4, 4, 5, 5])
	if xa != Vector2.INF and id in DUA:
		job = {"kind": "hotong", "ten": "Đưa %s tới nơi an toàn" % ten(id), "hinh": hinh, "pos": o, "b": xa, "hp": m, "max": m}
		w = _dot(id, [3, 4, 4, 5])
	elif xa != Vector2.INF and id in VAC:
		job = {"kind": "ganh", "ten": "Vác đồ giúp %s" % ten(id), "lay": "Nặng đấy, đi!", "roi": "Rơi mất rồi!", "quai": quai_vung(id)[0], "do": "tui", "a": xa, "b": o, "need": 12, "done": 0}
		w = _dot(id, [2])
	else:
		job = {"kind": "giu", "ten": "Che chở cho %s" % ten(id), "hinh": hinh, "pos": o, "hp": m, "max": m}
	game.things = game.things.filter(func(t: Dictionary) -> bool: return t["id"] != "cr_" + id)
	if await _danh(w, job):
		dat(id, 2, 2, 1)
		game._chot()
		await _tra(id)

func _xa(o: Vector2) -> Vector2:          # một chỗ cách chừng nửa màn hình, đường thẳng tới đó không vướng gì
	for l in [190.0, 160.0, 130.0]:
		for i in 16:
			var b := o + Vector2.from_angle(TAU * i / 16.0) * Vector2(l, l * 0.6)
			var ok := true
			for j in range(1, 13):
				var p := o.lerp(b, j / 12.0)
				ok = ok and not game.blocked(p) and p.x > 40 and p.y > 60 and p.x < game.maps[game.room]["w"] - 40 and p.y < game.maps[game.room]["h"] - 40
			if ok:
				return b
	return Vector2.INF

# ---------- trả việc ----------
func _tra(id: String) -> void:
	var h := hoi(id)
	var t: String = ten(id).to_upper()
	if h == HOI - 1:
		await game.noi(t, ds[id]["ket"])
	else:
		await game.noi(t, ["Quanh đây thở được rồi. Cảm ơn cậu.", "Ra thế. Tôi hiểu rồi.", "Qua được rồi! May mà có cậu.", "Đường tới chỗ nó đã trống."][h])
	var mon: Array = _ba_mon(id) if h == HOI - 1 else []
	var chon := 0
	if not mon.is_empty():
		await game.noi(t, "Cậu lấy một món làm kỷ niệm nhé.")
		chon = await game.choose(mon.map(func(k: String) -> String: return "%s (%s)" % [game.DO.all[k]["ten"], game.DO.TEN_O[game.DO.all[k]["o"]]]))
	dat(id, h + 1, 0)                     # ghi tiến độ trước rồi mới phát thưởng: tắt ngang cũng không nhận hai lần
	game.capdo.viec(0.12)
	game.kho.them_xu(120 + 4 * so_hoi())
	game.nang.add("vl", "hon", 1)
	game.nang.add("vl", "mai", 1)
	if not mon.is_empty():
		game.nang.add("vl", "manh", 1)
		game.nang.add("vl", "keo", 1)
		game.give(mon[chon])
		game.notice = ["Kể xong chuyện “%s” (%d/%d)" % [ds[id]["ten"], so_chuyen(), ds.size()], 7.0]
		if game.nang.dan == "cr:" + id:
			game.nang.dan = ""
		game._chot()
		game._save()
		game.enter(game.room, game.arena.hero["pos"])
		return
	game.enter(game.room, game.arena.hero["pos"])
	game._chot()
	game._save()
	await _nguoi(id)                      # kể luôn hồi sau, khỏi phải bấm lại

func _ba_mon(id: String) -> Array:        # gieo theo tên chuyện: thoát ra vào lại vẫn ba món ấy. Ba món Thần khác loại, ưu tiên món chưa có
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("mon" + id)
	var out: Array = []
	for o in ["vu", "ao", "bua", "nhan"]:
		var p: Array = game.DO.goc.keys().filter(func(k: String) -> bool: return game.DO.goc[k]["cap"] == 4 and game.DO.goc[k]["o"] == o)
		var moi: Array = p.filter(func(k: String) -> bool: return game.kho.dang_co(k).is_empty())
		var tu: Array = moi if not moi.is_empty() else p
		out.append(tu[rng.randi() % tu.size()])
	out.remove_at(rng.randi() % 4)
	return out

# ---------- ghép Mảnh Thần Thoại ----------
func thieu() -> Array:
	return game.DO.goc.keys().filter(func(k: String) -> bool: return game.DO.goc[k]["cap"] == 5 and game.kho.dang_co(k).is_empty())

func ghep_duoc() -> bool:
	return bat() and game.nang.n("vl", "manh") >= GHEP and not thieu().is_empty()

func ghep(k: String) -> bool:
	if not ghep_duoc() or not thieu().has(k) or game.arena.fighting:
		return false
	game.nang.add("vl", "manh", -GHEP)
	game.give(k)
	return true

func bang_ghep() -> void:
	game._close_overlay()
	var v: VBoxContainer = game._window()
	game.gdn.dau(v, "Ghép Mảnh Thần Thoại", "", [game._label("%d mảnh đổi một món chưa có" % GHEP, 9)])
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(448, 208)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var l := VBoxContainer.new()
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(l)
	for k in thieu():
		var d: Dictionary = game.DO.goc[k]
		var m: String = k
		l.add_child(game._button("%s (%s)" % [d["ten"], game.DO.TEN_O[d["o"]]], func() -> void:
			if ghep(m):
				game._close_overlay()))

# ---------- dẫn đường và bảng N ----------
func dich(id: String) -> Array:
	if not ds.has(id) or xong(id) or not mo(id):
		return []
	if buoc(id) != 1 or hoi(id) == 2:
		return [nha(id), "cr_" + id]
	if hoi(id) == 0:
		return [nha(id), "bay"]
	return [ds[id]["v2"], "vung" if hoi(id) == 1 and game.room != ds[id]["v2"] else "crv_" + id]

func cho_vat(tid: String) -> Vector2:
	if tid.begins_with("cr_"):
		return cho_nha(tid.substr(3))
	var id := tid.substr(4)
	return cho_diem(id, hoi(id))[mini(dem(id), can(id) - 1)] if hoi(id) in [1, 3, 4] else Vector2.INF

func ten_vat(tid: String) -> String:
	if tid.begins_with("cr_"):
		return ten(tid.substr(3))
	var id := tid.substr(4)
	return ds[id]["trum"] if hoi(id) == 4 else ("đầu đàn" if hoi(id) == 3 else ds[id]["vat"].left(1).to_lower() + ds[id]["vat"].substr(1))

func bang(l: VBoxContainer) -> void:
	if not bat():
		return
	var ds_mo: Array = ds.keys().filter(func(k: String) -> bool: return mo(k) and not xong(k))
	if ds_mo.is_empty() and so_chuyen() == 0:
		return
	l.add_child(game._label("Chuyện riêng của bạn đồng hành: %d/%d chuyện, %d/%d hồi" % [so_chuyen(), ds.size(), so_hoi(), HOI * ds.size()], 10, Color("#ffb070")))
	var h := HBoxContainer.new()
	l.add_child(h)
	h.add_child(game._label("Mảnh Thần Thoại %d/%d: mỗi chuyện kể xong được một mảnh " % [game.nang.n("vl", "manh"), GHEP], 9, Color("#ff8a7a")))
	if ghep_duoc():
		h.add_child(game._button("Ghép", bang_ghep))
	var d := dang()
	for id in d:
		game.nang._viec(l, "cr:" + id, "%s: %s" % [ten(id), ds[id]["ten"]], "hồi %d/%d. %s" % [hoi(id) + 1, HOI, viec(id).replace(" ở " + game.maps[vung(id)]["name"], "").replace(", " + game.maps[vung(id)]["name"], "")])
	var moi: Array = ds_mo.filter(func(k: String) -> bool: return not d.has(k))
	for id in moi.slice(0, 8):
		game.nang._viec(l, "cr:" + id, "%s: %s" % [ten(id), ds[id]["ten"]], "chưa nhận")
	if moi.size() > 8:
		l.add_child(game._label("và %d chuyện nữa đang đợi" % (moi.size() - 8), 9, Color("#b8aa90")))

func nhac() -> bool:                      # lần đầu có chuyện để nghe
	if game.st["biet"].has("n_cr") or not bat() or not ds.keys().any(mo):
		return false
	game.st["biet"].append("n_cr")
	game.notice = ["Bạn đồng hành có chuyện riêng muốn nhờ! Bấm N để xem.", 8.0]
	return true

# ---------- file lưu ----------
func don() -> void:
	var out := {}
	for id in game.st["cr"]:
		var x: Variant = game.st["cr"][id]
		if not ds.has(id) or typeof(x) != TYPE_ARRAY or x.size() != 3 or not x.all(func(y: Variant) -> bool: return typeof(y) in [TYPE_INT, TYPE_FLOAT]):
			continue
		var h := clampi(int(x[0]), 0, HOI)
		var b := clampi(int(x[1]), 0, 2) if h < HOI else 0
		var n := maxi(0, int(x[2]))
		if b == 1:                        # đang làm thì chưa thể đủ số
			n = mini(n, [SAN[0] - 1 if n >= SAN[1] else n, DAU - 1, 0, DAN - 1, 0][h])
		out[id] = [h, b, n]
	game.st["cr"] = out
