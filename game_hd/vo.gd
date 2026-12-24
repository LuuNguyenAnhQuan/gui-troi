extends RefCounted
# Nam mon vo cua Khoi. Moi mon: 3 chieu (U, I, L) va 1 tuyet chieu (R, can day Khi).
# kind: non = truoc mat, vong = quanh nguoi, dai = duong thang, luot = lao xuyen qua, hut = keo lai,
#       quat = tum roi quat, the = dung the do roi phan don, ho = van khi, lien = danh lien nhieu con

const ORDER := ["hoa", "moc", "thuy", "tho", "kim"]
const MON := {
	"hoa": {"ten": "Gà Chọi", "he": "Hỏa", "col": Color("#ff8a3c"), "arm": "", "goc": "gợi từ Hùng Kê Quyền", "thay": "Bà Lả", "loi": "Nhỏ mà thắng lớn: áp sát, luồn ra sau, đá liền.",
		"sk": [
			{"ten": "Song Cựa", "kind": "non", "icon": "non", "cd": 4.0, "dmg": 17.0, "n": 2, "r": 48.0, "arc": 1.1, "knock": 60.0, "tt": "đá liền hai cựa trước mặt"},
			{"ten": "Luồn Cánh", "kind": "luot", "icon": "luot", "cd": 6.0, "dmg": 24.0, "r": 95.0, "tt": "lướt xuyên qua quái, không trúng đòn"},
			{"ten": "Vỗ Cánh", "kind": "vong", "icon": "vong", "cd": 8.0, "dmg": 18.0, "r": 58.0, "knock": 220.0, "stun": 0.8, "tt": "hất và choáng quái đứng quanh"},
			{"ten": "Tung Cựa Liên Hoàn", "kind": "lien", "icon": "tuyet", "dmg": 34.0, "n": 6, "r": 150.0, "tt": "nhảy đá sáu cú vào quái ở gần"}]},
	"moc": {"ten": "Roi Trận", "he": "Mộc", "col": Color("#9fdc6a"), "arm": "roi", "goc": "gợi từ roi Thuận Truyền, Bình Định", "thay": "Cụ già ở Rừng Tre", "loi": "Đánh dài, giữ khoảng cách, phá vòng vây.",
		"sk": [
			{"ten": "Đâm So Đũa", "kind": "dai", "icon": "dai", "cd": 4.0, "dmg": 12.0, "n": 3, "r": 105.0, "w": 12.0, "knock": 40.0, "tt": "đâm ba nhát thẳng, tầm xa"},
			{"ten": "Phá Vây", "kind": "vong", "icon": "vong", "cd": 7.0, "dmg": 22.0, "r": 68.0, "knock": 340.0, "tt": "quét tròn, hất văng cả bầy"},
			{"ten": "Đánh Nghịch", "kind": "the", "icon": "the", "cd": 8.0, "dmg": 46.0, "r": 64.0, "knock": 200.0, "stun": 0.6, "tt": "đứng thế 0,9 giây, bị đánh thì trả đòn"},
			{"ten": "Tứ Môn", "kind": "vong", "icon": "tuyet", "dmg": 38.0, "n": 4, "r": 105.0, "knock": 60.0, "tt": "quét bốn cửa, trúng cả vùng rộng"}]},
	"thuy": {"ten": "Nước Lách", "he": "Thủy", "col": Color("#7fd0ff"), "arm": "", "goc": "gợi từ lối lách, trượt, bám, xoay của Nhất Nam", "thay": "Bác chài", "loi": "Không đỡ thẳng: lách, bám, mượn sức quái.",
		"sk": [
			{"ten": "Trượt Nước", "kind": "luot", "icon": "luot", "cd": 3.5, "dmg": 16.0, "r": 85.0, "tt": "trượt qua quái, hồi nhanh"},
			{"ten": "Bám Xoay", "kind": "hut", "icon": "hut", "cd": 8.0, "dmg": 16.0, "r": 92.0, "stun": 1.0, "tt": "cuốn quái lại gần và làm choáng"},
			{"ten": "Mượn Sức", "kind": "the", "icon": "the", "cd": 7.0, "dmg": 30.0, "r": 60.0, "knock": 120.0, "stun": 1.8, "tt": "đứng thế 0,9 giây, bị đánh thì quật choáng"},
			{"ten": "Nước Vỡ Bờ", "kind": "dai", "icon": "tuyet", "dmg": 46.0, "n": 3, "r": 190.0, "w": 34.0, "knock": 200.0, "tt": "ba đợt sóng thẳng, rất rộng"}]},
	"tho": {"ten": "Vật", "he": "Thổ", "col": Color("#e0b04a"), "arm": "", "goc": "gợi từ vật dân tộc ở hội làng", "thay": "Gấu, sau khi đấu sức", "loi": "Áp sát, túm, quật; lì đòn nhất.",
		"sk": [
			{"ten": "Miếng Bốc", "kind": "quat", "icon": "quat", "cd": 5.0, "dmg": 42.0, "r": 46.0, "tt": "bốc một con quật vào con khác"},
			{"ten": "Móc Chân", "kind": "non", "icon": "non", "cd": 6.0, "dmg": 15.0, "r": 48.0, "arc": 1.3, "stun": 1.6, "tt": "quái trước mặt ngã choáng"},
			{"ten": "Xe Đài", "kind": "ho", "icon": "ho", "cd": 12.0, "r": 26.0, "heal": 18.0, "tt": "múa lấy sức: hồi máu, đỡ nửa đòn trong 5 giây"},
			{"ten": "Lấm Lưng Trắng Bụng", "kind": "quat", "icon": "tuyet", "dmg": 150.0, "r": 60.0, "boom": 80.0, "stun": 2.0, "tt": "quật rung đất, choáng cả bầy"}]},
	"kim": {"ten": "Đao Tứ Linh", "he": "Kim", "col": Color("#dfe6f5"), "arm": "dao", "goc": "gợi từ tên bài Tứ Linh Đao", "thay": "Bác thợ rèn", "loi": "Rồng, lân, rùa, phượng: mỗi con một nhát đao.",
		"sk": [
			{"ten": "Long Cuốn", "kind": "non", "icon": "non", "cd": 4.0, "dmg": 34.0, "r": 58.0, "arc": 1.5, "knock": 120.0, "tt": "chém rộng trước mặt"},
			{"ten": "Lân Húc", "kind": "luot", "icon": "luot", "cd": 6.0, "dmg": 28.0, "r": 105.0, "tt": "lao thẳng, chém mọi con trên đường"},
			{"ten": "Quy Thủ", "kind": "the", "icon": "the", "cd": 8.0, "dmg": 34.0, "r": 58.0, "knock": 260.0, "stun": 0.5, "tt": "thu mình 0,9 giây, bị đánh thì bật ra"},
			{"ten": "Tứ Linh Hội", "kind": "vong", "icon": "tuyet", "dmg": 40.0, "n": 4, "r": 95.0, "knock": 40.0, "tt": "bốn nhát đao bốn linh vật"}]}}
