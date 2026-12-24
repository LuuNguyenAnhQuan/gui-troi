extends RefCounted
# Che do Phieu Luu: suc manh, viec san do, bi mat tung vung.

var game

# ---------- suc manh ----------
const BOSS := {7: ["Hạn Thần", 60], 14: ["Bạch Kê Tinh", 125], 20: ["Chằn Tinh", 180], 21: ["Đại Bàng Tinh", 186], 24: ["Cọc Yểm", 200], 30: ["Cây Chu Đồng", 215], 36: ["Cộng Công Cuồng", 228], 41: ["Tháp Lôi Phong", 240], 46: ["Họa Bì", 250], 52: ["Lão Dở", 265]}
const BOSS_QUAI := {"han": 7, "ke": 14, "chan": 20, "dbang": 21, "cocyem": 24, "chudong": 30, "congcong": 36, "loiphong": 41, "hoabi": 46, "laodo": 52}

func bat() -> bool:
	return game.st.get("che", "") == "pl" and not game.training

func suc() -> int:
	var g: Dictionary = game.gear.duplicate()      # suc manh la cua do, vo va ban; phan nho cap do tinh rieng
	var c: Dictionary = game.capdo.cong()
	for k in c:
		g[k] = g.get(k, 0.0) - c[k]
	var s: float = 20.0 + g.get("cong", 0.0) * 0.6 + g.get("mau", 0.0) * 0.35 + g.get("do", 0.0) * 0.6
	for k in ["toc", "hoi", "khi", "chi", "goi"]:
		s += g.get(k, 0.0) * 0.3
	s += game.rieng.size() * 5.0 + g.get("he", 0.0) * 2.0
	if game.st["mon"] != "":
		s += (game.nang.bac(game.st["mon"]) - 1) * 8.0
	var ban: int = game.st["party"].size() + game.st["call"].size()
	s += mini(20, ban) + maxi(0, ban - 42)      # moi ban ket duoc o chuong 7 lai manh them
	return int(s)

func ap(waves: Array) -> float:      # boss manh len bao nhieu lan khi minh thieu suc
	if bat():
		for w in waves:
			for k in w:
				if BOSS_QUAI.has(k):
					return clampf(float(BOSS[BOSS_QUAI[k]][1]) / maxf(suc(), 1.0), 1.0, 2.2)
	return 1.0

# Phieu Luu: do dac day nguoi som hon Cot Truyen, nen cang ve sau quai cang dai va dau hon. [mau, don]
# Theo giai doan chu khong theo suc cua nguoi choi: manh len van thay suong tay.
func kho_them() -> Array:
	if not bat():
		return [1.0, 1.0]
	var t := clampf((float(game.st["stage"]) - 8.0) / 36.0, 0.0, 1.0)
	return [1.0 + 0.45 * t, 1.0 + 1.0 * t]

func boss_toi() -> Array:            # [ten, suc can] cua boss sap gap
	for k in BOSS:
		if int(game.st["stage"]) <= k:
			return BOSS[k]
	return []

# hoi truoc tran boss khi con yeu; true = van danh
func san_sang(waves: Array) -> bool:
	if not bat() or game.auto:
		return true
	for w in waves:
		for k in w:
			if BOSS_QUAI.has(k):
				var b: Array = BOSS[BOSS_QUAI[k]]
				if suc() >= b[1]:
					return true
				game.thoai.xoa()
				await game.noi("KHÔI", "%s cần cỡ %d sức mạnh, mình mới có %d. Đánh giờ thì nó mạnh hơn hẳn." % [b[0], b[1], suc()])
				return await game.choose(["Đánh luôn, liều một phen.", "Đi săn thêm đồ đã."]) == 0
	return true

# ---------- viec san do ----------
func _vung_co_quai() -> Array:
	var out: Array = game.st["seen"].filter(func(r: String) -> bool: return game.maps[r]["packs"].any(func(p: Dictionary) -> bool: return int(game.st["stage"]) >= int(p.get("min", 0))))
	return out.slice(maxi(0, out.size() - 4))

