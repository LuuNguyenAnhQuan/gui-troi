extends RefCounted
# Kiem vung san boss. aib = du lieu, cong, khoa mo, luu, thuong; aib1..aib6 = hai boss cua tung bac: moi don bao truoc va ne duoc;
# aibd1..aibd6 = do do dai tran voi do tuong ung (in dong DO); aibx1..aibx6 = anh; aibb = anh bang chon.
var g
var a
var v
const GIUA := [35, 75, 125, 175, 215, 262]      # suc manh giua khoang tung bac

func dat(ok: bool, s: String) -> void:
	g._check(ok, s)

func cho(s: float) -> void:
	var t: float = g.clock
	while g.clock - t < s:
		await g.get_tree().process_frame

func chay(game, part: String) -> void:
	g = game
	a = g.arena
	v = a.v9
	g.bot = false
	g.st = g._new_state()
	g.st["stage"] = 22
	g.st["vo"] = g.VO.ORDER.duplicate()
	g.st["mon"] = "hoa"
	g.st["party"] = ["coc", "gau", "cop"]
	g.st["call"] = ["ong", "giong"]
	g._sum()
	g.enter("xom", Vector2(g.maps["xom"]["start"][0], g.maps["xom"]["start"][1]))
	g.busy = false
	if part == "aib":
		await _luat()
	elif part == "aibb":
		await _anh_bang()
	elif part.begins_with("aibx"):
		await _anh(int(part.right(1)) - 1)
	elif part.begins_with("aibd"):
		await _do(int(part.substr(4, 1)) - 1, int(part.right(1)) - 1 if part.length() > 5 else -1)
	else:
		await _tung_don(int(part.right(1)) - 1)

# ---------- do cho dung muc suc manh ----------
# tim bo do + kham + bac vo gan so suc can nhat, uu tien do cap thap truoc (dung kieu nguoi choi gom dan)
func trang_bi(suc: int) -> int:
	var all: Dictionary = g.DO.goc
	var b := 0
	for i in GIUA.size():
		if suc >= GIUA[i] - 14:
			b = i
	g.st["stage"] = [6, 14, 24, 36, 46, 47][b]
	g.st["party"] = ["coc", "gau", "cop"]
	g.st["call"] = ["ong", "giong", "cua"]
	var ban: Array = a.FRIENDS.keys().filter(func(k: String) -> bool: return not g.st["party"].has(k) and not g.st["call"].has(k))
	g.st["call"] += ban.slice(0, [0, 5, 14, 24, 36, 48][b])
	g.st["bac"] = {}
	g.st["bac"]["hoa"] = [1, 1, 2, 2, 3, 3][b]
	for i in b + 1:                       # da san cac bac duoi moi boss 5 lan, bac nay moi 1 lan
		for id in v.SO.VUNG[i]["boss"]:
			v.so()[id] = 5 if i < b else 1
	var rd := RandomNumberGenerator.new()
	rd.seed = 5
	var tot := INF
	var giu := {}
	for lan in 6000:
		var w := {}
		var kh := {}
		for o in g.DO.O:
			var ds: Array = all.keys().filter(func(k: String) -> bool: return all[k]["o"] == g.DO.loai(o) and all[k]["cap"] <= [2, 3, 3, 4, 4, 4][b] and all[k]["cap"] >= [1, 1, 2, 2, 3, 4][b]) if lan < 1 or not _kho.has(o + str(b)) else _kho[o + str(b)]
			_kho[o + str(b)] = ds
			w[o] = ds[rd.randi() % ds.size()]
			if o == "nhan2" and w[o] == w["nhan"]:
				w[o] = ds[(ds.find(w[o]) + 1) % ds.size()]
			var ks: Array = []
			for i in g.nang.LO[all[w[o]]["cap"]]:
				if b > 0 and o != "an":                 # dung luat: mot mon khong hai vien cung mau
					_them(ks, (g.nang.DA.keys()[rd.randi() % 5] if b < 5 or rd.randf() < 0.3 else ["moc", "kim"][rd.randi() % 2]) + str(3 if b == 5 else rd.randi_range(1, [1, 1, 2, 2, 3, 3][b])))
			kh[w[o]] = ks
		g.st["wear"] = w
		g.st["kham"] = kh
		g._sum()
		var d := absf(g.pl.suc() - suc)
		if d < tot:
			tot = d
			giu = {"w": w, "kh": kh}
		if d == 0.0:
			break
	g.st["wear"] = giu["w"]
	g.st["kham"] = giu["kh"]
	for o in giu["w"]:
		g.st["items"][giu["w"][o]] = 30 if o == "an" else 1
	g._sum()
	return g.pl.suc()
