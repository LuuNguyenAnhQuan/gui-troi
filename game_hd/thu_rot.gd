extends RefCounted
# Bai thu do roi ra dat (rot, rot2, rot3) va tui do (tui, tui2).
var g

func dat(ok: bool, s: String) -> void:
	g._check(ok, s)

func cho(t: float) -> void:
	await g.get_tree().create_timer(t).timeout

func chay(game, part: String) -> void:
	g = game
	g.st = g._new_state()
	g.st["vo"] = ["hoa", "moc"]
	g.st["mon"] = "hoa"
	g.st["stage"] = 12
	for r in g.maps:
		g.st["seen"].append(r)
	g.enter("nui", Vector2(300, 250))
	g.busy = false
	g.lop.bien.clear()
	match part:
		"rot": await _so()
		"rot2": await _hinh()
		"rot3": await _tran()

func _dem() -> Dictionary:
	var d := {"do": 0, "da": 0, "vl": 0, "trang": 0, "diem": 0.0}
	for id in g.st["items"]:
		d["do"] += int(g.st["items"][id])
	for k in ["da", "vl", "trang"]:
		for x in g.st[k]:
			d[k] += int(g.st[k][x])
	return d

func _sach() -> void:
	g.st["items"] = {"riu1": 1, "ao1": 1, "com1": 1}
	for k in ["da", "vl", "trang"]:
		g.st[k] = {}
	g.st["xui"] = 0
	g.toasts.clear()
	g.nang.drops.clear()
	g.rot.ds.clear()
	g.rot.chuoi = 0

# cach thuong truoc khi co do roi, giu lai de so
func _cu(waves: Array, kieu: String) -> void:
	g.nhap_do(g.DO.roll_item(g.DO.roll_cap(kieu, int(g.st["xui"])), g.st["items"]))
	var dem := {}
	var ds: Array = []
	for w in waves:
		ds += w
	for k in ds:
		var v: String = g.rot.ho(k)
		dem[v] = dem.get(v, 0.0) + 0.7
	for v in dem:
		g.nang.add("vl", v, ceili(dem[v]), false)
	if randf() < (0.45 if kieu == "bay" else 0.75):
		g.nang.add("da", "kim1", 1, false)
	if kieu != "bay" or randf() < 0.5:
		g.nang.add("trang", "hoa", {"bay": 1, "truyen": 2}[kieu], false)

