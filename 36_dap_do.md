# Đập đồ và ghép đá

Luật nằm trong `game_hd/kho.gd` (đồ) và `game_hd/nang.gd` (đá). Online dùng cùng luật, trả bằng xu.

| Lên | +1 | +2 | +3 | +4 | +5 | +6 | +7 | +8 | +9 | +10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Cơ hội % | 100 | 100 | 90 | 75 | 60 | 45 | 34 | 25 | 18 | 12 |
| Bùa Giữ Cấp mỗi lần | 0 | 0 | 0 | 0 | 1 | 1 | 1 | 2 | 2 | 3 |

- **Hụt:** món dưới +4 không mất gì. Từ +4 tụt một cấp. Từ +7 có thể tụt hai cấp (50%) và nứt (35%).
- **Kiểu tay:** Vừa tay là chuẩn. Nhẹ tay cơ hội còn 0,6 lần nhưng không tụt. Mạnh tay cơ hội 1,4 lần, xu 1,3 lần, hụt thì tụt nặng hơn, dễ nứt, bùa không đỡ được.
- **Hụt nhiều được bù:** mỗi lần hụt cộng 3%, nhiều nhất 24%.
- **Khắc Ấn:** ở +4 và +7, trả Lõi Thần và Keo Ngũ Sắc để món đó không bao giờ tụt dưới mốc này nữa.
- **Nứt:** phần đập chỉ còn một nửa, không đập và không chuyển cấp được cho tới khi vá (3 Đá Vá, 1 Keo).
- **Ghép đá:** ghép liều tốn ít viên (3/3/5), được 75/60/45%, vỡ thì còn một viên và lần sau thêm 10%. Ghép chắc tốn 4/5/8 viên, luôn được.

**Vì sao làm vậy:** bản cũ tới +4 luôn được và có bùa là không mất gì, nên người chơi chỉ bấm tới khi lên. Giờ mỗi lần đập phải chọn: đập nhẹ, đập mạnh, tốn bùa, hay dừng lại khắc ấn. Đồ không bao giờ mất hẳn.

Bộ đồ đủ +10 vẫn vào khoảng 70 giờ (`35_chuyen_rieng.md`), vì đã hạ tỉ lệ rơi Thần Thoại để bù. Đổi số nào ở đây thì chạy lại `cong_cu/kiem.sh ktdo`.

Chưa thử: người thật chơi xem hụt nhiều có nản không.
