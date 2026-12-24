# Kế hoạch phát triển Gùi Trời

Viết ngày 25/12/2026. Kế hoạch chia theo **giai đoạn có điều kiện qua cửa**, không ghi số tháng, vì chưa biết ai làm và mỗi tuần được mấy giờ. Số có dấu † là mức em đề nghị, chưa có gì chứng minh; đo người thật rồi sửa.

## 0. Tóm tắt

1. **Việc đáng làm nhất lúc này không phải thêm nội dung.** Game đã có 9 chương, 62 chuyện riêng, 30 boss phó bản, online chạy thử. Thứ thiếu là **người thật chơi** và **điện thoại thật**.
2. Thứ tự: đưa cho người chơi thử → sửa 30 phút đầu, độ rõ và độ mượt → phát hành bản một mình → online cho nhóm nhỏ → giấy phép → online cho công chúng → mùa giải và thế lực chiến.
3. Bản một mình ra trước, vì không cần máy chủ và vướng luật ít hơn. Online chỉ mở rộng khi đủ bốn cửa: mạng 4G ổn, sao lưu khôi phục được, có người trông, có ý kiến luật.
4. Nét riêng phải giữ: **tích Việt, mỗi boss một luật chơi, 62 người bạn có chuyện để kể, Gùi Báu**. Đừng đuổi theo số lượng map.

## 1. Đang có gì, thiếu gì

| Mảng | Đang có | Thiếu nhất |
|---|---|---|
| Cốt truyện | 9 chương, 62 chuyện riêng 310 hồi | người thật đọc xem có hay, có lặp không |
| Đánh nhau | 5 môn võ, 3 bạn, ngũ hành, 12 boss săn, 30 boss phó bản | xem trên màn hình nhỏ có rõ không |
| Đồ | đập, khắc ấn, đá, 70 giờ đủ bộ | biết hụt nhiều có nản không |
| Giải trí | câu cá, chọi dế, đập niêu, ô ăn quan, vòng quay, đua thú | lý do quay lại sau khi xem hết |
| Online | phố chung, Vùng Dữ, phó bản tổ đội, thế lực, xếp hạng | máy chủ thật, 4G, trông coi, luật |
| Hình | hình pixel sinh bằng mã, 30 boss dùng hình có sẵn phóng to | bản đồ riêng cho phó bản, động tác riêng cho boss |
| Âm thanh | âm thanh và nhạc sinh bằng mã | nhạc riêng theo vùng, tiếng riêng cho boss |
| Kiểm tra | 174 bài tự động | máy yếu, mạng yếu, người thật |

## 2. Học được gì từ game khác

Đọc bài viết, wiki và trang của nhà làm game; không chơi thử hết. Cột cuối là việc cụ thể trong kế hoạch.

| Game | Điều đáng học | Áp dụng |
|---|---|---|
| Stardew Valley [1] | Có điểm dừng tự nhiên cuối ngày, luôn có việc ngắn và việc dài song song, thưởng nhỏ mà đều | Bảng "Hôm nay": 1 việc 5 phút, 1 việc 20 phút, 1 mục tiêu tuần (mục 5.2) |
| Vampire Survivors, Brotato [2] | Vào chơi được ngay, ít nút, mỗi lượt ngắn, nhiều cách phối đồ | Phó bản dạng "Leo Dốc" chọn phép giữa chặng (5.3); bỏ bớt thao tác trước khi vào trận |
| Soul Knight [3] | "Dễ học, khó giỏi"; mùa giải có đồ riêng của mùa | Mùa giải cho đồ đẹp và danh hiệu, không cho sức mạnh vĩnh viễn (7.2) |
| Realm of the Mad God [4] | Phải góp đủ công mới có phần khi đông người; phó bản có biến thể | Ngưỡng công ở boss lớn; biến thể tuần (5.3) |
| Core Keeper [5] | Boss mở bậc đồ và vùng mới; có boss phụ chỉ để lấy đồ | Hạ boss cuối phó bản mở công thức chế đồ mang tên boss (5.4) |
| Hades [6] | Chết phải biết vì sao; Hades II bị chê khó nhìn vì hiệu ứng chồng nhau | Danh sách kiểm độ rõ (4.3), màn "Vì sao ngã" (4.4) |
| Black Desert, Lost Ark [7] | Xui nhiều phải được bù | Đã có: mỗi lần hụt cộng 3%, tối đa 24% |
| Albion Online [8] | Một thế giới cho cả máy tính lẫn điện thoại; ngày mở cửa thì xếp hàng, giật ở chỗ đông | Hàng chờ và chia kênh trước ngày mở (6.3) |
| Hero's Land | Boss có chỗ có giờ, tranh giành có cái giá | Đã làm, đã bớt gắt (`39_ban_giao_online.md`) |

