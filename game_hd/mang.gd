extends Node
# Choi online (game.mang): tai khoan, luu nhan vat tren may chu, thong bao, tro chuyen, ban be. Pho chung o mang_pho.gd, bang ve o mang_bang.gd.
# Noi chuyen thang voi Nakama bang HTTP va WebSocket (JSON). May chu: may_chu/mo_dun/index.js.
# Choi offline thi file nay nam im: `on` = false, khong mo ket noi nao.

static var loi_cho := ""          # loi can noi khi ve toi man hinh dau (song qua lan nap lai man)

signal doi_chat(kenh: String)      # co cau moi trong mot kenh
signal doi_ban                     # danh sach ban thay doi

const KHOA := "guitroi-1"          # chi de may chu nhan ra dung game, khong phai bi mat
const LUAT := 1
const DUOI := "@guitroi.invalid"
const MAY_CHU := "127.0.0.1"       # dia chi san co; doi thanh may chu that khi thue xong
const DAY_MOI := 15.0              # dang choi thi bay nhieu giay gui ban luu mot lan
const NO_LAU := 90.0               # qua chung nay giay chua gui duoc thi bao nguoi choi mot lan
const TOI_DA := 60                 # moi kenh nho bay nhieu cau

var game
var pho                            # mang_pho.gd
var bang                           # mang_bang.gd
var vd                             # mang_vd.gd: Vung Du
var to                             # mang_to.gd: to doi
var FILE := "user://tai_khoan.json"      # --nguoi=2: cua so thu hai tren cung mot may, tai khoan rieng
var thu := false                   # may chu thu: cho nhan vat manh san
var on := false                    # dang choi nhan vat online
var toi := {}                      # {id, ten}
var may := MAY_CHU
var dn := ""                       # ten dang nhap
var _tk := ""                      # khoa phien, het han sau mot gio
var _lai := ""                     # khoa lam moi phien, luu trong FILE thay cho mat khau
var _het := 0.0                    # phien het han luc nao (gio may)
var ws: WebSocketPeer
var song := false                  # dang noi voi may chu
var _cid := 0
var _doi := {}                     # cid -> Callable cho tra loi
var _noi_lai := 0.0
var _lan_hut := 0
var _giu := ""                      # ma cua lan vao game nay; may chu nho lan vao moi nhat dang giu nhan vat
var _nghi := false                 # bi day ra: thoi tu noi lai
var _dang_noi := false
# ban luu
var ban := ""                      # ban dang co tren may chu
var chua := false                  # con ban chua gui
var _ma: Array = []                # ma cac lan gui gan day, de nhan ra ban cua chinh minh
var _day_t := 0.0
var _dang_day := false
var _no_t := 0.0                   # da bao lau chua gui duoc ban nao
var _da_bao := false
var _ban_cho := ""                 # chu JSON cua ban moi nhat
# tro chuyen
var kenh := {}                     # "tg" -> ma kenh; ma nguoi -> ma kenh rieng
var chat := {"tg": [], "khu": []}  # kenh -> [{id, n, t}]
var chua_doc := {}                 # kenh -> so cau chua doc
var ten_kenh := {}                 # ma nguoi -> ten, cho kenh rieng
var ban_be: Array = []             # [{id, ten, tt, on}]; tt: 0 ban, 1 minh da moi, 2 ho moi minh, 3 da chan
var _xem_ban := 0.0
# thong bao chay
var tin: Array = []                # [{t, loai}]
var tin_t := 0.0
var dong: Array = []               # may cau moi nhat hien o goc: [{kenh, n, t, con}]

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--nguoi=") and int(a.substr(8)) > 1:
			FILE = "user://tai_khoan_%d.json" % int(a.substr(8))
			DisplayServer.window_set_title("Gùi Trời: người chơi %d" % int(a.substr(8)))
	pho = load("res://mang_pho.gd").new()
	pho.game = game
	pho.m = self
	bang = load("res://mang_bang.gd").new()
	bang.game = game
	bang.m = self
	vd = load("res://mang_vd.gd").new()
	vd.game = game
	vd.m = self
	to = load("res://mang_to.gd").new()
	to.game = game
	to.m = self
	_doc_file()

