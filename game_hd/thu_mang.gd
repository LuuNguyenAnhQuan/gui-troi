extends RefCounted
# Thu choi online voi may chu that: chay bang cong_cu/kiem_mang.sh (can may chu dang mo, va gio that nen khong dung --fixed-fps).
# mangF, mangG: mot tai khoan vao hai may cung luc, may vao truoc phai lui ra.
# mangA, mangB: hai nguoi cung luc. mangC: vao lai sau khi A bi tat ngang. mangD: cung tai khoan A, may khac. mangE: may A cu quay lai, da bi may khac choi tiep.
var g
var ma := OS.get_environment("THU_MANG")
const MK := "matkhau-thu-1"
var CONG := OS.get_environment("THU_CONG") if OS.get_environment("THU_CONG") != "" else "127.0.0.1"      # "127.0.0.1:7450" khi may chu thu mo o cong khac

func dat(b: bool, s: String) -> void:
	g._check(b, s)

func cho(giay: float) -> void:
	await g.get_tree().create_timer(giay, true, false, true).timeout

func doi(f: Callable, giay := 12.0) -> bool:
	var han := Time.get_ticks_msec() + int(giay * 1000)
	while Time.get_ticks_msec() < han:
		if f.call():
			return true
		await g.get_tree().process_frame
	return false

func nut(chu: String) -> Button:
	for b in g.ui.find_children("*", "Button", true, false):
		if b.text.begins_with(chu) and b.is_visible_in_tree() and not b.disabled and not b.is_queued_for_deletion():
			return b
	return null

func bam(chu: String) -> bool:
	if not await doi(func() -> bool: return nut(chu) != null):
		dat(false, "khong thay nut " + chu)
		g._finish()              # mot nut khong co thi ca bai phia sau vo nghia: dung luon
		await g.closed
	if g.choice_box.is_ancestor_of(nut(chu)):      # danh sach bo qua cu bam trong 0,35 giay dau
		await doi(func() -> bool: return int(g.clock * 1000.0) - g.pick_at > 400)
	nut(chu).pressed.emit()
	await cho(0.15)
	return true

func go(goi_y: String, chu: String) -> void:
	for o in g.ui.find_children("*", "LineEdit", true, false):
		if o.placeholder_text.begins_with(goi_y) and not o.is_queued_for_deletion():
			o.text = chu

func dien(dn: String, ten := "") -> void:
	go("chữ thường", dn)
	go("ít nhất", MK)
	go("địa chỉ", CONG)
	if ten != "":
		go("mọi người", ten)

func tao(dn: String, ten: String, che := "Phiêu lưu") -> void:
	g._title()
	await cho(0.1)
	await bam("Chơi online")
	await bam("Tạo tài khoản")
	await cho(0.1)
	await phim(KEY_Q, 113)
	await phim(KEY_TAB)
	await phim(KEY_M, 109)
	var o: Array = g.ui.find_children("*", "LineEdit", true, false).filter(func(x: LineEdit) -> bool: return not x.is_queued_for_deletion())
	dat(g.overlay != null and o[0].text == "q" and o[1].text == "m", "go phim that: chu vao dung o, Tab sang o ke tiep [%s] [%s]" % [o[0].text, o[1].text])
	dien(dn, ten)
	await g._shot("tao")
	await bam("Tạo và vào chơi")
	await bam(che)
	await doi(func() -> bool: return g.nv.man != null)
	g.nv.man.xong.emit("khoi")
	await doi(func() -> bool: return g.mang.on and not g.busy)

func van_pha_dao() -> void:
	DirAccess.remove_absolute(g.LUU_THU)
	g._title()
	await cho(0.1)
	await bam("Ván mạnh sẵn để thử")
	await g._shot("chonvanthu")
	await bam("Vừa phá đảo")
	await doi(func() -> bool: return g.room != "" and not g.busy)
	dat(g.st["stage"] == 53 and g.arena.v9.du_cao() == 5 and int(g.st["vl"]["loi"]) >= 6, "van pha dao: mo do du toi %d, co %d loi than" % [g.arena.v9.du_cao(), int(g.st["vl"]["loi"])])
	dat(g.st["da"].keys().any(func(k: String) -> bool: return k.ends_with("3") and int(g.st["da"][k]) >= 5), "  du da Troi de nung da Thanh")
	await cho(1.0)
	await g._shot("vanphadao")

# van VIP (khong can may chu): khong mat mon nao khi doc, bo do, tung bang mo duoc, dung thu
func vip() -> void:
	DirAccess.remove_absolute(g.LUU_THU)
	g._title()
	await cho(0.1)
	await bam("Ván mạnh sẵn để thử")
	await bam("VIP")
	await doi(func() -> bool: return g.room != "" and not g.busy)
	var f: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(g.THU_VIP))
	dat(g.st["items"].size() == f["items"].size() and g.DO.goc.keys().all(func(i: String) -> bool: return g.st["items"].has(i)), "du moi mon: %d ma, %d mon goc" % [g.st["items"].size(), g.DO.goc.size()])
	dat(g.st["kham"].size() == f["kham"].size() and g.st["kham"].values().all(func(a: Array) -> bool: return a.size() == 3) and g.st["dap"].size() == f["dap"].size(), "kham du, +10 du: %d mon" % g.st["dap"].size())
	dat(g.st["da"].size() == 20 and g.st["vl"].size() == g.nang.VL.size() and int(g.st["xu"]) == 9999999, "du 20 loai da, %d vat lieu, xu" % g.st["vl"].size())
	dat(g.st["thu"].size() == 10 and g.st["vo"].size() == g.VO.MON.size() and g.arena.v9.du_cao() == 10 and g.st["party"].size() + g.st["call"].size() >= 60, "du thu cuoi, vo, ban, do du 10")
	dat(int(g.bht_choi.so()["quay"]) == 99, "99 luot quay")
	await cho(1.0)
	await g._shot("vip_pho")
	for i in 5:
		dat(g.kho.mac_bo(i) == 5 and g.kho.hao.size() == 1, "  bo %d: %s, hao quang %s, suc manh %d" % [i + 1, g.st["bo"][i]["ten"], g.kho.hao, g.pl.suc()])
		await cho(0.3)
	await g._shot("vip_bo")
	for m in g.gon.muc():
		if m["id"] in ["doibo", "cuoithu", "pho", "cai", "bando"]:
			continue
		dat(m["mo"] == "", "muc %s mo" % m["id"])
		var t := Time.get_ticks_msec()
		m["lam"].call()
		await g.get_tree().process_frame
		t = Time.get_ticks_msec() - t
		await cho(0.4)
		await g._shot("vip_" + m["id"])
		dat(g.overlay != null and t < 400, "  bang mo sau %d ms" % t)
		g._close_overlay()
		await cho(0.2)
	var n := int(g.st["da"]["kim4"])
	g.nang.ghep("kim3", false, 0.0)
	dat(int(g.st["da"]["kim4"]) > n, "nung da Thanh")
	dat(g.kho.dap("kiem4", true, true, 0.0) != "" and g.kho.cap_dap("kiem4") == 1, "dap do len +1")
	g.nang.mo_viec()
	await cho(0.3)
	dat(not g.overlay.find_children("*", "Label", true, false).any(func(x: Label) -> bool: return "cách -" in x.text), "bang viec o pho: khong ghi cach -1 vung")
	await bam("Đi nhanh")
	dat(await doi(func() -> bool: return g.room != "baohoang" and not g.busy), "  di nhanh tu pho toi " + g.room)
	g._save()
	dat(g._doc_luu(g.LUU_THU)["items"].size() >= f["items"].size(), "luu lai du")

