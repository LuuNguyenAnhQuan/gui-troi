# Vùng Dữ, phó bản, thế lực, bảng xếp hạng (online)

**Tình trạng.** Chạy được trọn vòng trên máy chủ thử đặt trong máy làm việc: vào map, đánh, nhặt, về phố, PK, thế lực, bảng xếp hạng, 10 phó bản với 30 boss. **Chưa thuê máy chủ, chưa có người thật chơi, chưa thử điện thoại hay 4G.** Độ khó của boss mới chỉ được đo bằng máy đánh thử.

**Phó bản nay có cả bản chơi một mình** (Menu → Phó bản), cùng 30 boss này: xem `38_ban_giao_offline.md`.

Vào từ phố chung online, nút **Vùng Dữ**. Hành trang ở đây riêng, máy chủ giữ hết, không dính tới đồ trong cốt truyện.

## Map

| Loại | PK | Chết |
|---|---|---|
| 4 map thường | không | không mất gì |
| Map farm đặc biệt (Trang Họ Vương) | có | mất 10% số đang mang, rơi 1 món |
| 2 map boss (Núi Lao, Núi Bất Chu) | có | mất 15–25% số đang mang, rơi 1–2 món |
| 10 phó bản | không | mất một mạng, không mất đồ |

Mọi số nằm trong một bảng `VD` ở đầu phần Vùng Dữ của `may_chu/mo_dun/index.js`.

## Boss chia bậc

Học từ Hero's Land cách mỗi con boss giữ một góc map, có giờ hồi riêng, và một con lớn cả vùng cùng chờ. Phần làm khác đi là chia theo công và Gùi Báu.

| Bậc | Ở đâu | Giờ ra | Chia đồ |
|---|---|---|---|
| Đầu đàn | map thường, map farm | 75 giây | ai góp công cũng có phần |
| Chúa hang (3 hang mỗi map) | map boss | 150 giây | nửa chia theo công, nửa rơi xuống đất |
| Phạm Nhan | Núi Bất Chu, kênh 1 | phút 00 và 30, báo trước 5 phút | theo công, có thêm Gùi Báu |

**Gùi Báu:** ai nhặt thì gánh trên lưng, chạy chậm còn 0,8 lần, cả vùng thấy mũi tên chỉ tới. Về tới cổng mới mở được. Ngã hay rớt mạng thì gùi rơi lại.

## Phó bản

- 1 tới 4 người, có mã phòng bốn chữ. Ba chặng, mỗi chặng dọn quái rồi gặp boss. 15 phút, 3 mạng, qua chặng được thêm 1.
- Rương đầy ở lần hạ đầu tiên trong ngày của từng boss, các lần sau một nửa cơ hội.
- Đánh quá 240 giây thì boss nổi khùng. Máu boss tăng theo số người.
- Máy đánh thử, tránh được 85% đòn, một mình: hạ được 30/30 boss khi không tính chết, đủ 103 chiêu đều đã ra. Tránh 80%: qua được 26/30. Mấy con cuối cố ý cần rủ thêm người.

### 1. Rừng Mất Ngủ (cấp 6, map `rung`)

| Boss | Tích | Luật riêng | Chiêu |
|---|---|---|---|
| Gấu Mất Ngủ | Có người lấy cắp giấc ngủ đông, gấu thức ba mùa liền. | Giáp dày. Chờ nó ra chiêu xong, lúc hở hãy đánh. | Giậm Đất, Tát Trái, Húc Mù |
| Cọp Vằn Thứ Mười | Cọp có chín vằn. Vằn thứ mười là vết dây trói năm xưa. | Càng mất máu càng hung. | Vồ, Rình Sau Lưng, Vuốt Vằn |
| Ông Ba Mươi | Tên kiêng của chúa rừng. Ma trành đi trước dẫn đường cho ông. | Có đàn đi cùng thì khó đau. Dọn đàn trước. | Gọi Ma Trành, Chúa Rừng Vồ Mồi, Tiếng Gầm Ba Mươi, Cào |

### 2. Làng Đêm Không Trống (cấp 11, map `lang`)