# ---------- file nho ----------
func _doc_file() -> void:
	if not FileAccess.file_exists(FILE):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	if typeof(d) == TYPE_DICTIONARY:
		may = str(d.get("may", MAY_CHU))
		dn = str(d.get("dn", ""))
		_lai = str(d.get("lai", ""))
		toi = {"id": str(d.get("id", "")), "ten": str(d.get("ten", ""))}

func _ghi_file() -> void:
	var f := FileAccess.open(FILE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"may": may, "dn": dn, "lai": _lai, "id": toi.get("id", ""), "ten": toi.get("ten", "")}))

func goc() -> String:              # "10.0.0.5" -> "http://10.0.0.5:7350"; "https://x.vn" giu nguyen
	var s := may.strip_edges().trim_suffix("/")
	if not s.begins_with("http://") and not s.begins_with("https://"):
		s = "http://" + s
	if s.begins_with("http://") and s.count(":") < 2:
		s += ":7350"
	return s

func kin() -> bool:                # duong truyen co ma hoa khong; may trong nha thi khong can
	var s := goc()
	# phai la dia chi so du bon phan: "http://10.ten-mien-la.com" khong phai may trong nha
	return s.begins_with("https://") or RegEx.create_from_string("^http://(localhost|127(\\.\\d{1,3}){3}|10(\\.\\d{1,3}){3}|192\\.168(\\.\\d{1,3}){2}|172\\.(1[6-9]|2\\d|3[01])(\\.\\d{1,3}){2})(:\\d+)?(/|$)").search(s) != null

# ---------- goi may chu ----------
func _http(cach: int, duong: String, than: String, dau: String, cho := 10.0) -> Dictionary:      # {ma, d, loi}; ma 0 la khong toi duoc
	var h := HTTPRequest.new()
	h.timeout = cho
	h.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(h)
	var e := h.request(goc() + duong, ["Content-Type: application/json", "Authorization: " + dau], cach, than)
	if e != OK:
		h.queue_free()
		return {"ma": 0, "d": {}, "loi": "Địa chỉ máy chủ không đúng."}
	var r: Array = await h.request_completed
	h.queue_free()
	if r[0] != HTTPRequest.RESULT_SUCCESS:
		return {"ma": 0, "d": {}, "loi": "Máy chủ chơi chung chưa mở. Bấm Đóng rồi chọn Chơi mới hoặc Chơi tiếp để chơi một mình." if may == MAY_CHU else "Không tới được máy chủ."}
	var j := JSON.new()
	var d = j.data if j.parse(r[3].get_string_from_utf8()) == OK else {}
	var loi := ""
	if r[1] != 200:
		loi = str(d.get("message", "")) if typeof(d) == TYPE_DICTIONARY else ""
		if loi == "":
			loi = "Máy chủ báo lỗi %d." % r[1]
	return {"ma": r[1], "d": d if d != null else {}, "loi": loi}

func _api(cach: int, duong: String, than := "", cho := 10.0) -> Dictionary:
	if not await _phien():
		return {"ma": 0, "d": {}, "loi": "Mất kết nối với máy chủ."}
	var r := await _http(cach, duong, than, "Bearer " + _tk, cho)
	if r["ma"] == 401:             # phien bi huy truoc han (bi khoa, dang nhap noi khac): lam moi mot lan, khong duoc thi thoi han
		_tk = ""
		if await _phien():
			r = await _http(cach, duong, than, "Bearer " + _tk, cho)
	return r

func rpc_goi(ten: String, d := {}, cho := 10.0) -> Dictionary:
	return await _api(HTTPClient.METHOD_POST, "/v2/rpc/%s?unwrap" % ten, JSON.stringify(d), cho)

func _co_ban() -> String:
	return "Basic " + Marshalls.utf8_to_base64(KHOA + ":")

