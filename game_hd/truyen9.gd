extends RefCounted
# Loi thoai va dien bien chuong 9: Tien va Than, cung ba ket thuc. g = main.gd.
# Buoc: 47 Ma To, 48 Na Tra, 49 Ngo Khong, 50 Tay Vuong Mau, 51 La Dong Tan, 52 Lao Do, 53 da xong.

const NGUOI := ["mato", "natra", "ngokhong", "vuongmau", "dongtan", "khuongtn", "tramhuong", "thietquai", "laodo"]
const BO := 372.0                # mep nuoc Ben Den
const LOI := [428.0, 515.0, 600.0, 681.0, 767.0, 850.0]      # cac loi nuoc giua da ngam, cho may tu choi
const LAO := {"kind": "laodo", "mid": Vector2(440, 345), "ra": Vector2(440, 332)}
const DU := 100                  # bao nhieu chuyen da ke thi mo duoc ket thu ba
var g

func chay(id: String) -> void:
	match id:
		"mato": await _ma_to()
		"natra": await _na_tra()
		"ngokhong": await _ngo_khong()
		"vuongmau": await _vuong_mau()
		"dongtan": await _dong_tan()
		"khuongtn": await _tu_nha()
		"tramhuong": await _tram_huong()
		"thietquai": await _thiet_quai()
		"laodo":
			if int(g.st["stage"]) >= 53:
				await _ke_lai()
			else:
				await _tran_cuoi()

# so chuyen da ke xong: moi ban, moi boss da nghe ket, moi bi mat
func dem_chuyen() -> int:
	var n: int = g.st["party"].size() + g.st["call"].size() + g.st["bimat"].size()
	for s in g.pl.BOSS:
		n += int(int(g.st["stage"]) >= s)
	return n

func _gio(h: float) -> void:
	if g.troi.on:
		g.troi.set_hour(h)

func _ma_to() -> void:
	_gio(22.0)
	await g.say("", "Hết đất. Trước mặt là biển, sóng cao hơn nóc nhà. Trên bãi, một cô gái ngồi nhắm mắt, tay giữ ngọn đèn, áo khô ráo giữa trời mưa.")
	await g.noi("MẸ CÔ GÁI", "Mặc Nương! Dậy đi con! Sao lại ngủ ngoài bão thế này!")
	if await g.choose(["Bác ơi, đừng lay chị ấy.", "Để cháu gọi chị ấy dậy cho."]) == 1:
		await g.noi("MA TỔ", "(mắt vẫn nhắm) Đừng. Ta đang ở ngoài khơi, một tay kéo thuyền anh, miệng ngậm dây thuyền cha. Lay một cái là lạc mất một người.")
		return
	await g.noi("MA TỔ", "(mắt vẫn nhắm) Cảm ơn cậu. Ta đang ở ngoài kia, một tay kéo thuyền anh, miệng ngậm dây thuyền cha.")
	await g.say("KHÔI", "Chị vừa ngủ vừa đi cứu người ạ?")
	await g.say("MA TỔ", "Hồn đi, người ở lại. Mà đèn trên bến thì cần một người cầm. Ta không cầm được cả hai đầu.")
	await g.say("KHÔI", "Cháu cầm cho.")
	await g.noi("MA TỔ", "Thuyền không nhìn thấy bến, chỉ nhìn thấy đèn. Cậu đứng đâu, họ chèo tới đó. Nhớ là dưới nước có đá.", "Cậu cầm đèn giúp ta. Cậu đứng đâu, thuyền chèo tới đó. Dưới nước có đá.")
	await g.noi("", "Chạy dọc BỜ CÁT: thuyền ngoài khơi chèo theo ánh đèn của Khôi. Dẫn thuyền lọt giữa các vòng đá ngầm. Lúc thuyền đang luồn đá thì đứng yên một chỗ, chạy là thuyền chạy theo. Bị đánh trúng thì đèn tắt một nhịp. Đưa đủ bốn thuyền về, mất ba thuyền là thua.")
	g._hide("mato")
	g.arena.hero["pos"] = Vector2(600, 398)
	var won: bool = await g.fight([["magio"]], {"kind": "denben", "mid": Vector2(640, 330), "da": g._diem("da"), "bo": BO, "loi": LOI})
	g.enter(g.room, g.spot("mato") + Vector2(-30, 8))
	if not won:
		return
	await g._dim()
	await g.say("", "Bốn chiếc thuyền nằm nghiêng trên cát. Cô gái mở mắt. Tóc cô ướt đẫm, như vừa lặn dưới biển lên.")
	await g.say("MẸ CÔ GÁI", "Mẹ… mẹ cứ tưởng con ngủ.")
	await g.noi("MA TỔ", "Con ngủ thật mà. (quay sang Khôi) Người đi biển không sợ sóng. Họ sợ ngoảnh lại mà trên bờ tối om.")
	await g.say("KHÔI", "Bà cháu cũng hay để đèn. Cháu đi mấy tháng rồi, chắc bà vẫn để.")
	await g.noi("MA TỔ", "Mười tám năm trước, cũng đêm bão, có một bà ôm cái bọc phát sáng xin đi nhờ thuyền. Bà ấy dặn: sau này nó có hỏi đường thì cô soi cho nó về.", "Mười tám năm trước có một bà ôm cái bọc phát sáng đi qua đây. Bà dặn ta: sau này nó hỏi đường thì soi cho nó về.")
	await g.noi("MA TỔ", "Ta soi đây. Đường về phải đi vòng qua cõi tiên, dài đấy. Đầm Sen ở phía đông có một thằng bé cũng đang tìm chỗ về.")
	await g._next("mato", 48)

