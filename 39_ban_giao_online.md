# Bàn giao: online, và chốt phiên làm việc

**Tình trạng.** Chạy trọn vòng trên máy chủ thử đặt trong máy làm việc. **Chưa thuê máy chủ, chưa có người thật chơi, chưa thử điện thoại hay 4G.** Chi tiết luật chơi ở `37_vung_du_va_pho_ban.md`.

## 1. Cái gì chạy được, cái gì mới là giấy

| Phần | Tình trạng |
|---|---|
| Tài khoản, phố chung, chat, kết bạn, chặn, báo xấu | chạy được |
| 7 map Vùng Dữ: 4 thường, 1 farm, 2 map boss | chạy được |
| Chỉ PK ở map boss và map farm | chạy được, máy chủ giữ luật |
| Boss ba bậc, boss lớn phút 00 và 30, Gùi Báu | chạy được |
| 10 phó bản, 30 boss, tổ 1–4 người có mã phòng | chạy được. Trong game online thật mới đánh trọn boss đầu tiên; 29 con kia đã đánh ở bài kiểm máy chủ và chụp hình riêng |
| Tổ đội tối đa 4 người: mời, vào cùng một nút, thấy máu và hướng, không đánh trúng nhau | chạy được |
| Tìm bạn đánh: máy chủ ghép người lạ vào phó bản | chạy được |
| Việc hôm nay (ba việc mỗi ngày), bảng tổng kết sau chuyến | chạy được |
| Trợ thủ máy vào thay khi phòng Tìm bạn thiếu người | chạy được |
| Đập đồ trên máy chủ | chạy được |
| Thế lực 30 người, bảng xếp hạng lực chiến, cấp, thế lực, phó bản | chạy được |
| Thế lực chiến, mùa giải | **chỉ có trên giấy**, `40_ke_hoach_phat_trien.md` |
| Chợ mua bán giữa người chơi | **cố ý không làm** (mục 3) |
| Giới hạn giờ chơi cho người dưới 18, xác thực số điện thoại | **chưa làm**, bắt buộc trước khi mở cho công chúng |

## 2. Học gì từ Hero's Land, khác ở đâu

Em chỉ đọc được phần trích từ kết quả tìm kiếm, wiki và bài báo; không vào được Steam và không chơi thử. Không chép tên, hình hay số.

| Thấy bên đó | Làm bên mình |
|---|---|
| Mỗi boss giữ một góc map, có giờ hồi riêng | Ba hang mỗi map boss, 150 giây |
| Con lớn cả vùng cùng chờ | Phạm Nhan phút 00 và 30, báo trước 5 phút |
| Tranh nhau quyết liệt, chết mất đồ | Chỉ ở map boss và map farm; mất tối đa 25% số **đang mang**, đồ trong kho không động tới |
| Ai mạnh lấy hết | Chia theo công góp, thêm **Gùi Báu**: ai nhặt thì chạy chậm, cả vùng thấy, phải gánh về tới cổng |
| | Boss lấy từ tích Việt, mỗi con một luật chơi riêng |

## 3. Quyết định tự chọn, và vì sao

- **PK nằm trong một bảng `VD`.** Muốn gắt hay nhẹ hơn chỉ sửa cột `pk`, `mat`, `roi`.
- **Đồ online tách khỏi đồ cốt truyện.** File lưu trên máy sửa được, mang lên là hỏng bảng xếp hạng.
- **Không có chợ hay đổi đồ.** `32_lo_trinh_online.md` có ghi bước giao dịch, nhưng Nghị định 147/2024 không cho mua bán vật phẩm ảo giữa người chơi. Phải hỏi người rành luật trước, kể cả với đổi đồ lấy đồ.
- **Phó bản online và chơi một mình dùng chung một file boss** (`pho_ban.json`).

## 4. Anh phải làm, máy không làm thay được

1. Thuê máy chủ, mua tên miền, bật https.
2. Thử hai điện thoại thật qua 4G, đánh một boss phó bản. Đây là phép thử quan trọng nhất của cả phần online.
3. Hỏi luật trước khi mở cho người lạ.
4. Mời 5–20 người quen thử.

## 5. Phải vá trước khi mở ra Internet

| Mức | Việc | Ở đâu |
|---|---|---|
| Cao | Tường lửa chỉ mở 443. Nakama tự mở thêm cổng gRPC (mặc định 7349), chặn cả cổng này, 7350 và 7351. Lần chạy **đầu tiên** đặt thêm `DIA_CHI=127.0.0.1` thì ba cổng chỉ nghe trong máy, đứng sau Caddy hay nginx (đã thử); máy đã chạy rồi thì sửa `address` trong `rieng/may_chu.yml` | máy chủ, `may_chu/chay.sh` |
| Cao | Không đặt `THU=1` trên máy thật | `may_chu/chay.sh` |
| Cao | Đặt cron chạy `may_chu/sao_luu.sh sao_luu` mỗi đêm, chép file sang máy khác. Đã thử sao lưu, mở lại vào kho mới và bật máy chủ từ kho đó: đủ 310 người, 220 bản ghi | `may_chu/sao_luu.sh` |
| Xong | Tự đổi mật khẩu, tự xóa tài khoản: Chơi online → Đổi mật khẩu, xóa tài khoản. Sai mật khẩu 5 lần thì chờ 10 phút. File sao lưu cũ vẫn còn người đã xóa tới khi file bị dọn (mặc định giữ 14 bản) | `rpcTk` trong `index.js` |
| Vừa | Lấy lại mật khẩu khi quên: cần email hay số điện thoại thật | chưa có |
| Vừa | Chặn tạo tài khoản hàng loạt | chưa có |
| Thấp | Bộ lọc từ tục còn lách được bằng chữ viết tách hay ký tự lạ | `index.js` |
| Xong | Đăng xuất hủy ngay thẻ phiên cũ | đã thử, `thu.mjs` |

## 6. Số đo

| Phép thử | Kết quả |
|---|---|
| 20 người một kênh | 8,8 KB mỗi giây mỗi người, 9,8 nhịp mỗi giây (đặt 10) |
| 30 boss phó bản, robot một mình né 80% / 95% | qua 26/30 và 29/30 |
| Chiêu boss | 103/103 đều đã ra |
| `thu.mjs`, `thu_tl.mjs`, `thu_vd.mjs` | 68, 24, 27 mục đạt |

Đo trong cùng một máy, không có trễ mạng thật.

## 7. Mở lại máy chủ thử

```bash
NAKAMA=/duong/dan/nakama DB="nguoi:matkhau@127.0.0.1:5432/nakama" bash may_chu/chay.sh
```

Bài kiểm: bảng "Kiểm" trong `37_vung_du_va_pho_ban.md`.