func _nhan_phien(d: Dictionary) -> void:
	_tk = str(d.get("token", ""))
	_lai = str(d.get("refresh_token", _lai))
	var giua := _tk.get_slice(".", 1).replace("-", "+").replace("_", "/")
	while giua.length() % 4:
		giua += "="
	var x = JSON.parse_string(Marshalls.base64_to_utf8(giua))
	_het = Time.get_ticks_msec() / 1000.0 + (float(x["exp"]) - Time.get_unix_time_from_system() if typeof(x) == TYPE_DICTIONARY and x.has("exp") else 600.0)
	_het = minf(_het, Time.get_ticks_msec() / 1000.0 + 3600.0)

func _phien() -> bool:             # con phien thi thoi, sap het thi lam moi
	if _tk != "" and Time.get_ticks_msec() / 1000.0 < _het - 60.0:
		return true
	return (await _lam_moi())["ma"] == 200

func _lam_moi() -> Dictionary:
	if _lai == "":
		return {"ma": 401, "loi": "Phiên đã hết, đăng nhập lại nhé."}
	var r := await _http(HTTPClient.METHOD_POST, "/v2/account/session/refresh", JSON.stringify({"token": _lai}), _co_ban())
	if r["ma"] == 200:
		_nhan_phien(r["d"])
		_ghi_file()
	elif r["ma"] in [401, 403, 404]:
		_lai = ""
		_ghi_file()
		r["loi"] = "Phiên đã hết, đăng nhập lại nhé."
	return r

# tra ve "" neu xong, khong thi la loi de hien
func dang_nhap(ten_dn: String, mk: String, ten_nv := "") -> String:
	ten_dn = ten_dn.strip_edges().to_lower()
	var tao := ten_nv != ""
	var r := await _http(HTTPClient.METHOD_POST, "/v2/account/authenticate/email?create=%s" % str(tao).to_lower(), JSON.stringify({"email": ten_dn + DUOI, "password": mk, "vars": {"ten": ten_nv} if tao else {}}), _co_ban())
	if r["ma"] != 200:
		match int(r["ma"]):
			401: return "Tên đăng nhập này đã có người dùng." if tao else "Sai mật khẩu."
			404: return "Chưa có tài khoản này. Bấm Tạo tài khoản nhé."
			409: return "Tên nhân vật đã có người dùng, chọn tên khác nhé."
			403: return r["loi"] if not r["loi"].contains("banned") else "Tài khoản đang bị khóa."
			429: return "Thử sai nhiều lần quá, chờ một lát rồi thử lại."
		return r["loi"]
	if tao and not r["d"].get("created", false):
		return "Tên đăng nhập này đã có người dùng."
	_nhan_phien(r["d"])
	dn = ten_dn
	_ghi_file()
	return ""

func doi_mk(cu: String, moi: String) -> String:      # "" neu xong; doi xong thi moi may phai dang nhap lai, may nay vao lai luon
	var r := await rpc_goi("tk", {"lam": "doi_mk", "mk": cu, "moi": moi})
	return r["loi"] if r["ma"] != 200 else await dang_nhap(dn, moi)

func xoa_tk(mk: String) -> String:
	var r := await rpc_goi("tk", {"lam": "xoa", "mk": mk})
	if r["ma"] != 200:
		return r["loi"]
	for duoi in ["", ".nho", ".truoc"]:            # ban luu online cua nhan vat nay tren may; van choi mot minh khong dung toi
		if FileAccess.file_exists(duong_luu() + duoi):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(duong_luu() + duoi))
	_tk = ""
	_lai = ""
	toi = {}
	dn = ""
	_ghi_file()
	return ""

func quen() -> void:               # thoat tai khoan tren may nay
	if _tk != "":
		await _http(HTTPClient.METHOD_POST, "/v2/session/logout", JSON.stringify({"token": _tk, "refresh_token": _lai}), "Bearer " + _tk, 4.0)
	_tk = ""
	_lai = ""
	toi = {}
	_ghi_file()

# ---------- ban luu ----------
# May nay luon giu mot ban rieng. `.nho` ghi: ban nay noi tiep ban nao tren may chu, da gui het chua, ma cac lan gui.
func duong_luu() -> String:
	return "user://online_%s.json" % str(toi["id"]).left(8)

func _ghi_nho() -> void:
	var f := FileAccess.open(duong_luu() + ".nho", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"ban": ban, "chua": chua, "ma": _ma}))