func manh(dn: String, ten: String) -> void:
	g._title()
	await cho(0.1)
	await bam("Chơi online")
	await bam("Tạo tài khoản")
	await cho(0.1)
	dien(dn, ten)
	await bam("Tạo và vào chơi")
	await g._shot("chonmanh")
	await bam("Nhân vật VIP")
	await doi(func() -> bool: return g.mang.on and not g.busy)

func vao(dn: String) -> void:
	g._title()
	await cho(0.1)
	await bam("Chơi online")
	dien(dn)
	await bam("Vào chơi")
	await doi(func() -> bool: return g.mang.on and not g.busy)

func toi_pho(x: float) -> void:
	g.st["stage"] = 53
	g.st["thu"] = ["trau", "rong"]
	g.st["vo"] = ["hoa"]
	g.st["mon"] = "hoa"
	await g.bht.vao()
	g.arena.hero["pos"] = Vector2(x, 1100)

func chay() -> void:
	g.auto = false               # bam nut that
	var m = g.mang
	var ten := {"A": "Ánh" + ma, "B": "Bờm" + ma}
	var p := String(g.part).right(1)
	if p == "V":
		await vip()
		return
	if p == "J":
		await vung_du()
		return
	if p in ["L", "M"]:
		await choi_chung(p == "L", ten)
		return
	if p in ["P", "Q"]:
		await to_doi(p == "P")
		return
	if p in ["R", "S"]:
		await tim_ban(p == "R")
		return
	if p == "N":
		await nhiem_vu()
		return
	if p in ["H", "I"]:          # hai cua so tren mot may (bo thu cho nguoi dung): --nguoi=2 cho cua so sau
		if p == "H":
			await van_pha_dao()
		await manh(p.to_lower() + "x" + ma, {"H": "Hến", "I": "Ích"}[p] + ma)
		dat(m.on and g.st["stage"] == 53 and g.st["items"].size() > 150 and g.room == "baohoang", "nhan vat VIP online: vao thang pho")
		dat(m.FILE.ends_with("_2.json") == (p == "I"), "tai khoan rieng: " + m.FILE)
		dat(await doi(func() -> bool: return m.pho.trong(), 20.0), "vao pho chung")
		dat(await doi(func() -> bool: return m.pho.ng.values().any(func(b: Dictionary) -> bool: return b["ten"].ends_with(ma)), 60.0), "hai cua so thay nhau")
		await g._shot("haicuaso" + p)
		dat(await m.day() and not m.chua, "luu len may chu")
		await cho(4.0)
		return
	if p == "A":
		await tao("an" + ma, ten["A"])
		dat(m.on and g.room == "nui" and g.ten_hien() == ten["A"], "tao nhan vat online, vao game: " + g.ten_hien())
		dat(g.save_path == m.duong_luu(), "van online ghi rieng, khong dung van offline")
		g.st["xu"] = 777
		g._save()
		dat(await m.day() and m.ban != "" and not m.chua, "gui ban luu len may chu")
		await toi_pho(1050.0)
		dat(await doi(func() -> bool: return m.pho.trong()), "vao pho chung")
		dat(await doi(func() -> bool: return m.pho.ng.values().any(func(a: Dictionary) -> bool: return a["ten"] == ten["B"]), 25.0), "thay nguoi kia trong pho")
		var b: Dictionary = m.pho.ng.values().filter(func(a: Dictionary) -> bool: return a["ten"] == ten["B"])[0]
		var thay: Array = [b["toi"]]
		dat(await doi(func() -> bool:
			if b["toi"] != thay[-1]:
				thay.append(b["toi"])
			return b["toi"].distance_to(Vector2(1110, 1100)) < 3.0, 5.0), "thay nguoi kia dung dung cho %s" % [thay])
		dat(await doi(func() -> bool: return b["toi"].x > 1125.0), "thay nguoi kia di")
		dat(await doi(func() -> bool: return b["cuoi"] == "rong"), "thay nguoi kia cuoi rong")
		dat(await doi(func() -> bool: return b["loi"] == "chào Khôi nhé"), "thay nguoi kia noi, chu khong bi doi ten")
		await cho(0.3)
		await g._shot("pho")
		for cam in [true, false]:             # nut Chat khong de len nut nao, ca khi co can ao cua dien thoai
			g.hud.pad_on = cam
			var ds: Array = g.hud.buttons()
			var de := ""
			for i in ds.size():
				for j in i:
					if ds[i]["pos"].distance_to(ds[j]["pos"]) < ds[i]["r"] + ds[j]["r"]:
						de += "%s/%s " % [ds[i]["id"], ds[j]["id"]]
			dat(de == "" and ds.any(func(b: Dictionary) -> bool: return b["id"] == "chat"), "nut khong de nhau, can ao %s: %s" % [cam, de])
			await g._shot("nut_%s" % cam)
		m.pho.noi("chào bạn, đi săn không?")
		await cho(1.4)
		dat(m.pho.cham(b["p"]) == b["id"], "cham trung nguoi kia")
		g.hud.visible = true
		g.get_viewport().push_input(chuot(b["p"] - g.cam), true)
		dat(await doi(func() -> bool: return g.overlay != null and nut("Kết bạn") != null), "cham vao thi mo the")
		await cho(0.7)
		await g._shot("the")
		await bam("Kết bạn")
		dat(await doi(func() -> bool: return m.tinh(b["id"]) == 0, 15.0), "hai ben thanh ban")
		m.bang.mo_chat("tg")
		dat(await doi(func() -> bool: return m.kenh.has("tg")), "vao kenh the gioi")
		go("Nói gì đó", "[img]res://hinh/xu.png[/img] cả nhà ơi Khôi đây")
		await bam("Gửi")
		dat(await doi(func() -> bool: return m.chat["tg"].any(func(c: Dictionary) -> bool: return c["id"] == m.toi["id"])), "noi o kenh the gioi")
		var bang: Control = g.overlay
		for k in [[KEY_M, 109], [KEY_Q, 113], [KEY_SPACE, 32], [KEY_J, 106], [KEY_SLASH, 47]]:
			await phim(k[0], k[1])
		dat(m.bang._o.text == "mq j/" and g.overlay == bang, "go phim that trong chat, khong dinh phim tat: [%s]" % m.bang._o.text)
		await phim(KEY_ENTER)
		await cho(0.3)
		await phim(KEY_M, 109)
		dat(g.overlay == bang and m.bang._o.text.contains("m"), "gui bang Enter xong go tiep duoc ngay: [%s]" % m.bang._o.text)
		go("Nói gì đó", "câu thứ hai liền tay")
		await bam("Gửi")
		dat(await doi(func() -> bool: return m.bang._bao.text.contains("giây")), "noi don dap thi bao cho: " + m.bang._bao.text)
		dat(m.bang._o.text == "câu thứ hai liền tay", "cau chua gui duoc van con trong o")
		await cho(0.4)
		await g._shot("chat")
		dat(await doi(func() -> bool: return m.chat.has(b["id"]) and m.chat[b["id"]].any(func(c: Dictionary) -> bool: return c["t"] == "bí mật nha")), "nhan duoc tin rieng")
		m.bang.mo_chat("ban")
		await cho(0.6)
		await g._shot("ban")
		await phim(KEY_ESCAPE)
		if g.overlay != null:
			await phim(KEY_ESCAPE)
		dat(g.overlay == null, "Esc dong khung chat")
		g.gon.mo_menu()
		dat(nut("") != null and g.overlay.find_children("m_chat", "Button", true, false).size() == 1, "menu co muc tro chuyen")
		await g._shot("menu")
		g._close_overlay()
		# dut mang roi noi lai
		m.ws.close()
		await doi(func() -> bool: return not m.song)
		dat(not m.pho.trong(), "dut mang: nguoi khac bien mat, van choi tiep duoc")
		dat(await doi(func() -> bool: return m.song and m.pho.trong(), 15.0), "tu noi lai va vao lai pho")
		m.tin.append({"t": "Tối nay 20 giờ máy chủ bảo trì 15 phút", "loai": "chu"})
		m.tin_t = 0.0
		await cho(0.8)
		await g._shot("tin")
		# tat ngang: da ghi vao may ma chua kip gui
		g.st["xu"] = 999
		g._save()
		dat(m.chua, "co ban chua gui")
	elif p == "B":
		await tao("bom" + ma, ten["B"])
		await toi_pho(1110.0)
		dat(await doi(func() -> bool: return m.pho.ng.values().any(func(a: Dictionary) -> bool: return a["ten"] == ten["A"]), 25.0), "B thay A")
		await cho(2.0)
		print("B dung o ", g.arena.hero["pos"])
		g.arena.hero["pos"] = Vector2(1150, 1100)
		await cho(1.2)
		g.cuoi.chon("rong")
		await cho(1.2)
		m.pho.noi("chào Khôi nhé")
		dat(await doi(func() -> bool: return m.chat["khu"].any(func(c: Dictionary) -> bool: return c["t"].begins_with("chào bạn"))), "B nghe A noi")
		dat(await doi(func() -> bool: return m.ban_be.any(func(x: Dictionary) -> bool: return x["tt"] == 2), 20.0), "B nhan loi moi ket ban")
		var a: String = m.ban_be[0]["id"]
		m.bang.mo_chat("ban")
		await bam("Nhận lời")
		dat(await doi(func() -> bool: return m.tinh(a) == 0), "B nhan loi")
		dat(await doi(func() -> bool: return m.chat["tg"].any(func(c: Dictionary) -> bool: return c["t"].begins_with("[img]")), 20.0), "B thay cau the gioi, nguyen chu")
		m.mo_rieng(a, ten["A"])
		await doi(func() -> bool: return m.kenh.has(a))
		m.noi_cau(a, "bí mật nha", func(l: String) -> void: dat(l == "", "B gui tin rieng " + l))
		dat(await doi(func() -> bool: return m.pho.ng.is_empty(), 30.0), "A roi pho thi B thay trong")
		await m.chan(a)
		dat(m.da_chan(a) and not m.chat["tg"].any(func(c: Dictionary) -> bool: return c["id"] == a), "chan A: cau cua A bien mat")
	elif p == "C":
		g._title()
		await cho(0.1)
		await bam("Chơi online")
		dat(nut("Tài khoản khác") != null, "nho tai khoan, khong hoi mat khau lai")
		await g._shot("quen")
		await bam("Vào chơi")
		await doi(func() -> bool: return m.on and not g.busy)
		dat(int(g.st["xu"]) == 999, "tat ngang truoc khi gui: vao lai khong mat, xu %d" % int(g.st["xu"]))
		dat(await m.day() and not m.chua, "gui bu ban con no")
		dat(not FileAccess.get_file_as_string("user://tai_khoan.json").contains(MK), "khong ghi mat khau ra may")
	elif p == "D":
		await vao("an" + ma)
		dat(int(g.st["xu"]) == 999 and g.ten_hien() == ten["A"], "may khac thay dung nhan vat, xu %d" % int(g.st["xu"]))
		g.st["xu"] = 1500
		g._save()
		dat(await m.day(), "may khac choi tiep va luu")
	elif p == "F" and g.ve_lan > 0:        # da bi day ve man dau (nap lai ca man)
		g._title()
		await cho(0.5)
		dat(g.ui.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text.contains("vừa vào ở máy khác")), "may cu ve man dau, noi ro vi sao")
		await g._shot("bi_day")
		dat(int(g._doc_luu("user://online_%s.json" % str(m.toi["id"]).left(8)).get("xu", 0)) == 2100, "ban trong may cu con nguyen")
	elif p == "F":
		await cho(0.5)
		g._title()
		await cho(0.1)
		await bam("Chơi online")
		await bam("Vào chơi")
		await doi(func() -> bool: return m.on and not g.busy and m.song)
		g.st["xu"] = 2100
		g._save()
		await m.day()
		g.fight([["dacon", "dacon"]])      # bi gianh nhan vat ngay giua tran
		await doi(func() -> bool: return g.arena.fighting)
		g.arena.hero["hp"] = 99999.0       # dung bi quai ha truoc
		dat(g.arena.fighting, "dang danh nhau")
		await cho(1.0)
		m.ws.close()                       # rot mang giua tran: tran van chay
		await doi(func() -> bool: return not m.song)
		var t0: float = g.arena.clock
		await cho(0.5)
		dat(g.arena.fighting and g.arena.clock > t0, "rot mang giua tran, tran van chay")
		dat(await doi(func() -> bool: return m.song, 12.0) and g.room != "", "noi lai giua tran")
		print("SAN SANG")
		await cho(40.0)              # cho may kia vao; bi day thi man nap lai, bai chay tiep o nhanh tren
		dat(false, "may cu khong bi day ra")
	elif p == "G":
		await cho(16.0)
		g._title()
		await cho(0.1)
		await bam("Chơi online")
		await bam("Vào chơi")
		await doi(func() -> bool: return m.on and not g.busy and m.song)
		dat(int(g.st["xu"]) == 2100, "may moi co dung ban may cu vua luu: xu %d" % int(g.st["xu"]))
		await cho(6.0)
		dat(m.song and m.on, "may moi choi tiep binh thuong, khong bi day nguoc")
	elif p == "E":
		# gia nhu may cu con mot ban chua gui, noi tiep ban truoc khi may khac choi
		g._title()
		await cho(0.6)
		var f := "user://online_%s.json" % str(m.toi["id"]).left(8)
		var n: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(f + ".nho"))
		n["chua"] = true
		var w := FileAccess.open(f + ".nho", FileAccess.WRITE)
		w.store_string(JSON.stringify(n))
		w.close()
		await bam("Chơi online")
		await bam("Vào chơi")
		await doi(func() -> bool: return m.on and not g.busy)
		dat(int(g.st["xu"]) == 1500 and FileAccess.file_exists(f + ".khac"), "theo ban moi hon tren may chu, cat rieng ban cu: xu %d" % int(g.st["xu"]))
		# ban gui di toi noi ma khong nhan duoc tra loi
		g.st["xu"] = 1600
		g._save()
		var cu: String = m.ban
		await m.day()
		m.ban = cu
		m.chua = true
		g.st["xu"] = 1700
		g._save()
		await cho(1.0)
		await m.day()
		await cho(1.0)
		dat(await m.day() and not m._nghi, "mat tra loi cua may chu: nhan ra ban cua chinh minh")
		# khoa phien hong giua chung: tu lam moi, khong ai phai dang nhap lai
		m._tk = "hong.hong.hong"
		g.st["xu"] = 1750
		g._save()
		await cho(1.0)
		dat(await m.day(), "khoa phien hong: tu lam moi roi gui tiep")
		m._het = 0.0
		m.ws.close()
		await doi(func() -> bool: return not m.song)
		dat(await doi(func() -> bool: return m.song, 15.0), "phien het han dung luc rot mang: van tu noi lai")
		# may chu tat: van choi, van ghi vao may
		m.may = "127.0.0.1:9"
		m.ws.close()
		g.st["xu"] = 1800
		g._save()
		dat(not await m.day() and m.chua and not m._nghi, "khong toi duoc may chu: giu lai de gui sau")
		dat(int(g._doc_luu(f)["xu"]) == 1800, "ban trong may van moi nhat")
		m._no_t = 100.0
		dat(await doi(func() -> bool: return m._da_bao and String(g.notice[0]).contains("Chưa gửi được")), "gui mai khong duoc thi bao nguoi choi")
		m.may = "127.0.0.1"
		await m.day()
		dat(not m._da_bao and String(g.notice[0]).contains("Đã gửi"), "gui lai duoc thi bao yen tam")
		m.may = "http://choi.vidu.vn"
		dat(not m.kin(), "may chu ngoai ma khong co khoa thi khong gui mat khau")
	elif p == "K":                        # chay sau cung: xoa luon tai khoan cua A
		await vao("an" + ma)
		await _tai_khoan("user://online_%s.json" % str(m.toi["id"]).left(8))