Em không tìm được số liệu đáng tin về Ninja School, Ngọc Rồng Online hay game cổ tích Việt khác, nên không dựa vào chúng.

**Điều không nên học:** nhiệm vụ ngày bắt buộc kiểu điểm danh, bán sức mạnh, vòng quay bằng tiền thật, sự kiện chỉ mở lúc nửa đêm.

## 3. Giai đoạn 1: đưa cho người thật (làm ngay)

**Mục tiêu:** biết game hay dở ở đâu trước khi làm thêm.

| # | Việc | Cách làm | Xong khi |
|---|---|---|---|
| 1.1 | Gộp nhánh, xuất bản 0.15 | gộp `claude/online-vung-du`; `cong_cu/xuat_ban.sh 0.15 apk win` với khóa ký anh giữ | cài đè lên 0.14, ván cũ còn nguyên |
| 1.2 | Chơi thử 5 người, 2 giờ đầu | ngồi cạnh, **không chỉ**, ghi chỗ họ dừng, hỏi, chết | có danh sách 10 chỗ vấp nhiều nhất |
| 1.3 | Nhật ký chơi trên máy | file chữ trong máy: giờ tới từng giai đoạn, trận thua, boss nào; người chơi tự gửi nếu muốn | đọc được 5 file |
| 1.4 | Đo điện thoại yếu | một máy Android 3 GB RAM: phố chợ, trận boss 3 vòng đỏ, phó bản 10 | có số hình mỗi giây từng chỗ |
| 1.5 | Sửa hệ số robot → người | lấy giờ thật chia giờ robot | bảng giờ ở `35_chuyen_rieng.md` thay bằng số đo |
| 1.6 | Chạy lại robot trọn game | `cong_cu/cay.sh` từ đầu, có phó bản | mốc 40–50 và 70 giờ được đo lại |

**Câu hỏi cho người chơi thử:** lúc nào chán nhất? lúc nào muốn chơi tiếp nhất? có lần nào chết mà không hiểu vì sao? bạn đồng hành nào nhớ tên?

**Cửa qua giai đoạn:** 4 trên 5 người qua chương 1 mà không phải hỏi†; không ai mất ván.

## 4. Giai đoạn 2: ba mươi phút đầu, độ rõ, độ mượt

### 4.1 Ba mươi phút đầu

Hướng dẫn chung của Apple, Roblox và giới làm game [9]: cho chơi phần vui thật sớm, dạy bằng việc làm, từng bước phải đo được chỗ rớt.

| Phút | Người chơi phải được | Hiện lên |
|---|---|---|
| 0–1 | chém trúng con quái đầu tiên | không bảng chữ, chỉ mũi tên và nút sáng |
| 1–3 | né được một đòn báo trước | vòng đỏ đầu tiên chậm gấp đôi, né được thì khen |
| 3–6 | có bạn đồng hành đầu tiên và thấy bạn cứu mình một lần | một câu thoại, không phải ba |
| 6–10 | hạ boss nhỏ đầu tiên | mất nửa máu mới tới chiêu thứ hai |
| 10–15 | nhặt món đồ đẹp hơn và thấy số tăng | so sánh xanh đỏ ngay chỗ nhặt |
| 15–25 | chọn bạn thứ hai theo ý mình | hai người, hai kiểu |
| 25–30 | thấy một chỗ **chưa vào được** và biết khi nào vào được | cổng phó bản mờ, ghi giai đoạn mở |