func bu_viec() -> void:              # luc nao cung co ba viec
	if not bat():
		return
	var vung := _vung_co_quai()
	# viec chua dung tay o vung da di qua lau roi thi doi viec moi
	game.st["san"] = game.st["san"].filter(func(v: Dictionary) -> bool: return int(v["da"]) > 0 or v["vung"] in vung)
	if game.nang.dan.begins_with("san:"):
		if int(game.nang.dan.substr(4)) >= game.st["san"].size():
			game.nang.dan = ""
	while not vung.is_empty() and game.st["san"].size() < 3:
		var i: int = game.st["san"].size()
		var ranh: Array = vung.filter(func(x: String) -> bool: return not game.st["san"].any(func(v: Dictionary) -> bool: return v["vung"] == x))
		var r: String = vung.pick_random() if ranh.is_empty() else ranh[-1]
		var stt: int = int(game.st["san_xong"]) + i + 1
		var v := {"vung": r, "da": 0, "o": _o_yeu(i), "cap": 4 if stt % 5 == 0 else (2 if int(game.st["stage"]) < 8 else 3), "loai": "diet", "can": 8}
		if stt % 2 == 0:
			var vl := {}
			for p in game.maps[r]["packs"]:
				if int(game.st["stage"]) >= int(p.get("min", 0)):
					for w in p["waves"]:
						for k in w:
							for x in game.nang.TU:
								if x != "hon" and game.nang.TU[x].has(k):
									vl[x] = true
			if not vl.is_empty():
				v.merge({"loai": "nhat", "vl": vl.keys().pick_random(), "can": 5}, true)
		game.st["san"].append(v)

func _o_yeu(i: int) -> String:       # thuong dung o dang yeu nhat
	var o: Array = ["vu", "ao", "bua", "nhan"]
	var cap := func(x: String) -> int: return game.DO.all[game.st["wear"][x]]["cap"] if game.st["wear"][x] != "" else 0
	o.sort_custom(func(a: String, b: String) -> bool: return cap.call(a) < cap.call(b))
	return o[i % 4]

func ten_viec(v: Dictionary) -> String:
	var c := "Hạ %d quái" % int(v["can"]) if v["loai"] == "diet" else "Nhặt %d %s" % [int(v["can"]), game.nang.VL[v["vl"]]]
	return "%s: %d/%d" % [c, int(v["da"]), int(v["can"])]

func thuong_viec(v: Dictionary) -> String:
	return "thưởng %s cấp %s" % [String(game.DO.TEN_O[v["o"]]).to_lower(), game.DO.CAP[int(v["cap"])]]

func cong(loai: String, k: int, vl := "") -> void:
	if not bat():
		return
	for v in game.st["san"].duplicate():
		if v["loai"] != loai or (loai == "nhat" and v["vl"] != vl) or (loai == "diet" and v["vung"] != game.room):
			continue
		v["da"] = mini(int(v["da"]) + k, int(v["can"]))
		if int(v["da"]) >= int(v["can"]):
			_tra(v)

func _tra(v: Dictionary) -> void:
	game.st["san"].erase(v)
	game.st["san_xong"] = int(game.st["san_xong"]) + 1
	game.capdo.viec(0.35)
	var id := _mon(int(v["cap"]), v["o"])
	game.give(id)
	game.nang.add("vl", "hon", 1)
	if game.nang.dan.begins_with("san:"):
		game.nang.dan = ""
	bu_viec()
	game.noi("", "Săn xong một việc! Được %s. Bấm Tab để đeo." % game.DO.all[id]["ten"])
	game._save()

func _mon(cap: int, o := "") -> String:
	var all: Dictionary = game.DO.all
	var pool: Array = game.DO.goc.keys().filter(func(k: String) -> bool: return all[k]["cap"] == cap and (o == "" or all[k]["o"] == o))
	var moi: Array = pool.filter(func(k: String) -> bool: return not game.st["items"].has(k))
	return (moi if not moi.is_empty() else pool).pick_random()

