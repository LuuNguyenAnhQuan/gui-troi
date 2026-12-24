# Bàn giao: chế độ chơi một mình

**Tình trạng.** Chạy được, bộ kiểm tự động đạt (số liệu ở cuối trang). **Chưa có người thật nào chơi từ đầu tới cuối, chưa thử trên điện thoại thật.** Mọi con số giờ chơi và độ khó dưới đây là do robot đo rồi quy đổi.

Mã nằm ở nhánh `claude/online-vung-du` (gồm cả bản một mình lẫn online). Nhánh `claude/offline-70-gio` là bản cũ hơn, chưa có phó bản và chưa có phần lưu an toàn: gộp nhánh `claude/online-vung-du` là đủ.

## 1. Mục tiêu giờ chơi

| Mốc | Muốn | Đo được | Tin tới đâu |
|---|---|---|---|
| Xong hết nhiệm vụ | 40–50 giờ | robot 17 giờ; quy ra người 36–48 giờ, giữa khoảng 41 | hệ số robot → người (1,6–2,2) là phỏng đoán |
| Đủ bộ đồ hoàn chỉnh | khoảng 70 giờ | giữa 71,8 giờ; 8 trên 10 người trong khoảng 62–80 | mô phỏng 48 người, thời gian mỗi việc là ước lượng |

Bộ hoàn chỉnh: 5 ô Thần Thoại +10, 15 đá bậc Trời, 5 môn võ Thông Thần. Phần giờ này chủ yếu đến từ **nội dung thêm**, không phải kéo dài thanh máu.

Đo lại sau khi có phó bản và Leo Dốc (`--part=ktpb`, 48 người giả mỗi kiểu, thời gian mỗi việc vẫn là ước lượng):

| Cách chơi | Hết nhiệm vụ | Đủ bộ, người giữa | 8 trên 10 người |
|---|---|---|---|
| Không vào phó bản | 43,9 giờ | 71,8 giờ | 61,9–80,1 |
| Qua mỗi phó bản một lần, leo dốc năm lượt | 47,0 | 72,3 | 65,1–82,5 |
| Như trên, cuối game dành 1/3 thời gian cày phó bản | 47,0 | 73,5 | 63,6–80,4 |
| Như trên, cuối game chỉ cày phó bản | 47,0 | 72,6 | 64,0–83,1 |

Tức là thích chơi kiểu nào cũng được, không kiểu nào bị thiệt. Lần đo đầu cho thấy chỉ cày phó bản mất tới 124 giờ, nên em đã sửa cho cả ba boss phó bản đều rơi đồ và boss cuối rơi hai phần.

## 2. Đã thêm gì

| Phần | Người chơi thấy | Mã | Tài liệu |
|---|---|---|---|
| Chuyện riêng | 62 bạn đồng hành, mỗi người 5 hồi (310 hồi). Trọn 15 chuyện được đổi một món Thần Thoại | `chuyen.gd`, `chuyen_rieng.txt` | `35_chuyen_rieng.md` |
| Đập đồ, ghép đá | Chọn nhẹ tay hay mạnh tay, hụt thì tụt hoặc nứt, khắc ấn để giữ mốc, xui nhiều được bù | `kho.gd`, `nang.gd` | `36_dap_do.md` |
| **Phó bản** | 10 phó bản, 30 boss, đi cùng 3 trợ thủ, 3 mạng | `pho_ban.gd`, `pho_ban_bang.gd`, `pho_ban_so.gd` | mục 3 dưới đây |
| Thú cưỡi | Nuôi tới cấp 10, mỗi con thích món riêng, đua 5 đường | `thu_cuoi.gd`, `bht_choi.gd` | |
| Thuốc | Thuốc theo ngũ hành, khắc hệ của boss sắp đánh | `bht.gd` | |
| Giải trí phố chợ | Câu cá, chọi dế, đập niêu, ô ăn quan, đua thú; ba việc hội mỗi ngày lấy phiếu đổi vật liệu | `bht_choi.gd`, `bht_bang.gd` | |
| **Leo Dốc** | Boss bốc ngẫu nhiên trong những con đã hạ, mỗi tầng một con, xong tầng chọn 1 trong 3 lá bùa | `leo_doc.gd` | mục 3 dưới đây |
| Vì sao ngã | Thua thì game nói đòn nào hạ mình, đòn nào lấy nhiều máu nhất, né nó thế nào. Thua boss ngoài phó bản thì có nút **Thử lại ngay** | `vi_sao.gd`, `fight()` trong `main.gd` | |
| Hình nhẹ | Cài đặt → Hình nhẹ cho máy yếu: bớt nước động, mây, khói, chim, hạt bay. Máy chạy dưới 28 hình/giây chừng 8 giây thì game tự gợi ý | `hinh_nhe` trong `main.gd` | |
| Lưu an toàn | Báo khi không ghi được; file hỏng không đè bản dự phòng; "Chơi mới" hỏi lại nếu đã có ván | `main.gd` | `33_luu_va_thoi_gian_cay.md` |

