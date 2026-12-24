extends Node2D
# Danh quai thoi gian thuc: Khoi, toi da 3 ban dong hanh, danh sach goi giup do.

var ROOM := Rect2(14, 46, 452, 180)     # vung duoc di; vao tran thi khoa lai bang mot man hinh
const MAX_PARTY := 3
const ATTACKERS := 2            # so quai duoc danh cung luc
const CALL_CD := 12.0
const WIND := 0.08
const HIT := 0.10
const REST := 0.15
const DODGE := 0.25
const DODGE_SAFE := 0.20

# dmg/cd/range: danh theo; call: chieu khi duoc goi
const MODES := ["Tấn công", "Bảo vệ", "Đi sát"]
const BOSS := ["boss", "ke", "chan", "bang", "yem", "cay", "re", "cong", "thap", "hoabi", "laodo", "sanb"]
const FRIENDS := {
	"coc": {"name": "Cóc", "he": "Thủy", "col": Color("#6f9a3a"), "dmg": 7, "cd": 1.5, "range": 95.0, "call": "Nghiến Răng Gọi Mưa", "info": "mưa trúng mọi quái, dập lửa", "the": "Cóc Nhảy"},
	"cua": {"name": "Cua", "he": "Thủy", "col": Color("#c8553d"), "dmg": 9, "cd": 1.4, "range": 24.0, "call": "Kẹp Chặt", "info": "giữ con khỏe nhất đứng im 3 giây", "the": "Càng Khóa Tay"},
	"ong": {"name": "Ong", "he": "Mộc", "col": Color("#f2c230"), "dmg": 4, "cd": 0.6, "range": 24.0, "call": "Vỡ Tổ", "info": "đốt mọi quái trong 4 giây", "the": "Kim Châm"},
	"gau": {"name": "Gấu", "he": "Thổ", "col": Color("#6b4a32"), "dmg": 15, "cd": 2.2, "range": 28.0, "call": "Dậm Đất", "info": "hất văng quái quanh Khôi", "the": "Miếng Bốc"},
	"cop": {"name": "Cọp", "he": "Kim", "col": Color("#e08a2e"), "dmg": 11, "cd": 1.3, "range": 26.0, "call": "Vồ", "info": "vồ con gần nhất, đau nhất", "the": "Hổ Vồ"},
	# chuong 2
	"son": {"name": "Sơn Tinh", "he": "Thổ", "col": Color("#8a9a58"), "dmg": 12, "cd": 1.9, "range": 28.0, "call": "Dời Non", "info": "quái chậm nửa 5 giây, Khôi đỡ nửa đòn", "the": "Núi Không Lùi"},
	"giong": {"name": "Thánh Gióng", "he": "Kim", "col": Color("#f0d050"), "dmg": 14, "cd": 1.5, "range": 30.0, "call": "Tre Đằng Ngà", "info": "quật tre quét cả màn", "the": "Nhổ Tre Quật Giặc"},
	"lieu": {"name": "Lang Liêu", "he": "Mộc", "col": Color("#7fc05a"), "dmg": 8, "cd": 1.4, "range": 26.0, "call": "Bánh Chưng Bánh Giầy", "info": "hồi 40 máu, đỡ nửa đòn 4 giây", "the": "Chày Đôi Giã Gạo"},
	"tiem": {"name": "Mai An Tiêm", "he": "Mộc", "col": Color("#e0584a"), "dmg": 9, "cd": 1.3, "range": 28.0, "call": "Dưa Đỏ", "info": "hồi 25 máu, bạn khác bớt chờ 4 giây", "the": "Phát Bờ Mở Lối"},
	"chu": {"name": "Chử Đồng Tử", "he": "Thủy", "col": Color("#7fc8d8"), "dmg": 9, "cd": 1.5, "range": 30.0, "call": "Nón Gậy", "info": "nón che trọn hai đòn kế tiếp", "the": "Nón Đỡ Gậy Điểm"},
	"tan": {"name": "Tân Lang", "he": "Mộc", "col": Color("#8fcf6a"), "dmg": 8, "cd": 1.5, "range": 28.0, "call": "Cau Trầu Vôi", "info": "Khôi đỡ nửa đòn trong 8 giây", "the": "Anh Em Tựa Lưng"},
	"su": {"name": "Sứ Việt Thường", "he": "Kim", "col": Color("#d88ac8"), "dmg": 8, "cd": 1.6, "range": 90.0, "call": "Chim Trĩ Trắng", "info": "cả đội chạy nhanh hơn 6 giây", "the": "Cán Cờ Mở Đường"},
	"ly": {"name": "Lý Ông Trọng", "he": "Kim", "col": Color("#9ab0d0"), "dmg": 17, "cd": 2.4, "range": 34.0, "call": "Tượng Đồng", "info": "quái sững 2 giây nhìn ông", "the": "Trấn Cửa Ải"},
	"vua": {"name": "An Dương Vương", "he": "Thổ", "col": Color("#e8b84a"), "dmg": 10, "cd": 1.5, "range": 120.0, "call": "Thành Ốc", "info": "6 giây ai đánh Khôi thì bị bật ra", "the": "Nỏ Liên Châu"},
	"my": {"name": "Mỵ Châu", "he": "Thủy", "col": Color("#e8f4fa"), "dmg": 6, "cd": 1.4, "range": 80.0, "call": "Ngọc Trai", "info": "hồi 65 máu", "the": "Áo Lông Phủ Dấu"},
	# chuong 3
	"so": {"name": "Sọ Dừa", "he": "Mộc", "col": Color("#a8794a"), "dmg": 11, "cd": 1.4, "range": 26.0, "call": "Sáo Trúc", "info": "quái quanh Khôi ngủ 3 giây", "the": "Lăn Tròn Húc Gối"},
	"tam": {"name": "Tấm", "he": "Mộc", "col": Color("#f0b040"), "dmg": 8, "cd": 1.1, "range": 60.0, "call": "Bống Bống Bang Bang", "info": "hồi 25 máu; 12 giây tới ngã thì dậy", "the": "Thoi Đưa"},
	"sanh": {"name": "Thạch Sanh", "he": "Mộc", "col": Color("#d8a860"), "dmg": 16, "cd": 1.6, "range": 32.0, "call": "Tiếng Đàn", "info": "tan hết đạn, mọi quái đứng im 3 giây", "the": "Rìu Chém Chằn Tinh"},
	"khoai": {"name": "Anh Khoai", "he": "Mộc", "col": Color("#93c25a"), "dmg": 10, "cd": 1.5, "range": 58.0, "call": "Khắc Nhập Khắc Xuất", "info": "dính quái vào một chỗ rồi bật tung", "the": "Tre Nối Đốt"},
	"vong": {"name": "Tô Thị", "he": "Thổ", "col": Color("#b8b4c8"), "dmg": 9, "cd": 1.7, "range": 30.0, "call": "Hóa Đá Chờ Chồng", "info": "3 giây không gì làm đau được Khôi", "the": "Đứng Tấn Hóa Đá"},
	"cuoi": {"name": "Chú Cuội", "he": "Mộc", "col": Color("#7fb8c8"), "dmg": 11, "cd": 1.5, "range": 85.0, "call": "Lá Đa Thần", "info": "hồi 50 máu, khỏi mọi trạng thái xấu", "the": "Rìu Ném Quay Về"},
	# chuong 4
	"hanh": {"name": "Liễu Hạnh", "he": "Mộc", "col": Color("#f07080"), "dmg": 8, "cd": 1.5, "range": 60.0, "call": "Quán Bên Đường", "info": "thêm một suất cơm, hồi 20, khỏi trạng thái xấu", "the": "Quạt Khép Quạt Mở"},
	"tolich": {"name": "Tô Lịch", "he": "Thủy", "col": Color("#6fc0d0"), "dmg": 12, "cd": 1.7, "range": 32.0, "call": "Giữ Đất", "info": "xóa mọi bẫy và đạn, quái chậm, đỡ nửa đòn 5 giây", "the": "Cọc Cắm Bến"},
	"thandc": {"name": "Thần Đồng Cổ", "he": "Kim", "col": Color("#e0b050"), "dmg": 10, "cd": 1.6, "range": 60.0, "call": "Trống Báo", "info": "quái choáng 1 giây, rồi 8 giây ra đòn chậm hẳn", "the": "Dùi Điểm Mặt Trống"},
	"phuc": {"name": "Lý Phục Man", "he": "Kim", "col": Color("#d8dce8"), "dmg": 16, "cd": 1.3, "range": 30.0, "call": "Đầu Không Rơi", "info": "trong 12 giây, gục rồi vẫn đánh tiếp 4 giây", "the": "Song Đao Giữ Ải"},
	"nuong": {"name": "Man Nương", "he": "Thủy", "col": Color("#a898d0"), "dmg": 8, "cd": 1.5, "range": 40.0, "call": "Tứ Pháp", "info": "mỗi lần một phép: mây che, mưa hồi, sấm choáng, chớp đánh", "the": "Gậy Gọi Mưa"},
	"mye": {"name": "Mỵ Ê", "he": "Thủy", "col": Color("#c8a8e8"), "dmg": 8, "cd": 1.5, "range": 60.0, "call": "Khúc Sông", "info": "khỏi trạng thái xấu, bạn khác bớt chờ 8 giây", "the": "Khăn Cuốn Sóng"},
	# chuong 5
	"thuta": {"name": "Ông Thu Tha", "he": "Thổ", "col": Color("#d9b070"), "dmg": 9, "cd": 1.6, "range": 34.0, "call": "Kể Mo", "info": "8 giây: quái ra đòn chậm hẳn, né dễ gấp đôi", "the": "Gậy Dẫn Lời"},
	"damsan": {"name": "Đăm Săn", "he": "Hỏa", "col": Color("#ff8a3a"), "dmg": 17, "cd": 1.4, "range": 30.0, "call": "Chặt Cây Thần", "info": "một nhát cực mạnh, đổi lại Khôi mất 8 máu", "the": "Múa Khiên Lao Lên"},
	"om": {"name": "Bà Om", "he": "Thủy", "col": Color("#6fc8c0"), "dmg": 8, "cd": 1.5, "range": 50.0, "call": "Đào Ao Sao Mai", "info": "cả đội nhanh hơn 8 giây, chiêu hồi ngay", "the": "Thuổng Hất Đất"},
	"dit": {"name": "Dịt Dàng", "he": "Kim", "col": Color("#e0a060"), "dmg": 15, "cd": 1.6, "range": 30.0, "call": "Rìu Chu Đồng", "info": "ba nhát rìu vào con khỏe nhất", "the": "Rìu Bổ Ba Nhịp"},
	"ailac": {"name": "Ải Lậc Cậc", "he": "Thổ", "col": Color("#b89468"), "dmg": 17, "cd": 2.3, "range": 36.0, "call": "Cày Núi", "info": "đánh mọi quái, hất dạt sang hai bên", "the": "Đường Cày Lật Đất"},
	"dnoi": {"name": "Đăm Noi", "he": "Mộc", "col": Color("#8fbf6a"), "dmg": 11, "cd": 1.4, "range": 30.0, "call": "Mồ Côi Đứng Dậy", "info": "10 giây: càng ít máu đánh càng mạnh", "the": "Xà Gạc Móc"},
	"tho": {"name": "Thỏ Thần", "he": "Kim", "col": Color("#f4e8e0"), "dmg": 7, "cd": 1.0, "range": 26.0, "call": "Mẹo Qua Sông", "info": "quái đánh nhầm nhau, choáng 2 giây", "the": "Nhảy Lưng Cá Sấu"},
	# chuong 6
	"nuoa": {"name": "Nữ Oa", "he": "Thổ", "col": Color("#6fd0a8"), "dmg": 9, "cd": 1.6, "range": 60.0, "call": "Đá Ngũ Sắc", "info": "hồi 40 máu, thêm lớp đá đỡ 40 sát thương", "the": "Đá Vá Khe"},
	"khoaphu": {"name": "Khoa Phụ", "he": "Hỏa", "col": Color("#ff8a3a"), "dmg": 13, "cd": 1.4, "range": 32.0, "call": "Đuổi Nắng", "info": "7 giây chạy nhanh, mọi quái bén lửa", "the": "Gậy Theo Bóng"},
	"tinhve": {"name": "Tinh Vệ", "he": "Thủy", "col": Color("#8fb8e8"), "dmg": 5, "cd": 0.7, "range": 26.0, "call": "Ngậm Đá", "info": "thả mười viên đá xuống đầu quái", "the": "Mổ Liền Tay"},
	"daivu": {"name": "Đại Vũ", "he": "Thủy", "col": Color("#6fb0d8"), "dmg": 12, "cd": 1.6, "range": 34.0, "call": "Khơi Dòng", "info": "cuốn hết khiên và bẫy, quái chậm 5 giây", "the": "Khơi Một Đường"},
	"banco": {"name": "Bàn Cổ", "he": "Thổ", "col": Color("#c8a878"), "dmg": 18, "cd": 2.4, "range": 34.0, "call": "Khai Thiên", "info": "một rìu tách đôi bầy quái, choáng 1 giây", "the": "Rìu Chia Đôi"},
	"haunghe": {"name": "Hậu Nghệ", "he": "Hỏa", "col": Color("#ffc850"), "dmg": 11, "cd": 1.5, "range": 130.0, "call": "Xạ Nhật", "info": "chín mũi tên chia cho bầy quái", "the": "Tên Xuyên Hàng"},
	"hinhthien": {"name": "Hình Thiên", "he": "Kim", "col": Color("#d8906a"), "dmg": 16, "cd": 1.5, "range": 30.0, "call": "Múa Can Thích", "info": "khỏi trạng thái xấu, đỡ nửa đòn 7 giây, chém quanh Khôi", "the": "Khiên Rìu Không Lùi"},
	"congc": {"name": "Cộng Công", "he": "Thủy", "col": Color("#6a9ad8"), "dmg": 17, "cd": 2.2, "range": 32.0, "call": "Húc Núi", "info": "rung cả sân, vỡ khiên, quái chịu đau thêm 5 giây", "the": "Húc Vai"},
	"nguulang": {"name": "Ngưu Lang", "he": "Mộc", "col": Color("#6aa84a"), "dmg": 12, "cd": 1.5, "range": 34.0, "call": "Cầu Ô Thước", "info": "đàn quạ nhấc Khôi tới chỗ trống, hồi 20 máu, 2 giây không trúng đòn", "the": "Đòn Gánh Đôi Con"},
	"manhkh": {"name": "Mạnh Khương Nữ", "he": "Thủy", "col": Color("#9fc4e8"), "dmg": 11, "cd": 1.4, "range": 100.0, "call": "Tiếng Khóc", "info": "vỡ mọi khiên, quái choáng 1,5 giây", "the": "Mũi Chỉ Áo Bông"},
	"banha": {"name": "Bá Nha", "he": "Kim", "col": Color("#d8c890"), "dmg": 10, "cd": 1.6, "range": 90.0, "call": "Cao Sơn Lưu Thủy", "info": "6 giây đòn của Khôi mạnh hơn, đánh lan quanh Khôi", "the": "Gảy Dây Trầm"},
	"bachxa": {"name": "Bạch Tố Trinh", "he": "Thủy", "col": Color("#e8f0ff"), "dmg": 14, "cd": 1.4, "range": 36.0, "call": "Dâng Kim Sơn", "info": "sóng quét mọi quái, chậm 4 giây", "the": "Rắn Nước Luồn"},
	"truongchi": {"name": "Trương Chi", "he": "Thủy", "col": Color("#6f8fc8"), "dmg": 11, "cd": 1.7, "range": 34.0, "call": "Tiếng Hát Bến Sông", "info": "quái ngẩn ngơ đứng nghe 3 giây", "the": "Chèo Ngược Dòng"},
	"chucanh": {"name": "Chúc Anh Đài", "he": "Mộc", "col": Color("#e8a0d0"), "dmg": 9, "cd": 1.0, "range": 28.0, "call": "Hóa Bướm", "info": "4 giây không trúng đòn, hồi 15 máu", "the": "Cánh Bướm Đôi"},
	"moclan": {"name": "Mộc Lan", "he": "Kim", "col": Color("#c84a4a"), "dmg": 18, "cd": 1.7, "range": 60.0, "call": "Giả Trai Ra Trận", "info": "ba đường thương xuyên cả hàng quái", "the": "Thương Ngựa Lao"},
	"thien": {"name": "Nhiếp Tiểu Thiến", "he": "Thủy", "col": Color("#c8daf0"), "dmg": 11, "cd": 1.4, "range": 90.0, "call": "Tiếng Đêm", "info": "quái hoảng sợ dạt ra, choáng 2 giây, tan hết đạn đang bay", "the": "Lụa Đêm"},
	"chungquy": {"name": "Chung Quỳ", "he": "Hỏa", "col": Color("#c8322e"), "dmg": 18, "cd": 1.9, "range": 34.0, "call": "Bắt Quỷ", "info": "thu gọn mọi quái còn dưới 40% máu, đánh đau những con còn lại", "the": "Tóm Cổ Áo"},
	"vuongthat": {"name": "Vương Thất", "he": "Kim", "col": Color("#8fb4c8"), "dmg": 14, "cd": 1.5, "range": 34.0, "call": "Xuyên Tường", "info": "5 giây đòn của Khôi mạnh hơn, xuyên mọi khiên", "the": "Bước Xuyên Tường"},
	"vuongsinh": {"name": "Vương Sinh", "he": "Thổ", "col": Color("#5a7ab0"), "dmg": 12, "cd": 1.5, "range": 80.0, "call": "Lột Mặt Vẽ", "info": "vạch mặt quái ẩn, mọi quái chịu đau thêm 6 giây", "the": "Vẩy Mực"},
	"thanhdanh": {"name": "Thành Danh", "he": "Mộc", "col": Color("#a8b86a"), "dmg": 10, "cd": 1.2, "range": 80.0, "call": "Dế Chiến", "info": "con dế nhảy đá sáu cái, trúng con nào con ấy khựng", "the": "Dế Đá Càng"},
	"duoinien": {"name": "Người Đuổi Niên", "he": "Hỏa", "col": Color("#e8482e"), "dmg": 13, "cd": 1.6, "range": 60.0, "call": "Pháo Đỏ", "info": "pháo nổ quanh Khôi, hất văng mọi quái", "the": "Pháo Dưới Chân"},
	"mato": {"name": "Ma Tổ", "he": "Thủy", "col": Color("#ff9a6a"), "dmg": 11, "cd": 1.5, "range": 90.0, "call": "Đèn Trên Sóng", "info": "hồi 30 máu, gỡ mọi trạng thái xấu, quái chậm 4 giây", "the": "Đèn Dẫn Bến"},
	"natra": {"name": "Na Tra", "he": "Hỏa", "col": Color("#f0563a"), "dmg": 17, "cd": 1.4, "range": 70.0, "call": "Vòng Càn Khôn", "info": "vòng vàng nảy qua tám lượt quái, trúng là khựng", "the": "Vòng Bay Thương Đuổi"},
	"ngokhong": {"name": "Tôn Ngộ Không", "he": "Kim", "col": Color("#e8b83a"), "dmg": 18, "cd": 1.5, "range": 36.0, "call": "Phân Thân", "info": "ba con khỉ lông xông vào ba con quái gần nhất", "the": "Côn Múa Hoa"},
	"dongtan": {"name": "Lã Động Tân", "he": "Kim", "col": Color("#a8c8f0"), "dmg": 15, "cd": 1.6, "range": 60.0, "call": "Kê Vàng", "info": "ru cả sân ngủ 4 giây", "the": "Kiếm Tỉnh Mộng"},
	"khuongtn": {"name": "Khương Tử Nha", "he": "Thủy", "col": Color("#b8c8a8"), "dmg": 12, "cd": 1.7, "range": 110.0, "call": "Lưỡi Câu Thẳng", "info": "nhát đánh kế tiếp của Khôi mạnh gấp ba", "the": "Câu Không Lưỡi"},
	"tramhuong": {"name": "Trầm Hương", "he": "Mộc", "col": Color("#5ab87a"), "dmg": 19, "cd": 1.8, "range": 40.0, "call": "Rìu Khai Sơn", "info": "bổ nát mọi khiên, quái chịu đau thêm 5 giây", "the": "Rìu Xẻ Núi"},
	"thietquai": {"name": "Lý Thiết Quải", "he": "Thổ", "col": Color("#c8a04a"), "dmg": 14, "cd": 1.6, "range": 44.0, "call": "Hồ Lô", "info": "hút hết đạn và đòn đang ra, hồi 15 máu", "the": "Nạng Quét Gầm"}}

static var FOES := {
	"dalan": {"name": "Đá Lăn", "ai": "lao", "he": "Thổ", "hp": 170, "dmg": 16, "r": 15.0, "spd": 38.0, "col": Color("#8d8d94")},
	"dacon": {"name": "Đá Con", "ai": "bay", "he": "Thổ", "hp": 34, "dmg": 7, "r": 8.0, "spd": 62.0, "col": Color("#a5a5ad")},
	"nang": {"name": "Nắng Con", "ai": "bay", "he": "Hỏa", "hp": 40, "dmg": 8, "r": 8.0, "spd": 70.0, "col": Color("#f08a3c")},
	"qua": {"name": "Quạ Lửa", "ai": "xa", "he": "Hỏa", "hp": 46, "dmg": 9, "r": 9.0, "spd": 55.0, "col": Color("#5a2f2f")},
	"gau": {"name": "Gấu", "ai": "lao", "he": "Thổ", "hp": 210, "dmg": 16, "r": 14.0, "spd": 46.0, "col": Color("#6b4a32"), "duel": true},
	"cop": {"name": "Cọp", "ai": "lao", "he": "Kim", "hp": 170, "dmg": 13, "r": 12.0, "spd": 78.0, "col": Color("#e08a2e"), "duel": true, "fast": true},
	"han": {"name": "Hạn Thần", "ai": "boss", "he": "Hỏa", "hp": 1900, "dmg": 18, "r": 24.0, "spd": 30.0, "col": Color("#d9632b")},
	# chuong 2: ma = mo ao, khien = do don truoc mat, day = nga roi day mot lan, bay = dang bay
	"matroi": {"name": "Ma Trơi", "ai": "xa", "he": "Hỏa", "hp": 58, "dmg": 10, "r": 9.0, "spd": 58.0, "col": Color("#5fd0c8"), "ma": true},
	"linhan": {"name": "Lính Ân", "ai": "lao", "he": "Kim", "hp": 95, "dmg": 13, "r": 10.0, "spd": 46.0, "col": Color("#8a3a34"), "khien": true},
	"ambinh": {"name": "Âm Binh Đất", "ai": "bay", "he": "Thổ", "hp": 62, "dmg": 10, "r": 9.0, "spd": 58.0, "col": Color("#a8744a"), "day": true},
	"song": {"name": "Sóng Nhỏ", "ai": "bay", "he": "Thủy", "hp": 40, "dmg": 8, "r": 9.0, "spd": 78.0, "col": Color("#3f98d8")},
	"tom": {"name": "Tôm Binh", "ai": "lao", "he": "Thủy", "hp": 105, "dmg": 13, "r": 11.0, "spd": 50.0, "col": Color("#e0664a")},
	"haiau": {"name": "Chim Biển", "ai": "bay", "he": "Kim", "hp": 42, "dmg": 8, "r": 9.0, "spd": 92.0, "col": Color("#f0f2f6"), "cao": true},
	"chuot": {"name": "Chuột Gạo", "ai": "bay", "he": "Thổ", "hp": 38, "dmg": 7, "r": 8.0, "spd": 88.0, "col": Color("#8d8290")},
	"luong": {"name": "Thuồng Luồng Con", "ai": "lao", "he": "Thủy", "hp": 130, "dmg": 14, "r": 12.0, "spd": 56.0, "col": Color("#3f8a78")},
	"san": {"name": "Kẻ Săn Trĩ", "ai": "xa", "he": "Mộc", "hp": 66, "dmg": 11, "r": 9.0, "spd": 54.0, "col": Color("#6a5a3a")},
	"ly": {"name": "Lý Ông Trọng", "ai": "lao", "he": "Kim", "hp": 460, "dmg": 20, "r": 16.0, "spd": 40.0, "col": Color("#55688a"), "duel": true},
	"truy": {"name": "Bóng Truy Binh", "ai": "truy", "he": "Thủy", "hp": 9999, "dmg": 14, "r": 11.0, "spd": 58.0, "col": Color("#3a3058"), "bong": true},
	"ke": {"name": "Bạch Kê Tinh", "ai": "ke", "he": "Kim", "hp": 2700, "dmg": 17, "r": 22.0, "spd": 52.0, "col": Color("#f4f1ea")},
	# chuong 3
	"ho": {"name": "Hổ Đồi", "ai": "lao", "he": "Kim", "hp": 120, "dmg": 14, "r": 13.0, "spd": 74.0, "col": Color("#d8a860"), "fast": true},
	"ran": {"name": "Rắn Rừng", "ai": "bay", "he": "Mộc", "hp": 56, "dmg": 9, "r": 9.0, "spd": 80.0, "col": Color("#5a9a3a")},
	"khi": {"name": "Khỉ Phá Rễ", "ai": "xa", "he": "Thổ", "hp": 60, "dmg": 10, "r": 9.0, "spd": 76.0, "col": Color("#8a6242")},
	"bdao": {"name": "Bóng Dao", "ai": "lao", "he": "Kim", "hp": 78, "dmg": 13, "r": 10.0, "spd": 66.0, "col": Color("#5a5478"), "fast": true},
	"blua": {"name": "Bóng Lửa", "ai": "bay", "he": "Hỏa", "hp": 54, "dmg": 10, "r": 9.0, "spd": 74.0, "col": Color("#d8482a")},
	"gian": {"name": "Gia Nhân", "ai": "lao", "he": "Thổ", "hp": 100, "dmg": 12, "r": 10.0, "spd": 54.0, "col": Color("#4a4a5a")},
	"quyhang": {"name": "Quỷ Hang", "ai": "lao", "he": "Thủy", "hp": 112, "dmg": 13, "r": 11.0, "spd": 58.0, "col": Color("#4a6a7a"), "ma": true},
	"chan": {"name": "Chằn Tinh", "ai": "chan", "he": "Mộc", "hp": 4000, "dmg": 18, "r": 23.0, "spd": 56.0, "col": Color("#3f7a4a")},
	"dbang": {"name": "Đại Bàng Tinh", "ai": "bang", "he": "Kim", "hp": 4600, "dmg": 19, "r": 23.0, "spd": 62.0, "col": Color("#7a5236")},
	# chuong 4
	"vlac": {"name": "Vong Lạc", "ai": "bay", "he": "Thủy", "hp": 60, "dmg": 9, "r": 9.0, "spd": 70.0, "col": Color("#7fb8c0"), "ma": true},
	"bua": {"name": "Bùa Sống", "ai": "xa", "he": "Hỏa", "hp": 58, "dmg": 10, "r": 9.0, "spd": 72.0, "col": Color("#f0d060")},
	"loan": {"name": "Quân Phản Loạn", "ai": "lao", "he": "Kim", "hp": 98, "dmg": 12, "r": 10.0, "spd": 62.0, "col": Color("#5a6a3a"), "fast": true},
	"tbinh": {"name": "Truy Binh", "ai": "truy", "he": "Kim", "hp": 9999, "dmg": 13, "r": 10.0, "spd": 128.0, "col": Color("#4a3a6a"), "bong": true},
	"cocyem": {"name": "Cọc Yểm", "ai": "yem", "he": "Thổ", "hp": 270, "dmg": 9, "r": 10.0, "spd": 0.0, "col": Color("#c8413c")},
	# chuong 5
	"bongr": {"name": "Bóng Rừng", "ai": "bay", "he": "Mộc", "hp": 58, "dmg": 9, "r": 9.0, "spd": 72.0, "col": Color("#5a5478")},
	"marung": {"name": "Ma Rừng", "ai": "xa", "he": "Mộc", "hp": 64, "dmg": 10, "r": 10.0, "spd": 62.0, "col": Color("#8fae78"), "ma": true},
	"horung": {"name": "Hổ Rừng", "ai": "lao", "he": "Kim", "hp": 128, "dmg": 13, "r": 14.0, "spd": 78.0, "col": Color("#c8702a"), "fast": true},
	"phe": {"name": "Phe Đào Ao", "ai": "lao", "he": "Thổ", "hp": 88, "dmg": 10, "r": 10.0, "spd": 58.0, "col": Color("#8a6a4a")},
	"rechu": {"name": "Rễ Chu Đồng", "ai": "re", "he": "Mộc", "hp": 100, "dmg": 13, "r": 13.0, "spd": 0.0, "col": Color("#a8683a")},
	"chudong": {"name": "Cây Chu Đồng", "ai": "cay", "he": "Mộc", "hp": 3200, "dmg": 13, "r": 26.0, "spd": 0.0, "col": Color("#c8963a")},
	# chuong 6
	"thu5": {"name": "Thú Sơn Hải", "ai": "lao", "he": "Thổ", "hp": 92, "dmg": 11, "r": 11.0, "spd": 58.0, "col": Color("#d8d4e0")},
	"tphuong": {"name": "Tất Phương", "ai": "xa", "he": "Hỏa", "hp": 66, "dmg": 10, "r": 10.0, "spd": 66.0, "col": Color("#4a78b8")},
	"cungky": {"name": "Cùng Kỳ", "ai": "lao", "he": "Kim", "hp": 134, "dmg": 13, "r": 14.0, "spd": 80.0, "col": Color("#d0a04a"), "fast": true},
	"songdu": {"name": "Sóng Dữ", "ai": "bay", "he": "Thủy", "hp": 62, "dmg": 9, "r": 10.0, "spd": 78.0, "col": Color("#2a6aa8")},
	"hontron": {"name": "Hỗn Độn", "ai": "lao", "he": "Thổ", "hp": 170, "dmg": 14, "r": 14.0, "spd": 44.0, "col": Color("#7a6a78")},
	"mtroi": {"name": "Quạ Vàng", "ai": "xa", "he": "Hỏa", "hp": 46, "dmg": 9, "r": 11.0, "spd": 60.0, "col": Color("#ffd84a"), "cao": true},
	"congcong": {"name": "Cộng Công Cuồng", "ai": "cong", "he": "Thủy", "hp": 4400, "dmg": 13, "r": 24.0, "spd": 62.0, "col": Color("#2f6a94")},
	# chuong 7
	"saoroi": {"name": "Sao Rơi", "ai": "bay", "he": "Hỏa", "hp": 60, "dmg": 9, "r": 9.0, "spd": 80.0, "col": Color("#ffd86a")},
	"caithanh": {"name": "Lính Cai Thành", "ai": "lao", "he": "Kim", "hp": 130, "dmg": 10, "r": 10.0, "spd": 62.0, "col": Color("#6a5a4a")},
	"gianhan": {"name": "Gia Nhân Họ Mã", "ai": "lao", "he": "Mộc", "hp": 96, "dmg": 10, "r": 10.0, "spd": 72.0, "col": Color("#4a6a5a")},
	"thuytoc": {"name": "Thủy Tộc", "ai": "xa", "he": "Thủy", "hp": 72, "dmg": 10, "r": 10.0, "spd": 60.0, "col": Color("#3a8a9a")},
	"giatran": {"name": "Quân Tập Trận", "ai": "lao", "he": "Kim", "hp": 66, "dmg": 8, "r": 10.0, "spd": 70.0, "col": Color("#a8703a")},
	"loiphong": {"name": "Tháp Lôi Phong", "ai": "thap", "he": "Thổ", "hp": 5000, "dmg": 13, "r": 30.0, "spd": 0.0, "col": Color("#b8683a")},
	# chuong 8
	"hondoi": {"name": "Hồn Đói", "ai": "bay", "he": "Thủy", "hp": 64, "dmg": 9, "r": 10.0, "spd": 72.0, "col": Color("#8fb8d0"), "ma": true},
	"remo": {"name": "Rễ Mỗ Mỗ", "ai": "lao", "he": "Mộc", "hp": 104, "dmg": 11, "r": 11.0, "spd": 54.0, "col": Color("#5a4854")},
	"quytrao": {"name": "Quỷ Tráo Bài", "ai": "lao", "he": "Thổ", "hp": 96, "dmg": 10, "r": 11.0, "spd": 68.0, "col": Color("#5a5a86")},
	"gachoi": {"name": "Gà Chọi", "ai": "lao", "he": "Kim", "hp": 82, "dmg": 9, "r": 11.0, "spd": 82.0, "col": Color("#c8602a"), "fast": true},
	"damuc": {"name": "Người Giấy Mực", "ai": "xa", "he": "Hỏa", "hp": 74, "dmg": 10, "r": 10.0, "spd": 60.0, "col": Color("#e8b8b0")},
	"hoabi": {"name": "Họa Bì", "ai": "hoabi", "he": "Mộc", "hp": 5400, "dmg": 13, "r": 14.0, "spd": 64.0, "col": Color("#d83a5a")},
	"hoabi2": {"name": "Tờ Da", "ai": "hoagia", "he": "Mộc", "hp": 60, "dmg": 9, "r": 13.0, "spd": 40.0, "col": Color("#f4d8c4")},
	"tamda": {"name": "Tấm Da", "ai": "hoagia", "he": "Mộc", "hp": 420, "dmg": 9, "r": 15.0, "spd": 58.0, "col": Color("#f4d8c4")},
	# chuong 9
	"magio": {"name": "Ma Gió Biển", "ai": "bay", "he": "Thủy", "hp": 74, "dmg": 9, "r": 11.0, "spd": 78.0, "col": Color("#a8c4e0"), "ma": true},
	"cuatuong": {"name": "Cua Tướng", "ai": "lao", "he": "Thủy", "hp": 128, "dmg": 11, "r": 13.0, "spd": 54.0, "col": Color("#d8563a")},
	"khilong": {"name": "Khỉ Lông", "ai": "bay", "he": "Kim", "hp": 70, "dmg": 9, "r": 10.0, "spd": 88.0, "col": Color("#d8a04a")},
	"thienbinh": {"name": "Thiên Binh Gỉ", "ai": "lao", "he": "Kim", "hp": 122, "dmg": 11, "r": 11.0, "spd": 60.0, "col": Color("#8a93a8"), "khien": true},
	"dodang": {"name": "Chuyện Dở Dang", "ai": "xa", "he": "Thổ", "hp": 82, "dmg": 10, "r": 10.0, "spd": 62.0, "col": Color("#e8dcc0")},
	"chotda": {"name": "Chốt Núi", "ai": "chot", "he": "Thổ", "hp": 130, "dmg": 10, "r": 14.0, "spd": 0.0, "col": Color("#7a7688")},
	"laodo": {"name": "Lão Dở", "ai": "laodo", "he": "Thổ", "hp": 6800, "dmg": 14, "r": 14.0, "spd": 60.0, "col": Color("#b8a8d8")}}