| Boss | Tích | Luật riêng | Chiêu |
|---|---|---|---|
| Tướng Giặc Ân | Roi sắt gãy rồi, tướng giặc vẫn chưa tin mình đã thua một đứa trẻ. | Có khiên. Phá khiên trước khi nó nổ. | Mưa Giáo, Dựng Khiên, Thúc Ngựa Sắt |
| Linh Miêu | Mèo đen nhảy qua chín nóc nhà, nóc thứ mười có người chết. | Hay lách đòn. Đánh lúc nó đang ra chiêu. | Nhảy Qua Nóc, Bóng Mèo Đen, Chín Vuốt |
| Quỷ Nhập Tràng | Mèo đen nhảy qua quan tài thì xác bật dậy, cứ thế nhảy mà đuổi người. | Ngã rồi còn dậy một lần. | Nhảy Hòm, Tay Lạnh, Khói Hòm, Gọi Linh Miêu |

### 3. Đầm Kéo Chân (cấp 15, map `dam`)

| Boss | Tích | Luật riêng | Chiêu |
|---|---|---|---|
| Thuồng Luồng Mẹ | Đi tìm đàn con lạc, gặp ai cũng tưởng kẻ bắt con mình. | Có đàn đi cùng thì khó đau. Dọn đàn trước. | Nước Xoáy, Gọi Con, Phun Nước |
| Ma Da | Kéo chân kẻ xuống nước để có người thế chỗ mình. | Đánh trúng ai là hút máu người đó. | Kéo Chân, Tóc Dưới Nước, Lặn |
| Sấu Năm Chèo | Con sấu năm chân ở sông Vàm Nao, lưng còn cắm mũi lao. | Giáp dày. Chờ nó ra chiêu xong, lúc hở hãy đánh. | Táp, Quật Năm Chèo, Sóng Đuôi, Xoáy Vàm Nao |

### 4. Thành Ốc Bỏ Hoang (cấp 19, map `loa`)

| Boss | Tích | Luật riêng | Chiêu |
|---|---|---|---|
| Bóng Lý Ông Trọng | Pho tượng đồng biết cử động, quên mất ai là giặc. | Giáp dày. Chờ nó ra chiêu xong, lúc hở hãy đánh. | Bước Khổng Lồ, Gươm Đồng, Chuông Tư Mã |
| Bóng An Dương Vương | Còn đứng trên thành, hỏi mãi: nỏ của ta đâu? | Càng mất máu càng hung. | Nỏ Liên Châu, Vạn Tiễn, Lui Về Loa Thành |
| Bạch Kê Tinh | Gà trắng nghìn tuổi, đêm nào cũng phá cho thành đổ. | Không bị đánh thì tự lành. | Tiếng Gáy Đổ Thành, Lông Trắng, Cựa Sắt, Ấp Trứng Đá |

### 5. Hang Chằn (cấp 23, map `hang`)

| Boss | Tích | Luật riêng | Chiêu |
|---|---|---|---|
| Lý Thông | Miệng gọi em, tay lăn đá lấp cửa hang. | Hay lách đòn. Đánh lúc nó đang ra chiêu. | Đổi Trắng Thay Đen, Lăn Đá Lấp Hang, Lời Ngọt |
| Đại Bàng Tinh | Quắp công chúa bay về hang, cánh còn vết tên của Thạch Sanh. | Bay cao khó trúng. Ra chiêu xong nó đậu xuống. | Bổ Nhào, Lông Thép, Vỗ Cánh |
| Chằn Tinh | Mỗi năm đòi một mạng người. Năm nay miếu có người gác khác. | Mất máu thì tách bóng. | Quật Đuôi, Phun Độc, Tàng Hình, Biến Hóa |

### 6. Rừng Cồng Câm (cấp 27, map `muong`)

| Boss | Tích | Luật riêng | Chiêu |
|---|---|---|---|
| Bóng Đăm Săn | Vẫn đi bắt Nữ Thần Mặt Trời, đất nhão tới đầu gối vẫn đi. | Càng mất máu càng hung. | Múa Khiên, Phi Ngựa, Lưỡi Đao Tù Trưởng |
| Ông Ba Bị | Ba bị, chín quai, mười hai con mắt, hay bắt trẻ con. | Trúng đòn là bị nó lấy mất cơm. | Mở Miệng Bị, Vung Bị, Đổ Bị, Mười Hai Con Mắt |
| Mộc Tinh | Cây chiên đàn khô héo thành Xương Cuồng, đòi tế người đêm ba mươi. | Mọc rễ một chỗ, đứng xa cũng bị vươn tới. | Rễ Trồi, Dây Quấn, Lá Độc, Hút Nhựa Đất |

### 7. Núi Lửa Mười Mặt Trời (cấp 31, map `congmay`)

