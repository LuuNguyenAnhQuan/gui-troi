extends RefCounted
# Leo Doc: di trong san cua pho ban, boss boc ngau nhien trong nhung con da ha, moi tang mot con, cang cao cang dai va dau.
# Xong mot tang thi chon mot trong ba la bua, bua chi co tac dung trong luot nay. Hai mang ca luot. b = pho_ban.gd
const MO := 3                          # qua may pho ban thi mo
const MANG := 2
const TANG := [1.12, 1.08]             # moi tang nhan them bay nhieu mau, don
const CHONG := 3                       # mot la bua chong toi da may lan
const MOC := [3, 6, 9, 12, 15]         # lan dau toi moc nay thi thuong them, moi moc mot lan
const BUA := {
	"vuot": ["Vuốt Cọp", "đánh mạnh thêm 15%"], "da": ["Da Cóc", "bớt 12% máu mất mỗi đòn"], "ne": ["Bước Cáo", "né đẹp xong, 3 giây sau đánh mạnh thêm 50%"],
	"hoi": ["Nước Vối", "chiêu hồi nhanh hơn 15%"], "ban": ["Cờ Bạn", "bạn đi cùng đánh mạnh thêm 40%"], "mau": ["Cháo Hành", "máu tối đa thêm 20%"],
	"giot": ["Giọt Sương", "né đẹp hồi 5% máu"], "lieu": ["Máu Liều", "dưới 40% máu, đánh mạnh thêm 35%"], "ho": ["Mắt Cú", "đánh lúc nó choáng hay hở, mạnh thêm 35%"],
	"khi": ["Hơi Dài", "vào trận là đầy khí"]}

var b
var on := false
var m := 0                             # muc: pho ban cao nhat da qua, lay so mau va don o do
var tang := 0                          # so tang da xong trong luot
var bua := {}
var tui: Array = []                    # boss con lai trong tui boc
var con := ""                          # boss tang nay
var _ne := -9.0

func dang() -> bool:
	return on and b.p >= 0

func n(k: String) -> int:
	return int(bua.get(k, 0)) if dang() else 0

func mo_duoc() -> bool:
	return b.duoc_mo() and int(b.so()["mo"]) >= MO

func cao() -> int:
	return int(b.so().get("leo", 0))

func ds_boss() -> Array:
	return b.B.keys().filter(func(k: String) -> bool: return b.lan(k) > 0 and int(k.substr(2, 1)) < int(b.so()["mo"]))

func _boc() -> void:
	if tui.is_empty():
		tui = ds_boss()
		tui.shuffle()
		if tui.size() > 1 and tui[-1] == con:      # khong gap mot con hai lan lien
			tui.push_front(tui.pop_back())
	con = tui.pop_back()

func vao() -> void:
	if not mo_duoc() or b.g.busy or b.a.fighting:
		return
	var mo: int = clampi(int(b.so()["mo"]), 1, 10)
	await b.vao(randi() % mo, true)

func bat_dau() -> void:                # pho_ban.vao goi, truoc khi sang ban do
	on = true
	m = clampi(int(b.so()["mo"]), 1, 10) - 1
	tang = 0
	bua = {}
	tui = []
	con = ""
	_boc()

func tat() -> void:
	on = false
	bua = {}

func he_so(k: String) -> Array:        # nhan mau, don so voi so goc cua con do
	var F: Dictionary = b.B[k]
	return [b.MAU[m] * pow(TANG[0], tang) / F["hp"], b.DON[m] * pow(TANG[1], tang) / F["dmg"]]

# ---------- bua ----------
func bat() -> void:                    # dau moi tran
	_ne = -9.0
	if n("khi") > 0:
		b.a.khi = 100.0

func ne() -> void:                     # vua ne dep
	if n("ne") > 0:
		_ne = b.a.clock
	if n("giot") > 0:
		b.a.hero["hp"] = minf(b.a.hero["max"], b.a.hero["hp"] + b.a.hero["max"] * 0.05 * n("giot"))

func danh_manh(f: Dictionary) -> float:
	if bua.is_empty() or not dang():
		return 1.0
	var x := 1.0 + 0.15 * n("vuot")
	if n("ne") > 0 and b.a.clock - _ne < 3.0:
		x *= 1.0 + 0.5 * n("ne")
	if n("lieu") > 0 and b.a.hero["hp"] < b.a.hero["max"] * 0.4:
		x *= 1.0 + 0.35 * n("lieu")
	if n("ho") > 0 and (f.get("stun", 0.0) > 0.0 or f.get("ho", 0.0) > 0.0):
		x *= 1.0 + 0.35 * n("ho")
	return x

