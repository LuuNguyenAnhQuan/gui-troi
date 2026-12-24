# Kinh nghiệm làm game 2D, rút ra cho *Gùi Trời*

**Em học từ đâu:** 14 lượt tìm kiếm trên các trang nước ngoài, đọc qua phần tóm lược của công cụ tìm kiếm. Em **không xem được video YouTube** và không mở được bài gốc (mạng của phiên này chặn). Mục "Áp dụng" là nhận định của em, không phải lời của nguồn.

## 1. Cảm giác chơi ("juice")
- Bài nói *Juice it or lose it* lấy một game phá gạch trơn rồi thêm hiệu ứng dần: luật không đổi mà cảm giác khác hẳn. **Âm thanh là thứ nâng cấp rẻ nhất**; rung màn hình mạnh nhưng phải dùng ít. [Nguồn](https://gdad.wiki/wiki/sources/source-juice-it-or-lose-it)
- *The Art of Screenshake* (Vlambeer) kể khoảng 30 mẹo nhỏ: chớp sáng, khựng hình khi trúng đòn, giật camera. [Nguồn](https://egmatic.com/blog/how-to-make-your-game-feel-good)

**Áp dụng:** bản thử chưa có gì trong số này. Thêm theo thứ tự: tiếng khi chém trúng → số sát thương nảy lên → khựng hình rất ngắn → địch chớp trắng → rung nhẹ, chỉ khi ra nhát kết hoặc chiêu lớn. Có nút tắt rung.

## 2. Đánh quái
Game làm theo dạng **đánh quái thời gian thực**, không theo lượt. Xem file `10_danh_quai_thoi_gian_thuc.md`.

## 3. Rất nhiều nhân vật
- *Suikoden* có 108 người: một phần tự vào theo truyện, một phần phải tìm. Càng đông người thì **lâu đài càng lớn**. [Nguồn](https://gensopedia.org/w/Recruitment_guide_(Suikoden))
- Có người chỉ thu phục được trong khoảng rất ngắn, dễ lỡ. [Nguồn](https://gamefaqs.gamespot.com/ps/198843-suikoden/faqs/80674/missable-stars-of-destiny)
- *Eiyuden Chronicle*: làm cho người chơi luôn tìm được ai đó hợp với mình; người viết giao trước tuổi, vũ khí, màu tóc rồi họa sĩ vẽ nhiều bản. [Nguồn](https://www.gamespot.com/articles/eiyuden-chronicle-devs-open-up-about-murayamas-passing-and-going-beyond-a-suikoden-successor/1100-6522996/)

**Áp dụng:**
- Làm cho **Đỉnh Mù lớn dần** theo số người: Thần Nông mở vườn thuốc, Luy Tổ mở khung dệt, Táo Quân mở bếp. Người ít ra trận vẫn có ích.
- **Không ai bị lỡ vĩnh viễn**, vì kết A đòi đủ 100 truyện.
- Bảng nhân vật cần thêm cột ngoại hình: tuổi, dáng, màu chính, đồ cầm tay.

## 4. Pixel art
- Khóa một bảng màu nhỏ (16–32 màu) cho cả game. [Nguồn](https://spritepilot.com/blog/pixel-art-color-palettes)
- Bóng tối ngả xanh hoặc tím, chỗ sáng ngả vàng, thay vì chỉ pha thêm đen trắng. [Nguồn](https://pikanim.com/learn/pixel-art-color-palette-guide)
- Đi bộ 4 khung là đủ cho phần lớn game: chạm, hạ, lướt, nâng. [Nguồn](https://pixelfork.ai/blog/posts/pixel-art-for-games)
- Không trộn cỡ điểm ảnh trong cùng một cảnh.
- Người dạy đáng theo: [saint11](https://saint11.art/) (họa sĩ *Celeste*, hơn 70 bài miễn phí) và loạt *Pixel Art Class* của AdamCYounis trên YouTube.

**Áp dụng:** vẽ xong Khôi, bà Lả, Cóc và một ô đất cho thật ưng rồi mới vẽ người thứ tư. Nhân vật phải nhận ra được khi chỉ nhìn bóng đen.

## 5. Godot
- Lọc ảnh mặc định là Linear nên hình bị nhòe: đổi thành **Nearest**. [Nguồn](https://www.gdquest.com/library/pixel_art_setup_godot4/)
- Phóng màn hình theo số nguyên (có từ Godot 4.2); tránh phóng 1,5 lần. [Nguồn](https://pixel-deck.com/guides/godot-4-pixel-art-settings-fix-blur-jitter-tile-seams-91b73f3e)

**Áp dụng:** bật hai thiết lập này trước khi đưa hình thật vào. Phóng số nguyên có thể để viền đen trên một số điện thoại, phải thử trên máy thật.

## 6. Điện thoại
- Vùng chạm tối thiểu khoảng **48 dp**, cách nhau khoảng 8 dp; nút chính nên to hơn. [Nguồn](https://playkovo.com/developers/blog/mobile-web-touch-controls-html5-games)
- Cầm ngang thì hai ngón cái ở hai góc dưới: đặt nút ở đó, phía trên chỉ để đọc. Cần ảo nên hiện ở chỗ ngón chạm xuống. [Nguồn](https://egmatic.com/blog/mobile-game-touch-controls-design-for-thumbs)
- Bỏ qua 10–18% đầu của cần ảo để nhân vật không tự trôi. [Nguồn](https://simplified.media/guides/mobile-touch-controls)

**Áp dụng:** nút trận trong bản thử cao 24 đơn vị trên màn 270. Trên điện thoại cầm ngang cao khoảng 360 dp thì chỉ được **khoảng 32 dp, quá nhỏ**. Phải cao ít nhất 36, và nút Gùi nên dời khỏi góc trên.

## 7. Thoại và bản đồ
- Giọng mỗi người theo gốc gác của họ; viết xong thì cắt bớt; người phụ nói ngắn. [Nguồn](https://www.rpgwizard.org/how-to-write-compelling-npc-dialogue-tips-and-techniques/)
- Đặt mốc dễ nhớ để người chơi tự định hướng. [Nguồn](https://www.worldofleveldesign.com/categories/level_design_tutorials/how-to-plan-level-designs-game-environments-workflow.php)
- Đường mòn sáng màu trên nền tự nói rằng "lối này nhiều người đi". [Nguồn](https://www.abratabia.com/game-narrative/environmental-storytelling.php)

**Áp dụng:** che tên người nói đi, đọc lại; không đoán ra ai thì viết lại. Hai bản đồ của bản thử còn trống: thêm lối mòn từ nhà ra suối và một cây to làm mốc.

## 8. Làm một mình mà không bỏ cuộc
- Phình việc là lỗi hay gặp nhất; có người khuyên **nhân ba** thời gian dự tính mà chính họ vẫn dính. [Tìm trong nhóm bài tổng kết này](https://www.gamedeveloper.com/business/the-last-humble-bee-postmortem-staying-sane-in-solo-development)
- Game của Mark Brown (GMTK) công bố cuối 2021, ra tháng 11/2024, lâu hơn dự kiến. Ông cho người khác chơi thử liên tục và gần như phần nào cũng nhờ đó mà tốt lên. [Nguồn](https://gmtk.substack.com/p/i-made-a-game-about-magnets)
- Bản mẫu là để **trả lời một câu hỏi**. [Nguồn](https://gmtk.substack.com/p/whats-the-point-of-prototyping)
- Tác giả *Stardew Valley* làm khoảng 4,5 năm, có lúc chừng 70 giờ mỗi tuần, và từng hỏng máy khi **chưa sao lưu gì**. [Nguồn](https://www.gamedeveloper.com/production/how-i-stardew-valley-i-creator-eric-barone-coped-with-a-four-year-dev-cycle)

**Áp dụng:** một người mất 4,5 năm làm gần như toàn thời gian cho *Stardew Valley*. *Gùi Trời* 119 nhân vật mà ước 5–7 năm với 15 giờ mỗi tuần là **còn lạc quan**. Chốt bản đầu 8 nhân vật, cho người thật chơi, rồi mới tính tiếp. Đưa dự án vào Git ngay.

## 9. Thứ tự làm
Xem mục 8 của file `10_danh_quai_thoi_gian_thuc.md`. Trước hết là sao lưu dự án bằng Git.
