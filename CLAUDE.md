# Hướng dẫn cho Claude khi làm tiếp dự án này

## Nói chuyện
- Trả lời bằng tiếng Việt, gọi chủ dự án là "anh", xưng "em". Ngắn, dễ hiểu, nói rõ cái gì chưa thử.

## Những điều đã chốt
- Đánh quái thời gian thực, nhìn từ trên xuống, không đánh theo lượt.
- Tối đa 3 bạn đồng hành đi theo; người còn lại ở danh sách gọi giúp.
- Hai chế độ: Cốt truyện và Phiêu lưu (thoại ngắn). Độ khó mức bình thường. Boss đánh tay, quái nhỏ có thể tự săn.
- Bản chơi một mình luôn phải chơi được khi không có mạng. Nhân vật online tạo mới trên máy chủ, tách với bản lưu trên máy.
- Game khác chỉ để tham khảo, không làm giống.
- **Hỏi anh trước khi làm mỗi bước online tiếp theo.** Lộ trình ở `32_lo_trinh_online.md`:
  1. tài khoản, phố chung, chat, kết bạn, thông báo: **xong** (`34_online_buoc_1.md`)
  2. Vùng Dữ, tổ đội 1–4 người đi phó bản, 30 boss, đập đồ trên máy chủ: **xong trên máy chủ thử** (`37_vung_du_va_pho_ban.md`). PK chỉ ở map boss và map farm
  3. thế lực và bảng xếp hạng: **xong trên máy chủ thử**. Giao dịch: không làm, chờ hỏi luật
  4. thế lực chiến, mùa giải: chưa làm, thiết kế ở `40_ke_hoach_phat_trien.md`
- Bàn giao: `38_ban_giao_offline.md`, `39_ban_giao_online.md`. Kế hoạch: `40_ke_hoach_phat_trien.md`.

## Mã
- `game_hd/main.gd`: cốt truyện, màn hình đầu, lưu. `arena.gd`: trận đánh. `kho.gd`, `nang.gd`: đồ, đập, khảm. `san_*.gd`: săn thần, độ dữ. `bht*.gd`: phố chợ. `chuyen.gd`: chuyện riêng của bạn đồng hành (`35_chuyen_rieng.md`), chỉ có khi chơi một mình. `pho_ban*.gd`: 10 phó bản chơi một mình, `leo_doc.gd`: Leo Dốc. `vi_sao.gd`: thua thì nói vì đòn nào. `mang*.gd`: online. `thu_*.gd`: bài kiểm.
- Dữ liệu: `vatpham.txt` (đồ), `nhanvat.txt`, `chuyen_rieng.txt` (62 chuyện riêng), `san_so.gd` (boss săn). Tên biến và chú thích là tiếng Việt không dấu; chữ hiện cho người chơi phải có dấu.
- Boss phó bản: sửa `may_chu/mo_dun/pho_ban.json` rồi chạy `python3 cong_cu/gop_vung_du.py`; đừng sửa tay `pho_ban_so.gd`. Âm thanh do `am_thanh/am.py` sinh ra, tiếng mới thêm ở cuối.
- Hình trong `game_hd/hinh` do `ve_hinh/ve.py` sinh ra: sửa mã vẽ, đừng sửa png.

## Kiểm tra (Linux, macOS hoặc WSL; cần `godot` trong PATH hoặc biến `GODOT`)
- Lần đầu: `godot --headless --path game_hd --import`
- Vài bài: `cong_cu/kiem.sh -j 3 luu gdxem kho3`. Cả bộ 174 bài: `HET=500 cong_cu/kiem.sh -j 3`, chừng một tiếng, kết quả in ở cuối.
- `aibd*` là máy đánh boss nên có may rủi, `cbleo3` chạy hơn 300 giây (đặt `HET=500`). Hỏng thì chạy lại vài lần trước khi kết luận.
- Chụp ảnh: `cong_cu/chup.sh <bài>` (cần xvfb). Online: `cong_cu/kiem_mang.sh` khi máy chủ thử đang mở.

## Xuất bản
- `cong_cu/xuat_ban.sh 0.15 apk win`, cần export templates 4.7.2. Bản gần nhất là 0.14 (versionCode 14).
- Ván VIP: `python3 cong_cu/tao_van_vip.py`.
- Bộ thử online cho Windows: xem cuối `34_online_buoc_1.md`.

## Không được đưa lên kho này (kho công khai)
- Khóa ký APK `guitroi.keystore` và mật khẩu của nó. Anh giữ riêng. Thiếu đúng khóa này thì APK mới không cài đè được lên bản cũ. Đưa qua biến `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `_USER`, `_PASSWORD`.
- `may_chu/rieng/`, `may_chu/du_lieu/`: khóa bí mật của máy chủ. Máy chủ thật không được đặt `THU=1`.