| Boss | Tích | Luật riêng | Chiêu |
|---|---|---|---|
| Quạ Vàng Thứ Mười | Chín anh đã rơi. Con út trốn trong mây, giận tới giờ. | Bay cao khó trúng. Ra chiêu xong nó đậu xuống. | Rơi Lửa, Tia Nắng, Mặt Trời Mọc |
| Bóng Hình Thiên | Mất đầu, lấy ngực làm mặt, vẫn múa rìu với trời. | Ngã rồi còn dậy một lần. | Rìu Không Đầu, Khiên Đập Đất, Hét Bằng Rốn |
| Hạn Thần | Đi tới đâu ruộng nứt tới đó. Cóc kiện trời cũng vì nó. | Đứng sát là bỏng. | Đất Nứt, Ruộng Cháy, Gió Lào, Ba Năm Không Mưa |

### 8. Biển Không Bờ (cấp 35, map `bienbac`)

| Boss | Tích | Luật riêng | Chiêu |
|---|---|---|---|
| Ngư Tinh | Cá thành tinh, mình dài, nhiều chân như rết, nuốt cả thuyền. | Mất máu thì tách bóng. | Lao Thuyền, Há Miệng, Phun Xương |
| Quỷ Biển Mũi Đỏ | Quỷ phá bến Sầm Sơn, bị thần Độc Cước xẻ mình ra mà chặn. | Đánh trúng ai là hút máu người đó. | Đinh Ba, Giẫm Bến, Sóng Thần |
| Cộng Công Cuồng | Húc đổ núi Bất Chu, trời nghiêng về tây bắc. | Đứng sát là bỏng. | Húc Núi, Nước Dâng, Trời Nghiêng, Sóng Con |

### 9. Chùa Người Giấy (cấp 39, map `chuadem`)

| Boss | Tích | Luật riêng | Chiêu |
|---|---|---|---|
| Họa Bì | Cởi da ra vẽ lại lông mày, sáng mai lại làm mỹ nhân. | Lúc sáng đỏ thì đánh vào bị dội lại. | Khoác Tấm Da, Thay Mặt, Nét Bút |
| Pháp Hải | Bát vàng úp xuống thì dễ, lật lên thì ông chưa học. | Có khiên. Phá khiên trước khi nó nổ. | Bát Vàng Úp, Thiền Trượng, Kinh Kim Cang, Chuông Kim Sơn |
| Hồ Tinh | Cáo chín đuôi, mặc áo người trắng, hát lẫn giữa đám đông. | Lúc sáng đỏ thì đánh vào bị dội lại. | Chín Bóng, Chín Đuôi Lửa, Hồ Hỏa, Lẫn Vào Đám Đông |

### 10. Cổng Trời Nứt (cấp 45, map `nuida`)

| Boss | Tích | Luật riêng | Chiêu |
|---|---|---|---|
| Bóng Ngộ Không | Năm trăm năm dưới núi, cái bóng ra trước cái thân. | Hay lách đòn. Đánh lúc nó đang ra chiêu. | Nhổ Lông, Cân Đẩu Vân, Gậy Như Ý |
| Thiên Lôi | Có lần trượt mồng tơi nhà Cường Bạo mà rơi cả lưỡi tầm sét. | Càng mất máu càng hung. | Sét Đánh, Lưỡi Tầm Sét, Trống Trời, Bay Xuống |
| Quỷ Chúa | Quỷ chiếm hết đất, chỉ chừa cho người bóng cái áo trên cây nêu. | Chỗ trốn mỗi lần một ít đi. | Chỉ Còn Bóng Nêu, Quân Quỷ, Đất Của Ta, Lửa Địa Phủ |

## Thêm hoặc sửa boss

1. Sửa `may_chu/mo_dun/pho_ban.json`: tên, hình, cỡ, hệ, luật, chiêu. Chiêu có sẵn trong bảng `CHIEU` của `index.js` (19 kiểu), luật trong `LUAT_LOI` (15 kiểu).
2. Chạy `python3 cong_cu/gop_vung_du.py`: ghi vào `index.js`, vào `game_hd/pho_ban_so.gd` (bản một mình) và tự chọn chỗ thoáng trên map cho boss đứng.
3. Chạy `node may_chu/thu/thu_boss.mjs 3 85`: máy đánh hết 30 boss, báo con nào quá khó hay chiêu nào không ra.
4. Mở máy chủ thử, chạy bài `mangJ` có hình để xem từng con.

