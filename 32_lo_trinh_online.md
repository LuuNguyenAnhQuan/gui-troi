# Lộ trình đưa Gùi Trời lên online

**Tóm tắt.** Không cần làm lại game, nhưng cũng không thể "bật" online. Nên đi bốn bước: (1) tài khoản và lưu trên mây, (2) phố chợ chung, (3) tổ đội đánh boss, (4) bản đồ chung. Máy chủ nên dùng Nakama cho tài khoản, trò chuyện và kho đồ. Tới bước 3 thêm Godot chạy không màn hình để tính trận đánh. Bản offline vẫn giữ.

**Cập nhật:** đã làm xong tài khoản, lưu trên máy chủ, phố chung, chat, kết bạn, thông báo. Xem [34_online_buoc_1.md](34_online_buoc_1.md). Bốn bước anh đã duyệt gộp bước 1 và 2 dưới đây thành một, trừ bảng xếp hạng và việc chuyển mua bán, đập đồ, vòng quay lên máy chủ: hai việc đó chưa làm.

## 1. Mã hiện nay: giữ gì, sửa gì

**Dùng lại được**
- Hình, nhạc, bản đồ, bảng quái, bảng đồ, phần lớn giao diện.
- Công thức cấp trong `cap.gd` (`exp_quai`, `can`, `lech`): phép tính thuần, không dính màn hình.
- Trận đánh vốn đã tách khỏi việc đi lại: `main.gd:fight` khóa khung nhìn, gọi `arena.gd:begin`, rồi chờ thắng thua. Khuôn này hợp với "phòng boss" riêng cho một nhóm.
- Phố chợ không có quái (`bht.gd:bay` xóa bầy quái), nên là nơi dễ nhất để nhiều người đứng chung.

**Phải tách hoặc viết lại**

| Chỗ vướng | Dẫn chứng | Vì sao vướng |
|---|---|---|
| Chỉ có một nhân vật chính | `arena.gd` có một biến `hero`, nhắc tới hơn 500 lần; quái luôn nhắm vào nó (`_think`, `hit_hero`) | Có người thứ hai thì quái phải biết chọn ai để đánh |
| Tính toán và vẽ hình lẫn nhau | `arena.gd:_hurt` vừa trừ máu vừa bật tiếng, vẽ hiệu ứng, cho phần thưởng | Máy chủ chỉ cần phần tính |
| Một túi trạng thái cho một người | `st` (đồ, xu, nhiệm vụ) có khoảng 1.000 chỗ dùng trực tiếp | Máy chủ phải giữ nhiều túi, mỗi người một túi |
| Tua nhanh cả game | `main.gd:_process` đặt `Engine.time_scale` theo `tien.gd:nhip` | Không thể tua nhanh cho riêng một người trong phòng chung |
| Mở bảng là game đứng lại; trúng đòn là khựng | `main.gd:_process` không gọi `arena.step` khi có bảng; `arena.gd:step` (`freeze`) | Người khác vẫn đang đánh, trận không được đứng |
| Giờ và thời tiết riêng từng máy | `main.gd:fight` tự đổi giờ khi gặp vài boss | Bản đồ chung phải có một đồng hồ |
| Máy người chơi tự gieo may rủi | `rot.gd:tinh`, `rot.gd:boss`, `kho.gd:dap` | Người chơi sửa game là muốn gì được nấy |
| File lưu sửa được | `main.gd:_ghi_luu` ghi chữ thường; `kho.gd:don` chỉ sửa dữ liệu hỏng, không biết xu là thật hay tự gõ | Không thể tin file này khi lên mạng |

## 2. Lộ trình: bốn bước theo đúng thứ tự này

**Bước 1. Tài khoản, lưu trên mây, bảng xếp hạng.** Đổi máy không mất đồ, có lý do để đua. Đụng ít nhất vào trận đánh.
- Nhân vật online tạo mới, không nhận file lưu offline, vì file đó sửa được.
- Trận đánh còn chạy trên máy người chơi, nên bảng xếp hạng chỉ để vui, chưa trao thưởng lớn.
- *Xong khi:* chơi trên điện thoại rồi mở máy tính thấy đúng nhân vật; mất mạng giữa chừng không mất đồ.