Quy tắc: phố chợ, đập đồ, ghép đá, chuyện riêng, phó bản, thú cưỡi **không được mở cùng lúc**. Mỗi lần thêm một nút menu cách nhau ít nhất 10 phút†.

### 4.2 Độ mượt

| Chỗ | Mức† | Cách |
|---|---|---|
| Trận boss, máy yếu | 30 hình/giây trở lên | giới hạn hạt bay; nút Hình nhẹ (đã có) tắt nước động, mây, khói, bớt hạt; vẽ bằng phần mềm nhanh hơn 19–24%, chưa đo điện thoại |
| Máy tầm trung | 60 hình/giây | |
| Mở game tới màn hình đầu | dưới 5 giây | nạp hình theo vùng |
| Dung lượng APK | dưới 60 MB | hiện hình 16 MB |

Kỹ thuật: tài liệu Godot nói việc gộp lệnh vẽ bị cắt mỗi khi đổi ảnh hay vật liệu [10], nên xếp hình nhỏ vào ảnh lớn chung; vẽ lại nền tĩnh một lần thay vì mỗi hình; đo bằng máy thật rồi mới sửa, đừng đoán.

### 4.3 Danh sách kiểm độ rõ, áp cho cả 42 boss

1. Chụp trận ở 960×540, thu còn một nửa: vẫn thấy vùng nguy hiểm.
2. Vùng sắp nổ luôn cùng một họ màu đỏ cam; vùng an toàn không bao giờ dùng màu đó.
3. Hiệu ứng của mình và của bạn mờ hơn hiệu ứng của boss.
4. Nền không trùng màu với vòng đỏ (Núi Lửa cần xem kỹ).
5. Không quá ba thứ phải né cùng lúc ở 15 boss phó bản đầu.
6. Thời gian báo tối thiểu 0,6 giây†, chiêu mạnh 1 giây trở lên†.
7. Có tiếng riêng cho đòn mạnh, tắt tiếng vẫn né được.
8. Người mù màu đỏ–lục vẫn thấy: vòng có viền trắng nhấp nháy.
9. Tay phải không che mất boss: nút bấm chiếm góc dưới phải, boss không được đứng yên ở đó.

### 4.4 Màn "Vì sao ngã"
Đã làm phần lời (`vi_sao.gd`): đòn nào hạ mình, đòn nào lấy nhiều máu nhất, cách né một câu. Thua boss ngoài phó bản thì có nút **Thử lại ngay**, đánh lại tại chỗ với đầy máu (đã làm). Còn thiếu: hình nhỏ của đòn đó. Người chơi thua có lý do thì mới thử lại.

**Cửa:** năm người **mới** chơi trọn 30 phút không cần chỉ; không ai nói "chết không hiểu vì sao" quá một lần; máy yếu đạt 30 hình/giây.

## 5. Giai đoạn 3: hoàn thiện bản một mình rồi phát hành

### 5.1 Phó bản đẹp và lạ hơn
- Bản đồ riêng, làm lần lượt theo thứ tự người chơi gặp: Rừng Mất Ngủ, Làng Đêm, Đầm Kéo Chân, rồi tiếp. Mỗi bản đồ một thứ tương tác: bụi tre che mắt, giếng đẩy Linh Miêu xuống, cọc gỗ Vàm Nao để boss húc vào.
- Boss có động tác riêng: ít nhất đứng, ra đòn, hở, ngã. Hiện nhiều con là hình cũ phóng to. Làm trước 10 boss cuối.
- Mỗi boss một câu thoại lúc vào và lúc ngã, nối với tích.

### 5.2 Bảng "Hôm nay"
Ba dòng: một việc 5 phút (cho thú ăn, câu 3 con cá), một việc 20 phút (một hồi chuyện riêng hoặc một phó bản), một mục tiêu tuần. Bỏ lỡ không mất gì, không có chuỗi điểm danh. Mục tiêu tự chọn từ chỗ người chơi đang đứng, không cố định.

### 5.3 Biến thể phó bản và "Leo Dốc"
Mở sau khi qua phó bản lần đầu.

