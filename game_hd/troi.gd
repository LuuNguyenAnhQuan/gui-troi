extends Node2D
# Ngay dem, thoi tiet va trang thai xau. Ve de len san dau; phan luat duoc arena.gd goi.

const GIO := 20.0              # so giay that cho mot gio trong game (mot ngay = 8 phut)
const TIET := {
	"quang": {"ten": "Trời quang", "he": {}, "luat": "Không ảnh hưởng gì."},
	"mua": {"ten": "Mưa rào", "he": {"Thủy": 1.2, "Hỏa": 0.8}, "luat": "Thủy mạnh, Hỏa yếu, lửa tắt nhanh. Dầm mưa lâu bị Ướt: vào dưới tán cây."},
	"nang": {"ten": "Nắng gắt", "he": {"Hỏa": 1.2, "Thủy": 0.8}, "luat": "Hỏa mạnh, Thủy yếu. Phơi nắng lâu bị Say Nắng: vào bóng cây."},
	"suong": {"ten": "Sương mù", "he": {}, "luat": "Chỉ thấy quanh mình. Quái bắn xa phải lại gần mới bắn."},
	"gio": {"ten": "Gió lớn", "he": {"Mộc": 1.2}, "luat": "Mộc mạnh. Gió đẩy người, quái và đạn; Bén Lửa lan xa hơn."},
	"dong": {"ten": "Dông sét", "he": {"Kim": 1.2, "Hỏa": 0.9}, "luat": "Kim mạnh. Sét đánh vào vòng vàng, quái đứng đó cũng dính. Trúng thì Tê."},
	"ret": {"ten": "Rét đậm", "he": {"Thủy": 1.2, "Mộc": 0.8}, "luat": "Thủy mạnh, Mộc yếu. Đứng yên lâu bị Cóng: cứ chạy cho ấm."}}
# moi vung co mot bo thoi tiet rieng, so la do hay gap
const VUNG := {
	"nui": {"quang": 3, "suong": 3, "ret": 2, "gio": 1}, "rung": {"quang": 3, "mua": 2, "suong": 3}, "dong": {"quang": 3, "mua": 3, "gio": 1}, "troi": {"quang": 2, "dong": 3, "gio": 2, "ret": 2},
	"lang": {"quang": 3, "mua": 2, "nang": 2, "gio": 1}, "dam": {"mua": 3, "dong": 2, "suong": 2, "quang": 2}, "dao": {"nang": 3, "gio": 3, "dong": 1, "quang": 2}, "loa": {"quang": 2, "suong": 3, "mua": 1, "ret": 1, "dong": 1},
	"doi": {"gio": 4, "quang": 2, "nang": 1, "mua": 1}, "xom": {"quang": 3, "mua": 2, "nang": 1, "ret": 1}, "goc": {"suong": 3, "quang": 2, "mua": 2, "dong": 1}, "hang": {"quang": 2, "ret": 1},
	"duong": {"quang": 3, "mua": 2, "nang": 2, "suong": 1}, "songto": {"mua": 3, "suong": 3, "quang": 2, "dong": 1}, "dongco": {"suong": 2, "gio": 3, "dong": 2, "ret": 1, "quang": 2}, "coso": {"quang": 3, "gio": 2, "nang": 2, "mua": 1},
	"muong": {"suong": 3, "quang": 3, "mua": 1, "ret": 1}, "sapden": {"quang": 2, "suong": 3, "nang": 1}, "aobaom": {"quang": 3, "nang": 2, "mua": 3}, "chudong": {"quang": 3, "gio": 3, "dong": 1, "nang": 1},
	"congmay": {"quang": 3, "gio": 3, "ret": 1, "dong": 1}, "dongnang": {"nang": 5, "quang": 2, "gio": 1}, "bienbac": {"quang": 3, "gio": 3, "mua": 2, "suong": 1}, "batchu": {"gio": 3, "mua": 2, "dong": 2, "quang": 2, "suong": 1},
	"benngan": {"quang": 5, "suong": 2, "gio": 1, "ret": 1}, "chanthanh": {"gio": 3, "ret": 3, "quang": 2, "suong": 1}, "bentrang": {"quang": 5, "suong": 2, "mua": 1, "gio": 1}, "tayho": {"mua": 4, "quang": 3, "suong": 2, "dong": 1},
	"chuadem": {"suong": 4, "quang": 3, "gio": 1, "ret": 1}, "truongthi": {"gio": 3, "quang": 3, "suong": 2, "mua": 1}, "nuilao": {"quang": 3, "suong": 3, "gio": 2, "mua": 1}, "trangvuong": {"quang": 3, "mua": 3, "suong": 2, "ret": 1},
	"benden": {"mua": 4, "dong": 3, "gio": 2, "quang": 1}, "damsen": {"quang": 4, "mua": 2, "suong": 1, "nang": 1}, "nuida": {"quang": 3, "gio": 3, "nang": 2}, "vuondao": {"quang": 5, "gio": 2, "suong": 1}, "dinhvo": {"quang": 5, "suong": 1}}
