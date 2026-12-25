extends RefCounted
# Nguoi choi khac trong pho Bao Hoang Thien. May chu chia kenh 30 nguoi, gui vi tri 6 lan moi giay; o day keo cho muot.

const GUI_MOI := 0.16
const TOI_DA_VE := 30
var game
var m                              # mang.gd
var ng := {}                       # so -> {id, ten, cap, nv, cuoi, p (dang ve), toi (dich), h, di, loi, loi_t}
var toi_so := 0
var kenh := 0
var ma := ""                       # ma tran, "" la chua vao
var _dang := false
var _t := 0.0
var _cho := 0.0
var _cu := []
var _yen := 0.0
var _cuoi := ""

func trong() -> bool:              # dang dung trong pho chung
	return ma != ""

func dut() -> void:
	ma = ""
	_dang = false
	ng.clear()
	_cu = []

func nhip(dt: float) -> void:
	var o: bool = m.song and not m.vd.dang and game.room != "" and game.bht.o() and not game.arena.fighting
	if not o:
		if ma != "":
			m.gui({"match_leave": {"match_id": ma}})
			dut()
		return
	_cho -= dt
	if ma == "":
		if not _dang and _cho <= 0.0:
			_vao()
		return
	_t += dt
	_yen += dt
	var h: Dictionary = game.arena.hero
	var d: Vector2 = h["dir"]
	var x := [roundi(h["pos"].x), roundi(h["pos"].y), (1 if d.x >= 0.0 else 3) if absf(d.x) > absf(d.y) * 0.8 else (0 if d.y > 0.0 else 2), 1 if game.arena.move != Vector2.ZERO and game.overlay == null and not game.dlg.visible else 0]
	if _t >= GUI_MOI and (x != _cu or _yen > 1.0):      # dung yen van nhac moi giay: lo bi may chu ghim lai vi di qua nhanh thi tu khop
		_t = 0.0
		_yen = 0.0
		_cu = x
		_gui(1, x)
	if game.cuoi.dang() != _cuoi:
		_cuoi = game.cuoi.dang()
		_gui(5, {"cuoi": _cuoi})
	for k in ng:
		var a: Dictionary = ng[k]
		var xa: float = a["p"].distance_to(a["toi"])
		if xa > 240.0:
			a["p"] = a["toi"]
		else:                      # duoi theo trong chung mot nhip gui
			a["p"] = a["p"].move_toward(a["toi"], maxf(40.0, xa * 5.5) * dt)
		a["chay"] = xa > 1.5 or a["di"]
		a["loi_t"] = maxf(0.0, a["loi_t"] - dt)

func _vao() -> void:
	_dang = true
	var r: Dictionary = await m.rpc_goi("pho")
	if r["ma"] != 200 or not m.song:
		_dang = false
		_cho = 3.0
		return
	m.gui({"match_join": {"match_id": r["d"]["id"]}}, func(t: Dictionary) -> void:
		_dang = false
		if t.has("match"):
			if game.bht.o():
				ma = str(t["match"]["match_id"])
				_cuoi = ""         # nhac lai con dang cuoi cho chac
			else:
				m.gui({"match_leave": {"match_id": t["match"]["match_id"]}})
		else:
			_cho = 2.0)

func _gui(op: int, d) -> void:
	m.gui({"match_data_send": {"match_id": ma, "op_code": str(op), "data": Marshalls.utf8_to_base64(JSON.stringify(d))}})

func noi(t: String) -> bool:
	if ma == "":
		return false
	_gui(3, {"t": t})
	return true

func _them(d: Dictionary) -> void:
	var nv: String = d.get("nv", "khoi") if game.nv.DS.has(d.get("nv", "khoi")) else "khoi"
	var c: String = d.get("cuoi", "") if game.cuoi.DS.has(d.get("cuoi", "")) else ""
	if m.da_chan(str(d["id"])):
		return
	var p := Vector2(float(d["x"]), float(d["y"]))
	ng[int(d["so"])] = {"id": str(d["id"]), "ten": str(d["ten"]), "cap": int(d["cap"]), "nv": nv, "cuoi": c, "p": p, "toi": p, "h": int(d["h"]), "di": bool(d["di"]), "chay": false, "trai": false, "loi": "", "loi_t": 0.0}

func nhan(op: int, d) -> void:
	match op:
		10:
			ng.clear()
			toi_so = int(d["toi"])
			kenh = int(d["kenh"])
			for x in d["ds"]:
				_them(x)
			m.doi_ban.emit()
		11:
			_them(d)
			m.doi_ban.emit()
		12:
			for x in d:
				ng.erase(int(x))
			m.doi_ban.emit()
		13:
			for x in d:
				if ng.has(int(x[0])):
					var a: Dictionary = ng[int(x[0])]
					a["toi"] = Vector2(float(x[1]), float(x[2]))
					a["h"] = int(x[3])
					a["di"] = bool(x[4])
		14:
			m.them_cau("khu", str(d["id"]), str(d["n"]), str(d["t"]))
			if ng.has(int(d["so"])):
				ng[int(d["so"])]["loi"] = str(d["t"])
				ng[int(d["so"])]["loi_t"] = 5.0
			elif int(d["so"]) == toi_so:
				loi_minh = str(d["t"])
				loi_minh_den = Time.get_ticks_msec() + 5000
		15:
			if ng.has(int(d["so"])) and (d["cuoi"] == "" or game.cuoi.DS.has(d["cuoi"])):
				ng[int(d["so"])]["cuoi"] = d["cuoi"]
		16:
			m.bang.bao_loi(str(d["t"]))

