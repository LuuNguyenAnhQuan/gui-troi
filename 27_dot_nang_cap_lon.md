# 27. Đợt nâng cấp lớn: nhân vật, rơi đồ, săn thần, giao diện, nhạc

## Đã làm

### Chọn nhân vật
- Vào ván mới thì chọn một trong 10 người: 5 nam (Khôi, Cẩn, Vịnh, Bách, Rạng), 5 nữ (Lụa, Thảo, Thục, Sen, Yến).
- Mỗi người có hình, chân dung và một điểm mạnh nhỏ. Lời thoại đổi tên và cách gọi theo người đã chọn.

### Cấp bậc sức mạnh
Chân Đất (dưới 50), Tráng Sĩ (50), Dũng Tướng (100), Anh Hùng (150), Thần Tướng (200), Bất Tử (250).

### Rơi đồ
- Đồ, đá, nguyên liệu bật ra đất rồi tự hút về người. Mỗi cấp có cột sáng và tiếng riêng.
- Quái Tinh Anh hiếm gặp, rơi nhiều hơn. Lâu không có đồ xịn thì được bù. Thua vẫn giữ đồ đã rơi.

### Túi đồ
- Làm lại hoàn toàn: người mặc đồ, lưới đồ, thẻ so sánh chỉ số, lọc, xếp, "Đeo đồ mạnh nhất".
- Đeo món mới thì đá khảm tự sang theo.

### Săn thần (chi tiết ở tài liệu 26)
- 6 map theo cấp bậc, 12 boss, sổ săn thần, sao chiến tích.

### Giao diện, nhạc, hoạt ảnh
- Màn đầu mới, khung gỗ viền vàng, hộp thoại có chân dung, thanh máu boss, chuyển cảnh.
- 11 bài nhạc đổi theo vùng, trận và boss. Âm lượng nhạc và tiếng chỉnh riêng.
- Nước chảy, cỏ cây lay, khói bếp, cò bay, bóng mây.

### Tiện ích
- Tự ăn khi máu thấp, tới nơi tự nói chuyện, tua thoại đã đọc.
- Tăng tốc khi tự săn (phím Z), thẻ báo đồ mạnh hơn, chọn vùng để tự chạy tới, chấm đỏ báo việc, tổng kết buổi săn.

## Lỗi đã sửa
1. Không ai lên được bậc Bất Tử: khảm đúng luật chỉ tới 240. Đã thêm sao chiến tích.
2. Mở túi lúc vừa rơi đồ quý thì cột sáng đè lên bảng.
3. Số "Mạnh hơn +N" tính thiếu phần cộng của nhân vật.
4. Đá khảm nằm lại món cũ khi đổi đồ.
5. Thẻ "Đeo ngay" còn hiện dù đã đeo.
6. Bấm vào bảng vừa đóng gây lỗi ở Cổng Săn Thần.
7. Câu chọn mất ô sáng nên bàn phím không chọn được.
8. Bản đồ báo "Cách đây -1 vùng" khi đang ở map săn.
9. Bảng Đội hình và Bản đồ tràn màn hình; hai bảng luôn ghi "Khôi" dù chọn người khác.
10. Lời nhắc phím vẫn hiện trên điện thoại.

## Đã kiểm
- 60 bài tự kiểm đều đạt.
- Bot chơi ván mới tới hết chương 8 bốn lượt (hai chế độ, mỗi chế độ một nam một nữ): không thua trận nào, không trận nào quá 150 giây.
- Bot leo từ Chân Đất tới Bất Tử ba lượt, chỉ mặc đồ tự nhặt: 28, 28 và 41 trận, khoảng 36 đến 58 phút đánh. Đo khi mốc sao thứ ba còn là 15 lần; sau đó hạ xuống 10 lần cho đỡ kẹt.

- Hai ván nối liền cốt truyện và săn thần (hai chế độ): tới hết chương 8, không thua, không lỗi.
- Đi săn ít bạn thì boss yếu bớt (`IT_BAN` trong `san_so.gd`), vì lúc cổng mở người chơi chưa có bạn nào.

## Còn lại
- Chưa thử trên điện thoại thật, chưa có người nghe nhạc bằng tai.
- Ở chế độ Cốt truyện, không nâng đồ vẫn qua hết game, chỉ suýt thua ở Họa Bì.
- Từ khoảng giai đoạn 18-24 tới 42, chỉ đi cốt truyện thì sức mạnh gần như đứng yên; muốn mạnh thêm phải đi săn thần.