**Bước 2. Phố chợ chung.** Thấy nhau đi lại, xem đồ, trò chuyện, kết bạn. Mạng chậm nửa giây cũng không ai chết, nên hợp để tập làm online.
- Mua bán với tiệm, đập đồ, vòng quay chuyển sang máy chủ ở bước này. Chưa cho người chơi đổi đồ với nhau.
- Phải có báo xấu, chặn người, lọc lời tục ngay từ ngày đầu.
- *Xong khi:* 20 người đứng chung phố không giật trên máy yếu (số tạm đặt).

**Bước 3. Tổ đội 2–3 người đánh boss.** Đây là phần đáng chơi nhất, và khó nhất. Bắt đầu với **một** boss dễ, chạy ổn rồi mới mở đủ 6 bậc.
- Trận tính trên máy chủ. Máy người chơi chỉ gửi "đi hướng này, chém, né".
- Người thật thế chỗ bạn đồng hành do máy điều khiển.
- Phần khó là cú né: mạng chậm thì đòn dễ bị thấy là trúng oan. Phải thử bằng 4G thật.
- *Xong khi:* ba người qua 4G hạ được boss, một người rớt mạng vào lại được.

**Bước 4. Bản đồ chung.** Mở từng vùng săn, mỗi vùng chia nhiều kênh ít người. 37 vùng cốt truyện nên giữ riêng từng người, vì cốt truyện đổi theo bước nhiệm vụ của mỗi người.
- *Chỉ làm khi* bước 3 có người chơi đều. Đây là bước tốn máy chủ và công trông coi nhất.

**Vì sao thứ tự này.** Mỗi bước dùng lại nền của bước trước, và dừng ở bước nào game vẫn trọn vẹn. Làm bản đồ chung trước là gặp mọi bài khó cùng lúc.

## 3. Công nghệ máy chủ

| Cách | Được | Mất |
|---|---|---|
| **Godot không màn hình** (headless), nối bằng ENet (nhanh, hợp đánh nhau) hoặc WebSocket (chắc nhưng dễ trễ hơn) | Dùng lại luật đánh GDScript; Godot hỗ trợ sẵn [1] | Tài khoản, kho đồ, bạn bè, xếp hạng phải tự làm |
| **Nakama** (máy chủ game mã nguồn mở) | Có sẵn tài khoản, lưu trữ, trò chuyện, tổ đội, xếp hạng [2]; có bộ nối cho Godot 4 [3] | Luật viết bằng Go, Lua hoặc TypeScript, không chạy thẳng GDScript; phải nuôi thêm cơ sở dữ liệu |
| **Tự viết hết** | Tùy ý hoàn toàn | Lâu nhất, dễ hở bảo mật nhất |

**Lời khuyên: Nakama làm nền, và từ bước 3 thêm Godot không màn hình làm phòng đánh boss.** Nakama giữ sổ (ai, có gì). Godot làm trọng tài trận đánh, xong thì báo kết quả cho Nakama. Hai bước đầu chỉ cần Nakama. Như vậy không phải viết lại trận đánh bằng ngôn ngữ khác.

**Chi phí:** cần hỏi báo giá thuê máy chủ, chưa có con số đáng tin.

## 4. Chống gian lận: máy chủ phải quyết

Nguyên tắc: máy người chơi chỉ **xin**, máy chủ mới **cho**. Tài liệu Godot cũng khuyên không tin vị trí, thời gian chờ hay tài sản do máy người chơi báo lên [1].

| Việc | Máy chủ làm gì | Chỗ trong mã |
|---|---|---|
| Kinh nghiệm | Tự cộng theo quái đã hạ, tự tính cấp | `cap.gd:ha`, `ha_boss`, `nhan` |
| Rơi đồ | Tự gieo, giữ bộ đếm xui | `rot.gd:tinh`, `boss`; `kho.gd:roi`, `gieo_do` |
| Đập đồ | Kiểm nguyên liệu, trừ, gieo, ghi kết quả trong một lần | `kho.gd:dap`, `chuyen`, `doi_he` |
| Xu, mua bán, vòng quay | Tự định giá, tự trừ, ghi sổ từng lần | `kho.gd:them_xu`, `tra`; `bht.gd:mua`, `ban_di`; `bht_choi.gd:quay_gieo` |
| Boss hồi sức, quà ngày | Dùng giờ máy chủ | `san_boss.gd:con_hoi`, `bht.gd:phat` |

Ở bước 1–2, trận đánh còn ở máy người chơi nên máy chủ **không kiểm chắc được** quái có bị hạ thật không. Chỉ chặn được mức vô lý, ví dụ quá nhiều kinh nghiệm trong một giờ. Vì vậy chưa mở đổi đồ giữa người chơi trước khi bước 3 xong.

