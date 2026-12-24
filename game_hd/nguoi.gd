extends Node
# Nguoi choi thu: chi bam phim nhu nguoi that, khong goi tat ham nao cua game.
# Chay: godot --path . -- --choi=<thu muc> [--tu=<giai doan>] [--tay=<0..1>] [--boss]
var game
var dir := ""
var skill := 0.6
var keys := {}
var log_t := 0.0
var clock := 0.0
var wait := 0.6
var path: PackedVector2Array = []
var path_for := Vector2.INF
var stuck := 0.0
var lau_t := 0.0
var bai := Vector2.INF       # bai quai dang nham toi, khong doi y giua duong
var last := Vector2.ZERO
var fights := 0
var losses := 0
var fight_t := 0.0
var was_fight := false
var low := 999.0
var con := -1.0                 # mau boss con lai, phan
var seen_say := ""
var wrong := {}
var reads := {}
var dodged := {}
var goal_t := 0.0
var dap_t := 0.0
var last_stage := -1
var frame_us: Array = []
var shot := 0
var plan := ""
var nv := "khoi"             # --nv=: nhan vat se chon
var extra: Array = []
var done := {}
var hp_was := 0.0
var talk_cd := 0.0
var astar := AStarGrid2D.new()
var astar_room := ""
var report := {}

func say(s: String) -> void:
	print("[%4d s] %s" % [int(clock), s])

func snap(n: String) -> void:
	if DisplayServer.get_name() == "headless": return
	shot += 1
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%03d_%s.png" % [dir, shot, n])

func key(k: Key, down: bool) -> void:
	if keys.get(k, false) == down: return
	keys[k] = down
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = down
	Input.parse_input_event(e)

func tap(k: Key) -> void:
	key(k, true)
	get_tree().create_timer(0.06).timeout.connect(func() -> void: key(k, false))

func go(v: Vector2) -> void:
	var n := v.normalized() if v.length() > 1.0 else Vector2.ZERO
	key(KEY_D, n.x > 0.38); key(KEY_A, n.x < -0.38); key(KEY_S, n.y > 0.38); key(KEY_W, n.y < -0.38)

func fail(s: String) -> void:
	if report.has(s): report[s] += 1; return
	report[s] = 1
	say("!! " + s)

func route(to: Vector2) -> Vector2:
	var a = game.arena
	var me: Vector2 = a.hero["pos"]
	if astar_room != game.room:
		astar_room = game.room
		var g: Array = game.maps[game.room]["solid"]
		astar = AStarGrid2D.new()
		astar.region = Rect2i(0, 0, g[0].length(), g.size())
		astar.cell_size = Vector2(8, 8)
		astar.offset = Vector2(4, 1)
		astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		astar.update()
		for y in g.size():
			for x in g[0].length():
				astar.set_point_solid(Vector2i(x, y), g[y][x] == "1")
				if g[y][x] != "1":
					for d in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
						if x+d.x<0 or y+d.y<0 or x+d.x>=g[0].length() or y+d.y>=g.size() or g[y+d.y][x+d.x]=="1": astar.set_point_weight_scale(Vector2i(x,y),3.0)
		for q in a.cols:
			for dx in range(-1, 2):
				for dy in range(-1, 2): astar.set_point_solid(Vector2i(int(q.x) / 8 + dx, int(q.y + 7.0) / 8 + dy))
		path_for = Vector2.INF
	if path_for.distance_to(to) > 6.0 or path.is_empty() or stuck > 0.5:
		path_for = to
		var c := func(p: Vector2) -> Vector2i:
			var q := Vector2i(int(p.x) >> 3, int(p.y + 7.0) >> 3).clamp(Vector2i.ZERO, astar.region.size - Vector2i.ONE)
			if not astar.is_point_solid(q): return q
			for r in range(1, 6):
				for i in range(-r, r + 1):
					for j in range(-r, r + 1):
						var w := (q + Vector2i(i, j)).clamp(Vector2i.ZERO, astar.region.size - Vector2i.ONE)
						if not astar.is_point_solid(w): return w
			return q
		path = astar.get_point_path(c.call(me), c.call(to), true)
		if path.size() > 1 and me.distance_to(path[1]) < path[0].distance_to(path[1]) + 4.0: path.remove_at(0)      # khoi quay lai tam o dang dung
		for i in path.size(): path[i] = path[i].clamp(a.ROOM.position, a.ROOM.end)      # mep san bi khoa: diem ngoai mep thi khong toi duoc
	while path.size() > 1 and me.distance_to(path[0]) < 6.0: path.remove_at(0)
	if path.is_empty():
		fail("khong co duong di trong %s toi %s" % [game.room, to])
		return to - me
	return path[0] - me if path.size() > 1 or me.distance_to(path[0]) > 6.0 else to - me

func exit_to(r: String) -> Vector2:
	# duong di qua nhieu vung
	var q: Array = [[game.room, ""]]
	var vis := {game.room: true}
	while not q.is_empty():
		var c: Array = q.pop_front()
		for x in game.maps[c[0]]["exits"]:
			if vis.has(x["to"]): continue
			vis[x["to"]] = true
			var first: String = c[1] if c[1] != "" else x["to"]
			if x["to"] == r:
				for y in game.maps[game.room]["exits"]:
					if y["to"] == first: return Vector2(y["rect"][0] + y["rect"][2] / 2.0, y["rect"][1] + y["rect"][3] / 2.0)
			q.append([x["to"], first])
	return Vector2.INF

func has(id: String) -> bool: return game.st["party"].has(id) or game.st["call"].has(id)