var game
var hero := {"pos": Vector2(140, 150), "dir": Vector2.RIGHT, "hp": 100.0, "max": 100.0, "state": "", "t": 0.0, "combo": 0, "inv": 0.0, "flash": 0.0, "cd": 0.0, "hit": [], "nice": false, "knock": Vector2.ZERO, "chain": 0.0, "guard": 0.0, "armor": 0.0, "safe": 0.0, "sk": {}, "k": 0, "big": false, "swung": false, "sid": "", "trail": {}, "stun": 0.0, "non": 0, "ocs": 0.0, "nhanh": 0.0, "tro": 0.0, "kiep": 0.0, "bam": 0.0, "gan": 0.0, "dkr": 0.0, "cao": 0.0, "xuyen": 0.0, "moc": 0.0, "bao": 0.0, "cau": 0.0, "db": {}}
var cols: Array = []            # cot de nap khi Bach Ke Tinh gay
var gay_t := 0.0
var foes: Array = []
var allies: Array = []
var shots: Array = []
var zones: Array = []
var pops: Array = []
var guests: Array = []
var vang: Array = []            # du chan cua vo Thong Than, sap no
var cds := {}
var waves: Array = []
var fighting := false
const TRAN_NHAT := 0.25     # mot nhat cua Khoi an nhieu nhat tung nay mau boss (chua tinh khac he, boss dang nga)
var rice := 3
var freeze := 0.0
var shake := 0.0
var rain := 0.0
var clock := 0.0
var want_atk := 0.0
var want_dodge := 0.0
var mouse_aim := false
var move := Vector2.ZERO
var hold_atk := false
const MON := preload("res://vo.gd").MON
var khi := 0.0                  # day 100 thi tung tuyet chieu
var scd := {}                   # thoi gian cho cua tung chieu
var want_sk := -1
var want_sk_t := 0.0
var fx: Array = []
var hu = preload("res://hieuung.gd").new()
var v6 = preload("res://viec6.gd").new()
var v7 = preload("res://viec7.gd").new()
var v8 = preload("res://viec8.gd").new()
var v10 = preload("res://viec9.gd").new()      # chuong 9 (v9 la vung san)
var v9 = preload("res://san_boss.gd").new()      # vung san boss
var vs = preload("res://vi_sao.gd").new()        # vi sao nga
var hits := 0                   # dem nhat trung cho Luoi Tam Set
var revived := false
var ally_hit := false
var in_ally := false
var want_tell := 0.0
var stats := {"hu": {}, "sk": {}, "dodged": 0, "taken": 0.0, "max_attackers": 0, "calls": 0, "ally": 0.0}
signal finished(won: bool)
signal asked(f: Dictionary)     # boss quy xuong, hoi "Roi sao nua?"

# ---------- Ke Not ----------
const TELL := 0.7               # dung yen ke mot cau
const TELL_R := 46.0
const KHUNG := 3.0              # quai khung lai bao lau
const KE := {"dalan": "…rồi hòn đá nằm yên, cho rêu lên xanh.", "dacon": "…rồi đá con về nằm cạnh đá mẹ.", "nang": "…rồi mưa tới, nắng đi ngủ.", "qua": "…rồi quạ bay về rừng, trời mát lại.",
	"matroi": "…rồi có người thắp hương gọi đúng tên.", "linhan": "…rồi anh lính bỏ khiên, đi bộ về nhà.", "ambinh": "…rồi đất lại là đất, ai cũng được nằm.", "song": "…rồi sóng ra khơi, nước lặng.",
	"tom": "…rồi tôm về sông, không ai gọi đi lính nữa.", "haiau": "…rồi chim thả hạt, đảo mọc dưa.", "chuot": "…rồi chuột được phần bánh gói vụng.", "luong": "…rồi thuồng luồng ngủ, bến sông yên.", "san": "…rồi người đi săn tha con chim đầu tiên.",
	"ho": "…rồi hổ no bụng, nằm nghe sáo.", "ran": "…rồi rắn lột da, bỏ nọc lại dưới lá khô.", "khi": "…rồi khỉ trồng lại cái rễ, đợi quả.", "bdao": "…rồi con dao về bếp, chỉ để thái rau.",
	"blua": "…rồi lửa về ngồi giữa ba ông đầu rau.", "gian": "…rồi người làm thuê được trả đủ công.", "quyhang": "…rồi có người mang đèn vào hang.",
	"vlac": "…rồi có người thả đèn, vong theo đèn về nhà.", "bua": "…rồi tờ giấy được gấp làm thuyền cho trẻ con.", "loan": "…rồi anh lính về cày nốt thửa ruộng.",
	"bongr": "…rồi trời sáng, bóng nằm xuống dưới gốc cây.", "marung": "…rồi ma có nhà mồ, có tượng gỗ ngồi canh.", "horung": "…rồi hổ về núi, buôn làng ngủ yên.", "phe": "…rồi các ông cười xòa, về rửa thuổng.",
	"thu5": "…rồi con thú về lại trang sách, nằm yên cạnh tên mình.", "tphuong": "…rồi hạc lửa đậu xuống, có một chân mà vẫn đứng vững.", "cungky": "…rồi hổ xếp cánh, để dành sức mà ngủ.",
	"songdu": "…rồi sóng tới bờ, thấy bờ vẫn đợi.", "hontron": "…rồi có người ngồi cạnh, không đòi nó phải có mặt.",
	"saoroi": "…rồi ngôi sao tìm được chỗ của mình trên trời.", "caithanh": "…rồi anh lính về kịp mùa gặt.", "gianhan": "…rồi anh gia nhân nhận ra mình cũng từng thương một người.",
	"thuytoc": "…rồi cá tôm lặn xuống, nghe hát dưới đáy sông.", "giatran": "…rồi hết giờ tập, cả đội chia nhau nồi cháo.",
	"hondoi": "…rồi có người đặt bát cháo ngoài ngõ, gọi đúng tên nó.", "remo": "…rồi rễ buông ra, tìm mạch nước mà uống.", "quytrao": "…rồi nó ngồi xuống, tự viết lấy một bài.",
	"gachoi": "…rồi trời sáng, nó gáy, quên mất đang chọi với ai.", "damuc": "…rồi có người vẽ nốt nửa mặt còn lại, vẽ đang cười.",
	"magio": "…rồi gió đưa buồm về bến, xong thì đi ngủ.", "cuatuong": "…rồi cua cởi giáp, bò về hang có trăng.", "khilong": "…rồi sợi lông bay về đúng chỗ ngứa.",
	"thienbinh": "…rồi lính trời hết phiên gác, có người thay.", "dodang": "…rồi có người đọc nốt trang cuối, gấp sách lại."}
var hoi := false                # dang doi Khoi tra loi boss
var told := 0                   # so quai da ke not trong tran
var telling := {}

# ---------- ngu hanh noi don ----------
const SINH := {"Mộc": "Hỏa", "Hỏa": "Thổ", "Thổ": "Kim", "Kim": "Thủy", "Thủy": "Mộc"}
const NO := {"Hỏa": "Bén Lửa", "Thổ": "Tro Đắp", "Kim": "Lộ Quặng", "Thủy": "Đọng Sương", "Mộc": "Đâm Chồi"}     # theo he cua don noi sau
const MAU_HE := {"Kim": Color("#e6ebf7"), "Mộc": Color("#86d65a"), "Thủy": Color("#5ab8ff"), "Hỏa": Color("#ff7a3a"), "Thổ": Color("#e0b04a")}
var marking := false            # don dang danh co de lai dau he khong
var choi := 0.0
# nhiem vu: {} danh het quai; giu = bao ve mot cho; ganh = mang nuoc tu "a" den "b" du "need" lan
var job := {}
var mode := 0
var carrying := false
var respawn := 0.0

func mult(a: String, b: String) -> float:
	if game.BEATS.get(a, "") == b:
		return 1.3
	if game.BEATS.get(b, "") == a:
		return 0.75
	return 1.0

func _init() -> void:
	v6.a = self
	v7.a = self
	v8.a = self
	v10.a = self
	v9.a = self
	vs.a = self
	v9.nhap(FOES)

# ---------- vao / ra tran ----------
var ap := 1.0            # Phieu Luu: con thieu suc manh thi boss danh dau va dai suc hon

func begin(ws: Array, j := {}) -> void:
	vs.moi()
	job = j.duplicate(true)
	carrying = false
	respawn = 9.0
	told = 0
	telling = {}
	hoi = false
	hero["db"].clear()
	hero["tro"] = 0.0
	hero["non"] = 0
	ap = game.pl.ap(ws)
	waves = ws.duplicate(true)
	rice = game.phep.phan_an()
	hits = 0
	revived = false
	refresh()
	if game.has("dem"):
		khi = maxf(khi, 50.0)
	hero["hp"] = hero["max"]
	cds.clear()
	scd.clear()
	want_sk = -1
	want_sk_t = 0.0          # bam chieu ngay truoc khi vao tran thi bo, khong mang sang
	want_atk = 0.0
	want_dodge = 0.0
	want_tell = 0.0
	_grid()
	v6.bat()
	v7.bat()
	v8.bat()
	v10.bat()
	v9.bat()
	fighting = true
	move = Vector2.ZERO
	_next_wave()
	game.phep.vao_tran()
	lien = 0
	game.tu.vao_tran()
	for f in foes:                  # boss ra san
		if f["ai"] in BOSS:
			game.am("b_" + ("chudong" if f["ai"] == "re" else f["kind"]), true)
			game.lop.hien("boss_den", f["pos"], 1.6, {"r": maxf(14.0, minf(f["r"], 34.0)), "he": f["he"], "col": MAU_HE[f["he"]]})
			game.lop.tren_man("khung_phim", 1.3)
			game.lop.bang(f["name"], "Hệ %s" % f["he"], MAU_HE[f["he"]], 2.2)
			break

func refresh() -> void:
	hero["max"] = roundf((100.0 + game.g("mau")) * v9.pb.leo.mau())
	hero["hp"] = hero["max"] if not fighting else minf(hero["hp"], hero["max"])

func gain(x: float) -> void:
	khi = minf(100.0, khi + x * (1.0 + game.g("khi") / 100.0) * (0.5 if hero["db"].has("say") else 1.0))

# sat thuong cua rieng Khoi: cong do deo, dau gap ruoi, phep rieng
func power(f: Dictionary, dmg: float) -> float:
	dmg *= 1.0 + game.g("cong") / 100.0
	if hero["dkr"] > 0.0:
		dmg *= 1.6
	if hero["xuyen"] > 0.0:         # Xuyen Tuong
		dmg *= 1.25
	if hero["cau"] > 0.0:           # Luoi Cau Thang: tron mot nhat danh, trung may con cung tinh
		dmg *= 3.0
		hero["cau"] = minf(hero["cau"], 0.12)
	if hero["cao"] > 0.0:           # Cao Son Luu Thuy
		dmg *= 1.3
	if hero["moc"] > 0.0:           # Mo Coi Dung Day: con it mau thi don cang nang
		dmg *= 1.15 + 0.85 * (1.0 - hero["hp"] / hero["max"])
	if hero["db"].has("via"):
		dmg *= 0.75
	if randf() * 100.0 < game.g("chi"):
		dmg *= game.phep.chi_mang()
		stats["crit"] = stats.get("crit", 0) + 1
	if game.has("guom") and f["hp"] < f["max"] * 0.3:
		dmg *= 1.5
		game.am("p_guom", true)
	if hero["big"] and hero["state"] == "chieu" and game.has("vuot"):
		dmg *= 1.3
	if f.get("kind", "") in game.nang.MA and game.nang.deo("dao3b"):
		dmg *= 1.5
	dmg *= game.phep.nhan(f) * v9.pb.leo.danh_manh(f)
	if f.get("ai", "") in BOSS and f.get("max", 0.0) >= 1000.0:      # do manh toi dau, mot nhat cung khong bay ca con boss
		dmg = minf(dmg, f["max"] * TRAN_NHAT)
	return dmg

# mon do cua ai su tich ra phep, cu 6 giay mot lan
func _phep(id: String) -> void:
	_sig("i_" + id, hero["pos"], 0.0, 0.9, {"theo": true})
	_fx("vong", hero["pos"], 110.0, 0.5, {"col": Color("#ffd23f")})
	stats["phep"] = stats.get("phep", 0) + 1
	game.sfx("goi")
	match id:
		"da3": hero["armor"] = maxf(hero["armor"], 3.5)
		"dui4":
			for f in foes:
				_daze(f, 1.6)
		"kho4": hero["safe"] = maxf(hero["safe"], 1.4)
		"gay4":
			for f in foes.duplicate():
				if f.has("khien"):
					f.erase("khien")
					pop(Vector2(f["pos"]) + Vector2(0, -24), "Vỡ khiên!", Color("#ffe14d"), 1.0, 10)
				_hurt(f, 12.0, "Mộc", Vector2.ZERO)
		"dao4":
			for f in foes.duplicate():
				_hurt(f, 26.0, "Kim", (Vector2(f["pos"]) - Vector2(hero["pos"])).normalized() * 160.0)
		"ao4":
			hero["safe"] = maxf(hero["safe"], 1.2)
			for f in foes:
				f["cham"] = 4.0
		"ngoc4":
			for f in foes.duplicate():
				_hurt(f, 20.0, "Thủy", Vector2.ZERO)
			job["hp"] = minf(job["max"], job["hp"] + 12.0)
		"lac3":
			var near: Array = foes.duplicate()
			near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Vector2(a["pos"]).distance_to(hero["pos"]) < Vector2(b["pos"]).distance_to(hero["pos"]))
			for f in near.slice(0, 3):
				_fx("vong", f["pos"], 24.0, 0.3, {"col": Color("#8fd0ff")})
				_hurt(f, 30.0, "Kim", Vector2.ZERO)
		"nieu4":
			_heal(8.0)
			for f in foes.duplicate():
				if f["hp"] < f["max"] * 0.5 and not f.has("to"):
					foes.erase(f)
					pop(f["pos"], "No rồi, về thôi!", Color("#ffe9a8"), 1.4, 11)
		"dao4b": _heal(12.0)

func _next_wave() -> void:
	game.next_set()
	var w: Array = waves.pop_front()
	if v6.co() and job["kind"] != "cong" or v7.co() and job["kind"] != "thap" or v8.co() and job["kind"] != "hoabi" or v10.co() and job["kind"] != "laodo":      # viec chuong 6, 7 tu goi quai
		return
	if w.has("cocyem"):
		_dong_coc()
		return
	if w.has("chudong"):
		_moc_cay()
		return
	if cuoi():                      # truy binh duoi theo sau duoi ngua
		for i in w.size():
			_spawn(w[i], slide(Vector2(hero["pos"]) + Vector2(74.0 + 26.0 * (i % 2), 0), Vector2(0, (i - 1) * 24.0)))
		return
	for i in w.size():
		var k: String = w[i]
		var a := TAU * i / w.size() + randf()
		var p: Vector2 = hero["pos"] + Vector2.from_angle(a) * 130.0
		p = p.clamp(ROOM.position + Vector2(20, 20), ROOM.end - Vector2(20, 20))
		for _i in 30:
			if p.distance_to(hero["pos"]) >= 70.0 and not game.blocked(p) and can_reach(p):
				break
			p = Vector2(randf_range(ROOM.position.x + 20, ROOM.end.x - 20), randf_range(ROOM.position.y + 20, ROOM.end.y - 20))
		_spawn(k, grid.get_point_position(_cell(Vector2(job["nui"]) + Vector2(0, 44))) if k == "congcong" and job.has("nui") else (Vector2(job["thap"]) if k == "loiphong" and job.has("thap") else (Vector2(job["ra"]) if job.has("ra") else p)))
	if waves.is_empty() and job.has("tuong"):      # dot cuoi cua ai: tuong dan dau
		_spawn(job["tuong"], grid.get_point_position(_cell(Vector2(hero["pos"]) + Vector2(120.0 if hero["pos"].x < ROOM.get_center().x else -120.0, 0))))
		var f: Dictionary = foes[-1]
		f["to"] = 1.7
		f["name"] = job["ten_tuong"]
		f["max"] = clampf(roundf(f["max"] * 5.0), 420.0, 1100.0) if not job.has("nhan") else roundf(clampf(f["max"], 120.0, 700.0) * float(job["nhan"]))
		f["hp"] = f["max"]
		f["dmg"] = roundf(f["dmg"] * 1.25)
		f["r"] *= 1.4
		pop(Vector2(f["pos"]) + Vector2(0, -40), f["name"] + "!", Color("#ffb27a"), 2.0, 13)

# ---------- quai tim duong vong qua vat can ----------
var grid := AStarGrid2D.new()

func _grid() -> void:
	var a := Vector2i(int(ROOM.position.x) >> 3, int(ROOM.position.y + 7.0) >> 3)
	var b := Vector2i(int(ROOM.end.x) >> 3, int(ROOM.end.y + 7.0) >> 3)
	grid = AStarGrid2D.new()
	grid.region = Rect2i(a, b - a + Vector2i.ONE)
	grid.cell_size = Vector2(8, 8)
	grid.offset = Vector2(4, -3)      # tam o, tinh theo chan (blocked cong 7)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	var g: Array = game.maps[game.room]["solid"]
	for y in range(a.y, b.y + 1):
		for x in range(a.x, b.x + 1):
			if y < 0 or y >= g.size() or x < 0 or x >= g[0].length() or g[y][x] == "1":
				grid.set_point_solid(Vector2i(x, y))

# o trong gan nhat
func _cell(p: Vector2) -> Vector2i:
	var hi := grid.region.end - Vector2i.ONE
	var c := Vector2i(int(p.x) >> 3, int(p.y + 7.0) >> 3).clamp(grid.region.position, hi)
	for r in 7:
		for i in range(-r, r + 1):
			for j in range(-r, r + 1):
				var q := (c + Vector2i(i, j)).clamp(grid.region.position, hi)
				if maxi(absi(i), absi(j)) == r and not grid.is_point_solid(q):
					return q
	return c

func can_reach(p: Vector2) -> bool:
	return not grid.get_id_path(_cell(p), _cell(hero["pos"])).is_empty()

func clear_line(a: Vector2, b: Vector2) -> bool:
	var n := int(a.distance_to(b) / 6.0)
	for i in range(1, n):
		if game.blocked(a.lerp(b, float(i) / n)):
			return false
	return true

# huong di: thang neu trong, khong thi vong; tinh lai moi 0.3 giay
func _way(f: Dictionary, goal: Vector2) -> Vector2:
	if clock >= f.get("tinh", 0.0):
		f["tinh"] = clock + randf_range(0.25, 0.35)
		f["thang"] = clear_line(f["pos"], goal)
		f["loi"] = PackedVector2Array() if f["thang"] else grid.get_point_path(_cell(f["pos"]), _cell(goal))
	if f["thang"]:
		return (goal - Vector2(f["pos"])).normalized()
	var way: PackedVector2Array = f["loi"]
	while way.size() > 1 and (Vector2(f["pos"]).distance_to(way[0]) < 5.0 or Vector2(f["pos"]).distance_to(way[1]) < way[0].distance_to(way[1])):
		way.remove_at(0)
	f["loi"] = way
	return ((way[0] if way.size() > 0 else goal) - Vector2(f["pos"])).normalized()

# tu giai doan nao: nhan mau, nhan sat thuong
const LEN_TAY := [[6, 1.15, 1.15], [8, 1.35, 1.3], [12, 1.5, 1.45], [14, 1.7, 1.6], [17, 1.85, 1.7], [20, 2.0, 1.8], [23, 2.15, 1.9], [26, 2.3, 2.0], [29, 2.45, 2.1], [33, 2.6, 2.2], [36, 2.7, 2.25], [39, 2.8, 2.3], [42, 2.9, 2.35], [45, 3.0, 2.4], [48, 3.1, 2.45], [51, 3.2, 2.5]]

func _spawn(k: String, p: Vector2) -> void:
	var f: Dictionary = FOES[k].duplicate()
	f.merge({"kind": k, "pos": p, "max": f["hp"], "state": "rest", "t": randf_range(0.7, 1.3), "dir": Vector2.LEFT, "cho": 0.0, "dau": "", "dau_t": 0.0, "khung": 0.0, "flash": 0.0, "knock": Vector2.ZERO, "stun": 0.0, "sting": 0.0, "tick": 0.0, "did": false, "phase": 1, "n": 0, "stuck": 0.0, "move": "", "side": 1.0 if randf() < 0.5 else -1.0})
	if not game.training:
		var lv: Array = [1.0, 1.0]           # cang ve sau quai cang dai suc va danh dau hon
		for x in LEN_TAY:
			if int(game.st["stage"]) >= x[0]:
				lv = [x[1], x[2]]
		if f["ai"] in BOSS + ["truy"]:
			lv = [1.0, 1.15 if f["ai"] == "truy" else 1.35]
		elif f.has("duel"):
			lv = [maxf(lv[0], 1.7), minf(lv[1], 1.25)]
		if f["ai"] in BOSS:
			lv[0] *= minf(ap, 1.35)
		var kho: Array = game.pl.kho_them()
		lv = [lv[0] * kho[0], lv[1] * kho[1]]
		var cr: Array = game.cr.he_tran()
		if not cr.is_empty():
			lv = [lv[0] * cr[0], lv[1] * cr[1]]
		if not v9.lv(k).is_empty():             # vung san: he so theo bac vung, khong theo cot truyen
			lv = v9.lv(k)
		f["cap"] = game.capdo.cap_gd(int(game.st["stage"])) + 1 if f["ai"] in BOSS and f["ai"] != "sanb" else game.capdo.cap_vung(game.room)
		if f["ai"] == "sanb" and v9.dang_du > 0:
			f["cap"] = game.capdo.MAX
		var hc: float = game.capdo.he_quai(f["cap"])
		lv = [lv[0] * hc, lv[1] * hc]
		f["max"] = roundf(f["hp"] * lv[0])
		f["hp"] = f["max"]
		if game.troi.on and k in game.troi.AM:       # quai am manh ban dem, quai nang yeu ban dem
			lv[1] *= 1.2 if game.troi.is_night() else 0.9
			f["spd"] *= 1.1 if game.troi.is_night() else 1.0
		elif game.troi.on and k in game.troi.DUONG and game.troi.is_night():
			lv[1] *= 0.8
		f["dmg"] = roundf(f["dmg"] * lv[1])
	f["hp"] = float(f["hp"])
	if k == "thu5":                 # nam mau, nam he
		f["he"] = ["Kim", "Mộc", "Thủy", "Hỏa", "Thổ"].pick_random()
	game.rot.sinh(f)
	foes.append(f)
	game.lop.hien("hien_quai", p, 0.55, {"r": minf(f["r"], 30.0), "col": MAU_HE[f["he"]]})

func _end(won: bool) -> void:
	fighting = false
	foes.clear()
	dau_chan.clear()
	shots.clear()
	zones.clear()
	guests.clear()
	vang.clear()
	fx.clear()
	for k in ["guard", "armor", "safe", "stun", "ocs", "nhanh", "tro", "kiep", "bam", "gan", "dkr", "cao", "xuyen", "bao", "moc", "cau"]:
		hero[k] = 0.0
	telling = {}
	hoi = false
	hero["db"].clear()
	game.troi.strikes.clear()
	waves.clear()
	hero["hp"] = hero["max"]
	hero["state"] = ""
	freeze = 0.0
	job = {}
	carrying = false
	finished.emit(won)

# ---------- doi hinh ----------
func set_party(ids: Array) -> void:
	var cu := {}
	if _phong == game.room:         # van o vung nay thi ban dung dau cu de yen do
		for a in allies:
			if Vector2(a["pos"]).distance_to(hero["pos"]) < 150.0:
				cu[a["id"]] = a["pos"]
	else:
		vet.clear()
	_phong = game.room
	allies.clear()
	for i in mini(ids.size(), MAX_PARTY):
		var a: Dictionary = FRIENDS[ids[i]].duplicate()
		var sau := Vector2(hero["pos"]) + Vector2(-16 - 12 * i, 10)
		if game.blocked(sau):
			sau = hero["pos"]
		a.merge({"id": ids[i], "pos": cu.get(ids[i], sau), "wait": 0.5 + 0.3 * i, "lunge": 0.0, "to": Vector2.ZERO, "nghi": 0.8 + 0.5 * i, "cho": cu.get(ids[i], sau)})
		allies.append(a)

func call_friend(id: String) -> bool:
	if cuoi():
		return false
	if fighting and job.has("keo") and cds.get(id, 0.0) <= 0.0 and game.st["call"].has(id):      # goi ban toi keo go cung
		job["keo"] = 7.0
		stats["keo"] = stats.get("keo", 0) + 1
		if foes.is_empty():
			cds[id] = CALL_CD * (1.0 - game.g("goi") / 100.0)
			stats["calls"] += 1
			guests.append({"id": id, "pos": Vector2(job["pos"]) + Vector2(30, 14), "t": 1.6})
			pop(Vector2(job["pos"]) + Vector2(0, -26), "%s kéo cùng! Dô ta!" % FRIENDS[id]["name"], Color("#ffe9a8"), 1.4, 11)
			game.sfx("goi")
			return true
	if not fighting or foes.is_empty() or cds.get(id, 0.0) > 0.0 or not game.st["call"].has(id) or _nearest(hero["pos"], 999.0).is_empty():
		return false
	cds[id] = CALL_CD * (1.0 - game.g("goi") / 100.0)
	if game.st["call"].size() > 3:       # danh sach dai thi moi lan goi cach nhau 3 giay
		for k in game.st["call"]:
			cds[k] = maxf(cds.get(k, 0.0), 3.0)
	stats["calls"] += 1
	marking = true
	var d: Dictionary = FRIENDS[id]
	var target := _nearest(hero["pos"], 999.0)
	var at: Vector2 = Vector2(hero["pos"]) + Vector2(0, -26)
	match id:
		"coc": _rain(26.0)
		"cua":
			for f in foes:
				if f["hp"] > target["hp"] and not f["ai"] in ["yem", "re", "cay"]:
					target = f
			at = target["pos"] + Vector2(0, 18)
			target["stun"] = 3.0
			target["state"] = "rest"
			_hurt(target, 24.0, d["he"], Vector2.ZERO)
		"ong":
			for f in foes:
				f["sting"] = 4.0
		"gau":
			at = hero["pos"] + Vector2(0, 6)
			zones.append({"pos": at, "r": 78.0, "t": 0.0, "max": 0.0, "dmg": 0.0, "col": d["col"], "after": 0.35})
			for f in foes.duplicate():
				var v: Vector2 = f["pos"] - at
				if v.length() < 78.0 + f["r"]:
					_hurt(f, 34.0, d["he"], v.normalized() * 320.0)
			shake = 0.3
		"cop":
			at = target["pos"] + Vector2(-16, 0)
			_hurt(target, 62.0, d["he"], Vector2(120, 0))
			shake = 0.2
		_: _call2(id, d)
	v10.goi(id)
	marking = false
	guests.append({"id": id, "pos": at, "t": 1.1})
	game.am("g_" + d["he"], true)
	if hu.has_method("f_" + id) and not id in ["coc", "cua", "ong", "gau", "cop"]:
		_sig("f_" + id, hero["pos"], 90.0, 0.8)
	pop(at + Vector2(0, -26), "%s: %s!" % [d["name"], d["call"]], Color("#ffe9a8"), 1.4, 11)
	return true