var _kho := {}

func _them(ks: Array, s: String) -> void:
	if not ks.any(func(x: String) -> bool: return x.left(-1) == s.left(-1)):
		ks.append(s)

func vao(b: int) -> void:
	a._end(false)
	var s: Array = g.art.san[v.SO.VUNG[b]["id"]]["start"]
	g.enter(v.SO.VUNG[b]["id"], Vector2(s[0], s[1]))
	g.busy = false
	g.lock = Rect2()

# ---------- luat ----------
func _luat() -> void:
	dat(g.maps.size() == 37 and not g.maps.has("sanmay"), "37 vung cot truyen, vung san de rieng: %d" % g.maps.size())
	dat(g.art.san.size() == 6 and v.SO.BOSS.size() == 12, "6 vung san, 12 boss")
	for b in 6:
		var V: Dictionary = v.SO.VUNG[b]
		var m: Dictionary = g.art.san[V["id"]]
		dat(m["exits"].is_empty() and m["packs"].size() >= 3 and m["name"] != "", "%s: %d bai quai" % [V["id"], m["packs"].size()])
		for p in m["packs"]:
			for w in p["waves"]:
				for k in w:
					if not a.FOES.has(k) or not g.art.spr.has(k):
						dat(false, "thieu quai " + k)
		v.nap(V["id"])
		g.room = V["id"]
		var ok := true                    # hai san boss trong trai, khong vuong
		for i in 2:
			var c := Vector2(m["spots"]["sanboss%d" % i][0], m["spots"]["sanboss%d" % i][1])
			for j in 60:
				var q := c + Vector2.from_angle(TAU * j / 20.0) * Vector2(160, 86) * (0.33 + 0.33 * (j % 3))
				ok = ok and not g.blocked(q)
		dat(ok, V["id"] + ": hai san trong trai")
		# duong di tu cong toi hai san va moi bai
		var dau := Vector2i(int(m["start"][0]) >> 3, int(m["start"][1] + 7) >> 3)
		var vis := {dau: true}
		var q: Array = [dau]
		while not q.is_empty():
			var c: Vector2i = q.pop_back()
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if not vis.has(c + d) and not g.blocked(Vector2((c + d) * 8) + Vector2(4, -3)):
					vis[c + d] = true
					q.append(c + d)
		var den := true
		for p in [m["spots"]["sanboss0"], m["spots"]["sanboss1"], m["spots"]["congsan"]] + m["packs"].map(func(x: Dictionary) -> Array: return x["pos"]):
			den = den and (vis.has(Vector2i(int(p[0]) >> 3, int(p[1] + 7) >> 3)) or vis.has(Vector2i(int(p[0]) >> 3, int(p[1] + 23) >> 3)))
		dat(den, V["id"] + ": di toi duoc moi cho")
		for id in V["boss"]:
			var B: Dictionary = v.SO.BOSS[id]
			var du: bool = B["don"].all(func(x: String) -> bool: return v.SO.TEN_DON.has(x)) and B["gian"].all(func(x: String) -> bool: return v.SO.TEN_DON.has(x))
			dat(du and g.art.spr[id].has("white") and g.sounds.has("b_" + id) and g.sounds.has("d_" + id) and B["don"].size() >= 3, id + ": du hinh, tieng, ten don")
	v.nap("xom")
	g.room = "xom"
	dat(g.maps.size() == 37, "roi vung san thi ban do tra ve 37")
	# khoa mo theo suc
	var suc: int = g.pl.suc()
	var minh: int = g.cb.bac(suc)
	dat(v.vao_duoc(minh) and v.vao_duoc(minh + 1) and not v.vao_duoc(minh + 2) and v.vao_duoc(0), "suc %d: vao duoc toi bac %d" % [suc, minh + 1])
	g.st["stage"] = 3
	dat(not v.duoc_mo() and not g.hud.buttons().any(func(x: Dictionary) -> bool: return x["id"] == "san"), "giai doan 3 chua mo cong")
	g.st["stage"] = 4
	dat(v.duoc_mo() and g.hud.buttons().any(func(x: Dictionary) -> bool: return x["id"] == "san"), "giai doan 4 co nut san than")
	g.st["stage"] = 22
	# vao, ve dung cho cu
	var cu: Vector2 = a.hero["pos"]
	g.press("san", false)
	dat(g.overlay != null, "nut mo bang chon")
	g._close_overlay()
	v.vao(minh + 2)
	await cho(0.1)
	dat(g.room == "xom", "bac khoa thi khong vao duoc")
	await v.vao(0)
	dat(g.room == "sanmay" and v.o() and not g.st["seen"].has("sanmay") and g.goal.begins_with("Săn thần"), "vao rung may, muc tieu doi: " + g.goal)
	dat(g.things.size() == 3 and g.nang.qua("nui").is_empty(), "co cong va hai boss, khong lan vao chi duong")
	g.nang.dan = "chinh"
	await cho(0.3)
	g.press("chay", false)
	dat(not g.tu.chay, "khong tu chay theo cot truyen trong vung san")
	g._open_map()
	dat(g.overlay != null, "mo ban do trong vung san")
	g._close_overlay()
	# luu, doc trong vung san
	g._save()
	var x: Vector2 = a.hero["pos"]
	dat(g._load(), "doc duoc file luu trong vung san")
	dat(g.st["room"] == "sanmay" and Vector2(g.st["x"], g.st["y"]).distance_to(x) < 2.0, "doc lai dung cho")
	g.enter(g.st["room"], Vector2(g.st["x"], g.st["y"]))
	g._sum()
	await v.ve()
	dat(g.room == "xom" and Vector2(a.hero["pos"]).distance_to(cu) < 3.0 and g.maps.size() == 37, "tro ve dung cho cu")
	await v.vao(0)
	g.st["san_ve"] = ["khong_co", 1, 1]
	await v.ve()
	dat(g.room == "nui", "cho cu hong thi ve nui, khong ket")
	# bai quai nho danh duoc va quay lai
	trang_bi(75)
	v.so().clear()                       # bai nay dem tu so trang
	g._sum()
	g.st["stage"] = 22
	await v.vao(0)
	var p: Array = g.packs[0]["pos"]
	var n: int = g.packs.size()
	g.tu.danh = true
	g.bot = true
	a.hero["pos"] = Vector2(p[0], p[1]) + Vector2(20, 0)
	var t: float = g.clock
	await cho(0.3)
	while (a.fighting or g.busy) and g.clock - t < 60.0:
		await g.get_tree().process_frame
	g.bot = false
	g.tu.tat()
	dat(g.packs.size() == n - 1 and g.cho_ve.size() == 1, "ha bai quai, bai se quay lai")
	# thang: thuong, so, hoi lai
	var do0: int = _dem_do()
	a.hero["pos"] = v.giua_san("babi") + Vector2(0, 20)
	g._interact()
	await cho(0.5)
	dat(a.fighting and a.foes.size() == 1 and a.foes[0]["kind"] == "babi" and a.foes[0]["max"] == roundf(v.SO.BOSS["babi"]["hp"] * g.capdo.he_quai(g.capdo.VUNG_SAN[0])), "thach dau: mau dung bang so lieu, nhan phan cap")
	a.foes[0]["hp"] = a.foes[0]["max"] * 0.52
	a._hurt(a.foes[0], a.foes[0]["max"] * 0.05, "Kim", Vector2.ZERO)
	dat(a.foes[0]["phase"] == 2, "duoi nua mau thi noi gian")
	a.foes[0]["hp"] = 1.0
	a._hurt(a.foes[0], 50.0, "Kim", Vector2.ZERO)
	await cho(1.0)
	dat(not a.fighting and v.lan("babi") == 1 and _dem_do() >= do0 + 3, "thang: ghi so, %d mon moi" % (_dem_do() - do0))
	dat(v.con_hoi("babi") > 50.0 and v.con_hoi("babi") <= 90.0 and not await v.thach("babi"), "boss hoi lai sau %d giay" % ceili(v.con_hoi("babi")))
	v.hoi["babi"] = g.clock - 1.0
	var do1: int = _dem_do()
	v.thach("babi")
	await cho(0.3)
	a.foes[0]["hp"] = 1.0
	a._hurt(a.foes[0], 50.0, "Kim", Vector2.ZERO)
	await cho(1.0)
	dat(v.lan("babi") == 2 and _dem_do() == do1 + 2, "lan hai: dung 2 mon, khong thuong hai lan (%d)" % (_dem_do() - do1))
	# thua: ve cong, khong mat do
	var do2: int = _dem_do()
	v.thach("bamuoi")
	await cho(0.3)
	a.hero["hp"] = 0.0
	await cho(0.5)
	var s: Array = g.maps[g.room]["start"]
	dat(not a.fighting and Vector2(a.hero["pos"]).distance_to(Vector2(s[0], s[1])) < 3.0 and _dem_do() == do2 and v.lan("bamuoi") == 0 and v.con_hoi("bamuoi") <= 0.0, "thua: ve cong, khong mat do, thach lai duoc ngay")
	g._save()
	g._load()
	dat(v.lan("babi") == 2, "so san than con sau khi luu")
	dat(int(g.st["stage"]) == 22, "cot truyen khong doi")
	g.enter("nui", Vector2(300, 250))