func _na_tra() -> void:
	await g.say("", "Giữa đầm có một cái bàn thờ bằng lá sen. Phía trên, một cậu bé trong suốt ngồi vắt vẻo trên không, chân đung đưa.")
	await g.noi("NA TRA", "Xương thịt ta trả lại cha mẹ rồi. Không nợ ai nữa.")
	await g.say("KHÔI", "Thế sao cậu còn ở đây?")
	await g.noi("NA TRA", "…Vì chưa ai đóng cho ta cái thân khác.")
	await g.say("NA TRA", "Ta đánh chết con Long Vương, nước dâng ngập cả thành. Cha quỳ ngoài sân xin lỗi thay ta. Ta bảo: của ai làm nấy chịu. Rồi ta trả hết.")
	if await g.choose(["Vậy mình đóng cho cậu một cái thân.", "Hay cậu về xin lỗi cha đi."]) == 1:
		await g.noi("NA TRA", "Xin lỗi thì được. Nhưng lấy miệng đâu mà nói?")
		return
	await g.say("NA TRA", "Bằng gì?")
	await g.say("KHÔI", "(nhìn quanh) …Ở đây chỉ có sen.")
	await g.noi("NA TRA", "Sen mọc từ bùn mà không hôi mùi bùn. Được. Ngó làm xương, lá làm áo, hoa làm mặt. Lấy đúng thứ tự, không ta đi giật lùi bây giờ.", "Sen à? Được. Ngó làm xương, lá làm áo, hoa làm mặt. Lấy đúng thứ tự nhé.")
	await g.noi("", "Bàn thờ cần gì thì hái đúng thứ ấy: chỗ có VÒNG XANH. Hái rồi đem về ngay, để lâu là héo. Long Vương đẩy tường sóng tới: đứng vào KHE HỞ. Đủ sáu phần là xong, hỏng bốn cành là thua.")
	g._hide("natra")
	var won: bool = await g.fight([["cuatuong"]], {"kind": "thansen", "mid": g.spot("natra"), "sen": g._diem("sen")})
	g.enter(g.room, g.spot("natra") + Vector2(-32, 12))
	if not won:
		return
	await g._dim()
	await g.say("", "Bông sen cuối khép lại rồi mở ra. Cậu bé đứng giữa đầm, chân chạm nước, có tiếng nước thật.")
	await g.noi("NA TRA", "Nặng nhỉ. Ta quên mất có thân thì nặng thế này. (nhảy thử hai cái) Thích thật.")
	await g.say("KHÔI", "Cậu không phải người bằng xương bằng thịt nữa, cậu có buồn không?")
	await g.noi("NA TRA", "Ta là ta từ lúc ta bảo thế. Còn xương hay ngó sen thì khác gì. Sao, ngươi cũng làm bằng thứ gì khác à?")
	if g.st["nghe"].has("tin_giau"):
		await g.noi("KHÔI", "…Ừ. Chắc là đá.")
	else:
		await g.noi("KHÔI", "Ừ. Mình là đá.")
	await g.noi("NA TRA", "Đá thì tốt chứ sao, không héo. Đi! Phía đông có con khỉ cũng chui từ đá ra. Nó đang bị núi đè, mà mồm vẫn to lắm.", "Đá thì không héo, tốt. Đi! Phía đông có con khỉ cũng chui từ đá ra, đang bị núi đè.")
	await g._next("natra", 49)