var loi_minh := ""
var loi_minh_den := 0

func bo(id: String) -> void:       # vua chan ai thi nguoi do bien khoi man hinh minh
	for k in ng.keys():
		if ng[k]["id"] == id:
			ng.erase(k)

func ten_cua(id: String) -> String:
	for k in ng:
		if ng[k]["id"] == id:
			return ng[k]["ten"]
	return "?"

func cham(p: Vector2) -> String:   # bam trung ai (toa do ban do); "" la khong ai
	var gan := ""
	var xa := 20.0
	for k in ng:
		var x: float = p.distance_to(ng[k]["p"] - Vector2(0, 4))
		if x < xa:
			xa = x
			gan = ng[k]["id"]
	return gan

# ---------- ve ----------
func xep(order: Array) -> void:
	var v := Rect2(game.cam, Vector2(480, 270)).grow(40)
	var n := 0
	for k in ng:
		var a: Dictionary = ng[k]
		if v.has_point(a["p"]) and n < TOI_DA_VE:
			n += 1
			order.append([a["p"].y + 9.0, "bht", _ve.bind(a)])

func _cao(a: Dictionary) -> float:
	return -21.0 - (float(game.art.spr[game.nv.hinh_cua(a["nv"])]["h"]) - 28.0) - (float(game.cuoi.DS[a["cuoi"]]["cao"]) + 2.0 if a["cuoi"] != "" else 0.0)

func _ve(c: CanvasItem, a: Dictionary) -> void:
	var p: Vector2 = a["p"].round()
	var di: bool = a["chay"]
	var h: int = a["h"]
	var t: float = game.clock
	if h == 1 or h == 3:
		a["trai"] = h == 3
	var hinh: String = game.nv.hinh_cua(a["nv"])
	if a["cuoi"] != "":
		var cao: float = game.cuoi.ve_con(c, a["cuoi"], p, a["trai"], di, t)
		game.art.draw(c, hinh, p + Vector2(0, 11.0 - cao), 0, 1, a["trai"])
	else:
		game.shadow(c, p + Vector2(0, 9), 0.9)
		game.art.draw(c, hinh, p + Vector2(0, 11), int(t * 9.0) % 4 if di else 0, 0 if h == 0 else (2 if h == 2 else 1), h == 3)

func ve_ten(c: CanvasItem) -> void:       # goi sau khi ve het nguoi, vat
	var v := Rect2(game.cam, Vector2(480, 270)).grow(20)
	for k in ng:
		var a: Dictionary = ng[k]
		if not v.has_point(a["p"]):
			continue
		var p: Vector2 = a["p"].round() + Vector2(0, _cao(a))
		var s := "%s  C%d" % [a["ten"], a["cap"]]
		var w: float = game.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
		c.draw_string_outline(game.font, p - Vector2(w / 2.0, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 4, Color("#14202e"))
		c.draw_string(game.font, p - Vector2(w / 2.0, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, m.to.NUOC if m.to.o_to(a["id"]) else Color("#9ff0a8") if m.tinh(a["id"]) == 0 else Color.WHITE)
		if a["loi_t"] > 0.0:
			_bong(c, p, a["loi"], minf(1.0, a["loi_t"] * 3.0))
	if ma != "" and Time.get_ticks_msec() < loi_minh_den:
		_bong(c, Vector2(game.arena.hero["pos"]).round() + Vector2(0, -24.0 - game.nv.cao() - (float(game.cuoi.DS[game.cuoi.dang()]["cao"]) + 2.0 if game.cuoi.bat() else 0.0)), loi_minh, 1.0)

func _bong(c: CanvasItem, p: Vector2, loi: String, al: float) -> void:
	var f: Font = game.font
	var ds: Array = [""]
	for w in loi.split(" "):
		if ds[-1] != "" and f.get_string_size(ds[-1] + w, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x > 140.0:
			ds.append("")
		ds[-1] += w.left(28) + " "
	ds = ds.slice(0, 4)
	var rong := 0.0
	for x in ds:
		rong = maxf(rong, f.get_string_size(x.strip_edges(), HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x)
	var o := Vector2(rong + 10.0, 10.0 * ds.size() + 5.0)
	var g := (p + Vector2(-o.x / 2.0, -12.0 - o.y)).round()
	g.x = clampf(g.x, game.cam.x + 4.0, maxf(game.cam.x + 4.0, game.cam.x + 476.0 - o.x))
	c.draw_rect(Rect2(g - Vector2.ONE, o + Vector2(2, 2)), Color(0.16, 0.12, 0.18, al))
	c.draw_rect(Rect2(g, o), Color(1.0, 0.97, 0.88, al))
	for i in ds.size():
		c.draw_string(f, g + Vector2(5, 10 + 10 * i), ds[i].strip_edges(), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.2, 0.14, 0.18, al))