## 3. Phó bản

Vào từ **Menu → Phó bản**, sau khi truyện tới giai đoạn 10. Mỗi phó bản ba chặng: hai đợt quái rồi tới boss. Ngã mất một mạng, hết ba mạng thì ra, không mất đồ. Bấm **Trở về** lúc nào cũng được, về đúng chỗ cũ. Tắt game giữa chừng cũng vậy.

Tích, luật và chiêu của từng con giống bản online, xem bảng trong `37_vung_du_va_pho_ban.md`.

| Phó bản | Mở ở giai đoạn | Sức mạnh nên có | Boss cuối |
|---|---|---|---|
| 1. Rừng Mất Ngủ | 10 | 25 | Ông Ba Mươi |
| 2. Làng Đêm Không Trống | 14 | 45 | Quỷ Nhập Tràng |
| 3. Đầm Kéo Chân | 18 | 70 | Sấu Năm Chèo |
| 4. Thành Ốc Bỏ Hoang | 24 | 100 | Bạch Kê Tinh |
| 5. Hang Chằn | 30 | 125 | Chằn Tinh |
| 6. Rừng Cồng Câm | 35 | 145 | Mộc Tinh |
| 7. Núi Lửa Mười Mặt Trời | 40 | 170 | Hạn Thần |
| 8. Biển Không Bờ | 44 | 190 | Cộng Công Cuồng |
| 9. Chùa Người Giấy | 48 | 220 | Hồ Tinh |
| 10. Cổng Trời Nứt | 51 | 250 | Quỷ Chúa |

**Đo bằng robot**, đúng sức mạnh khuyên, đi đủ ba bạn, mỗi con ba trận:

- Robot biết né: thắng ít nhất 2 trên 3 trận với cả 30 con. Con dễ nhất chừng 40 giây, con lâu nhất hơn 2 phút.
- Robot đứng lì không né: chỉ thắng lẻ tẻ ở mấy phó bản đầu, từ phó bản 6 trở đi thua hết. Tức là **né mới thắng**, không phải cứ đồ mạnh là qua.
- Bốn con đang sát nút nhất: Hạn Thần, Hồ Tinh, Quỷ Chúa, Ngư Tinh. Nếu người thật kêu khó thì xem bốn con này trước.

**Thưởng:** mỗi boss gieo đồ như một con boss săn cùng bậc, boss cuối rơi hai phần. Lần đầu qua mỗi phó bản được thêm một món đồ và Lõi Thần.

### Leo Dốc

**Menu → Phó bản → Leo Dốc**, mở khi đã qua 3 phó bản. Hai mạng cho cả lượt. Mỗi tầng boss thêm 12% máu và 8% đòn, nhân dồn. Mười lá bùa, chồng tối đa ba lần, hết lượt là mất. Tầng 3, 6, 9, 12, 15 lần đầu tới thì được thêm một món đồ và Lõi Thần; ngoài ra tầng chẵn rơi đồ như một boss săn, tầng lẻ chỉ cho vật liệu.

Robot né khá (90%) ở đúng sức mạnh khuyên leo được **2 đến 20 tầng**, thường 8–13, mỗi lượt 6–22 phút. Đây là 9 lượt, chênh nhau nhiều vì bùa và boss bốc ra; 4 lượt trong đó bị bài đo cắt ngang (3 lượt vì hết 22 phút, 1 lượt vì đã tới tầng 20) nên chưa phải trần. Người thật chắc thấp hơn, chưa ai thử. Thoát game giữa lượt thì mất lượt, phần đã nhận vẫn còn.

## 4. Chỉnh số ở đâu