func _ngo_khong() -> void:
	await g.say("", "Năm ngọn núi dựng thành năm ngón tay. Dưới gốc, từ một khe đá thò ra cái đầu khỉ, trên tóc mọc cả rêu.")
	await g.noi("TÔN NGỘ KHÔNG", "Lão Tôn lộn một cái là mười vạn tám nghìn dặm!")
	await g.say("KHÔI", "Thế sao giờ ông nằm đây?")
	await g.noi("TÔN NGỘ KHÔNG", "…Lộn chưa ra khỏi bàn tay người ta.")
	if await g.choose(["Ông kể đi. Cháu ngồi nghe hết.", "Mười vạn dặm mà thua một bàn tay ạ?"]) == 1:
		await g.noi("TÔN NGỘ KHÔNG", "(ném hạt đào trúng trán Khôi) Cười! Ai cũng cười đến đoạn đấy rồi bỏ đi. Đi đi!")
		return
	await g.say("TÔN NGỘ KHÔNG", "Nghe hết à? Năm trăm năm nay chưa đứa nào nghe hết. Đứa thì chỉ thích đoạn náo thiên cung, đứa thì chỉ thích đoạn lão bị đè.")
	await g.noi("TÔN NGỘ KHÔNG", "Lão bay tới tận cùng trời, thấy năm cây cột. Lão đứng cột nào, theo thứ tự nào, lão nhớ rõ. Ngươi đi lại y như thế, lão mới tin là ngươi nghe.", "Lão từng đứng trước năm cây cột này. Nhìn lão chỉ rồi đi lại đúng thứ tự, lão mới tin là ngươi nghe.")
	await g.noi("", "Năm NGÓN TAY sẽ sáng lần lượt. Nhớ thứ tự, rồi đứng vào từng ngón một nhịp. Ba vòng, mỗi vòng dài thêm một ngón. Nhầm thì khỉ lông nhảy ra đánh; nhầm bốn lần là thua.")
	g._hide("ngokhong")
	g.arena.hero["pos"] = Vector2(620, 400)
	var won: bool = await g.fight([["khilong"]], {"kind": "namngon", "mid": Vector2(620, 366), "ngon": g._diem("ngon")})
	g.enter(g.room, g.spot("ngokhong") + Vector2(0, 36))
	if not won:
		return
	await g.noi("TÔN NGỘ KHÔNG", "(im một lúc lâu, lần đầu tiên) …Đoạn cuối là lão khóc. Lão chưa kể cho ai đoạn đó.")
	await g.say("KHÔI", "Cháu không kể cho ai đâu.")
	await g.noi("TÔN NGỘ KHÔNG", "Kể đi! Kể cho hết! Giấu đoạn mình thua thì chuyện còn gì là chuyện.")
	await g._dim()
	await g.say("", "Khôi trèo lên gỡ lá bùa vàng. Núi nứt một đường. Con khỉ vươn vai, xương kêu răng rắc như pháo.")
	await g.noi("TÔN NGỘ KHÔNG", "Ngươi cũng chui từ đá ra chứ gì? Lão ngửi là biết. Đá mà ngồi im thì là hòn đá. Đá mà nhảy được thì là lão Tôn. Tự chọn đi!", "Ngươi cũng từ đá ra, lão ngửi là biết. Đá ngồi im là hòn đá, đá nhảy được là lão Tôn. Tự chọn đi!")
	await g.noi("TÔN NGỘ KHÔNG", "Phía đông là Vườn Đào. Lão từng ăn trộm sạch ở đấy, nên… ngươi vào trước, lão đi sau.")
	await g._next("ngokhong", 50)