# lay nhan vat ve; tra ve {loi} hoac {co: da co nhan vat chua, khac: may khac da choi tiep}
func lay_nhan_vat() -> Dictionary:
	_giu = Crypto.new().generate_random_bytes(8).hex_encode()
	var r := await rpc_goi("nv", {"giu": _giu})
	if r["ma"] != 200:
		return {"loi": r["loi"]}
	var d: Dictionary = r["d"]
	if int(d.get("luat", 0)) != LUAT:
		return {"loi": "Bản game này cũ hơn máy chủ, tải bản mới nhé."}
	toi = {"id": str(d["id"]), "ten": str(d["ten"])}
	thu = bool(d.get("thu", false))
	_ghi_file()
	ban = ""
	chua = false
	_ma = []
	var p := duong_luu()
	var nho = JSON.parse_string(FileAccess.get_file_as_string(p + ".nho")) if FileAccess.file_exists(p + ".nho") else null
	var may_nay: Dictionary = game._doc_luu(p)
	if may_nay.is_empty():
		may_nay = game._doc_luu(p + ".truoc")
	var khac := false
	if typeof(nho) == TYPE_DICTIONARY and bool(nho.get("chua", false)) and not may_nay.is_empty():
		var cua_minh: bool = str(nho.get("ban", "")) == str(d["ban"]) or (str(d["ma"]) != "" and nho.get("ma", []).has(str(d["ma"])))
		if cua_minh:               # lan truoc tat ngang chua kip gui: ban tren may nay moi hon
			ban = str(d["ban"])
			_ma = nho.get("ma", [])
			chua = true
			_ban_cho = JSON.stringify(may_nay)
			return {"co": true, "khac": false, "chao": str(d.get("loi_chao", ""))}
		khac = true
		DirAccess.copy_absolute(p, p + ".khac")
	ban = str(d["ban"])
	if d.has("luu") and typeof(d["luu"]) == TYPE_DICTIONARY:
		var f := FileAccess.open(p, FileAccess.WRITE)
		if f == null:
			return {"loi": "Không ghi được vào máy này."}
		f.store_string(JSON.stringify(d["luu"]))
		f.close()
		_ghi_nho()
		return {"co": true, "khac": khac, "chao": str(d.get("loi_chao", ""))}
	return {"co": false, "khac": false, "chao": str(d.get("loi_chao", ""))}

func co_luu(chu: String) -> void:      # main._ghi_luu goi sau khi ghi xong file
	if not on or game.save_path != duong_luu():
		return
	_ban_cho = chu
	if not chua:
		chua = true
		_ghi_nho()

func day(cho := 10.0) -> bool:     # gui ban moi nhat len may chu
	if not chua or _dang_day or _ban_cho == "" or _nghi:
		return not chua
	_dang_day = true
	var dang := _ban_cho
	var ma := Crypto.new().generate_random_bytes(8).hex_encode()
	_ma.append(ma)
	if _ma.size() > 6:
		_ma.pop_front()
	_ghi_nho()
	var r := await _api(HTTPClient.METHOD_POST, "/v2/rpc/luu?unwrap", JSON.stringify({"ban": ban, "ma": ma, "giu": _giu, "suc": game.pl.suc()}).trim_suffix("}") + ",\"luu\":" + dang + "}", cho)
	if r["ma"] == 409:             # co the la lan gui truoc da toi noi ma minh khong nhan duoc tra loi
		var x := await rpc_goi("nv", {"chi_ban": true}, cho)
		if x["ma"] == 200:
			if _mat_giu(x["d"]):
				_dang_day = false
				return false
			if _ma.has(str(x["d"]["ma"])):
				ban = str(x["d"]["ban"])
				_ghi_nho()
			else:
				_dang_day = false
				_ra("Nhân vật đã được chơi tiếp ở máy khác. Máy chủ giữ bản bên đó.")
				return false
	elif r["ma"] == 200:
		ban = str(r["d"]["ban"])
		_no_t = 0.0
		if _da_bao:
			_da_bao = false
			game.tu.bao("Đã gửi bản lưu lên máy chủ.", 4.0)
		chua = _ban_cho != dang
		_ghi_nho()
	_dang_day = false
	_day_t = 0.0
	return r["ma"] == 200