func _tai_khoan(f: String) -> void:      # tu doi mat khau, tu xoa tai khoan
	var m = g.mang
	m.on = false
	if m.ws != null:
		m.ws.close()
	g._title()
	await cho(0.3)
	await bam("Chơi online")
	await bam("Đổi mật khẩu, xóa tài khoản")
	var o := func() -> Array: return g.overlay.find_children("*", "LineEdit", true, false).filter(func(x: LineEdit) -> bool: return not x.is_queued_for_deletion())
	var co := func(s: String) -> bool: return g.overlay != null and g.overlay.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return s in l.text)
	dat(o.call().size() == 2 and o.call().all(func(x: LineEdit) -> bool: return x.secret), "bang tai khoan: hai o mat khau che chu")
	await g._shot("tai_khoan")
	o.call()[0].text = "sai mat khau"
	o.call()[1].text = "matkhaumoi9"
	await bam("Đổi mật khẩu")
	dat(await doi(func() -> bool: return co.call("không đúng")), "sai mat khau cu thi bao ro")
	await cho(1.1)
	o.call()[0].text = MK
	await bam("Đổi mật khẩu")
	dat(await doi(func() -> bool: return nut("Vào chơi") != null and nut("Tài khoản khác") != null), "doi xong ve man vao choi")
	var r: Dictionary = await m.rpc_goi("nv", {"chi_ban": true})
	dat(r["ma"] == 200, "doi mat khau xong may nay van vao duoc, khoi go lai")
	await cho(1.1)
	await bam("Đổi mật khẩu, xóa tài khoản")
	o.call()[0].text = "matkhaumoi9"
	await bam("Xóa tài khoản")
	dat(co.call("không lấy lại được") and nut("Xóa thật, mất hết") != null, "bam xoa lan dau chi hoi lai")
	await g._shot("xoa_tai_khoan")
	await bam("Xóa thật, mất hết")
	dat(await doi(func() -> bool: return nut("Tạo tài khoản") != null), "xoa xong ve bang dang nhap")
	dat(not FileAccess.file_exists(f) and m._lai == "" and m.toi.is_empty(), "ban luu online tren may cung xoa")