Máy chủ chỉ gửi hình của đòn và giờ nổ. Màu, hạt bay, khiên, rung màn hình do `game_hd/mang_vd_hieu.gd` vẽ.

## Kiểm

| Bài | Xem gì |
|---|---|
| `thu_boss.mjs` | 30 boss, chiêu, luật, không cần máy chủ |
| `thu_choi_chung.mjs <việc>` | robot chơi chung như người: `xahoi` (phố, chat, kết bạn, thế lực), `cay`, `pho [số] [người] [đồ]` (phá trọn phó bản), `rot` (rớt mạng, phòng đầy, mã sai), `mang`, `quaylai` (hết mạng rồi vào lại), `pk`, `thegioi [le/to]`, `to` và `tovang` (tổ đội), `tim` (tìm bạn đánh), `viec` (việc hôm nay), `may` (trợ thủ máy). Lớp robot ở `robot.mjs` |
| `cong_cu/kiem_chung.sh` | hai máy game thật kết bạn, đi phó bản, rớt mạng giữa trận (mangL, mangM); lập tổ đội, vào cùng một nút, ra map PK (mangP, mangQ); hai người lạ tìm bạn đánh (mangR, mangS); một người làm nhiệm vụ khi online (mangN) |
| `thu_vd.mjs`, `thu_vd2.mjs` | luật PK, rơi đồ, đập đồ; 20 người một kênh |
| `thu_tl.mjs` | thế lực, bảng xếp hạng |
| `mangJ` trong game | bảng, đập đồ, lập phòng, hạ boss đầu, ảnh 30 boss. Cần `THU=1` và `THU_KHOA` là khoá http của máy chủ thử |

## Giới hạn
- Không làm chợ mua bán giữa người chơi: vật phẩm đổi được giữa người chơi dễ vướng quy định về trò chơi trên mạng ở Việt Nam. Hỏi người rành luật trước khi làm.
- Máy chủ thật **không** được đặt `THU=1`.

## Sửa sau lần robot chơi chung (25/12/2026)

- Mạng, cơm và máu nhớ theo phòng: rời phòng rồi gõ lại mã không được phát mạng mới. Hết mạng thì đợi bạn trong phòng qua chặng, lúc đó vào lại được với một mạng.
- Máu boss phó bản đổi theo số người đang có trong phòng, giữ nguyên phần trăm (sự kiện `mm`).
- Bảng xếp hạng bật `enableRanks`: trước đó hạng của chính mình luôn là 0. Máy chủ lập từ trước thì phải mở lại hai lần mới đủ hạng cho người ngoài top 50.
- `vdNhip` có lớp bắt lỗi: lỗi lẻ thì bỏ qua một nhịp, lỗi liền 20 nhịp thì đưa mọi người về phố kèm đồ. Trước đó một lỗi là trận đóng ngang.

## Tổ đội (25/12/2026)

- **Mời:** chạm vào người trong phố, hoặc Trò chuyện, mục Bạn bè hay Tổ đội. Lời mời sống hai phút; người được mời thấy thẻ có nút Vào tổ và Thôi. Người lập tổ là tổ trưởng, chỉ tổ trưởng mới trao chức và mời ra được.
- **Vào cùng:** một người vào phó bản hay một vùng thì cả tổ thấy thẻ có nút Vào cùng, bấm là tới đúng phòng, đúng kênh. Bấm Lập phòng ở phó bản mà tổ đang có phòng thì cũng về phòng đó. Mã phòng bốn chữ vẫn dùng được cho người ngoài tổ.
- **Trong trận:** tên, vòng chân và mũi tên đồng đội màu xanh nước; thanh máu từng người nằm bên trái. Ở phó bản, ai trong phòng cũng là đồng đội.
- **Map PK:** cùng tổ thì không đánh trúng nhau. Hai tổ khác nhau vẫn đánh nhau: đi săn boss thế giới đông hơn bốn người thì nên cùng một thế lực.
- **Phe chốt lúc vào trận.** Đang ở Vùng Dữ thì không vào, không rời tổ được, để không ai đổi phe giữa lúc đánh. Bị mời ra giữa trận thì hết trận mới thôi là đồng đội.
- **Vắng mặt:** tổ trưởng vắng hơn một phút thì chức sang người đang chơi; vắng hơn mười phút thì tự ra khỏi tổ.
- **Mã nguồn:** `game_hd/mang_to.gd`; `may_chu/mo_dun/index.js`, mục "to doi" (rpc `to`, thông báo 120 đến 124). Tổ lưu ở kho `to` của máy chủ, máy chủ mở lại vẫn còn.