| Biến thể | Ảnh hưởng | Thưởng |
|---|---|---|
| Đêm không trăng | chỉ sáng quanh người và quanh vòng đỏ | +20%† |
| Mưa dầm | Thủy mạnh, Hỏa yếu, đất trơn | +15%† |
| Vong theo | mỗi 20 giây một vong xuất hiện | +20%† |
| Không cơm | không ăn trong trận | +25%† |
| Một mình | không trợ thủ | danh hiệu |

**Leo Dốc: đã làm bản đầu** (`leo_doc.gd`), không dừng ở 3 boss mà leo tới khi hết hai mạng. Còn thiếu: người thật thử, và thẻ khó tự chọn để leo lại vẫn mới. Ý gốc: bốc 3 trong 30 boss, giữa hai trận chọn 1 trong 3 lá bùa chỉ có tác dụng trong lượt (ví dụ "né xong chém đau gấp đôi", "bạn hồi chiêu nhanh"). Một lượt 8–12 phút†. Đây là cách dùng lại 30 boss mà mỗi lượt vẫn khác, không phải vẽ thêm.

### 5.4 Đồ mang tên boss
30 boss, 10 công thức: hạ boss cuối đủ 5 lần thì học được một món có **cách chơi** riêng, không chỉ số to. Ví dụ Quạt Hạn Thần để lại vệt lửa khi né, Áo Họa Bì tạo bóng giả mỗi 20 giây. Phải chạy lại `ktdo` để giữ mốc 70 giờ.

### 5.5 Kinh tế
| Vào | Ra | Theo dõi |
|---|---|---|
| quái, bán đồ, thưởng phó bản, trò phố chợ | đập đồ, vá, đồ ăn, thuốc, nuôi thú | xu còn trong túi lúc phá đảo, 30 giờ, 70 giờ |

Nếu người thật dư xu nhiều ở giờ 30 thì thêm chỗ tiêu là **đồ đẹp** (nhà, cờ, màu thú), đừng tăng giá đập đồ.

### 5.6 Âm thanh
30 boss phó bản đã có tiếng gầm và tiếng ra đòn (13 con tiếng riêng), sinh bằng mã, **chưa ai nghe thử**. Thứ tự tiếp: nhạc boss cuối phó bản → nhạc phố chợ → nhạc từng miền. Có thể thu nhạc cụ thật (sáo, đàn bầu, trống) một buổi; nhớ giữ giấy đồng ý của người chơi nhạc.

### 5.7 Đúng tích
`BAO_CAO.md` ghi 59 truyện viết theo kiến thức nền. Trước khi phát hành phải đối chiếu sách, nhất là truyện Tày, Mường, Ê Đê. Nhờ một người am hiểu đọc.

### 5.8 Lên cửa hàng
- **itch.io trước** cho bản máy tính, để lấy góp ý.
- **Google Play:** tài khoản cá nhân lập sau 13/11/2023 phải thử kín với ít nhất 12 người, liên tục 14 ngày, mới được xin phát hành [11]. Bắt đầu gom 12 người từ giai đoạn 1.
- Cần chuẩn bị: biểu tượng, 6 ảnh, 1 đoạn phim 30 giây có đánh boss trong 3 giây đầu, mô tả, chính sách quyền riêng tư, phân loại tuổi.
- Bản một mình cũng nên hỏi luật xem thuộc loại nào trước khi thu tiền.

**Cửa:** 20 người chơi thử, không lỗi mất ván; có người chơi trọn cốt truyện; đủ 12 người × 14 ngày.

## 6. Giai đoạn 4: online cho nhóm nhỏ

### 6.1 Thử mạng thật trước tiên
Hai điện thoại 4G vào phó bản 1. Đo độ trễ, số lần "trúng oan". Nếu trễ dưới 150 ms mà vẫn hay trúng oan thì cho máy chủ tính theo vị trí lúc người chơi bấm né, nới tối đa 200 ms†. **Nếu không né được qua 4G thì dừng, sửa xong mới đi tiếp.**

### 6.2 Danh sách máy chủ

