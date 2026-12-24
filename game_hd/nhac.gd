extends Node
# Nhac nen (game.nhac). Bai nam trong res://nhac/<ten>.bin (ogg vorbis, am_thanh/nhac.py tao), chi nap khi can.
# Tu chon bai theo vung, tran, dem; chuyen mo dan; het tran thi bai cua vung hat tiep dung cho dang do.
# Cho viec khac dung: nhac.ep = "san" (ep mot bai; "" la thoi), nhac.VUNG[vung] = bai, nhac.nho_xuong(giay).

var VUNG := {"nui": "lang", "rung": "rung", "dong": "lang", "troi": "troi", "lang": "lang", "dam": "bien", "dao": "bien", "loa": "den", "doi": "rung", "xom": "lang", "goc": "rung", "hang": "ma",
	"duong": "den", "songto": "bien", "dongco": "den", "coso": "lang", "muong": "rung", "sapden": "ma", "aobaom": "bien", "chudong": "rung", "congmay": "troi", "dongnang": "troi", "bienbac": "bien", "batchu": "troi",
	"benngan": "bac", "chanthanh": "bac", "bentrang": "bac", "tayho": "bac", "chuadem": "ma", "truongthi": "ma", "nuilao": "ma", "trangvuong": "ma",
	"benden": "bien", "damsen": "lang", "nuida": "troi", "vuondao": "bac", "dinhvo": "ma",
	"baohoang": "lang", "sandam": "bien", "sanhang": "ma", "sandao": "bien", "santhanh": "den", "sandinh": "troi"}
const DOI := 1.3              # chuyen bai mat bay nhieu giay
const SAU_TRAN := 1.2         # het tran con giu nhac tran mot nhip

var game
var bat := true               # cai dat: co nhac khong
var to_nhac := 0.7            # 0..1
var to_tieng := 1.0
var song := true              # bai thu tu dong thi tat, tru cac bai "gd"
var ep := ""
var dang := ""                # bai dang (hoac sap) nghe
var loa := {}                 # ten bai -> AudioStreamPlayer
var muc := {}                 # ten bai -> do to hien tai 0..1
var cu := {}                  # ten bai -> lan cuoi nghe
var tran_t := 0.0
var nho := 1.0
var ne_t := 0.0
var nap_ms := 0.0             # lan nap lau nhat, cho bai thu
var cho_t := 0.0
var nut_loa: AudioStreamPlayer
var bus_nhac := -1
var bus_tieng := -1

func _bus(ten: String) -> int:
	var i := AudioServer.get_bus_index(ten)
	if i < 0:
		i = AudioServer.bus_count
		AudioServer.add_bus(i)
		AudioServer.set_bus_name(i, ten)
		AudioServer.set_bus_send(i, "Master")
	return i

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	bus_nhac = _bus("Nhac")
	bus_tieng = _bus("Tieng")
	bus_nhac = AudioServer.get_bus_index("Nhac")
	for p in game.players + game.tieng_to:
		p.bus = "Tieng"
	song = not game.auto or game.part.begins_with("gd")
	nut_loa = AudioStreamPlayer.new()
	nut_loa.bus = "Tieng"
	nut_loa.stream = _coc()
	add_child(nut_loa)
	dat_muc()

# tieng go nhe khi bam nut
func _coc() -> AudioStreamWAV:
	var b := PackedByteArray()
	b.resize(2400)
	for i in 1200:
		var t := i / 22050.0
		b.encode_s16(i * 2, int(9000.0 * exp(-t * 95.0) * (sin(TAU * 610.0 * t) + 0.6 * sin(TAU * 925.0 * t))))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 22050
	w.data = b
	return w

func keu(cao := 1.0) -> void:
	if game.sound_on and song:
		nut_loa.pitch_scale = cao
		nut_loa.play()

func dat_muc() -> void:
	AudioServer.set_bus_volume_db(bus_tieng, linear_to_db(maxf(0.0001, to_tieng * to_tieng)))

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_RESUMED]:
		var nghi := what == NOTIFICATION_APPLICATION_PAUSED
		for n in loa:
			loa[n].stream_paused = nghi or muc[n] <= 0.0