func _vuong_mau() -> void:
	await g.say("", "Vườn đào nghìn năm. Gió thổi mà cánh hoa không chịu rơi. Một bà áo vàng ngồi trước cái bàn đá, trên bàn có đúng một quả đào.")
	await g.noi("TÂY VƯƠNG MẪU", "Ta biết cậu là gì. Bà lão dưới núi không nói, nhưng cả trời này đều biết.")
	await g.say("KHÔI", "Cháu cũng biết rồi ạ. Cháu là mảnh thứ mười.")
	await g.noi("TÂY VƯƠNG MẪU", "Ăn quả này, mảnh thứ mười không bao giờ phải về trời. Cậu sống mãi, làm người, muốn đi đâu thì đi.")
	await g.noi("KHÔI", "Thế còn trời thì sao ạ?")
	await g.noi("TÂY VƯƠNG MẪU", "Ta chỉ hỏi cậu muốn gì.")
	await g.say("", "Trên đời này, đây là người đầu tiên hỏi Khôi câu ấy.")
	var c: int = await g.choose(["Cháu muốn. Nhưng cháu chưa ăn đâu.", "Quả này cho bà cháu được không ạ?", "Cháu muốn ở với bà. Chỉ thế thôi."])
	g.st["nghe"].append(["dao_muon", "dao_ba", "dao_o"][c])
	match c:
		0: await g.noi("TÂY VƯƠNG MẪU", "Nói được là mình muốn, mà vẫn đặt xuống được. Trên trời này ít ai làm nổi hai việc ấy cùng lúc.")
		1: await g.noi("TÂY VƯƠNG MẪU", "(khẽ cười) Bà ấy từng ngồi đúng chỗ cậu đang ngồi. Bà ấy cũng xin cho người khác, không xin cho mình.")
		2: await g.noi("TÂY VƯƠNG MẪU", "Chỉ thế thôi. Người ta hay nói “chỉ thế thôi” trước những thứ khó nhất.")
	await g.noi("TÂY VƯƠNG MẪU", "Quả đào ta để đấy. Muốn thử sống một đời trước đã thì vào cái quán bên kia, có ông đang nấu kê.", "Muốn thử sống một đời trước đã thì vào cái quán bên kia, có ông đang nấu kê.")
	g._stage(51)

func _dong_tan() -> void:
	if int(g.st["stage"]) < 51:
		await g.noi("LÃ ĐỘNG TÂN", "Kê mới bắc lên. Có người đang đợi cậu ở bàn đá đằng kia, sang đó trước đi.")
		return
	_gio(17.0)
	await g.say("", "Cái quán lá bên vườn đào. Một ông đeo kiếm ngồi quạt bếp. Nồi kê mới vừa sôi.")
	await g.noi("LÃ ĐỘNG TÂN", "Còn lâu mới chín. Ngủ một giấc đi, gối đây.")
	if await g.choose(["Cháu ngủ một lát thôi nhé.", "Cháu không buồn ngủ."]) == 1:
		await g.noi("LÃ ĐỘNG TÂN", "Ừ. Ai cũng bảo thế, rồi lại hỏi kê chín chưa.")
		return
	await g._dim()
	await g.noi("", "Khôi tỉnh dậy ở Đỉnh Mù. Trời lành, không có vết nứt nào. Không ai cần mảnh trời nào cả.")
	await g.noi("", "Mỗi đốm sáng là một KÝ ỨC trong đời: chạy tới trước khi nó tắt, đủ tám đốm. Càng về sau càng già, bước càng chậm. Đừng để BÓNG CHIỀU chạm vào. Quên ba đoạn đời là tỉnh giấc sớm.")
	g._hide("dongtan")
	g.arena.hero["pos"] = Vector2(700, 400)
	var won: bool = await g.fight([["dodang"]], {"kind": "mongke", "mid": Vector2(700, 400)})
	g.enter(g.room, g.spot("dongtan") + Vector2(-32, 12))
	if not won:
		await g.noi("LÃ ĐỘNG TÂN", "Tỉnh giữa chừng rồi. Nằm xuống ngủ tiếp đi, kê vẫn chưa chín.")
		return
	await g._dim()
	await g.say("", "Khôi mở mắt. Tám mươi năm. Nồi kê còn chưa cạn nước.")
	await g.noi("KHÔI", "…Cháu muốn đời ấy.")
	await g.noi("LÃ ĐỘNG TÂN", "Ừ. Muốn thì không sai.")
	await g.say("KHÔI", "Trong mơ, lúc cháu tám mươi tuổi, bà vẫn ngồi đó. Vẫn kể nửa chuyện. Cháu già rồi mà bà không già.")
	await g.noi("LÃ ĐỘNG TÂN", "Thế thì cậu biết vì sao cậu tỉnh rồi đấy. Đời mà không ai được đi tiếp thì đẹp đến mấy cũng là giấc mơ.", "Đời mà không ai được đi tiếp thì đẹp mấy cũng là giấc mơ.")
	await g.say("", "Ông mở vung. Dưới đáy nồi, giữa đám hạt kê, có một hạt không chịu nở. Nó sáng.")
	await g.noi("", "Khôi nhặt được Mảnh Sao.")
	await g.noi("KHÔI", "Đủ chín mảnh rồi.")
	await g.noi("MỎ VÀNG", "Đi rồi về! Đi rồi về! Về, về!")
	await g.noi("LÃ ĐỘNG TÂN", "Kê chín thì ta gói theo, cho bà cậu một phần. Đi thôi: bên kia vườn là đường về Đỉnh Mù. Trời ở đấy thấp lắm rồi.")
	await g._next("dongtan", 52)