func _dem_do() -> int:
	var x := 0
	var an := 0
	for k in g.st["items"]:
		if g.DO.all[k]["o"] == "an":
			an += int(g.st["items"][k])
		else:
			x += int(g.st["items"][k])
	return x + an / 3                    # mot mon do an roi ra la ba phan

# ---------- tung don ----------
func vao_tran(id: String, thu := false) -> void:
	v.hoi.erase(id)
	v.so()[id] = maxi(1, v.lan(id))
	if thu:
		g.st["party"] = []
		g.st["call"] = []
		a.set_party([])
	v.thach(id)
	await cho(0.1)

func _tung_don(b: int) -> void:
	trang_bi(GIUA[b])
	vao(b)
	g.bot = true
	v.chi_ne = true
	for id in v.SO.VUNG[b]["boss"]:
		var B: Dictionary = v.SO.BOSS[id]
		await vao_tran(id, true)
		for ph in [1, 2]:
			for m in (B["don"] if ph == 1 else B["gian"]):
				# mot lan dung yen: phai co bao truoc >= 0.45 giay; mot lan ne: mat mau it han
				var kq: Array = []
				for ne in [0, 1]:
					if a.foes.is_empty():
						dat(false, id + ": boss mat")
						return
					var f: Dictionary = v.con_boss()
					for x in a.foes.duplicate():
						if x != f:
							a.foes.erase(x)
					v.ds.clear()
					a.shots.clear()
					var c: Vector2 = a.ROOM.get_center()
					f.merge({"pos": c + Vector2(0, -20), "phase": ph, "hp": f["max"] * (0.9 if ph == 1 else 0.4), "state": "rest", "t": 99.0, "stun": 0.0, "an": false, "vt": Vector2.ZERO, "nhu": false, "dap": false, "mat_dau": 0.0, "i": 0, "vet": [], "n": 0, "w": 0.0}, true)
					a.hero["pos"] = c + (Vector2(40, 14) if m in ["cao", "quat", "vung"] else Vector2(66, 28))
					if m == "duoi" and ph == 1:
						f["qua"] = false
					a.hero["max"] = 9999.0
					a.hero["hp"] = 9999.0
					a.hero["inv"] = 0.0
					a.hero["stun"] = 0.0
					a.hero["state"] = ""              # cu ne cua luot truoc khong duoc keo sang luot nay
					v.keo = 0.0
					v.dem["trung"] = 0
					await g.get_tree().process_frame
					v._lay_da(f, m)
					if m == "duoi" and ph == 1:      # don sau lung: cho Khoi dung dung phia duoi
						v.ds.clear()
						v.quat(f["pos"], (Vector2(a.hero["pos"]) - Vector2(f["pos"])).angle(), 1.75, 92.0, 0.8, f["dmg"])
					var t: float = g.clock
					var dau := -1.0
					var tr := 0
					while g.clock - t < 7.0 and a.fighting:
						v.khon = 1.0 if ne == 1 else -1.0
						f["t"] = 99.0 if f["state"] == "rest" else f["t"]
						for x in a.foes:             # tay chan khong tinh vao don nay
							if x != f:
								x["stun"] = 1.0
						await g.get_tree().process_frame
						if dau < 0.0 and a.hero["hp"] < 9999.0:
							dau = g.clock - t
						tr = 0
						if f["state"] == "rest" and v.ds.is_empty() and a.shots.is_empty() and g.clock - t > 0.6:
							break
					kq.append([9999.0 - a.hero["hp"], dau])
				var goi: bool = m in ["goi", "meo"]
				dat(goi or kq[0][1] < 0.0 or kq[0][1] >= 0.45, "%s/%s gd%d: bao truoc %.2fs" % [id, m, ph, kq[0][1]])
				dat(goi or (kq[1][0] <= kq[0][0] * 0.5 or kq[1][0] <= B["dmg"] * 0.75), "%s/%s gd%d: dung yen mat %d, ne mat %d" % [id, m, ph, kq[0][0], kq[1][0]])
				if not goi and kq[0][0] == 0.0 and not m in ["mat", "songt", "la", "gai", "datquy", "luaq", "xoe"]:
					dat(false, "%s/%s gd%d: dung yen ma khong trung" % [id, m, ph])
		a.hero["max"] = 100.0
		a._end(false)
		await cho(0.5)