func nho_xuong(giay: float) -> void:
	ne_t = maxf(ne_t, giay)

func co_boss() -> bool:
	for f in game.arena.foes:
		if f.has("to") or (f["ai"] in game.arena.BOSS and f["ai"] != "re"):
			return true
	return false

func bai_nen() -> String:
	if ep != "":
		return ep
	if game.room == "":
		return "dau"
	var vung: String = VUNG.get(game.room, "san" if game.room.begins_with("san") else "rung")
	if game.arena.fighting:
		if co_boss():
			tran_t = SAU_TRAN
			return "san" if game.room.begins_with("san") or game.arena.job.has("san") else "boss"
		if not game.arena.foes.is_empty():
			tran_t = SAU_TRAN
			return dang if dang in ["boss", "san"] else "tran"
	if tran_t > 0.0 and dang in ["tran", "boss", "san"]:
		return dang
	if game.troi.on and game.troi.is_night() and vung == "rung":
		return "ma"
	return vung if vung != "san" else "rung"

func _nap(ten: String) -> AudioStreamPlayer:
	var t0 := Time.get_ticks_usec()
	var s: AudioStream = AudioStreamOggVorbis.load_from_buffer(FileAccess.get_file_as_bytes("res://nhac/%s.bin" % ten)) if FileAccess.file_exists("res://nhac/%s.bin" % ten) else null
	if s == null:
		push_error("Thieu bai nhac " + ten)
		return null
	s.loop = true
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.bus = "Nhac"
	p.volume_db = -80.0
	add_child(p)
	loa[ten] = p
	muc[ten] = 0.0
	nap_ms = maxf(nap_ms, (Time.get_ticks_usec() - t0) / 1000.0)
	if loa.size() > 4:                       # chi giu bon bai trong bo nho
		var bo := ""
		for n in loa:
			if n != ten and muc[n] <= 0.0 and (bo == "" or cu.get(n, 0.0) < cu.get(bo, 0.0)):
				bo = n
		if bo != "":
			loa[bo].queue_free()
			loa.erase(bo)
			muc.erase(bo)
	return p

func _process(dt: float) -> void:
	if not song:
		return
	tran_t = maxf(0.0, tran_t - dt)
	ne_t = maxf(0.0, ne_t - dt)
	cho_t -= dt
	if cho_t <= 0.0:
		cho_t = 0.15
		var b := bai_nen()
		if b != dang and bat:
			if not loa.has(b):
				_nap(b)
			if loa.has(b):
				if loa[b].stream_paused:        # dang nam cho: hat tiep, khong play() lai tu dau
					loa[b].stream_paused = false
				elif not loa[b].playing:
					loa[b].play()
			dang = b
	# thoai, tieng boss, tam dung: nhac lui xuong nhuong cho
	var dich := 1.0
	if game.dlg.visible or game.choice_box.get_child_count() > 0 and game.room != "":
		dich = 0.55
	if ne_t > 0.0 or game.tieng_to.any(func(p: AudioStreamPlayer) -> bool: return p.playing):
		dich = minf(dich, 0.5)
	if game.overlay != null and game.room != "":
		dich = minf(dich, 0.45)
	nho = move_toward(nho, dich, dt * (3.0 if dich < nho else 0.8))
	for n in loa:
		var p: AudioStreamPlayer = loa[n]
		var len_: bool = n == dang and bat
		muc[n] = move_toward(muc[n], 1.0 if len_ else 0.0, dt / (DOI if len_ or bat else 0.3))
		if muc[n] <= 0.0:
			if not p.stream_paused:
				p.stream_paused = true
		else:
			if len_:
				cu[n] = game.clock
				p.stream_paused = false
			# doi am luong tung nac nua dB, dung yen thi khong dat lai: dat moi khung hinh tung lam luong am thanh cua Godot sap
			var v: float = snappedf(linear_to_db(maxf(0.0001, sin(muc[n] * PI / 2.0) * nho * to_nhac * to_nhac * 1.4)), 0.5)
			if v != p.volume_db:
				p.volume_db = v