func day_het(giay := 4.0) -> void:       # truoc khi ve man hinh dau, thoat game
	var han := Time.get_ticks_msec() + int(giay * 1000)
	while on and chua and not _nghi and Time.get_ticks_msec() < han:
		if _dang_day:
			await get_tree().process_frame
		elif not await day(giay):
			await get_tree().create_timer(0.9, true, false, true).timeout

# ---------- vao, ra ----------
func bat_dau(chao := "") -> void:       # nhan vat online vua vao game
	on = true
	_nghi = false
	_noi_lai = 0.0
	to.sach()
	if chao != "":
		tin.append({"t": chao, "loai": "chu"})

func _ra(vi: String) -> void:            # bi day ra: ve man hinh dau, noi ro vi sao
	if _nghi:
		return
	_nghi = true
	loi_cho = vi
	if ws != null:
		ws.close()
	if on and game.room != "":
		game.ve_man_dau()

func _exit_tree() -> void:
	if ws != null:
		ws.close()

# ---------- duong noi song ----------
func _process(_dt: float) -> void:
	var dt := minf(_dt / maxf(Engine.time_scale, 0.01), 0.25)       # gio that, khong theo toc do tu san
	if not tin.is_empty():
		tin_t += dt
		if tin_t > 9.0:
			tin.pop_front()
			tin_t = 0.0
	for x in dong.duplicate():
		x["con"] -= dt
		if x["con"] <= 0.0:
			dong.erase(x)
	if not on:
		return
	_day_t += dt
	_no_t = _no_t + dt if chua else 0.0
	if _no_t > NO_LAU and not _da_bao and not game.arena.fighting:
		_da_bao = true
		game.tu.bao("Chưa gửi được bản lưu lên máy chủ. Máy này vẫn giữ đủ, đừng đổi máy vội.", 6.0)
	if chua and _day_t > DAY_MOI and not _dang_day:
		_day_t = 0.0
		day()
	if ws != null:
		ws.poll()
		match ws.get_ready_state():
			WebSocketPeer.STATE_OPEN:
				if not song:
					song = true
					_lan_hut = 0
					_vua_noi()
				while ws != null and ws.get_available_packet_count() > 0:
					var d = JSON.parse_string(ws.get_packet().get_string_from_utf8())
					if typeof(d) == TYPE_DICTIONARY:
						_tin(d)
			WebSocketPeer.STATE_CLOSED:
				ws = null
				_dut()
	elif not _nghi and not _dang_noi:
		_noi_lai -= dt
		if _noi_lai <= 0.0:
			_noi()
	pho.nhip(dt)
	vd.nhip(dt)
	to.nhip(dt)

func _mat_giu(d: Dictionary) -> bool:      # may khac da vao nhan vat nay: lui ra
	if str(d.get("giu", _giu)) == _giu:
		return false
	_ra("Nhân vật vừa vào ở máy khác, nên máy này tạm nghỉ.")
	return true

func _noi() -> void:
	_dang_noi = true
	# noi lai sau khi rot: hoi truoc xem minh con giu nhan vat khong, keo may ngu day lai day nguoi dang choi ra
	var duoc := await _phien()
	if duoc and _lan_hut > 0:
		var r := await rpc_goi("nv", {"chi_ban": true})
		duoc = r["ma"] == 200 and not _mat_giu(r["d"])
	if duoc and on and not _nghi:
		ws = WebSocketPeer.new()
		ws.inbound_buffer_size = 262144
		if ws.connect_to_url(goc().replace("http", "ws") + "/ws?lang=en&status=true&format=json&token=" + _tk) != OK:
			ws = null
	if ws == null and not _nghi:
		_dut()
	_dang_noi = false
	if _lai == "" and on:
		_ra("Phiên đã hết, đăng nhập lại nhé.")

func _dut() -> void:
	song = false
	_doi.clear()
	kenh.clear()
	pho.dut()
	vd.dut()
	_lan_hut += 1
	_noi_lai = minf(30.0, 2.0 * _lan_hut) + randf()