| Việc | Xong khi |
|---|---|
| https qua Caddy hoặc nginx, tường lửa chỉ mở 443 | quét từ ngoài không thấy 7349, 7350, 7351 |
| Sao lưu Postgres hằng ngày, chép sang nơi khác | đã khôi phục thử lên máy trống |
| Báo động khi máy chủ chết, đầy ổ, nhịp dưới 9 mỗi giây | nhận tin trên điện thoại trong 2 phút |
| Cập nhật không mất người | báo trước, lưu hết, tắt, mở lại dưới 5 phút |
| Game cũ gặp máy chủ mới | báo "cần cập nhật", không lỗi lạ |
| Nhật ký đồ hiếm, xu lớn, đập đồ | tra được một món từ đâu ra |

### 6.3 Sức chứa
Đã đo: 20 người một kênh, 8,8 KB mỗi giây mỗi người, tức khoảng 32 MB mỗi giờ. Phải giảm còn dưới 15 MB† vì người dùng 4G: chỉ gửi thứ thay đổi, gửi thưa với người ở xa. Nakama công bố khoảng 20.000 kết nối **để không** trên máy 1 nhân 3 GB và khuyên chừa 25% [12]; đó không phải số người đang đánh nhau, phải tự thử với 100 rồi 200 người giả.

Ngày mở: mời từng đợt, có hàng chờ. Đừng mở toang.

### 6.4 An toàn

| Mối lo | Cách |
|---|---|
| Sửa game để tự cho đồ | Vùng Dữ và phó bản đã tính trên máy chủ. Giữ: đồ cốt truyện không lên bảng xếp hạng |
| Máy tự cày | nhìn nhịp bấm và giờ chơi liền; giảm thưởng dần chứ đừng khóa ngay |
| Lập nhiều tài khoản | giới hạn theo máy và theo địa chỉ; thưởng thế lực tính theo người đã qua cấp 10 |
| Chửi bới, lừa đảo | lọc từ, báo xấu, cấm nói; **có người thật xem báo cáo mỗi ngày** |
| Lộ tài khoản | tự đổi mật khẩu, đăng xuất mọi máy, giới hạn số lần thử (đã làm); còn thiếu lấy lại mật khẩu khi quên |

### 6.5 Luật (hỏi luật sư, đây không phải tư vấn)
- **Nghị định 147/2024** [13]: game nhiều người qua máy chủ thuộc nhóm G1, cần giấy phép. Người dưới 18 tuổi tối đa 60 phút mỗi game mỗi ngày, tổng 180 phút. Không được mua bán vật phẩm ảo giữa người chơi.
- Em thấy nhắc tới Nghị định 116/2026 sửa đổi thủ tục (hiệu lực 8/4/2026), mới xem nguồn phụ, **cần kiểm lại**.
- **Luật Bảo vệ dữ liệu cá nhân 91/2025/QH15**, hiệu lực 1/1/2026, và Nghị định 356/2025 [14]. Dữ liệu trẻ em cần cả em đó và người đại diện đồng ý. Doanh nghiệp nhỏ được giãn vài nghĩa vụ. Việc phải làm trong game: thu ít dữ liệu nhất, có nút xóa tài khoản, có trang quyền riêng tư.
- Vì mức 60 phút, **mọi việc hằng ngày online phải xong trong 40 phút**†, và boss lớn không được bắt chờ lâu.

**Cửa:** 20 người chơi 2 tuần; nhịp giữ trên 9 mỗi giây; khôi phục sao lưu được; hai điện thoại 4G hạ được boss mà không thấy trúng oan.

## 7. Giai đoạn 5: lý do ở lại lâu

Chỉ làm khi nhóm nhỏ vẫn vào chơi sau 2 tuần.

### 7.1 Thế lực chiến: "Giành Trống Đồng"

| Mục | Thiết kế |
|---|---|
| Khi nào | Thứ bảy 20:00, 20 phút; thế lực đăng ký trước 24 giờ |
| Bao nhiêu người | **Đội cố định 8 người**†, thiếu thì đánh thiếu. Thế lực đông gửi nhiều đội, tính ba đội tốt nhất |
| Ở đâu | Bản đồ riêng, không phải Vùng Dữ |
| Cách thắng | Ba trống đồng; giữ mỗi 5 giây được 1 điểm. Giữa trận Gùi Báu xuất hiện, gánh về trống nhà được 30 điểm |
| Sức mạnh | Kéo đồ về cùng bậc, để thắng nhờ phối hợp |
| Ngã | sống lại sau 8 giây, không rơi đồ |
| Thưởng | cờ, tên trên trống ở phố chung một tuần, màu tên. **Không cho đồ mạnh**, tránh kẻ mạnh càng mạnh |
| Vì sao cố định số người | Lệch quân số là than phiền thường gặp ở game đánh thế lực [15] |
| Kiểm | 16 người giả đánh trọn 20 phút; đội đầy đồ và đội thường đánh 50 trận không lệch quá 60/40† |

