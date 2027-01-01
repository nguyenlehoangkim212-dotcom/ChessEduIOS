# Cờ Vua Trí Tuệ Lớp 6 (ChessEduIOS)

Ứng dụng cờ vua kết hợp ôn luyện **Toán & Tiếng Anh lớp 6 (chuẩn Chương trình GDPT 2018)** dành riêng cho **iOS (iPhone & iPad)**, phát triển bằng **SwiftUI** thuần 100% không phụ thuộc thư viện ngoài.

## Tính năng nổi bật

1. **8 Cấp độ Cờ Vua tự cài đặt (Từ Nhập môn đến Kỳ thủ GM)**
   - **Cấp 1 — Nhập môn (~600 Elo)** đến **Cấp 8 — Kỳ thủ / Đại kiện tướng (~2400 Elo)**.
   - Engine cờ vua chuẩn FIDE (nhập thành, bắt tốt qua đường, phong cấp, chiếu hết, hòa pat, lặp thế cờ 3 lần, luật 50 nước).
   - AI cờ vua sử dụng: Sách khai cuộc Đại kiện tướng (Sicilian, Ruy Lopez, Italian, Queen's Gambit, French, Caro-Kann), Iterative Deepening, Negamax Alpha-Beta Pruning, Quiescence Search, Transposition Table, Killer Moves, MVV-LVA, Late Move Reduction và đánh giá vị trí chuyên sâu (Piece-Square Tables, cặp Tượng, Tốt thông, Xe trên cột mở, lá chắn Tốt bảo vệ Vua).

2. **Trắc nghiệm Toán & Tiếng Anh lớp 6 trên mỗi nước đi**
   - **80 câu hỏi chuẩn GDPT 2018** kèm trích dẫn bài học và giải thích chi tiết:
     - **40 câu Toán lớp 6** (SGK *Kết nối tri thức với cuộc sống* — Chương 1 đến Chương 9).
     - **40 câu Tiếng Anh lớp 6** (SGK *Global Success* — Unit 1 đến Unit 12 & Phát âm).
   - Tùy chọn chế độ môn học (Xen kẽ Toán–Anh / Chỉ Toán / Chỉ Anh) và luật khi trả lời sai (Chế độ Học tập thử câu khác / Chế độ Thi đấu mất lượt).

3. **Tự động tăng độ khó & mở ván mới mỗi khi thắng**
   - Khi chiếu hết Máy, màn hình chúc mừng hiển thị thông tin thăng cấp (`Cấp X ➔ Cấp X+1`) cùng bộ đếm ngược **tự động khởi tạo ván mới ở cấp độ cao hơn**.

## Hướng dẫn cài đặt lên iPhone / iPad bằng Xcode

1. Sao chép thư mục `ChessEduIOS` sang máy Mac có cài **Xcode 15 trở lên**.
2. Mở file `ChessEduIOS.xcodeproj`.
3. Chọn Target **ChessEduIOS** → tab **Signing & Capabilities** → chọn Apple ID / Team của bạn.
4. Chọn iPhone Simulator hoặc cắm iPhone/iPad (iOS 16.0+) rồi nhấn **Run (⌘R)**.