func phim(k: Key, chu := 0) -> void:
	for d in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.unicode = chu if d else 0
		e.pressed = d
		g.get_viewport().push_input(e, true)
	await cho(0.05)

func chuot(p: Vector2) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = p
	return e

# ---------- Vung Du va pho ban (mangJ): can may chu THU=1 va THU_KHOA = http_key ----------
func qt(d: Dictionary) -> void:
	var h := HTTPRequest.new()
	g.add_child(h)
	h.request(g.mang.goc() + "/v2/rpc/quan_tri?unwrap&http_key=" + OS.get_environment("THU_KHOA"), ["Content-Type: application/json"], HTTPClient.METHOD_POST, JSON.stringify(d))
	await h.request_completed
	h.queue_free()

func danh_may(giay: float, xong: Callable) -> bool:      # may danh: ne vong bao, toi gan quai, danh
	var v = g.mang.vd
	var han := Time.get_ticks_msec() + int(giay * 1000)
	var cu := Vector2.ZERO
	var ket := 0
	while Time.get_ticks_msec() < han and v.trong():
		if xong.call():
			v.san.bot = Vector2.ZERO
			return true
		var s = v.san
		var me: Vector2 = v.toi["p"]
		var di := Vector2.ZERO
		for x in s.hieu.vung:
			if x["kd"] in ["v", "k"] and me.distance_to(x["p"]) < x["r"] + 6.0: di = (me - x["p"]).normalized()
			elif x["kd"] == "t" and absf((me - x["p"]).dot(Vector2.from_angle(x["g"]).orthogonal())) < x["rong"] + 6.0: di = Vector2.from_angle(x["g"]).orthogonal()
			elif x["kd"] == "z": di = (x["an"][0][0] - me).normalized()
		if di == Vector2.ZERO:
			var dich := Vector2.INF
			for k in v.q:
				if v.q[k]["p"].distance_to(me) < dich.distance_to(me): dich = v.q[k]["p"]
			if dich == Vector2.INF and v.pho != null: dich = Vector2(v.pho["cho"][int(v.pho["chang"])][0], v.pho["cho"][int(v.pho["chang"])][1])
			if dich != Vector2.INF:
				if dich.distance_to(me) > 34.0: di = (dich - me).normalized()
				else:
					s.danh(Vector2.ZERO)
					s.bam("chieu")
		ket = ket + 1 if cu.distance_to(me) < 1.0 and di != Vector2.ZERO else 0
		if ket > 3: di = di.rotated(1.6 if int(Time.get_ticks_msec() / 1500) % 2 else -1.6)
		cu = me
		if v.toi["hp"] < v.toi["max"] * 0.5: s.bam("an")
		s.bot = di
		await cho(0.1)
	return xong.call()

