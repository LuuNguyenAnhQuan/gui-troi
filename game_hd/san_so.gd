extends RefCounted
# So lieu cac vung san boss. Nguoi can bang chi can sua file nay, luat danh nam o san_boss.gd.

const MO_TU := 4                 # giai doan bat dau mo cong
const HOI := [60.0, 65.0, 70.0, 75.0, 82.0, 90.0]      # boss hoi lai sau bao nhieu giay

# chien tich: ha mot boss du chung nay lan thi duoc 1, 2, 3 sao; moi sao cong vinh vien
const SAO := [1, 5, 10]
const MOI_SAO := {"cong": 1.0, "mau": 2.0}

# di 0, 1, 2, 3 ban: he so mau, don cua boss (so do ben duoi la khi du 3 ban)
const IT_BAN := [[0.6, 0.85], [0.75, 0.9], [0.88, 0.95], [1.0, 1.0]]

# Do du: mo sau khi ket truyen. Muoi hai boss deu duoc keo ve suc cua bac cao nhat roi moi manh them theo tung do.
const DU_MO_TU := 53             # giai doan bat dau co do du
const DU_MAX := 10
const DU_LEN := 3                # ha chung nay boss khac nhau o do dang danh thi mo do ke tiep
const DU_KEO := [[3.0, 3.7], [3.2, 2.3], [2.0, 1.75], [1.35, 2.1], [1.25, 1.3], [1.0, 1.0]]      # [mau, don] keo boss tung bac len ngang bac cuoi
const DU_RIENG := {"mada": [0.9, 0.8], "namcheo": [0.85, 0.75], "ngutinh": [0.9, 0.8], "moctinh": [0.85, 1.0], "nhaptrang": [0.85, 1.0]}      # con nao dai tran hay de thua hon han thi bot rieng
const DU_GOC := [1.05, 1.05]      # do 1 so voi boss bac cuoi luc thuong
const DU_THEM := [0.2, 0.08]    # moi do ke tiep them chung nay
const DU_SUC := [330, 32]        # suc nen co: do 1, moi do them
const DAU := {"cong": 0.4, "mau": 1.0}      # thuong vinh vien moi do moi cua mot boss (12 boss x 10 do = 120 dau)

# mau, dmg: nhan vao quai nho (va quai theo hau) trong vung; roi: dong gioi thieu tren the
const VUNG := [
	{"id": "sanmay", "boss": ["babi", "bamuoi"], "mau": 0.8, "dmg": 0.8, "roi": "2 món · Tốt, Quý"},
	{"id": "sandam", "boss": ["mada", "namcheo"], "mau": 1.3, "dmg": 1.25, "roi": "2 món · Quý, Tốt"},
	{"id": "sanhang", "boss": ["hotinh", "moctinh"], "mau": 1.9, "dmg": 1.7, "roi": "3 món · Quý, có Thần"},
	{"id": "sandao", "boss": ["ngutinh", "quybien"], "mau": 2.6, "dmg": 2.1, "roi": "3 món · Quý, dễ ra Thần"},
	{"id": "santhanh", "boss": ["nhaptrang", "phamnhan"], "mau": 3.3, "dmg": 2.5, "roi": "3 món · Thần, đá bậc 3"},
	{"id": "sandinh", "boss": ["thienloi", "quychua"], "mau": 4.0, "dmg": 2.9, "roi": "4 món · nhiều Thần nhất"}]

