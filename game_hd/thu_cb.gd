extends RefCounted
# Do nhip len cap: phai ha bao nhieu boss san thi du do len bac tren.
# main.gd goi: await load("res://thu_cb.gd").new().chay(self, part)
# cb: gieo do that bang rot.boss, deo do manh nhat, ghep va kham da tot nhat, dem so lan ha boss tung bac

var g
const DIEM := {"cong": 0.6, "mau": 0.35, "do": 0.6}
const VAN := 24                          # so nguoi choi gia lap
const GD := [6, 14, 24, 36, 46, 47]      # giai doan cot truyen luc vao tung bac
const BAN := [5, 8, 17, 27, 39, 46]      # so ban da ket luc do

func chay(game, part: String) -> void:
	g = game
	await g.get_tree().process_frame
	if part.begins_with("cbleo"):
		await _leo(int(part.right(1)))
		return
	seed(11)
	var ha := []
	for b in 6:
		ha.append([])
	var tran: Array = []                  # suc cao nhat neu san mai
	for i in VAN:
		_moi()
		for b in 6:
			g.st["stage"] = GD[b]
			g.st["bac"]["hoa"] = [1, 1, 2, 2, 3, 3][b]
			_ban(BAN[b])
			var n := 0
			var dich: float = g.cb.MOC[b + 1]["tu"] if b < 5 else 9999.0
			while n < (60 if b < 5 else 40) and suc() < dich:
				g.rot.boss(Vector2(300, 250), b)
				g.rot.ds.clear()
				var id: String = g.arena.v9.SO.VUNG[b]["boss"][n % 2]
				g.arena.v9.so()[id] = g.arena.v9.lan(id) + 1
				do_tot()
				n += 1
			ha[b].append(n)
		tran.append(suc())
	for b in 5:
		ha[b].sort()
		print("CB bac %d -> %d: giua %d lan ha, it %d, nhieu %d" % [b, b + 1, ha[b][VAN / 2], ha[b][0], ha[b][-1]])
		g._check(ha[b][VAN / 2] <= 25 and ha[b][-1] < 60, "bac %d len duoc bac tren, khong phai san qua lau" % b)
	tran.sort()
	print("CB suc sau 40 lan ha o bac cuoi: %d..%d" % [tran[0], tran[-1]])

func _moi() -> void:
	g.st = g._new_state()
	g.st["mon"] = "hoa"
	g.st["wear"] = {"vu": "riu1", "ao": "ao1", "bua": "", "nhan": "", "nhan2": "", "an": "com1"}
	g.st["items"].merge({"riu1": 1, "ao1": 1, "com1": 1}, true)
	g.st["party"] = ["coc", "gau", "cop"]
	g.st["call"] = []
	g._sum()

func _ban(n: int) -> void:
	for k in g.arena.FRIENDS:
		if g.st["party"].size() + g.st["call"].size() >= n:
			break
		if not g.st["party"].has(k) and not g.st["call"].has(k):
			g.st["call"].append(k)

func suc() -> int:
	return g.pl.suc()

# ghep da, go het da cu, deo do manh nhat, kham vien nhieu diem nhat (moi mon khong hai vien cung mau)
func do_tot() -> void:
	var da: Dictionary = g.st["da"]
	for id in g.st["kham"]:
		for s in g.st["kham"][id]:
			da[s] = int(da.get(s, 0)) + 1
	g.st["kham"] = {}
	for b in ["1", "2"]:
		for k in g.nang.DA:
			while int(da.get(k + b, 0)) >= 3:
				da[k + b] -= 3
				da[k + str(int(b) + 1)] = int(da.get(k + str(int(b) + 1), 0)) + 1
	var m: Dictionary = g.tui.manh_nhat()
	for o in m:
		g.st["wear"][o] = m[o]
	var vien := []
	for s in da:
		if da[s] > 0:
			var d: Dictionary = g.nang.DA[s.left(-1)]
			vien.append([d["v"][int(s.right(1))] * DIEM.get(d["so"], 0.3), s])
	vien.sort_custom(func(x, y) -> bool: return x[0] > y[0])
	for v in vien:
		for o in g.DO.O:
			var id: String = g.st["wear"][o]
			if id != "" and da[v[1]] > 0 and g.nang.sao_khong(id, v[1]) == "":
				if not g.st["kham"].has(id):
					g.st["kham"][id] = []
				g.st["kham"][id].append(v[1])
				da[v[1]] -= 1
	g._sum()

# cbleo1..9: mot nguoi choi leo that tu Chan Dat len Bat Tu, danh that tung boss, chi mac do minh nhat duoc
func _leo(so: int) -> void:
	seed(so * 7)
	var v = g.arena.v9
	var mt = load("res://thu_aib.gd").new()
	mt.g = g
	mt.a = g.arena
	mt.v = v
	_moi()
	var b := 0
	var thua := 0
	var tran := 0
	var bat_dau: float = g.clock
	g.nv.cho_moi = ""
	while tran < 70 and v.lan("quychua") + v.lan("thienloi") < 2:
		b = mini(5, g.cb.bac(suc()))
		g.st["stage"] = maxi(int(g.st["stage"]), GD[b])
		g.st["bac"]["hoa"] = [1, 1, 2, 2, 3, 3][b]
		_ban(BAN[b])
		do_tot()
		if thua >= 2 and b > 0:           # thua hai lan lien thi ve bac duoi san them, nhu nguoi that
			b -= 1
		var ds: Array = v.SO.VUNG[b]["boss"]
		var id: String = ds[tran % 2]
		mt.vao(b)
		g.arena.set_party(g.st["party"])
		v.hoi.clear()
		var t: float = g.clock
		var truoc: int = v.lan(id)
		await mt.vao_tran(id)
		g.bot = true
		v.khon = 1.0
		while g.arena.fighting and g.clock - t < 240.0:
			await g.get_tree().process_frame
		await g.get_tree().create_timer(0.8).timeout
		var duoc: bool = v.lan(id) > truoc
		thua = 0 if duoc else thua + 1
		tran += 1
		print("LEO%d tran %d bac %d suc %d %s %s %ds" % [so, tran, b, suc(), id, "THANG" if duoc else "thua", roundi(g.clock - t)])
		if g.arena.fighting:
			g.arena._end(false)
		g.busy = false
	print("LEO%d XONG: %d tran, suc %d, %d sao, %d phut danh" % [so, tran, suc(), v.tong_sao(), roundi((g.clock - bat_dau) / 60.0)])
	g._check(v.lan("quychua") + v.lan("thienloi") >= 2, "leo duoc toi Bat Tu va ha boss cuoi trong 70 tran")