# them trang thai xau; lan dau gap thi noi cach chua
func add_db(id: String, t: float) -> void:
	if not game.troi.on or game.training or not fighting or hero["hp"] <= 0.0 or hero["safe"] > 0.0:
		return
	if id == "bong" and (hero["db"].has("uot") or game.troi.id() in ["mua", "dong"]):
		pop(Vector2(hero["pos"]) + Vector2(0, -34), "Xèo! Lửa tắt", game.troi.XAU["uot"]["col"], 0.9, 9)
		return
	if id == "bong" and game.nang.deo("dua3"):
		return
	if id == "uot":
		hero["db"].erase("bong")
	var x: Dictionary = game.troi.XAU[id]
	if not hero["db"].has(id):
		var first: bool = not game.st["biet"].has("d_" + id)
		pop(Vector2(hero["pos"]) + Vector2(0, -34), x["ten"] + "!", x["col"], 1.1, 11)
		if first:
			game.st["biet"].append("d_" + id)
			game.notice = ["%s: %s." % [x["ten"], x["luat"]], 6.0]
	hero["db"][id] = maxf(t, hero["db"].get(id, 0.0))

func _heal(x: float) -> void:
	if hero["db"].has("doc"):
		x = roundf(x * 0.5)
	hero["hp"] = minf(hero["max"], hero["hp"] + x)
	pop(Vector2(hero["pos"]) + Vector2(0, -24), "+%d" % int(x), Color("#8fe08f"))

# cac ban o chuong 2 khi duoc goi
func _call2(id: String, d: Dictionary) -> void:
	match id:
		"son":
			for f in foes:
				f["cham"] = 5.0
			hero["armor"] = maxf(hero["armor"], 5.0)
		"giong":
			for f in foes.duplicate():
				_hurt(f, 46.0, d["he"], (Vector2(f["pos"]) - Vector2(hero["pos"])).normalized() * 220.0)
			shake = 0.3
		"lieu":
			hero["db"].clear()
			_heal(40.0)
			hero["armor"] = maxf(hero["armor"], 4.0)
		"tiem":
			_heal(25.0)
			for k in cds:
				if k != id:
					cds[k] = maxf(0.0, cds[k] - 4.0)
		"chu": hero["non"] = 2
		"tan":
			hero["db"].clear()
			hero["armor"] = maxf(hero["armor"], 8.0)
		"su": hero["nhanh"] = 6.0
		"ly":
			for f in foes:
				_daze(f, 2.0)
		"vua": hero["ocs"] = 6.0
		"my": _heal(65.0)
		"so":
			for f in foes:
				if Vector2(f["pos"]).distance_to(hero["pos"]) < 150.0 + f["r"]:
					_daze(f, 3.0)
		"tam":
			_heal(25.0)
			hero["kiep"] = 12.0
		"sanh":
			shots.clear()
			zones.clear()
			for f in foes:
				_daze(f, 3.0)
		"khoai":
			var mid: Vector2 = _nearest(hero["pos"], 999.0)["pos"]
			for f in foes.duplicate():
				if not f["ai"] in BOSS + ["truy"]:
					f["pos"] = slide(mid, Vector2.from_angle(randf() * TAU) * 12.0)
				_daze(f, 1.2)
				_hurt(f, 34.0, d["he"], Vector2.from_angle(randf() * TAU) * 90.0)
		"vong": hero["safe"] = maxf(hero["safe"], 3.0)
		"cuoi":
			hero["db"].clear()
			_heal(50.0)
		"hanh":
			hero["db"].clear()
			rice = maxi(rice, rice + 1 if game.training else mini(rice + 1, game.kho.phan()))      # them luot an, khong the an qua so phan dang co
			_heal(20.0)
		"tolich":
			hero["db"].clear()
			hero["bam"] = 0.0
			shots.clear()
			zones.clear()
			for f in foes:
				f["cham"] = 5.0
			hero["armor"] = maxf(hero["armor"], 5.0)
		"thandc":
			for f in foes:
				_daze(f, 1.0)
			hero["bao"] = 8.0
		"phuc": hero["gan"] = 12.0
		"nuong":
			var n: int = stats.get("tuphap", 0)
			stats["tuphap"] = n + 1
			pop(Vector2(hero["pos"]) + Vector2(0, -48), ["Pháp Vân: mây che!", "Pháp Vũ: mưa hồi!", "Pháp Lôi: sấm rền!", "Pháp Điện: chớp giật!"][n % 4], Color("#d8ccff"), 1.4, 11)
			match n % 4:
				0: hero["armor"] = maxf(hero["armor"], 7.0)
				1: _heal(50.0)
				2:
					for f in foes:
						_daze(f, 2.5)
				3:
					for f in foes.duplicate():
						_hurt(f, 44.0, d["he"], Vector2.ZERO)
		"mye":
			hero["db"].clear()
			hero["bam"] = 0.0
			for k in cds:
				if k != id:
					cds[k] = maxf(0.0, cds[k] - 8.0)
		"thuta": hero["bao"] = 8.0
		"damsan":
			var t := _nearest(hero["pos"], 999.0)
			hero["hp"] = maxf(1.0, hero["hp"] - 8.0)
			shake = 0.3
			_hurt(t, 125.0, d["he"], (Vector2(t["pos"]) - Vector2(hero["pos"])).normalized() * 260.0)
		"om":
			hero["nhanh"] = maxf(hero["nhanh"], 8.0)
			scd.clear()
			for a in allies:
				a["wait"] = 0.0
		"dit":
			var t := _nearest(hero["pos"], 999.0)
			for f in foes:
				if f["hp"] > t["hp"] and not f["ai"] in ["yem", "re", "cay"] and not f.has("bong"):
					t = f
			for i in 3:
				_hurt(t, 34.0, d["he"], Vector2.ZERO)
		"ailac":
			shake = 0.35
			for f in foes.duplicate():
				_hurt(f, 48.0, d["he"], Vector2(0, 300.0 if f["pos"].y > hero["pos"].y else -300.0))
		"dnoi": hero["moc"] = 10.0
		"tho":
			var ds: Array = foes.filter(func(f: Dictionary) -> bool: return not f["ai"] in BOSS + ["truy"])
			for i in ds.size():            # hai con mot cap: doi cho cho nhau roi danh nham
				if i % 2 == 1:
					var q: Vector2 = ds[i]["pos"]
					ds[i]["pos"] = ds[i - 1]["pos"]
					ds[i - 1]["pos"] = q
			for f in foes.duplicate():
				_daze(f, 2.0)
				_hurt(f, 24.0, d["he"], Vector2.ZERO)
		"nuoa":
			_heal(40.0)
			hero["tro"] = 40.0
		"khoaphu":
			hero["nhanh"] = maxf(hero["nhanh"], 7.0)
			for f in foes.duplicate():
				f["chay"] = 4.0
				_hurt(f, 20.0, d["he"], Vector2.ZERO)
		"tinhve":
			for i in 10:
				if not foes.is_empty():
					_hurt(foes.pick_random(), 15.0, d["he"], Vector2.ZERO)
		"daivu":
			for z in zones.duplicate():
				if z["dmg"] > 0.0:
					zones.erase(z)
			for f in foes.duplicate():
				f.erase("khien")
				f["cham"] = 5.0
				_hurt(f, 26.0, d["he"], Vector2.ZERO)
			v6.khoi_dong()
		"nguulang":
			_heal(20.0)
			hero["safe"] = maxf(hero["safe"], 2.0)
			if not job.get("kind", "") in ["qua", "thanh", "dan", "cotien", "kieu", "ngua", "sap", "duoi", "sau"]:
				var tot: Vector2 = hero["pos"]
				for i in 24:         # cho xa moi quai nhat
					var q := Vector2(randf_range(ROOM.position.x + 24, ROOM.end.x - 24), randf_range(ROOM.position.y + 24, ROOM.end.y - 24))
					var xa := func(z: Vector2) -> float: return foes.reduce(func(m: float, f: Dictionary) -> float: return minf(m, z.distance_to(f["pos"])), 999.0)
					if not game.blocked(q) and can_reach(q) and xa.call(q) > xa.call(tot):
						tot = q
				hero["pos"] = tot
			for f in foes.duplicate():
				_hurt(f, 22.0, d["he"], Vector2.ZERO)
		"manhkh":
			for f in foes.duplicate():
				f.erase("khien")
				_daze(f, 1.5)
				_hurt(f, 26.0, d["he"], Vector2.ZERO)
		"banha":
			hero["cao"] = 6.0
			for f in foes.duplicate():
				var w: Vector2 = Vector2(f["pos"]) - Vector2(hero["pos"])
				if w.length() < 110.0 + f["r"]:
					_hurt(f, 34.0, d["he"], w.normalized() * 260.0)
		"bachxa":
			for f in foes.duplicate():
				f["cham"] = 4.0
				_hurt(f, 40.0, d["he"], Vector2(260, 0))
			v7.dang_nuoc()
		"thien":
			shots.clear()
			for f in foes.duplicate():
				_daze(f, 2.2)
				_hurt(f, 20.0, d["he"], (Vector2(f["pos"]) - Vector2(hero["pos"])).normalized() * 380.0)
		"chungquy":
			for f in foes.duplicate():
				if not f["ai"] in BOSS + ["truy", "hoagia", "re", "chot"] and f["hp"] < f["max"] * 0.4 and not f.has("bong"):
					f["khungroi"] = true         # bat luon, khong de lai cau chuyen do
					f["khung"] = 0.0
					_hurt(f, 99999.0, d["he"], Vector2.ZERO)
				else:
					_hurt(f, 40.0, d["he"], Vector2.ZERO)
		"vuongthat":
			hero["xuyen"] = 5.0
			for f in foes:
				f["lo"] = maxf(f.get("lo", 0.0), 2.0)
		"vuongsinh":
			for f in foes.duplicate():
				_hurt(f, 18.0, d["he"], Vector2.ZERO)
				f["lo"] = maxf(f.get("lo", 0.0), 6.0)
			v8.lot_mat()
		"mato":
			hero["db"].clear()
			_heal(30.0)
			for f in foes:
				f["cham"] = 4.0
		"natra":
			var cu := {}
			for i in 8:
				var gan: Array = foes.filter(func(f: Dictionary) -> bool: return not is_same(f, cu))
				if gan.is_empty():
					gan = foes
				if gan.is_empty():
					break
				cu = gan[i % gan.size()]
				_daze(cu, 0.6)
				_hurt(cu, 16.0, d["he"], Vector2.ZERO)
		"ngokhong":
			var gan: Array = foes.duplicate()
			gan.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return Vector2(x["pos"]).distance_to(hero["pos"]) < Vector2(y["pos"]).distance_to(hero["pos"]))
			for i in 3:
				var f: Dictionary = gan[i % gan.size()]
				_daze(f, 1.4)
				_hurt(f, 42.0, d["he"], (Vector2(f["pos"]) - Vector2(hero["pos"])).normalized() * 120.0)
		"dongtan":
			for f in foes.duplicate():
				_daze(f, 4.0)
				_hurt(f, 12.0, d["he"], Vector2.ZERO)
		"khuongtn": hero["cau"] = 12.0
		"tramhuong":
			shake = 0.35
			for f in foes.duplicate():
				f.erase("khien")
				f["lo"] = maxf(f.get("lo", 0.0), 5.0)
				_hurt(f, 40.0, d["he"], (Vector2(f["pos"]) - Vector2(hero["pos"])).normalized() * 160.0)
		"thietquai":
			shots.clear()
			_heal(15.0)
			for f in foes:
				if f["state"] == "bao":
					f["state"] = "rest"
					f["t"] = 1.4
				f["cham"] = 3.0
		"thanhdanh":
			for i in 6:
				var t: Dictionary = _nearest(hero["pos"], 999.0) if i % 2 == 0 or foes.is_empty() else foes[randi() % foes.size()]
				if not t.is_empty():
					_daze(t, 0.7)
					_hurt(t, 17.0, d["he"], Vector2.ZERO)
		"duoinien":
			shake = 0.3
			for f in foes.duplicate():
				_daze(f, 0.6)
				_hurt(f, 36.0, d["he"], (Vector2(f["pos"]) - Vector2(hero["pos"])).normalized() * 460.0)
		"truongchi":
			for f in foes.duplicate():
				_daze(f, 3.0)
				_hurt(f, 14.0, d["he"], Vector2.ZERO)
		"chucanh":
			hero["safe"] = maxf(hero["safe"], 4.0)
			_heal(15.0)
		"moclan":
			for i in 3:
				var t := _nearest(hero["pos"], 999.0)
				if t.is_empty():
					break
				var v: Vector2 = (Vector2(t["pos"]) - Vector2(hero["pos"])).normalized().rotated((i - 1) * 0.35)
				for f in foes.duplicate():
					var w: Vector2 = Vector2(f["pos"]) - Vector2(hero["pos"])
					if w.dot(v) > 0.0 and absf(w.cross(v)) < 20.0 + f["r"]:
						_hurt(f, 30.0, d["he"], v * 200.0)
		"banco":
			shake = 0.35
			for f in foes.duplicate():
				_daze(f, 1.0)
				_hurt(f, 50.0, d["he"], Vector2(300.0 if f["pos"].x > hero["pos"].x else -300.0, 0))
		"haunghe":
			for i in 9:
				if not foes.is_empty():
					_hurt(foes[i % foes.size()], 17.0, d["he"], Vector2.ZERO)
		"hinhthien":
			hero["db"].clear()
			hero["bam"] = 0.0
			hero["armor"] = maxf(hero["armor"], 7.0)
			for f in foes.duplicate():
				var w: Vector2 = Vector2(f["pos"]) - Vector2(hero["pos"])
				if w.length() < 90.0 + f["r"]:
					_hurt(f, 46.0, d["he"], w.normalized() * 200.0)
		"congc":
			shake = 0.4
			for f in foes.duplicate():
				f.erase("khien")
				f["lo"] = 5.0
				_hurt(f, 42.0, d["he"], (Vector2(f["pos"]) - Vector2(hero["pos"])).normalized() * 240.0)

func _daze(f: Dictionary, t: float) -> void:
	if f.has("bong") or f["ai"] in ["yem", "re", "cay"]:
		return
	f["stun"] = maxf(f["stun"], t * (0.4 if f["ai"] in BOSS else 1.0))
	if not f["ai"] in BOSS:
		f["state"] = "rest"

func _rain(dmg: float) -> void:
	rain = 2.5
	shots.clear()
	for z in zones.duplicate():
		if z["dmg"] > 0.0:
			zones.erase(z)
	for f in foes.duplicate():
		_hurt(f, dmg, "Thủy", Vector2.ZERO)

func eat() -> void:
	if fighting and rice > 0 and hero["hp"] < hero["max"]:
		rice -= 1
		hero["db"].clear()        # com nong: khoi het moi trang thai xau
		hero["hp"] = minf(hero["max"], hero["hp"] + game.g("an"))
		_gear_fx("an", 0.9)
		game.lop.hien("an", hero["pos"], 1.1)
		if game.has("dao"):
			hero["safe"] = 2.0
		var dua: bool = game.nang.deo("dua3")
		var hoi_mau: float = game.g("an")
		game.kho.an_mot()
		rice = mini(rice, game.phep.phan_an())
		if dua:
			for f in foes:
				if f["kind"] == "han" and not f.has("quy"):
					f["stun"] = maxf(f["stun"], 2.0)
					f["state"] = "rest"
					rain = 1.5
					stats["khac"] = stats.get("khac", 0) + 1
					pop(Vector2(f["pos"]) + Vector2(0, -56), "Mát quá… Hạn Thần dịu lại!", Color("#ff9aa0"), 1.6, 12)
		pop(hero["pos"] + Vector2(0, -24), "+%d" % hoi_mau, Color("#8fe08f"))
		game.sfx("goi")

func pop(p: Vector2, s: String, c: Color, t := 0.7, size := 10) -> void:
	pops.append({"pos": p, "s": game.nv.doi(game.tien.theo_may(s)), "c": c, "t": t, "size": size})

func _nearest(p: Vector2, lim: float, skip := false) -> Dictionary:
	var best := {}
	for f in foes:
		if f["ai"] == "yem" and not dung_luot(f) or f["ai"] == "cay" or (f["ai"] == "re" and f["state"] != "xanh"):
			continue
		if skip and (f.has("xin") or f.get("khung", 0.0) > 0.0 or f.get("an", false) or f.get("vut", false)):
			continue      # ban dong hanh de danh con dang khung cho Khoi
		var d: float = p.distance_to(f["pos"]) - f["r"]
		if d < lim:
			lim = d
			best = f
	return best

# ---------- vong lap ----------
func step(dt: float) -> void:
	clock += dt
	for p in pops.duplicate():
		p["t"] -= dt
		p["pos"].y -= 18.0 * dt
		if p["t"] <= 0.0:
			pops.erase(p)
	shake = maxf(0.0, shake - dt)
	lien_t = maxf(0.0, lien_t - dt)
	if lien_t <= 0.0:
		lien = 0
	if hoi:
		return
	choi = maxf(0.0, choi - dt)
	if freeze > 0.0:
		freeze -= dt
		return
	rain = maxf(0.0, rain - dt)
	for k in cds:
		cds[k] = maxf(0.0, cds[k] - dt)
	for k in scd:
		scd[k] = maxf(0.0, scd[k] - dt * (0.6 if hero["db"].has("cong") else 1.0))
	for e in fx.duplicate():
		e["t"] -= dt
		if e["t"] <= 0.0:
			fx.erase(e)
	_hero(dt)
	if fighting:
		game.phep.nhip(dt)
	ally_hit = game.has("ban")
	in_ally = true
	_allies(dt)
	in_ally = false
	ally_hit = false
	if hoi:
		return
	if fighting:
		game.troi.battle(dt)
	if want_tell > 0.0 and not hoi and trong_duoc():
		_trong()
	if fighting and not hoi:
		_du_chan(dt)
	if fighting and not hoi and job.has("phep"):
		job["phep_t"] = job.get("phep_t", 3.0) - dt
		if job["phep_t"] <= 0.0:
			job["phep_t"] = 6.0
			_phep(job["phep"])
	if fighting and not hoi:
		_foes(dt)
		_shots(dt)
	for z in zones.duplicate():
		z["t"] -= dt
		if z["t"] <= 0.0:
			if not z.get("done", false):
				z["done"] = true
				if z["max"] > 0.0:
					game.lop.hien("no_dat", z["pos"], 0.4, {"r": z["r"], "col": z["col"]})
				if z["dmg"] > 0.0 and Vector2(hero["pos"]).distance_to(z["pos"]) < z["r"] + 4.0:
					hit_hero(z["dmg"], Vector2(hero["pos"]) - z["pos"], z.get("de", ""))
				if z.has("no") and fighting:            # qua dong vo thanh bon manh
					for i in 4:
						shots.append({"pos": z["pos"], "v": Vector2.from_angle(TAU * i / 4.0 + z["no"]) * 95.0, "dmg": roundf(z["dmg"] * 0.6), "t": 0.9, "de": "rechu"})
			z["after"] -= dt
			if z["after"] <= 0.0:
				zones.erase(z)
	for g in guests.duplicate():
		g["t"] -= dt
		if g["t"] <= 0.0:
			guests.erase(g)
	if fighting:
		match String(job.get("kind", "")):
			"ganh": _carry(dt)
			"hotong": _escort(dt)
			"yem": _yem(dt)
			"ngua": _ride(dt)
			"lua": _giu_lua(dt)
			"den": _giu_den(dt)
			"sap": _chay_sap(dt)
			"sau": _qua_sau(dt)
			"cay": _chu(dt)
			"lo", "duoi", "lap", "khoi", "chong", "chin", "nhip", "cong": v6.step(dt)
			"qua", "thanh", "dan", "cotien", "dotrang", "kieu", "tran", "thap": v7.step(dt)
			"domo", "soibong", "ganhcui", "batde", "nien", "guong", "hoabi": v8.step(dt)
			"denben", "thansen", "namngon", "mongke", "cauca", "khaison", "donhon", "laodo": v10.step(dt)
			"sanb":
				v9.step(dt)
				v9.sau_buoc()
			"long":
				if job.has("ngam"):
					_da_ngam(dt)
				_feathers()
			"giu":
				if job.has("re"):
					_roots(dt)
		if not fighting:
			return
		if hero["hp"] <= 0.0 or (job.get("kind", "") in ["giu", "hotong"] and job["hp"] <= 0.0):
			_end(false)
		elif job.get("kind", "") in ["ganh", "long", "hotong", "ngua", "lua", "den", "sap", "sau", "lo", "duoi", "lap", "khoi", "chong", "chin", "nhip", "qua", "thanh", "dan", "cotien", "dotrang", "kieu", "tran", "domo", "soibong", "ganhcui", "batde", "denben", "thansen", "namngon", "mongke", "cauca", "khaison", "donhon", "nien", "guong"]:
			pass
		elif foes.is_empty():
			if waves.is_empty():
				_end(true)
			else:
				if game.has("nieu"):
					rice = mini(game.phep.phan_an(), rice + 1)
				_next_wave()

# xe hoac thuyen chi di khi Khoi o gan va khong co quai sat ben
func _escort(dt: float) -> void:
	var p: Vector2 = job["pos"]
	var near: bool = p.distance_to(hero["pos"]) < 95.0
	var held: bool = foes.any(func(f: Dictionary) -> bool: return f.get("khung", 0.0) <= 0.0 and p.distance_to(f["pos"]) < 48.0)
	job["di"] = near and not held
	if job["di"]:
		if job.has("keo"):
			job["keo"] = maxf(0.0, job["keo"] - dt)
		var q := p.move_toward(job["b"], (36.0 if not job.has("keo") else (38.0 if job["keo"] > 0.0 else 11.0)) * dt)
		job["gone"] = job.get("gone", 0.0) + p.distance_to(q)
		job["pos"] = q
	var there: bool = Vector2(job["pos"]).distance_to(job["b"]) < 2.0
	if foes.is_empty():
		if waves.is_empty() and there:
			_end(true)
		elif not waves.is_empty() and (there or job.get("gone", 0.0) > 85.0):
			job["gone"] = 0.0
			_next_wave()

# nhat long ngong theo thu tu, bong duoi sau lung
func _feathers() -> void:
	var i: int = job["done"]
	if job.has("dot") and not foes.is_empty():
		return
	if job.has("dot") and i >= job["pts"].size():
		_end(true)
		return
	if i < job["pts"].size() and Vector2(hero["pos"]).distance_to(job["pts"][i]) < 16.0:
		job["done"] += 1
		_sig("i_ao4", hero["pos"], 0.0, 0.5)
		pop(Vector2(hero["pos"]) + Vector2(0, -24), "%d/%d" % [job["done"], job["pts"].size()], Color("#ffffff"), 1.0, 12)
		game.sfx("goi")
		if job.has("dot"):          # Tam hien ra mot kiep, bong ghen ghet xum lai
			pop(Vector2(job["pts"][i]) + Vector2(0, -36), job["loi"][i], Color("#ffe9a8"), 2.2, 11)
			var n := 0
			for k in job["dot"][i]:
				n += 1
				_spawn(k, grid.get_point_position(_cell(Vector2(job["pts"][i]) + Vector2.from_angle(TAU * n / job["dot"][i].size() + 0.5) * 84.0)))
		elif job["done"] >= job["pts"].size():
			_end(true)

# gio giat tren nui Vong Phu: 0 lang, 1 cay rap xuong, 2 giat
func gust() -> int:
	var t := fmod(clock, 6.5)
	return 0 if t < 3.8 else (1 if t < 5.0 else 2)

# re da bat len tung cai: re nao dang bat thi goc da yeu dan, Khoi dung len la xuong
func _roots(dt: float) -> void:
	job["bat_t"] = job.get("bat_t", 2.0) - dt
	if job["bat_t"] <= 0.0:
		job["bat_t"] = 3.2
		var down: Array = job["re"].filter(func(r: Dictionary) -> bool: return not r["bat"])
		if not down.is_empty():
			var r: Dictionary = down.pick_random()
			r["bat"] = true
			pop(Vector2(r["pos"]) + Vector2(0, -14), "Rễ bật!", Color("#ff9a7a"), 0.9, 10)
	for r in job["re"]:
		if r["bat"]:
			job["hp"] -= 2.4 * dt
			if Vector2(hero["pos"]).distance_to(r["pos"]) < 19.0:
				r["bat"] = false
				job["am"] = job.get("am", 0) + 1
				_fx("vong", r["pos"], 18.0, 0.3, {"col": Color("#8fe08f")})
				game.sfx("goi")

func low_tide() -> bool:
	return fmod(clock, 7.0) < 3.5

func _carry(dt: float) -> void:
	var at: Vector2 = hero["pos"]
	if not carrying and at.distance_to(job["a"]) < 18.0:
		carrying = true
		pop(at + Vector2(0, -24), job.get("lay", "Đầy nước, đi nào!"), Color("#9fe8ff"))
	elif carrying and at.distance_to(job["b"]) < 20.0 and job.has("trieu") and not low_tide():
		pop(at + Vector2(randf_range(-4, 4), -30), "Nước đang lên, đợi rút!", Color("#9fe8ff"), 0.06)
	elif carrying and job.has("che") and gust() == 2 and not job["che"].any(func(q: Vector2) -> bool: return at.distance_to(q) < 32.0):
		carrying = false
		pop(at + Vector2(0, -34), "Gió giật mất thư!", Color("#ff9a7a"), 1.2, 11)
		hero["knock"] = Vector2(-150, 40)
	elif carrying and at.distance_to(job["b"]) < 20.0:
		carrying = false
		job["done"] += 1
		pop(at + Vector2(0, -24), "%d/%d" % [job["done"], job["need"]], Color("#8fe08f"), 1.0, 13)
		game.sfx("goi")
		if job.has("cau"):
			pop(Vector2(job["b"]) + Vector2(0, -34), job["cau"][job["done"] - 1], Color("#ffe9a8"), 2.4, 10)
		if job["done"] >= job["need"]:
			_end(true)
			return
		if job.has("bs"):          # moi lan giao cho mot nguoi khac
			job["b"] = job["bs"][job["done"]]
	respawn -= dt
	if respawn <= 0.0 and foes.size() < 2:
		respawn = 9.0
		var at2 := Vector2(ROOM.end.x - 20, ROOM.position.y + 20)
		_spawn(job.get("quai", "nang"), at2 if can_reach(at2) else grid.get_point_position(_cell(job["b"])) + Vector2(0, -40))

func _hero(dt: float) -> void:
	if hero["stun"] > 0.0:
		hero["stun"] -= dt
		hero["knock"] = Vector2.ZERO
		hero["state"] = ""
		return
	for k in ["inv", "flash", "cd", "chain", "guard", "armor", "safe", "ocs", "nhanh", "kiep", "bam", "gan", "dkr", "cao", "xuyen", "bao", "moc", "cau"]:
		hero[k] = maxf(0.0, hero[k] - dt)
	want_atk = maxf(0.0, want_atk - dt)
	want_dodge = maxf(0.0, want_dodge - dt)
	var v := move.limit_length(1.0)
	var s: String = hero["state"]
	hero["t"] += dt * (game.phep.nhip_don() if s == "chem" else 1.0)
	want_sk_t = maxf(0.0, want_sk_t - dt)
	if want_sk_t > 0.0 and fighting and s in ["", "chem"] and cast(want_sk):
		want_sk_t = 0.0
		s = "chieu"
	if want_tell > 0.0:
		want_tell -= dt
		if s in ["", "chem"]:
			var q := can_tell()
			if not q.is_empty():
				want_tell = 0.0
				telling = q
				hero["state"] = "noi"
				hero["t"] = 0.0
				hero["dir"] = (Vector2(q["pos"]) - Vector2(hero["pos"])).normalized()
				s = "noi"
	if want_dodge > 0.0 and not s in ["ne", "chieu"] and hero["cd"] <= 0.0:
		want_dodge = 0.0
		hero["state"] = "ne"
		hero["t"] = 0.0
		hero["cd"] = 1.2 if hero["db"].has("lam") else 0.6
		if hero["bam"] > 0.0:
			hero["bam"] = 0.0
			pop(Vector2(hero["pos"]) + Vector2(0, -34), "Gỡ được rồi!", Color("#9fe8ff"), 0.8, 9)
		if hero["db"].erase("bong"):
			pop(Vector2(hero["pos"]) + Vector2(0, -34), "Dập lửa!", Color("#9fe8ff"), 0.8, 9)
		hero["nice"] = false
		if v != Vector2.ZERO:
			hero["dir"] = v.normalized()
		game.sfx("ne")
		game.lop.hien("ne", hero["pos"], 0.4, {"dir": hero["dir"], "k": clock})
		_gear_fx("ao", 0.6, false)
		s = "ne"
	var vel := Vector2.ZERO
	if s == "ne":
		vel = Vector2(hero["dir"]) * (310.0 if cuoi() else 270.0)
		if hero["t"] >= DODGE:
			hero["state"] = ""
	elif s == "noi":
		want_atk = 0.0
		if not foes.has(telling):
			hero["state"] = ""
		elif hero["t"] >= TELL:
			hero["state"] = ""
			_tell(telling)
	elif s == "chieu":
		vel = _skill(v)
	elif s == "chem":
		vel = Vector2(hero["dir"]) * (70.0 if hero["t"] < WIND + HIT else 0.0)
		if hero["t"] >= WIND and hero["t"] < WIND + HIT:
			_slash()
		if hero["t"] >= WIND + HIT + REST:
			hero["state"] = ""
			hero["chain"] = 0.35
	else:
		vel = v * (72.0 if carrying else 95.0) * (1.0 + game.g("toc") / 100.0) * (1.4 if hero["nhanh"] > 0.0 else (1.45 if game.tu.chay and not fighting else 1.0)) * game.cuoi.nhanh() * (0.8 if hero["db"].has("uot") else 1.0) * (0.5 if hero["bam"] > 0.0 else 1.0) * v10.cham()
		if job.get("lun", 0.0) > 0.0:
			vel *= 0.45
		if cuoi():
			vel = v * (178.0 if job["da"] > 0.0 else 138.0)
		if v != Vector2.ZERO:
			hero["dir"] = v.normalized()
		if (want_atk > 0.0 or (hold_atk and fighting)) and not carrying and not cuoi():
			want_atk = 0.0
			hero["combo"] = (int(hero["combo"]) + 1) % 3 if hero["chain"] > 0.0 else 0
			hero["state"] = "chem"
			hero["swung"] = false
			hero["t"] = 0.0
			hero["hit"] = []
			var f := _nearest(hero["pos"], game.phep.nham())
			if not f.is_empty():
				hero["dir"] = (Vector2(f["pos"]) - Vector2(hero["pos"])).normalized()
			elif mouse_aim:
				hero["dir"] = (get_local_mouse_position() - Vector2(hero["pos"])).normalized()
			mouse_aim = false
			game.sfx("vung")
	vel += hero["knock"]
	hero["knock"] = Vector2(hero["knock"]).move_toward(Vector2.ZERO, 900.0 * dt)
	hero["pos"] = slide(hero["pos"], vel * dt)
	for c in cols:
		var away: Vector2 = Vector2(hero["pos"]) - Vector2(c)
		if away.length() < 11.0:
			hero["pos"] = Vector2(c) + (away + Vector2(0.1, 0.0)).normalized() * 11.0

# di co va cham: thu tung truc de truot doc theo vat can
func slide(p: Vector2, d: Vector2) -> Vector2:
	var q := (p + Vector2(d.x, 0)).clamp(ROOM.position, ROOM.end)
	if not game.blocked(q) and not game.blocked(q + Vector2(signf(d.x) * 4.0, 0)):
		p = q
	q = (p + Vector2(0, d.y)).clamp(ROOM.position, ROOM.end)
	if not game.blocked(q) and not game.blocked(q + Vector2(0, signf(d.y) * 3.0)):
		p = q
	return p