## Tìm bạn đánh (25/12/2026)

- Nút **Tìm bạn** ở từng phó bản. Trong lúc đợi vẫn đi lại, mua bán, trò chuyện được; ghép xong thì tự vào phòng. Đang đánh dở trong truyện thì đợi tối đa 45 giây.
- Đủ bốn người thì đi ngay. Chưa đủ thì đợi 30 giây kể từ người đầu tiên rồi đi, thiếu người có trợ thủ máy vào thay. Không muốn đợi thì bấm **Đi trước**: người tìm sau được đưa vào cùng phòng, miễn phòng còn ở chặng đầu và còn chỗ.
- Một người trong tổ bấm là giữ chỗ cho cả tổ (những ai đang chơi và chưa ở Vùng Dữ); cả tổ được gọi bằng thẻ Vào cùng.
- Danh sách phó bản ghi chỗ nào đang có người tìm.
- Chưa xét chênh lệch cấp và đồ.
- **Mã nguồn:** `mang_to.gd`, phần "tim ban danh"; `index.js`, rpc `tim`. Mỗi phó bản một hàng chờ trong kho `to`, khóa `tim:<số vùng>`; máy khách hỏi lại 2,5 giây một lần, im 9 giây thì ra khỏi hàng.

## Việc hôm nay, đi hai người, bảng tổng kết (25/12/2026)

- **Việc hôm nay:** ba việc mỗi ngày, cả máy chủ giống nhau, một việc luôn cần đi cùng người khác. Đổi lúc nửa đêm giờ Việt Nam. Xong là tự nhận thưởng: mỗi việc 100 + 12 × cấp xu và 12% kinh nghiệm của cấp hiện tại; đủ ba việc thêm một món đồ vào kho (kho đầy thì đổi ra xu). Không có chuỗi điểm danh, bỏ ngày nào cũng không mất gì.
- Đồng đội đứng gần (400 điểm) lúc quái ngã cũng được tính. Boss thì phải góp công.
- **Máu boss phó bản theo số người:** 1 người × 1; 2 người × 1,55 (trước là 1,75); 3 người × 2,4 (trước 2,5); 4 người × 3,25 (như cũ). Mô phỏng 30 boss với người chơi khéo 85%: đi 2, 3, 4 người đều hạ đủ 30; đi một mình hạ 28.
- **Bảng tổng kết** sau mỗi chuyến: xu, kinh nghiệm, số quái, thời gian, phần sức từng người trong phó bản, tiến độ ba việc.
- **Mã nguồn:** `index.js`, phần "viec trong ngay" và `PB_MAU`; `mang_vd.gd`, `_ve_viec`, `_ket`. Bài thử `thu_viec.mjs` chạy trong bộ nhớ, không cần Nakama.
- **Khi thử:** đừng chạy `tim` cùng lúc với mangR, mangS trên chung một kho dữ liệu, kể cả khác máy chủ: chúng dùng chung hàng chờ nên bị ghép lẫn.

## Trợ thủ máy (25/12/2026)

- Chỉ có ở phòng do **Tìm bạn** ghép. Phòng tự lập thì không có.
- Phòng chưa đủ ba người thì sau 8 giây Tễu, Cuội vào cho đủ ba. Người thật tới thì trợ thủ nhường chỗ; người thật rời đi thì trợ thủ vào thay. Trợ thủ hết ba mạng thì không vào lại nữa.
- Trợ thủ đi theo người gần nhất, không tự khai chiến, né được 70% đòn báo trước, sức đánh bằng 60% một người mặc đồ thấp hơn một bậc. Mỗi trợ thủ làm máu boss tăng thêm 0,3 phần (một người một phần).
- Không nhận thưởng, không tính là đồng đội trong Việc hôm nay. Quái trợ thủ hạ thì xu và đồ rơi ra ai nhặt cũng được.
- **Mô phỏng 10 phó bản, đi một mình:** người né được 85% đòn thắng 8 khi không có trợ thủ, 9 khi có; người né được 60% thắng 5 khi không có, 8 khi có. Người chơi góp chừng nửa sức. Mỗi trường hợp mới chạy một lượt nên số chỉ để tham khảo.
- **Mã nguồn:** `index.js`, `MAY` và các hàm `vdMay...`. Mô phỏng: `node thu_boss.mjs 1 60 may`.
