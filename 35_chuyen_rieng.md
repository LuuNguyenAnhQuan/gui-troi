# Chuyện riêng: 62 bạn đồng hành, 310 hồi

Chỉ có khi chơi một mình, cả Cốt truyện lẫn Phiêu lưu. Đang nối mạng thì ẩn hết (`cr.bat()`).

## Mục tiêu giờ chơi

| Mốc | Muốn đạt | Đo được |
|---|---|---|
| Một người chơi bình thường làm hết mọi nhiệm vụ | 40–50 giờ | ước 36–48 giờ, giữa khoảng 41 (chưa có người thật chơi) |
| Đủ bộ đồ hoàn chỉnh | khoảng 70 giờ | giữa 71,7 giờ; 8 trên 10 người nằm trong 64,6–76,1 (máy tính thử 24 người) |

Bộ đồ hoàn chỉnh: năm ô Thần Thoại +10, 15 đá bậc Trời, năm môn võ Thông Thần. Robot làm một chuyện hết 16–17,4 phút, tức khoảng 17 giờ cho 62 chuyện; người thật lấy gấp 1,6–2,2 lần, hệ số này là phỏng đoán. Đo lại: `cong_cu/do_chuyen.sh` và `cong_cu/kiem.sh ktdo`. Trước khi thêm phần này, robot chơi hết mọi thứ trong khoảng 4:30–5:54 (`33_luu_va_thoi_gian_cay.md`).

## Mở khi nào
- Đã rủ được bạn đó, và đã từng tới cả hai vùng của chuyện (nhà của bạn và "vùng thứ hai").
- Bạn đứng ở chỗ cũ. Nếu đang đi theo mình thì chỗ đó để lại tay nải.
- Thánh Gióng không có chỗ đứng sẵn trên bản đồ nên đứng ở Làng Gióng.
- Theo cùng lúc nhiều nhất ba chuyện (`MO_CUNG`). Một con quái chỉ tính cho một chuyện.

## Năm hồi

| Hồi | Ở đâu | Việc |
|---|---|---|
| 1 | nhà | hạ quái ngoài bãi, số con tăng dần theo số hồi đã xong (`SAN`) |
| 2 | vùng thứ hai | lần theo 7 dấu, dấu chỉ lóe khi lại gần; dấu thứ 2 và thứ 4 có kẻ canh |
| 3 | nhà | biến cố: che chở, đưa đi (`DUA`) hoặc vác đồ (`VAC`) |
| 4 | vùng thứ hai | hạ bốn đầu đàn |
| 5 | vùng thứ hai | hạ trùm có tên, về nghe lời kết |

Trong mã, hồi đếm từ 0. Bãi quái mọc lại khi đang săn cho hồi 1, kể cả ở Cốt truyện. Quái của chuyện khỏe dần theo tổng số hồi đã xong, không theo sức của người chơi (`MANH`).

## Thưởng
- Mỗi hồi: kinh nghiệm, xu, 1 Hồn Chuyện, 1 Đá Mài Thiêng.
- Hết chuyện: chọn một trong ba món Thần, 1 Keo Ngũ Sắc, 1 **Mảnh Thần Thoại**.
- Đủ `GHEP` mảnh thì bấm N, chọn Ghép, lấy một món Thần Thoại chưa có. Mảnh không bán được.
- Tỉ lệ rơi đồ Thần Thoại: 0,8% / 1,5% / 3%, 80 lần xui thì chắc chắn ra. Đập đồ: `36_dap_do.md`.

## Dữ liệu
`game_hd/chuyen_rieng.txt`, mỗi dòng 11 cột cách nhau bằng `|`: mã bạn, tên chuyện, vùng thứ hai, vật phải tìm, tên trùm, loài quái làm trùm, lời nhờ, manh mối, biến cố, trùm nói, lời kết. Lời biến cố phải khớp kiểu chơi của hồi 3.

Tiến độ: `st["cr"][mã] = [hồi, bước, đếm]`. Hồi 0–4, bằng 5 là xong. Bước 0 chưa nhận, 1 đang làm, 2 về trả. `cr.don()` dọn file lưu hỏng khi mở game. Mảnh nằm ở `st["vl"]["manh"]`.

## Số để chỉnh

| Hằng | File | Ý nghĩa |
|---|---|---|
| `SAN` | `chuyen.gd` | số quái hồi 1, lúc đầu và lúc cuối |
| `DAU`, `DAN` | `chuyen.gd` | số dấu phải tìm, số đầu đàn |
| `MANH` | `chuyen.gd` | máu và đòn quái thêm ở hồi cuối cùng |
| `GHEP` | `chuyen.gd` | số mảnh đổi một món Thần Thoại |
| `"nhan"` | `chuyen.gd`, hàm `_lam` | máu của đầu đàn và trùm |
| `CO_DO`, `XUI_DO` | `kho.gd` | tỉ lệ rơi Thần Thoại, và bao nhiêu lần xui thì chắc chắn ra |
| `CO_DAP`, `gia_mot` | `kho.gd` | cơ hội và giá đập đồ |

## Kiểm
- `cong_cu/kiem.sh cr crtrum`: `cr` thử dữ liệu, chỗ đứng, lưu, file hỏng, ghép mảnh và chơi trọn ba chuyện; `crtrum` cho đủ 62 trùm hiện ra.
- `cong_cu/chup.sh cranh`: ảnh người nhờ, bảng N, dấu vết, bảng ghép, trùm.
- Kết quả chạy: `38_ban_giao_offline.md`, mục 7

## Chưa thử
- Người thật chơi từ đầu tới cuối; điện thoại thật.