func _so() -> void:
	var a = g.arena
	# giong het duong di cua fight(): vao, tung con hien ra, tung con nga, ket
	var w := [["nang", "qua", "nang"], ["qua", "qua", "nang", "dalan"]]
	for kieu in ["bay", "truyen"]:
		var so: Array = []
		for cach in 2:
			_sach()
			g.rot.bat_ta = true
			var ta0: int = g.rot.dem["ta"]
			for i in 3000:
				if cach == 0:
					_cu(w, kieu)
				else:
					a.fighting = true
					g.rot.vao(w, kieu, true)
					for x in w:
						for k in x:
							var f: Dictionary = a.FOES[k].duplicate()
							f.merge({"kind": k, "pos": Vector2(300, 250), "max": f["hp"]})
							g.rot.sinh(f)
							g.rot.ha(f)
					a.fighting = false
					g.rot.ket(true)
					g.rot.chuoi = mini(g.rot.chuoi, 12)      # san lien tay thi chuoi quanh muc nay
					g.rot.ds.clear()
					g.lop.ds.clear()
					g.lop.bien.clear()
					a.pops.clear()
			var d := _dem()
			var cap := [0, 0, 0, 0, 0]
			for id in g.st["items"]:
				cap[g.DO.all[id]["cap"]] += int(g.st["items"][id])
			so.append(d)
			print("  %s %s, 3000 tran: do %.2f (cap %s) da %.2f vl %.2f trang %.2f, tinh anh %d" % ["cu " if cach == 0 else "moi", kieu, d["do"] / 3000.0, cap.slice(1), d["da"] / 3000.0, d["vl"] / 3000.0, d["trang"] / 3000.0, g.rot.dem["ta"] - ta0])
		for k in ["do", "da", "vl", "trang"]:
			var t: float = float(so[1][k]) / so[0][k]
			dat(t > 0.75 and t < 1.25, "%s %s: moi bang %d%% cu" % [kieu, k, int(t * 100.0)])
	g.rot.bat_ta = false
	# bang boss
	var than: Array = []
	for bac in 6:
		_sach()
		var c := [0, 0, 0, 0, 0]
		for i in 400:
			for x in g.rot.boss(Vector2(300, 250), bac):
				if x["loai"] == "do":
					c[g.DO.all[x["id"]]["cap"]] += 1
			g.rot.ds.clear()
		than.append(c[4] / 400.0)
		var d := _dem()
		print("  boss bac %d: Tot %.2f Quy %.2f Than %.2f | da %.1f vl %.1f trang %.1f" % [bac, c[2] / 400.0, c[3] / 400.0, c[4] / 400.0, d["da"] / 400.0, d["vl"] / 400.0, d["trang"] / 400.0])
	dat(than[0] < 0.12 and than[5] > 1.2 and range(5).all(func(i: int) -> bool: return than[i] < than[i + 1]), "boss bac cao thi do Than nhieu dan")
	# bao hiem
	_sach()
	g.st["xui"] = g.DO.XUI
	dat(g.DO.all[g.rot._mo({"loai": "do", "kieu": "bay"}, "nang")["id"]]["cap"] >= 3, "xui du 8 lan thi mon roi chac chan tu Quy")
	g.st["xui"] = 0
	g.st["xui_than"] = g.rot.XUI_THAN
	var ds: Array = g.rot.boss(Vector2(300, 250), 2)
	dat(g.DO.all[ds[0]["id"]]["cap"] == 4 and g.st["xui_than"] == 0, "xui 12 boss thi ra do Than")
	# da theo he
	var cung := 0
	for i in 600:
		for p in g.rot.tinh([["nang"]], "truyen"):
			for x in p["mon"]:
				if x["loai"] == "da":
					cung += int(x["id"].begins_with(g.rot.da_he(a.FOES["nang"]["he"])))
	dat(cung > 600 * 0.75 * 0.62, "da roi theo he cua quai: %d%%" % int(cung / 4.5))
	# tha() ghi vao gui ngay
	_sach()
	g.rot.tha(Vector2(300, 220), [{"loai": "do", "id": "riu3"}, {"loai": "da", "id": "hoa2", "n": 2}, {"loai": "vl", "id": "go", "n": 7}, {"loai": "trang", "id": "hoa", "n": 3}])
	dat(g.st["items"].get("riu3", 0) == 1 and g.nang.n("da", "hoa2") == 2 and g.nang.n("vl", "go") == 7 and g.nang.n("trang", "hoa") == 3, "tha: ghi vao gui ngay")
	dat(g.toasts.is_empty() and g.nang.drops.is_empty() and g.rot.ds.size() == 1 + 2 + 4 + 3, "  con nam ngoai dat thi chua bao, %d manh" % g.rot.ds.size())
	await cho(3.2)
	dat(g.rot.ds.is_empty() and g.toasts.size() == 1, "  tu hut ve het va bao ten mon")
	var go := 0
	for t in g.nang.drops:
		if t["icon"] == "vl_go":
			go = t["n"]
	dat(go == 7, "  so bao dung bang so roi (%d)" % go)
	g.rot.tha(Vector2(300, 220), [{"loai": "do", "id": "ao3"}])
	g.travel("rung", Vector2(120, 200))
	await cho(1.2)
	dat(g.room == "rung" and g.rot.ds.is_empty() and g.st["items"].get("ao3", 0) == 1, "doi vung khi do con nam dat: khong mat")
	# lai gan thi hut som
	g.enter("nui", Vector2(300, 250))
	g.lop.bien.clear()