# hai ben song luon la dem: hinh nen da ve toi san nen chi phu mau nhe. Luat ngay dem (quai manh yeu, nghi ngoi) van theo gio that.
const DEM := {"benngan": ["Đêm sao", Color(0.84, 0.88, 1.0)], "bentrang": ["Đêm trăng", Color(0.90, 0.93, 1.0)], "chuadem": ["Đêm chùa hoang", Color(0.86, 0.90, 1.0)], "benden": ["Đêm bão", Color(0.86, 0.90, 1.0)], "dinhvo": ["Đêm cuối", Color(0.94, 0.94, 1.0)]}
const XAU := {
	"uot": {"ten": "Ướt", "col": Color("#6fc0f4"), "luat": "chạy chậm. Vào dưới tán cây, ăn cơm là khô"},
	"bong": {"ten": "Bỏng", "col": Color("#ff8a4a"), "luat": "mất máu dần. Lăn né một cái là tắt"},
	"doc": {"ten": "Trúng Độc", "col": Color("#a4d65a"), "luat": "mất máu, hồi máu còn nửa. Ăn cơm để giải"},
	"cong": {"ten": "Cóng", "col": Color("#cfeaff"), "luat": "chiêu hồi chậm. Đừng đứng yên"},
	"say": {"ten": "Say Nắng", "col": Color("#ffd24a"), "luat": "khí tăng còn nửa. Vào bóng cây"},
	"lam": {"ten": "Lấm Bùn", "col": Color("#c89a62"), "luat": "né hồi lâu gấp đôi. Đợi bùn khô hoặc ăn cơm"},
	"via": {"ten": "Mất Vía", "col": Color("#c0a8f0"), "luat": "đánh yếu đi. Kể Nốt một con là hoàn vía"}}
# quai nao gay trang thai gi, bao nhieu phan tram, may giay
const QUAI := {"nang": ["bong", 0.35, 3.0], "qua": ["bong", 0.4, 3.0], "han": ["bong", 0.5, 4.0], "song": ["uot", 0.4, 5.0], "tom": ["uot", 0.4, 5.0], "luong": ["doc", 0.35, 5.0], "chuot": ["doc", 0.25, 4.0], "san": ["doc", 0.45, 5.0],
	"dalan": ["lam", 0.5, 5.0], "dacon": ["lam", 0.25, 4.0], "ambinh": ["lam", 0.35, 5.0], "matroi": ["via", 0.4, 5.0], "truy": ["via", 0.6, 5.0], "ke": ["via", 0.25, 4.0],
	"ran": ["doc", 0.4, 5.0], "chan": ["doc", 0.3, 5.0], "blua": ["bong", 0.4, 3.0], "bdao": ["via", 0.3, 4.0], "quyhang": ["via", 0.3, 4.0], "khi": ["lam", 0.35, 4.0], "dbang": ["lam", 0.2, 4.0],
	"vlac": ["uot", 0.4, 5.0], "bua": ["via", 0.35, 5.0], "cocyem": ["via", 0.2, 4.0],
	"bongr": ["via", 0.3, 4.0], "marung": ["doc", 0.35, 5.0], "horung": ["lam", 0.2, 4.0], "phe": ["lam", 0.25, 3.0], "rechu": ["lam", 0.2, 4.0],
	"thu5": ["lam", 0.2, 3.0], "tphuong": ["bong", 0.35, 3.0], "cungky": ["lam", 0.25, 4.0], "songdu": ["uot", 0.35, 5.0], "hontron": ["via", 0.35, 5.0], "mtroi": ["bong", 0.35, 3.0], "congcong": ["uot", 0.4, 5.0],
	"saoroi": ["bong", 0.3, 3.0], "caithanh": ["lam", 0.25, 4.0], "gianhan": ["lam", 0.2, 3.0], "thuytoc": ["uot", 0.4, 5.0], "giatran": ["lam", 0.2, 3.0], "loiphong": ["via", 0.35, 4.0],
	"hondoi": ["via", 0.3, 4.0], "remo": ["lam", 0.25, 4.0], "quytrao": ["via", 0.25, 4.0], "gachoi": ["lam", 0.15, 3.0], "damuc": ["doc", 0.25, 4.0], "hoabi": ["via", 0.3, 4.0],
	"magio": ["uot", 0.35, 5.0], "cuatuong": ["uot", 0.3, 4.0], "khilong": ["lam", 0.2, 3.0], "thienbinh": ["lam", 0.2, 4.0], "dodang": ["via", 0.3, 4.0], "laodo": ["via", 0.25, 4.0]}