# ---------- vo ----------
func mon() -> Dictionary:
	return MON.get(game.st.get("mon", ""), {})

func he_now() -> String:
	return mon().get("he", "Thổ")

# chieu da nhan theo bac cua mon dang dung
func sk_of(i: int) -> Dictionary:
	return game.nang.chieu(game.st["mon"], i)

func ready_sk(i: int) -> bool:
	if mon().is_empty() or not fighting or carrying or cuoi():
		return false
	return khi >= 100.0 if i == 3 else scd.get(i, 0.0) <= 0.0

func ask(i: int) -> void:
	want_sk = i
	want_sk_t = 0.25

func cast(i: int) -> bool:
	if i < 0 or not ready_sk(i):
		return false
	var m := mon()
	var sk: Dictionary = sk_of(i)
	if i == 3:
		khi = 0.0
		shake = 0.2
	else:
		scd[i] = sk["cd"] * (1.0 - game.g("hoi") / 100.0) * v9.pb.leo.hoi()
	stats["sk"][sk["ten"]] = stats["sk"].get(sk["ten"], 0) + 1
	hero["state"] = "chieu"
	hero["t"] = 0.0
	hero["k"] = 0
	hero["hit"] = []
	hero["sk"] = sk
	hero["sid"] = game.st["mon"] + str(i)
	hero["big"] = i == 3
	var f := _nearest(hero["pos"], maxf(60.0, sk["r"]))
	if not f.is_empty() and not (sk["kind"] == "luot" and move != Vector2.ZERO):
		hero["dir"] = (Vector2(f["pos"]) - Vector2(hero["pos"])).normalized()
	elif move != Vector2.ZERO:
		hero["dir"] = move.normalized()
	if i == 3 or sk["kind"] in ["luot", "quat", "lien"]:
		hero["safe"] = 0.12 + _len(sk)
	if sk["kind"] == "the":
		hero["guard"] = 0.9
	if sk["kind"] == "luot":
		_sig("s_" + hero["sid"], hero["pos"], 0.0, 0.55)
		hero["trail"] = fx[-1]
	if int(sk.get("bac", 1)) >= 3:
		_sig("linh_hien", hero["pos"], 0.0, 1.3 if i == 3 else 0.8, {"mon": game.st["mon"], "to": 1.75 if i == 3 else 1.15, "theo": true})
	if i == 3:
		game.lop.tren_man("tuyet", 0.75, {"col": m["col"], "chu": sk["ten"]})
	_gear_fx("bua", 0.7)
	if i == 3:                    # hai chiec nhan chi sang luc ra tuyet chieu, cho do roi
		_gear_fx("nhan", 0.9)
		_gear_fx("nhan2", 0.9)
	pop(Vector2(hero["pos"]) + Vector2(0, -30), sk["ten"] + "!", m["col"], 0.9 if i < 3 else 1.6, 10 if i < 3 else 14)
	game.am("k_%s%d" % [game.st["mon"], i], i == 3)
	if i == 3 and game.has("vuot"):
		game.am("p_vuot", true)
	game.phep.ra_chieu(i)
	return true

func _gap(sk: Dictionary) -> float:
	return 0.16 if sk["kind"] == "lien" else 0.13

func _len(sk: Dictionary) -> float:
	return {"luot": 0.22, "the": 0.9}.get(sk["kind"], 0.10 + _gap(sk) * int(sk.get("n", 1)) + 0.12)

func _skill(v: Vector2) -> Vector2:
	var sk: Dictionary = hero["sk"]
	var kind: String = sk["kind"]
	if hero["t"] >= _len(sk) or (kind == "the" and hero["guard"] <= 0.0):
		hero["state"] = ""
		hero["guard"] = 0.0
		if kind == "luot":
			_vang(hero["pos"], sk)
		return Vector2.ZERO
	if kind == "luot":
		hero["trail"]["r"] = Vector2(hero["trail"]["pos"]).distance_to(hero["pos"])
		for f in foes.duplicate():
			if not hero["hit"].has(f) and Vector2(f["pos"]).distance_to(hero["pos"]) < f["r"] + 16.0:
				hero["hit"].append(f)
				_strike(f, sk, Vector2(hero["dir"]).orthogonal() * 90.0)
		return Vector2(hero["dir"]) * float(sk["r"]) / 0.22
	if kind == "the":
		return Vector2.ZERO
	while hero["k"] < int(sk.get("n", 1)) and hero["t"] >= 0.10 + _gap(sk) * hero["k"]:
		hero["k"] += 1
		_blow(sk)
	return v * 25.0

func _strike(f: Dictionary, sk: Dictionary, knock := Vector2.ZERO) -> void:
	if sk.has("stun"):
		_daze(f, sk["stun"])
	if not hero["big"]:
		gain(3.0)
	freeze = maxf(freeze, 0.04)
	marking = true
	_hurt(f, power(f, sk["dmg"]), he_now(), knock)
	marking = false

func _area(at: Vector2, r: float, sk: Dictionary, skip := {}) -> void:
	for f in foes.duplicate():
		var v: Vector2 = f["pos"] - at
		if f != skip and v.length() < r + f["r"]:
			_strike(f, sk, v.normalized() * sk.get("knock", 0.0))

# hieu ung rieng (ve tren cung): fn = ten ham trong hieuung.gd; theo = di theo Khoi
func _sig(fn: String, at: Vector2, r: float, t := 0.45, more := {}) -> void:
	var m := {"fn": fn, "n": hero["k"], "theo": false}
	if fn.begins_with("s_"):
		m["bac"] = int(hero["sk"].get("bac", 1))
	m.merge(more, true)
	_fx("rieng", at, r, t, m)
	stats["hu"][fn] = stats["hu"].get(fn, 0) + 1

# do Quy va Than cua mot o phat hieu ung
func _gear_fx(o: String, t := 0.55, stay := true) -> void:
	var id: String = game.st["wear"][o]
	if id != "" and game.DO.all[id]["cap"] >= 3:
		game.phep.sang_do(id, t, stay)
		if o == "vu":
			game.am(game.phep.tieng(id))
		elif o == "bua" or (stay and not o in ["nhan", "nhan2"]):
			game.am("p_" + o)

func _fx(kind: String, at: Vector2, r: float, t := 0.25, more := {}) -> void:
	var e := {"kind": kind, "pos": at, "dir": hero["dir"], "r": r, "t": t, "max": t, "col": mon().get("col", Color.WHITE)}
	e.merge(more, true)
	fx.append(e)

func _blow(sk: Dictionary) -> void:
	var p: Vector2 = hero["pos"]
	var d: Vector2 = hero["dir"]
	if not sk["kind"] in ["quat", "lien"]:
		_sig("s_" + hero["sid"], p, sk["r"], 0.7 if sk["kind"] == "ho" else (0.6 if hero["big"] else 0.42))
	match String(sk["kind"]):
		"non":
			_fx("non", p, sk["r"], 0.2, {"arc": sk["arc"], "side": 1.0 if hero["k"] % 2 else -1.0})
			for f in foes.duplicate():
				var v: Vector2 = f["pos"] - p
				if v.length() < sk["r"] + f["r"] and (v.length() < f["r"] + 4.0 or absf(d.angle_to(v)) < sk["arc"]):
					_strike(f, sk, v.normalized() * sk.get("knock", 0.0))
		"vong":
			_fx("vong", p, sk["r"], 0.3)
			_area(p, sk["r"], sk)
		"dai":
			_fx("dai", p, sk["r"], 0.16, {"w": sk["w"]})
			for f in foes.duplicate():
				var q := Geometry2D.get_closest_point_to_segment(f["pos"], p, p + d * float(sk["r"]))
				if d.dot(Vector2(f["pos"]) - p) > -4.0 and q.distance_to(f["pos"]) < sk["w"] + f["r"]:
					_strike(f, sk, d * sk.get("knock", 0.0))
		"hut":
			_fx("hut", p, sk["r"], 0.35)
			for f in foes.duplicate():
				var v: Vector2 = p - f["pos"]
				if v.length() < sk["r"] + f["r"]:
					_strike(f, sk)
					if foes.has(f) and f["ai"] != "boss":
						f["knock"] = v.normalized() * sqrt(maxf(0.0, v.length() - 26.0) * 1400.0)
		"quat":
			var f := _nearest(p, sk["r"])
			if f.is_empty():
				return
			var land: Vector2 = Vector2(f["pos"]) + d * 55.0
			f["air"] = 0.35
			f["stun"] = maxf(f["stun"], 0.4 if f["ai"] == "boss" else 1.2)
			_strike(f, sk)
			if foes.has(f) and f["ai"] != "boss":
				f["state"] = "rest"
				f["knock"] = d * 280.0
			shake = 0.25
			var boom: float = sk.get("boom", 34.0)
			_fx("vong", land, boom, 0.35)
			_sig("s_" + hero["sid"], land, boom, 0.9 if hero["big"] else 0.55)
			_area(land, boom, {"dmg": (45.0 if hero["big"] else 22.0) * game.nang.DAU[int(sk.get("bac", 1))], "knock": 120.0, "stun": sk.get("stun", 0.4)}, f)
		"ho":
			hero["hp"] = minf(hero["max"], hero["hp"] + sk["heal"])
			hero["armor"] = 5.0
			_fx("vong", p, 30.0, 0.5)
			pop(p + Vector2(0, -20), "+%d" % sk["heal"], Color("#8fe08f"))
		"lien":
			var near: Array = foes.filter(func(x: Dictionary) -> bool: return p.distance_to(x["pos"]) < sk["r"])
			if near.is_empty():
				return
			var f: Dictionary = near[hero["k"] % near.size()]
			var at: Vector2 = Vector2(f["pos"]) + Vector2.from_angle(hero["k"] * 2.4) * (f["r"] + 12.0)
			at = at.clamp(ROOM.position, ROOM.end)
			if not game.blocked(at):
				hero["pos"] = at
			hero["dir"] = (Vector2(f["pos"]) - Vector2(hero["pos"])).normalized()
			_fx("non", hero["pos"], 34.0, 0.2, {"arc": 1.0, "side": 1.0})
			_sig("s_" + hero["sid"], f["pos"], 34.0, 0.4)
			_strike(f, sk)
	if hero["k"] >= int(sk.get("n", 1)):
		_vang(p + d * float(sk["r"]) * 0.6 if sk["kind"] == "dai" else (p if sk["kind"] in ["non", "vong", "hut", "ho"] else Vector2(hero["pos"]) + d * 30.0), sk)

# bac Thong Than: chieu xong con de lai mot vong du chan
func _vang(at: Vector2, sk: Dictionary) -> void:
	if int(sk.get("bac", 1)) >= 3:
		vang.append({"pos": at, "r": clampf(float(sk["r"]) * 0.75, 40.0, 95.0), "dmg": maxf(14.0, float(sk["dmg"]) * 0.35), "t": 0.32, "mon": game.st["mon"]})

func _du_chan(dt: float) -> void:
	for v in vang.duplicate():
		v["t"] -= dt
		if v["t"] > 0.0:
			continue
		vang.erase(v)
		_sig("vang", v["pos"], v["r"], 0.5, {"mon": v["mon"]})
		stats["vang"] = stats.get("vang", 0) + 1
		for f in foes.duplicate():
			if Vector2(f["pos"]).distance_to(v["pos"]) < v["r"] + f["r"]:
				_hurt(f, power(f, v["dmg"]), he_now(), Vector2.ZERO)

func _slash() -> void:
	var last: bool = hero["combo"] == 2
	var wide: bool = last and game.has("tre")
	if not hero["swung"]:
		hero["swung"] = true
		_gear_fx("vu", 0.35, false)
		game.phep.ra_don(last)
		if wide:
			_fx("vong", hero["pos"], 60.0, 0.2, {"col": Color("#f0d050")})
			game.am("p_tre", true)
	var vk: Dictionary = game.phep.kieu()
	for f in game.phep.xep_gan(foes.duplicate()):
		if hero["hit"].has(f) or not foes.has(f) or not game.phep.trong_tam(f, last, wide):
			continue
		var v: Vector2 = f["pos"] - hero["pos"]
		hero["hit"].append(f)
		gain(2.5)
		hits += 1
		_hurt(f, power(f, (21.0 if last else 12.0) * float(vk.get("dau", 1.0))), he_now(), v.normalized() * (210.0 if last else 110.0) * float(vk.get("day", 1.0)))
		game.phep.trung(f)
		freeze = maxf(freeze, 0.10 if last else 0.05)
		if last:
			shake = 0.12
		if hits % 5 == 0 and game.has("set"):
			_thunder()

func _thunder() -> void:
	var near: Array = foes.duplicate()
	near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Vector2(a["pos"]).distance_to(hero["pos"]) < Vector2(b["pos"]).distance_to(hero["pos"]))
	for f in near.slice(0, 3):
		_fx("set", f["pos"], 0.0, 0.3)
		_hurt(f, 26.0, "Kim", Vector2.ZERO)
	stats["set"] = stats.get("set", 0) + 1
	game.am("p_set", true)

func _hurt(f: Dictionary, dmg: float, he: String, knock: Vector2) -> void:
	if not foes.has(f):
		return
	if f.has("bong"):
		if fmod(clock, 0.5) < 0.05:
			pop(Vector2(f["pos"]) + Vector2(0, -20), "Chém không trúng! Chạy đi!", Color("#c9b8ff"))
		return
	if f.has("quy"):
		return
	if f.has("xin"):                # mat troi cuoi cung xin tha
		v6.danh_con_cuoi(f)
		return
	if v7.co():
		var k7: float = v7.nhan(f)
		if k7 < 0.0:
			return
		dmg *= k7
	if v8.co():
		var k8: float = v8.nhan(f)
		if k8 < 0.0:
			return
		dmg *= k8
	if v10.co():
		var k10: float = v10.nhan(f)
		if k10 < 0.0:
			return
		dmg *= k10
	if f["ai"] == "chot":
		knock = Vector2.ZERO
	if v9.co():
		var k9: float = v9.nhan(f)
		if k9 < 0.0:
			return
		dmg *= k9
	if f["ai"] == "yem":
		knock = Vector2.ZERO
		if not dung_luot(f):
			if hero["state"] == "chem" and not in_ally:
				_sai_coc()
			return
	if f["ai"] == "cay":
		if hero["state"] == "chem" and not in_ally and clock > job.get("nhac", 0.0):
			job["nhac"] = clock + 1.6
			pop(Vector2(hero["pos"]) + Vector2(0, 34), "Thân cứng như đồng! Chém RỄ XANH!", Color("#ffd86a"), 1.4, 11)
		return
	if f["ai"] == "re":
		knock = Vector2.ZERO
		if f["state"] == "an":
			return
		if f["state"] == "do":
			dmg *= 0.2
			if hero["state"] == "chem" and not in_ally and clock > job.get("nhac", 0.0):
				job["nhac"] = clock + 1.6
				pop(Vector2(f["pos"]) + Vector2(0, -40), "Rễ ĐỎ còn cứng! Né đã!", Color("#ff9a7a"), 1.1, 10)
	if job.get("kind", "") == "lua" and f["kind"] == "bongr":
		dmg *= 1.5 if trong_lua(f["pos"]) else 0.6
	if f.get("vut", false) or (f.get("an", false) and in_ally):
		return              # dang bay tit tren cao, hoac dang tang hinh: ban dong hanh khong thay
	if f.get("an", false):
		f["an"] = false
		f["state"] = "rest"
		f["t"] = 0.6
		f["stun"] = 2.0
		stats["lo"] = stats.get("lo", 0) + 1
		pop(Vector2(f["pos"]) + Vector2(0, -60), "Lộ rồi!", Color("#8fe08f"), 1.4, 13)
	if f["state"] == "siet" and in_ally:
		f["siet"] -= 1.6
	if f["state"] == "dap" and not in_ally and hero["state"] in ["chem", "chieu"]:     # gai cua ao giap khong tinh
		f["state"] = "rest"
		f["t"] = 0.8
		f["stun"] = 3.0
		f["nga"] = 3.0
		shake = 0.25
		stats["roi"] = stats.get("roi", 0) + 1
		pop(Vector2(f["pos"]) + Vector2(0, -56), "Gãy cánh, RƠI RỒI! Chém đi!", Color("#8fe08f"), 1.8, 13)
	if f.get("khung", 0.0) > 0.0 and (in_ally or KHUNG - f["khung"] < 0.35):
		return              # vua khung thi chua the bi chem tan ngay, va ban khong cuop don
	if ally_hit:
		dmg *= 1.4
	if in_ally:
		dmg *= v9.pb.leo.ban()
	if f.get("lo", 0.0) > 0.0:
		dmg *= 1.25
	if f.get("nga", 0.0) > 0.0:
		dmg *= 2.0          # dang nga: danh dau gap doi
	if f.has("khien") and f["stun"] <= 0.0 and f["state"] != "rest" and hero["xuyen"] <= 0.0:
		var side: Vector2 = -knock if knock != Vector2.ZERO else Vector2(hero["pos"]) - Vector2(f["pos"])
		if Vector2(f["dir"]).dot(side) > 0.0:
			dmg *= 0.25
			knock *= 0.3
			pop(Vector2(f["pos"]) + Vector2(0, -26), "Khiên đỡ! Vòng ra sau!", Color("#ffd8a8"), 0.5, 8)
	var m := mult(he, f["he"])
	if job.get("kind", "") == "lo":        # da nam mau: he khac moi an thua
		m = v6.he_khac(he, f["he"])
	var d := roundf(dmg * m * game.troi.boost(he) * randf_range(0.92, 1.08))
	f["hp"] -= d
	if f["ai"] == "re":              # chem re la rut mau ca cay
		f["hp"] = f["max"]
		var c := than_cay()
		c["hp"] -= d
		stats["re"] = stats.get("re", 0.0) + d
	if not f["ai"] in BOSS:
		f["flash"] = 0.09
	elif dmg >= 20.0 and f["ai"] != "thap":      # thap to qua, chop trang ca toa thi loa mat
		f["flash"] = 0.05
	if not f["ai"] in BOSS:
		f["knock"] = knock * (0.4 if f["r"] > 12.0 else 1.0)
	pop(Vector2(f["pos"]) + Vector2(randf_range(-6, 6), -f["r"] - 6), str(int(d)) + ("!" if m > 1.0 else ""), Color("#ffd23f") if m > 1.0 else Color.WHITE)
	if not in_ally:
		lien += 1
		lien_t = 2.2
		game.lop.hien("trung", Vector2(f["pos"]) - Vector2(hero["dir"]) * f["r"] * 0.5, 0.2, {"g": hits * 1.3, "col": Color("#ffd23f") if m > 1.0 else Color.WHITE})
	game.sfx("trung")
	if f["hp"] <= 0.0 and f.has("day") and not f.has("lai"):
		f["lai"] = true
		f["hp"] = f["max"] * 0.45
		f["nga"] = 2.2
		f["stun"] = 2.2
		f["state"] = "rest"
		pop(f["pos"], "rã ra, sắp dậy!", Color("#e0c08a"))
		return
	if f["ai"] == "re":
		var c := than_cay()
		if c["hp"] <= 0.0:
			if game.training:
				foes.clear()
			else:
				_kneel(c)
			return
		var n: int = 3 if c["hp"] < c["max"] * 0.36 else (2 if c["hp"] < c["max"] * 0.7 else 1)
		if n > c["phase"]:
			c["phase"] = n
			_noi_gian(c)
			_doi_hoi(n)
		return
	if marking:
		_mark(f, he)
	elif in_ally and f["cho"] <= 0.0 and f["dau_t"] <= 0.0:
		f["dau"] = he            # don thuong cua ban: chi de dau khi quai chua co dau nao
		f["dau_t"] = 4.0
	if f["ai"] == "yem" and f["hp"] <= 0.0 and f["stt"] < 7:
		_nho(f)
		return
	if f["ai"] == "sanb" and f["hp"] <= 0.0:
		v9.ha(f)
		return
	if f["ai"] in BOSS and f["hp"] <= 0.0 and not game.training:
		_kneel(f)
		return
	if KE.has(f["kind"]) and not job.get("kind", "") in ["lo", "thanh"] and not f.has("khungroi") and f["hp"] < f["max"] * 0.25:
		f["khungroi"] = true
		f["khung"] = KHUNG
		f["hp"] = maxf(1.0, f["hp"])
		f["state"] = "rest"
		f["stun"] = 0.0
		f["t"] = 1.0
		stats["khung"] = stats.get("khung", 0) + 1
		return
	if f["hp"] <= 0.0:
		foes.erase(f)
		game.rot.ha(f)
		game.phep.ha()
		v9.meo_chet(f)
		if job.get("kind", "") == "lo":
			v6.roi_da(f)
		elif job.get("kind", "") == "chin":
			job["done"] += 1
		pop(f["pos"], "chịu rồi!" if f.has("duel") else "tan!", Color("#c9c9d6"))
		game.lop.hien("tan", f["pos"], 0.6, {"kind": "" if f.has("duel") else f["kind"], "r": minf(f["r"], 26.0), "he": f["he"], "col": MAU_HE[f["he"]]})
		if foes.is_empty() and waves.is_empty() and job.is_empty() and not game.training:
			game.lop.cham = 0.35
			game.lop.tren_man("ha_xong", 0.35)
		return
	var pha0: int = f.get("phase", 1)
	if f["ai"] == "boss":
		_boss_phase(f)
	elif f["ai"] == "ke":
		_ke_phase(f)
	elif f["ai"] in ["chan", "bang"]:
		_phase3(f)
	elif f["ai"] == "cong":
		v6.pha(f)
	elif f["ai"] == "thap":
		v7.pha(f)
	elif f["ai"] == "hoabi":
		v8.pha(f)
	elif f["ai"] == "laodo":
		v10.pha(f)
	elif f["ai"] == "sanb":
		v9.pha(f)
	if f.get("phase", 1) != pha0:
		_noi_gian(f)

func _noi_gian(f: Dictionary) -> void:
	game.am("b_" + f["kind"], true, 0.86)
	game.am("no")
	game.lop.hien("noi_gian", f["pos"], 0.9, {"r": minf(f["r"], 30.0), "he": f["he"], "col": MAU_HE[f["he"]]})

# con quai gan nhat dang khung ma Khoi ke not duoc
func can_tell() -> Dictionary:
	var best := {}
	var lim := TELL_R
	if carrying or hero["stun"] > 0.0 or cuoi():
		return best
	for f in foes:
		var d: float = Vector2(hero["pos"]).distance_to(f["pos"]) - f["r"]
		if f.get("khung", 0.0) > 0.0 and d < lim:
			lim = d
			best = f
	return best