func _tran_cuoi() -> void:
	_gio(23.0)
	await g.say("", "Trời sà sát mái nhà. Đứng trên bậc thềm giơ tay là chạm. Bên bếp lửa có hai người ngồi đối diện nhau, như đã ngồi thế từ lâu lắm.")
	await g.noi("LÃO DỞ", "Về rồi à. Cơm lam vẫn còn nóng đấy.")
	await g.noi("KHÔI", "Bà quen ông ấy ạ?")
	await g.noi("LÃO DỞ", "Bà ấy với ta là đồng minh mười tám năm. Bà ấy kể nửa chuyện, ta giữ nửa còn lại. Ai cũng vui.")
	await g.noi("BÀ LẢ", "Phải. (không nhìn Khôi) Tôi sợ.")
	await g.noi("KHÔI", "Bà kể nốt đi.")
	await g.noi("BÀ LẢ", "Kể nốt thì mất mày.")
	await g.noi("KHÔI", "Không kể thì cả thiên hạ kẹt lại một ngày. Mẹ Gióng kẹt. Tấm kẹt. Con cóc đứng trước cửa trời mãi mà mưa không xuống.", "Không kể thì cả thiên hạ kẹt lại một ngày. Mẹ Gióng kẹt. Tấm kẹt.")
	if await g.choose(["Cháu đi rồi cháu về. Lần này bà cho cháu nghe hết.", "…Cháu cũng sợ, bà ạ."]) == 1:
		await g.noi("BÀ LẢ", "(nắm lấy tay Khôi, lâu lắm mới nắm) Thế thì hai bà cháu cùng sợ. Sợ mà ngồi cạnh nhau thì đỡ.")
	await g.say("", "Bà nhìn ngọn lửa rất lâu. Lâu đến mức con Mỏ Vàng cũng thôi rỉa cánh.")
	await g.noi("BÀ LẢ", "Ngày xưa… có một cục đá thừa. Người ta vá trời xong thì bỏ nó lại. Bà nhặt nó lên, bọc vào chăn, gọi là Khôi.")
	await g.say("", "Chỗ trời ngay trên mái nhà rung lên một tiếng, như dây đàn lâu ngày không gảy.")
	await g.noi("LÃO DỞ", "(đứng bật dậy) Đừng. Bà hứa với tôi rồi. Kể đến đấy thôi. Đến đấy là đẹp rồi!")
	await g.noi("", "Lão Dở. Đoạn một lão NHẠI: đánh xong thì bước đi, lão sẽ làm lại y hệt vào chỗ vừa đứng. Đoạn hai lão XÓA HỒI KẾT: đứng cạnh từng người bạn để giữ câu cuối, gọi bạn (T) cũng giữ được một câu. Đoạn ba lão nhỏ dần.")
	g._hide("laodo")
	g._hide("ba")
	g.arena.hero["pos"] = Vector2(440, 415)
	var won: bool = await g.fight([["laodo"]], LAO)
	g.enter(g.room, Vector2(400, 340))
	if not won:
		return
	g.kho.them_xu(1000)
	var qua: String = g.kho.gieo_do(9)          # boss manh nhat truyen: cung co do Than Thoai
	if qua != "":
		g.rot.tha(Vector2(g.arena.hero["pos"]), [{"loai": "do", "id": qua, "n": 1}])
	await g._dim()
	await g.say("", "Lão ngồi bệt xuống cạnh bếp, bé bằng đứa trẻ lên năm. Quyển sách trong tay lão mở ra trang cuối. Trang trắng.")
	await g.noi("BÀ LẢ", "Ông ấy vốn là câu người ta nói khi buồn ngủ: “Thôi, mai kể tiếp.” Mai không đến, thành ra ông ấy phải đi giữ mãi.")
	await g.noi("LÃO DỞ", "Trời kia. Cậu có đủ chín mảnh. Mà chín mảnh thì cứ rơi hoài thôi, thiếu cái lõi. Cậu biết cái lõi là gì rồi đấy.")
	await g.say("", "Chín mảnh đá trong gùi cùng ấm lên. Mảnh thứ mười ấm nhất. Nó đang đập, trong ngực Khôi.")
	await _chon_ket()

func _chon_ket() -> void:
	var n := dem_chuyen()
	var du := n >= DU
	if not du:
		await g.noi("THẠCH SANH", "Nếu đủ một trăm chuyện được kể tới nơi thì chắc mỗi người góp một tay cũng đỡ nổi trời. Mới được %d chuyện thôi." % n, "Đủ một trăm chuyện kể xong thì mỗi người góp một tay cũng đỡ nổi trời. Mới được %d." % n)
	var ds: Array = (["Chia cho mọi người. Mỗi người đỡ một tay."] if du else []) + ["Cháu ghép mình vào. Cho trời lành.", "Để đó. Mai kể tiếp."]
	var c: int = await g.choose(ds)
	if ds[c].begins_with("Chia"):
		await _ket_tram(n)
	elif ds[c].begins_with("Cháu"):
		await _ket_da()
	else:
		await _ket_do()