## 5. Nên làm ngay ở bản offline

Xếp theo lợi ích trên công sức, việc đáng nhất ở trên.

1. **Ghi số phiên bản và mã nhân vật vào file lưu.** Đã làm (`cap.gd:fresh`: `ban`, `ma`).
2. **Boss hồi sức lưu lại: đã xong ở bản 0.11.** Thoát game vào lại, giờ hồi của boss vẫn còn.
3. **Mỗi loại tài sản một cửa vào.** Nhỏ. Xu đã có `them_xu`. Kinh nghiệm có `nhan`; riêng `cap.gd:_bu` ghi thẳng để bù cấp cho file lưu cũ, lên mạng thì bỏ. Đồ còn vài lối: `main.nhap_do`, `bht.them`, `kho.ba_goi`.
4. **Một nguồn may rủi cho phần thưởng.** Nhỏ tới vừa. `rot.gd` đang trộn `randf()` chung với `kho.r`.
5. **Tách "tính" khỏi "hiện" cho đập đồ, mua bán, rơi đồ.** Vừa. Hàm tính nhận túi đồ, trả kết quả, không gọi hình tiếng. Theo mẫu nửa đầu `cap.gd`.
6. **Mã mới không gọi thẳng `arena.hero`.** Làm dần. Hàm mới nhận nhân vật qua tham số; quái chọn mục tiêu qua một hàm duy nhất.

Chưa viết lại cả `arena.gd` lúc này, để tới bước 3.

## 6. Bốn điều anh cần chọn

1. **Có giữ bản offline không?** Khuyên: có, nhân vật offline và online để riêng.
2. **Nhân vật offline có mang lên online không?** Khuyên: không mang cấp, đồ, xu. Có thể tặng một danh hiệu kỷ niệm.
3. **Tốc độ x2 và tự đánh khi online?** Khuyên: giữ khi đi một mình, tắt x2 trong phòng chung, không cho tự đánh ở boss tổ đội.
4. **Kiếm tiền bằng gì, và phát hành ở đâu trước?** Khuyên: chưa thu tiền ở bước 1–2, thử nhóm nhỏ. Nếu thu, chỉ bán đồ đẹp. Không để tiền thật chạm vào xu, đập đồ hay vòng quay.

**Về pháp lý.** Phát hành game online ở Việt Nam có thể cần giấy phép. Các trang luật tìm được nhắc tới Nghị định 147/2024/NĐ-CP, với loại game nhiều người chơi qua máy chủ gọi là G1 [4]. Em chưa đọc văn bản gốc và chưa kiểm nó còn nguyên hiệu lực không. Anh nên hỏi người am hiểu luật **trước khi mở bước 2 cho công chúng**, kể cả về dữ liệu cá nhân, trò chuyện, người chơi nhỏ tuổi và vòng quay may mắn.

## Nguồn và điều chưa kiểm

Xem tháng 12/2026.
- [1] Tài liệu Godot, đọc từ kho chính thức: [mạng nhiều người chơi](https://github.com/godotengine/godot-docs/blob/master/tutorials/networking/high_level_multiplayer.rst), [máy chủ không màn hình](https://github.com/godotengine/godot-docs/blob/master/tutorials/export/exporting_for_dedicated_servers.rst), [WebSocket](https://github.com/godotengine/godot-docs/blob/master/tutorials/networking/websocket.rst). Không phải bản riêng cho 4.7.2.
- [2] [Nakama](https://github.com/heroiclabs/nakama), giấy phép Apache 2.0, còn cập nhật trong tháng 12/2026.
- [3] [Bộ nối Nakama cho Godot](https://github.com/heroiclabs/nakama-godot), ghi hỗ trợ Godot 4.0 trở lên. Mục mới nhất trong nhật ký thay đổi: 3/2024.
- [4] [LuatVietnam về G1](https://luatvietnam.vn/linh-vuc-khac/lam-the-nao-de-duoc-cung-cap-tro-choi-dien-tu-g1-883-99958-article.html), chỉ xem phần trích từ kết quả tìm kiếm.

Chưa kiểm: bộ nối Nakama có chạy tốt với Godot 4.7.2 không (nên thử một buổi trước khi chốt); một máy chủ chứa được bao nhiêu người; giá thuê; quy định của cửa hàng ứng dụng.