func gui(m: Dictionary, xong := Callable()) -> void:
	if not song:
		if xong.is_valid():
			xong.call({"error": {"message": "Đang mất mạng."}})
		return
	_cid += 1
	if xong.is_valid():
		_doi[str(_cid)] = xong
		m["cid"] = str(_cid)
	ws.send_text(JSON.stringify(m))

func _vua_noi() -> void:
	gui({"channel_join": {"target": "the_gioi", "type": 1, "persistence": true}}, func(r: Dictionary) -> void:
		if r.has("channel"):
			kenh["tg"] = r["channel"]["id"]
			_cau_cu("tg"))
	tai_ban()
	to.tai()

func _tin(d: Dictionary) -> void:
	var c := str(d.get("cid", ""))
	if c != "" and _doi.has(c):
		var f: Callable = _doi[c]
		_doi.erase(c)
		f.call(d)
	elif d.has("channel_message"):
		_cau(d["channel_message"])
	elif d.has("match_data"):
		var op := int(d["match_data"].get("op_code", 0))
		(vd if op >= 20 else pho).nhan(op, JSON.parse_string(Marshalls.base64_to_utf8(str(d["match_data"].get("data", "")))))
	elif d.has("notifications"):
		for n in d["notifications"].get("notifications", []):
			_thong_bao(n)

func _thong_bao(n: Dictionary) -> void:
	match int(n.get("code", 0)):
		101:
			var j = JSON.parse_string(str(n.get("content", "{}")))
			tin.append({"t": str(n.get("subject", "")), "loai": str(j.get("loai", "chu")) if typeof(j) == TYPE_DICTIONARY else "chu"})
			if tin.size() > 6:
				tin.remove_at(1)
		120, 121, 122, 123, 124:
			var t = JSON.parse_string(str(n.get("content", "{}")))
			if typeof(t) == TYPE_DICTIONARY:
				to.tin(int(n["code"]), t)
		-2:
			game.tu.bao("Có người mời kết bạn. Mở Trò chuyện, mục Bạn bè.", 5.0)
			tai_ban()
		-3:
			game.tu.bao("Lời mời kết bạn đã được nhận.", 4.0)
			tai_ban()
		-1:                        # co nguoi nhan rieng luc minh chua mo kenh do
			tai_ban()
			var id := str(n.get("sender_id", ""))
			if id != "" and not kenh.has(id):
				mo_rieng(id)
		-7:
			_ra("Nhân vật vừa vào ở máy khác, nên máy này tạm nghỉ.")

# ---------- tro chuyen ----------
func ma_kenh(id: String) -> String:      # ma kenh cua Nakama -> "tg" hoac ma nguoi
	for k in kenh:
		if kenh[k] == id:
			return k
	return ""

func _cau(m: Dictionary, cu := false) -> void:
	var k := ma_kenh(str(m.get("channel_id", "")))
	var j = JSON.parse_string(str(m.get("content", "{}")))
	if k == "" or typeof(j) != TYPE_DICTIONARY or not j.has("t") or int(m.get("code", 0)) != 0:
		return
	them_cau(k, str(m.get("sender_id", "")), str(j.get("n", "?")), str(j["t"]), cu, str(m.get("message_id", "")))

func them_cau(k: String, id: String, n: String, t: String, cu := false, ma := "") -> void:
	if da_chan(id):
		return
	if not chat.has(k):
		chat[k] = []
	if ma != "" and chat[k].any(func(x: Dictionary) -> bool: return x["ma"] == ma):
		return
	chat[k].append({"id": id, "n": n, "t": t, "ma": ma})
	if chat[k].size() > TOI_DA:
		chat[k].pop_front()
	if not cu and id != toi["id"]:
		if bang.kenh != k or not bang.mo():
			chua_doc[k] = int(chua_doc.get(k, 0)) + 1
		dong.append({"kenh": k, "n": n, "t": t, "con": 8.0})
		if dong.size() > 3:
			dong.pop_front()
	doi_chat.emit(k)