var canh_het := 0.0              # canh ket con chieu toi luc nao (theo g.clock)

func _canh(giay: float, e: Dictionary) -> void:
	g.lop.tren_man("ket_truyen", giay, e)
	canh_het = g.clock + giay

func _xong(k: String) -> void:
	while g.clock < canh_het:            # doi canh ket chieu het, khong de chu chong len nhau
		await g.get_tree().process_frame
	if not g.st["ket"].has(k):
		g.st["ket"].append(k)
	if int(g.st["stage"]) < 53:
		g._stage(53)
	else:
		g._save()

func _ket_tram(n: int) -> void:
	await g.noi("THẠCH SANH", "Một niêu cơm chia mãi vẫn đủ. Trời cũng thế thôi.")
	await g.noi("KHÔI", "Cháu là một phần mười. Nếu một trăm người cùng đỡ thì cháu chỉ cần góp một phần của một phần.")
	await g._dim()
	_canh(9.0, {"loai": "tram", "so": n})
	g.sfx("goi")
	await g.say("", "Từng người đặt tay lên gùi. Con cóc nhảy lên vai Gióng mới với tới. Mạnh Khương Nữ đứng cạnh Bạch Tố Trinh. Con khỉ đòi đặt cả hai tay.")
	await g.noi("", "Chín mảnh bay lên. Trên cao thiếu đúng một chỗ, và một trăm bàn tay che kín chỗ ấy.")
	await g.noi("BÀ LẢ", "(sờ mặt Khôi) Vẫn còn đây. Vẫn ấm.")
	await g.noi("LÃO DỞ", "Còn ta?")
	await g.noi("KHÔI", "Ông ở lại làm chỗ người ta nghỉ giữa chừng. Nghe mệt thì dừng ở chỗ ông, mai kể tiếp. Mai có thật mà.", "Ông ở lại làm chỗ người ta nghỉ giữa chừng. Mai kể tiếp.")
	await g.say("LÃO DỞ", "…Mai có thật à?")
	await g.noi("BÀ LẢ", "Có. Rồi đi ngủ.")
	await _xong("tram")
	await g.noi("", "HẾT CHƯƠNG 9. Kết: TRĂM NGƯỜI GIỮ TRỜI. Trời lành, và nhà vẫn đủ người. Khôi vẫn đi đâu cũng được. Đi rồi về.")

func _ket_da() -> void:
	await g.noi("KHÔI", "Bà kể nốt đi ạ. Cháu nghe.")
	await g.noi("BÀ LẢ", "Ngày xưa có một cục đá thừa. Nó biết đi, biết cười, biết cãi. Nó đi khắp thiên hạ hỏi người ta: rồi sao nữa. Rồi…", "Ngày xưa có một cục đá thừa. Nó đi khắp thiên hạ hỏi người ta: rồi sao nữa. Rồi…")
	await g.noi("BÀ LẢ", "Rồi nó về trời. Mà đêm nào trời quang thì nó cũng nhìn xuống.")
	await g._dim()
	_canh(9.0, {"loai": "da"})
	g.sfx("goi")
	await g.noi("KHÔI", "Cháu đi rồi…")
	await g.noi("MỎ VÀNG", "…về. Đi rồi về.")
	await g.say("", "Trời khép lại không một tiếng động. Trên bậc thềm còn cái gùi rỗng, quai vẫn ấm.")
	await g.noi("", "Từ đấy, tối nào trẻ con Đỉnh Mù cũng kéo tới. Bà Lả chỉ lên một ngôi sao và kể, từ đầu tới hết.")
	await _xong("da")
	await g.noi("", "HẾT CHƯƠNG 9. Kết: ĐÁ VÁ TRỜI. Những chuyến đi từ đây là chuyện bà đang kể cho lũ trẻ nghe. Khôi trong chuyện vẫn đi, vẫn đánh, vẫn hỏi.")