### 7.2 Mùa giải, 8 tuần†

| Tuần | Nội dung |
|---|---|
| 1 | Mở mùa, bảng xếp hạng mới, một câu chuyện mùa ngắn |
| 2–3 | biến thể phó bản đổi mỗi tuần |
| 4 | boss mùa: một con từ tích mới, đủ 5 động tác |
| 5–6 | Giành Trống Đồng tính điểm mùa |
| 7 | tuần cuối, thưởng phó bản tăng |
| 8 | trao danh hiệu, nghỉ, sửa cân bằng |

Mùa mới **chỉ đặt lại bảng xếp hạng và phiếu mùa**, không đặt lại đồ. Thưởng là áo, cờ, thú màu lạ, danh hiệu. Người vào muộn một nửa mùa vẫn lấy được 70% phần thưởng†.

Gợi ý: Mùa Nước Nổi (Thuồng Luồng), Mùa Trăng (chú Cuội, thỏ), Mùa Tết (Quỷ Chúa và cây nêu, ông Táo).

### 7.3 Boss lớn công bằng hơn
Ngưỡng góp công thấp để ai đánh thật cũng có phần (1% máu mỗi người, giảm khi đông)†; phần thưởng cao nhất cho nhóm góp đủ vai (đỡ đòn, cứu người, đánh), không chỉ sát thương. Thêm giờ 12:30 và 20:30 để người đi làm kịp.

### 7.4 Tổ đội dễ hơn
Nút "Tìm bạn đánh" ở mỗi phó bản: ghép trong 30 giây, thiếu người thì trợ thủ máy vào thay. Đây là điều kiện để game đông ít đều chơi được.

### 7.5 Tiền
Chưa thu gì cho tới khi có giấy phép và người chơi ổn định. Nếu thu: áo, màu thú, cờ thế lực, gói ủng hộ. Không bán đá, bùa, lượt quay, hay thứ làm mạnh lên. Bản một mình có thể bán một lần.

## 8. Giai đoạn 6: nhịp ra bản đều

- Mỗi bản **một** điều chính, tối đa hai điều phụ, một danh sách sửa lỗi.
- Quy trình thêm boss: viết tích 2 câu → chọn 1 luật chưa dùng gần đây → 3–4 chiêu, có ít nhất một chiêu lạ → sửa `pho_ban.json` → `gop_vung_du.py` → `pbd` đạt → chụp ảnh theo danh sách 4.3 → hai người thật thử → ra.
- Ý tưởng boss tiếp theo, đều là tích Việt: Hổ Mun giữ rừng, Rắn Thần ở Hồ Tây, Ma Lai, Thần Trùng, Mụ Dạ Dần, Tinh Con Chuột. Phải tra nguồn trước khi viết.
- Mỗi lần đổi số cân bằng ghi vào `CLAUDE.md` hoặc tài liệu phần đó: số cũ, số mới, vì sao.

## 9. Số cần theo dõi

Trung bình ngành di động năm 2025: khoảng 22% người quay lại ngày hôm sau, gần 4% sau 7 ngày, dưới 1% sau 30 ngày; nhóm một phần tư tốt nhất trên 30% ngày đầu [16].

| Số | Mức muốn† | Xấu thì xem |
|---|---|---|
| Qua chương 1 | 60% | 30 phút đầu |
| Quay lại hôm sau | 25%, tốt là 30% | lúc họ thoát lần đầu đang làm gì |
| Quay lại sau 7 ngày | 6% | bảng "Hôm nay", chuyện riêng |
| Tỉ lệ thua mỗi boss | 20–50% lần đầu | dưới 20 quá dễ, trên 60 quá khó hoặc không rõ |
| Thua cùng boss 5 lần rồi bỏ game | dưới 3% | màn "Vì sao ngã", gợi ý sức mạnh |
| Giờ tới đủ bộ | 60–80 giờ | `CO_DO`, `DAP_TT` |
| Lỗi văng | dưới 1% lượt chơi | |

