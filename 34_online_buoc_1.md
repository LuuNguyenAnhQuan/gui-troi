# Online bước 1: tài khoản, lưu trên máy chủ, phố chung, chat, kết bạn, thông báo

**Tình trạng.** Đã làm xong và chạy thử được với máy chủ đặt ngay trong máy làm việc. **Chưa thuê máy chủ nào**, nên hiện bạn bè của anh chưa vào chơi chung được. Chưa thử trên điện thoại thật và chưa thử qua 4G.

Bản offline giữ nguyên. Màn hình đầu có thêm nút **Chơi online**.

## Người chơi có gì

| Việc | Cách dùng |
|---|---|
| Tạo tài khoản | Chơi online → Tạo tài khoản: tên đăng nhập, mật khẩu từ 8 ký tự, tên nhân vật (không trùng ai) |
| Vào lại | Máy nhớ tài khoản, bấm Vào chơi. Mật khẩu không ghi ra máy |
| Đổi máy | Đăng nhập ở máy khác là thấy đúng nhân vật. Mỗi lúc chỉ một máy được chơi, máy vào trước sẽ lui ra |
| Lưu | Gửi lên máy chủ khoảng 15 giây một lần và lúc thoát. Mất mạng vẫn chơi tiếp, có mạng thì gửi bù |
| Phố chung | Phố chợ Bảo Hoàng Thiên: thấy người khác đi lại, cưỡi thú, tên và cấp trên đầu. Mỗi kênh tối đa 30 người |
| Chat | Nút Chat hoặc phím `/`: Thế giới, Phố chợ, nhắn riêng. Thế giới 8 giây một câu |
| Kết bạn | Chạm vào người trong phố, bấm tên trong khung chat, hoặc gõ tên ở mục Bạn bè |
| Xem người khác | Thẻ người chơi: cấp, sức mạnh, đồ đang mặc |
| Chặn, báo xấu | Trong thẻ người chơi |
| Thông báo | Dải chữ chạy: lời người quản trị, hoặc có người vừa được món Thần Thoại |

Phố chợ mở từ nhiệm vụ thứ 4 như bản offline. Tốc độ x2 tự tắt khi đứng trong phố chung.

## Mở máy chủ để thử

Cần một máy Linux có [Nakama](https://github.com/heroiclabs/nakama) (đã thử với bản 3.43.1) và Postgres 16.

```
NAKAMA=/duong/dan/nakama DB="nguoi:matkhau@127.0.0.1:5432/nakama" bash may_chu/chay.sh
```

- Lần đầu, khóa bí mật tự sinh vào `may_chu/rieng/`. **Không gửi thư mục này cho ai, không đưa lên mạng.** Mất nó thì mọi người phải đăng nhập lại.
- Trong mạng nhà: ô Máy chủ gõ địa chỉ máy đó, ví dụ `192.168.1.20`.
- Ngoài Internet: phải có tên miền và https (đặt Caddy hoặc nginx trước cổng 7350), ô Máy chủ gõ `https://ten-mien`. Game từ chối gửi mật khẩu tới máy chủ ngoài mạng nhà nếu không có https. *Phần https này chưa chạy thử.*
- Chỉ mở cổng https ra ngoài. Cổng 7351 (bảng quản trị) để nguyên, chỉ máy chủ tự vào được.
- Sao lưu kho Postgres mỗi ngày. Chưa làm sẵn việc này.

Lệnh quản trị:

```
bash may_chu/quan_tri.sh thong_bao "Tối nay 20 giờ bảo trì 15 phút"
bash may_chu/quan_tri.sh loi_chao "Chào mừng đến bản thử"
bash may_chu/quan_tri.sh cam_noi "Tên" 30
bash may_chu/quan_tri.sh khoa "Tên"
bash may_chu/quan_tri.sh mo_khoa "Tên"
bash may_chu/quan_tri.sh bao_xau
bash may_chu/quan_tri.sh tinh_hinh
```

## Đã kiểm

- `may_chu/thu/thu.mjs`: 56 mục luật máy chủ, trong đó 45 người giả cùng vào phố, tự chia kênh 30 và 15 người. Mỗi người nhận nhiều nhất 4,7 KB mỗi giây.
- `cong_cu/kiem_mang.sh`: game thật chạy hai bản cùng lúc. Thấy nhau, nói chuyện, kết bạn, chặn; rớt mạng tự nối lại; tắt ngang rồi vào lại không mất đồ; đổi máy; hai máy cùng một tài khoản; máy chủ không trả lời.

## Chưa có, cần nhớ

1. **Đồ, xu, đập đồ, vòng quay vẫn tính trên máy người chơi.** Ai sửa game thì tự cho mình đồ được. Tạm chấp nhận vì chưa ai đổi đồ được với ai. Phải chuyển lên máy chủ **trước khi mở giao dịch**.
2. **Quên mật khẩu thì chưa tự lấy lại được**, phải nhờ người quản trị. Tự đổi mật khẩu và tự xóa tài khoản thì đã có, ở màn Chơi online.
3. Người có tài khoản mới tạo được cũng nói được ngay: khi mở rộng nên thêm chặn tạo tài khoản hàng loạt.
4. Chỉ chạy được trên một máy chủ; chưa biết sức chứa thật.
5. Đổi hình nhân vật trong lúc chơi chưa phát lại ngay cho người trong phố.
6. Pháp lý: mở cho nhóm bạn thử thì khác với phát hành cho công chúng. Trước khi mở rộng phải hỏi người am hiểu luật về Nghị định 147/2024 (giấy phép G1, không mua bán vật phẩm giữa người chơi). Em mới xem phần trích, chưa đọc văn bản gốc.

## Bước sau (chờ anh duyệt)

2. Tổ đội tối đa 3 người đánh boss. 3. Thế lực tối đa 30 người và giao dịch. 4. Thế lực chiến.

## Bộ thử trên máy Windows (0.13)
`may_chu/windows/` là `THU_ONLINE.exe` (Go): bấm đúp thì tự tạo kho Postgres 15 và mở Nakama ngay trong thư mục giải nén, rồi mở hai cửa sổ game. Khóa bí mật sinh mới trên từng máy, nằm trong `may_chu/du_lieu`, không có sẵn trong file gửi đi.

- Máy chủ này chạy với `THU=1`: cho tạo nhân vật mạnh sẵn. **Máy chủ thật không được đặt biến này.**
- `--nguoi=2` cho cửa sổ game thứ hai tài khoản riêng (`tai_khoan_2.json`).
- `ban_thu/`: hai ván mẫu chép vào `game_hd` trước khi xuất. `thu_pha_dao.json` đã phá đảo, mở độ dữ 5, có 20 Lõi Thần.
- Postgres cho Windows lấy từ gói npm `@embedded-postgres/windows-x64` 15.20, chỉ chép phần cần; nhớ có `pg_trgm.dll`.
- Đường dẫn có dấu thì Postgres không chạy, chương trình báo rõ. Có khoảng trắng thì được.
- Thử: `kiem_mang.sh` đạt 7/7 với bản máy chủ Windows chạy dưới Wine; `RIENG_HAI=1 DU_AN=<thư mục xuất> kiem_mang.sh` thử hai cửa sổ một máy. `GuiTroi.exe` không chạy được dưới Wine ở đây (0.12 cũng vậy), nên chưa thử file đó.