# hp, dmg co dinh, khong theo cot truyen, khong theo nguoi choi. gan: dung cach bao xa.
# don: vong lap don luc thuong; gian: luc duoi nua mau. nghi: giay nghi giua hai don [thuong, gian]
const BOSS := {
	"babi": {"name": "Ông Ba Bị", "ai": "sanb", "he": "Thổ", "hp": 5600, "dmg": 28, "r": 19.0, "spd": 40.0, "col": Color("#a8804a"), "gan": 46.0, "nghi": [1.7, 1.3],
		"don": ["vung", "nem", "chup"], "gian": ["mat", "vung", "nem", "chup"],
		"tich": "Người lớn dọa: ba bị, chín quai, mười hai con mắt, hay bắt trẻ con.", "chao": "Đứa nào còn thức? Vào bị của ông, ấm lắm…"},
	"bamuoi": {"name": "Ông Ba Mươi", "ai": "sanb", "he": "Kim", "hp": 6200, "dmg": 28, "r": 20.0, "spd": 62.0, "col": Color("#e08a2e"), "gan": 74.0, "nghi": [1.6, 1.2],
		"don": ["vo", "cao", "gam", "vo", "goi"], "gian": ["vo", "gam", "cao", "goi"],
		"tich": "Tên kiêng của chúa rừng. Người bị hổ vồ hóa ma trành, đi dẫn đường cho hổ.", "chao": "Rừng này của ta. Mùi người lạ đi đâu, ta biết đấy."},
	"mada": {"name": "Ma Da", "ai": "sanb", "he": "Thủy", "hp": 3900, "dmg": 38, "r": 18.0, "spd": 44.0, "col": Color("#7ac8d0"), "gan": 70.0, "nghi": [1.6, 1.2],
		"don": ["tay", "toc", "lan"], "gian": ["toc", "tay", "lan"],
		"tich": "Hồn người chết đuối, kéo chân kẻ xuống nước để có người thế chỗ.", "chao": "Nước mát lắm… xuống đây thay chỗ tôi đi…"},
	"namcheo": {"name": "Sấu Năm Chèo", "ai": "sanb", "he": "Mộc", "hp": 6800, "dmg": 36, "r": 23.0, "spd": 46.0, "col": Color("#6a8a50"), "gan": 60.0, "nghi": [1.6, 1.2],
		"don": ["tap", "duoi", "xoay"], "gian": ["duoi", "xoay", "tap", "duoi"],
		"tich": "Con sấu năm chân ở sông Vàm Nao, lưng còn cắm mũi lao của người đi bắt.", "chao": "(Mặt nước nổi lên một khúc gỗ. Khúc gỗ mở mắt.)"},
	"hotinh": {"name": "Hồ Tinh", "ai": "sanb", "he": "Hỏa", "hp": 6800, "dmg": 50, "r": 19.0, "spd": 58.0, "col": Color("#ff9a5a"), "gan": 84.0, "nghi": [1.5, 1.1],
		"don": ["lua", "xoe", "lan"], "gian": ["xoe", "lan", "lua"],
		"tich": "Cáo chín đuôi sống nghìn năm, hang của nó sụp thành đầm Xác Cáo.", "chao": "Ta mặc áo người trắng, hát lẫn giữa đám đông. Ngươi nhận ra ta không?"},
	"moctinh": {"name": "Mộc Tinh", "ai": "sanb", "he": "Mộc", "hp": 11200, "dmg": 76, "r": 26.0, "spd": 0.0, "col": Color("#76a852"), "gan": 0.0, "nghi": [1.6, 1.2],
		"don": ["re", "quat", "la", "gai"], "gian": ["gai", "quat", "re", "la", "quat"],
		"tich": "Cây chiên đàn khô héo thành Xương Cuồng, mỗi năm đòi tế một mạng người.", "chao": "Ba mươi tháng Chạp. Năm nay… ai nộp mạng?"},
	"ngutinh": {"name": "Ngư Tinh", "ai": "sanb", "he": "Thủy", "hp": 9500, "dmg": 44, "r": 21.0, "spd": 70.0, "col": Color("#4a9aba"), "gan": 90.0, "nghi": [1.4, 1.1],
		"don": ["lao", "phun", "hut"], "gian": ["lao", "hut", "phun"],
		"tich": "Cá thành tinh ở biển Đông, mình dài, nhiều chân như rết, nuốt cả thuyền.", "chao": "Thuyền vào hang ta thì dễ. Ra thì chưa có chiếc nào."},
	"quybien": {"name": "Quỷ Biển Mũi Đỏ", "ai": "sanb", "he": "Kim", "hp": 16000, "dmg": 52, "r": 21.0, "spd": 52.0, "col": Color("#d8401f"), "gan": 72.0, "nghi": [1.5, 1.2],
		"don": ["dinhba", "giam", "songt"], "gian": ["giam", "dinhba", "songt"],
		"tich": "Quỷ phá bến thuyền Sầm Sơn, bị thần Độc Cước xẻ mình ra mà chặn.", "chao": "Thằng một chân đâu? Không có nó thì bến này của tao!"},
	"nhaptrang": {"name": "Quỷ Nhập Tràng", "ai": "sanb", "he": "Thổ", "hp": 14000, "dmg": 100, "r": 18.0, "spd": 40.0, "col": Color("#9ab09a"), "gan": 56.0, "nghi": [1.4, 1.0],
		"don": ["nhay", "vuot", "meo"], "gian": ["nhay", "khoi", "vuot", "meo"],
		"tich": "Mèo đen nhảy qua quan tài thì xác bật dậy, cứ thế nhảy mà đuổi người.", "chao": "…Meo.   (Nắp hòm bật ra.)"},
	"phamnhan": {"name": "Phạm Nhan", "ai": "sanb", "he": "Hỏa", "hp": 13500, "dmg": 76, "r": 19.0, "spd": 50.0, "col": Color("#b88ae0"), "gan": 84.0, "nghi": [1.4, 1.0],
		"don": ["kiem", "dau", "an"], "gian": ["dau", "kiem", "an", "bamat"],
		"tich": "Nguyễn Bá Linh, phù thủy theo giặc Nguyên, bị Đức Thánh Trần bắt chém.", "chao": "Chém đi. Đầu này rụng, đầu khác mọc. Ngươi chém được mấy lần?"},
	"thienloi": {"name": "Thiên Lôi", "ai": "sanb", "he": "Kim", "hp": 22500, "dmg": 134, "r": 22.0, "spd": 56.0, "col": Color("#ffe14d"), "gan": 80.0, "nghi": [1.3, 0.9],
		"don": ["set", "bua", "trong"], "gian": ["zic", "trong", "set", "bua"],
		"tich": "Thần sấm trên trời, có lần trượt mồng tơi nhà Cường Bạo mà rơi cả lưỡi tầm sét.", "chao": "Mồng tơi hả? Dầu vừng hả? Lần này ta BAY, không đi bộ!"},
	"quychua": {"name": "Quỷ Chúa", "ai": "sanb", "he": "Hỏa", "hp": 12800, "dmg": 96, "r": 26.0, "spd": 44.0, "col": Color("#ff5a3a"), "gan": 58.0, "nghi": [1.4, 1.0],
		"don": ["mong", "datquy", "quat", "goi"], "gian": ["luaq", "mong", "datquy", "goi"],
		"tich": "Quỷ chiếm hết đất, chỉ chừa cho người bóng cái áo treo trên cây nêu.", "chao": "Đất này của ta. Ngươi đứng nhờ được đúng một cái bóng nêu thôi!"}}