func _ket_do() -> void:
	await g.noi("KHÔI", "Để đó ạ. Cháu buồn ngủ rồi.")
	await g.noi("LÃO DỞ", "(cười, lớn dần trở lại) Thấy chưa. Có gì vội đâu.")
	await g._dim()
	_canh(7.0, {"loai": "do"})
	await g.say("", "Bếp lửa. Mái nhà sàn. Con sáo đậu trên xà. Trời thấp, thấp đến mức khói bếp chạm vào là quay xuống.")
	await g.noi("BÀ LẢ", "Ngày xưa trời thấp, giã gạo chày chạm mây. Thế rồi có một ông… Thôi, đi ngủ.")
	await g.noi("KHÔI", "Rồi sao nữa bà?")
	await g.noi("BÀ LẢ", "Rồi đi ngủ.")
	await _xong("do")
	await g.noi("", "Kết: CHUYỆN CÒN DỞ. Không ai mất gì, và cũng không có ngày mai. Muốn kể lại đoạn kết thì nói chuyện với Lão Dở bên bếp.")

func _ke_lai() -> void:
	var ten := {"tram": "Trăm Người Giữ Trời", "da": "Đá Vá Trời", "do": "Chuyện Còn Dở"}
	await g.noi("LÃO DỞ", "Ta vẫn ngồi đây, chỗ nghỉ giữa chừng. Cậu đã xem %d trong 3 kết: %s." % [g.st["ket"].size(), ", ".join(g.st["ket"].map(func(k: String) -> String: return ten[k]))])
	if await g.choose(["Ông kể lại đoạn kết đi, kể khác đi.", "Cháu chỉ ghé ngồi một lát."]) == 0:
		await _chon_ket()
	else:
		await g.noi("LÃO DỞ", "Ừ, ngồi đi. Chỗ này là để ngồi mà.")

# ---------- ba nguoi tren duong ----------
func _tu_nha() -> void:
	await g.say("", "Một cụ già râu trắng ngồi câu bên hồ. Lưỡi câu thẳng tuột, không mồi, lại treo cách mặt nước ba tấc.")
	await g.noi("KHƯƠNG TỬ NHA", "Tám mươi tuổi rồi, không vội.")
	await g.noi("KHÔI", "Câu thế thì sao được cá ạ?")
	await g.noi("KHƯƠNG TỬ NHA", "Ta có câu cá đâu.")
	if await g.choose(["Cháu ngồi với cụ một lúc nhé.", "Để cháu mắc cho cụ con giun."]) == 1:
		await g.noi("KHƯƠNG TỬ NHA", "(gỡ con giun, thả về đất) Nó cũng có việc của nó.")
		return
	await g.noi("", "Ngồi vào LÁ SEN cạnh ông, BUÔNG TAY đừng làm gì. Vòng XANH loang ra chỉ là gió, cứ ngồi yên. Vòng ĐỎ là cá lớn quẫy thật: bước ra né rồi quay lại. Đứng dậy vô cớ là mất kiên nhẫn.")
	var cho: Vector2 = g.spot("khuongtn") + Vector2(-34, 12)
	g.arena.hero["pos"] = cho + Vector2(-26, 0)
	var won: bool = await g.fight([["cuatuong"]], {"kind": "cauca", "mid": g.spot("khuongtn"), "cho": cho})
	g.enter(g.room, g.spot("khuongtn") + Vector2(-32, 10))
	if not won:
		return
	await g.say("", "Tiếng bánh xe trên đường đất. Một đoàn xe ngựa dừng lại, một người mặc áo vua bước xuống, đi bộ tới, đứng đợi sau lưng cụ già.")
	await g.noi("KHƯƠNG TỬ NHA", "Đấy. Cắn câu rồi đấy.")
	await g.say("KHÔI", "Cụ biết trước là ông ấy sẽ tới ạ?")
	await g.noi("KHƯƠNG TỬ NHA", "Không. Ta chỉ biết nếu ta bỏ về thì ông ấy tới cũng chẳng gặp ai. Bảo vua đợi ta thêm ít lâu, ta đi với cậu trước.", "Không. Ta chỉ biết nếu bỏ về thì ông ấy tới cũng chẳng gặp ai. Ta đi với cậu trước đã.")
	await g._next("khuongtn", 0)