# ---------- bi mat: moi vung mot cho, chi loe sang khi lai gan ----------
# vung: [buoc truyen mo ra, ten, loi]
const BIMAT := {
	"nui": [4, "Mười vết khắc", "Vách đá sau nhà có mười vết khắc. Chín vết đã mờ, vết thứ mười còn mới. Bên dưới là nét chữ của bà Lả: “Chưa kể.”"],
	"rung": [5, "Dấu chân ngược", "Dấu chân trên bùn đi giật lùi, như có người vừa đi vừa ngoái lại. Cạnh đó cắm một cây kim khâu gãy."],
	"dong": [8, "Tờ sổ mưa rách", "Một trang sổ của Thần Mưa bị xé. Ba năm hạn không phải do quên: có người đến xin đừng mưa, để mùa ấy đừng qua."],
	"troi": [8, "Khe cửa trời", "Nhìn qua khe thấy vết nứt chạy từ đây xuống tận Đỉnh Mù. Nó bắt đầu ở dưới đất, không phải ở trên trời."],
	"lang": [12, "Nong cơm thứ tám", "Bảy nong cơm ai cũng kể. Nong thứ tám úp trong bếp, phần cho đứa bé không ai biết tên."],
	"dam": [13, "Cọc đê cũ", "Dưới chân đê có một cọc gỗ khắc chữ. Có người muốn nước đứng lại từ lâu lắm rồi."],
	"dao": [14, "Quả dưa quay về", "Một quả dưa trôi ngược về đảo. Trên vỏ có người khắc trả lời: “Còn. Bà vẫn ngồi khâu.”"],
	"loa": [15, "Mũi tên không bắn", "Mũi tên thứ một nghìn lẻ một, chưa từng rời nỏ. Ai đó đã giữ nó lại để một người chạy thoát."],
	"doi": [17, "Vỏ dừa rỗng", "Một chiếc vỏ dừa bỏ lại. Bên trong lót vải đỏ, cùng thứ vải bà Lả vẫn dùng để vá gùi."],
	"goc": [21, "Lá đa thứ mười", "Cành đa có chín lá vàng, một lá xanh. Lá xanh ấm như da người và rung khi Khôi lại gần."],
	"hang": [22, "Phòng đá trống", "Sau vách có một phòng nhỏ, một cái nôi đá. Trên thành nôi khắc mười tám gạch, mỗi năm một gạch."],
	"xom": [23, "Than không tắt", "Hòn than dưới bếp cháy từ ngày trời thủng. Thổi vào thì nghe tiếng trẻ con khóc rất xa."],
	"duong": [24, "Sổ nợ chuyện", "Sổ của Liễu Hạnh ghi: “Bà khâu ở Đỉnh Mù nợ một đoạn kết. Khất mười tám năm.”"],
	"songto": [25, "Chiếc nón dưới sông", "Nón của Lão Dở kẹt trong rễ cây. Trong vành nón có tên một đứa trẻ đã bị gạch đi."],
	"dongco": [26, "Mặt trong của trống", "Mặt trong trống khắc hình mười ngôi sao. Ngôi thứ mười mang hình một đứa bé đeo gùi."],
	"coso": [27, "Ngôi mộ không tên", "Một nấm đất nhỏ sau đình, ngày nào cũng có người đặt hoa. Cụ từ bảo: của người kể chuyện chưa chết."],
	"muong": [28, "Đoạn mo bị bỏ", "Trên phiến gỗ có đoạn mo không ai đọc: “Trời thủng thì lấy đá mà vá. Hết đá thì lấy người giống đá.”"],
	"sapden": [29, "Người trong sáp", "Trong khối sáp có dấu một bàn tay nhỏ in ngược ra ngoài. Đứa bé nào đó đã đi qua đây và sống sót."],
	"aobaom": [30, "Đáy ao", "Nước ao rút xuống một gang. Dưới đáy có mảnh gùi cũ, giống hệt chiếc Khôi đang đeo."],
	"chudong": [31, "Vòng gỗ thứ mười tám", "Đếm vòng gỗ trên gốc cây, vòng thứ mười tám có một chấm sáng. Năm ấy một mảnh trời rơi xuống mà không ai tìm thấy."],
	"congmay": [33, "Viên đá thứ sáu", "Sau lò có sáu cái hõm, năm hõm đựng đá năm màu. Hõm thứ sáu để trống, vừa khít một đứa trẻ sơ sinh nằm co."],
	"dongnang": [34, "Bóng không theo người", "Mặt trời đã xế mà bóng Khôi vẫn nằm yên dưới chân. Người ta có bóng vì che mất ánh sáng. Còn Khôi thì không che."],
	"bienbac": [35, "Viên đá biết trôi", "Giữa bãi có viên đá không chịu chìm. Tinh Vệ ngậm lên rồi lại đặt xuống: “Viên này có người đang đợi, ta không ném.”"],
	"batchu": [36, "Chỗ vá cũ", "Trên vách núi gãy có một đường khâu bằng chỉ đỏ, mũi kim y hệt trên áo Khôi. Cuối đường chỉ còn thiếu đúng một miếng."],
	"benngan": [38, "Chỗ tối giữa sông sao", "Giữa sông sao có một khoảng tối bằng đứa trẻ nằm. Nước chảy tới đó thì vòng qua, như chừa chỗ cho ai về."],
	"chanthanh": [39, "Chiếc áo bông bé", "Kẽ tường giấu một chiếc áo bông trẻ con khâu chỉ đỏ, còn dở một ống tay. Mảnh giấy ghim trên áo: “Mặc vừa là nó đi mất.”"],
	"bentrang": [40, "Bài ru thiếu câu", "Mạn đò cũ khắc một bài ru. Chín câu đủ vần, câu thứ mười chỉ ghi: “Bà quên rồi.” Nét khắc run, mà không giống người quên."],
	"tayho": [41, "Viên gạch gói vải", "Dưới chân tháp có viên gạch gói trong thứ vải vẫn vá gùi. Trên gạch là nét chữ quen: “Bà cũng đang giữ một người. Đừng để bà thành cái tháp.”"],
	"chuadem": [43, "Nấm mồ để trắng", "Sau chùa có nấm mồ bé tẹo, bia không khắc tên. Đất bên dưới rỗng. Ai đó đắp sẵn từ mười tám năm trước rồi không dùng tới."],
	"truongthi": [44, "Bài thi một câu", "Đề ra: “Kể nốt chuyện sau.” Bài nào cũng kín chữ, riêng một bài nét run run chỉ có một câu: “Tôi biết đoạn cuối, nên tôi không kể.”"],
	"nuilao": [45, "Hai dấu tay trên vách", "Vách đá có dấu bàn tay người lớn, lõm hẳn vào. Cạnh đó là bàn tay trẻ con, không lõm chút nào, chỉ sáng lờ mờ khi trời tối."],
	"trangvuong": [46, "Bức vẽ hỏng", "Dưới bàn có bức vẽ bà Lả hồi trẻ, bế một bọc chăn phát sáng. Góc giấy ghi: “Lão tả đến đây thì bảo thôi, đừng vẽ nữa.”"],
	"benden": [48, "Dấu bùn trên mạn thuyền", "Chiếc thuyền úp trên bãi có hàng dấu tay bằng bùn khô. Trong lòng thuyền ai khắc: “Chở một bà, một bọc. Bà trả bằng nửa câu chuyện.”"],
	"damsen": [49, "Cái nôi lá sen", "Lá sen khô cuộn thành cái nôi, còn vết lõm vừa một hòn đá tròn. Nước đọng trong nôi không bao giờ lạnh."],
	"nuida": [50, "Chữ dưới ngón út", "Dưới ngón út có dòng chữ của người vá trời: “Thừa một lõi đá, bỏ lại đây.” Bên cạnh là nét chữ quen: “Tôi nhặt rồi. Đừng tìm.”"],
	"vuondao": [51, "Hai cái chén úp", "Dưới gốc đào già nhất có hai cái chén úp cạnh nhau. Lật lên, đáy chén khắc cùng một câu: “Không ai kể đến hết.”"],
	"dinhvo": [52, "Tờ giấy gấp tư", "Dưới chân bếp có tờ giấy gấp tư. Bà viết một câu rồi gạch đi, đúng mười tám lần, mỗi năm một lần: “Ngày xưa có một cục đá thừa.”"]}