func target() -> Array:      # [vung, vat]
	var s: int = game.st["stage"]
	var st: Dictionary = game.st
	match s:
		0, 3: return ["nui", "ba"]
		1: return ["nui", "suoi"]
		2: return ["nui", "manh"]
		4: return ["dong", "chai"] if st["vo"].has("moc") else ["rung", "gia"]
		5: return ["dong", "coc"]
		6:
			for i in ["cua", "ong", "gau", "cop"]:
				if not st["party"].has(i) and not st["call"].has(i): return ["dong", i]
		7: return ["troi", "troi"]
		8, 10: return ["lang", "me"]
		9:
			for i in range(1, 6):
				if not st["com"].has("com%d" % i): return ["lang", "com%d" % i]
		11: return ["lang", "xe"]
		12: return ["dam", "son"] if done.has("lieu") or st["met"].has("Lang Liêu") else ["lang", "lieu"]
		13:
			if not st["met"].has("Chử Đồng Tử"): return ["dam", "chu"]
			for i in ["tda", "tcau", "tday"]:
				if not st["nghe"].has(i): return ["dam", i]
			if not st["met"].has("Tân Lang"): return ["dam", "tan"]
			return ["dao", "tiem"]
		14:
			if not st["met"].has("Sứ Việt Thường"): return ["loa", "su"]
			if not st["met"].has("Lý Ông Trọng"): return ["loa", "ly"]
			return ["loa", "vua"]
		15: return ["loa", "my"]
		16: return ["doi", "so"]
		17: return ["xom", "tam"] if has("vong") else ["doi", "vong"]
		18: return ["xom", "lythong"] if has("khoai") else ["xom", "khoai"]
		19: return ["goc", "sanh"]
		20: return ["goc", "mieu"] if has("cuoi") else ["goc", "cuoi"]
		21: return ["hang", "sanh"]
		22: return ["xom", "lythong"]
		23: return ["duong", "hanh"]
		24: return ["songto", "tolich"]
		25: return ["dongco", "thandc"] if has("nuong") else ["songto", "nuong"]
		26: return ["duong", "phuc"] if has("mye") else ["songto", "mye"]
		27: return ["muong", "thuta"]
		28: return ["sapden", "damsan"] if has("ailac") else ["muong", "ailac"]
		29: return ["aobaom", "om"]
		30: return ["chudong", "dit"] if has("tho") else ["aobaom", "tho"]
		31: return ["chudong", "trai"] if has("dnoi") else ["chudong", "dnoi"]
		32: return ["congmay", "nuoa"]
		33: return ["dongnang", "khoaphu"] if has("banco") else ["congmay", "banco"]
		34: return ["bienbac", "tinhve"] if has("haunghe") else ["dongnang", "haunghe"]
		35: return ["batchu", "daivu"]
		36: return ["batchu", "congc"] if has("hinhthien") else ["batchu", "hinhthien"]
		37: return ["benngan", "nguulang"]
		38: return ["chanthanh", "manhkh"]
		39: return ["bentrang", "banha"] if has("moclan") else ["chanthanh", "moclan"]
		40: return ["tayho", "bachxa"] if has("truongchi") else ["bentrang", "truongchi"]
		41: return ["tayho", "thap"] if has("chucanh") else ["tayho", "chucanh"]
		42: return ["chuadem", "thien"]
		43: return ["truongthi", "chungquy"]
		44: return ["nuilao", "vuongthat"] if has("thanhdanh") else ["truongthi", "thanhdanh"]
		45: return ["trangvuong", "vuongsinh"] if has("duoinien") else ["nuilao", "duoinien"]
		46: return ["trangvuong", "hoabi"]
		47: return ["benden", "mato"]
		48: return ["damsen", "natra"]
		49: return ["nuida", "ngokhong"] if has("khuongtn") else ["damsen", "khuongtn"]
		50: return ["vuondao", "vuongmau"] if has("tramhuong") else ["nuida", "tramhuong"]
		51: return ["vuondao", "dongtan"] if has("thietquai") else ["vuondao", "thietquai"]
		52: return ["dinhvo", "laodo"]
	return []

const GOOD := ["Gõ nhịp", "Bắn hết thì lúa sống bằng gì", "Được mưa", "Cóc đi đầu", "Vì suối cạn", "Đi cùng, không", "Cùng gói bánh", "Người em, rồi người anh", "Rồi có con cóc", "Rồi có người ngồi", "Thấy. Nhưng", "Khắc nhập", "Không thôi được", "Rồi có hai người", "Rồi ngươi thả", "Không phải của cháu", "Rồi nước tù", "(ngồi xuống", "(im lặng", "Tùng, tùng, cắc", "Vậy cháu đi cùng", "Cháu giữ.", "Rồi đồng của cây", "Đánh thức", "Rồi người trong tháp", "Cháu thấy có người", "Để cháu gom tiếng hát", "Để cháu đưa thư", "Cháu ở núi, vàng", "Cháu gánh với anh", "Bà cháu chưa bao giờ", "Rồi ngươi thôi vẽ", "Được biết.", "Để cháu bắt thật nhẹ", "Vậy ông cháu mình"]
func answer_choice() -> void:
	var b: Array = game.choice_box.get_children().filter(func(x: Node) -> bool: return not x.is_queued_for_deletion())
	if b.is_empty(): return
	var texts: Array = b.map(func(x: Button) -> String: return x.text)
	var i := 0
	if texts.has("Quay lại") and texts[0].begins_with("Phiêu lưu"):
		i = 0 if che == "pl" else 1
	elif texts.has("Đi săn thêm đồ đã."):
		i = 0
	elif texts.has("Chơi mới"):
		i = texts.find(plan if plan != "" and texts.has(plan) else "Chơi mới")
	else:
		for k in texts.size():
			for g in GOOD:
				if texts[k].begins_with(g): i = k
			for f in game.arena.foes:
				if f.has("quy") and game.HOI.has(f["kind"]) and texts[k] == game.HOI[f["kind"]]["dung"]: i = k
		var tag := "|".join(texts.duplicate())
		var srt := texts.duplicate(); srt.sort(); tag = "|".join(srt)
		if game.arena.hoi and not wrong.has(tag):      # lan dau tra loi sai cho biet
			wrong[tag] = true
			i = (i + 1) % texts.size()
	var cur := b.find(get_viewport().gui_get_focus_owner())
	if cur < 0 and int(game.clock * 1000.0) - game.pick_at < 60: return      # o sang hien o khung hinh sau
	if cur < 0: fail("bang chon khong co o nao dang sang: " + texts[0])
	if cur == i:
		say("chon: " + texts[i])
		tap(KEY_ENTER)
		wait = 0.4
	else:
		tap(KEY_DOWN if cur < i else KEY_UP)
		wait = 0.15