func nhe() -> float:
	return pow(0.88, n("da"))

func mau() -> float:
	return 1.0 + 0.2 * n("mau")

func hoi() -> float:
	return pow(0.85, n("hoi"))

func ban() -> float:
	return 1.0 + 0.4 * n("ban")

func moi_chon() -> Array:              # ba la bua khac nhau, bo la da chong het
	var ds: Array = BUA.keys().filter(func(k: String) -> bool: return n(k) < (1 if k == "khi" else CHONG))
	ds.shuffle()
	return ds.slice(0, 3)

func chu_bua() -> String:
	return ", ".join(bua.keys().map(func(k: String) -> String: return BUA[k][0] + (" x%d" % bua[k] if bua[k] > 1 else "")))

# ---------- mot tang ----------
func ten() -> String:
	return "Tầng %d: %s" % [tang + 1, b.B[con]["name"]]

func muc_tieu() -> String:
	return "Leo Dốc tầng %d: tới vòng sáng · còn %d mạng" % [tang + 1, b.mang]

func danh(c: Vector2) -> bool:
	var g = b.g
	b.a.hero["pos"] = b._dat(c + Vector2(0, 74))
	var won: bool = await g.fight([[con]], {"kind": "sanb", "id": con, "mid": c + Vector2(0, -16), "ra": c + Vector2(0, -12)})
	b.s.ds.clear()
	if won:
		tang += 1
		_thuong(c)
		var ds := moi_chon()
		if not g.auto:                 # cho bang chu "Xong tang" tan di, khong che la bua dau
			await g.get_tree().create_timer(2.8 if tang in MOC else 2.1).timeout
			g.tu.bao("Chọn một lá bùa cho lượt này", 4.0)
		g.thoai.xoa()
		var i: int = await g.choose(ds.map(func(k: String) -> String: return "%s: %s" % [BUA[k][0] + (" (đã có %d)" % n(k) if n(k) > 0 else ""), BUA[k][1]]))
		bua[ds[i]] = int(bua.get(ds[i], 0)) + 1
		g._sum()                       # mau toi da doi theo bua
		_boc()
		b.chang = tang % 3
	return won

func _thuong(c: Vector2) -> void:
	var g = b.g
	var bac: int = b.BAC[m]
	if tang % 2 == 0:                  # hai tang roi do mot lan nhu boss san; tang le cho vat lieu
		g.rot.boss(c, bac)
	else:
		g.capdo.ha_boss(b.CAP[m], 0.2)
		g.kho.them_xu(40 + 30 * bac)
		g.rot.tha(c, [{"loai": "vl", "id": "mai", "n": 1 + bac / 2}, {"loai": "vl", "id": "dava", "n": 1 + bac / 3}, {"loai": "da", "id": g.rot.da_he(b.B[con]["he"]) + ("1" if bac < 3 else "2"), "n": 1}])
	b.so()["lan"][con] = b.lan(con) + 1
	var ky := tang > cao()
	if ky:
		b.so()["leo"] = tang
	if tang in MOC and tang > int(b.so().get("leo_moc", 0)):
		b.so()["leo_moc"] = tang
		g.rot.tha(c + Vector2(0, 20), [{"loai": "do", "id": g.rot.chon([2, 2, 3, 3, 3, 3, 4, 4, 4, 4][m]), "n": 1}, {"loai": "vl", "id": "loi", "n": 1}])
		g.lop.bang("Tới tầng %d!" % tang, "Lần đầu tới mốc này: thêm một món đồ và Lõi Thần", Color("#ffd23f"), 2.6)
	else:
		g.lop.bang("Xong tầng %d" % tang, "Cao nhất từ trước tới nay!" if ky else "Cao nhất: tầng %d" % cao(), Color("#ffd23f"), 1.8)
	g._save()

func ket() -> void:                    # het mang
	b.g.lop.bang("Leo được %d tầng" % tang, ("Bùa đã chọn: " + chu_bua()) if not bua.is_empty() else "Cao nhất: tầng %d" % cao(), Color("#ff9a6a"), 2.8)