# ---------- hai may that choi chung (mangL lap phong, mangM theo): ket ban, nhan ma phong, vao pho ban, rot mang giua tran, chia thuong ----------
func ma_trong(k: String, d: String) -> String:      # tim cau "ma ABCD" ban minh vua nhan
	for c in g.mang.chat.get(k, []):
		if str(c["t"]).begins_with(d):
			return str(c["t"]).trim_prefix(d)
	return ""

func choi_chung(chu: bool, _t: Dictionary) -> void:
	var m = g.mang
	var v = m.vd
	var toi: String = ("Lạc" if chu else "Mỵ") + ma
	var kia: String = ("Mỵ" if chu else "Lạc") + ma
	await tao(("l" if chu else "m") + ma, toi)
	await v.mo()
	await qt({"lam": "ht_thu", "ten": toi, "cap": 30, "do": ["riu5", "rong5", "da5"]})
	for x in (await m.rpc_goi("ht"))["d"]["kho"]:
		await m.rpc_goi("ht", {"lam": "mac", "u": x["u"]})
		await cho(0.15)
	g._close_overlay()
	await toi_pho(1050.0 if chu else 1110.0)
	dat(await doi(func() -> bool: return m.pho.ng.values().any(func(b: Dictionary) -> bool: return b["ten"] == kia), 40.0), "gap nhau o pho")
	var id: String = m.pho.ng.values().filter(func(b: Dictionary) -> bool: return b["ten"] == kia)[0]["id"]
	m.bang.mo_chat("ban")
	if chu:
		go("Tên", kia)
		m.bang._o.text = kia
		await bam("Mời")
	else:
		await bam("Nhận lời")
	dat(await doi(func() -> bool: return m.tinh(id) == 0, 20.0), "thanh ban")
	await cho(0.3)
	await g._shot("c_ban" + str(int(chu)))
	m.mo_rieng(id, kia)
	await doi(func() -> bool: return m.kenh.has(id))
	await v.mo("pho")
	await doi(func() -> bool: return nut("Lập phòng") != null)
	if chu:
		await bam("Lập phòng")
		dat(await doi(func() -> bool: return v.trong() and v.ma_phong.length() == 4, 15.0), "lap phong " + v.ma_phong)
		m.noi_cau(id, "mã " + v.ma_phong, func(l: String) -> void: dat(l == "", "gui ma phong cho ban ngay trong pho ban " + l))
	else:
		dat(await doi(func() -> bool: return ma_trong(id, "mã ") != "", 25.0), "nhan ma phong: " + ma_trong(id, "mã "))
		go("mã", ma_trong(id, "mã "))
		await bam("Vào phòng")
		dat(await doi(func() -> bool: return v.trong(), 15.0), "vao phong ban %s" % (v._bao.text if is_instance_valid(v._bao) else ""))
	dat(await doi(func() -> bool: return v.ng.size() == 1, 25.0), "thay ban trong phong")
	await g._shot("c_vao" + str(int(chu)))
	dat(await danh_may(75.0, func() -> bool: return v.q.values().any(func(a: Dictionary) -> bool: return a["bo"])), "cung don quai, boss ra")
	await danh_may(6.0, func() -> bool: return false)
	await g._shot("c_boss" + str(int(chu)))
	if not chu:
		m.ws.close()
		await doi(func() -> bool: return not m.song)
		await g._shot("c_rot")
		dat(await doi(func() -> bool: return m.song and v.ma != "" and v.trong(), 20.0), "rot mang giua tran: tu ve dung phong %s" % v.ma_phong)
		dat(v.ng.size() == 1, "van thay ban trong phong")
	dat(await danh_may(75.0, func() -> bool: return v.pho != null and int(v.pho["chang"]) >= 1), "ha boss dau cung nhau")
	await cho(0.4)
	await g._shot("c_chang2" + str(int(chu)))
	dat(not v.minh.get("tui", []).is_empty(), "co ruong rieng: %s" % [v.minh.get("tui", []).map(func(x: Dictionary) -> String: return x["id"])])
	if chu:
		await cho(3.0)
		v.thoat()                   # chu phong tat ngang ve phong cho
		await cho(1.0)
	else:
		dat(await doi(func() -> bool: return v.ng.is_empty(), 25.0), "ban roi phong thi than bien mat")
		dat(v.trong(), "con mot minh van choi tiep")
		var c := Vector2(v.san.ban["start"][0], v.san.ban["start"][1])
		v.san.bot = Vector2.ZERO
		for i in 400:               # ve cong
			if not v.trong(): break
			var d: Vector2 = c - v.toi["p"]
			v.san.bot = d.normalized() if d.length() > 30.0 else Vector2.ZERO
			if d.length() <= 30.0 and i % 15 == 0: v.san.bam("ve")
			await cho(0.1)
		dat(await doi(func() -> bool: return not v.trong(), 5.0) and nut("Hành trang") != null, "ve pho, thay bang tong ket")
		await g._shot("c_ket")
	await cho(0.5)