func _process(dt: float) -> void:
	clock += dt
	var a0 = game.arena
	if ghi and game.room != "" and clock > ghi_t:         # --ghi: moi nua giay mot dong trang thai, cho cong_cu/tat_ngang.py doi chieu
		ghi_t = clock + 0.5
		var vat := 0
		for k in game.st["items"]: vat += int(game.st["items"][k])
		print("TT %s" % JSON.stringify([game.st["stage"], game.st["exp"], game.room, roundi(a0.hero["pos"].x), roundi(a0.hero["pos"].y), game.st["xu"], vat, a0.fighting, game.busy, game.save_path.get_file(), game.packs.size(), game.chot_song]))
	if t_begin > 0: frame_us.append((Time.get_ticks_usec() - t_begin) / 1000.0)
	if t_begin > 0 and clock > 1.0 and frame_us[-1] > slow and not monkey:
		say("  khung %.0f ms: %s, chien %s, troi %s, quai %d, fx %d" % [frame_us[-1], game.room, a0.fighting, game.troi.id(), a0.foes.size(), a0.fx.size()])
	t_begin = Time.get_ticks_usec()
	wait -= dt
	if clock > shots_at and not monkey:
		shots_at = clock + 4.0
		snap(game.room)
	talk_cd -= dt
	var a = game.arena
	if clock > limit:
		finish("het gio")
		return
	if game.nv.man != null:                     # man chon nhan vat
		if wait < 0.0:
			wait = 0.3
			var m = game.nv.man
			var nu: bool = game.nv.DS[nv]["nu"]
			tap(KEY_ENTER if m.dang == nv else (KEY_S if game.nv.DS[m.dang]["nu"] != nu else KEY_D))
		return
	if monkey and game.room == "" and game.choice_box.get_child_count() > 0:
		for k in keys.keys(): key(k, false)
		if game.overlay != null: game._close_overlay()
		if FileAccess.file_exists(game.save_path): plan = "Chơi tiếp"
		if wait < 0.0: answer_choice()
		return
	if monkey and fmod(clock, 9.0) < 3.0:        # 3 giay bam loan, 6 giay choi tiep cho dam
		mash()
		mashed = true
		return
	if mashed:
		mashed = false
		for k in keys.keys(): key(k, false)
		if game.overlay != null: game._close_overlay()
		key(KEY_ESCAPE, false)
	if monkey and game.busy and not a.fighting and not game.dlg.visible and game.overlay == null and game.choice_box.get_child_count() == 0:
		idle += dt
		if idle > 6.0: fail("treo o %s giai doan %d" % [game.room, last_stage])
	else: idle = 0.0
	if game.st["stage"] != last_stage and game.room != "":
		last_stage = game.st["stage"]
		say("  GD %d: cap %d (muc %d), %d tran, thua %d" % [last_stage, game.capdo.cap(), game.capdo.cap_gd(last_stage), fights, losses])
		goal_t = clock
		say("GIAI DOAN %d o %s | theo %s | goi %s | do %d | suc %d | san %d | bi mat %d" % [last_stage, game.room, game.st["party"], game.st["call"], game.st["items"].size(), game.pl.suc(), game.st["san_xong"], game.st["bimat"].size()])
		if last_stage >= till and not cay:
			finish("toi dich")
			return
	if clock - goal_t > 900.0:
		say("  ban %s, danh %s, phim %s, ke lai %s, con bai %s, cho day %s, toi %s, thoai %s" % [game.busy, a.fighting, keys, stuck, game.packs.size(), game.cho_ve, target(), game.dlg.visible])
		say("  quai: %s | viec %s" % [a.foes.map(func(x): return [x["kind"], x["pos"], x["state"], x["hp"], x["khung"], x["stun"], x["t"]]), a.job])
		fail("ket o giai doan %d, vung %s, cho %s" % [last_stage, game.room, a.hero["pos"]])
		snap("ket")
		finish("ket")
		return
	# chuyen tran
	if a.fighting != was_fight:
		was_fight = a.fighting
		if a.fighting:
			fights += 1; fight_t = clock; low = 999.0; con = -1.0
		else:
			say("  tran %d (%s): %d giay, mau thap nhat %d, ke %d%s" % [fights, game.room, int(clock - fight_t), int(low), a.told, ", boss con %d%%" % int(con * 100.0) if con >= 0.0 else ""])
			if clock - fight_t > 100.0: fail("tran dai qua: %d giay" % int(clock - fight_t))
	if a.fighting:
		if a.hero["hp"] < low: low = a.hero["hp"]
		for f in a.foes:
			if f["ai"] in a.BOSS: con = f["hp"] / f["max"]
		if clock - fight_t > 45.0 and clock > lau_t:
			lau_t = clock + 10.0
			say("  lau %d: Khoi %s, san %s, viec %s, quai %s, duong %s" % [int(clock - fight_t), a.hero["pos"], a.ROOM, a.job.get("kind", ""), a.foes.map(func(f): return [f["kind"], Vector2(f["pos"]).round(), f["state"], int(f["hp"])]), path.slice(0, 3)])
		if clock - fight_t > 200.0 and int(clock) % 20 == 0: fail("tran keo dai o %s: %s" % [game.room, a.job.get("ten", str(a.foes.map(func(f): return f["kind"])))])
		for f in a.foes:
			if not Vector2(f["pos"]).is_finite(): fail("vi tri hong " + f["kind"])
			elif game.blocked(f["pos"]) and f["ai"] != "xa" and not f.get("bayc", false):
				f["kt"] = f.get("kt", 0.0) + dt
				if f["kt"] > 2.0: fail("quai %s ket trong vat can o %s %s" % [f["kind"], game.room, Vector2(f["pos"]).round()])
			else: f["kt"] = 0.0
			if not Rect2(game.cam, Vector2(480, 270)).grow(4).has_point(f["pos"]):
				f["ng"] = f.get("ng", 0.0) + dt
				if f["ng"] > 6.0: fail("quai %s ngoai man hinh %s" % [f["kind"], game.room])
			else: f["ng"] = 0.0
	if game.room != "" and game.blocked(a.hero["pos"]): fail("Khoi dung trong vat can %s %s" % [game.room, Vector2(a.hero["pos"]).round()])
	soi_t -= dt
	if soi_t < 0.0 and nv != "khoi" and nv != "":      # chon nguoi khac thi khong cho nao con goi la Khoi
		soi_t = 0.2
		var cs: Array = [game.dlg_name.text, game.dlg_text.text] if game.dlg.visible else []
		for m in game.thoai.cho + game.thoai.dan: cs.append("%s: %s" % [game.nv.ten_vao(m["ten"]), m["loi"]])
		for p in a.pops: cs.append(p["s"])
		for b in game.lop.bien: cs.append("%s %s" % [b["chu"], b["phu"]])
		for b in game.choice_box.get_children(): cs.append(b.text)
		if game.overlay != null:
			for x in game.overlay.find_children("*", "Label", true, false) + game.overlay.find_children("*", "Button", true, false): cs.append(x.text)
		for c in cs:
			if String(c).containsn("khôi"): fail("con goi la Khoi: " + String(c).left(90))
	if game.thua > thua0:
		thua0 = game.thua
		if game.st["che"] == "pl": losses += 1; say("  THUA o " + game.room)
	if game.dlg.visible and game.choice_box.get_child_count() == 0:
		go(Vector2.ZERO); key(KEY_J, false)
		if game.dlg_text.text != seen_say:
			seen_say = game.dlg_text.text
			wait = 0.45
			var lb: Label = game.dlg_text
			if lb.get_line_count() * lb.get_line_height() > lb.size.y + 2.0 or lb.get_combined_minimum_size().y > game.dlg.size.y: fail("thoai tran khung: " + seen_say.left(40))
			if seen_say.begins_with(game.nv.ten() + " ngã"): losses += 1; say("  THUA o " + game.room)
		elif wait < 0.0:
			tap(KEY_E); wait = 0.45; seen_say = ""
		return
	if game.choice_box.get_child_count() > 0:
		go(Vector2.ZERO); key(KEY_J, false)
		if wait < 0.0: answer_choice()
		return
	if luoi and game.overlay != null and wait < 0.0:      # bang tong ket buoi san tu hien: xem roi dong
		say("  bang: %s" % " | ".join(game.overlay.find_children("*", "Label", true, false).slice(0, 2).map(func(x: Label) -> String: return x.text)))
		tap(KEY_ENTER)
		wait = 1.0
	if game.room == "" or game.overlay != null: go(Vector2.ZERO); return
	var me0: Vector2 = a.hero["pos"]
	stuck = stuck + dt if me0.distance_to(last) < 20.0 * dt and (keys.get(KEY_A) or keys.get(KEY_D) or keys.get(KEY_W) or keys.get(KEY_S)) else 0.0
	last = me0
	if a.fighting: fight(dt)
	elif game.busy: go(Vector2.ZERO); key(KEY_J, false)
	else: walk(dt)

