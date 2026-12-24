# Đánh quái thời gian thực: kinh nghiệm và cách áp dụng cho *Gùi Trời*

Dạng game: nhìn từ trên xuống, tự điều khiển nhân vật chạy, chém, né, tung chiêu ngay trên bản đồ. Không chuyển sang màn hình trận.

**Em học từ đâu:** tìm trên các trang nước ngoài và GitHub, đọc phần tóm lược. Em không xem được video và chưa mở được bài gốc. Nhiều nguồn là nhật ký của người làm game nhỏ, nên con số chỉ để tham khảo. Phần "Áp dụng" và "số khởi điểm" là đề xuất của em, phải chơi thử mới chốt.

## 1. Cú đánh phải sướng tay
- Mỗi đòn trúng cần đủ bộ: khựng hình, đẩy lùi, chớp trắng, tiếng động. Khóa học Godot 4 về chiến đấu nhìn từ trên xuống dạy đúng bộ này, cộng luật **mỗi nhát chém chỉ trúng một địch một lần**. [Nguồn](https://codingquests.io/quests/2d-top-down-combat)
- Bị đánh trúng thì phải bất tử một lát. Không có nó, một con quái nhỏ chạm vào là mất ba tim trong một khung hình. [Nguồn](https://adielfru.itch.io/lunchbox-knights-asset-pack/devlog/1796818/how-to-knockback-invincibility-frames-for-a-top-down-dungeon-hero-godot-4)
- Có người cho bất tử thêm khoảng 0,2 giây sau khi hết khựng hình. Quái thường thì **không** nên có bất tử, kẻo đòn đánh nhanh bị xuyên qua. [Nguồn](https://melodicambient.substack.com/p/the-book-of-bumpslash-player-combat)

| Số khởi điểm (em đề xuất) | Giá trị |
|---|---|
| Khôi chạy | 90 đơn vị/giây |
| Chém thường | vung 0,08 s → trúng 0,10 s → thu 0,15 s; nối được 3 nhát |
| Né | lướt 0,25 s, bất tử 0,20 s đầu, chờ 0,6 s |
| Khựng hình | 0,05 s nhát thường, 0,10 s nhát kết |
| Bất tử sau khi trúng đòn | 0,6 s |

## 2. Quái phải công bằng
- Vòng hành vi dễ đọc: đứng → đuổi → **báo trước** → đánh → nghỉ. [Nguồn](https://github.com/CodingQuests/godot-enemy-ai)
- **Lượt đánh:** đông quái nhưng chỉ vài con được đánh cùng lúc, con khác đi vòng chờ. [Nguồn](https://jaydenyounger.itch.io/apotheosis/devlog/1879125/apotheosis-devlog-9-ai-attack-token-system)
- Quái chết mà quên trả lượt thì dần dần **không con nào đánh nữa**, và máy không báo lỗi. [Nguồn](https://www.strayspark.studio/blog/attack-token-system-ue5-group-combat-that-feels-fair)
- Lỗi khác hay gặp: quái bắn xa tự lùi mất hút, người chơi đánh choáng liên tục một con. [Nguồn](https://github.com/dktn7/huntix/pull/3)

**Áp dụng:** tối đa 2 con đánh cùng lúc, báo trước ít nhất 0,5 giây. Bốn kiểu quái đủ cho bản đầu:

| Kiểu | Cách đánh | Ví dụ |
|---|---|---|
| Lao vào | chậm, đòn nặng | Đá Lăn |
| Nhanh, yếu | đi bầy, cắn rồi chạy | quái nhỏ của hạn hán |
| Bắn xa | giữ khoảng cách, đứng lại khi hết đường lùi | quái phun lửa |
| Có khiên | phải đánh từ sau lưng hoặc dùng hệ khắc | lính trời gác cổng |

## 3. Boss
- Chia giai đoạn theo máu; giai đoạn đầu ra đòn dễ đọc, sau mới trộn. [Nguồn](https://civiliden.com/dissecting-boss-fight-design-in-modern-action-games/)
- Có hai lối ra đòn: theo chuỗi cố định hoặc ngẫu nhiên có trọng số. [Nguồn](https://collab.dvb.bayern/download/attachments/77832795/BT_Clemens_Fromm_Boss_Engineering.pdf?version=1&modificationDate=1641754226997&api=v2)

**Áp dụng, Hạn Thần:** giai đoạn 1 quạt lửa hình nón, báo bằng vệt đỏ trên đất. Còn 60% máu thì mặt đất nứt, phải chạy khỏi vết nứt. Còn 25% thì gọi quái nhỏ; Cóc nghiến răng làm mưa, lửa tắt, boss choáng 3 giây. Câu chuyện nằm ngay trong trận đánh.

## 4. 119 nhân vật trong game hành động
Đây là chỗ khó nhất. Game hành động cần hình chạy, chém, né cho nhiều hướng. Làm đủ cho 119 người là không kham nổi.
- Game hành động có đồng đội thường để máy điều khiển, người chơi cầm một người. *Final Fantasy VII Remake* kìm đồng đội lại để người chơi vẫn là chính. [Thảo luận](https://gamefaqs.gamespot.com/boards/220-rpgs-role-playing-games/79981716)

**Áp dụng, chia ba hạng:**

| Hạng | Số người | Trong trận | Hình cần vẽ |
|---|---|---|---|
| Khôi | 1 | người chơi điều khiển | đủ bộ, khoảng 42 khung (14 khung × 3 hướng, trái lật từ phải) |
| Bạn đồng hành | khoảng 8 người đủ hình để đi theo, **mỗi lúc tối đa 3** | đi theo, máy đánh giúp | khoảng 24 khung mỗi người |
| **Người được mời** | khoảng 110 | bấm nút: hiện ra, tung một chiêu, biến mất | 3 khung mỗi người |

Tổng khoảng 560 khung. Nếu ai cũng đủ bộ thì gần 5.000. Ai không đi theo thì nằm trong danh sách gọi giúp đỡ, gọi được cả danh sách, mỗi người chờ 12 giây mới gọi lại được. Hợp với chuyện cái gùi: **mở gùi, kể một câu chuyện, nhân vật bước ra**.

Luật giữ lại: ngũ hành khắc nhau ×1,3, thu phục bằng lời chứ không bằng đòn. Luật bỏ: chia lượt, thanh bấm nhịp.

## 5. Điều khiển trên điện thoại
- Cần ảo bên trái, nút đánh bên phải. *Diablo Immortal* cho chiêu **tự ngắm địch gần nhất**, giữ nút thì tự ngắm tay. [Nguồn](https://en.wikipedia.org/wiki/Diablo_Immortal)
- Nghiên cứu cho thấy người chơi gần như đều thích nút thật hơn nút ảo. [Nguồn](https://www.yorku.ca/mack/ec2017.html) Vậy nên nút phải to và game phải ngắm giúp.

**Áp dụng:** Đánh (to nhất), Né, ba nút mời. Máy tính: WASD chạy, J đánh, K né, 1–3 gọi giúp, G đổi lệnh cho bạn, E nói chuyện.

## 6. Chạy mượt trên máy yếu
- Một nhóm đo được game tụt từ 48 xuống 32 hình/giây khi quá khoảng 120 quái. [Nguồn](https://naiogames.com/guides/godot-2d-horde-performance)
- Tách bóng đổ sang lớp riêng giảm lệnh vẽ từ 204 xuống 67; thứ gì sinh ra liên tục thì dùng lại, đừng tạo mới. [Nguồn](https://dev.to/orlalalala_0d2542b48051ed/shipping-a-godot-4-game-to-cheap-android-phones-what-actually-fixed-my-performance-2ofd)

**Áp dụng:** tối đa khoảng 12 quái trên màn hình, còn xa mức nguy hiểm.

## 7. Mã nguồn mở và bài học nên xem
- [HeartBeast, Action RPG cho Godot 4](https://github.com/uheartbeast/youtube-action-rpg): loạt YouTube kèm mã nguồn, sát với game mình nhất. Trang mô tả nói cần Godot 4.4 trở lên.
- [michael.malaska, 2D Action & Adventure RPG](https://forum.godotengine.org/t/make-a-2d-action-adventure-rpg-in-godot-4/52120): làm từng bước, có quái slime.
- [CodingQuests, AI quái](https://github.com/CodingQuests/godot-enemy-ai): bốn loại quái và một boss.

Xem để học cách làm. Muốn chép mã hay hình thì phải xem giấy phép của từng dự án trước.

## 8. Thứ tự làm
1. Một phòng trống: Khôi chạy, chém, né; một Đá Lăn. **Chỉ đi tiếp khi đánh con đá này đã thấy vui.**
2. Thêm đủ phản hồi: khựng, đẩy lùi, chớp, tiếng.
3. Ba quái cùng lúc, có lượt đánh.
4. Một người được mời: Cóc gọi mưa.
5. Hạn Thần ba giai đoạn.
6. Cần ảo, xuất APK, thử trên điện thoại.
7. Ghép lại cốt truyện chương 0 và 1.

## 9. Tham khảo *Ngọc Rồng Online*
Chỉ học cách vận hành, không lấy nhân vật, hình, tên chiêu hay cốt truyện. Nguồn tìm được chủ yếu là trang người chơi và máy chủ tư nhân, không phải tài liệu của TeaMobi.

| *Ngọc Rồng* | *Gùi Trời* làm gì |
|---|---|
| Chạm để đi, chạm hai lần để đánh hoặc nói chuyện ([nguồn](https://ngocrongonline.com/)) | Bản điện thoại có cần ảo và **chạm vào quái để ngắm con đó** |
| Đệ tử có chế độ đi theo, bảo vệ, tấn công, về nhà ([nguồn](https://hieumobile.com/game/tin-tuc-game/ngoc-rong-online-tinh-nang-de-tu)) | Bạn đồng hành có ba chế độ: tấn công, bảo vệ, đi sát (**đã có trong bản thử, phím G**) |
| Đậu thần hồi ngay nhưng mang tối đa 10 hạt ([nguồn](https://www.nrobulma.online/)) | Cơm lam: 3 ống mỗi trận |
| Nhiệm vụ dắt từ tân thủ tới săn boss ([nguồn](https://chuky.vn/acc-ngoc-rong-free.html)) | Mỗi chương: việc nhỏ, việc khó, boss, rồi mới thu phục |
| Hạ boss thì được đệ tử ([nguồn](https://mobo.vn/cach-lam-de-tu-ngoc-rong)) | Xong nhiệm vụ thì được người; thua được đánh lại, **không bao giờ mất người** |

**Không lấy:** boss chỉ ra lúc 2–3 giờ sáng, phải là người đánh nhát cuối, nghỉ 3 ngày thì tụt sức mạnh, cày lâu mới lên. Những thứ đó để giữ chân người chơi mạng, còn game mình chơi một mình, không cần mạng.