# ---------- to doi (mangP to truong, mangQ nguoi duoc moi): cham vao nguoi trong pho de moi, the moi, vao cung mot nut, map PK khong danh trung nhau ----------
func ve_cong(giay := 40.0) -> void:
	var v = g.mang.vd
	var han := Time.get_ticks_msec() + int(giay * 1000)
	var i := 0
	while v.trong() and Time.get_ticks_msec() < han:
		var d: Vector2 = Vector2(v.san.ban["start"][0], v.san.ban["start"][1]) - v.toi["p"]
		v.san.bot = d.normalized() if d.length() > 30.0 else Vector2.ZERO
		if d.length() <= 30.0 and i % 15 == 0:
			v.san.bam("ve")
		i += 1
		await cho(0.1)

func to_doi(chu: bool) -> void:
	var m = g.mang
	var v = m.vd
	var toi: String = ("Âu" if chu else "Lân") + ma
	var kia: String = ("Lân" if chu else "Âu") + ma
	await tao(("p" if chu else "q") + ma, toi)
	await v.mo()
	await qt({"lam": "ht_thu", "ten": toi, "cap": 40, "do": ["riu5", "rong5", "da5"]})
	for x in (await m.rpc_goi("ht"))["d"]["kho"]:
		await m.rpc_goi("ht", {"lam": "mac", "u": x["u"]})
		await cho(0.15)
	g._close_overlay()
	await toi_pho(1050.0 if chu else 1110.0)
	var thay := func() -> Array: return m.pho.ng.values().filter(func(b: Dictionary) -> bool: return b["ten"] == kia)
	dat(await doi(func() -> bool: return not thay.call().is_empty(), 40.0), "gap nhau o pho")
	var id: String = thay.call()[0]["id"]
	await cho(1.0)
	if chu:
		m.bang.mo_chat("to")
		await cho(0.8)
		await g._shot("t_trong")
		m.bang.mo_the(id, kia)
		await bam("Mời vào tổ")
		await cho(0.6)
		await g._shot("t_the")
		dat(await doi(func() -> bool: return m.to.to != null and m.to.to["ds"].size() == 2, 25.0), "ban nhan loi, to hai nguoi")
	else:
		dat(await doi(func() -> bool: return m.to._hop.is_visible_in_tree(), 25.0), "the moi hien len: " + m.to._chu.text)
		await cho(0.3)
		await g._shot("t_moi")
		g._open_bag()
		await cho(0.1)
		dat(not m.to._hop.is_visible_in_tree(), "dang mo tui thi the moi nhuong cho")
		g._close_overlay()
		await cho(0.1)
		await bam("Vào tổ")
		dat(await doi(func() -> bool: return m.to.to != null and m.to.to["ds"].size() == 2), "vao to")
	m.bang.mo_chat("to")
	await cho(1.0)
	await g._shot("t_to" + str(int(chu)))
	g._close_overlay()
	await cho(1.5 if chu else 0.3)
	await g._shot("t_pho" + str(int(chu)))
	if chu:
		await cho(1.5)
		await v.mo("pho")
		await bam("Lập phòng")
	else:
		dat(await doi(func() -> bool: return m.to._hop.is_visible_in_tree(), 30.0), "ban vao pho ban, hien the: " + m.to._chu.text)
		await cho(0.8)
		await g._shot("t_cung")
		await v.mo("pho")
		await cho(0.5)
		await g._shot("t_bang")
		g._close_overlay()
		await cho(0.1)
		await bam("Vào cùng")
	dat(await doi(func() -> bool: return v.trong() and v.ng.size() == 1, 30.0), "cung mot phong, khong go ma: " + v.ma_phong)
	dat(v.ng.values().all(v.dong_doi), "nhan ra dong doi")
	await danh_may(9.0, func() -> bool: return false)
	await g._shot("t_danh" + str(int(chu)))
	if chu:                        # chay ra xa cho ban thay mui ten
		await cho(4.0)
	else:
		for i in 28:
			v.san.bot = (Vector2(v.san.ban["start"][0], v.san.ban["start"][1]) - v.toi["p"]).normalized()
			await cho(0.1)
		await g._shot("t_xa")
	await ve_cong()
	dat(await doi(func() -> bool: return not v.trong(), 5.0), "ve pho")
	g._close_overlay()
	# map PK: vao cung kenh, dung sat nhau chem
	if chu:
		await cho(2.5)
		await v.mo("vung")
		await v.vao(5)
	else:
		await bam("Vào cùng")
	dat(await doi(func() -> bool: return v.trong() and v.ng.values().any(func(a: Dictionary) -> bool: return a["ten"] == kia), 30.0), "cung kenh o map PK")
	await cho(1.0)
	var c := Vector2(v.san.ban["start"][0], v.san.ban["start"][1])
	var dich := c
	for i in 40:
		dich = c + Vector2.from_angle(i * 0.5) * (v.lanh + 26.0)
		if not v.san.chan(dich) and not v.san.chan(c.lerp(dich, 0.5)):
			break
	var don := 0
	for i in 110:
		if not v.trong(): break
		var d: Vector2 = dich - v.toi["p"]
		v.san.bot = d.normalized() if d.length() > 8.0 else Vector2.ZERO
		if d.length() <= 12.0:
			v.san.danh(Vector2.from_angle(i * 0.7))
			v.san.bam("chieu")
			don += 1
		if i == 90: await g._shot("t_pk" + str(int(chu)))
		await cho(0.1)
	dat(don > 20 and v.trong(), "chem canh nhau %d nhip o map PK, van dung: %d/%d mau" % [don, int(v.toi["hp"]), int(v.toi["max"])])
	await ve_cong()
	dat(await doi(func() -> bool: return not v.trong(), 5.0) and v.ht != {}, "ve pho sau map PK")
	g._close_overlay()
	await cho(1.0)
	m.bang.mo_chat("to")
	if chu:
		dat(await doi(func() -> bool: return m.to.to == null or m.to.to["ds"].size() == 1, 60.0), "ban roi to thi bang tu doi")
	else:
		await cho(6.0)
		await bam("Rời tổ")
		dat(await doi(func() -> bool: return m.to.to == null), "roi to")
		await cho(2.0)
	await cho(1.0)