# nang bac vo va kham da bang chuot, nhu nguoi choi
var sam_t := 5.0
func kham_gi() -> Array:
	for id in game.st["wear"].values():
		for s in game.st["da"]:
			if id != "" and game.nang.sao_khong(id, s) == "": return [id, s]
	return []

func bam(chu: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var b: Button = game._nut(chu)
	if b == null or b.disabled: fail("khong bam duoc nut " + chu); return
	await game._cham(b.get_global_rect().get_center())

func sam() -> void:
	var m: String = game.st["mon"]
	if game.nang.len_duoc(m):
		tap(KEY_V)
		await get_tree().create_timer(0.3).timeout
		var b: int = game.nang.bac(m)
		await bam("Nâng lên")
		if game.nang.bac(m) != b + 1: fail("bam nang bac ma khong len")
		say("  len bac %s: %d" % [m, game.nang.bac(m)])
	else:
		var x := kham_gi()
		tap(KEY_TAB)
		await get_tree().create_timer(0.3).timeout
		await bam("Khảm đá")
		game.nang.bang_kham(x[0], x[1])
		await bam("Khảm vào")
		say("  kham %s vao %s" % [x[1], x[0]])
		if game.overlay != null: game._close_overlay()

var lieu := false            # --lieu: danh boss luon, khong san do
func mac() -> void:          # deo mon cao cap nhat dang co
	if lieu: return
	var m: Dictionary = game.tui.manh_nhat()
	for o in m:
		if game.st["wear"][o] == m[o]: continue
		game.wear(m[o])
		say("  deo %s, suc manh %d" % [game.DO.all[m[o]]["ten"], game.pl.suc()])

func dap_do() -> void:       # tieu xu nhu nguoi choi: dap mon dang deo thap cap nhat, dung tien va da that; toi +6 thi thoi
	if lieu or monkey: return
	for lan in 60:
		var ds: Array = game.st["wear"].values().filter(func(i: String) -> bool: return i != "" and game.DO.all[i]["o"] != "an" and game.kho.cap_dap(i) < 5 and not game.kho.nut(i))
		if ds.is_empty(): return
		ds.sort_custom(func(m: String, n: String) -> bool: return game.kho.cap_dap(m) < game.kho.cap_dap(n))
		var c0: int = game.kho.cap_dap(ds[0])
		var kq: String = game.kho.dap(ds[0], false, false)
		if kq == "": return
		say("  dap %s: %s, +%d -> +%d, suc %d, con %d xu" % [game.DO.all[ds[0]]["ten"], kq, c0, game.kho.cap_dap(ds[0]), game.pl.suc(), game.kho.xu()])

func walk(dt: float) -> void:
	key(KEY_J, false)
	var a = game.arena
	var me: Vector2 = a.hero["pos"]
	if not monkey and clock > sam_t:
		sam_t = clock + 8.0
		if game.nang.len_duoc(game.st["mon"]) or kham_gi() != []:
			go(Vector2.ZERO)
			sam()
			return
	if san and _san_than(): return
	if luoi:
		_luoi(dt)
		return
	if stuck > 3.0: fail("Khoi di khong nhuc nhich o %s %s" % [game.room, me.round()])
	var t := target()
	if not monkey:
		mac()
		if clock > dap_t and game.pl.bat():
			dap_t = clock + 60.0
			dap_do()
	if game.pl.bat():
		if game.things.any(func(x): return x["id"] == "bimat"): t = [game.room, "bimat"]
		elif not lieu and clock - goal_t < 120.0 and game.pl.BOSS.has(int(game.st["stage"])) and game.pl.suc() < game.pl.BOSS[int(game.st["stage"])][1]:
			var v: Dictionary = game.st["san"][0]
			t = [v["vung"], "bay"]
			if game.room == v["vung"]:
				if not game.packs.any(func(p): return Vector2(p["pos"][0], p["pos"][1]) == bai): bai = game.nang.cho(v["vung"], "bay")
				var q := bai
				if q == Vector2.INF:          # cho quai quay lai: ra xa bai san
					var s: Array = game.maps[game.room]["start"]
					q = Vector2(s[0], s[1])
				go(route(q) if me.distance_to(q) > 20.0 else Vector2.ZERO)
				return
	if t.is_empty(): finish("het viec"); return
	if game.room != t[0]:
		var e := exit_to(t[0])
		if e == Vector2.INF: fail("khong co loi sang " + t[0]); return
		go(route(e) if me.distance_to(e) > 30.0 else e - me)
		return
	for th in game.things:
		if th["id"] == t[1]:
			var n: Dictionary = game._near()
			if not n.is_empty() and n["id"] == t[1]:
				go(Vector2.ZERO)
				if talk_cd < 0.0: tap(KEY_E); talk_cd = 1.0
			else:
				if me.distance_to(th["pos"]) < 26.0 and not n.is_empty(): fail("dung canh %s ma nut noi lai chi vao %s" % [t[1], n["id"]])
				go(route(th["pos"]) if me.distance_to(th["pos"]) > 34.0 else Vector2(th["pos"]) - me)
			return
	fail("khong thay %s o %s giai doan %d" % [t[1], t[0], last_stage])

# --san: cu sang giai doan chia het cho 5 thi bam B vao cong san than, ha moi boss vua suc 2 lan roi ve choi tiep
var san := false
var san_gd := {}             # giai doan -> so tran con phai danh
var san_kq := []
var san_lan := -1
func _san_than() -> bool:
	var v = game.arena.v9
	var gd := int(game.st["stage"])
	if not v.o():
		if gd < 5 or gd % 5 != 0 or san_gd.get(gd, 4) <= 0 or not v.duoc_mo(): return false
		go(Vector2.ZERO)
		if wait > 0.0: return true
		wait = 1.5
		mac()
		_vao_san()
		return true
	goal_t = maxf(goal_t, clock - 200.0)
	var tong := 0
	for k in v.so(): tong += v.lan(k)
	if san_lan >= 0:                          # vua danh xong mot tran
		say("  SAN %s: %s, suc %d, %d sao" % [v.SO.BOSS[san_id]["name"], "HA" if tong > san_lan else "THUA", game.pl.suc(), v.tong_sao()])
		san_kq.append(tong > san_lan)
		san_gd[gd] = san_gd.get(gd, 4) - 1
		san_lan = -1
		mac()
	if san_gd.get(gd, 4) <= 0:
		go(Vector2.ZERO)
		if wait < 0.0: wait = 2.5; _roi_san()
		return true
	var ds: Array = v.SO.VUNG[v.bac()]["boss"].filter(func(k: String) -> bool: return v.con_hoi(k) <= 0.0)
	if ds.is_empty(): go(Vector2.ZERO); return true
	san_id = ds[0]
	var me: Vector2 = game.arena.hero["pos"]
	var n: Dictionary = game._near()
	if not n.is_empty() and n["id"] == "sanboss%d" % v.SO.VUNG[v.bac()]["boss"].find(san_id):
		go(Vector2.ZERO)
		if talk_cd < 0.0: tap(KEY_E); talk_cd = 1.5
	else: go(route(v.giua_san(san_id)))
	return true

var san_id := ""
func _roi_san() -> void:
	tap(KEY_B)
	await get_tree().create_timer(0.4).timeout
	await bam("Về chỗ cũ")
	await get_tree().create_timer(1.5).timeout
	say("  ROI SAN, ve %s" % game.room)

func _vao_san() -> void:
	tap(KEY_B)
	await get_tree().create_timer(0.4).timeout
	if game.overlay == null: fail("bam B ma cong san than khong mo o " + game.room); san_gd[int(game.st["stage"])] = 0; return
	var b: int = game.cb.bac(game.pl.suc())
	var the: Array = game.overlay.find_children("*", "Button", true, false).filter(func(x: Button) -> bool: return x.custom_minimum_size == Vector2(145, 98))
	await game._cham(the[b].get_global_rect().get_center())
	await get_tree().create_timer(1.5).timeout
	say("  VAO SAN bac %d (suc %d) o %s" % [b, game.pl.suc(), game.room])

# --luoi: choi bang nut tu chay (C), tu san (F), deo do bang nut bao (X), tu noi chuyen; khong tu re toi nguoi phu
var luoi := false
var soi_t := 0.0
var luoi_t := 0.0
func _luoi(dt: float) -> void:
	luoi_t -= dt
	go(Vector2.ZERO)
	if luoi_t > 0.0: return
	luoi_t = 1.2
	if not game.tien.the.is_empty() and game.tien.co_the(): tap(KEY_X); return
	var s: int = game.st["stage"]
	var yeu: bool = game.pl.bat() and game.pl.BOSS.has(s) and game.pl.suc() < game.pl.BOSS[s][1] and clock - goal_t < 150.0
	if yeu and game.tu.co_bay():
		if not game.tu.san: tap(KEY_F)
	elif not game.tu.chay:
		if not game._near().is_empty() and game.nang.dich("chinh") == [game.room, game._near()["id"]] and game.tien.cd["noi"] == 0: tap(KEY_E)
		else: tap(KEY_C)
	elif not game.tu.danh: tap(KEY_F)

var t_begin := 0
var slow := 4.0
var shots_at := 0.0
var react := {}
func fight(_dt: float) -> void:
	var a = game.arena
	var me: Vector2 = a.hero["pos"]
	var kind: String = a.job.get("kind", "")
	if a.hero["state"] == "noi": go(Vector2.ZERO); return
	if a.v9.co():                            # boss san than: ne theo vet bao nhu may thu
		if san_lan < 0:
			san_lan = 0
			for k in a.v9.so(): san_lan += a.v9.lan(k)
		a.v9.khon = 1.0
		a.v9.lai_bot()
		go(a.move * 10.0)
		return
	var v := Vector2.ZERO
	var danger := Vector2.ZERO
	if kind == "ngua":
		var y: Vector2 = a.giua_duong(me.x - 50.0)
		key(KEY_J, false); go(Vector2(-50.0, clampf((y.x + y.y) / 2.0 - me.y, -45.0, 45.0)))
		for r in a.job["rao"]:
			if r["x"] > 0.0 and me.x > r["x"] and me.x - r["x"] < 38.0 and not react.has("rao%d" % int(r["x"]) + str(fights)):
				react["rao%d" % int(r["x"]) + str(fights)] = true
				if randf() < 0.45 + skill: tap(KEY_K)
		return
	# doi thu ra don: nhin thay sau 0.25 giay, khong phai lan nao cung kip
	for f in a.foes:
		var near: bool = me.distance_to(f["pos"]) < (260.0 if f["ai"] == "cong" and f["move"] == "huc" else 130.0)
		var id := "%d_%d_%s" % [f["n"], f.get("mo", 0), str(f["side"]) + str(f["max"]) + str(a.foes.find(f))]
		if f["state"] == "bao" and near and f["t"] < 0.16 and not react.has(id) and f.get("move", "") != "gay":
			react[id] = true
			if randf() < skill: danger = Vector2(f["dir"]).orthogonal() * (1.0 if randf() < 0.5 else -1.0)
	for z in a.zones:
		if z["dmg"] > 0.0 and z["t"] > 0.0 and z["t"] < z["max"] - 0.25 and me.distance_to(z["pos"]) < z["r"] + 8.0:
			v = me - Vector2(z["pos"]) + Vector2(0.1, 0.1)
	for s in game.troi.strikes:
		if s["t"] < 0.85 and me.distance_to(s["pos"]) < 32.0: v = me - Vector2(s["pos"]) + Vector2(0.1, 0.1)
	if a.hero["db"].has("bong") and randf() < 0.03 * skill: tap(KEY_K)
	for s in a.shots:
		if me.distance_to(s["pos"]) < 45.0 and Vector2(s["v"]).dot(me - Vector2(s["pos"])) > 0.0 and randf() < 0.1 * skill: danger = Vector2(s["v"]).orthogonal()
	if danger != Vector2.ZERO:
		go(danger); tap(KEY_K); return
	if v != Vector2.ZERO: go(v); return
	if a.hero["hp"] < a.hero["max"] * 0.4 and a.rice > 0 and not react.has("an%d" % a.rice + str(fights)):
		react["an%d" % a.rice + str(fights)] = true
		tap(KEY_H)
	if a.job.has("chieng") and a.trong_duoc() and a.foes.any(func(x): return x["state"] == "bao" and x["t"] < 0.35) and randf() < 0.1 + 0.2 * skill: go(Vector2.ZERO); tap(KEY_E); return
	if kind in a.v6.VIEC:
		var y: Dictionary = a.v6.y_dinh()
		if not y.is_empty():
			var w: Vector2 = Vector2(y["toi"]) - me
			go(Vector2.ZERO if w.length() < 6.0 else (route(y["toi"]) if w.length() > 14.0 else w))
			if y.get("danh", false): tap(KEY_J)
			elif kind != "nhip": key(KEY_J, false)
			return
	if kind in a.v7.VIEC:
		var y: Dictionary = a.v7.y_dinh()
		if not y.is_empty():
			var w: Vector2 = Vector2(y["toi"]) - me
			go(Vector2.ZERO if w.length() < 6.0 else (route(y["toi"]) if w.length() > 14.0 else w))
			if y.get("danh", false): tap(KEY_J)
			else: key(KEY_J, false)
			return
	if kind in a.v8.VIEC or kind in a.v10.VIEC:
		var y: Dictionary = a.v8.y_dinh() if kind in a.v8.VIEC else a.v10.y_dinh()
		if not y.is_empty():
			var w: Vector2 = Vector2(y["toi"]) - me
			go(Vector2.ZERO if w.length() < 6.0 else (route(y["toi"]) if w.length() > 14.0 else w))
			if y.get("danh", false): tap(KEY_J)
			else: key(KEY_J, false)
			return
	if kind == "lua" and (a.carrying or a.job["lua"] < 55.0):
		var q: Vector2 = a.job["pos"]
		if not a.carrying:
			q = a.job["cui"][0]
			for w in a.job["cui"]:
				if me.distance_to(w) < me.distance_to(q): q = w
		key(KEY_J, false); go(route(q)); return
	if kind == "den":
		var l: Dictionary = a.den_gan(me, false)
		if not l.is_empty(): key(KEY_J, false); go(route(a.chan_den(l)) if me.distance_to(a.chan_den(l)) > 20.0 else Vector2.ZERO); return
	if kind == "sap":
		key(KEY_J, false)
		var ke: Array = a.job["goc"].filter(func(q): return q.x > me.x + 12.0)
		if a.pha_nang() == 2 and a.tren_re(me): go(Vector2.ZERO)
		elif ke.is_empty(): go(route(a.job["b"] + Vector2(8, 0)))
		elif a.tren_re(me) and me.distance_to(ke[0]) / 80.0 > a.NANG_LEN[1] - a.job["ck"]: go(Vector2.ZERO)
		else: go(route(ke[0] - Vector2(0, 7)))
		return
	if kind == "sau":
		key(KEY_J, false)
		var di := -1.0 if a.job["luot"] == 1 else 1.0
		var ke: Array = a.job["sau"].filter(func(c): return (c["pos"].x - me.x) * di > 14.0 and a.sau_noi(c) == 0 and c["pos"].distance_to(me) < 78.0)
		ke.sort_custom(func(x, y): return x["pos"].distance_to(me) < y["pos"].distance_to(me))
		if me.x > 965.0 if di > 0.0 else me.x < 850.0: go(Vector2(9.0 * di, 0))
		elif not ke.is_empty(): go(Vector2(ke[0]["pos"]) - Vector2(0, 5) - me)
		elif not a.tren_sau(me) and me.x > 822.0 and me.x < 985.0: go(Vector2(9.0 * di, 0))
		elif di < 0.0 and me.x > 1012.0: go(route(a.job["b"]))      # bi hat xa bo thi quay lai mep nuoc
		elif di > 0.0 and me.x < 798.0: go(route(a.job["a"]))
		else: go(Vector2.ZERO)
		return
	if kind == "cay" and not a.foes.any(func(x): return x["ai"] == "re" and x["state"] == "xanh"):
		var w := Vector2(a.job["pos"]) + Vector2(46, 52) - me
		key(KEY_J, false); go(w if w.length() > 9.0 else Vector2.ZERO); return
	if kind == "yem" and a.job.get("nho", 0) >= 5 and me.distance_to(a.job["go"]) > a.job["kho"] * 0.7: key(KEY_J, false); go(route(a.job["go"])); return
	if a.hero["bam"] > 0.5 and randf() < 0.05: tap(KEY_K)
	if a.job.has("keo") and a.job["keo"] <= 0.0 and randf() < 0.03: tap([KEY_1, KEY_2, KEY_3].pick_random())
	if not a.job.has("chieng") and a.job.get("trong", 0) > a.waves.size() and a.foes.size() >= 3 and a.foes.filter(func(x): return x["stun"] > 0.0).is_empty():
		key(KEY_J, false)
		if a.trong_duoc(): tap(KEY_E)
		go(route(Vector2(a.job["pos"]) + Vector2(0, 26)) if me.distance_to(a.job["pos"]) > 40.0 else Vector2.ZERO); return
	if a.job.has("re"):
		for r in a.job["re"]:
			if r["bat"]: key(KEY_J, false); go(route(r["pos"]) if me.distance_to(r["pos"]) > 14.0 else Vector2.ZERO); return
	if a.job.has("che") and a.carrying and a.gust() > 0:
		var c: Vector2 = a.job["che"][0]
		for q in a.job["che"]:
			if me.distance_to(q) < me.distance_to(c): c = q
		go(route(c + Vector2(-20, 6)) if me.distance_to(c) > 27.0 else Vector2.ZERO); return
	if kind == "long" and (a.foes.is_empty() or not a.job.has("dot")): key(KEY_J, false); go(route(a.job["pts"][mini(a.job["done"], a.job["pts"].size() - 1)])); return
	var f: Dictionary = a._nearest(me, 999.0)
	for g in a.foes:
		if g["state"] == "siet": tap(KEY_J); return
		if g["ai"] == "bang" and g["move"] == "gio" and g["state"] == "danh": key(KEY_J, false); go(-Vector2(g["dir"])); return
		if g["state"] == "bong" and me.distance_to(g["pos"]) < 48.0 and g["t"] < 0.5 and randf() < 0.3 + skill:
			key(KEY_J, false); go(me - Vector2(g["pos"]) + Vector2(0.1, 0.1)); return
		if g["ai"] == "chan" and g["state"] == "bao" and g["move"] == "quat" and me.distance_to(g["pos"]) < 100.0 and skill > 0.0:
			key(KEY_J, false); go(me - Vector2(g["pos"])); return
		if g["ai"] == "cong" and g["state"] == "bao" and g["move"] == "quet" and me.distance_to(g["pos"]) < 84.0 and skill > 0.0:
			key(KEY_J, false); go(me - Vector2(g["pos"]) + Vector2(0.1, 0.1)); return
		if g["ai"] == "ke" and g["state"] == "bao" and g["move"] == "gay" and g["t"] < 1.5:
			var best := Vector2.INF
			for q in a.cols:
				if a.safe_spot(q, g["pos"]).distance_to(me) < best.distance_to(me): best = a.safe_spot(q, g["pos"])
			if best != Vector2.INF: go(best - me if best.distance_to(me) > 4.0 else Vector2.ZERO)
			elif g["t"] < 0.1: tap(KEY_K)
			key(KEY_J, false)
			return
	if kind == "ganh":
		if a.carrying or f.is_empty() or me.distance_to(f["pos"]) > 90.0:
			key(KEY_J, false)
			go(route(a.job["b"] if a.carrying else a.job["a"])); return
	if kind == "hotong" and f.is_empty():
		var w := Vector2(a.job["pos"]) + Vector2(0, -22) - me
		key(KEY_J, false)
		go(route(me + w) if w.length() > 20.0 else Vector2.ZERO); return
	if f.is_empty(): go(Vector2.ZERO); key(KEY_J, false); return
	if f.has("quy"): return
	var c: Dictionary = a.can_tell()
	if not c.is_empty() and randf() < 0.05: key(KEY_J, false); tap(KEY_E); return
	if not a.foes.filter(func(x): return x.get("khung", 0.0) <= 0.0).is_empty() and f.get("khung", 0.0) > 0.0 and c.is_empty(): f = a._nearest(me, 999.0, true)
	var to: Vector2 = Vector2(f["pos"]) - me
	if f.has("khien") and f["state"] != "rest" and f["stun"] <= 0.0 and Vector2(f["dir"]).dot(-to) > 0.0:
		go(to.orthogonal() + to * 0.25); key(KEY_J, false)
	elif to.length() > f["r"] + 22.0:
		go(route(f["pos"]) if to.length() > 60.0 else to); key(KEY_J, false)
	else:
		go(Vector2.ZERO)
		key(KEY_J, c.is_empty())
	if to.length() < 60.0 and randf() < 0.02 + 0.03 * skill and c.is_empty():
		tap([KEY_R, KEY_U, KEY_I, KEY_L].pick_random())
	if randf() < 0.002: tap([KEY_1, KEY_2, KEY_3].pick_random())

# bam loan: moi phim, moi luc, ke ca Esc va nut tren man hinh
var monkey := false
const ALL := [KEY_W, KEY_A, KEY_S, KEY_D, KEY_J, KEY_K, KEY_SPACE, KEY_E, KEY_ENTER, KEY_U, KEY_I, KEY_L, KEY_R, KEY_1, KEY_2, KEY_3, KEY_G, KEY_H, KEY_T, KEY_V, KEY_M, KEY_O, KEY_TAB, KEY_F, KEY_C, KEY_N, KEY_X, KEY_B, KEY_Z, KEY_ESCAPE, KEY_DOWN, KEY_UP, KEY_LEFT, KEY_RIGHT]
var idle := 0.0
var mashed := false
func mash() -> void:
	if game.st["stage"] != last_stage: last_stage = game.st["stage"]; goal_t = clock
	for i in 2:
		var k: Key = ALL.pick_random()
		key(k, not keys.get(k, false))
	if randf() < 0.05 and game.room != "":
		var m := InputEventMouseButton.new()
		m.button_index = MOUSE_BUTTON_LEFT
		m.position = Vector2(randf() * get_window().size.x, randf() * get_window().size.y)
		m.pressed = true
		Input.parse_input_event(m)
		var u := m.duplicate(); u.pressed = false
		Input.parse_input_event(u)
	if game.room != "" and game.blocked(game.arena.hero["pos"]): fail("Khoi dung trong vat can %s" % game.room)
	idle = idle + 1.0 / 60.0 if game.busy and not game.arena.fighting and not game.dlg.visible and game.overlay == null and game.choice_box.get_child_count() == 0 else 0.0
	if idle > 6.0: fail("treo: busy ma khong co gi tren man hinh, vung %s giai doan %d" % [game.room, last_stage])

var ghi := false
var cay := false              # cay.gd: choi tiep sau pha dao
var ghi_t := 0.0
var limit := 2400.0
var till := 37
var che := "truyen"
var thua0 := 0
var ended := false
func finish(s: String) -> void:
	if ended: return
	ended = true
	frame_us.sort()
	var n := frame_us.size()
	say("XONG (%s): giai doan %d, %d tran, thua %d, khung hinh giua %.2f ms, 99%% %.2f ms, cham nhat %.1f ms" % [s, game.st["stage"], fights, losses, frame_us[n / 2], frame_us[int(n * 0.99)], frame_us[-1]])
	say("tui: da %s | vl %s | trang %s | bac %s | kham %s | mau %d cong %d" % [game.st["da"], game.st["vl"], game.st["trang"], game.st["bac"], game.st["kham"], game.arena.hero["max"], game.g("cong")])
	say("LOI: " + (JSON.stringify(report) if not report.is_empty() else "khong"))
	get_tree().quit()
