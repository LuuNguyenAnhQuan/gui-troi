# Săn thần: sáu vùng boss lấy đồ

Mở từ giai đoạn 4. Vào bằng nút **Săn thần** bên trái (phím **B**) hoặc nút **Cổng Săn Thần** trong bản đồ. Trong vùng săn, nút đó thành **Trở về**: về đúng chỗ cũ.

- Vào được mọi bậc từ bậc mình trở xuống, và cao hơn đúng một bậc (có trang cảnh báo).
- Bước vào giữa sân là đánh boss. Boss hồi lại sau 60–90 giây. Thua thì về cổng, không mất đồ.
- Thưởng: `game.rot.boss(pos, bac)`. Lần đầu hạ mỗi boss có thưởng thêm, ghi vào **Sổ săn thần** (`st["san_than"]`).
- Máu, đòn của boss cố định theo bậc. Tự săn không đánh boss hộ.

## Vùng, boss, số đo
Máy đánh với đồ có sức mạnh ở giữa bậc, mỗi kiểu 3 trận. "Không né" là đứng đánh, không tránh đòn nào.

| Bậc | Vùng | Boss (hệ) | Máu / đòn | Sức mạnh thử | Có né: thắng, giây | Không né: thắng, boss còn |
|---|---|---|---|---|---|---|
| Chân Đất | Rừng Mây Hổ Trành | Ông Ba Bị (Thổ) | 5600 / 28 | 35 | 3/3, 70–72 | 0/3, 13–45% |
| | | Ông Ba Mươi (Kim) | 6200 / 28 | 35 | 3/3, 66–72 | 0/3, 12–47% |
| Tráng Sĩ | Đầm Ma Da | Ma Da (Thủy) | 3900 / 38 | 75 | 3/3, 75–91 | 0/3, 23–34% |
| | | Sấu Năm Chèo (Mộc) | 6800 / 36 | 75 | 3/3, 79–82 | 0/3, 25–29% |
| Dũng Tướng | Hang Xác Cáo | Hồ Tinh (Hỏa) | 6800 / 50 | 125 | 3/3, 71–102 | 0/3, 27–39% |
| | | Mộc Tinh (Mộc) | 10500 / 58 | 125 | 3/3, 93–94 | 0/3, 15–20% |
| Anh Hùng | Đảo San Hô Đỏ | Ngư Tinh (Thủy) | 9500 / 44 | 175 | 3/3, 82–96 | 0/3, 1–8% |
| | | Quỷ Biển Mũi Đỏ (Kim) | 16000 / 52 | 175 | 3/3, 93–98 | 0/3, 15–31% |
| Thần Tướng | Thành Cổ Hồn Binh | Quỷ Nhập Tràng (Thổ) | 14000 / 100 | 215 | 3/3, 81–88 | 0/3, 14–30% |
| | | Phạm Nhan (Hỏa) | 13500 / 76 | 215 | 3/3, 75–92 | 0/3, 2–13% |
| Bất Tử | Đỉnh Mây Sấm | Thiên Lôi (Kim) | 22500 / 134 | 262 | 3/3, 85–88 | 0/3, 9–31% |
| | | Quỷ Chúa (Hỏa) | 12800 / 96 | 262 | 3/3, 85–87 | 0/3, 15–52% |

Máu không tăng đều vì mỗi boss cho đứng gần chém nhiều hay ít khác nhau.
Muốn tới 262 phải mặc đủ bốn món Thần, khảm toàn đá bậc 3, phần lớn là Đá Xanh và Đá Trắng.

## Chỉnh số
Chỉ sửa `game_hd/san_so.gd`: `hp`, `dmg`, `nghi` (giây nghỉ giữa hai đòn), `don` / `gian` (thứ tự đòn lúc thường / dưới nửa máu).
Đo lại: `cong_cu/kiem.sh aibd31` (bậc 3, boss 1), số nằm ở các dòng `DO` trong log.

Bài kiểm: `aib` luật; `aib1`..`aib6` từng đòn báo trước và né được; `aibd..` đo; `aibb`, `aibx1`..`aibx6` chụp ảnh.

## Sự tích
Đọc qua kết quả tìm kiếm, phần lớn là báo và trang tổng hợp, chưa đối chiếu sách gốc.