| Muốn | Sửa |
|---|---|
| Boss phó bản trâu hay đau hơn | `MAU`, `DON`, `CHANG` đầu file `pho_ban.gd`. Chỉ một con: `RIENG` |
| Leo Dốc | `MO`, `MANG`, `TANG`, `CHONG`, `MOC`, `BUA` đầu file `leo_doc.gd` |
| Mở phó bản sớm hay muộn | `MO_TU`; phần thưởng `BAC` |
| Tên, tích, chiêu của boss | `may_chu/mo_dun/pho_ban.json`, rồi chạy `python3 cong_cu/gop_vung_du.py`. Đổi một chỗ, cả hai chế độ cùng đổi |
| Chuyện riêng dài hay ngắn | `SAN`, `DAU`, `DAN`, `MANH` trong `chuyen.gd` |
| Đồ Thần Thoại dễ hay khó rơi | `CO_DO`, `XUI_DO`, `CO_MANH` trong `kho.gd` |
| Đập đồ khó hay dễ | `CO_DAP`, `BUA_GIU`, `DAP_TT`, `DU_HONG` trong `kho.gd` |
| Ghép đá | `GHEP`, `CO_GHEP`, `GHEP_CHAC` trong `nang.gd` |

Đổi mấy dòng cuối thì chạy lại `cong_cu/kiem.sh kt` để xem mốc 70 giờ còn đúng không.

## 5. Quyết định tự chọn trong lúc làm, và vì sao

- **Kéo dài bằng chuyện mới, không bằng máu quái.** Đúng lựa chọn "chủ yếu thêm nội dung".
- **Hạ tỉ lệ rơi Thần Thoại** (0,8 / 1,5 / 3%, xui 80 lần thì chắc ra). Đập đồ khó hơn làm mốc 70 giờ dài ra, nhưng Mảnh Thần Thoại lại rút ngắn; hai số này cân lại cho khớp.
- **Đập hụt không bao giờ mất món.** Người chơi một mình mất đồ thì nản mà không có ai để hỏi xin.
- **Phó bản mượn bản đồ có sẵn.** Đỡ phải vẽ mười bản đồ mới. Cái giá: mặt đất trông quen. Vẽ riêng nằm trong kế hoạch (`40_ke_hoach_phat_trien.md`).
- **Phó bản vẫn dùng ba trợ thủ và cách đánh cũ**, không thêm nút mới.

## 6. Chưa chắc, cần người thật

1. Số giờ thật. Nhờ 5 người chơi hai giờ đầu, ghi giờ tới từng mốc, rồi sửa hệ số.
2. Hụt nhiều có nản không.
3. Chiêu báo đòn có nhìn rõ trên màn hình điện thoại nhỏ, ngoài nắng không.
4. Máy yếu: boss nhiều vòng đỏ cùng lúc chưa đo trên điện thoại.
5. Chuyện riêng trước giai đoạn 53 chưa được robot đo giờ, mới đo ở cuối game.
6. Robot đã đi trọn cốt truyện từ đầu trên bản có phó bản (chế độ Phiêu Lưu): tới giai đoạn 53, 158 trận, thua 4, không lỗi, khung hình giữa 2,6 ms. Lượt này **không** đo giờ chơi và không vào Leo Dốc.
7. Leo Dốc và nút Thử lại ngay chưa có người thật thử.

## 7. Kiểm lại

```bash
cong_cu/kiem.sh -j 3
```

| Bài | Xem gì |
|---|---|
| `pb` | luật phó bản, mở khóa, mạng, lưu, robot đi trọn phó bản đầu |
| `pbc` | 19 kiểu chiêu: đứng yên thì trúng, biết né thì thoát |
| `pbvs` | thua thì nói đúng tên đòn |
| `pbd0`…`pbd9` | ba boss của một phó bản. `pbd72`: chỉ con thứ ba của phó bản 8 |
| `pbleo` | Leo Dốc: mở khóa, từng lá bùa, mốc thưởng, hết mạng. `pbld0`…`pbld9`: robot leo tới đâu (chỉ đo) |
| `pbtl` | nút Thử lại ngay |
| `pbnhe` | đo khung hình khi bật Hình nhẹ (chỉ đo) |
| `cr`, `crtrum` | chuyện riêng |
| `kt` | mô phỏng 24 người tới đủ bộ. `ktpb`: thêm phó bản và Leo Dốc |
| `giaitri`, `phu` | trò ở phố chợ, thú, thuốc |
| `luu` | lưu, file hỏng, ổ đĩa không ghi được |

Ảnh: `cong_cu/chup.sh pbx` chụp bảng và đủ 30 boss.

**Kết quả lần chạy cuối:** 176/176 bài đạt (24/12/2026), chạy trên commit `79042ad`. Sau đó còn hai sửa nhỏ (báo khi mở phó bản, đồ rơi trong phó bản): đã chạy lại 13 bài liên quan và 8 bài online trên mã cuối, đều đạt; không chạy lại cả bộ.