# ---------- tim ban danh (mangR, mangS): hai nguoi la bam Tim ban, may chu ghep vao mot phong ----------
func tim_ban(dau: bool) -> void:
	var m = g.mang
	var v = m.vd
	var toi: String = ("Rồng" if dau else "Sáo") + ma
	await tao(("r" if dau else "s") + ma, toi)
	await v.mo()
	await qt({"lam": "ht_thu", "ten": toi, "cap": 40, "do": ["riu5", "rong5", "da5"]})
	g._close_overlay()
	await toi_pho(1050.0 if dau else 1300.0)
	await cho(1.0)
	if not dau:
		await cho(6.0)
	await v.mo("pho")
	await cho(0.8)
	await g._shot("m_bang" + str(int(dau)))
	await bam("Tìm bạn")
	dat(await doi(func() -> bool: return m.to._hop.is_visible_in_tree() and m.to._chu.text.begins_with("Đang tìm")), "the cho: " + m.to._chu.text)
	await cho(1.0)
	await g._shot("m_cho" + str(int(dau)))
	if dau:                        # bo roi tim lai
		await bam("Thôi")
		dat(m.to.tim.is_empty(), "bam Thoi thi thoi tim")
		await cho(0.5)
		dat(not m.to._hop.visible, "the bien mat")
		await v.mo("pho")
		await bam("Tìm bạn")
		m.bang.mo_chat("tg")       # vua cho vua mo bang khac
	dat(await doi(func() -> bool: return m.to.tim.get("n", 0) == 2, 25.0), "thay co hai nguoi dang tim")
	var t0 := Time.get_ticks_msec()
	dat(await doi(func() -> bool: return v.trong(), 45.0), "tu vao phong %s sau %d giay" % [v.ma_phong, (Time.get_ticks_msec() - t0) / 1000])
	dat(await doi(func() -> bool: return v.ng.size() == 1, 12.0), "hai nguoi la cung mot phong")
	dat(m.to.tim.is_empty(), "vao roi thi thoi tim")
	await danh_may(12.0, func() -> bool: return false)
	dat(await doi(func() -> bool: return v.ng.values().any(func(a: Dictionary) -> bool: return "(máy)" in a["ten"]), 6.0), "tro thu may vao cho du ba")
	await g._shot("m_vao" + str(int(dau)))
	await ve_cong()
	await cho(1.0)
	await g._shot("m_ket" + str(int(dau)))
	await v.mo("vung")
	await cho(0.8)
	await g._shot("m_viec" + str(int(dau)))
	if dau:      # bang tong ket dai nhat: bon nguoi, nhieu do
		var it := {"id": "kiem3", "d": 0}
		var ng4: Array = []
		for i in 4:
			ng4.append({"ten": m.toi["ten"] if i == 1 else "Đồng Đội Dài %d" % i, "st": 9000.0 - i * 1500.0, "ha": 20 - i})
		v._ket({"ly": "xong", "c0": 40, "c1": 40, "xu": 2404, "exp": 14689, "giay": 394, "ha": 32, "thua": 3, "duoc": [it, it, it, it, it, it, it, it, it, it, it, it], "cong": ng4, "viec": v.ht["viec"]["ds"]})
		await cho(0.6)
		await g._shot("m_dai1")