func _tram_huong() -> void:
	await g.say("", "Một anh con trai ngồi mài rìu bên ba trụ đá dán bùa. Lưỡi rìu mòn chỉ còn một nửa, anh vẫn mài.")
	await g.noi("TRẦM HƯƠNG", "Mẹ tôi ở dưới núi này. Mười sáu năm.")
	await g.noi("KHÔI", "Sao anh biết bác vẫn còn đợi?")
	await g.noi("TRẦM HƯƠNG", "Đêm nào kẽ đá cũng có ánh đèn hắt ra. Đèn của mẹ còn cháy.")
	await g.say("KHÔI", "Cháu cũng chỉ có bà. Bà cháu cũng để đèn.")
	if await g.choose(["Mình cùng phá chốt đi anh.", "Anh đợi thêm ba năm cho khỏe đã."]) == 1:
		await g.noi("TRẦM HƯƠNG", "Tôi đợi mười sáu năm rồi. Hết biết đợi rồi.")
		return
	await g.noi("", "Ba CHỐT NÚI có khiên xoay quanh. Vòng tới chỗ KHE HỞ màu xanh mà đánh, đánh vào khiên thì không ăn thua. Thiên binh gỉ canh ở ngoài, dẹp bớt cho rảnh tay.")
	g._hide("tramhuong")
	g.arena.hero["pos"] = Vector2(1000, 590)
	var won: bool = await g.fight([["thienbinh"]], {"kind": "khaison", "mid": Vector2(1000, 575), "chot": g._diem("chot")})
	g.enter(g.room, g.spot("tramhuong") + Vector2(-34, 8))
	if not won:
		return
	await g._dim()
	await g.say("", "Anh vung rìu, chỉ một nhát. Núi mở ra như người ta mở cánh cửa. Bên trong, một người đàn bà tay che ngọn đèn, sợ gió lùa.")
	await g.noi("TRẦM HƯƠNG", "Mẹ, con đến rồi.")
	await g.say("MẸ TRẦM HƯƠNG", "Lớn thế này rồi cơ à. …Sao tay chai thế con?")
	await g.noi("TRẦM HƯƠNG", "(giấu tay ra sau lưng) Dạ, con mài rìu. Cậu này, tôi còn khỏe lắm. Có tảng nào chắn đường cậu thì cứ gọi.")
	await g._next("tramhuong", 0)

func _thiet_quai() -> void:
	_gio(21.0)
	await g.say("", "Bãi đất trống mọc đầy cỏ. Một đốm sáng cứ bay vòng vòng, lẩm bẩm một mình.")
	await g.noi("LÝ THIẾT QUẢI", "Bảy ngày! Ta dặn bảy ngày! Sáu ngày nó đã đốt xác ta rồi!")
	await g.say("KHÔI", "Ai đốt hả ông?")
	await g.say("LÝ THIẾT QUẢI", "Học trò ta. Mẹ nó ốm, nó phải về. Ta không giận. Ta chỉ… không có chỗ mà về.")
	await g.noi("KHÔI", "Đằng kia có ông ăn mày vừa mất đêm qua.")
	await g.noi("LÝ THIẾT QUẢI", "Chân què. Mặt đen. Tóc như tổ quạ. …Xấu quá!")
	if await g.choose(["Chân què vẫn đi được mà ông.", "Vậy đi tìm người nào đẹp hơn."]) == 1:
		await g.noi("LÝ THIẾT QUẢI", "Tìm tới sáng thì ta tan mất. Để ta nghĩ lại đã.")
		return
	await g.noi("", "Hồn yếu lắm, chia làm ba chuyến. Đón ĐỐM HỒN bên trái, đưa sang XÁC NGƯỜI ĂN MÀY bên phải. Quỷ sai đi tuần: đừng để QUẦNG ĐÈN soi trúng. Bị bắt bốn lần là thua. Lăn né thì qua được một nhịp.")
	g._hide("thietquai")
	var o: Vector2 = g.spot("thietquai")
	g.arena.hero["pos"] = o + Vector2(0, 34)
	var canh: Array = g.maps[g.room]["canh"].map(func(x: Array) -> Array: return x.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1])))
	var won: bool = await g.fight([["dodang"]], {"kind": "donhon", "mid": Vector2(346, 590), "a": o, "b": g.spot("xac"), "canh": canh})
	g.enter(g.room, g.spot("thietquai") + Vector2(30, 6))
	if not won:
		return
	await g.say("", "Người ăn mày ngồi dậy, sờ mặt mình, sờ chân mình. Ông soi xuống vũng nước, nhăn nhó rất lâu.")
	await g.noi("LÝ THIẾT QUẢI", "Xấu cũng là thân. (thổi cây gậy tre, gậy hóa sắt) Đi được. Đi được này!")
	await g.say("KHÔI", "Ông có tiếc cái thân cũ không?")
	await g.noi("LÝ THIẾT QUẢI", "Tiếc. Nhưng thân cũ chưa từng biết đói là gì. Thân này biết. Giờ gặp người đói ta mới thật là hiểu. Đi, trong hồ lô có thuốc!", "Tiếc. Nhưng thân này biết đói là gì, thân cũ thì không. Đi, trong hồ lô có thuốc!")
	await g._next("thietquai", 0)