const HUONG := [["tây bắc", "phía bắc", "đông bắc"], ["phía tây", "giữa vùng", "phía đông"], ["tây nam", "phía nam", "đông nam"]]
var _cho := {}

func cho_bimat(r: String) -> Vector2:      # cho giau, luc nao cung giong nhau
	if _cho.has(r):
		return _cho[r]
	var m: Dictionary = game.maps[r]
	var g: Array = m["solid"]
	var trong := func(c: Vector2i) -> bool: return c.x >= 0 and c.y >= 0 and c.y < g.size() and c.x < g[0].length() and g[c.y][c.x] != "1"
	# lan tu cho dung dau vung, chi giau o noi di bo toi duoc
	var dau := Vector2i(int(m["start"][0]) >> 3, int(m["start"][1] + 7) >> 3)
	var vis := {dau: true}
	var q: Array = [dau]
	var i := 0
	while i < q.size():
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var c: Vector2i = q[i] + d
			if not vis.has(c) and trong.call(c):
				vis[c] = true
				q.append(c)
		i += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("bimat" + r)
	var best := Vector2(dau) * 8.0
	var diem := -1.0
	for n in 500:
		var c: Vector2i = q[rng.randi() % q.size()]
		var p := Vector2(c) * 8.0 + Vector2(4, -3)
		if p.x < 40 or p.y < 50 or p.x > m["w"] - 40 or p.y > m["h"] - 40:
			continue
		var thoang := true
		for x in range(-2, 3):
			for y in range(-1, 2):
				thoang = thoang and vis.has(c + Vector2i(x, y))
		if not thoang:
			continue
		var gan := 999.0
		for k in m["spots"]:
			gan = minf(gan, p.distance_to(Vector2(m["spots"][k][0], m["spots"][k][1])))
		for e in m["exits"]:
			gan = minf(gan, p.distance_to(Vector2(e["rect"][0], e["rect"][1])))
		for k in game.nang.AI:
			if game.nang.AI[k]["room"] == r:
				gan = minf(gan, p.distance_to(game.nang.AI[k]["pos"]))
		if gan > diem:
			diem = gan
			best = p
		if gan > 130.0:
			break
	_cho[r] = best
	return best