# quai theo hau: mau va don con nhan them he so cua vung
const PHU := {
	"matranh": {"name": "Ma Trành", "ai": "bay", "he": "Kim", "hp": 60, "dmg": 8, "r": 9.0, "spd": 62.0, "col": Color("#b8a8d8"), "ma": true},
	"linhmieu": {"name": "Linh Miêu", "ai": "bay", "he": "Thổ", "hp": 90, "dmg": 9, "r": 9.0, "spd": 96.0, "col": Color("#5a4a78")},
	"dia": {"name": "Đỉa Phạm Nhan", "ai": "bay", "he": "Hỏa", "hp": 40, "dmg": 6, "r": 7.0, "spd": 58.0, "col": Color("#a8586a")},
	"quynho": {"name": "Quỷ Con", "ai": "lao", "he": "Hỏa", "hp": 70, "dmg": 9, "r": 9.0, "spd": 70.0, "col": Color("#c8503a")}}

# ten don hien tren dau boss luc lay da, va cau nhac cach ne
const TEN_DON := {
	"vung": ["Vung bị!", "Vòng đỏ quanh lão: chạy ra ngoài"], "nem": ["Ném bị!", "Bị rơi chỗ vòng đỏ: đừng đứng lại"], "chup": ["Chụp!", "Bị chụp là choáng: tránh khỏi trước mặt"], "mat": ["Mười hai con mắt!", "Tìm khe hở giữa các tia mà đứng"],
	"vo": ["Vồ!", "Hổ lao theo vệt đỏ: né NGANG"], "cao": ["Tát!", "Lùi ra khỏi trước mặt"], "gam": ["Gầm!", "Vòng gầm lan tới: bấm NÉ lao vào xuyên qua"], "goi": ["Gọi tay chân!", "Hạ tay chân trước cho đỡ rối"],
	"tay": ["Tay dưới nước!", "Bàn tay đuổi theo chân: chạy liền, đừng dừng"], "toc": ["Tóc kéo!", "Bước khỏi vệt đỏ, dính là bị kéo"], "lan": ["Biến mất!", "Nhìn vòng đỏ dưới chân: ra ngay"],
	"tap": ["Táp hai lần!", "Vòng ra SAU lưng nó"], "duoi": ["Quật đuôi!", "Đừng đứng sau đuôi"], "xoay": ["Xoáy mình!", "Né vệt lăn, rồi lách khe sóng"],
	"lua": ["Lửa ma!", "Chín đốm bay ra từng đốm: đi vòng tròn"], "xoe": ["Chín đuôi!", "Đứng giữa hai vệt đuôi"],
	"re": ["Rễ đâm!", "Đứng giữa các vệt rễ"], "la": ["Gió lá!", "Lách qua KHE của vòng lá"], "quat": ["Đập!", "Chạy ra khỏi vòng đỏ"], "gai": ["Gai khắp nơi!", "Vào VÒNG XANH mà đứng"],
	"lao": ["Lao xuyên biển!", "Né ngang vệt đỏ, coi chừng cả thân"], "phun": ["Phun nước!", "Đi theo chiều xoắn của nước"], "hut": ["Xoáy nước!", "Chạy NGƯỢC ra xa nó"],
	"dinhba": ["Phóng đinh ba!", "Né ngang: đinh ba còn bay VỀ"], "giam": ["Nhảy giậm!", "Ra khỏi vòng, rồi NÉ qua sóng"], "songt": ["Sóng thần!", "Chạy tới KHE hở của sóng"],
	"nhay": ["Nhảy cóc!", "Nó đáp xuống chỗ vòng đỏ: đi tiếp"], "vuot": ["Vuốt!", "Nhát trước rồi nhát sau: vòng ra lưng"], "meo": ["Mèo đen!", "Hạ MÈO: quỷ ngã, chém đau gấp đôi"], "khoi": ["Tử khí!", "Đừng đứng trong đám khói"],
	"kiem": ["Mưa kiếm bùa!", "Đứng giữa hai vệt kiếm"], "dau": ["Đầu bay!", "Né cái đầu, chém cái THÂN đau hơn"], "an": ["Tàng hình!", "Nó hiện ra chém: ra khỏi vệt đỏ"], "bamat": ["Ba đầu!", "Ba luồng lửa: đứng giữa hai luồng"],
	"set": ["Sét ô cờ!", "Ô đỏ nổ trước, rồi bước sang ô đó"], "bua": ["Lưỡi tầm sét!", "Búa bay vòng rồi về: đứng trong hoặc ngoài vòng"], "trong": ["Ba hồi trống!", "Ba vòng sấm: bấm NÉ ba lần"], "zic": ["Sét ngoằn ngoèo!", "Đứng xa đường gấp khúc"],
	"mong": ["Móng quỷ!", "Dấu CỘNG rồi dấu NHÂN: đổi chỗ"], "datquy": ["Đất của quỷ!", "Vào bóng CÂY NÊU, nhanh!"], "luaq": ["Lửa quét!", "Đi cùng chiều với lửa"]}
