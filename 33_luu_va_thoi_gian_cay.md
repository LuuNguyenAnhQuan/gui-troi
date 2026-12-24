# Lưu khi tắt ngang, và cày hết game mất bao lâu

## 1. Lưu khi tắt ngang
- Game tự lưu mỗi 4 giây, cả ván chính lẫn ván thử. Tắt ngang thì mất nhiều nhất chừng 4 giây cuối.
- Đang đi hoặc đang đánh bãi quái: vào lại đúng chỗ, có 3 giây yên trước khi quái lao tới.
- Đang đánh boss săn hoặc leo tháp: vào lại ngay trước trận. Giờ hồi của boss cũng được nhớ.
- Đang giữa một đoạn truyện: quay về đầu đoạn đó, đồ và kinh nghiệm đã nhặt vẫn giữ.
- File lưu hỏng thì game tự mở bản dự phòng mới nhất.
- Đã thử giết ngang chương trình 28 lần trên máy tính, lần nào cũng vào lại được. Chưa thử trên điện thoại thật.

## 2. Robot cày Phiêu lưu từ đầu tới hết mọi thứ
Trận nào cũng đánh thật. Đi lại, mở bảng, câu cá, quay thưởng tính bằng thời gian ước lượng (65 đến 128 phút mỗi ván). Không phải bỏ nhiệm vụ nào.

| Mốc | Ván 1 | Ván 2 | Ván 3 | Ván 4 |
|---|---|---|---|---|
| Phá đảo | 1:09 | 1:27 | 1:36 | 1:12 |
| Tháp 30 tầng | 1:40 | 1:53 | 2:04 | 1:42 |
| Đủ 36 sao săn thần | 4:07 | 3:37 | 4:37 | 3:54 |
| Nhân vật tối đa | 4:24 | 4:34 | 4:43 | 3:57 |
| Đủ mọi món, thú, cá, bí mật | 5:54 | 5:04 | 5:49 | 4:30 |

"Nhân vật tối đa": cấp 60, năm ô Thần Thoại +10, 15 đá Trời, năm môn võ bậc cao nhất, 36 sao, tháp 30.

Ván 3 thua Lão Dở 10 lần liền ở sức mạnh khoảng 235 (game khuyên 265). Robot mang đồ sẵn trong túi đi đập và khảm thì lên 318, đánh hai lần nữa là thắng.

## 3. Nhận xét cân bằng, và đã sửa gì
- Phần cuối ngắn, nhân vật tối đa (sức mạnh 500–540) mạnh gấp đôi bậc săn cao nhất: đã thêm **độ dữ 1–10** cho 12 boss, 120 dấu vĩnh viễn và **đá Thánh** (`26_san_than.md`).
- Đá khảm rơi quá nhiều, dư gần 300 viên Trời: bãi quái rơi ít hơn (36% xuống 26%), boss săn từ vùng 3 rơi ít hơn một viên. Đá Trời dư dùng để nung đá Thánh.
- Người chơi quên nâng đồ dễ kẹt ở Lão Dở: cứ thua một boss hai lần liền, game nói sức mạnh nên có và kể tên việc làm được ngay trong gùi (đeo đồ, khảm đá, nâng võ, đập đồ).
- Boss Phạm Nhan bớt 7% máu (14500 xuống 13500), vì người né khá vẫn thua 2 trong 3 trận.

Robot thử lại sau khi sửa:

- Chơi từ đầu một ván: phá đảo 1:03, thua 3 trận, tức cốt truyện không khó lên. Ván này chạy trước lần chỉnh số cuối của độ dữ, phần cốt truyện không đổi.
- Hai ván chơi tiếp từ một bản lưu vừa phá đảo (tính là 1:12):

| Mốc | Ván 1 | Ván 2 |
|---|---|---|
| Mở độ dữ 5 | 1:59 | 1:57 |
| Mở độ dữ 10 | 3:16 | 3:48 |
| 15 đá Thánh | 3:26 | 4:16 |
| 120 dấu săn thần | 3:44 | 4:35 |
| Năm món +10 | 4:22 | 5:28 |

Robot thua 3 và 12 trận tính tới lúc đủ 120 dấu. Hai ván dừng khi chưa đủ 36 sao, vì robot cứ chọn mãi hai boss đầu; đã sửa cách chọn, chưa chạy lại hết ván.

**Chạy lại trọn ván với các con số cuối cùng (đã làm):** ba robot chơi từ đầu, không robot nào gặp lỗi mã hay bị kẹt.

| Ván | Kết quả |
|---|---|
| Phiêu lưu, Khôi | Phá đảo sau 1:18, thua 0 trận |
| Cốt truyện, Sen | Phá đảo sau 0:58 (chưa tính giờ người thật đọc thoại), thua 1 trận |
| Phiêu lưu, cày tới hết | Phá đảo 1:18, đủ 36 sao 4:40, nhân vật tối đa 5:11, đủ mọi món, cá, thú 5:38; thua 4 trận |