func nhiem_vu() -> void:           # nhan vat online lam nhiem vu cot truyen: may tu chay, tu danh, ban luu theo len may chu
	var m = g.mang
	await tao("n" + ma, "Nàng" + ma, "Cốt truyện")
	var s0 := int(g.st["stage"])
	g.auto = true
	g.bot = true
	Engine.time_scale = 6.0
	for id in ["ba", "suoi", "manh", "ba", ">rung", "gia", ">dong", "chai", "coc", "cua"]:
		var truoc := JSON.stringify(g.st)
		for i in 4:
			if JSON.stringify(g.st) == truoc:
				await g._go(id)
		print("  sau %s: giai doan %d, theo %s" % [id, int(g.st["stage"]), g.st["party"]])
	Engine.time_scale = 1.0
	dat(int(g.st["stage"]) > s0, "lam nhiem vu khi online: giai doan %d len %d" % [s0, int(g.st["stage"])])
	g.auto = false
	g.bot = false
	g._save()
	await m.day_het(8.0)            # may tu gui moi giay mot lan: cho den khi het no
	dat(not m.chua, "tien do nhiem vu len may chu")
	var x: int = int(g.st["stage"])
	var r: Dictionary = await m.rpc_goi("xem", {"id": m.toi["id"]})
	dat(r["ma"] == 200 and int(r["d"]["stage"]) == x, "nguoi khac xem the thay dung giai doan %d" % x)

func _mo_dun() -> String:      # ban da xuat khong co thu muc may_chu canh ben: chi bang THU_MO_DUN
	var d := OS.get_environment("THU_MO_DUN")
	return d if d != "" else "res://../may_chu/mo_dun"

func vung_du() -> void:
	var m = g.mang
	var v = m.vd
	await tao("j" + ma, "Giàng" + ma)
	dat(m.on, "vao online")
	var do: Array = []
	for o in ["vu", "ao", "bua", "nhan", "nhan"]:
		do.append(g.DO.goc.keys().filter(func(k: String) -> bool: return g.DO.goc[k]["cap"] == 5 and g.DO.goc[k]["o"] == o)[0])
	await v.mo()
	await qt({"lam": "ht_thu", "ten": "Giàng" + ma, "cap": 50, "xu": 9000000, "do": do})
	for x in (await m.rpc_goi("ht"))["d"]["kho"]:
		await m.rpc_goi("ht", {"lam": "mac", "u": x["u"]})
		await cho(0.15)
	for t in ["vung", "pho", "do", "tl", "xh", "luat"]:
		await v.mo(t)
		if t == "do":
			for x in v.ht["mac"].values():
				if x != null and g.DO.all[x["id"]]["cap"] == 5: v._chon = x["u"]
			for i in 14:
				await v._lam({"lam": "dap", "u": v._chon, "tay": 0, "giu": false})
				await cho(0.13)
			dat(v.ht["mac"].values().any(func(x) -> bool: return x != null and int(x["d"]) >= 3), "dap do online: len duoc +3 tro len")
		await cho(0.9)
		await g._shot("vd_" + t)
	await v.mo("pho")
	await cho(0.2)
	await bam("Lập phòng")
	dat(await doi(func() -> bool: return v.trong() and v.pho != null, 15.0), "lap phong, vao pho ban, ma " + v.ma_phong)
	await cho(1.0)
	await g._shot("vd_pb_vao")
	dat(await danh_may(60.0, func() -> bool: return v.q.values().any(func(a: Dictionary) -> bool: return a["bo"])), "don het chang mot, boss hien ra")
	await g._shot("vd_pb_boss")
	dat(await danh_may(60.0, func() -> bool: return v.pho != null and int(v.pho["chang"]) >= 1), "ha boss dau, sang chang hai")
	await g._shot("vd_pb_chang2")
	v.san.bot = Vector2.ZERO
	# xem tung boss: nhoi su kien gia, khong qua may chu
	v.ma = ""
	var f: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(_mo_dun() + "/pho_ban.json"))
	var hinh := [["v", 0, 0, 44, 1.0], ["o", 0, 0, 40, 92, 1.0], ["t", 0, 0, 0.5, 170, 17, 1.0], ["k", 0, 0, 80, 2.6, 1.15, 1.0], ["z", 0, 0, 200, [[90, 20, 34], [-80, 40, 34]], 1.0], ["p", 0, 0, 30, 5.0]]
	var n := 0
	var s = v.san
	var bang: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(_mo_dun() + "/vung_du.json"))["vung"]
	var so := -1
	for pb in f["ds"]:
		so += 1
		s.ban = g.maps[pb["map"]]
		if not g.grounds.has(pb["map"]):
			g.grounds[pb["map"]] = ImageTexture.create_from_image(g.art.image("map_" + pb["map"]))
		s.nen = g.grounds[pb["map"]]
		v.toi["p"] = Vector2(bang["pho%d" % so]["cho"][0][0] - 60, bang["pho%d" % so]["cho"][0][1] + 10)
		for b in pb["boss"]:
			v.q.clear()
			s.hieu.vung.clear()
			s.hieu.chay.clear()
			var c: Vector2 = v.toi["p"] + Vector2(70, -10)
			v.q[1] = v._quai({"i": 1, "k": b["hinh"], "c": pb["cap"], "x": c.x, "y": c.y, "hp": 700, "max": 1000, "b": 2, "he": b["he"], "bo": {"ten": b["ten"], "h": b["hinh"], "to": b["to"], "bong": b.get("bong", false)}})
			s.hieu.them(["f", 1.0, b["chieu"][0][1]])
			s.hieu.them(["y", 1.0, ["khien", "ho", "hoi", "doi", "hut"][n % 5], 4.0])
			for k in 2:
				var e: Array = hinh[(n + k * 2) % 6].duplicate(true)
				e[1] = c.x + k * 30
				e[2] = c.y + k * 20
				if str(e[0]) == "z":
					for q in e[4]:
						q[0] += c.x
						q[1] += c.y
				s.hieu.them(e)
			await cho(0.75)
			await g._shot("boss_%02d" % (n + 1))
			await cho(0.4)
			if n % 6 == 0: await g._shot("no_%02d" % (n + 1))
			n += 1
	dat(n == 30, "xem du 30 boss")
	v.thoat()
	await cho(0.5)