func huong(r: String) -> String:
	var p := cho_bimat(r)
	return HUONG[clampi(int(p.y * 3.0 / game.maps[r]["h"]), 0, 2)][clampi(int(p.x * 3.0 / game.maps[r]["w"]), 0, 2)]

func mo_chua(r: String) -> bool:
	return int(game.st["stage"]) >= BIMAT[r][0] and game.st["seen"].has(r)

func bay() -> void:                  # goi trong enter()
	if not bat():
		return
	bu_viec()
	if BIMAT.has(game.room) and mo_chua(game.room) and not game.st["bimat"].has(game.room):
		game._thing("bimat", "Chỗ lạ", cho_bimat(game.room), "")

func dao() -> void:                  # bam E len cho la
	var r: String = game.room
	if game.st["bimat"].has(r):
		return
	game.st["bimat"].append(r)
	game.capdo.viec(0.4)
	game.lop.hien("lo_bimat", cho_bimat(r), 2.0)
	game._hide("bimat")
	game.sfx("goi")
	game.nang.add("vl", "hon", 2)
	game.nang.add("da", game.nang.DA.keys().pick_random() + "2", 1)
	var n: int = game.st["bimat"].size()
	game.lop.bang(BIMAT[r][1], "Bí mật %d/%d" % [n, BIMAT.size()], Color("#bfffe9"), 2.6)
	if n % 4 == 0:                   # cu bon bi mat duoc mot mon Than
		game.give(_mon(4))
	_doc(r)
	game._save()

func _doc(r: String) -> void:
	game.noi("", "Bí mật %d/%d. %s: %s" % [game.st["bimat"].size(), BIMAT.size(), BIMAT[r][1], BIMAT[r][2]])

func ve_bimat(c: CanvasItem, p: Vector2) -> void:
	var xa: float = p.distance_to(game.arena.hero["pos"])
	var al := clampf((110.0 - xa) / 60.0, 0.0, 1.0)
	if al <= 0.0:
		return
	for i in 5:
		var k := fmod(game.clock * 0.7 + i * 0.2, 1.0)
		var o := p + Vector2(sin(i * 2.4 + game.clock) * 9.0, 6.0 - 26.0 * k)
		c.draw_circle(o, 2.2 * (1.0 - k), Color(Color("#bfffe9"), al * (1.0 - k)))
	c.draw_arc(p + Vector2(0, 7), 9.0 + sin(game.clock * 4.0) * 2.0, 0, TAU, 20, Color(Color("#9fe8c8"), al * 0.8), 1.5)

# ---------- phan them trong bang N ----------
func bang(l: VBoxContainer) -> void:
	var b := boss_toi()
	if not b.is_empty():
		var du: bool = suc() >= b[1]
		l.add_child(game._label("Boss sắp tới: %s. Sức mạnh %d/%d%s" % [b[0], suc(), b[1], ", đủ sức rồi" if du else ", nên săn thêm đồ"], 10, Color("#8fe08f") if du else Color("#ff9a7a")))
	bu_viec()
	l.add_child(game._label("Săn đồ: làm xong nhận ngay, luôn có việc mới (đã xong %d)" % int(game.st["san_xong"]), 10, Color("#6fd16a")))
	for i in game.st["san"].size():
		game.nang._viec(l, "san:%d" % i, ten_viec(game.st["san"][i]), thuong_viec(game.st["san"][i]))
	l.add_child(game._label("Bí mật: %d/%d, cứ bốn cái được một món Thần" % [game.st["bimat"].size(), BIMAT.size()], 10, Color("#9fe8c8")))
	for r in BIMAT:
		if game.st["bimat"].has(r):
			continue
		if mo_chua(r):
			var x: Label = game._wrap("? %s: tìm ở %s, lại gần sẽ thấy đốm sáng." % [game.maps[r]["name"], huong(r)], Color("#d8e8ff"))
			x.custom_minimum_size.x = 430
			l.add_child(x)
	for r in game.st["bimat"]:
		var x: Label = game._wrap("✓ %s: %s" % [BIMAT[r][1], BIMAT[r][2]], Color("#b8aa90"))
		x.custom_minimum_size.x = 430
		l.add_child(x)
