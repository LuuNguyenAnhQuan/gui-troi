# Bản đồ mới và cấp độ

## Bản đồ (phím M)
- Một tờ lớn vẽ đủ 37 vùng, kéo bằng tay để xem. Vùng chưa tới bị mây che.
- Chạm một vùng: bảng bên phải cho biết cấp quái, loại quái, bí mật còn sót, cách bao xa, và hai nút Tự chạy tới, Đi nhanh.
- Ghim xanh là mình, ghim đỏ là nơi nhiệm vụ cần tới. Đường đỏ là lối sẽ đi. Hình nhỏ góc trái: chạm để nhảy tới chỗ khác.
- Hình do `ve_hinh/ve_bando.py` vẽ; vị trí vùng, đường nối cũng khai ở đó, game đọc từ `hinh.json`.

## Cấp độ (phím P, hoặc chạm vào khung mặt)
- Cấp 1 tới 60. Kinh nghiệm từ hạ quái, thắng boss, làm nhiệm vụ, việc săn đồ, tìm bí mật.
- Quái kém mình quá 5 cấp cho ít kinh nghiệm dần (thấp nhất còn một phần mười).
- Mỗi cấp: +1 máu, +0,3% sát thương, 1 điểm tiềm năng. Bốn dòng: Sức đánh +0,5%, Sức bền +2 máu, Khéo tay +0,3%, Hơi dài +0,4%; mỗi dòng tối đa 30 điểm.
- Máy tự chia đều điểm; tắt đi để tự chia. Chia lại không mất gì khi dưới cấp 10, sau đó tốn 20 xu mỗi cấp.
- Cứ 5 cấp có quà: 40 xu nhân với số cấp và một viên đá.
- Quái cũng có cấp và mạnh theo đúng phần người chơi được cộng, nên đánh vừa cấp thì độ khó như cũ. Hơn cấp thì dễ, kém cấp thì khó.
- "Sức mạnh" vẫn chỉ tính đồ, võ và bạn, nên mốc sức mạnh của các boss không đổi.
- File lưu cũ được bù cấp theo đoạn truyện đã đi tới (không kèm quà mốc).

## Chuẩn bị cho online
File lưu chỉ giữ tổng kinh nghiệm, cấp luôn tính lại từ đó. Lộ trình: `32_lo_trinh_online.md`.