const AM := ["matroi", "ambinh", "chuot", "bdao", "blua", "quyhang", "vlac", "bua", "bongr", "marung", "hontron", "hondoi", "remo", "quytrao", "damuc", "magio", "dodang"]      # manh ban dem
const DUONG := ["nang", "qua", "tphuong", "mtroi"]                 # yeu ban dem
const CHE := ["cay1", "cay2", "cayda", "tre1", "tre2", "tre3", "dua", "tcau", "dao", "kho1", "kho2", "nha1", "nha2", "nhasan", "rom", "quan", "cong", "loren", "dien", "dathan", "mieu", "nhu1", "nhu2", "quannuoc", "dinh", "caydau", "caysap1", "caysap2", "nharong", "nhatroi", "caychu", "cdao", "lieuho", "lieudem", "chuahoang", "caymo", "nhanui", "nhavuong", "leuthi", "kho1d", "kho2d", "cay2d", "daotien", "quanke", "nharen",
	"bh_ren", "bh_da", "bh_bua", "bh_buon", "bh_thuoc", "bh_bep", "bh_chuong", "bh_thap", "bh_quay", "bh_thuydinh", "bh_cong", "bh_ngo"]
const DEN := ["nhasan", "nha1", "nha2", "quan", "loren", "dien", "cong", "bep", "tinh", "mieu", "quannuoc", "dinh", "dan", "nhatroi", "nharong", "lodan", "nhanui", "nhavuong", "quanke", "thapden", "bep9", "nharen",
	"bh_ren", "bh_da", "bh_bua", "bh_buon", "bh_thuoc", "bh_bep", "bh_thap", "bh_quay", "bh_thuydinh", "bh_cong", "bh_den", "bh_day"]
const MAU_TROI := [[0.0, Color(0.40, 0.44, 0.74)], [4.5, Color(0.42, 0.46, 0.76)], [6.0, Color(1.0, 0.82, 0.74)], [8.0, Color.WHITE], [16.5, Color.WHITE], [18.0, Color(1.0, 0.74, 0.56)], [19.5, Color(0.52, 0.48, 0.76)], [24.0, Color(0.40, 0.44, 0.74)]]
const MAU_TIET := {"quang": Color.WHITE, "mua": Color(0.78, 0.83, 0.92), "nang": Color(1.0, 0.96, 0.82), "suong": Color(0.92, 0.95, 0.97), "gio": Color(0.96, 0.97, 0.92), "dong": Color(0.62, 0.67, 0.80), "ret": Color(0.83, 0.91, 1.0)}

var game
var on := true
# bong toi: ve anh sang vao mot tam nho 160x90 roi phu len ca man hinh (nhan mau). Nhe hon den 2D.
var toi := SubViewport.new()
var ve_toi := Node2D.new()
var phu := Node2D.new()
var tint := Color.WHITE
var src: Array = []
var glow: GradientTexture2D
var fog: GradientTexture2D
var clock := 0.0
var phoi := 0.0                # dam mua / phoi nang / dung ret duoc bao lau
var set_t := 4.0
var strikes: Array = []
var bolts: Array = []
var flash := 0.0
var wind := Vector2.ZERO
var wind_t := 0.0
var shade: Array = []
var lamps: Array = []
var db_tick := 0.0
var loops := {}