# ---------- do so ----------
func _do(b: int, chi := -1) -> void:
	var suc := trang_bi(GIUA[b])
	var ban := [g.st["party"].duplicate(), g.st["call"].duplicate()]
	print("DO bac %d suc %d do %s mau %d cong %d giam %d" % [b, suc, g.st["wear"].values(), 100 + g.g("mau"), g.g("cong"), g.g("do")])
	for id in v.SO.VUNG[b]["boss"]:
		if chi >= 0 and v.SO.VUNG[b]["boss"][chi] != id:
			continue
		for khon in [1.0, 0.0]:
			var tg: Array = []
			var th := 0
			var mau := 0.0
			for lan in 3:
				vao(b)
				g.st["party"] = ban[0].duplicate()
				g.st["call"] = ban[1].duplicate()
				a.set_party(g.st["party"])
				g._sum()
				seed(100 + lan)
				v.rd.seed = 77 + lan
				await vao_tran(id)
				g.bot = true
				v.khon = khon
				var t: float = g.clock
				var han: float = 0.0
				while a.fighting and g.clock - t < 240.0:
					var bo: Dictionary = v.con_boss()
					if not bo.is_empty():
						han = bo["hp"] / bo["max"]
					mau = a.hero["hp"] / a.hero["max"]
					await g.get_tree().process_frame
				var thang: bool = a.fighting == false and v.con_hoi(id) > 0.0
				tg.append("%d%s/hp%d%%/an%d" % [roundi(g.clock - t), "" if thang else "x(boss con %d%%)" % roundi(han * 100), roundi(mau * 100), a.rice])
				th += int(thang)
				a._end(false)
				await cho(0.4)
				g.busy = false
			print("DO %s %s thang %d/3 giay %s" % [id, "ne" if khon > 0.0 else "khong_ne", th, tg])
			dat(khon > 0.0 or th <= 1, "%s: khong ne thi thua" % id)
			dat(khon == 0.0 or th >= 2, "%s: biet ne thi thang" % id)