Thu số liệu phải hỏi trước, tắt được, không kèm tên hay số điện thoại.

## 10. Rủi ro

| Rủi ro | Khả năng | Cách tránh |
|---|---|---|
| Làm mãi không đưa ai chơi | cao | giai đoạn 1 trước, cấm thêm nội dung tới khi có 5 người thử |
| Né đòn không ổn qua 4G | vừa | thử sớm nhất có thể (6.1); xấu nhất thì online chỉ giữ phố, thế lực, bảng xếp hạng và phó bản boss chậm |
| Vướng giấy phép | vừa | bản một mình phát hành riêng, online giữ nhóm kín |
| Online vắng người | cao | trợ thủ máy thay chỗ, gộp kênh, giờ boss cố định để dồn người |
| Bốn mảng cùng dở dang | cao | mỗi lúc chỉ một giai đoạn |
| Mất khóa ký APK | thấp, hậu quả nặng | hai bản sao ở hai nơi, không để trên kho mã |
| Tích kể sai | vừa | mục 5.7 |

## 11. Hai mươi việc đầu tiên, theo thứ tự

| # | Việc | Cỡ |
|---|---|---|
| 1 | Chơi thử phó bản 1 và 5 trên máy anh | nhỏ |
| 2 | Gộp nhánh, xuất 0.15 | nhỏ |
| 3 | Cất hai bản sao khóa ký | nhỏ |
| 4 | Mời 5 người chơi 2 giờ | nhỏ |
| 5 | Nhật ký chơi trên máy (1.3) | vừa |
| 6 | Đo máy yếu (1.4) | nhỏ |
| 7 | Sửa 10 chỗ vấp nhiều nhất | vừa |
| 8 | ~~Nút Thử lại ngay khi thua boss (4.4)~~ đã xong | nhỏ |
| 9 | Giãn các nút menu ra theo thời gian (4.1) | vừa |
| 10 | Mức hình: đã có một nút **Hình nhẹ**; còn đo trên máy thật rồi mới chia thêm mức | nhỏ |
| 11 | Danh sách kiểm độ rõ cho 42 boss | vừa |
| 12 | Nghe lại 26 tiếng boss mới, chỉnh to nhỏ | nhỏ |
| 13 | Gom 12 người thử kín, mở tài khoản Play | nhỏ |
| 14 | Bản đồ riêng cho phó bản 1–3 | lớn |
| 15 | Bảng "Hôm nay" | vừa |
| 16 | Động tác riêng cho 10 boss cuối | lớn |
| 17 | ~~Chế độ Leo Dốc~~ đã có bản đầu, cần người thử | nhỏ |
| 18 | Thuê máy chủ nhỏ, https, tường lửa, đặt lịch `sao_luu.sh` (công cụ đã có, đã thử khôi phục) | vừa |
| 19 | Hai điện thoại 4G hạ boss online | nhỏ, quyết định cả phần online |
| 20 | Hỏi luật | nhỏ |

## 12. Không làm, và vì sao

- Chợ giữa người chơi: luật.
- Đấu 1–1 xếp hạng: đồ lệch nhau quá xa, chỉ thêm bực. Cân nhắc sau khi có kéo đồ về cùng bậc ở 7.1.
- Thêm chương 10: chín chương chưa có người thật chơi hết.
- Chuyển sang 3D hay đổi công cụ: không giải quyết vấn đề nào đang có.
- Bản iPhone: để sau, cần máy Mac và phí riêng.

## Nguồn

Phần lớn đọc qua công cụ tìm kiếm, nhiều bài là ý kiến cá nhân; phần luật là nguồn phụ, chưa đọc văn bản gốc.