func _tell(f: Dictionary) -> void:
	foes.erase(f)
	game.rot.ha(f)
	told += 1
	stats["ke"] = stats.get("ke", 0) + 1
	hero["db"].erase("via")
	# chuyen ke ban dem am long hon
	hero["hp"] = minf(hero["max"], hero["hp"] + (10.0 if game.troi.is_night() else 6.0) * (0.5 if hero["db"].has("doc") else 1.0))
	khi = minf(100.0, khi + 20.0)
	_sig("k_noi", f["pos"], 40.0, 0.9)
	var w: float = game.font.get_string_size(KE[f["kind"]], HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x / 2.0
	pop(Vector2(clampf(f["pos"].x, game.cam.x + w + 8.0, game.cam.x + 472.0 - w), f["pos"].y - 14.0), KE[f["kind"]], Color("#ffe9a8"), 2.2, 10)
	game.sfx("goi")

func _kneel(f: Dictionary) -> void:
	f["hp"] = 1.0
	f["quy"] = true
	f["an"] = false
	f["vut"] = false
	f["flash"] = 0.0
	f["bayc"] = false
	f["stun"] = 0.0
	hero["hp"] = maxf(1.0, hero["hp"])
	hero["safe"] = 2.0
	foes.assign([f])
	shots.clear()
	zones.clear()
	hoi = true
	game.lop.hien("quy", f["pos"], 2.6)
	asked.emit(f)

# Khoi tra loi xong: dung thi boss tan, sai thi no dung day voi 20% mau
func answer(f: Dictionary, right: bool) -> void:
	hoi = false
	f.erase("quy")
	if right:
		foes.erase(f)
		game.rot.cuoi = f["pos"]
		_sig("k_noi", f["pos"], 90.0, 1.2)
		game.lop.hien("hoa_giai", f["pos"], 2.4, {"kind": f["kind"]})
		return
	f["hp"] = roundf(f["max"] * 0.2)
	f["state"] = "rest"
	f["t"] = 1.0
	hero["safe"] = 1.5
	shake = 0.3
	if f["ai"] == "cay":
		job["nt"] = 1.0
		job["giu"] = 0.0
		_moc_re()

func _mark(f: Dictionary, he: String) -> void:
	if f.get("cho", 0.0) > 0.0:
		return
	if f.get("dau_t", 0.0) > 0.0 and SINH[f["dau"]] == he:
		f["dau_t"] = 0.0
		f["cho"] = 3.0
		_burst(f, he)
	else:
		f["dau"] = he
		f["dau_t"] = 4.0

func _burst(f: Dictionary, he: String) -> void:
	stats["no"] = stats.get("no", {})
	stats["no"][NO[he]] = stats["no"].get(NO[he], 0) + 1
	pop(Vector2(f["pos"]) + Vector2(0, -f["r"] - 20), NO[he] + "!", MAU_HE[he], 1.2, 12)
	_sig({"Hỏa": "n_hoa", "Thổ": "n_tho", "Kim": "n_kim", "Thủy": "n_thuy", "Mộc": "n_moc"}[he], f["pos"], 34.0, 0.6)
	match he:
		"Hỏa":
			for g in foes:
				if g == f or Vector2(g["pos"]).distance_to(f["pos"]) < (84.0 if game.troi.id() == "gio" else 48.0) + g["r"]:
					g["chay"] = 3.0
		"Thổ": hero["tro"] = 20.0
		"Kim": f["lo"] = 5.0
		"Thủy": f["suong"] = 3.0
		"Mộc":
			if choi <= 0.0:          # quet trung ca bay thi cung chi hoi mot lan
				choi = 1.0
				_heal(8.0)

# de: loai quai (de biet gay trang thai gi) hoac "te" khi bi set danh
func hit_hero(dmg: float, from: Vector2, de := "") -> void:
	if hero["hp"] <= 0.0:
		return
	if hero["state"] == "ne" and hero["t"] <= DODGE_SAFE:
		if not hero["nice"]:
			hero["nice"] = true
			stats["dodged"] += 1
			gain(15.0)
			game.phep.ne_dep()
			v9.pb.leo.ne()
			if game.has("lach"):
				hero["hp"] = minf(hero["max"], hero["hp"] + 8.0)
			pop(Vector2(hero["pos"]) + Vector2(0, -24), "Né đẹp!", Color("#9fe8ff"))
			for k in cds:
				cds[k] = maxf(0.0, cds[k] - 2.0)
		return
	if hero["safe"] > 0.0:
		return
	if hero["guard"] > 0.0:
		var sk: Dictionary = hero["sk"]
		hero["guard"] = 0.0
		hero["safe"] = 0.5
		gain(15.0)
		pop(Vector2(hero["pos"]) + Vector2(0, -24), "Phản đòn!", mon()["col"], 1.0, 13)
		_fx("vong", hero["pos"], sk["r"], 0.3)
		_sig("s_" + hero["sid"], hero["pos"], sk["r"], 0.55)
		_area(hero["pos"], sk["r"], sk)
		_vang(hero["pos"], sk)
		stats["counter"] = stats.get("counter", 0) + 1
		shake = 0.15
		return
	if hero["inv"] > 0.0:
		return
	if hero["non"] > 0:
		hero["non"] -= 1
		hero["inv"] = 0.6
		pop(Vector2(hero["pos"]) + Vector2(0, -24), "Nón che!", Color("#fff0b0"), 1.0, 12)
		_sig("f_chu", hero["pos"], 40.0, 0.5)
		return
	if hero["ocs"] > 0.0:
		_sig("f_vua", hero["pos"], 60.0, 0.5)
		for f in foes.duplicate():
			var w: Vector2 = Vector2(f["pos"]) - Vector2(hero["pos"])
			if w.length() < 60.0 + f["r"]:
				_hurt(f, 24.0, "Thổ", w.normalized() * 240.0)
		hero["inv"] = 0.4
		return
	if game.phep.do_het():
		return
	dmg *= game.phep.nhe()
	if hero["armor"] > 0.0:
		dmg = roundf(dmg * 0.5)
	dmg = maxf(1.0, roundf(dmg * (1.0 - game.g("do") / 100.0)))
	if hero["tro"] > 0.0:
		var eat_up := minf(dmg, hero["tro"])
		hero["tro"] -= eat_up
		dmg -= eat_up
		pop(Vector2(hero["pos"]) + Vector2(0, -34), "Tro đỡ %d" % int(eat_up), MAU_HE["Thổ"])
		if dmg <= 0.0:
			hero["inv"] = 0.4
			return
	dmg *= ap
	if v9.pb.leo.dang():
		dmg = maxf(1.0, roundf(dmg * v9.pb.leo.nhe()))
	hero["hp"] -= dmg
	vs.trung(dmg, de)
	if de == "te":
		hero["stun"] = maxf(hero["stun"], 0.9 if hero["db"].has("uot") else 0.5)
		pop(Vector2(hero["pos"]) + Vector2(0, -34), "Tê!", Color("#ffe14d"), 1.0, 11)
	elif game.troi.QUAI.has(de) and randf() < game.troi.QUAI[de][1]:
		add_db(game.troi.QUAI[de][0], game.troi.QUAI[de][2])
	if de == "vlac":
		hero["bam"] = 3.0
		pop(Vector2(hero["pos"]) + Vector2(0, -46), "Bị níu chân! Lăn né để gỡ", Color("#9fe8ff"), 1.2, 10)
	if hero["state"] == "noi":
		hero["state"] = ""
		pop(Vector2(hero["pos"]) + Vector2(0, -36), "Đứt lời!", Color("#ff9a7a"), 1.0, 11)
	if hero["hp"] <= 0.0 and game.has("song") and not revived:
		revived = true
		hero["hp"] = roundf(hero["max"] * 0.4)
		hero["safe"] = 2.0
		pop(Vector2(hero["pos"]) + Vector2(0, -40), "Hạc gọi dậy!", Color("#ffffff"), 1.6, 13)
		game.am("p_song", true)
	if hero["hp"] <= 0.0 and hero["kiep"] > 0.0:
		hero["kiep"] = 0.0
		hero["hp"] = roundf(hero["max"] * 0.35)
		hero["safe"] = 2.0
		stats["kiep"] = stats.get("kiep", 0) + 1
		_sig("f_tam", hero["pos"], 60.0, 0.9)
		pop(Vector2(hero["pos"]) + Vector2(0, -40), "Kiếp khác lại dậy!", Color("#ffd86a"), 1.6, 13)
	if hero["hp"] <= 0.0 and hero["gan"] > 0.0:
		hero["gan"] = 0.0
		hero["hp"] = roundf(hero["max"] * 0.15)
		hero["safe"] = 4.0
		hero["dkr"] = 4.0
		stats["dkr"] = stats.get("dkr", 0) + 1
		_sig("f_phuc", hero["pos"], 60.0, 0.9)
		pop(Vector2(hero["pos"]) + Vector2(0, -40), "Đầu còn thì còn đánh!", Color("#ffffff"), 1.8, 13)
	gain(5.0)
	if hero["state"] == "chieu" and not hero["big"]:
		hero["state"] = ""
	if carrying:
		carrying = false
		pop(Vector2(hero["pos"]) + Vector2(0, -36), job.get("roi", "Đổ mất nước!"), Color("#9fe8ff"), 1.2)
	hero["inv"] = 0.6
	hero["flash"] = 0.12
	hero["knock"] = from.normalized() * 180.0
	stats["taken"] += dmg
	_gear_fx("ao", 0.6)
	freeze = 0.06
	shake = 0.15
	game.lop.do_t = 0.3
	pop(Vector2(hero["pos"]) + Vector2(0, -24), "-%d" % int(dmg), Color("#ff7b6b"))
	game.sfx("dau")
	if game.has("gai") and hero["hp"] > 0.0:
		game.am("p_gai", true)
		_fx("vong", hero["pos"], 56.0, 0.3, {"col": Color("#ffd23f")})
		_area(hero["pos"], 56.0, {"dmg": 22.0, "knock": 200.0})

# ---------- ban dong hanh ----------
var lien := 0                    # so don danh trung lien tiep
var lien_t := 0.0
var _phong := ""
var vet: Array = []              # cho Khoi vua di qua, ban di theo lan theo do
var dung_t := 0.0                # Khoi da dung yen bao lau
var rb := RandomNumberGenerator.new()      # rieng cho ban di dao, khong lam lech hat giong cua tran

# khong danh nhau: Khoi di thi ban noi duoi phia sau, Khoi dung thi ban tu di loanh quanh
func _theo(a: Dictionary, i: int, dt: float) -> void:
	var h: Vector2 = hero["pos"]
	var p: Vector2 = a["pos"]
	if p.distance_to(h) > 260.0:
		p = vet[0] if not vet.is_empty() and Vector2(vet[0]).distance_to(h) < 120.0 else h
	var toi := p
	var toc := 0.0
	if dung_t < 0.35:
		var can := 21.0 + 15.0 * i
		toi = vet[0] if not vet.is_empty() else p
		var xa := 0.0
		var truoc := h
		for k in range(vet.size() - 1, -1, -1):
			xa += truoc.distance_to(vet[k])
			truoc = vet[k]
			if xa >= can:
				toi = vet[k]
				break
		if xa < can and p.distance_to(h) < can:      # moi buoc vai buoc: dung yen cho Khoi vuot len
			toi = p
		var lech := (h - toi).normalized().orthogonal() * sin(clock * 1.3 + i * 2.1) * 9.0
		if not game.blocked(toi + lech):
			toi += lech
		toc = clampf(p.distance_to(toi) * 4.0, 0.0, 210.0)
		a["nghi"] = 0.5 + 0.45 * i
		a["cho"] = p
	else:
		a["nghi"] -= dt
		if a["nghi"] <= 0.0:
			a["nghi"] = rb.randf_range(1.4, 4.2)
			var goc := (-Vector2(hero["dir"])).angle()
			for _k in 6:
				var q := h + Vector2.from_angle(goc + rb.randf_range(-2.0, 2.0)) * rb.randf_range(24.0, 62.0)
				if ROOM.has_point(q) and not game.blocked(q) and clear_line(p, q):
					a["cho"] = q
					break
		toi = a["cho"]
		if p.distance_to(h) > 85.0:
			toi = h
		toc = 38.0 + 8.0 * i if p.distance_to(h) < 70.0 else 95.0
	p = p.move_toward(toi, toc * dt)
	for b in allies:
		if b != a and p.distance_to(b["pos"]) < 13.0:
			var q: Vector2 = p + (p - Vector2(b["pos"]) + Vector2(0.1, i)).normalized() * 26.0 * dt
			if not game.blocked(q):
				p = q
	a["pos"] = p

func _ghi_vet(dt: float) -> void:
	var h: Vector2 = hero["pos"]
	if vet.is_empty() or Vector2(vet[-1]).distance_to(h) > 4.0:
		if not vet.is_empty() and Vector2(vet[-1]).distance_to(h) > 60.0:      # nhay cho (doi vung, bi dua ve)
			vet.clear()
		vet.append(h)
		dung_t = 0.0
		if vet.size() > 30:
			vet.pop_front()
	else:
		dung_t += dt

func _allies(dt: float) -> void:
	_ghi_vet(dt)
	for i in allies.size():
		var a: Dictionary = allies[i]
		a["wait"] = maxf(0.0, a["wait"] - dt)
		a["lunge"] = maxf(0.0, a["lunge"] - dt)
		var f := {}
		if fighting and mode == 0:
			f = _nearest(a["pos"], 150.0, true)
		elif fighting and mode == 1:
			f = _nearest(hero["pos"], 60.0, true)
		if f.is_empty():
			_theo(a, i, dt)
			continue
		var d: float = Vector2(a["pos"]).distance_to(f["pos"]) - f["r"]
		if d > a["range"]:
			a["pos"] = Vector2(a["pos"]).move_toward(f["pos"], 85.0 * dt)
		elif a["wait"] <= 0.0:
			a["wait"] = a["cd"]
			a["lunge"] = 0.15
			a["to"] = f["pos"]
			stats["ally"] += a["dmg"]
			a["n"] = a.get("n", 0) + 1
			if a["n"] % 4 == 0:
				marking = true
				_friend_move(a, f)
				marking = false
			else:
				_hurt(f, a["dmg"], a["he"], (Vector2(f["pos"]) - Vector2(a["pos"])).normalized() * 60.0)
		elif a["wait"] > 0.25 and a["lunge"] <= 0.0:      # danh xong thi luon quanh con quai, khong dung chon chan
			var t: Vector2 = (Vector2(a["pos"]) - Vector2(f["pos"])).normalized().orthogonal() * (1.0 if (i + int(a.get("n", 0) / 3.0)) % 2 == 0 else -1.0)
			var q: Vector2 = Vector2(a["pos"]) + t * 30.0 * dt
			if ROOM.has_point(q) and not game.blocked(q):
				a["pos"] = q
		for b in allies:
			if b != a and Vector2(a["pos"]).distance_to(b["pos"]) < 14.0:
				a["pos"] += (Vector2(a["pos"]) - Vector2(b["pos"]) + Vector2(0.1, i)).normalized() * 40.0 * dt

# cu don thu tu cua ban dong hanh la the vo rieng
func _friend_move(a: Dictionary, f: Dictionary) -> void:
	var v := (Vector2(f["pos"]) - Vector2(a["pos"])).normalized()
	var at: Vector2 = f["pos"]
	pop(Vector2(a["pos"]) + Vector2(0, -18), a["the"], a["col"].lightened(0.45), 0.9, 9)
	stats["the"] = stats.get("the", 0) + 1
	_sig("f_" + a["id"], at, 34.0, 0.45, {"dir": v})
	match a["id"]:
		"coc":
			_fx("vong", at, 34.0, 0.3, {"col": a["col"]})
			for g in foes.duplicate():
				if at.distance_to(g["pos"]) < 34.0 + g["r"]:
					_hurt(g, 10.0, a["he"], Vector2.ZERO)
		"cua":
			if f["ai"] != "boss":
				f["stun"] = maxf(f["stun"], 1.2)
				f["state"] = "rest"
			_hurt(f, 12.0, a["he"], Vector2.ZERO)
		"ong":
			f["sting"] = maxf(f["sting"], 2.0)
			_hurt(f, 5.0, a["he"], Vector2.ZERO)
		"gau":
			f["air"] = 0.35
			_hurt(f, 24.0, a["he"], v * 280.0)
		"cop":
			_fx("non", at - v * 16.0, 34.0, 0.2, {"col": a["col"], "dir": v, "arc": 1.0, "side": 1.0})
			_hurt(f, 22.0, a["he"], v * 120.0)
		_: _move2(a, f, v)

func _move2(a: Dictionary, f: Dictionary, v: Vector2) -> void:
	var at: Vector2 = f["pos"]
	var near := func(p: Vector2, r: float) -> Array: return foes.filter(func(x: Dictionary) -> bool: return p.distance_to(x["pos"]) < r + x["r"])
	match String(a["id"]):
		"son":
			for g in near.call(a["pos"], 42.0):
				_hurt(g, 15.0, a["he"], (Vector2(g["pos"]) - Vector2(a["pos"])).normalized() * 300.0)
		"giong":
			for g in near.call(a["pos"], 62.0):
				_hurt(g, 22.0, a["he"], (Vector2(g["pos"]) - Vector2(a["pos"])).normalized() * 160.0)
		"lieu":
			_hurt(f, 11.0, a["he"], Vector2.ZERO)
			_hurt(f, 11.0, a["he"], Vector2.ZERO)
			_daze(f, 0.8)
		"tiem":
			for g in near.call(at, 36.0):
				_hurt(g, 17.0, a["he"], v * 80.0)
		"chu":
			_hurt(f, 15.0, a["he"], v * 140.0)
			_daze(f, 0.6)
		"tan":
			_hurt(f, 10.0, a["he"], v * 60.0)
			hero["armor"] = maxf(hero["armor"], 2.0)
		"su":
			_hurt(f, 13.0, a["he"], v * 100.0)
			hero["nhanh"] = maxf(hero["nhanh"], 2.0)
		"ly":
			for g in near.call(a["pos"], 50.0):
				_hurt(g, 18.0, a["he"], Vector2.ZERO)
				_daze(g, 0.8)
		"vua":
			for g in near.call(a["pos"], 170.0).slice(0, 3):
				_hurt(g, 14.0, a["he"], Vector2.ZERO)
		"my":
			_heal(6.0)
			_daze(f, 1.0)
		"so":
			for g in near.call(at, 26.0):
				_hurt(g, 17.0, a["he"], v * 240.0)
		"tam":
			for i in 3:
				_hurt(f, 8.0, a["he"], v * 30.0)
		"sanh":
			_hurt(f, 42.0 if f["ai"] in BOSS else 28.0, a["he"], v * 120.0)
		"khoai":
			for g in foes.duplicate():
				var w: Vector2 = Vector2(g["pos"]) - Vector2(a["pos"])
				if w.dot(v) > 0.0 and w.length() < 120.0 and absf(w.cross(v)) < 12.0 + g["r"]:
					_hurt(g, 17.0, a["he"], v * 90.0)
		"vong":
			for g in near.call(a["pos"], 40.0):
				_hurt(g, 12.0, a["he"], Vector2.ZERO)
				_daze(g, 1.0)
			hero["armor"] = maxf(hero["armor"], 1.2)
		"cuoi":
			for g in near.call(at, 30.0):
				_hurt(g, 11.0, a["he"], v * 60.0)
				_hurt(g, 9.0, a["he"], v * -60.0)
		"hanh":
			_hurt(f, 11.0, a["he"], v * 70.0)
			_heal(6.0)
		"tolich":
			for g in near.call(at, 24.0):
				_hurt(g, 15.0, a["he"], Vector2.ZERO)
				_daze(g, 1.3)
		"thandc":
			for g in near.call(a["pos"], 72.0):
				_hurt(g, 11.0, a["he"], (Vector2(g["pos"]) - Vector2(a["pos"])).normalized() * 270.0)
		"phuc":
			for i in 6:
				_hurt(f, 6.0, a["he"], v * 20.0)
		"nuong":
			_hurt(f, 10.0, a["he"], Vector2.ZERO)
			_heal(5.0)
		"mye":
			for g in near.call(at, 58.0):
				if not g["ai"] in BOSS + ["truy"]:
					g["pos"] = slide(g["pos"], (at - Vector2(g["pos"])) * 0.7)
				_hurt(g, 11.0, a["he"], Vector2.ZERO)
		"thuta":
			_hurt(f, 14.0, a["he"], v * 80.0)
			_daze(f, 1.0)
		"damsan":
			for g in near.call(at, 28.0):
				_hurt(g, 24.0, a["he"], v * 220.0)
		"om":
			for g in near.call(at, 44.0):
				_hurt(g, 10.0, a["he"], v * 60.0)
				_daze(g, 1.1)
		"dit":
			for i in 3:
				_hurt(f, 11.0, a["he"], v * 20.0)
		"ailac":
			for g in foes.duplicate():
				var w: Vector2 = Vector2(g["pos"]) - Vector2(a["pos"])
				if w.dot(v) > 0.0 and w.length() < 130.0 and absf(w.cross(v)) < 16.0 + g["r"]:
					_hurt(g, 20.0, a["he"], v.orthogonal() * 200.0 * signf(w.cross(v) + 0.01))
		"dnoi":
			_hurt(f, 18.0, a["he"], v * -220.0)
			_daze(f, 0.7)
		"tho":
			for g in near.call(a["pos"], 95.0).slice(0, 4):
				_hurt(g, 10.0, a["he"], Vector2.ZERO)
		"nuoa":
			_hurt(f, 13.0, a["he"], Vector2.ZERO)
			hero["tro"] = maxf(hero["tro"], 8.0)
		"khoaphu":
			for g in near.call(at, 30.0):
				_hurt(g, 18.0, a["he"], v * 140.0)
				g["chay"] = 2.0
		"tinhve":
			for i in 4:
				_hurt(f, 7.0, a["he"], Vector2.ZERO)
		"banco":
			for g in near.call(at, 40.0):
				var w: Vector2 = Vector2(g["pos"]) - Vector2(a["pos"])
				_hurt(g, 22.0, a["he"], v.orthogonal() * 220.0 * signf(w.cross(v) + 0.01))
		"daivu", "haunghe":           # mot duong thang xuyen ca hang
			var xa := 150.0 if a["id"] == "haunghe" else 90.0
			for g in foes.duplicate():
				var w: Vector2 = Vector2(g["pos"]) - Vector2(a["pos"])
				if w.dot(v) > 0.0 and w.length() < xa + g["r"] and absf(w.cross(v)) < 12.0 + g["r"]:
					_hurt(g, 18.0, a["he"], v * 90.0)
					if a["id"] == "daivu":
						g["cham"] = maxf(g.get("cham", 0.0), 2.0)
		"hinhthien":
			_hurt(f, 24.0, a["he"], v * 120.0)
			hero["armor"] = maxf(hero["armor"], 1.2)
		"congc":
			_hurt(f, 26.0, a["he"], v * 320.0)
			_daze(f, 0.9)
		"thien":
			_hurt(f, 15.0, a["he"], v * -260.0)
			_daze(f, 0.7)
		"chungquy":
			_hurt(f, 20.0, a["he"], v * 60.0)
			for g in near.call(at, 110.0):
				if g != f:                      # nem con nay vao con gan nhat
					_hurt(g, 16.0, a["he"], (Vector2(g["pos"]) - at).normalized() * 200.0)
					_daze(g, 0.6)
					break
		"vuongthat":
			f.erase("khien")
			_hurt(f, 21.0, a["he"], v * -120.0)
		"vuongsinh":
			for g in near.call(at, 30.0):
				_hurt(g, 13.0, a["he"], v * 40.0)
				g["lo"] = maxf(g.get("lo", 0.0), 4.0)
		"mato":
			for g in near.call(at, 34.0):
				_hurt(g, 14.0, a["he"], v * 120.0)
			if hero["hp"] < hero["max"] * 0.6:
				hero["hp"] = minf(hero["max"], hero["hp"] + 2.0)
		"natra":
			for i in 2:
				_hurt(f, 12.0, a["he"], v * 90.0)
			_daze(f, 0.4)
		"ngokhong":
			for g in near.call(a["pos"], 44.0):
				_hurt(g, 18.0, a["he"], (Vector2(g["pos"]) - Vector2(a["pos"])).normalized() * 170.0)
			for s in shots.duplicate():
				if Vector2(s["pos"]).distance_to(a["pos"]) < 52.0 and s.has("dmg") and not s.get("ta", false):
					shots.erase(s)
		"dongtan":
			_hurt(f, 24.0 if f["stun"] > 0.0 else 17.0, a["he"], v * 60.0)
		"khuongtn":
			_hurt(f, 14.0, a["he"], v * -300.0)
			_daze(f, 0.5)
		"tramhuong":
			f.erase("khien")
			for g in near.call(at, 32.0):
				_hurt(g, 23.0, a["he"], v * 140.0)
		"thietquai":
			for g in near.call(a["pos"], 46.0):
				_hurt(g, 15.0, a["he"], v * 60.0)
				g["cham"] = maxf(g.get("cham", 0.0), 2.0)
		"thanhdanh":
			for i in 3:
				_hurt(f, 8.0, a["he"], v * 20.0)
			_daze(f, 0.4)
		"duoinien":
			for g in near.call(at, 40.0):
				_hurt(g, 16.0, a["he"], (Vector2(g["pos"]) - Vector2(a["pos"])).normalized() * 280.0)
		"nguulang":
			for g in near.call(a["pos"], 44.0):
				_hurt(g, 17.0, a["he"], (Vector2(g["pos"]) - Vector2(a["pos"])).normalized() * 190.0)
		"manhkh":
			_hurt(f, 15.0, a["he"], v * 40.0)
			f["lo"] = maxf(f.get("lo", 0.0), 3.0)
		"banha":
			for g in near.call(at, 34.0):
				_hurt(g, 14.0, a["he"], v * 260.0)
		"bachxa":
			for g in foes.duplicate():
				var w: Vector2 = Vector2(g["pos"]) - Vector2(a["pos"])
				if w.dot(v) > 0.0 and w.length() < 100.0 + g["r"] and absf(w.cross(v)) < 18.0 + g["r"]:
					_hurt(g, 17.0, a["he"], v * 60.0)
					g["cham"] = maxf(g.get("cham", 0.0), 1.5)
		"truongchi":
			for g in near.call(a["pos"], 46.0):
				_hurt(g, 16.0, a["he"], v * 90.0)
				_daze(g, 0.6)
		"chucanh":
			_hurt(f, 12.0, a["he"], v * 30.0)
			_hurt(f, 12.0, a["he"], v * 30.0)
			hero["nhanh"] = maxf(hero["nhanh"], 1.0)
		"moclan":
			for g in foes.duplicate():
				var w: Vector2 = Vector2(g["pos"]) - Vector2(a["pos"])
				if w.dot(v) > 0.0 and w.length() < 110.0 + g["r"] and absf(w.cross(v)) < 13.0 + g["r"]:
					_hurt(g, 23.0, a["he"], v * 220.0)

# ---------- quai ----------
func attackers() -> int:
	var n := 0          # dem truc tiep nen khong bao gio "quen tra luot"
	for f in foes:
		if not f["ai"] in BOSS + ["truy"] and f["state"] in ["bao", "danh"]:
			n += 1
	return n

func _foes(dt: float) -> void:
	for d in dau_chan.duplicate():
		d["t"] -= dt
		if d["t"] <= 0.0:
			dau_chan.erase(d)
	for f in foes.duplicate():
		if not foes.has(f):
			continue
		if f["state"] != f.get("am_st", ""):      # boss lay da: keu mot tieng cho nguoi choi biet ma ne
			f["am_st"] = f["state"]
			if f["state"] == "bao" and f["ai"] in BOSS:
				game.am("d_" + ("chudong" if f["ai"] == "re" else f["kind"]), true)
		f["flash"] = maxf(0.0, f["flash"] - dt)
		f["air"] = maxf(0.0, f.get("air", 0.0) - dt)
		for k in ["cho", "dau_t", "lo", "suong"]:
			f[k] = maxf(0.0, f.get(k, 0.0) - dt)
		if f["ai"] in ["yem", "re", "cay"] or f.has("xin"):
			continue
		if job.get("kind", "") == "lua":      # vao vung sang thi bong rung cham han
			f["cham"] = 0.1 if f["kind"] == "bongr" and trong_lua(f["pos"]) else f.get("cham", 0.0)
		if f.get("khung", 0.0) > 0.0:
			if not (hero["state"] == "noi" and telling == f):
				f["khung"] -= dt
			if f["khung"] <= 0.0:
				f["hp"] = minf(f["max"], f["hp"] + f["max"] * 0.15)
				pop(Vector2(f["pos"]) + Vector2(0, -16), "nó gượng dậy!", Color("#ff9a7a"))
			f["pos"] = slide(f["pos"], Vector2(f["knock"]) * dt)
			f["knock"] = Vector2(f["knock"]).move_toward(Vector2.ZERO, 700.0 * dt)
			continue
		if f.get("chay", 0.0) > 0.0:
			f["chay"] -= dt * (2.0 if game.troi.id() in ["mua", "dong"] else 1.0)
			f["chay_t"] = f.get("chay_t", 0.5) - dt
			if f["chay_t"] <= 0.0:
				f["chay_t"] = 0.5
				_hurt(f, 3.0, "Hỏa", Vector2.ZERO)
				if not foes.has(f) or f.has("quy"):
					continue
		if f["sting"] > 0.0:
			f["sting"] -= dt
			f["tick"] -= dt
			if f["tick"] <= 0.0:
				f["tick"] = 0.5
				_hurt(f, 5.0, "Mộc", Vector2.ZERO)
				if not foes.has(f):
					continue
		var was: Vector2 = f["pos"]
		f["pos"] += Vector2(f["knock"]) * dt
		f["knock"] = Vector2(f["knock"]).move_toward(Vector2.ZERO, 700.0 * dt)
		f["nga"] = maxf(0.0, f.get("nga", 0.0) - dt)
		if f["stun"] > 0.0:
			f["stun"] -= dt
		else:
			f["t"] -= dt * (0.55 if hero["bao"] > 0.0 and f["state"] == "bao" else 1.0)
			var full: float = f["spd"]
			if f.get("cham", 0.0) > 0.0:
				f["cham"] -= dt
				f["spd"] = full * 0.5
			if f["suong"] > 0.0:
				f["spd"] = minf(f["spd"], full * 0.6)
			if f["ai"] == "ke":
				_ke(f, dt)
			elif f["ai"] == "chan":
				_chan(f, dt)
			elif f["ai"] == "bang":
				_bang(f, dt)
			elif f["ai"] == "cong":
				v6.boss(f, dt)
			elif f["ai"] == "thap":
				v7.boss(f, dt)
			elif f["ai"] in ["hoabi", "hoagia"]:
				v8.boss(f, dt)
			elif f["ai"] in ["laodo", "chot"]:
				v10.boss(f, dt)
			elif f["ai"] == "sanb":
				v9.boss(f, dt)
			elif f["ai"] == "truy":
				var v: Vector2 = Vector2(hero["pos"]) - Vector2(f["pos"])
				f["pos"] += v.normalized() * (f["spd"] if not cuoi() or v.length() < 170.0 else 260.0) * dt
				if v.length() < f["r"] + 6.0:
					hit_hero(f["dmg"], v, f["kind"])
					if cuoi():
						f["stun"] = 1.3
			else:
				_think(f, dt)
				if f.has("khien") and f["state"] == "duoi":      # linh khien xoay nguoi cham
					f["dir"] = Vector2.from_angle(rotate_toward(Vector2(f["dir"]).angle(), (Vector2(hero["pos"]) - Vector2(f["pos"])).angle(), 1.7 * dt))
			f["spd"] = full
		if f["stuck"] > -1.0:
			var go: Vector2 = Vector2(f["pos"]) - was
			if f.get("vong", 0.0) > 0.0:   # vua bi vat can chan: di vong theo loi trong thay vi huc thang
				f["vong"] -= dt
				if f["state"] == "duoi" and go.dot(Vector2(hero["pos"]) - was) > 0.0:
					go = _way(f, hero["pos"]) * go.length()
			var to := slide(was, go)
			f["stuck"] = f["stuck"] + dt if f["state"] == "duoi" and to.distance_to(was) < go.length() * 0.5 else maxf(0.0, f["stuck"] - dt * 0.5)
			f["pos"] = to
			if f["stuck"] > 1.2:          # van vuong: dich sang o trong ke ben
				f["stuck"] = 0.0
				f["pos"] = grid.get_point_position(_cell(f["pos"]))
				f["vong"] = 2.5
		else:
			f["stuck"] = minf(0.0, f["stuck"] + dt)
		for g in foes:
			if g != f:
				var v: Vector2 = f["pos"] - g["pos"]
				if v.length() < f["r"] + g["r"]:
					var push := (v + Vector2(0.1, 0.05)).normalized() * 45.0 * dt
					f["pos"] = slide(f["pos"], push)
		if f["ai"] != "thap":
			f["pos"] = Vector2(f["pos"]).clamp(ROOM.position + Vector2.ONE * f["r"] * 0.5, ROOM.end - Vector2.ONE * f["r"] * 0.5)
		_go_ket(f, dt)
	stats["max_attackers"] = maxi(stats["max_attackers"], attackers())

# quai bi danh vang vao trong tuong, hoac vao hoc kin ben kia tuong: keo ra cho Khoi toi duoc, de tran khong keo dai mai
func _go_ket(f: Dictionary, dt: float) -> void:
	if not f["ai"] in ["lao", "bay", "xa"] or f["spd"] <= 0.0 or f.get("bayc", false):
		return
	f["xet"] = f.get("xet", 0.3) - dt
	if f["xet"] > 0.0:
		return
	f["xet"] = 0.3
	f["lot"] = f.get("lot", 0) + 1 if game.blocked(f["pos"]) or not can_reach(f["pos"]) else 0
	if f["lot"] < 4:
		return
	f["lot"] = 0
	var c := Vector2i(int(f["pos"].x) >> 3, int(f["pos"].y + 7.0) >> 3)
	for r in range(1, 40):
		for i in range(-r, r + 1):
			for j in range(-r, r + 1):
				var q := c + Vector2i(i, j)
				if maxi(absi(i), absi(j)) == r and grid.region.has_point(q) and not grid.is_point_solid(q) and not grid.get_id_path(q, _cell(hero["pos"])).is_empty():
					f["pos"] = grid.get_point_position(q)
					f["knock"] = Vector2.ZERO
					stats["go_ket"] = stats.get("go_ket", 0) + 1
					return

func _think(f: Dictionary, dt: float) -> void:
	var guard: bool = job.get("kind", "") in ["giu", "hotong", "thanh"] and f["side"] > 0.0
	var goal: Vector2 = job["pos"] if guard else hero["pos"]
	var to: Vector2 = goal - f["pos"]
	var d := to.length()
	var ai: String = f["ai"]
	if job.get("kind", "") == "den" and f["side"] > 0.0 and f["state"] in ["rest", "duoi"] and Vector2(f["pos"]).distance_to(hero["pos"]) > 30.0:
		var l := den_gan(f["pos"], true)      # ong nay chi lo di tat den
		if not l.is_empty():
			if Vector2(f["pos"]).distance_to(chan_den(l)) > 13.0:
				f["pos"] += _way(f, chan_den(l)) * f["spd"] * dt
			return
	match String(f["state"]):
		"rest":
			if ai != "boss" and d < 60.0:
				f["pos"] -= to.normalized() * f["spd"] * 0.4 * dt
			if f["t"] <= 0.0:
				f["state"] = "duoi"
		"duoi":
			var reach: float = {"lao": 120.0, "bay": 42.0, "xa": 95.0 if game.troi.id() == "suong" else 135.0, "boss": 105.0}[ai]
			var free := ai == "boss" or attackers() < ATTACKERS
			var way := to.normalized() if ai == "boss" else _way(f, goal)
			if d < reach and free and (ai in ["xa", "boss"] or f["thang"]):
				f["state"] = "bao"
				f["dir"] = to.normalized()
				f["did"] = false
				f["n"] += 1
				f["move"] = "nut" if ai == "boss" and f["phase"] >= 2 and f["n"] % 2 == 0 else "thuong"
				f["t"] = {"lao": 0.45 if f.has("fast") else 0.65, "bay": 0.5, "xa": 0.6, "boss": 0.9 if f["phase"] < 3 else 0.7}[ai]
				if f["move"] == "nut":
					for i in 5:
						var p: Vector2 = hero["pos"] if i == 0 else Vector2(hero["pos"]) + Vector2.from_angle(TAU * i / 4.0 + clock) * 58.0
						zones.append({"pos": p, "r": 23.0, "t": 0.95, "max": 0.95, "dmg": f["dmg"] * 0.8, "col": Color("#ff5a2a"), "after": 0.25, "de": f["kind"]})
			elif not free or (ai == "xa" and d < 85.0):
				var side: Vector2 = to.orthogonal().normalized() * float(f["side"])
				var away := -to.normalized() if d < 85.0 else (to.normalized() if d > 110.0 else Vector2.ZERO)
				f["pos"] += (side + away).normalized() * f["spd"] * 0.7 * dt
			else:
				f["pos"] += way * f["spd"] * dt
		"bao":
			if f["t"] <= 0.0:
				f["state"] = "danh"
				f["t"] = {"lao": 0.45, "bay": 0.22, "xa": 0.05, "boss": 0.3}[ai]
				if ai == "xa":
					shots.append({"pos": f["pos"], "v": Vector2(f["dir"]) * 130.0, "dmg": f["dmg"], "t": 3.0, "de": f["kind"]})
		"danh":
			if ai in ["lao", "bay"]:
				f["pos"] += Vector2(f["dir"]) * (280.0 if ai == "lao" else 220.0) * dt
				if not f["did"] and Vector2(f["pos"]).distance_to(hero["pos"]) < f["r"] + 7.0:
					f["did"] = true
					hit_hero(f["dmg"], f["dir"], f["kind"])
				elif guard and not f["did"] and d < f["r"] + 14.0:
					f["did"] = true
					job["hp"] -= f["dmg"]
					pop(job["pos"] + Vector2(0, -22), "-%d" % f["dmg"], Color("#ff7b6b"))
			elif ai == "boss" and f["move"] == "thuong" and not f["did"]:
				if d < 118.0 and absf(Vector2(f["dir"]).angle_to(to)) < 0.55:
					f["did"] = true
					hit_hero(f["dmg"], f["dir"], f["kind"])
			if f["t"] <= 0.0:
				f["state"] = "rest"
				f["t"] = {"lao": 0.75 if f.has("fast") else 1.1, "bay": 0.9, "xa": 1.5, "boss": 1.2 if f["phase"] < 3 else 0.9}[ai]

# ---------- Bach Ke Tinh: mo ba nhat, rai long chua khe, hit hoi gay ----------
func safe_spot(c: Vector2, from: Vector2) -> Vector2:
	return c + (c - from).normalized() * 21.0

func hidden(from: Vector2) -> int:
	var p: Vector2 = hero["pos"]
	for i in cols.size():
		var q := Geometry2D.get_closest_point_to_segment(cols[i], from, p)
		if q.distance_to(cols[i]) < 14.0 and p.distance_to(cols[i]) < 48.0 and from.distance_to(cols[i]) < from.distance_to(p):
			return i
	return -1

func _ke(f: Dictionary, dt: float) -> void:
	var to: Vector2 = Vector2(hero["pos"]) - Vector2(f["pos"])
	match String(f["state"]):
		"rest":
			f["bayc"] = false
			if f["t"] <= 0.0:
				f["state"] = "duoi"
				f["n"] += 1
				f["mo"] = 0
				var seq: Array = [["mo"], ["mo", "long"], ["gay", "mo", "long"]][f["phase"] - 1]
				f["move"] = seq[f["n"] % seq.size()]
		"duoi":
			if f["move"] == "mo" and to.length() > 92.0:
				f["pos"] += to.normalized() * f["spd"] * dt
				return
			f["state"] = "bao"
			f["did"] = false
			f["dir"] = to.normalized()
			f["t"] = {"mo": 0.6 if f["mo"] == 0 else 0.34, "long": 0.3, "gay": 1.9}[f["move"]]
			if f["move"] == "long":
				f["bayc"] = true
				var gap: float = clampf(hero["pos"].x + randf_range(-85, 85), ROOM.position.x + 40, ROOM.end.x - 100)
				for y in [-46.0, 0.0, 46.0]:
					var x := ROOM.position.x + 16.0
					while x < ROOM.end.x:
						if absf(x - gap) > 34.0:
							zones.append({"pos": Vector2(x, clampf(hero["pos"].y + y, ROOM.position.y + 8, ROOM.end.y - 8)), "r": 19.0, "t": 1.25, "max": 1.25, "dmg": f["dmg"] * 0.75, "col": Color("#e8ecf4"), "after": 0.3, "long": true, "de": f["kind"]})
						x += 38.0
				pop(Vector2(gap, hero["pos"].y - 40.0), "Khe này!", Color("#8fe08f"), 1.2, 11)
			elif f["move"] == "gay":
				gay_t = 1.9
				pop(Vector2(f["pos"]) + Vector2(0, -56), "Hít hơi… NẤP SAU CỘT!" if not cols.is_empty() else "Hít hơi… canh lúc gáy mà NÉ!", Color("#ffe14d"), 1.8, 12)
		"bao":
			if f["move"] == "gay" and f["t"] < 0.9 and game.nang.deo("rua4"):      # no than ban vao co
				f["state"] = "rest"
				f["t"] = 0.6
				f["stun"] = 1.6
				gay_t = 0.0
				stats["khac"] = stats.get("khac", 0) + 1
				_sig("i_rua4", hero["pos"], 0.0, 0.8, {"dir": to.normalized() * -1.0})
				_hurt(f, 60.0, "Kim", Vector2.ZERO)
				pop(Vector2(f["pos"]) + Vector2(0, -56), "Nỏ thần trúng cổ, nó tắt tiếng!", Color("#ffd23f"), 1.8, 12)
				return
			if f["t"] <= 0.0:
				f["state"] = "danh"
				f["t"] = {"mo": 0.24, "long": 1.1, "gay": 0.45}[f["move"]]
				if f["move"] == "gay":
					_crow(f)
		"danh":
			if f["move"] == "mo":
				f["pos"] += Vector2(f["dir"]) * 330.0 * dt
				if not f["did"] and to.length() < f["r"] + 10.0:
					f["did"] = true
					hit_hero(f["dmg"], f["dir"], f["kind"])
			if f["t"] <= 0.0:
				if f["move"] == "mo" and f["mo"] < 2:
					f["mo"] += 1
					f["state"] = "bao"
					f["did"] = false
					f["dir"] = to.normalized()
					f["t"] = 0.34
				else:
					f["state"] = "rest"
					f["t"] = 0.9
					if f["move"] == "mo":
						f["stun"] = 1.5
						pop(Vector2(f["pos"]) + Vector2(0, -50), "Mỏ cắm xuống đất!", Color("#8fe08f"), 1.2, 11)

func _crow(f: Dictionary) -> void:
	shake = 0.35
	_sig("k_gay", f["pos"], 260.0, 0.6)
	game.sfx("dau")
	var i := hidden(f["pos"])
	stats["gay"] = stats.get("gay", 0) + 1
	if i >= 0:
		stats["nap"] = stats.get("nap", 0) + 1
		pop(cols[i] + Vector2(0, -40), "Cột đỡ hộ, đổ rồi!", Color("#ffd8a8"), 1.4, 11)
		game.broken.append(cols[i])
		cols.remove_at(i)
		return
	if hero["state"] == "ne" or hero["safe"] > 0.0:
		return
	hit_hero(14.0, Vector2(hero["pos"]) - Vector2(f["pos"]))
	hero["stun"] = 1.4

func _ke_phase(f: Dictionary) -> void:
	var r: float = f["hp"] / f["max"]
	if f["phase"] == 1 and r < 0.75:
		f["phase"] = 2
		pop(game.cam + Vector2(240, 84), "Nó bay lên rải lông! Tìm khe trống!", Color("#ffb27a"), 2.0, 12)
	elif f["phase"] == 2 and r < 0.5:
		f["phase"] = 3
		f["n"] = 2
		f["state"] = "rest"
		f["t"] = 0.8
		zones.clear()
		pop(game.cam + Vector2(240, 84), "Canh ba rồi! Nó sắp gáy, nấp sau cột!", Color("#ffb27a"), 2.4, 12)

# ---------- Chan Tinh: quang duoi, tang hinh de lai dau chan, cuon siet ----------
var dau_chan: Array = []

func _chan(f: Dictionary, dt: float) -> void:
	var to: Vector2 = Vector2(hero["pos"]) - Vector2(f["pos"])
	match String(f["state"]):
		"rest":
			f["an"] = false
			if f["t"] <= 0.0:
				f["state"] = "duoi"
				f["n"] += 1
				var seq: Array = [["quat", "can"], ["an", "quat", "can"], ["cuon", "an", "quat"]][f["phase"] - 1]
				f["move"] = seq[f["n"] % seq.size()]
				f["t"] = 3.4
				if f["move"] == "an":
					f["an"] = true
					f["sting"] = 0.0
					f["chay"] = 0.0
					pop(Vector2(f["pos"]) + Vector2(0, -60), "Nó biến mất! Nhìn DẤU CHÂN mà chém!", Color("#ffe14d"), 1.8, 12)
		"duoi":
			if f["move"] == "an" and (f["t"] < 3.0 or to.length() < 60.0) and game.nang.deo("riu4"):      # set chi cho no nap
				_fx("set", f["pos"], 0.0, 0.4)
				game.sfx("dau")
				stats["khac"] = stats.get("khac", 0) + 1
				f["an"] = false
				f["state"] = "rest"
				f["t"] = 0.6
				f["stun"] = 2.0
				_hurt(f, 40.0, "Kim", Vector2.ZERO)
				pop(Vector2(f["pos"]) + Vector2(0, -60), "Sét chỉ đúng chỗ nó nấp!", Color("#ffd23f"), 1.6, 12)
				return
			var near: float = {"quat": 62.0, "can": 112.0, "cuon": 122.0, "an": 36.0}[f["move"]]
			if to.length() > near and (f["move"] != "an" or f["t"] > 0.0):
				var w := to.normalized()
				if f["move"] == "an":       # luon vong, khong lao thang
					w = w.rotated(sin(clock * 2.2) * 0.7)
					f["buoc"] = f.get("buoc", 0.0) - dt
					if f["buoc"] <= 0.0:
						f["buoc"] = 0.17
						dau_chan.append({"pos": Vector2(f["pos"]) + w.orthogonal() * 7.0 * f["side"] + Vector2(0, 14), "t": 1.5, "a": w.angle()})
						f["side"] = -f["side"]
				f["pos"] += w * f["spd"] * (1.35 if f["move"] == "an" else 1.0) * dt
				return
			f["an"] = false
			f["state"] = "bao"
			f["did"] = false
			f["dir"] = to.normalized()
			f["t"] = {"quat": 0.95, "can": 0.55, "cuon": 0.75, "an": 0.6}[f["move"]]
			if f["move"] == "quat" and f["phase"] >= 2:
				for i in 3:
					zones.append({"pos": Vector2(hero["pos"]) + Vector2.from_angle(TAU * i / 3.0 + clock) * 66.0, "r": 22.0, "t": 1.3, "max": 1.3, "dmg": f["dmg"] * 0.6, "col": Color("#8ac84a"), "after": 0.4, "de": "ran"})
		"bao":
			if f["t"] <= 0.0:
				f["state"] = "danh"
				f["t"] = {"quat": 0.3, "can": 0.34, "cuon": 0.42, "an": 0.3}[f["move"]]
				if f["move"] == "quat":
					shake = 0.2
					_fx("vong", f["pos"], QUAT, 0.35, {"col": Color("#7fc85a")})
					game.sfx("vung")
					if to.length() < QUAT:
						hit_hero(f["dmg"], to, f["kind"])
		"danh":
			if f["move"] != "quat" and not f["did"]:
				f["pos"] += Vector2(f["dir"]) * 330.0 * dt
				if to.length() < f["r"] + 8.0:
					f["did"] = true
					var h: float = hero["hp"]
					hit_hero(f["dmg"] * (0.5 if f["move"] == "cuon" else 1.0), f["dir"], f["kind"])
					if f["move"] == "cuon" and hero["hp"] < h and hero["hp"] > 0.0:
						f["state"] = "siet"
						f["siet"] = 8.0
						f["t"] = 4.5
						f["tick"] = 0.6
						hero["knock"] = Vector2.ZERO
						stats["siet"] = stats.get("siet", 0) + 1
						pop(Vector2(hero["pos"]) + Vector2(0, -64), "BỊ CUỘN! Bấm đánh liên tục, bạn đang gỡ!", Color("#ffb27a"), 1.8, 12)
						return
			if f["t"] <= 0.0:
				f["state"] = "rest"
				f["t"] = 0.9
				if f["move"] != "quat" and not f["did"]:
					f["stun"] = 1.4
					pop(Vector2(f["pos"]) + Vector2(0, -60), "Húc hụt!", Color("#8fe08f"), 1.2, 11)
		"siet":
			f["pos"] = Vector2(f["pos"]).move_toward(Vector2(hero["pos"]) + Vector2(0, -8), 200.0 * dt)
			hero["stun"] = 0.12
			if want_atk > 0.0:
				want_atk = 0.0
				f["siet"] -= 0.6
			elif hold_atk:
				f["siet"] -= 2.0 * dt
			f["tick"] -= dt
			if f["tick"] <= 0.0:
				f["tick"] = 0.6
				hero["hp"] = maxf(1.0, hero["hp"] - 3.0)
				hero["flash"] = 0.08
				pop(Vector2(hero["pos"]) + Vector2(randf_range(-8, 8), -26), "-3", Color("#ff7b6b"))
			if f["siet"] <= 0.0 or f["t"] <= 0.0:
				f["state"] = "rest"
				f["t"] = 0.8
				hero["stun"] = 0.0
				hero["safe"] = maxf(hero["safe"], 1.0)
				if f["siet"] <= 0.0:
					f["stun"] = 1.8
					stats["go"] = stats.get("go", 0) + 1
					pop(Vector2(hero["pos"]) + Vector2(0, -56), "Gỡ được rồi!", Color("#8fe08f"), 1.3, 13)

const QUAT := 90.0

# ---------- Dai Bang Tinh: quat gio day ra mep vuc, sa theo vet bong ----------
func vuc_x(s: float) -> float:         # hai mep vuc hai ben san
	return ROOM.position.x + 34.0 if s < 0.0 else ROOM.end.x - 34.0

func _bang(f: Dictionary, dt: float) -> void:
	var to: Vector2 = Vector2(hero["pos"]) - Vector2(f["pos"])
	match String(f["state"]):
		"rest":
			f["vut"] = false
			if f["t"] <= 0.0:
				f["state"] = "duoi"
				f["n"] += 1
				f["lan"] = 0
				var seq: Array = [["vuot", "sa"], ["sa", "gio"], ["gio", "sa", "vuot", "sa"]][f["phase"] - 1]
				f["move"] = seq[f["n"] % seq.size()]
				f["t"] = 2.5
		"duoi":
			if f["move"] == "vuot" and to.length() > 160.0 and f["t"] > 0.0:
				f["pos"] += to.normalized() * f["spd"] * dt
				return
			f["did"] = false
			f["dir"] = to.normalized()
			if f["move"] == "sa":
				_vut(f, 1.5)
				return
			f["state"] = "bao"
			f["t"] = 0.75
			if f["move"] == "gio":
				f["dir"] = Vector2(1.0 if to.x >= 0.0 else -1.0, 0)
				f["t"] = 1.0
				if game.nang.deo("to4"):
					stats["khac"] = stats.get("khac", 0) + 1
					pop(Vector2(hero["pos"]) + Vector2(0, -44), "Giáp Vảy Rùa: đứng vững như thành!", Color("#ffd23f"), 1.8, 12)
				else:
					pop(Vector2(f["pos"]) + Vector2(0, -56), "Quạt gió! Chạy NGƯỢC gió, đừng để rơi xuống vực!", Color("#ffe14d"), 1.8, 11)
		"bao":
			if f["t"] <= 0.0:
				f["state"] = "danh"
				f["t"] = 0.55 if f["move"] == "vuot" else 2.4
				game.sfx("vung")
		"danh":
			if f["move"] == "vuot":
				f["pos"] += Vector2(f["dir"]) * 520.0 * dt
				if not f["did"] and to.length() < f["r"] + 9.0:
					f["did"] = true
					hit_hero(f["dmg"], f["dir"], f["kind"])
			else:
				hero["pos"] = slide(hero["pos"], Vector2(f["dir"]) * (10.0 if game.nang.deo("to4") else 64.0) * dt)
				var s: float = Vector2(f["dir"]).x
				if (hero["pos"].x - vuc_x(s)) * s > 0.0:
					stats["vuc"] = stats.get("vuc", 0) + 1
					hero["inv"] = 0.0
					hit_hero(f["dmg"], Vector2(-s, 0), f["kind"])
					hero["pos"] = grid.get_point_position(_cell(Vector2(hero["pos"]) + Vector2(-s * 90.0, 0)))
					pop(Vector2(hero["pos"]) + Vector2(0, -40), "Suýt rơi xuống vực!", Color("#ff9a7a"), 1.3, 11)
					f["t"] = 0.0
			if f["t"] <= 0.0:
				f["state"] = "rest"
				f["t"] = 0.9
		"bong":
			if f["t"] > 0.42:
				f["pos"] = Vector2(f["pos"]).move_toward(hero["pos"], 170.0 * dt)
			elif f["t"] <= 0.0:
				f["vut"] = false
				f["state"] = "dap"
				f["t"] = 0.65
				shake = 0.25
				_fx("vong", f["pos"], SA, 0.35, {"col": Color("#e8c890")})
				game.sfx("dau")
				if to.length() < SA:
					hit_hero(f["dmg"] * 1.1, to, f["kind"])
		"dap":                         # vua cham dat: ai chem trung luc nay thi no roi
			if f["t"] <= 0.0:
				f["lan"] += 1
				if f["lan"] < f["phase"]:
					_vut(f, 1.15)
				else:
					f["state"] = "rest"
					f["t"] = 1.0

# ---------- Coc Yem: bay coc noi thanh hinh sao, nho dung thu tu ----------
func dung_luot(f: Dictionary) -> bool:
	return not foes.any(func(g: Dictionary) -> bool: return g["ai"] == "yem" and g["stt"] < f["stt"])

func coc_nay() -> Dictionary:
	for f in foes:
		if f["ai"] == "yem" and dung_luot(f):
			return f
	return {}

func _dong_coc() -> void:
	job["kind"] = "yem"
	job.merge({"nho": 0, "lo": [], "dt": 2.5, "vt": 1.0, "sai": 0.0, "kho": 400.0, "go": job["pos"]}, true)
	for i in 7:
		_spawn("cocyem", Vector2(job["pos"]) + Vector2.from_angle(-PI / 2 + TAU * ((i * 3) % 7) / 7.0) * Vector2(132, 66))
		foes[-1]["stt"] = i + 1
		foes[-1]["state"] = "duoi"

# danh nham coc: con nao con cung phong tia ve phia Khoi
func _sai_coc() -> void:
	if clock < job["sai"] or foes.any(func(g: Dictionary) -> bool: return g["ai"] != "yem" and Vector2(g["pos"]).distance_to(hero["pos"]) < 60.0):
		return              # dang danh Vong Lac canh coc thi khong tinh la chem nham
	job["sai"] = clock + 1.3
	stats["sai"] = stats.get("sai", 0) + 1
	shake = 0.2
	pop(Vector2(hero["pos"]) + Vector2(0, -44), "Sai thứ tự! Nhổ cọc đang SÁNG!", Color("#ff9a7a"), 1.5, 12)
	for g in foes:
		if g["ai"] == "yem":
			_tia(g, 105.0)

func _tia(g: Dictionary, v: float) -> void:
	var o := Vector2(g["pos"]) + Vector2(0, -12)
	shots.append({"pos": o, "v": (Vector2(hero["pos"]) - o).normalized() * v, "dmg": g["dmg"], "t": 3.4, "de": "cocyem"})

func _nho(f: Dictionary) -> void:
	foes.erase(f)
	job["nho"] += 1
	job["lo"].append(f["pos"])
	shake = 0.3
	shots.clear()
	_burst_coc(f["pos"])
	pop(Vector2(f["pos"]) + Vector2(0, -40), "Nhổ được %d/7!" % job["nho"], Color("#8fe08f"), 1.6, 13)
	game.sfx("goi")
	hero["hp"] = minf(hero["max"], hero["hp"] + 6.0)
	var n: int = job["nho"]
	if n == 3:
		pop(game.cam + Vector2(240, 116), "Vong Lạc ngoi lên níu chân! Lăn né là gỡ", Color("#9fe8ff"), 2.4, 12)
	elif n == 5:
		pop(game.cam + Vector2(240, 116), "Nước sông dâng! Chạy vào gò đất quanh cọc đang sáng!", Color("#ffb27a"), 2.6, 12)
		job["kho"] = 230.0
		job["go"] = job["pos"]

func _burst_coc(p: Vector2) -> void:
	_fx("vong", p, 40.0, 0.4, {"col": Color("#9fe8ff")})
	_sig("n_thuy", p, 40.0, 0.7)

func _yem(dt: float) -> void:
	var c := coc_nay()
	if hoi or c.is_empty():
		return
	var n: int = job["nho"]
	job["dt"] -= dt
	if job["dt"] <= 0.0:
		job["dt"] = maxf(1.5, 2.7 - 0.18 * n)
		job["luot"] = job.get("luot", 0) + 1
		if job["luot"] % 2 == 0:
			for i in 3:
				var p: Vector2 = hero["pos"] if i == 0 else Vector2(hero["pos"]) + Vector2.from_angle(TAU * i / 2.0 + clock) * 50.0
				zones.append({"pos": p, "r": 21.0, "t": 0.95, "max": 0.95, "dmg": c["dmg"], "col": Color("#c8413c"), "after": 0.25, "de": "cocyem"})
		else:
			var con: Array = foes.filter(func(g: Dictionary) -> bool: return g["ai"] == "yem")
			con.shuffle()
			for g in con.slice(0, 1 + n / 2):
				_tia(g, 120.0)
	if n >= 3:
		job["vt"] -= dt
		var vong: int = foes.filter(func(g: Dictionary) -> bool: return g["kind"] == "vlac").size()
		if job["vt"] <= 0.0 and vong < 2:
			job["vt"] = 5.0
			for i in 16:                  # tim cho trong, dung moc len trong bui cay
				var q := (Vector2(hero["pos"]) + Vector2.from_angle(randf() * TAU) * 95.0).clamp(ROOM.position, ROOM.end)
				if not game.blocked(q) and can_reach(q):
					_spawn("vlac", q)
					break
	if n >= 5:
		job["kho"] = maxf(84.0, job["kho"] - 26.0 * dt)
		job["go"] = Vector2(job["go"]).move_toward(c["pos"], 46.0 * dt)
		job["uot"] = job.get("uot", 0.0) - dt
		if ngap(hero["pos"]):
			hero["nhanh"] = 0.0
			hero["pos"] = slide(hero["pos"], (Vector2(job["go"]) - Vector2(hero["pos"])).normalized() * -14.0 * dt)
			if job["uot"] <= 0.0 and hero["safe"] <= 0.0:
				job["uot"] = 0.7
				hero["hp"] -= 4.0
				stats["ngap"] = stats.get("ngap", 0) + 1
				pop(Vector2(hero["pos"]) + Vector2(0, -30), "Nước sâu! Vào gò!", Color("#9fe8ff"), 0.7, 10)

func ngap(p: Vector2) -> bool:
	return job.get("nho", 0) >= 5 and ((p - Vector2(job["go"])) * Vector2(1.0, 1.35)).length() > job["kho"]

# ---------- phi ngua ve lang ----------
func cuoi() -> bool:
	return fighting and job.get("kind", "") == "ngua"

func giua_duong(x: float) -> Vector2:      # khoang dat di duoc quanh truc duong tai x
	var a := 0.0
	var b := 0.0
	var y := 130.0
	while y < 400.0:
		if not game.blocked(Vector2(x, y)):
			if a == 0.0:
				a = y
			b = y
		elif a > 0.0 and b - a > 60.0:
			break
		y += 8.0
	return Vector2(a, b)

func _ride(dt: float) -> void:
	job["da"] = maxf(0.0, job["da"] - dt)
	job["con"] -= dt
	for r in job["rao"]:
		if r["x"] == 0.0 or hero["pos"].x > r["x"] + 9.0:
			continue
		if hero["state"] == "ne":
			job["da"] = 1.1
			stats["nhay"] = stats.get("nhay", 0) + 1
			pop(Vector2(hero["pos"]) + Vector2(0, -44), "Nhảy đẹp!", Color("#8fe08f"), 0.8, 11)
		else:
			hero["hp"] -= 6.0
			hero["flash"] = 0.12
			hero["stun"] = 0.55
			job["da"] = 0.0
			shake = 0.2
			stats["vuong"] = stats.get("vuong", 0) + 1
			pop(Vector2(hero["pos"]) + Vector2(0, -44), "Vướng rào! Bấm NÉ để nhảy", Color("#ff9a7a"), 1.1, 11)
			game.sfx("dau")
		r["x"] = 0.0
	if hero["pos"].x <= job["b"].x:
		_end(true)
	elif job["con"] <= 0.0:
		pop(Vector2(hero["pos"]) + Vector2(0, -50), "Trời tối mất rồi!", Color("#c9b8ff"), 1.6, 13)
		_end(false)

# trong dong: dung canh ma bam E, ca dot quai sung lai
func trong_duoc() -> bool:
	return fighting and job.get("trong", 0) > 0 and clock > job.get("chieng", 0.0) and hero["stun"] <= 0.0 and can_tell().is_empty() and Vector2(hero["pos"]).distance_to(job["pos"]) < 56.0

func _trong() -> void:
	want_tell = 0.0
	if job.has("chieng"):            # chieng chi an luc quy dang ha mieng (sap ra don)
		var ha: Array = foes.filter(func(f: Dictionary) -> bool: return f["state"] == "bao")
		job["trong"] = 9
		shake = 0.2
		job["chieng"] = clock + 1.0
		_sig("f_thandc", job["pos"], 120.0, 0.8)
		game.sfx("goi")
		if ha.is_empty():
			pop(Vector2(job["pos"]) + Vector2(0, -40), "Boong… Nó ngậm miệng, không nghe!", Color("#c9c9d6"), 1.1, 11)
			return
		stats["chieng"] = stats.get("chieng", 0) + 1
		for f in ha:
			_daze(f, 3.6)
			f["nga"] = 3.6
		pop(Vector2(job["pos"]) + Vector2(0, -44), "BOONG! Quỷ ngã rồi, chém đi!", Color("#ffd86a"), 1.6, 13)
		return
	job["trong"] -= 1
	stats["trong"] = stats.get("trong", 0) + 1
	shake = 0.3
	_sig("f_thandc", job["pos"], 120.0, 1.0)
	_fx("vong", job["pos"], 200.0, 0.6, {"col": Color("#ffd86a")})
	for f in foes.duplicate():
		_daze(f, 3.2)
	pop(Vector2(job["pos"]) + Vector2(0, -46), "TÙNG! Còn %d hồi" % job["trong"], Color("#ffd86a"), 1.6, 14)
	game.sfx("goi")

const SA := 36.0

# ---------- chuong 5: giu bep lua tron dem mo ----------
func tam_lua() -> float:
	return 34.0 + job["lua"] * 0.95

func trong_lua(p: Vector2) -> bool:
	return ((p - Vector2(job["pos"])) * Vector2(1.0, 1.25)).length() < tam_lua()

func _them(k: String, toi_da: int, moi: float, dt: float) -> void:      # quai keo toi deu deu, khong dong qua
	job["moi_t"] = job.get("moi_t", moi) - dt
	if job["moi_t"] > 0.0 or foes.size() >= toi_da:
		return
	job["moi_t"] = moi
	job["moi_n"] = job.get("moi_n", 0) + 1
	for i in 24:
		var p := Vector2(randf_range(ROOM.position.x + 16, ROOM.end.x - 16), randf_range(ROOM.position.y + 16, ROOM.end.y - 16))
		if p.distance_to(hero["pos"]) > 110.0 and not game.blocked(p) and can_reach(p):
			_spawn(k, p)
			return

func _giu_lua(dt: float) -> void:
	job["lua"] = maxf(0.0, job["lua"] - 3.3 * dt)
	job["con"] -= dt
	var h: Vector2 = hero["pos"]
	if carrying and h.distance_to(job["pos"]) < 26.0:
		carrying = false
		job["lua"] = minf(100.0, job["lua"] + 42.0)
		stats["cui"] = stats.get("cui", 0) + 1
		_sig("n_hoa", job["pos"], 40.0, 0.6)
		pop(Vector2(job["pos"]) + Vector2(0, -34), "Lửa bùng lên!", Color("#ffd86a"), 1.1, 12)
		game.sfx("goi")
	elif not carrying and job["lua"] < 78.0:
		for q in job["cui"]:
			if h.distance_to(q) < 17.0:
				carrying = true
				pop(h + Vector2(0, -26), "Ôm củi về bếp!", Color("#ffe9a8"), 0.9, 10)
				break
	if job["lua"] < 30.0 and fmod(clock, 2.4) < dt:
		pop(Vector2(job["pos"]) + Vector2(0, -40), "Lửa sắp tắt! Đi lấy củi!", Color("#ff9a7a"), 1.2, 12)
	_them("bongr" if job.get("moi_n", 0) % 5 != 4 else "horung", 4, 3.4, dt)
	if job["lua"] <= 0.0:
		pop(Vector2(job["pos"]) + Vector2(0, -40), "Bếp tắt rồi!", Color("#c9b8ff"), 1.4, 13)
		_end(false)
	elif job["con"] <= 0.0:
		_end(true)

# ---------- ba ngon den gia lam sao Mai ----------
func chan_den(l: Dictionary) -> Vector2:
	return Vector2(l["pos"]) + Vector2(0, 8)

func den_gan(p: Vector2, sang: bool) -> Dictionary:
	var best := {}
	for l in job["dens"]:
		if l["sang"] == sang and (best.is_empty() or p.distance_to(l["pos"]) < p.distance_to(best["pos"])):
			best = l
	return best

func _giu_den(dt: float) -> void:
	var n := 0
	for l in job["dens"]:
		var o := chan_den(l)
		if l["sang"]:
			n += 1
			var pha: bool = foes.any(func(f: Dictionary) -> bool: return f.get("khung", 0.0) <= 0.0 and f["stun"] <= 0.0 and f["side"] > 0.0 and o.distance_to(f["pos"]) < 20.0)
			l["tat"] = l["tat"] + dt / 2.2 if pha else maxf(0.0, l["tat"] - dt)
			if l["tat"] >= 1.0:
				l["sang"] = false
				l["tat"] = 0.0
				stats["tatden"] = stats.get("tatden", 0) + 1
				pop(o + Vector2(0, -40), "Đèn tắt! Chạy tới thắp lại!", Color("#ff9a7a"), 1.4, 11)
				game.sfx("dau")
		elif o.distance_to(hero["pos"]) < 28.0:
			l["tat"] += dt / 0.8
			if l["tat"] >= 1.0:
				l["sang"] = true
				l["tat"] = 0.0
				stats["thapden"] = stats.get("thapden", 0) + 1
				_fx("vong", o, 34.0, 0.4, {"col": Color("#ffe9a8")})
				game.sfx("goi")
		else:
			l["tat"] = maxf(0.0, l["tat"] - dt)
	job["sao"] += [0.0, 0.5, 1.4, 2.7][n] * dt
	job["toi"] = 0.0 if n > 0 else job.get("toi", 0.0) + dt
	_them("phe", 4 if job["sao"] < 50.0 else 5, 3.2, dt)
	if job["toi"] > 5.0:
		_end(false)
	elif job["sao"] >= 100.0:
		_end(true)

# ---------- rung Sap Den: nang len thi sap chay, chi dung duoc tren re ----------
const NANG_LEN := [3.4, 4.3, 5.5]      # het bong ram, het bao, het nang

func pha_nang() -> int:
	return 0 if job["ck"] < NANG_LEN[0] else (1 if job["ck"] < NANG_LEN[1] else 2)

func tren_re(p: Vector2) -> bool:
	return job["goc"].any(func(q: Vector2) -> bool: return ((p + Vector2(0, 7) - q) * Vector2(1.0, 1.5)).length() < 35.0)

func _chay_sap(dt: float) -> void:
	job["ck"] = fmod(job["ck"] + dt, NANG_LEN[2])
	job["mep"] = maxf(job["mep"] + 40.0 * dt, hero["pos"].x - 330.0)      # mat troi leo dan sau lung
	var h: Vector2 = hero["pos"]
	var chay: bool = h.x < job["mep"] or (pha_nang() == 2 and not tren_re(h) and h.x < job["b"].x)
	job["lun"] = 0.3 if chay else maxf(0.0, job.get("lun", 0.0) - dt)
	job["dau"] = job.get("dau", 0.0) - dt
	if chay and job["dau"] <= 0.0 and hero["safe"] <= 0.0:
		job["dau"] = 0.45
		hero["hp"] -= 5.0
		hero["flash"] = 0.09
		stats["lun"] = stats.get("lun", 0) + 1
		pop(h + Vector2(0, -30), "Sáp chảy! Nhảy lên rễ cây!", Color("#ffb27a"), 0.7, 10)
	job["ban"] = Vector2(job["ban"]).move_toward(h + Vector2(-26, -6), 100.0 * dt)
	for m in job["moc"].duplicate():        # chay toi dau, bong rung cho san toi do
		if h.x > m:
			job["moc"].erase(m)
			for i in (1 if job["moc"].size() == 2 else 2):      # lan dau chi mot con
				var p := grid.get_point_position(_cell(h + Vector2(170.0, -34.0 + 68.0 * i)))
				_spawn("bongr" if i == 0 else "marung", p)
	for f in foes.duplicate():
		var xa: Vector2 = Vector2(f["pos"]) - h
		if xa.x < -190.0 or xa.x > 250.0 or absf(xa.y) > 150.0:      # khuat man hinh thi bo
			foes.erase(f)
	if h.x >= job["b"].x:
		_end(true)

# ---------- qua suoi tren lung ca sau ----------
func sau_noi(c: Dictionary) -> int:      # 0 noi, 1 chop mat sap lan, 2 da lan
	var v: float = [1.0, 1.15, 1.35][clampi(job.get("luot", 0), 0, 2)]      # luot sau ca lan nhanh hon
	var t := fmod(clock * v + c["le"], 5.0)
	return 0 if t < 2.6 else (1 if t < 3.6 else 2)

func tren_sau(p: Vector2) -> bool:
	return job["sau"].any(func(c: Dictionary) -> bool: return sau_noi(c) < 2 and ((p + Vector2(0, 5) - Vector2(c["pos"])) * Vector2(1.0, 1.7)).length() < 32.0)

func _qua_sau(dt: float) -> void:
	var h: Vector2 = hero["pos"]
	var uot: bool = h.x > job["bo"].x and h.x < job["bo"].y and not tren_sau(h)
	job["lun"] = 0.15 if uot else maxf(0.0, job.get("lun", 0.0) - dt)
	job["dau"] = job.get("dau", 0.0) - dt
	if uot and job["dau"] <= 0.0 and hero["safe"] <= 0.0 and hero["state"] != "ne":
		job["dau"] = 0.5
		hero["hp"] -= 6.0
		hero["flash"] = 0.09
		stats["uot5"] = stats.get("uot5", 0) + 1
		pop(h + Vector2(0, -30), "Cá sấu táp! Lên lưng nó!", Color("#9fe8ff"), 0.7, 10)
	var ve: bool = job["luot"] == 1
	if h.x <= job["a"].x if ve else h.x >= job["b"].x:
		job["luot"] += 1
		if job["luot"] >= 3:
			_end(true)
			return
		game.sfx("goi")
		pop(h + Vector2(0, -36), "Quay lại đón Thỏ!" if job["luot"] == 1 else "Thỏ nhảy lên gùi. Sang lần nữa!", Color("#8fe08f"), 1.6, 12)

# ---------- cay theo vet chan Ai Lac Cac: dat go len la co da ngam ----------
func _da_ngam(dt: float) -> void:
	job["ngam"] -= dt
	job["vet"] = job.get("vet", [])
	if job["vet"].is_empty() or Vector2(job["vet"][-1]).distance_to(hero["pos"]) > 7.0:
		job["vet"].append(hero["pos"])
	if job["ngam"] <= 0.0 and job["done"] < job["pts"].size():
		job["ngam"] = 1.25
		var to: Vector2 = Vector2(job["pts"][job["done"]]) - Vector2(hero["pos"])
		for q in [to.limit_length(52.0), to.limit_length(100.0) + to.orthogonal().normalized() * 26.0]:
			zones.append({"pos": Vector2(hero["pos"]) + q, "r": 19.0, "t": 0.9, "max": 0.9, "dmg": 9.0, "col": Color("#8d8d94"), "after": 0.4, "de": "dalan", "da": true})

# ---------- boss Cay Chu Dong: chat re, khong chat than ----------
const RE_CHO := [Vector2(-150, -6), Vector2(-92, 58), Vector2(0, 80), Vector2(92, 58), Vector2(150, -6)]
const NAM_DAN := ["thuta", "damsan", "om", "ailac", "dnoi"]      # Muong, E De, Khmer, Thai, Ba Na

func than_cay() -> Dictionary:
	for f in foes:
		if f["ai"] == "cay":
			return f
	return {}

func _moc_cay() -> void:
	job["kind"] = "cay"
	job.merge({"nt": 1.0, "qt": 4.5, "dt": 3.0, "giu": 0.0, "nghi": 0.0}, true)
	_spawn("chudong", job["pos"])
	foes[-1]["state"] = "dung"
	_moc_re()

func _moc_re() -> void:
	for q in RE_CHO:
		_spawn("rechu", Vector2(job["pos"]) + q)
		foes[-1]["state"] = "an"

func _do_len(r: Dictionary, t: float) -> void:
	r["state"] = "do"
	r["t"] = t
	var v: Vector2 = Vector2(hero["pos"]) - Vector2(r["pos"])
	r["dir"] = v.normalized()
	for i in 3:                         # vet quat: ba vong noi nhau ve phia Khoi
		zones.append({"pos": Vector2(r["pos"]) + Vector2(r["dir"]) * (22.0 + 34.0 * i), "r": 18.0, "t": t, "max": t, "dmg": r["dmg"], "col": Color("#c8602a"), "after": 0.2, "de": "rechu"})

func _doi_hoi(n: int) -> void:
	shake = 0.4
	zones.clear()
	job["nt"] = 1.2
	pop(game.cam + Vector2(240, 84), "Quả đồng rơi! Tránh bóng tròn, coi chừng mảnh văng!" if n == 2 else "Năm rễ cùng lên! Né một nhịp, năm dân sẽ giữ rễ cho!", Color("#ffb27a"), 2.6, 12)
	if n == 3:
		job["nghi"] = 1.0
		for f in foes:
			if f["ai"] == "re":
				f["state"] = "an"

func _chu(dt: float) -> void:
	var c := than_cay()
	if hoi or c.is_empty():
		return
	var n: int = c["phase"]
	var re: Array = foes.filter(func(f: Dictionary) -> bool: return f["ai"] == "re")
	job["giu"] = maxf(0.0, job["giu"] - dt)
	for r in re:
		if r["state"] == "an":
			continue
		r["t"] -= dt
		if r["t"] <= 0.0:
			if r["state"] == "do":
				r["state"] = "xanh"
				r["t"] = 3.6 if n < 3 else 6.5
				shake = 0.15
				if n == 3 and job["giu"] <= 0.0:
					job["giu"] = 6.5
					stats["giure"] = stats.get("giure", 0) + 1
					game.sfx("goi")
					pop(game.cam + Vector2(240, 116), "Mỗi dân giữ một rễ! CHÉM ĐI!", Color("#8fe08f"), 1.8, 14)
			else:
				r["state"] = "an"
	job["nt"] -= dt
	if job["nt"] <= 0.0:
		if n == 3:
			if re.all(func(r: Dictionary) -> bool: return r["state"] == "an"):
				job["nt"] = 1.4
				for r in re:
					_do_len(r, 1.5)
		else:
			job["nt"] = 3.0
			var an: Array = re.filter(func(r: Dictionary) -> bool: return r["state"] == "an")
			an.shuffle()
			for r in an.slice(0, 2):
				_do_len(r, 1.15)
	job["qt"] -= dt
	if job["qt"] <= 0.0 and job["giu"] <= 0.0:      # canh quat: ca hang ngang, hoac ca cot doc
		job["qt"] = 6.5
		job["ngang"] = not job.get("ngang", false)
		var p: Vector2 = hero["pos"]
		if job["ngang"]:
			var x := ROOM.position.x + 12.0
			while x < ROOM.end.x:
				zones.append({"pos": Vector2(x, p.y), "r": 18.0, "t": 1.25, "max": 1.25, "dmg": c["dmg"], "col": Color("#c8963a"), "after": 0.2, "de": "rechu"})
				x += 30.0
		else:
			var y := ROOM.position.y + 12.0
			while y < ROOM.end.y:
				zones.append({"pos": Vector2(p.x, y), "r": 18.0, "t": 1.25, "max": 1.25, "dmg": c["dmg"], "col": Color("#c8963a"), "after": 0.2, "de": "rechu"})
				y += 30.0
	if n >= 2:
		job["dt"] -= dt
		if job["dt"] <= 0.0:
			job["dt"] = 3.4 if n == 2 else 4.6
			for i in 3:
				var p: Vector2 = hero["pos"] if i == 0 else Vector2(hero["pos"]) + Vector2.from_angle(randf() * TAU) * randf_range(50.0, 110.0)
				zones.append({"pos": p, "r": 20.0, "t": 1.05, "max": 1.05, "dmg": c["dmg"], "col": Color("#e0b060"), "after": 0.3, "de": "rechu", "no": randf() * TAU, "qua": true})

# ve rieng cua chuong 5, nam duoi chan nhan vat
func _ve_viec5() -> void:
	match String(job.get("kind", "")):
		"lua":
			var o: Vector2 = job["pos"]
			var r := tam_lua() + sin(clock * 7.0) * 2.0
			draw_set_transform(o, 0.0, Vector2(1.0, 0.8))
			draw_circle(Vector2.ZERO, r, Color(1.0, 0.72, 0.3, 0.17))
			draw_circle(Vector2.ZERO, r * 0.62, Color(1.0, 0.82, 0.4, 0.17))
			draw_arc(Vector2.ZERO, r, 0, TAU, 48, Color(1.0, 0.8, 0.4, 0.65), 1.5)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			for q in job["cui"]:
				game.art.draw(self, "cui", Vector2(q) + Vector2(0, 8))
				if not carrying and job["lua"] < 78.0:
					draw_arc(q, 17.0 + sin(clock * 5.0) * 2.0, 0, TAU, 24, Color("#ffe9a8"), 2.0)
			if carrying:
				draw_arc(o, 26.0 + sin(clock * 5.0) * 2.0, 0, TAU, 28, Color("#ffe9a8"), 2.0)
		"den":
			for l in job["dens"]:
				var o := chan_den(l)
				if l["sang"]:
					draw_circle(o, 34.0, Color(1.0, 0.85, 0.45, 0.16))
				draw_arc(o, 22.0, 0, TAU, 28, Color("#ffd86a") if l["sang"] else Color("#ff7a5a"), 2.0)
				if l["tat"] > 0.0:
					draw_arc(o, 22.0, -PI / 2, -PI / 2 + TAU * l["tat"], 28, Color("#ff5a3a") if l["sang"] else Color("#8fe08f"), 4.0)
		"sap":
			for q in job["goc"]:
				game.art.draw(self, "resap", Vector2(q) + Vector2(0, 22))
				if pha_nang() > 0:
					draw_set_transform(q, 0.0, Vector2(1.0, 0.66))
					draw_arc(Vector2.ZERO, 35.0, 0, TAU, 32, Color("#8fe08f"), 2.5)
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			if pha_nang() == 2:
				draw_rect(Rect2(game.cam, Vector2(480, 270)), Color(1.0, 0.62, 0.2, 0.17))
				for i in 16:
					var q: Vector2 = Vector2(game.cam) + Vector2(fmod(i * 97.0, 480.0), 110.0 + fmod(i * 41.0, 130.0))
					draw_circle(q, 3.0 + 2.0 * sin(clock * 6.0 + i), Color(0.1, 0.08, 0.14, 0.7))
			var x: float = job["mep"]
			if x > game.cam.x:
				draw_rect(Rect2(game.cam, Vector2(x - game.cam.x, 270)), Color(1.0, 0.55, 0.15, 0.32))
				draw_line(Vector2(x, game.cam.y), Vector2(x, game.cam.y + 270), Color("#ffd86a"), 3.0)
		"sau":
			for c in job["sau"]:
				var k := sau_noi(c)
				var q := Vector2(c["pos"])
				if k == 2:
					draw_arc(q, 14.0 + 6.0 * sin(clock * 3.0), 0, TAU, 20, Color(1, 1, 1, 0.35), 1.5)
				else:
					game.art.draw(self, "casau", q + Vector2(sin(clock * 40.0) if k == 1 else 0.0, 15), int(clock * 2.0), 0, false, k == 1 and fmod(clock, 0.24) < 0.12)
			draw_rect(Rect2(job["a"].x - 4.0 if job["luot"] == 1 else job["b"].x, ROOM.position.y, 4, ROOM.size.y), Color("#8fe08f", 0.6))
			if job["luot"] == 1:
				game.beast(self, "tho", Vector2(job["a"]) + Vector2(-16, 0), clock * 2.0)
		"long":
			if job.has("vet"):
				for i in range(1, job["vet"].size()):
					draw_line(Vector2(job["vet"][i - 1]) + Vector2(0, 8), Vector2(job["vet"][i]) + Vector2(0, 8), Color("#4a2f1c"), 7.0)
				for i in range(1, job["vet"].size()):
					draw_line(Vector2(job["vet"][i - 1]) + Vector2(0, 6), Vector2(job["vet"][i]) + Vector2(0, 6), Color("#b98a5a"), 1.5)
	for z in zones:
		if z.has("da"):
			var k: float = clampf(1.0 - z["t"] / z["max"], 0.0, 1.0)
			game.art.draw(self, "da1", Vector2(z["pos"]) + Vector2(sin(clock * 40.0), 10), 0, 0, false, false, 0.35 + 0.65 * k)
		elif z.has("qua"):
			var k: float = clampf(1.0 - z["t"] / z["max"], 0.0, 1.0)
			var q: Vector2 = Vector2(z["pos"]) - Vector2(0, 170.0 * (1.0 - k))
			draw_circle(q, 7.0, Color("#6a4426"))
			draw_circle(q, 6.0, Color("#d8dce8"))
			draw_circle(q - Vector2(2, 2), 2.0, Color.WHITE)

# ve chong len tren cung: den tren ngon cay, ngon lua
func _ve_viec5_tren() -> void:
	match String(job.get("kind", "")):
		"lua":
			var o: Vector2 = job["pos"]
			for i in 5:
				hu.spr("lua", o + Vector2((i - 2) * 5.0, -2.0 - fmod(clock * 26.0 + i * 7.0, 8.0 + job["lua"] * 0.16)), 0.0, 1.0 + job["lua"] * 0.016)
		"den":
			for l in job["dens"]:
				var o := Vector2(l["pos"]) + Vector2(0, -66)
				if l["sang"]:
					draw_circle(o, 17.0 + sin(clock * 6.0) * 2.0, Color(1.0, 0.9, 0.5, 0.35))
				game.art.draw(self, "denao", o + Vector2(0, 12), 0, 0, false, false, 1.0, Color.WHITE if l["sang"] else Color(0.35, 0.33, 0.42))
		"cay":
			if job["giu"] > 0.0:
				for i in RE_CHO.size():
					var q: Vector2 = Vector2(job["pos"]) + RE_CHO[i] + Vector2(-19.0 if i < 3 else 19.0, 4)
					draw_line(q, Vector2(job["pos"]) + RE_CHO[i] + Vector2(0, -10), Color("#e0c888"), 2.0)
					game.beast(self, NAM_DAN[i], q, clock * 2.0, i >= 3, 0.8 if NAM_DAN[i] == "ailac" else 1.0, 1)

func _vut(f: Dictionary, t: float) -> void:
	f["state"] = "bong"
	f["vut"] = true
	f["t"] = t
	f["chay"] = 0.0
	f["sting"] = 0.0
	pop(Vector2(f["pos"]) + Vector2(0, -50), "Bay lên! Tránh vệt bóng, rồi chém lúc nó CHẠM ĐẤT!", Color("#ffe14d"), 1.3, 11)

func _phase3(f: Dictionary) -> void:
	var r: float = f["hp"] / f["max"]
	var n := 3 if r < 0.45 else (2 if r < 0.75 else 1)
	if n <= f["phase"]:
		return
	f["phase"] = n
	var s: String = {"chan": ["Nó biết tàng hình! Nhìn dấu chân!", "Nó sắp cuộn người! Né ngang khi nó lao tới!"], "bang": ["Nó dang cánh quạt gió! Coi chừng mép vực!", "Nó nổi điên, sà ba lần liền!"]}[f["ai"]][n - 2]
	pop(game.cam + Vector2(240, 84), s, Color("#ffb27a"), 2.2, 12)

func _boss_phase(f: Dictionary) -> void:
	var r: float = f["hp"] / f["max"]
	if f["phase"] == 1 and r < 0.6:
		f["phase"] = 2
		pop(game.cam + Vector2(240, 84), "Mặt đất nứt! Chạy khỏi vòng đỏ!", Color("#ffb27a"), 2.0, 12)
	elif f["phase"] == 2 and r < 0.25:
		f["phase"] = 3
		f["state"] = "rest"
		f["stun"] = 3.0
		for i in 3:
			_spawn("nang", Vector2(f["pos"]) + Vector2.from_angle(TAU * i / 3.0) * 50.0)
		rain = 3.0
		shots.clear()
		zones.clear()
		pop(game.cam + Vector2(240, 84), "Cóc nghiến răng. Mưa! Hạn Thần choáng!", Color("#9fe8ff"), 2.4, 12)

func _shots(dt: float) -> void:
	for s in shots.duplicate():
		s["pos"] += Vector2(s["v"]) * dt
		s["t"] -= dt
		if Vector2(s["pos"]).distance_to(hero["pos"]) < 10.0:
			hit_hero(s["dmg"], s["v"], s["de"])
			s["t"] = 0.0
		if s["t"] <= 0.0 or not ROOM.grow(12).has_point(s["pos"]):
			shots.erase(s)

# ---------- ve ----------
func _draw() -> void:
	for z in zones:
		if z["t"] > 0.0:
			var k: float = 1.0 - z["t"] / z["max"]
			draw_circle(z["pos"], z["r"], Color(1, 0.2, 0.1, 0.22))
			draw_circle(z["pos"], z["r"] * k, Color(1, 0.2, 0.1, 0.3))
			draw_arc(z["pos"], z["r"], 0, TAU, 28, Color("#ff5a2a"), 1.5)
		else:
			draw_circle(z["pos"], z["r"], Color(z["col"], 0.6))
	for z in zones:
		if z.has("long"):
			var k: float = clampf(1.0 - z["t"] / z["max"], 0.0, 1.0)
			hu.spr("long", Vector2(z["pos"]) - Vector2(0, 90.0 * (1.0 - k)), PI / 2, 2.0, Color(1, 1, 1, 0.4 + 0.6 * k))
	for e in fx:
		if e.get("fn", "") == "linh_hien":       # linh thu dung sau, net chieu de len tren
			_draw_fx(e)
	for e in fx:
		if e.get("fn", "") != "linh_hien":
			_draw_fx(e)
	game.lop.ve_dat(false)
	for f in foes:
		_draw_tell(f)
	if job.get("kind", "") == "yem" and job.has("lo"):
		_draw_coc()
	_ve_viec5()
	if v6.a != null:
		v6.ve_duoi()
		v7.ve_duoi()
		v8.ve_duoi()
		v10.ve_duoi()
		v9.ve_duoi()
	if job.has("re"):
		for r in job["re"]:
			if r["bat"]:
				draw_circle(r["pos"], 17.0, Color(1, 0.4, 0.2, 0.22 + 0.1 * sin(clock * 8.0)))
				game.art.draw(self, "re", Vector2(r["pos"]) + Vector2(sin(clock * 30.0), 8))
				draw_arc(r["pos"], 17.0, 0, TAU, 24, Color("#ffd86a"), 2.0)
			else:
				draw_circle(r["pos"], 5.0, Color(0.3, 0.2, 0.12, 0.6))
	if job.has("che"):
		for q in job["che"]:
			draw_arc(q, 32.0, 0, TAU, 30, Color(0.6, 1, 0.6, 0.25 if gust() == 0 else 0.8), 2.0)
		if gust() > 0:
			for i in 26:
				var q: Vector2 = game.cam + Vector2(480.0 - fmod(i * 83.0 + clock * (520.0 if gust() == 2 else 160.0), 500.0), fmod(i * 47.0, 270.0))
				draw_line(q, q + Vector2(30.0 if gust() == 2 else 12.0, -4), Color(1, 1, 1, 0.55 if gust() == 2 else 0.3), 1.5)
	if job.get("kind", "") == "giu":
		if job.get("hinh", "to") != "":
			game.art.draw(self, job.get("hinh", "to"), job["pos"] + Vector2(0, 13))
		draw_rect(Rect2(job["pos"] + Vector2(-20, 18), Vector2(40, 4)), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(job["pos"] + Vector2(-20, 18), Vector2(40.0 * clampf(job["hp"] / job["max"], 0, 1), 4)), Color("#6fc46f"))
	elif job.get("kind", "") == "long":
		for i in range(job["done"], job["pts"].size()):
			var on: bool = i == job["done"]
			if job.has("hinhs"):
				if on:
					game.art.draw(self, job["hinhs"][i], Vector2(job["pts"][i]) + Vector2(0, 10.0 + sin(clock * 4.0) * 2.0), 0, 0, false, false, 1.0, Color(1, 1, 1, 1.0 if foes.is_empty() else 0.5))
					draw_arc(job["pts"][i], 18.0 + sin(clock * 5.0) * 2.0, 0, TAU, 24, Color("#ffe9a8") if foes.is_empty() else Color("#8a8494"), 2.0)
				continue
			if job.has("chan"):          # vet chan khong lo
				var q: Vector2 = job["pts"][i]
				draw_set_transform(q, 0.35, Vector2(1.0, 1.5))
				draw_circle(Vector2.ZERO, 9.0, Color(0.2, 0.12, 0.07, 0.75 if on else 0.35))
				for t in 4:
					draw_circle(Vector2(-6.0 + 4.0 * t, -11.0), 2.3, Color(0.2, 0.12, 0.07, 0.75 if on else 0.35))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				if on:
					draw_arc(q, 18.0 + sin(clock * 5.0) * 2.0, 0, TAU, 24, Color("#ffe9a8"), 2.0)
				continue
			hu.spr("long", job["pts"][i] + Vector2(0, sin(clock * 4.0) * 2.0 if on else 0.0), -0.6, 1.8 if on else 1.2, Color(1, 1, 1, 1.0 if on else 0.45))
			if on:
				draw_arc(job["pts"][i], 13.0 + sin(clock * 5.0) * 2.0, 0, TAU, 24, Color("#ffe9a8"), 2.0)
	elif job.get("kind", "") == "ganh":
		if job.has("trieu"):
			var w := clampf(sin(TAU * fmod(clock, 7.0) / 7.0) * -0.5 + 0.5, 0.0, 1.0)
			draw_circle(job["b"], 22.0, Color("#5ac8a0" if low_tide() else "#d8603a", 0.35))
			for i in 3:
				draw_arc(Vector2(job["b"]) + Vector2(26.0 - 30.0 * w, 0), 26.0 + i * 9.0, -1.2, 1.2, 14, Color(1, 1, 1, 0.65 - i * 0.18), 2.0)
		draw_arc(job["b"] if carrying else job["a"], 18.0 + sin(clock * 5.0) * 2.0, 0, TAU, 24, Color("#ffe9a8"), 2.0)
	var order: Array = []
	var view := Rect2(game.cam, Vector2(480, 270)).grow(20)
	for q in game.near_props(view):
		order.append([q[2], "p", q])
	for t in game.things:
		if fighting and foes.any(func(f: Dictionary) -> bool: return f["kind"] == t["id"]):
			continue   # dang dau suc voi chinh con nay
		order.append([t["pos"].y + 9.0, "t", t])
	for a in allies:
		order.append([a["pos"].y + 9.0, "a", a])
	for q in cols:
		order.append([q.y + 6.0, "c", ["cot", q]])
	for q in game.broken:
		order.append([q.y + 6.0, "c", ["cotgay", q]])
	if job.get("kind", "") == "hotong":
		order.append([job["pos"].y + 12.0, "x", job])
	for r in job.get("rao", []):
		if r["x"] > 0.0 and absf(r["x"] - game.cam.x - 240.0) < 270.0:
			var y: float = r["y"].x
			while y <= r["y"].y + 6.0:
				order.append([y + 8.0, "c", ["chong", Vector2(r["x"] + (4.0 if int(y / 20.0) % 2 else -4.0), y)]])
				y += 20.0
	for f in foes:
		if f["ai"] != "cay" or f.has("quy"):
			order.append([f["pos"].y + f["r"] * 0.8, "f", f])
	if job.get("kind", "") == "sap":
		order.append([job["ban"].y + 9.0, "b", job["ban"]])
	order.append([hero["pos"].y + 9.0, "h", hero])
	game.rot.xep(order)
	if game.bht.o():
		game.bht_canh.xep(order)
		game.mang.pho.xep(order)
	order.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	for o in order:
		match o[1]:
			"p": game.draw_prop(self, o[2])
			"c": game.art.draw(self, o[2][0], o[2][1] + Vector2(0, 10))
			"x":
				var q: Vector2 = job["pos"]
				game.shadow(self, q + Vector2(0, 14), 1.6)
				game.art.draw(self, job["hinh"], q + Vector2(0, 17.0 + (sin(clock * 12.0) if job.get("di", false) else 0.0)))
				draw_rect(Rect2(q + Vector2(-20, 20), Vector2(40, 4)), Color(0, 0, 0, 0.6))
				draw_rect(Rect2(q + Vector2(-20, 20), Vector2(40.0 * clampf(job["hp"] / job["max"], 0, 1), 4)), Color("#6fc46f"))
				if not job.get("di", false) and foes.is_empty():
					draw_arc(q, 95.0, 0, TAU, 40, Color(1, 0.9, 0.6, 0.35), 1.5)
			"t": game.draw_thing(self, o[2])
			"b": game.beast(self, "damsan", o[2], clock * 2.0, false, 1.0, 1)
			"a": _draw_ally(o[2])
			"f": _draw_foe(o[2])
			"h": _draw_hero()
			"roi": game.rot.ve(self, o[2])
			"bht": o[2].call(self)
	_ten_khoi()
	if game.bht.o():
		game.bht_canh.ve_loi(self)
		game.mang.pho.ve_ten(self)
	for e in fx:
		if e["kind"] == "rieng":
			if e["theo"]:
				e["pos"] = hero["pos"]
			hu.ve(e["fn"], e, 1.0 - e["t"] / e["max"])
	_ve_viec5_tren()
	if v6.a != null:
		v6.ve_tren()
		v7.ve_tren()
		v8.ve_tren()
		v10.ve_tren()
		v9.ve_tren()
	game.rot.ve_ten(self)
	game.nang.ve_mui(self)
	for g in guests:
		draw_circle(g["pos"], 24.0, Color(1, 0.95, 0.6, 0.35 * minf(1.0, g["t"])))
		game.beast(self, g["id"], g["pos"] + Vector2(0, 6), clock, false, 1.6)
	for s in shots:                 # dan mang mau he cua con quai ban ra, co duoi
		var he: String = FOES[s["de"]]["he"] if FOES.has(s.get("de", "")) else "Mộc"
		var v := Vector2(s["v"]).normalized()
		for i in 4:
			draw_circle(Vector2(s["pos"]) - v * (4.0 + 5.0 * i), 4.2 - i * 0.9, Color(MAU_HE[he], 0.5 - 0.11 * i))
		draw_circle(s["pos"], 6.0, Color("#1d1a26"))
		draw_circle(s["pos"], 5.0, MAU_HE[he])
		hu.spr(game.lop.HAT[he], s["pos"], clock * 9.0, 1.1, Color.WHITE)
	game.lop.ve_dat(true)
	game.lop.khong_khi()
	if rain > 0.0:
		for i in 60:
			var p: Vector2 = game.cam + Vector2(fmod(i * 83.0 + clock * 60.0, 480.0), fmod(i * 47.0 + clock * 420.0, 270.0))
			draw_line(p, p + Vector2(-2, 9), Color(0.7, 0.85, 1, 0.6), 1.0)
	for f in foes:                  # mui ten chi quai dang o ngoai man hinh
		if f["ai"] in ["cay", "re"]:
			continue
		var in_v := Rect2(game.cam, Vector2(480, 270)).grow(-10)
		if not in_v.grow(10 + f["r"] * 0.5).has_point(f["pos"]):
			var q: Vector2 = Vector2(f["pos"]).clamp(in_v.position, in_v.end)
			var d: Vector2 = (Vector2(f["pos"]) - q).normalized()
			draw_colored_polygon(PackedVector2Array([q + d * 8.0, q + d.orthogonal() * 6.0 - d * 3.0, q - d.orthogonal() * 6.0 - d * 3.0]), Color("#ff5a2a") if f["state"] == "bao" else Color("#ffd86a"))
	var top: float = game.cam.y + (74.0 if foes.any(func(f: Dictionary) -> bool: return f["ai"] in BOSS or f.has("to")) else (84.0 if fighting and job.has("kind") else 10.0))      # khong de len thanh mau boss
	for p in pops:
		var w: float = game.font.get_string_size(p["s"], HORIZONTAL_ALIGNMENT_LEFT, -1, p["size"]).x
		var at := Vector2(clampf(p["pos"].x - w / 2, game.cam.x + 4, game.cam.x + 476 - w), maxf(p["pos"].y, top))
		draw_string_outline(game.font, at, p["s"], HORIZONTAL_ALIGNMENT_LEFT, -1, p["size"], 4, Color.BLACK)
		draw_string(game.font, at, p["s"], HORIZONTAL_ALIGNMENT_LEFT, -1, p["size"], p["c"])

func _draw_fx(e: Dictionary) -> void:
	var k: float = 1.0 - e["t"] / e["max"]
	var p: Vector2 = e["pos"]
	var c := Color(e["col"], (1.0 - k) * 0.55)
	match String(e["kind"]):
		"do_moi":
			game.phep.ve_do(e, k)
		"ten", "kiemkhi":
			game.phep.ve_ten(e, k)
		"set":
			var q := p + Vector2(8, -150)
			for i in 6:
				var z := p.lerp(p + Vector2(8, -150), 1.0 - (i + 1) / 6.0) + Vector2(randf_range(-9, 9) if i < 5 else 0.0, 0)
				draw_line(q, z, Color(1, 0.95, 0.6, 1.0 - k), 4.0)
				draw_line(q, z, Color(1, 1, 1, 1.0 - k), 1.5)
				q = z
			draw_circle(p, 14.0 * (1.0 - k), Color(1, 0.95, 0.6, 0.5))
		"vong":
			var r: float = e["r"] * (0.35 + 0.65 * minf(1.0, k * 1.6))
			draw_circle(p, r, Color(c, c.a * 0.22))
			draw_arc(p, r, 0, TAU, 40, c, 5.0 * (1.0 - k) + 1.0)
			draw_arc(p, r * 0.72, clock * 9.0, clock * 9.0 + 4.0, 24, Color(1, 1, 1, c.a * 0.8), 2.0)
		"hut":
			for i in 3:
				var r: float = e["r"] * maxf(0.08, 1.0 - k - i * 0.2)
				draw_arc(p, r, -clock * 8.0 + i * 2.0, -clock * 8.0 + i * 2.0 + 4.2, 28, c, 3.0)
		"non":
			var a: float = Vector2(e["dir"]).angle()
			var w: float = e["arc"]
			for i in 3:
				var r: float = e["r"] * (0.62 + 0.19 * i)
				var x0: float = a - w * e["side"]
				var x1: float = a + (-w + 2.0 * w * minf(1.0, k * 1.8 + 0.2)) * e["side"]
				draw_arc(p, r, minf(x0, x1), maxf(x0, x1), 18, c if i != 1 else Color(1, 1, 1, c.a), 4.0 - i)
		"dai":
			var d: Vector2 = e["dir"]
			var end: Vector2 = p + d * float(e["r"]) * minf(1.0, 0.4 + k * 1.4)
			draw_line(p + d * 10.0, end, Color(c, c.a * 0.35), e["w"] * 2.0)
			draw_line(p + d * 10.0, end, c, e["w"] * 0.6)
			draw_line(p + d * 10.0, end, Color(1, 1, 1, c.a), 2.0)

func _draw_tell(f: Dictionary) -> void:
	var p0: Vector2 = f["pos"]
	if f["ai"] == "chan":
		for d in dau_chan:
			var al: float = minf(1.0, d["t"])
			for i in 3:
				draw_circle(Vector2(d["pos"]) + Vector2.from_angle(d["a"] + (i - 1) * 0.7) * 5.0, 1.8, Color(0.05, 0.12, 0.05, al * 0.9))
			draw_circle(d["pos"], 3.4, Color(0.05, 0.12, 0.05, al * 0.9))
			draw_arc(d["pos"], 6.5, 0, TAU, 14, Color(0.85, 1.0, 0.5, al * 0.55), 1.2)
		if f["state"] == "bao":
			if f["move"] == "quat":
				var k: float = 1.0 - f["t"] / 0.95
				draw_circle(p0, QUAT, Color(1, 0.2, 0.1, 0.16))
				draw_circle(p0, QUAT * k, Color(1, 0.2, 0.1, 0.18))
				draw_arc(p0, QUAT, 0, TAU, 48, Color(1, 0.35, 0.2, 0.8), 2.0)
			else:
				draw_line(p0, p0 + Vector2(f["dir"]) * (140.0 if f["move"] == "cuon" else 112.0), Color(1, 0.2, 0.1, 0.32), 40.0)
		return
	if f["ai"] == "bang":
		if f["move"] == "gio" and f["state"] in ["bao", "danh"]:
			var s: float = Vector2(f["dir"]).x
			var x := vuc_x(s)
			var end: float = ROOM.end.x + 14.0 if s > 0.0 else ROOM.position.x - 14.0
			draw_rect(Rect2(minf(x, end), ROOM.position.y, absf(end - x), ROOM.size.y), Color(0.03, 0.01, 0.08, 0.85))
			for i in 9:
				var y := ROOM.position.y + 12.0 + i * ROOM.size.y / 9.0
				draw_colored_polygon(PackedVector2Array([Vector2(x, y - 13), Vector2(x + s * (8.0 + (i % 3) * 4.0), y), Vector2(x, y + 13)]), Color("#625e76"))
			draw_line(Vector2(x, ROOM.position.y), Vector2(x, ROOM.end.y), Color("#ff5a3a"), 2.0)
			for i in 14:
				var q := Vector2(ROOM.position.x + fmod(i * 97.0 + clock * 330.0, ROOM.size.x), ROOM.position.y + fmod(i * 53.0, ROOM.size.y))
				if s < 0.0:
					q.x = ROOM.end.x - (q.x - ROOM.position.x)
				draw_line(q, q - Vector2(s * 34.0, 0), Color(1, 1, 1, 0.45 if f["state"] == "danh" else 0.18), 1.5)
		elif f["move"] == "vuot" and f["state"] == "bao":
			draw_line(p0, p0 + Vector2(f["dir"]) * 290.0, Color(1, 0.2, 0.1, 0.32), 46.0)
		elif f["state"] == "bong":
			var k: float = clampf(1.0 - f["t"] / 1.5, 0.0, 1.0)
			var set: bool = f["t"] <= 0.42
			draw_circle(p0, SA, Color(1, 0.15, 0.1, 0.35) if set else Color(0, 0, 0, 0.22))
			draw_arc(p0, SA, 0, TAU, 36, Color("#ff5a3a") if set else Color(1, 0.9, 0.6, 0.6), 2.0)
			draw_set_transform(p0, 0.0, Vector2(1.0, 0.45))
			draw_circle(Vector2.ZERO, 12.0 + 26.0 * k, Color(0, 0, 0, 0.55))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		elif f["state"] == "dap":
			draw_arc(p0, 40.0 + sin(clock * 20.0) * 3.0, 0, TAU, 36, Color("#8fe08f"), 3.0)
		return
	if f["ai"] == "cong":
		v6.ve_bao(f)
		return
	if f["ai"] in ["hoabi", "hoagia"]:
		v8.ve_bao(f)
		return
	if f["ai"] in ["laodo", "chot"]:
		v10.ve_bao(f)
		return
	if f["ai"] == "sanb":
		return
	if f["ai"] == "thap":
		v7.ve_bao(f)
		return
	if f["ai"] == "ke":
		if f["state"] == "bao" and f["move"] == "mo":
			draw_line(f["pos"], Vector2(f["pos"]) + Vector2(f["dir"]) * 92.0, Color(1, 0.2, 0.1, 0.32), 26.0)
		elif f["state"] == "bao" and f["move"] == "gay":
			var k: float = 1.0 - f["t"] / 1.9
			draw_circle(f["pos"], 250.0 * k, Color(1, 0.85, 0.2, 0.10))
			draw_arc(f["pos"], 250.0 * k, 0, TAU, 48, Color(1, 0.8, 0.2, 0.7), 2.0)
			for q in cols:
				draw_circle(safe_spot(q, f["pos"]), 12.0 + sin(clock * 9.0) * 1.5, Color(0.4, 1, 0.5, 0.45))
		return
	if f["state"] == "bao":
		var red := Color(1, 0.2, 0.1, 0.3)
		var p: Vector2 = f["pos"]
		var d: Vector2 = f["dir"]
		if f["ai"] in ["lao", "bay"]:
			var far := 126.0 if f["ai"] == "lao" else 48.0
			draw_line(p, p + d * far, red, f["r"] * 2.0)
		elif f["ai"] == "xa":
			draw_line(p, p + d * 160.0, Color(1, 0.4, 0.1, 0.4), 2.0)
		elif f["move"] == "thuong":
			draw_colored_polygon(_cone(p, d, 118.0), red)
	elif f["state"] == "danh" and f["ai"] == "boss" and f["move"] == "thuong":
		draw_colored_polygon(_cone(f["pos"], f["dir"], 118.0), Color(1, 0.55, 0.15, 0.75))

func _cone(p: Vector2, d: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array([p])
	for i in 9:
		pts.append(p + d.rotated(-0.55 + 1.1 * i / 8.0) * r)
	return pts

func _draw_coc() -> void:
	var c := coc_nay()
	if job["nho"] >= 5 and not c.is_empty():      # nuoc dang: chi con go dat
		var o: Vector2 = job["go"]
		var k: float = job["kho"]
		var pts := PackedVector2Array()
		for i in 49:
			var a := TAU * i / 48.0
			pts.append(o + Vector2.from_angle(a) * (k + sin(a * 5.0 + clock * 2.0) * 3.0) * Vector2(1.0, 0.74))
		for i in 48:
			var u := (pts[i] - o).normalized() * 620.0
			var w := (pts[i + 1] - o).normalized() * 620.0
			draw_colored_polygon(PackedVector2Array([pts[i], pts[i + 1], pts[i + 1] + w, pts[i] + u]), Color(0.23, 0.50, 0.70, 0.62))
		draw_polyline(pts, Color("#e8f8ff", 0.9), 2.5)
	for q in job["lo"]:
		game.art.draw(self, "cocgay", Vector2(q) + Vector2(0, 8))
	var ds: Array = foes.filter(func(f: Dictionary) -> bool: return f["ai"] == "yem")
	ds.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["stt"] < b["stt"])
	for i in ds.size() - 1:             # net noi hinh sao, chi coc ke tiep
		var a: Vector2 = ds[i]["pos"]
		var b: Vector2 = ds[i + 1]["pos"]
		if i == 0:
			for j in 12:
				var t := fmod((j + clock * 1.6) / 12.0, 1.0)
				draw_circle(a.lerp(b, t) + Vector2(0, 4), 2.0, Color("#ffd86a", 0.75))
		else:
			draw_line(a + Vector2(0, 4), b + Vector2(0, 4), Color("#c8413c", 0.22), 1.5)
	if not c.is_empty() and not hoi:
		var r := 20.0 + sin(clock * 5.0) * 3.0
		draw_circle(c["pos"], r, Color(1, 0.85, 0.3, 0.28))
		draw_arc(c["pos"], r, 0, TAU, 30, Color("#ffe14d"), 2.5)
		var man := Rect2(Vector2(game.cam) + Vector2(14, 66), Vector2(452, 190))
		if not man.has_point(c["pos"]):      # coc sang nam ngoai khung: mui ten chi phia
			var q := Vector2(c["pos"]).clamp(man.position, man.end)
			var h := (Vector2(c["pos"]) - Vector2(hero["pos"])).normalized() * (9.0 + sin(clock * 8.0) * 2.0)
			draw_colored_polygon(PackedVector2Array([q + h, q + h.orthogonal() * 0.7 - h * 0.5, q - h.orthogonal() * 0.7 - h * 0.5]), Color("#ffe14d"))

func _draw_foe(f: Dictionary) -> void:
	if f.has("pbg"):                 # bong cua boss pho ban
		v9.pb.ve_boss(f)
		return
	if f["ai"] == "sanb":
		v9.ve_san.boss(v9, f)
		return
	var p: Vector2 = f["pos"]
	var r: float = f["r"]
	if f["ai"] == "cay":             # than cay la canh vat; luc quy chi hien chu
		var w5: float = game.font.get_string_size("Rồi sao nữa?", HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x / 2.0
		draw_string_outline(game.font, p + Vector2(-w5, 34), "Rồi sao nữa?", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 5, Color("#1d1a26"))
		draw_string(game.font, p + Vector2(-w5, 34), "Rồi sao nữa?", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#ffe9a8"))
		return
	if f["ai"] == "re":
		if f["state"] == "an":
			draw_circle(p + Vector2(0, 8), 6.0, Color(0.35, 0.2, 0.1, 0.55))
			return
		var do_len: bool = f["state"] == "do"
		draw_circle(p + Vector2(0, 6), 17.0, Color(1, 0.25, 0.1, 0.3) if do_len else Color(0.4, 1, 0.4, 0.28 + 0.1 * sin(clock * 6.0)))
		draw_arc(p + Vector2(0, 6), 17.0, 0, TAU, 28, Color("#ff5a3a") if do_len else Color("#8fe08f"), 2.5)
		game.art.draw(self, "rechu", p + Vector2(sin(clock * 45.0) * 1.5 if do_len else sin(clock * 3.0), 14), 0, 0, f["pos"].x > job["pos"].x, f["flash"] > 0.0, 1.0, Color(1.0, 0.5, 0.42) if do_len else Color(0.62, 1.0, 0.6))
		return
	if f["ai"] == "yem" and not f.has("quy"):
		var now := dung_luot(f)
		game.shadow(self, p + Vector2(0, 8), 1.1)
		game.art.draw(self, "cocyem", p + Vector2(sin(clock * 50.0) if f["flash"] > 0.0 else 0.0, 12), 0, 0, false, f["flash"] > 0.0, 1.0, Color.WHITE if now else Color(0.62, 0.58, 0.72))
		if now:
			draw_rect(Rect2(p + Vector2(-16, 16), Vector2(32, 4)), Color(0, 0, 0, 0.6))
			draw_rect(Rect2(p + Vector2(-16, 16), Vector2(32.0 * clampf(f["hp"] / f["max"], 0, 1), 4)), Color("#ffd23f"))
		return
	if f.get("vut", false):
		var h: float = 300.0 * minf(1.0, f["t"] / 0.42) if f["t"] < 0.42 else 300.0
		if f["t"] < 0.42:
			game.art.draw(self, f["kind"], p + Vector2(0, r - h), 1)
		return
	if f.get("an", false) and f["stun"] <= 0.0 and fighting:
		if fmod(clock, 0.9) < 0.12:
			game.art.draw(self, f["kind"], p + Vector2(0, r * 0.85 + 2.0), 0, 0, false, false, 1.0, Color(0.7, 1, 0.7, 0.10))
		return
	if f["state"] == "bao":
		p += Vector2(sin(clock * 60.0), 0)
	var lift := 8.0 if f["ai"] == "xa" else 0.0
	lift += sin(PI * f.get("air", 0.0) / 0.35) * 24.0
	if f.has("cao"):
		lift += 9.0
	if f.get("bayc", false):
		lift += 34.0
	var v: Vector2 = Vector2(hero["pos"]) - p if not f.has("khien") else Vector2(f["dir"])
	var hinh: String = f.get("hinh", f["kind"]) if not (f["kind"] == "hoabi" and f.has("quy")) else "ba"
	var human: bool = game.art.spr[hinh]["rows"] > 1
	var row := 0 if not human else (1 if absf(v.x) > absf(v.y) else (0 if v.y > 0.0 else 2))
	var tint := Color.WHITE
	if f["kind"] == "thu5":
		tint = MAU_HE[f["he"]]
	if f.has("ma"):          # ma troi chi hien ro khi sap danh hoac bi choang
		tint.a = 1.0 if f["state"] in ["bao", "danh"] or f["stun"] > 0.0 or game.nang.deo("dao3b") else 0.38 + 0.12 * sin(clock * 4.0)
	if f["kind"] != "quytrao" and not v8.khong_bong(f):
		game.shadow(self, p + Vector2(0, r * 0.8), r / 9.0)
	if f.get("nga", 0.0) > 0.0:
		for i in 5:
			hu.spr("da", p + Vector2((i - 2) * 6.0, 4.0 - absf(i - 2) * -1.5 + sin(clock * 20.0 + i)), i, 1.3, Color("#d8a070"))
	else:
		if f.has("ta"):
			game.rot.ve_vien(self, f, hinh, p + Vector2(0, r * 0.85 + 2.0 - lift), int(clock * (7.0 if human else 5.0) + f["side"]), row, v.x < 0.0 and row != 2 and (not human or row == 1))
		game.art.draw(self, hinh, p + Vector2(0, r * 0.85 + 2.0 - lift), int(clock * (7.0 if human else 5.0) + f["side"]), row, v.x < 0.0 and row != 2 and (not human or row == 1), f["flash"] > 0.0, f.get("to", f.get("ta", 1.35 if f["kind"] in ["hoabi", "hoabi2"] else 1.0)), tint)
	if f.has("khien") and f["stun"] <= 0.0 and f["state"] != "rest":
		var a := v.angle()
		draw_arc(p, 14.0, a - 0.8, a + 0.8, 10, Color("#5a3a1c"), 6.0)
		draw_arc(p, 14.0, a - 0.75, a + 0.75, 10, Color("#d9a441"), 3.5)
	if f.get("chay", 0.0) > 0.0:
		for i in 3:
			hu.spr("lua", p + Vector2((i - 1) * r * 0.7, r * 0.3 - fmod(clock * 22.0 + i * 5.0, 12.0) - lift), 0.0, 1.3)
	if f.get("suong", 0.0) > 0.0:
		draw_arc(p + Vector2(0, r * 0.7), r + 3.0, 0, TAU, 20, Color("#bfe8ff", 0.8), 2.0)
	if f.get("lo", 0.0) > 0.0:
		draw_arc(p - Vector2(0, lift), r + 5.0, clock * 3.0, clock * 3.0 + 4.5, 18, MAU_HE["Kim"], 1.5)
	r += lift + (14.0 if f["ai"] in BOSS else 3.0)
	if f.has("quy"):
		var w: float = game.font.get_string_size("Rồi sao nữa?", HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x / 2.0
		draw_string_outline(game.font, p + Vector2(-w, -r - 34), "Rồi sao nữa?", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 5, Color("#1d1a26"))
		draw_string(game.font, p + Vector2(-w, -r - 34), "Rồi sao nữa?", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#ffe9a8"))
	if f.get("dau_t", 0.0) > 0.0:
		dot(p + Vector2(0, -r - 11), f["dau"], 1.0 if f["dau_t"] > 1.0 or int(clock * 10.0) % 2 == 0 else 0.35)
	if f.get("khung", 0.0) > 0.0:
		for i in 7:               # chu bay lon xon quanh con quai
			var a := clock * 2.2 + TAU * i / 7.0
			var q := p + Vector2(cos(a) * (f["r"] + 11.0), sin(a) * (f["r"] + 4.0) - 3.0 + sin(clock * 6.0 + i * 2.0) * 3.0)
			draw_string_outline(game.font, q, "rồisao?"[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 4, Color("#1d1a26"))
			draw_string(game.font, q, "rồisao?"[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#ffe9a8"))
		draw_arc(p, f["r"] + 6.0, -PI / 2, -PI / 2 + TAU * f["khung"] / KHUNG, 28, Color("#ffd86a"), 2.0)
	if f["stun"] > 0.0:
		for i in 3:
			draw_circle(p + Vector2(cos(clock * 6.0 + i * 2.1) * r, -r - 6 + sin(clock * 6.0 + i * 2.1) * 3), 1.8, Color("#ffe14d"))
	if f["state"] == "bao":
		draw_string(game.font, p + Vector2(-2, -r - 8), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#ff5a2a"))
	r = f["r"]
	if not f["ai"] in BOSS + ["truy"] and f["kind"] != "hoabi2":
		draw_rect(Rect2(p + Vector2(-12, r + 4), Vector2(24, 3)), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(p + Vector2(-12, r + 4), Vector2(24.0 * clampf(f["hp"] / f["max"], 0, 1), 3)), Color("#d9534f"))

# dau he: moi he mot mau va mot hinh, de nguoi mu mau van doc duoc
func dot(c: Vector2, he: String, al := 1.0) -> void:
	var s: PackedVector2Array = {"Kim": PackedVector2Array([Vector2(0, -5), Vector2(4, 0), Vector2(0, 5), Vector2(-4, 0)]), "Mộc": PackedVector2Array([Vector2(-4, 4), Vector2(-3, -2), Vector2(4, -5), Vector2(3, 2)]),
		"Thủy": PackedVector2Array([Vector2(0, -5), Vector2(3, 0), Vector2(3, 3), Vector2(0, 5), Vector2(-3, 3), Vector2(-3, 0)]), "Hỏa": PackedVector2Array([Vector2(-4, 4), Vector2(-4, -1), Vector2(-1, -1), Vector2(1, -5), Vector2(4, 0), Vector2(4, 4)]), "Thổ": PackedVector2Array([Vector2(-4, -4), Vector2(4, -4), Vector2(4, 4), Vector2(-4, 4)])}[he]
	var big := PackedVector2Array()
	var small := PackedVector2Array()
	for q in s:
		big.append(c + q * 1.45)
		small.append(c + q)
	draw_colored_polygon(big, Color(Color("#1d1a26"), al))
	draw_colored_polygon(small, Color(MAU_HE[he], al))

func _draw_ally(a: Dictionary) -> void:
	var p: Vector2 = a["pos"]
	var human: bool = game.art.spr[a["id"]]["rows"] > 1
	if a["lunge"] > 0.0:
		if a["range"] > 60.0:
			draw_line(p, a["to"], Color("#7fd0ff"), 3.0)
		else:
			p = p.lerp(a["to"], 0.45)
	var v: Vector2 = Vector2(a["pos"]) - Vector2(a.get("last", a["pos"]))
	var moving: bool = v.length() > 0.1
	if absf(a["pos"].x - a.get("last", a["pos"]).x) > 0.1:
		a["left"] = a["pos"].x < a["last"].x
	a["last"] = a["pos"]
	var row := 0
	if human and moving:            # nguoi thi quay mat theo huong di
		row = 1 if absf(v.x) >= absf(v.y) * 0.8 else (2 if v.y < 0.0 else 0)
	game.beast(self, a["id"], p, clock * (2.0 if moving else (0.6 if not human else 0.0)), a.get("left", false) and row != 2, 1.0 if a["id"] != "ly" else 0.8, row)

# ten nho tren dau, ve de len moi thu de luc dong nguoi van nhan ra Khoi
func _ten_khoi() -> void:
	var ten: String = game.ten_hien()
	var p: Vector2 = Vector2(hero["pos"]).round() + Vector2(0, -21.0 - game.nv.cao() - (12.0 if carrying or cuoi() else 0.0) - (float(game.cuoi.DS[game.cuoi.dang()]["cao"]) + 2.0 if game.cuoi.bat() else 0.0))
	var col := Color("#8ff0ff")
	var w: float = game.font.get_string_size(ten, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	draw_string_outline(game.font, p - Vector2(w / 2.0, 0), ten, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 4, Color("#14202e"))
	draw_string(game.font, p - Vector2(w / 2.0, 0), ten, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, col)
	if not fighting and (game.tu.chay or game.tu.san):      # dang tu dong: ba cham chay tren ten
		for i in 3:
			draw_circle(p + Vector2(-5.0 + 5.0 * i, -11.0 - 2.0 * maxf(0.0, sin(clock * 8.0 - i * 0.9))), 1.5, Color("#8fe08f"))

var cuoi_trai := false
func _draw_hero() -> void:
	var p: Vector2 = hero["pos"]
	var d: Vector2 = hero["dir"]
	if hero["inv"] > 0.0 and hero["flash"] <= 0.0 and int(clock * 20.0) % 2 == 0:
		return
	var side := 1.0 if d.x >= 0.0 else -1.0
	var row := 1 if absf(d.x) > absf(d.y) * 0.8 else (0 if d.y > 0.0 else 2)
	var casting: bool = hero["state"] == "chieu"
	var dash: bool = hero["state"] == "ne" or (casting and hero["sk"]["kind"] == "luot")
	var walking: bool = move != Vector2.ZERO or dash
	var frame := int(clock * 9.0) % 4 if walking else 0
	var tone: Color = mon().get("col", Color.WHITE)
	if casting or hero["armor"] > 0.0:
		draw_circle(p + Vector2(0, 8), 15.0 + sin(clock * 20.0) * 1.5, Color(tone, 0.3))
	for o in ["ao", "vu", "bua"]:
		game.phep.anh_do(game.st["wear"][o], p, clock)
	if dash:
		for i in 3:
			game.art.draw(self, game.nv.hinh(), p + Vector2(0, 11) - d * (9.0 + 9.0 * i), frame, row, side < 0.0 and row == 1, false, 1.0, Color(0.6, 0.85, 1, 0.45 - 0.13 * i) if not casting else Color(tone, 0.6 - 0.15 * i))
	if fighting and game.st["mon"] != "":
		hu.khi_vo(game.st["mon"], game.nang.bac(game.st["mon"]), p, clock)
	if cuoi():
		var nhay := 0.0
		if dash:
			nhay = sin(PI * clampf(hero["t"] / DODGE, 0.0, 1.0)) * 20.0
		var trai := d.x < 0.0
		var o := p - Vector2(0, nhay)
		game.shadow(self, p + Vector2(0, 14), 2.4)
		game.art.draw(self, "phuc", o + Vector2(9.0 if trai else -9.0, -3), 0, 1, trai)
		game.art.draw(self, game.nv.hinh(), o + Vector2(-4.0 if trai else 4.0, -4), 0, 1, trai, hero["flash"] > 0.0)
		game.art.draw(self, "ngua", o + Vector2(0, 20), int(clock * 11.0) if walking else 0, 0, trai)
		if job["da"] > 0.0:
			for i in 5:
				var q := p + Vector2((34.0 + fmod(clock * 90.0 + i * 13.0, 40.0)) * (1.0 if trai else -1.0), 2.0 + i * 4.0)
				draw_line(q, q + Vector2(14.0 if trai else -14.0, 0), Color(1, 1, 1, 0.6), 1.5)
		return
	if hero["bam"] > 0.0:
		for i in 4:
			var a := TAU * i / 4.0 + sin(clock * 4.0 + i) * 0.3
			draw_line(p + Vector2(cos(a) * 15.0, 14.0 + sin(a) * 4.0), p + Vector2(cos(a) * 5.0, 7.0), Color("#7fb8c0"), 2.5)
	if hero["dkr"] > 0.0 or hero["gan"] > 0.0:
		draw_arc(p + Vector2(0, 8), 16.0, 0, TAU, 26, Color(1, 1, 1, 0.9 if hero["dkr"] > 0.0 else 0.4), 2.0)
	game.phep.ve_hao(self, p, clock, false)
	if game.cuoi.bat():
		var trai2: bool = cuoi_trai if absf(d.x) < 0.2 else d.x < 0.0
		cuoi_trai = trai2
		game.cuoi.ve_vet(self, p, trai2, walking, clock)
		var cao: float = game.cuoi.ve(self, p, trai2, walking, clock)
		game.art.draw(self, game.nv.hinh(), p + Vector2(0, 11.0 - cao), 0, 1, trai2, hero["flash"] > 0.0)
		game.cuoi.ve_truoc(self, p, trai2, walking, clock)
		game.phep.ve_hao(self, p, clock, true)
		return
	game.shadow(self, p + Vector2(0, 9), 0.9)
	game.art.draw(self, game.nv.hinh(), p + Vector2(0, 11), frame, row, side < 0.0 and row == 1, hero["flash"] > 0.0)
	game.phep.ve_hao(self, p, clock, true)
	if hero["guard"] > 0.0:
		hu.ve("g_" + hero["sid"], {"pos": p, "bac": int(hero["sk"].get("bac", 1)), "r": hero["sk"]["r"], "dir": d}, clock)
	if hero["stun"] > 0.0:
		for i in 3:
			draw_circle(p + Vector2(cos(clock * 7.0 + i * 2.1) * 11.0, -20.0 + sin(clock * 7.0 + i * 2.1) * 3.0), 2.0, Color("#ffe14d"))
	if hero["tro"] > 0.0:
		draw_arc(p + Vector2(0, 2), 15.0, 0, TAU, 24, Color(MAU_HE["Thổ"], 0.4 + 0.02 * hero["tro"]), 2.5)
	if hero["state"] == "noi":
		draw_arc(p, 17.0, -PI / 2, -PI / 2 + TAU * minf(1.0, hero["t"] / TELL), 28, Color("#ffe9a8"), 3.0)
		if foes.has(telling):
			for i in 5:
				var k := fmod(clock * 1.8 + i * 0.2, 1.0)
				draw_string(game.font, p.lerp(telling["pos"], k) + Vector2(0, -10.0 - 10.0 * sin(PI * k)), "kểnốt"[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#ffe9a8"))
	for f in foes:
		if f["state"] == "siet":
			for i in 4:
				var y := p.y + 9.0 - i * 7.0 + sin(clock * 9.0 + i) * 1.2
				draw_arc(Vector2(p.x, y), 13.0 - i, -0.25, PI + 0.25, 14, Color("#1d3a24"), 8.0)
				draw_arc(Vector2(p.x, y), 13.0 - i, -0.2, PI + 0.2, 14, Color("#5aa85a"), 5.0)
			draw_rect(Rect2(p + Vector2(-22, 24), Vector2(44, 5)), Color(0, 0, 0, 0.7))
			draw_rect(Rect2(p + Vector2(-21, 25), Vector2(42.0 * (1.0 - clampf(f["siet"] / 8.0, 0, 1)), 3)), Color("#8fe08f"))
	if hero["kiep"] > 0.0:
		game.art.draw(self, "thi", p + Vector2(cos(clock * 3.0) * 16.0, 2.0 + sin(clock * 3.0) * 5.0), 0, 0, false, false, 0.7)
	if hero["non"] > 0:
		draw_colored_polygon(PackedVector2Array([p + Vector2(-13, -12), p + Vector2(0, -24), p + Vector2(13, -12)]), Color("#efe2b0", 0.9))
	if hero["ocs"] > 0.0:
		hu.spiral(p, 26.0, 9.0, clock * 5.0, Color("#e8b84a", 0.8), 2.0)
	if job.has("ngam"):
		game.art.draw(self, "cay", p + Vector2(-20.0 * side, 13), 0, 0, side < 0.0)
	if job.get("kind", "") == "sau" and job["luot"] == 2:
		game.art.draw(self, "tho", p + Vector2(0, -9), int(clock * 5.0), 0, side < 0.0, false, 0.8)
	if carrying and job.get("kind", "") == "lua":
		game.art.draw(self, "cui", p + Vector2(0, -14))
	elif carrying and job.has("do"):
		game.art.draw(self, job["do"], p + Vector2(0, -12))
	elif carrying and job.has("trieu"):
		game.art.draw(self, "dua", p + Vector2(0, -12))
	elif carrying:
		draw_circle(p + Vector2(0, -22), 6, Color("#1d1a26"))
		draw_circle(p + Vector2(0, -22), 5, Color("#5aa6d0"))
	var ang := d.angle()
	var ban: bool = game.phep.kieu().has("ban")
	if ban and hero["state"] == "chem":        # no, cung: giuong thang ve phia quai, khong vung
		draw_arc(p + d * 17.0, 7.0, ang - 1.1, ang + 1.1, 12, Color(tone, 0.8), 1.6)
	elif hero["state"] == "chem":
		var last: bool = hero["combo"] == 2
		var k := clampf((hero["t"] - WIND) / HIT, 0.0, 1.0)
		var flip := -1.0 if hero["combo"] == 1 else 1.0
		var a0 := ang - 1.3 * flip
		var a1 := ang + (-1.3 + 2.6 * k) * flip
		if k > 0.0 and hero["t"] < WIND + HIT + 0.06:
			var cap: int = game.DO.all[game.st["wear"]["vu"]]["cap"] if game.st["wear"]["vu"] != "" else 1
			var r: float = (40.0 if last else 32.0) * game.phep.tam()
			if cap >= 3:                 # vu khi Quy, Than: vet chem mang mau cap do, co tan sang
				draw_arc(p, r + 3.0, minf(a0, a1), maxf(a0, a1), 18, Color(game.DO.MAU[cap], 0.45), 11.0 if last else 8.0)
				draw_arc(p, r - 6.0, minf(a0, a1), maxf(a0, a1), 16, Color(tone, 0.55), 3.0)
			draw_arc(p, r, minf(a0, a1), maxf(a0, a1), 16, Color(1, 0.95, 0.7, 0.9), 6.0 if last else 4.0)
			if cap >= 4:
				for i in 4:
					var z := lerpf(a0, a1, 0.25 + 0.25 * i)
					hu.spr("sao", p + Vector2.from_angle(z) * (r + 5.0 + 7.0 * k), clock * 8.0 + i, 0.9, Color(game.DO.MAU[cap], 1.0 - 0.6 * k))
		ang = a1
	elif not ban:
		ang += 0.6 * side
	if casting:
		if hero["sk"]["kind"] in ["vong", "hut"]:
			ang = clock * 26.0
		elif hero["sk"]["kind"] != "luot":
			ang = d.angle()
	var arm: String = mon().get("arm", "riu")
	if (fighting or hero["state"] == "chem") and game.st["wear"]["vu"] != "" and (not game.phep.kieu().is_empty() or game.DO.gid(game.st["wear"]["vu"]) in ["riu5", "gay4n"]):      # vu khi moi: cam dung mon dang deo
		var t2: Texture2D = game.art.spr["vp_" + game.st["wear"]["vu"]]["tex"]
		for z in ([-0.45, 0.45] if game.DO.all[game.st["wear"]["vu"]]["hinh"] == "song" else [0.0]):
			draw_set_transform(p + Vector2.from_angle(ang + z) * 7.0, ang + z + PI / 4, Vector2.ONE * 1.25)
			draw_texture(t2, Vector2(-3, -t2.get_height() + 3))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif arm == "":
		# danh tay khong: hai nam tay
		if hero["state"] in ["chem", "chieu"]:
			for z in [-0.4, 0.4]:
				var q := p + Vector2.from_angle(ang + z) * (17.0 if z > 0.0 else 12.0)
				draw_circle(q, 4.0, Color("#1d1a26"))
				draw_circle(q, 3.0, Color("#e8b98a"))
				draw_arc(q, 6.0, 0, TAU, 14, Color(tone, 0.8), 1.5)
	elif fighting or hero["state"] == "chem":
		var x: Dictionary = game.art.spr[arm]
		var reach := 14.0 if casting and hero["sk"]["kind"] == "dai" else 5.0
		draw_set_transform(p + Vector2.from_angle(ang) * reach, ang + PI / 2, Vector2.ONE)
		draw_texture(x["tex"], {"riu": Vector2(-7, -24), "dao": Vector2(-6, -28), "roi": Vector2(-4, -42)}[arm])
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