func _cau_cu(k: String) -> void:         # cau noi tu truoc luc minh vao
	var r := await _api(HTTPClient.METHOD_GET, "/v2/channel/%s?limit=30&forward=false" % str(kenh.get(k, "")).uri_encode())
	if r["ma"] != 200:
		return
	var ds: Array = r["d"].get("messages", [])
	ds.reverse()
	var moi: Array = chat.get(k, [])
	chat[k] = []
	for m in ds:
		_cau(m, true)
	for x in moi:
		if not chat[k].any(func(y: Dictionary) -> bool: return y["ma"] == x["ma"]):
			chat[k].append(x)
	doi_chat.emit(k)

func mo_rieng(id: String, ten := "") -> void:
	if ten != "":
		ten_kenh[id] = ten
	elif not ten_kenh.has(id):
		ten_kenh[id] = ten_ban(id)
	if not chat.has(id):
		chat[id] = []
	if kenh.has(id):
		return
	gui({"channel_join": {"target": id, "type": 2, "persistence": true}}, func(r: Dictionary) -> void:
		if r.has("channel"):
			kenh[id] = r["channel"]["id"]
			_cau_cu(id)
		else:
			game.tu.bao("Không nhắn riêng được với người này.", 4.0))

func noi_cau(k: String, t: String, xong: Callable) -> void:      # xong(loi)
	t = t.strip_edges()
	if t == "":
		return
	if k == "khu":
		xong.call("" if pho.noi(t) else "Vào phố chợ mới nói ở khu vực được.")
		return
	if not kenh.has(k):
		xong.call("Đang mất mạng, chờ chút nhé.")
		if song and k != "tg":
			mo_rieng(k)
		return
	gui({"channel_message_send": {"channel_id": kenh[k], "content": JSON.stringify({"t": t})}}, func(r: Dictionary) -> void:
		xong.call(str(r["error"].get("message", "Chưa gửi được.")) if r.has("error") else ""))

func so_chua_doc() -> int:
	var n := 0
	for k in chua_doc:
		n += int(chua_doc[k])
	return n + ban_be.filter(func(b: Dictionary) -> bool: return b["tt"] == 2).size()

# ---------- ban be ----------
func tai_ban() -> void:
	var r := await _api(HTTPClient.METHOD_GET, "/v2/friend?limit=100")
	if r["ma"] != 200:
		return
	var ds: Array = []
	for f in r["d"].get("friends", []):
		var u: Dictionary = f["user"]
		ds.append({"id": str(u["id"]), "ten": str(u.get("display_name", u.get("username", "?"))), "tt": int(f.get("state", 0)), "on": bool(u.get("online", false))})
	ds.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var x := [[0, 2, 1, 3].find(a["tt"]) if a["tt"] != 2 else -1, not a["on"], a["ten"]]
		var y := [[0, 2, 1, 3].find(b["tt"]) if b["tt"] != 2 else -1, not b["on"], b["ten"]]
		return x < y)
	ban_be = ds
	doi_ban.emit()

func ten_ban(id: String) -> String:
	for b in ban_be:
		if b["id"] == id:
			return b["ten"]
	return ten_kenh.get(id, "Bạn")

func tinh(id: String) -> int:             # -1 la nguoi la
	for b in ban_be:
		if b["id"] == id:
			return b["tt"]
	return -1

func da_chan(id: String) -> bool:
	return tinh(id) == 3

func ket_ban(id: String, ten := "") -> String:      # theo ma nguoi, hoac theo ten go tay
	var r := await _api(HTTPClient.METHOD_POST, "/v2/friend?" + ("ids=" + id if id != "" else "usernames=" + ten.uri_encode()))
	await tai_ban()
	return "" if r["ma"] == 200 else r["loi"] if r["ma"] in [0, 400, 429] else "Không thấy người này."

func bo_ban(id: String) -> void:          # bo ban, tu choi loi moi, go chan
	await _api(HTTPClient.METHOD_DELETE, "/v2/friend?ids=" + id)
	await tai_ban()

func chan(id: String) -> void:
	await _api(HTTPClient.METHOD_POST, "/v2/friend/block?ids=" + id)
	await tai_ban()
	for k in chat:
		chat[k] = chat[k].filter(func(x: Dictionary) -> bool: return x["id"] != id)
	pho.bo(id)
	doi_chat.emit("tg")