1. Stardew: [Super Jump](https://medium.com/super-jump/what-makes-a-game-about-mundane-chores-hopelessly-addictive-ab136266ebcf), [urgametips](https://urgametips.com/stardew-valley-review-why-it-became-a-forever-game/)
2. Vampire Survivors, Brotato: [phân tích Birdor](https://birdor-blog.pages.dev/vampire-survivors-low-friction-success-case-study/), [80.lv](https://80.lv/articles/vampire-survivors-developer-on-its-design-sudden-success), [CGMagazine](https://www.cgmagonline.com/review/game/brotato-pc-review/)
3. Soul Knight: [ChillyRoom](https://www.chillyroom.com/en/about-us), [mùa giải Prequel](https://prequel.chillyroom.com/et/article/base/16)
4. RotMG: [chia đồ](https://www.realmeye.com/forum/t/guide-to-loot-and-drop-rates/60740), [biến thể](https://remaster.realmofthemadgod.com/?p=2123)
5. Core Keeper: [boss](https://core-keeper.fandom.com/wiki/Bosses), [trình tự](https://corekeeper.atma.gg/en/Progression_guide_for_items_and_bosses)
6. Độ rõ: [Game Developer](https://www.gamedeveloper.com/game-platforms/designing-for-difficulty-readability-in-arpgs), [báo đòn](https://gamedeveloper.com/design/enemy-attacks-and-telegraphing), [Hades II](https://nex-3.com/blog/hades-ii-has-a-legibility-problem/)
7. Đập đồ: [MassivelyOP](https://massivelyop.com/2022/10/20/four-winds-lost-ark-and-the-refinement-of-mmo-item-enhance-systems/)
8. Albion: [Unity](https://unity.com/blog/albion-online-cross-platform-pvp-mmo-architecture), [80.lv](https://80.lv/articles/how-albion-online-devs-built-a-sandbox-mmorpg-across-an-entire-decade)
9. Người mới: [Apple](https://developer.apple.com/app-store/onboarding-for-games/), [Roblox](https://create.roblox.com/docs/production/game-design/onboarding), [Game Developer](https://gamedeveloper.com/design/best-practices-for-a-successful-ftue-first-time-user-experience-)
10. Godot: [tối ưu GPU](https://docs.godotengine.org/en/4.4/tutorials/performance/gpu_optimization.html), [các kiểu vẽ](https://docs.godotengine.org/en/4.7/tutorials/rendering/renderers.html)
11. [Google Play: yêu cầu thử kín](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en)
12. [Nakama benchmarks](https://heroiclabs.com/docs/nakama/getting-started/benchmarks/)
13. Nghị định 147: [giới hạn giờ](https://lsvn.vn/nguoi-duoi-18-tuoi-khong-duoc-choi-mot-game-qua-60-phut-ngay-a149774.html), [cấm mua bán vật phẩm ảo](https://nhandan.vn/ocop/nghi-dinh-moi-cam-mua-ban-vat-pham-ao-trong-tro-choi-dien-tu-tren-mang-giua-nhung-nguoi-choi-post844806.html), [G1](https://luatvietan.vn/giay-phep-game-online-g1.html)
14. Dữ liệu cá nhân: [LuatVietnam](https://luatvietnam.vn/dan-su/luat-bao-ve-du-lieu-ca-nhan-2025-co-hieu-luc-khi-nao-568-103652-article.html), [VCCI](https://www.vcci.com.vn/tin-tuc/luat-bao-ve-du-lieu-ca-nhan-luu-y-ve-hanh-lang-phap-ly-moi-cho-doanh-nghiep), [EY](https://www.ey.com/content/dam/ey-unified-site/ey-com/vi-vn/technical/tax/documents/legal-alert-july-2025-personal-data-protection-law-vn.pdf)
15. Lệch quân số: [MassivelyOP](https://massivelyop.com/tag/realm-imbalance/), [diễn đàn Guild Wars 2](https://en-forum.guildwars2.com/topic/122700-is-wvw-meant-to-be-unbalanced)
16. Giữ chân: [GameAnalytics qua GameDev Reports](https://gamedevreports.substack.com/p/gameanalytics-mobile-and-pc-game), [báo cáo 2026](https://investgame.net/wp-content/uploads/2026/01/2026-01-20-Mobile_retention_benchmarks_2026.pdf)
