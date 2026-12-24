# Gùi Trời

Game 2D nhìn từ trên xuống, đánh quái thời gian thực, dựa trên truyền thuyết và cổ tích Việt Nam. Làm bằng Godot 4.7.2 (GDScript). Chạy trên Android và máy tính.

Có 9 chương, 109 chuyện, 106 món đồ, 12 boss săn thần với độ dữ 1–10, phố chợ Bảo Hoàng Thiên, 62 chuyện riêng của bạn đồng hành, 10 phó bản với 30 boss, chế độ Leo Dốc, và chế độ online đang thử (phố chung, chat, Vùng Dữ, phó bản tổ đội, thế lực, bảng xếp hạng).

## Chạy thử

1. Tải [Godot 4.7.2](https://godotengine.org/download) (bản thường, không phải .NET).
2. Mở Godot, bấm Import, chọn `game_hd/project.godot`, rồi bấm F5.

Muốn có "Ván mạnh sẵn để thử" (VIP, phá đảo, giữa truyện) khi chạy trong Godot thì chép ba file `ban_thu/*.json` vào `game_hd/`. Đừng ghi ba bản chép đó vào git.

## Thư mục

| Thư mục | Nội dung |
|---|---|
| `game_hd/` | Toàn bộ game |
| `ve_hinh/` | Mã vẽ hình pixel. `python3 ve_hinh/ve.py` ghi vào `game_hd/hinh/` |
| `am_thanh/` | Mã tạo âm thanh và nhạc |
| `cong_cu/` | Kiểm tra tự động, robot chơi thử, xuất bản |
| `may_chu/` | Máy chủ online (Nakama) và chương trình mở máy chủ thử trên Windows |
| `ban_thu/` | Ván mẫu để thử |
| `*.md` | Tài liệu thiết kế, đọc theo số thứ tự |

Đang tiếp tục làm bằng Claude thì xem `CLAUDE.md`.

Chưa có giấy phép sử dụng lại: mã và hình thuộc về chủ dự án.