func _ready() -> void:
	z_index = 1
	var g := Gradient.new()
	g.set_color(0, Color.WHITE)
	g.set_color(1, Color(1, 1, 1, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.width = 128
	tex.height = 128
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	glow = tex
	toi.size = Vector2i(160, 90)
	toi.disable_3d = true
	toi.transparent_bg = true
	toi.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(toi)
	var plus := CanvasItemMaterial.new()
	plus.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	ve_toi.material = plus
	ve_toi.draw.connect(_draw_toi)
	toi.add_child(ve_toi)
	var mul := CanvasItemMaterial.new()
	mul.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	phu.material = mul
	phu.show_behind_parent = true
	phu.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	phu.draw.connect(_draw_phu)
	add_child(phu)
	var fg := Gradient.new()
	fg.offsets = PackedFloat32Array([0.0, 0.24, 0.5, 1.0])
	fg.colors = PackedColorArray([Color(0.86, 0.90, 0.92, 0.0), Color(0.86, 0.90, 0.92, 0.08), Color(0.84, 0.88, 0.91, 0.84), Color(0.82, 0.87, 0.90, 0.9)])
	fog = GradientTexture2D.new()
	fog.gradient = fg
	fog.width = 128
	fog.height = 128
	fog.fill = GradientTexture2D.FILL_RADIAL
	fog.fill_from = Vector2(0.5, 0.5)
	fog.fill_to = Vector2(1.0, 0.5)
	if on:
		_sounds()

# tieng mua, gio, de: tu tao, khong can file
func _sounds() -> void:
	for n in ["mua", "gio", "de"]:
		var size := 22050
		var data := PackedByteArray()
		data.resize(size * 2)
		var low := 0.0
		for i in size:
			var t := i / 11025.0
			var x := randf_range(-1.0, 1.0)
			if n == "mua":
				low = lerpf(low, x, 0.45)
				x = low * 0.5
			elif n == "gio":
				low = lerpf(low, x, 0.05)
				x = low * (1.6 + 0.9 * sin(TAU * t * 0.5))
			else:
				x = sin(TAU * 3900.0 * t) * maxf(0.0, sin(TAU * 22.0 * t)) * (0.35 if fmod(t, 1.0) < 0.35 else 0.0)
			data.encode_s16(i * 2, int(clampf(x, -1, 1) * 9000.0))
		var w := AudioStreamWAV.new()
		w.format = AudioStreamWAV.FORMAT_16_BITS
		w.mix_rate = 11025
		w.data = data
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_end = size
		var p := AudioStreamPlayer.new()
		p.stream = w
		p.volume_db = -60.0
		add_child(p)
		loops[n] = p

# ---------- ngay dem ----------
func gio() -> float:
	return float(game.st.get("gio", 8.0)) if on else 10.0

func night() -> float:         # 0 = ngay, 1 = dem
	var h := gio()
	if h >= 19.5 or h <= 4.5:
		return 1.0
	if h < 6.5:
		return (6.5 - h) / 2.0
	return clampf((h - 17.5) / 2.0, 0.0, 1.0)

func is_night() -> bool:
	return night() > 0.6

func phase() -> String:
	if DEM.has(game.room):
		return DEM[game.room][0]
	var h := gio()
	return "Đêm" if is_night() else ("Sáng sớm" if h < 8.0 else ("Sáng" if h < 11.0 else ("Trưa" if h < 14.0 else ("Chiều" if h < 17.0 else "Chập tối"))))

func set_hour(h: float) -> void:
	if h < gio():
		game.st["ngay"] = int(game.st["ngay"]) + 1
	game.st["gio"] = h

func sky() -> Color:
	if DEM.has(game.room):
		return DEM[game.room][1] * MAU_TIET[id()]
	var h := gio()
	var c := Color.WHITE
	for i in MAU_TROI.size() - 1:
		if h >= MAU_TROI[i][0] and h <= MAU_TROI[i + 1][0]:
			c = MAU_TROI[i][1].lerp(MAU_TROI[i + 1][1], (h - MAU_TROI[i][0]) / (MAU_TROI[i + 1][0] - MAU_TROI[i][0]))
	return c * MAU_TIET[id()]

# ---------- thoi tiet ----------
func id() -> String:
	return String(game.st.get("tiet", "quang")) if on and TIET.has(game.st.get("tiet", "quang")) else "quang"

func odds(room: String) -> Dictionary:
	var o := _odds(room).duplicate()
	if night() > 0.3:              # dem thi khong co nang
		o.erase("nang")
		if o.is_empty():
			o = {"quang": 1}
	return o

func _odds(room: String) -> Dictionary:
	var s := int(game.st["stage"])
	if s < 8 and room == "dong":       # ba nam han
		return {"nang": 4, "gio": 1, "quang": 2}
	if s < 8 and room == "troi":
		return {"nang": 1}
	return VUNG[room] if VUNG.has(room) else game.maps[room].get("troi", {"quang": 1})

func roll(again := true) -> void:
	if not on or game.training:
		game.st["tiet"] = "quang"
		return
	var o: Dictionary = odds(game.room).duplicate()
	if again and o.size() > 1:
		o.erase(id())
	var sum := 0
	for k in o:
		sum += int(o[k])
	var x := randi() % sum
	for k in o:
		x -= int(o[k])
		if x < 0:
			turn(k)
			return

func turn(k: String, secs := 0.0) -> void:
	game.st["tiet"] = k
	game.st["tiet_t"] = secs if secs > 0.0 else randf_range(80.0, 140.0)
	phoi = 0.0
	set_t = 3.0
	strikes.clear()
	wind_t = 0.0
	if k != "quang":
		var first: bool = not game.st["biet"].has("t_" + k)
		if first:
			game.st["biet"].append("t_" + k)
		game.notice = [TIET[k]["ten"] + ". " + TIET[k]["luat"], 7.0 if first else 4.0]

# vao vung moi: tung lai thoi tiet, ghi san cho nao co bong che, cho nao co den
func enter(fresh: bool) -> void:
	shade.clear()
	lamps.clear()
	for q in game.maps[game.room]["props"]:
		if q[0] in CHE:
			shade.append(Vector2(q[1], q[2]))
		if q[0] in DEN:
			lamps.append(Vector2(q[1], q[2] - 16.0))
	if fresh:
		roll(false)
		if on and is_night() and int(game.st["stage"]) >= 8 and not game.training:
			_night_pack()

# ban dem co them mot dam ma troi lang thang
func _night_pack() -> void:
	if game.arena.v9.o() or game.arena.v9.pb.o():
		return
	var m: Dictionary = game.maps[game.room]
	for i in 40:
		var p := Vector2(randf_range(60, m["w"] - 60), randf_range(70, m["h"] - 60))
		var ok: bool = not game.blocked(p) and p.distance_to(game.arena.hero["pos"]) > 170.0
		for x in m["exits"]:
			ok = ok and p.distance_to(Vector2(x["rect"][0], x["rect"][1])) > 120.0
		for s in m["spots"].values():
			ok = ok and p.distance_to(Vector2(s[0], s[1])) > 90.0
		for k in game.packs:
			ok = ok and p.distance_to(Vector2(k["pos"][0], k["pos"][1])) > 130.0
		if ok:
			game.packs.append({"pos": [p.x, p.y], "waves": [["matroi", "matroi", "matroi"]]})
			return

func sheltered(p: Vector2) -> bool:
	for q in shade:
		if absf(p.x - q.x) < 26.0 and p.y - q.y > -26.0 and p.y - q.y < 22.0:
			return true
	return false

func boost(he: String) -> float:
	return float(TIET[id()]["he"].get(he, 1.0))

# moi khung hinh, ca trong tran lan ngoai tran
func tick(dt: float) -> void:
	clock += dt
	if not on or game.training:
		return
	game.st["gio"] = gio() + dt / GIO
	if game.st["gio"] >= 24.0:
		game.st["gio"] -= 24.0
		game.st["ngay"] = int(game.st["ngay"]) + 1
	if not game.arena.fighting:        # khong doi troi giua tran
		game.st["tiet_t"] = float(game.st.get("tiet_t", 60.0)) - dt
		if game.st["tiet_t"] <= 0.0 or (id() == "nang" and night() > 0.3):
			roll()

# rieng luc danh nhau
func battle(dt: float) -> void:
	if not on or game.training:
		return
	var a = game.arena
	var h: Dictionary = a.hero
	var k := id()
	match k:
		"mua", "nang":
			var hid := sheltered(h["pos"])
			phoi = maxf(0.0, phoi + (dt / 10.0 if not hid else -dt / 2.0))
			if hid:
				h["db"].erase("uot" if k == "mua" else "say")
			if phoi >= 1.0:
				phoi = 0.0
				a.add_db("uot" if k == "mua" else "say", 7.0)
		"ret":
			phoi = clampf(phoi + (dt / 2.2 if a.move == Vector2.ZERO and h["state"] == "" else -dt * 2.0), 0.0, 1.0)
			if phoi >= 1.0:
				phoi = 0.0
				a.add_db("cong", 5.0)
		"gio":
			wind_t -= dt
			if wind_t <= 0.0:
				wind_t = randf_range(4.0, 7.0)
				wind = Vector2(1.0 if randf() < 0.5 else -1.0, randf_range(-0.35, 0.35)).normalized() * 24.0
			h["pos"] = a.slide(h["pos"], wind * dt)
			for f in a.foes:
				if f["r"] < 13.0 and f.get("khung", 0.0) <= 0.0:
					f["pos"] = a.slide(f["pos"], wind * dt)
			for s in a.shots:
				s["pos"] += wind * 1.6 * dt
		"dong":
			set_t -= dt
			if set_t <= 0.0:
				set_t = randf_range(3.5, 6.0)
				var at: Vector2 = h["pos"]
				if randf() < 0.45 and not a.foes.is_empty():
					at = a.foes.pick_random()["pos"]
				strikes.append({"pos": at, "t": 1.1})
	for s in strikes.duplicate():
		s["t"] -= dt
		if s["t"] <= 0.0:
			strikes.erase(s)
			bolts.append({"pos": s["pos"], "t": 0.28})
			flash = 0.16
			game.sfx("dau")
			for f in a.foes.duplicate():
				if Vector2(f["pos"]).distance_to(s["pos"]) < 26.0 + f["r"]:
					a._daze(f, 0.8)
					a._hurt(f, 30.0, "Kim", Vector2.ZERO)
			if a.fighting and Vector2(h["pos"]).distance_to(s["pos"]) < 28.0:
				a.hit_hero(9.0, Vector2(h["pos"]) - Vector2(s["pos"]), "te")
	for b in h["db"].keys():
		h["db"][b] -= dt
		if h["db"][b] <= 0.0:
			h["db"].erase(b)
	db_tick -= dt
	if db_tick <= 0.0:
		db_tick = 1.0
		var lose: float = (3.0 if h["db"].has("bong") else 0.0) + (2.0 if h["db"].has("doc") else 0.0)
		if lose > 0.0 and h["hp"] > 1.0:      # trang thai xau khong tu no giet Khoi
			h["hp"] = maxf(1.0, h["hp"] - lose)
			a.pop(Vector2(h["pos"]) + Vector2(8, -18), "-%d" % int(lose), XAU["bong" if h["db"].has("bong") else "doc"]["col"], 0.7, 9)

# ---------- ve ----------
# cho rai deu, khong thanh hang
func rx(i: int) -> float:
	return fposmod(sin(i * 12.9898) * 43758.5453, 1.0) * 490.0

func ry(i: int) -> float:
	return fposmod(sin(i * 78.233 + 1.7) * 24634.6345, 1.0) * 280.0

func _process(dt: float) -> void:
	var live: bool = on and game.room != ""
	tint = tint.lerp(sky() if live else Color.WHITE, 1.0 if game.room == "" else minf(1.0, dt * 2.5))
	tint.a = 1.0
	flash = maxf(0.0, flash - dt)
	for b in bolts.duplicate():
		b["t"] -= dt
		if b["t"] <= 0.0:
			bolts.erase(b)
	var n := (1.0 if DEM.has(game.room) else night()) if live else 0.0
	var dark := clampf(n + (0.35 if id() == "dong" else 0.0), 0.0, 1.0)
	src = []
	if dark > 0.05:
		src.append([Vector2(game.arena.hero["pos"]) + Vector2(0, -4), Color(1.0, 0.86, 0.6), 2.0, 1.15])
		var view := Rect2(game.cam, Vector2(480, 270)).grow(90)
		for p in lamps:
			if view.has_point(p):
				src.append([p, Color(1.0, 0.72, 0.36), 1.4, 0.55])
		for f in game.arena.foes:
			if f["kind"] in ["nang", "qua", "han", "matroi", "saoroi"]:
				src.append([f["pos"], Color(0.45, 1.0, 0.9) if f["kind"] == "matroi" else Color(1.0, 0.55, 0.25), 1.0 if f["kind"] != "han" else 2.2, 0.7])
			else:                      # quai nao cung phai nhin ra trong dem
				src.append([f["pos"], Color(0.9, 0.75, 0.75), 0.8, 0.6])
	for q in src:
		q[3] = minf(1.0, q[3]) * dark * (1.0 + 0.05 * sin(clock * 9.0 + q[0].x))
	toi.render_target_update_mode = SubViewport.UPDATE_ALWAYS if live else SubViewport.UPDATE_DISABLED
	ve_toi.queue_redraw()
	phu.queue_redraw()
	for k in loops:
		var want: bool = live and game.sound_on and ((k == "mua" and id() in ["mua", "dong"]) or (k == "gio" and id() in ["gio", "ret"]) or (k == "de" and n > 0.6 and id() in ["quang", "suong"]))
		var p: AudioStreamPlayer = loops[k]
		var v: float = move_toward(p.get_meta("to", -60.0), -17.0 if want else -60.0, dt * 40.0)
		p.set_meta("to", v)
		if snappedf(v, 0.5) != p.volume_db:      # chi dat lai khi doi that (xem nhac.gd)
			p.volume_db = snappedf(v, 0.5)
		if want and not p.playing:
			p.play()
		elif p.playing and v <= -59.0:
			p.stop()
	queue_redraw()

func _draw_toi() -> void:
	ve_toi.draw_rect(Rect2(0, 0, 160, 90), tint)
	for q in src:
		var at: Vector2 = (Vector2(q[0]) - game.cam.round() + Vector2(3, 3)) / Vector2(486, 276) * Vector2(160, 90)
		var rr: float = 64.0 * q[2] / 3.0
		ve_toi.draw_texture_rect(glow, Rect2(at - Vector2(rr, rr), Vector2(rr, rr) * 2.0), false, Color(q[1], q[3] * 0.85))

func _draw_phu() -> void:
	if on and game.room != "" and (not tint.is_equal_approx(Color.WHITE) or not src.is_empty()):
		phu.draw_texture_rect(toi.get_texture(), Rect2(game.cam.round() - Vector2(3, 3), Vector2(486, 276)), false)

func _draw() -> void:
	if not on or game.room == "":
		return
	var c: Vector2 = game.cam
	var view := Rect2(c - Vector2(4, 4), Vector2(488, 278))
	var k := id()
	if (night() > 0.6 or DEM.has(game.room)) and k in ["quang", "suong"]:       # dom dom
		for i in 14:
			var p := c + Vector2(fposmod(i * 97.0 + sin(clock * 0.5 + i) * 26.0 - c.x * 0.9, 480.0), fposmod(i * 61.0 + cos(clock * 0.6 + i * 2.0) * 20.0 - c.y * 0.9, 270.0))
			var al := maxf(0.0, sin(clock * 1.7 + i * 1.9))
			draw_circle(p, 3.0, Color(1.6, 2.0, 0.6, 0.18 * al))
			draw_circle(p, 1.2, Color(2.2, 2.4, 0.9, al))
	match k:
		"mua", "dong":
			for i in (24 if game.hinh_nhe else 85 if k == "dong" else 65):
				var p := c + Vector2(fposmod(rx(i) - clock * 86.0 - c.x, 490.0) - 5.0, fposmod(ry(i) + clock * (400.0 + 50.0 * (i % 3)) - c.y, 280.0) - 5.0)
				draw_line(p, p + Vector2(-2, 10), Color(0.85, 0.95, 1.2, 0.5), 1.0)
			for i in 14:
				var t := fmod(clock * 2.2 + i * 0.37, 1.0)
				var s := floorf(clock * 2.2 + i * 0.37)
				var p := c + Vector2(fposmod(i * 131.0 + s * 57.0 - c.x, 480.0), fposmod(i * 71.0 + s * 91.0 - c.y, 270.0))
				draw_arc(p, 1.0 + 4.0 * t, 0, TAU, 8, Color(0.9, 1.0, 1.2, 0.45 * (1.0 - t)), 1.0)
		"nang":
			draw_rect(view, Color(1.0, 0.8, 0.3, 0.07 + 0.02 * sin(clock * 1.5)))
			if night() < 0.4:
				for i in 4:
					var x := c.x + 40.0 + i * 130.0 + sin(clock * 0.4 + i) * 14.0
					draw_colored_polygon(PackedVector2Array([Vector2(x, c.y - 4), Vector2(x + 34, c.y - 4), Vector2(x - 60, c.y + 274), Vector2(x - 130, c.y + 274)]), Color(1.0, 0.95, 0.6, 0.06))
		"gio":
			for i in 16:
				var way := signf(wind.x) if wind.x != 0.0 else 1.0
				var p := c + Vector2(fposmod(rx(i) * 1.15 + clock * (230.0 + 40.0 * (i % 3)) * way - c.x, 560.0) - 40.0, fposmod(ry(i) + sin(clock + i) * 10.0 - c.y, 270.0))
				if i % 3 == 0:
					game.arena.hu.c = self
					game.arena.hu.spr("la", p, clock * 6.0 + i, 1.2, Color("#b8d870"))
					game.arena.hu.c = game.arena
				else:
					draw_line(p, p - Vector2(26.0 * way, 0), Color(1, 1, 1, 0.28), 1.0)
		"ret":
			for i in (12 if game.hinh_nhe else 34):
				var p := c + Vector2(fposmod(rx(i) + sin(clock * 0.8 + i) * 16.0 - clock * 14.0 - c.x, 480.0), fposmod(ry(i) + clock * (20.0 + 6.0 * (i % 3)) - c.y, 270.0))
				draw_circle(p, 1.0 + 0.5 * (i % 2), Color(1.1, 1.15, 1.3, 0.75))
			draw_rect(view, Color(0.8, 0.92, 1.0, 0.06))
		"suong":
			var r := 560.0
			draw_texture_rect(fog, Rect2(Vector2(game.arena.hero["pos"]) - Vector2(r, r) / 2.0, Vector2(r, r)), false, Color(tint.r, tint.g, tint.b, 0.85 + 0.05 * sin(clock * 0.7)))
			var q := Rect2(Vector2(game.arena.hero["pos"]) - Vector2(r, r) / 2.0, Vector2(r, r))
			for z in [Rect2(view.position, Vector2(maxf(0.0, q.position.x - view.position.x), view.size.y)), Rect2(q.end.x, view.position.y, maxf(0.0, view.end.x - q.end.x), view.size.y)]:
				if z.size.x > 0.0:
					draw_rect(z, Color(0.82 * tint.r, 0.87 * tint.g, 0.90 * tint.b, 0.78))
	for s in strikes:
		var w: float = 1.0 - s["t"] / 1.1
		draw_circle(s["pos"], 26.0 * w, Color(1.8, 1.6, 0.5, 0.22))
		draw_arc(s["pos"], 26.0, 0, TAU, 28, Color(2.0, 1.8, 0.6, 0.9), 1.8)
	for b in bolts:
		var p: Vector2 = b["pos"]
		var pts := PackedVector2Array([p])
		for i in range(1, 9):
			pts.append(p + Vector2(sin(i * 7.3 + p.x) * 11.0, -34.0 * i))
		draw_polyline(pts, Color(2.4, 2.4, 1.6, b["t"] / 0.28), 4.0)
		draw_circle(p, 22.0, Color(2.2, 2.2, 1.4, 0.5 * b["t"] / 0.28))
	if flash > 0.0 and game.shake_on:
		draw_rect(view, Color(1.6, 1.6, 1.8, flash * 1.6))