func _tran() -> void:            # tran that, tu danh va tinh anh
	var a = g.arena
	seed(3)
	g.st["stage"] = 4
	g.st["items"]["riu4"] = 1
	g.wear("riu4")
	_check_roi_khi_danh()
	g.rot.ds.clear()
	g.busy = true
	g.loot_kind = "bay"
	g.tu.danh = true
	var n0 := _dem()
	g.rot.dem = {"roi": 0, "nhat": 0, "ta": 0, "mua": 0}
	for i in 3:
		var t0: float = g.clock
		var won: bool = await g.fight([["nang", "nang"], ["nang", "qua", "nang"]])
		dat(won, "tu danh thang tran %d trong %.1f giay" % [i, g.clock - t0])
	await cho(2.5)
	var n1 := _dem()
	dat(n1["do"] == n0["do"] + 3 and n1["vl"] > n0["vl"], "ba tran duoc ba mon, vat lieu %d" % (n1["vl"] - n0["vl"]))
	dat(g.rot.ds.is_empty() and g.rot.dem["roi"] == g.rot.dem["nhat"], "roi %d, nhat %d" % [g.rot.dem["roi"], g.rot.dem["nhat"]])
	# tinh anh
	var ta: Array = []
	g.rot.vao([["dalan"]], "bay", true)
	a.begin([["dalan"]])
	var f: Dictionary = a.foes[0]
	var m0: float = f["max"]
	g.rot.thanh_ta(f)
	dat(f["max"] == roundf(m0 * 2.2) and f.has("ta") and not f.has("to") and g.tu.duoc(), "tinh anh: mau %d thanh %d, tu san van danh" % [int(m0), int(f["max"])])
	await cho(0.6)
	await g._shot("tinh_anh")
	n0 = _dem()
	var hp := 0
	while a.fighting and hp < 1500:
		hp += 1
		await g.get_tree().process_frame
	g.rot.ket(true)
	n1 = _dem()
	dat(not a.fighting and n1["do"] == n0["do"] + 2, "ha tinh anh: hai mon do")
	g.tu.danh = false
	# thua giua chung: thu da roi thi giu, thu chua roi thi thoi
	n0 = _dem()
	g.rot.vao([["nang", "nang"]], "bay", true)
	a.begin([["nang", "nang"]])
	a._end(false)
	g.rot.ket(false)
	dat(_dem() == n0 and g.rot.chia.is_empty(), "thua khi chua ha con nao: khong duoc gi")
	g.busy = false

func _check_roi_khi_danh() -> void:
	var a = g.arena
	g.rot.vao([["nang"]], "bay", true)
	a.begin([["nang"]])
	a.foes[0]["khungroi"] = true
	a.foes[0]["pos"] = Vector2(a.hero["pos"]) + Vector2(60, 0)
	a.foes[0]["hp"] = 1.0
	a._hurt(a.foes[0], 50.0, "Kim", Vector2.ZERO)
	dat(g.rot.ds.size() >= 2, "quai nga la do bat ra ngay (%d vat)" % g.rot.ds.size())
	a._end(true)
	g.rot.ket(true)

func _hinh() -> void:
	var a = g.arena
	g.enter("nui", Vector2(300, 250))
	g.cam = g._cam_goal()
	g.lop.bien.clear()
	g.rot.tha(Vector2(300, 200), [{"loai": "do", "id": "dao1"}, {"loai": "do", "id": "gay2"}, {"loai": "do", "id": "riu3"}, {"loai": "do", "id": "ao4"}, {"loai": "da", "id": "hoa1"}, {"loai": "da", "id": "thuy3"}, {"loai": "vl", "id": "go", "n": 3}, {"loai": "vl", "id": "hon"}])
	for i in 5:
		await cho([0.25, 0.25, 0.45, 0.5, 0.45][i])
		await g._shot("roi%d" % i)
	await cho(1.0)
	await g._shot("nhan")
	await cho(3.0)
	g.enter("dong", Vector2(600, 330))
	g.cam = g._cam_goal()
	g.lop.bien.clear()
	g.st["items"] = {"riu1": 1}
	g.rot.boss(Vector2(640, 300), 5)
	for i in 4:
		await cho([0.6, 0.5, 0.6, 0.7][i])
		await g._shot("boss%d" % i)
	dat(true, "chup")