# ---------- anh ----------
func _anh_bang() -> void:
	trang_bi(125)
	g.st["stage"] = 24
	v.so().merge({"babi": 3, "bamuoi": 1, "mada": 2})
	g.troi.on = true
	await cho(0.4)
	await g._shot("hud")
	v.mo_bang()
	await cho(0.3)
	await g._shot("bang")
	v.bang._bam(3)
	await cho(0.2)
	await g._shot("canh_bao")
	v.bang._so()
	await cho(0.2)
	await g._shot("so")
	g._close_overlay()
	g._open_map()
	await cho(0.2)
	await g._shot("bando")
	g._close_overlay()

func _anh(b: int) -> void:
	trang_bi(GIUA[b])
	vao(b)
	g.cam = g._cam_goal()
	await cho(0.8)
	await g._shot("%d_cong" % b)
	for i in 2:
		var id: String = v.SO.VUNG[b]["boss"][i]
		var c: Vector2 = v.giua_san(id)
		a.hero["pos"] = c + Vector2(24, 18)
		g.cam = g._cam_goal()
		await cho(2.2)
		await g._shot("%s_dung" % id)
		await vao_tran(id)
		await cho(1.0)
		await g._shot("%s_ra" % id)
		var B: Dictionary = v.SO.BOSS[id]
		for ph in [1, 2]:
			for m in (B["don"] if ph == 1 else B["gian"]):
				var f: Dictionary = v.con_boss()
				f.merge({"phase": ph, "hp": f["max"] * (0.9 if ph == 1 else 0.4), "state": "rest", "stun": 0.0, "an": false, "vt": Vector2.ZERO, "pos": c + Vector2(-30, -16)}, true)
				a.pops.clear()
				v.ds.clear()
				a.shots.clear()
				a.hero["max"] = 9999.0
				a.hero["hp"] = 9999.0
				a.hero["pos"] = c + Vector2(66, 40)
				v._lay_da(f, m)
				await cho(minf(f["t"] * 0.75, 0.9))
				await g._shot("%s_%d%s_bao" % [id, ph, m])
				await cho(f["t"] + 0.12)
				await g._shot("%s_%d%s_no" % [id, ph, m])
				await cho(0.45)
				await g._shot("%s_%d%s_sau" % [id, ph, m])
		a.hero["max"] = 100.0
		a._end(false)
		await cho(1.5)