- Ngư Tinh, Hồ Tinh, Mộc Tinh: *Lĩnh Nam chích quái*. mythic-pages.pages.dev/en/entries/ngu-tinh, /ho-tinh; en.wikipedia.org/wiki/Lĩnh_Nam_chích_quái; vietnamnet.vn/bi-an-cao-chin-duoi-o-ho-tay-53232.html
- Sấu Năm Chèo: vtcnews.vn/thuy-quai-vam-nao-va-giai-thoai-thu-vi-ve-ca-sau-5-chan-thanh-tinh-ar400798.html
- Phạm Nhan: vjol.info.vn/rsr/article/download/85604/72764. Chi tiết đầu mọc lại, hóa đỉa chưa kiểm chứng.
- Quỷ biển và thần Độc Cước: baovanhoa.vn/van-hoa/huyen-tich-doc-cuoc-hon-thieng-giu-bien-sam-son-223013.html
- Thiên Lôi, Cường Bạo: xaluannews.com/article/3564893/; loigiaihay.com/than-set-truyen-co-tich-viet-nam-a187512.html
- Quỷ Chúa, cây nêu: voh.com.vn/song-dep/cay-neu-463986.html; en.wikipedia.org/wiki/Cây_nêu
- Ông Ba Bị: baophapluat.vn/giai-nghia-ngao-op-me-min-ong-ba-bi-post282492.html
- Ông Ba Mươi, ma trành: vtcnews.vn/chuyen-ly-ky-ve-nguoi-phu-nu-bi-ho-an-thit-bien-thanh-ma-tranh-o-thanh-hoa-ar314463.html
- Ma Da, Quỷ Nhập Tràng, linh miêu (nguồn yếu): thesmartlocal.com/vietnam/vietnamese-ghosts-demons/; goodreads.com/author_blog_posts/21332788-week-2-linh-mi-u-necromancer-cat

Tên vùng, hình dáng và đòn đánh là game tự đặt.


## Cân bằng lại sau khi gộp

Lần đo đầu dùng bộ khảm có hai viên cùng màu trong một món, trái luật khảm. Đo lại đúng luật:

- Sức mạnh cao nhất chỉ tới 240, nên bậc Bất Tử (250) không ai lên được.
- Thêm **chiến tích**: hạ một boss 1, 5, 10 lần được 1, 2, 3 sao. Mỗi sao cộng vĩnh viễn 1% sát thương và 2 máu. Đủ 12 boss là 36 sao. Sửa ở `SAO`, `MOI_SAO` trong `san_so.gd`.
- Đồ Quý và Thần ở hai bậc đầu, và từ quái Tinh Anh, giảm bớt (`rot.gd`: `BOSS_ROI`, `ROI_TA`).
- Mộc Tinh: máu 11200, đòn 76. Phạm Nhan: đòn 76.

Số lần hạ boss để lên bậc, giả lập 24 người chơi (bài `cb`): 2, 4, 3, 7, 10 lần (giữa). Người xui nhất: 3, 10, 11, 11, 19 lần. San thêm 40 lần ở bậc cuối thì sức mạnh khoảng 261 đến 266.

## Độ dữ (sau khi kết truyện)
Từ giai đoạn 53, trong bảng Cổng Săn Thần có nút **–** và **+** để chọn boss thường hoặc độ dữ 1 đến 10.

- Hạ 3 boss khác nhau ở một độ thì mở độ kế tiếp.
- Ở độ dữ, cả 12 boss được kéo lên ngang bậc cuối rồi mới mạnh thêm, nên vùng thấp cũng đáng đánh lại.
- Mỗi độ: máu thêm khoảng 19%, đòn thêm khoảng 8% của độ 1. Boss nghỉ ngắn hơn 3% và nổi giận sớm hơn 2% máu mỗi độ. Thời gian báo trước đòn giữ nguyên, nên vẫn né được.
- Sức mạnh nên có: 330 ở độ 1, thêm 32 mỗi độ, tới 618 ở độ 10.
- Mỗi boss qua một độ mới được dấu vĩnh viễn: sát thương +0,4%, máu +1. Đủ là 120 dấu.
- Rơi **Lõi Thần**: 1 đến 4 viên mỗi lần, lần đầu qua độ được thêm.
- **Đá Thánh** là bậc đá khảm thứ tư: 5 đá Trời cùng màu cộng 6 Lõi Thần. Đây là chỗ dùng cho đá Trời dư.
- Boss thường và Tháp Chín Tầng không đổi.

Chỉnh số ở `san_so.gd` (`DU_...`, `DAU`) và `nang.gd` (`GHEP`, `GHEP_LOI`). Lưu: `st["hung"]` là độ cao nhất đã hạ của từng boss, `st["du"]` là độ đang chọn. Độ đang mở được tính lại từ `hung`, để sau này máy chủ chỉ cần giữ một sổ.

Máy đánh, né được khoảng 78% đòn, mỗi boss một trận:

| Độ | Nhân vật | Thắng | Giây |
|---|---|---|---|
| 1 | vừa phá đảo, sức mạnh 235 (thiếu gần 100) | 4/12 | 32–104 |
| 5 | tối đa kiểu cũ, sức mạnh 570 | 12/12 | 39–59 |
| 8 | thêm 8 đá Thánh, sức mạnh 612 | 12/12 | 46–77 |
| 10 | đủ 15 đá Thánh, sức mạnh 641 | 12/12 | 53–82 |

Năm con đánh lâu hoặc dễ thua hơn hẳn (Ma Da, Sấu Năm Chèo, Ngư Tinh, Mộc Tinh, Quỷ Nhập Tràng) được bớt riêng ở `DU_RIENG`.

Bài kiểm: `du` luật; `duanh` chụp ảnh; `dudo5` đo độ 5 (cần biến `DU_LUU` trỏ tới một bản lưu).
