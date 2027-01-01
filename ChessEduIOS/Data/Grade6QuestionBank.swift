import Foundation

/// Ngân hàng 80 câu hỏi trắc nghiệm chuẩn Chương trình GDPT 2018:
/// - Toán lớp 6: SGK Kết nối tri thức với cuộc sống (NXB Giáo dục Việt Nam)
/// - Tiếng Anh lớp 6: SGK Global Success (NXB Giáo dục Việt Nam)
enum Grade6QuestionBank {

    // MARK: - 40 Câu Hỏi Toán Lớp 6 (GDPT 2018 - Kết nối tri thức)

    static let mathQuestions: [QuizQuestion] = [
        // Chương 1: Tập hợp các số tự nhiên
        QuizQuestion(
            id: "M01",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 1 (Bài 1)",
            topic: "Tập hợp",
            prompt: "Cho tập hợp A = {x ∈ ℕ | 3 < x ≤ 7}. Cách viết tập hợp A bằng cách liệt kê các phần tử là:",
            options: ["A = {3; 4; 5; 6; 7}", "A = {4; 5; 6; 7}", "A = {4; 5; 6}", "A = {3; 4; 5; 6}"],
            correctIndex: 1,
            explanation: "Các số tự nhiên x thỏa mãn 3 < x ≤ 7 là 4, 5, 6, 7. Vậy A = {4; 5; 6; 7}."
        ),
        QuizQuestion(
            id: "M02",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 1 (Bài 2)",
            topic: "Số La Mã",
            prompt: "Số 29 được viết trong hệ La Mã là:",
            options: ["XXIX", "IXXX", "XXVIIII", "XIX"],
            correctIndex: 0,
            explanation: "29 = 20 + 9. Trong hệ La Mã, 20 là XX và 9 là IX, nên 29 viết là XXIX."
        ),
        QuizQuestion(
            id: "M03",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 1 (Bài 6)",
            topic: "Lũy thừa với số mũ tự nhiên",
            prompt: "Kết quả của phép tính 2³ · 2² dưới dạng một lũy thừa là:",
            options: ["2⁶", "4⁵", "2⁵", "2¹"],
            correctIndex: 2,
            explanation: "Khi nhân hai lũy thừa cùng cơ số, ta giữ nguyên cơ số và cộng các số mũ: 2³ · 2² = 2^(3+2) = 2⁵."
        ),
        QuizQuestion(
            id: "M04",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 1 (Bài 6)",
            topic: "Lũy thừa với số mũ tự nhiên",
            prompt: "Giá trị của biểu thức 5³ : 5 + 3² là:",
            options: ["34", "31", "16", "134"],
            correctIndex: 0,
            explanation: "5³ : 5 = 5² = 25; 3² = 9. Vậy 25 + 9 = 34."
        ),
        QuizQuestion(
            id: "M05",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 1 (Bài 7)",
            topic: "Thứ tự thực hiện phép tính",
            prompt: "Giá trị của biểu thức 100 - [60 - (9 - 2)²] là:",
            options: ["11", "89", "49", "51"],
            correctIndex: 1,
            explanation: "(9 - 2)² = 7² = 49; 60 - 49 = 11; 100 - 11 = 89."
        ),
        QuizQuestion(
            id: "M06",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 1 (Bài 7)",
            topic: "Tìm x với số tự nhiên",
            prompt: "Tìm số tự nhiên x biết: 2 · (x - 5) = 18",
            options: ["x = 14", "x = 4", "x = 11", "x = 13"],
            correctIndex: 0,
            explanation: "x - 5 = 18 : 2 = 9 ⇒ x = 9 + 5 = 14."
        ),

        // Chương 2: Tính chia hết trong tập hợp số tự nhiên
        QuizQuestion(
            id: "M07",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 2 (Bài 9)",
            topic: "Dấu hiệu chia hết",
            prompt: "Trong các số sau, số nào chia hết cho cả 2, 3, 5 và 9?",
            options: ["1 230", "2 340", "4 515", "3 620"],
            correctIndex: 1,
            explanation: "2 340 có chữ số tận cùng là 0 (chia hết cho 2 và 5) và tổng các chữ số 2+3+4+0 = 9 (chia hết cho 3 và 9)."
        ),
        QuizQuestion(
            id: "M08",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 2 (Bài 10)",
            topic: "Số nguyên tố",
            prompt: "Khẳng định nào sau đây là ĐÚNG về số nguyên tố?",
            options: [
                "Mọi số nguyên tố đều là số lẻ",
                "Số 1 là số nguyên tố nhỏ nhất",
                "Số 2 là số nguyên tố chẵn duy nhất",
                "Số 9 là một số nguyên tố"
            ],
            correctIndex: 2,
            explanation: "Số 2 chỉ có hai ước là 1 và 2 nên là số nguyên tố, đồng thời là số nguyên tố chẵn duy nhất."
        ),
        QuizQuestion(
            id: "M09",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 2 (Bài 10)",
            topic: "Phân tích ra thừa số nguyên tố",
            prompt: "Phân tích số 60 ra thừa số nguyên tố ta được:",
            options: ["2² · 15", "2² · 3 · 5", "2 · 3² · 5", "4 · 3 · 5"],
            correctIndex: 1,
            explanation: "60 = 4 · 15 = 2² · 3 · 5 (tất cả thừa số 2, 3, 5 đều là số nguyên tố)."
        ),
        QuizQuestion(
            id: "M10",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 2 (Bài 11)",
            topic: "Ước chung lớn nhất (ƯCLN)",
            prompt: "ƯCLN(24, 36) bằng bao nhiêu?",
            options: ["6", "8", "12", "18"],
            correctIndex: 2,
            explanation: "24 = 2³ · 3 và 36 = 2² · 3². Vậy ƯCLN(24, 36) = 2² · 3 = 12."
        ),
        QuizQuestion(
            id: "M11",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 2 (Bài 12)",
            topic: "Bội chung nhỏ nhất (BCNN)",
            prompt: "BCNN(12, 18) bằng bao nhiêu?",
            options: ["6", "36", "54", "72"],
            correctIndex: 1,
            explanation: "12 = 2² · 3 và 18 = 2 · 3². Vậy BCNN(12, 18) = 2² · 3² = 36."
        ),
        QuizQuestion(
            id: "M12",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 2 (Bài 11)",
            topic: "Hai số nguyên tố cùng nhau",
            prompt: "Cặp số nào sau đây là hai số nguyên tố cùng nhau?",
            options: ["8 và 15", "12 và 18", "14 và 21", "9 và 15"],
            correctIndex: 0,
            explanation: "8 = 2³ và 15 = 3 · 5 không có ước nguyên tố chung nào nên ƯCLN(8, 15) = 1."
        ),

        // Chương 3: Số nguyên
        QuizQuestion(
            id: "M13",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 3 (Bài 13)",
            topic: "Tập hợp các số nguyên",
            prompt: "Số đối của số nguyên -17 là:",
            options: ["-17", "0", "17", "71"],
            correctIndex: 2,
            explanation: "Hai số đối nhau có tổng bằng 0. Số đối của -17 là 17."
        ),
        QuizQuestion(
            id: "M14",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 3 (Bài 14)",
            topic: "Cộng, trừ số nguyên",
            prompt: "Kết quả của phép tính (-25) + 18 là:",
            options: ["43", "-43", "7", "-7"],
            correctIndex: 3,
            explanation: "Cộng hai số nguyên khác dấu: lấy 25 - 18 = 7, đặt dấu của số có phần số tự nhiên lớn hơn là (-), kết quả -7."
        ),
        QuizQuestion(
            id: "M15",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 3 (Bài 14)",
            topic: "Phép trừ số nguyên",
            prompt: "Kết quả của phép tính (-12) - (-20) là:",
            options: ["-32", "8", "-8", "32"],
            correctIndex: 1,
            explanation: "(-12) - (-20) = (-12) + 20 = 8."
        ),
        QuizQuestion(
            id: "M16",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 3 (Bài 15)",
            topic: "Quy tắc dấu ngoặc",
            prompt: "Bỏ dấu ngoặc biểu thức 15 - (15 - 27) ta được kết quả bằng:",
            options: ["-27", "27", "3", "-3"],
            correctIndex: 1,
            explanation: "15 - (15 - 27) = 15 - 15 + 27 = 27 (khi bỏ ngoặc có dấu '-' đằng trước phải đổi dấu các số hạng trong ngoặc)."
        ),
        QuizQuestion(
            id: "M17",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 3 (Bài 16)",
            topic: "Phép nhân số nguyên",
            prompt: "Kết quả của phép tính (-6) · (-7) là:",
            options: ["-42", "42", "-13", "13"],
            correctIndex: 1,
            explanation: "Tích của hai số nguyên âm là một số nguyên dương: (-6) · (-7) = 42."
        ),
        QuizQuestion(
            id: "M18",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 3 (Bài 16)",
            topic: "Tính chất phân phối số nguyên",
            prompt: "Tính nhanh: (-37) · 64 + (-37) · 36 bằng:",
            options: ["3 700", "-3 700", "-370", "370"],
            correctIndex: 1,
            explanation: "(-37) · (64 + 36) = (-37) · 100 = -3 700."
        ),
        QuizQuestion(
            id: "M19",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 3 (Bài 17)",
            topic: "Phép chia hết số nguyên",
            prompt: "Tìm số nguyên x biết: (-5) · x = 35",
            options: ["x = 7", "x = -7", "x = -30", "x = 40"],
            correctIndex: 1,
            explanation: "x = 35 : (-5) = -7."
        ),

        // Chương 4 & 5: Hình học trực quan & Tính đối xứng
        QuizQuestion(
            id: "M20",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 4 (Bài 18)",
            topic: "Hình tam giác đều, hình vuông, lục giác đều",
            prompt: "Một hình lục giác đều có cạnh dài 5 cm. Chu vi của hình lục giác đều đó là:",
            options: ["20 cm", "25 cm", "30 cm", "35 cm"],
            correctIndex: 2,
            explanation: "Hình lục giác đều có 6 cạnh bằng nhau nên chu vi là 6 · 5 = 30 cm."
        ),
        QuizQuestion(
            id: "M21",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 4 (Bài 20)",
            topic: "Diện tích hình thoi",
            prompt: "Một hình thoi có độ dài hai đường chéo là 8 cm và 10 cm. Diện tích hình thoi đó là:",
            options: ["80 cm²", "40 cm²", "36 cm²", "18 cm²"],
            correctIndex: 1,
            explanation: "Diện tích hình thoi S = (d₁ · d₂) / 2 = (8 · 10) / 2 = 40 cm²."
        ),
        QuizQuestion(
            id: "M22",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 4 (Bài 20)",
            topic: "Diện tích hình thang cân",
            prompt: "Hình thang cân có hai đáy dài 6 cm và 10 cm, chiều cao 5 cm. Diện tích hình thang đó là:",
            options: ["80 cm²", "30 cm²", "40 cm²", "50 cm²"],
            correctIndex: 2,
            explanation: "S = (a + b) · h / 2 = (6 + 10) · 5 / 2 = 40 cm²."
        ),
        QuizQuestion(
            id: "M23",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 4 (Bài 20)",
            topic: "Diện tích hình bình hành",
            prompt: "Một hình bình hành có cạnh đáy 12 cm và chiều cao tương ứng 7 cm. Diện tích của nó là:",
            options: ["38 cm²", "42 cm²", "84 cm²", "19 cm²"],
            correctIndex: 2,
            explanation: "Diện tích hình bình hành S = a · h = 12 · 7 = 84 cm²."
        ),
        QuizQuestion(
            id: "M24",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 5 (Bài 21)",
            topic: "Hình có trục đối xứng",
            prompt: "Hình vuông có bao nhiêu trục đối xứng?",
            options: ["2", "4", "6", "Vô số"],
            correctIndex: 1,
            explanation: "Hình vuông có 4 trục đối xứng: 2 đường chéo và 2 đường thẳng đi qua trung điểm các cặp cạnh đối diện."
        ),
        QuizQuestion(
            id: "M25",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 5 (Bài 22)",
            topic: "Hình có tâm đối xứng",
            prompt: "Trong các hình sau, hình nào KHÔNG có tâm đối xứng?",
            options: ["Hình bình hành", "Hình thoi", "Hình tam giác đều", "Hình chữ nhật"],
            correctIndex: 2,
            explanation: "Hình bình hành, hình thoi, hình chữ nhật đều có tâm đối xứng là giao điểm hai đường chéo. Tam giác đều chỉ có trục đối xứng, không có tâm đối xứng."
        ),

        // Chương 6: Phân số
        QuizQuestion(
            id: "M26",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 6 (Bài 23)",
            topic: "Rút gọn phân số",
            prompt: "Phân số tối giản của phân số -24/36 là:",
            options: ["-4/6", "-2/3", "2/3", "-12/18"],
            correctIndex: 1,
            explanation: "Chia cả tử và mẫu cho ƯCLN(24, 36) = 12: (-24 : 12)/(36 : 12) = -2/3."
        ),
        QuizQuestion(
            id: "M27",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 6 (Bài 24)",
            topic: "So sánh phân số & Hỗn số",
            prompt: "Viết phân số 17/5 dưới dạng hỗn số dương ta được:",
            options: ["2 7/5", "3 2/5", "3 1/5", "4 2/5"],
            correctIndex: 1,
            explanation: "17 chia 5 được thương 3, dư 2. Vậy 17/5 = 3 2/5."
        ),
        QuizQuestion(
            id: "M28",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 6 (Bài 25)",
            topic: "Phép cộng phân số",
            prompt: "Kết quả của phép tính 2/3 + (-5/6) là:",
            options: ["-1/6", "-3/9", "1/6", "-7/6"],
            correctIndex: 0,
            explanation: "Quy đồng mẫu số chung 6: 4/6 + (-5/6) = -1/6."
        ),
        QuizQuestion(
            id: "M29",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 6 (Bài 26)",
            topic: "Phép nhân và chia phân số",
            prompt: "Kết quả của phép tính (3/4) : (9/8) là:",
            options: ["27/32", "2/3", "3/2", "1/2"],
            correctIndex: 1,
            explanation: "(3/4) : (9/8) = (3/4) · (8/9) = 24/36 = 2/3."
        ),
        QuizQuestion(
            id: "M30",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 6 (Bài 27)",
            topic: "Hai bài toán về phân số",
            prompt: "Tìm 3/5 của 45:",
            options: ["75", "27", "15", "9"],
            correctIndex: 1,
            explanation: "Muốn tìm m/n của số a, ta tính a · (m/n) = 45 · 3/5 = 27."
        ),
        QuizQuestion(
            id: "M31",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 6 (Bài 27)",
            topic: "Tìm một số biết giá trị phân số của nó",
            prompt: "Biết 2/3 của một số bằng 18. Số đó là:",
            options: ["12", "24", "27", "36"],
            correctIndex: 2,
            explanation: "Số cần tìm là 18 : (2/3) = 18 · 3 / 2 = 27."
        ),

        // Chương 7: Số thập phân & Tỉ số phần trăm
        QuizQuestion(
            id: "M32",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 7 (Bài 29)",
            topic: "Tính toán với số thập phân",
            prompt: "Kết quả của phép tính (-4,5) + 1,25 là:",
            options: ["-5,75", "-3,25", "3,25", "-3,75"],
            correctIndex: 1,
            explanation: "-(4,5 - 1,25) = -3,25."
        ),
        QuizQuestion(
            id: "M33",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 7 (Bài 30)",
            topic: "Làm tròn và ước lượng",
            prompt: "Làm tròn số 12,376 đến hàng phần mười ta được:",
            options: ["12,3", "12,4", "12,38", "12"],
            correctIndex: 1,
            explanation: "Chữ số ở hàng phần trăm là 7 ≥ 5 nên ta cộng thêm 1 vào hàng phần mười: 12,376 ≈ 12,4."
        ),
        QuizQuestion(
            id: "M34",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 7 (Bài 31)",
            topic: "Tỉ số phần trăm",
            prompt: "Một chiếc cặp giá 200 000 đồng được giảm giá 15%. Giá bán sau khi giảm là:",
            options: ["185 000 đồng", "170 000 đồng", "30 000 đồng", "175 000 đồng"],
            correctIndex: 1,
            explanation: "Số tiền giảm = 200 000 · 15% = 30 000 đồng. Giá sau giảm = 200 000 - 30 000 = 170 000 đồng."
        ),
        QuizQuestion(
            id: "M35",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 7 (Bài 31)",
            topic: "Tỉ số phần trăm",
            prompt: "Lớp 6A có 40 học sinh, trong đó có 18 học sinh nữ. Tỉ số phần trăm học sinh nữ của lớp 6A là:",
            options: ["40%", "42%", "45%", "55%"],
            correctIndex: 2,
            explanation: "Tỉ số phần trăm = (18 / 40) · 100% = 45%."
        ),

        // Chương 8: Những hình hình học cơ bản
        QuizQuestion(
            id: "M36",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 8 (Bài 35)",
            topic: "Trung điểm của đoạn thẳng",
            prompt: "Cho M là trung điểm của đoạn thẳng AB. Biết AB = 14 cm, độ dài đoạn thẳng AM bằng:",
            options: ["28 cm", "7 cm", "6 cm", "14 cm"],
            correctIndex: 1,
            explanation: "M là trung điểm của AB nên AM = MB = AB / 2 = 14 / 2 = 7 cm."
        ),
        QuizQuestion(
            id: "M37",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 8 (Bài 36 & 37)",
            topic: "Số đo góc",
            prompt: "Góc có số đo bằng 135° là loại góc nào?",
            options: ["Góc nhọn", "Góc vuông", "Góc tù", "Góc bẹt"],
            correctIndex: 2,
            explanation: "Góc có số đo lớn hơn 90° và nhỏ hơn 180° là góc tù (90° < 135° < 180°)."
        ),
        QuizQuestion(
            id: "M38",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 8 (Bài 37)",
            topic: "Số đo góc trên đồng hồ",
            prompt: "Lúc 3 giờ đúng, kim giờ và kim phút của đồng hồ tạo thành góc bao nhiêu độ?",
            options: ["60°", "90°", "120°", "180°"],
            correctIndex: 1,
            explanation: "Mỗi khoảng giờ ứng với 360° / 12 = 30°. Lúc 3 giờ đúng, hai kim cách nhau 3 khoảng nên tạo góc 3 · 30° = 90°."
        ),
        QuizQuestion(
            id: "M39",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 8 (Bài 32)",
            topic: "Điểm và đường thẳng",
            prompt: "Qua hai điểm phân biệt A và B có bao nhiêu đường thẳng đi qua cả hai điểm đó?",
            options: ["Chỉ có 1 đường thẳng", "Có 2 đường thẳng", "Có vô số đường thẳng", "Không có đường thẳng nào"],
            correctIndex: 0,
            explanation: "Theo tiên đề cơ bản của hình học: có một và chỉ một đường thẳng đi qua hai điểm phân biệt."
        ),

        // Chương 9: Dữ liệu và xác suất thực nghiệm
        QuizQuestion(
            id: "M40",
            subject: .math,
            source: "Toán 6 - KNTT - Chương 9 (Bài 43)",
            topic: "Xác suất thực nghiệm",
            prompt: "Tung một đồng xu cân đối 20 lần, thấy xuất hiện mặt Ngửa 11 lần. Xác suất thực nghiệm xuất hiện mặt Ngửa là:",
            options: ["9/20", "11/20", "11/9", "1/20"],
            correctIndex: 1,
            explanation: "Xác suất thực nghiệm = (số lần sự kiện xảy ra) / (tổng số lần thực hiện) = 11/20."
        )
    ]

    // MARK: - 40 Câu Hỏi Tiếng Anh Lớp 6 (GDPT 2018 - Global Success)

    static let englishQuestions: [QuizQuestion] = [
        // Unit 1: My New School
        QuizQuestion(
            id: "E01",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 1",
            topic: "Present Simple (Thì hiện tại đơn)",
            prompt: "Lan usually _____ her homework in the evening.",
            options: ["do", "does", "doing", "is do"],
            correctIndex: 1,
            explanation: "Chủ ngữ ngôi thứ 3 số ít 'Lan' + dấu hiệu 'usually' (thì hiện tại đơn) ⇒ động từ thêm '-es': does."
        ),
        QuizQuestion(
            id: "E02",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 1",
            topic: "Adverbs of Frequency",
            prompt: "Choose the correct sentence (Chọn câu đúng ngữ pháp):",
            options: [
                "He goes never late to school.",
                "He is never late for school.",
                "He never is late for school.",
                "He late is never for school."
            ],
            correctIndex: 1,
            explanation: "Trạng từ tần suất (never, always, usually...) đứng SAU động từ 'to be' và TRƯỚC động từ thường."
        ),
        QuizQuestion(
            id: "E03",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 1",
            topic: "School Vocabulary",
            prompt: "We use a _____ to draw circles in Maths class.",
            options: ["rubber", "compass", "calculator", "pencil sharpener"],
            correctIndex: 1,
            explanation: "'compass' nghĩa là compa (dùng để vẽ hình tròn trong môn Toán)."
        ),

        // Unit 2: My House
        QuizQuestion(
            id: "E04",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 2",
            topic: "Prepositions of Place",
            prompt: "There is a big clock _____ the wall in my living room.",
            options: ["in", "on", "under", "between"],
            correctIndex: 1,
            explanation: "Dùng giới từ 'on' khi vật tiếp xúc trên bề mặt ('on the wall' = trên tường)."
        ),
        QuizQuestion(
            id: "E05",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 2",
            topic: "Possessive Case (Sở hữu cách)",
            prompt: "This is _____ bedroom. It has a nice desk.",
            options: ["Nam", "Nams", "Nam's", "Nam is"],
            correctIndex: 2,
            explanation: "Sở hữu cách với danh từ số ít thêm 's: 'Nam's bedroom' (phòng ngủ của Nam)."
        ),
        QuizQuestion(
            id: "E06",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 2",
            topic: "There is / There are",
            prompt: "_____ two armchairs and a sofa in the living room.",
            options: ["There is", "There are", "Is there", "Are there"],
            correctIndex: 1,
            explanation: "Danh từ đứng ngay sau là số nhiều 'two armchairs' ⇒ dùng 'There are'."
        ),

        // Unit 3: My Friends
        QuizQuestion(
            id: "E07",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 3",
            topic: "Present Continuous (Hiện tại tiếp diễn)",
            prompt: "Look! The children _____ chess in the yard right now.",
            options: ["play", "plays", "are playing", "is playing"],
            correctIndex: 2,
            explanation: "Dấu hiệu 'Look!' và 'right now' dùng thì Hiện tại tiếp diễn. 'The children' là số nhiều ⇒ are playing."
        ),
        QuizQuestion(
            id: "E08",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 3",
            topic: "Personality Adjectives",
            prompt: "My best friend always shares her books and helps everyone. She is very _____.",
            options: ["shy", "kind", "boring", "lazy"],
            correctIndex: 1,
            explanation: "'kind' (tốt bụng) phù hợp với ngữ cảnh luôn chia sẻ và giúp đỡ mọi người."
        ),
        QuizQuestion(
            id: "E09",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 3",
            topic: "Present Simple vs Present Continuous",
            prompt: "Minh usually _____ to school by bike, but today he _____ by bus.",
            options: [
                "goes / is going",
                "is going / goes",
                "go / is going",
                "goes / go"
            ],
            correctIndex: 0,
            explanation: "'usually' diễn tả thói quen (Hiện tại đơn: goes), còn 'today' diễn tả hành động tạm thời (Hiện tại tiếp diễn: is going)."
        ),

        // Unit 4: My Neighbourhood
        QuizQuestion(
            id: "E10",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 4",
            topic: "Comparative Adjectives (So sánh hơn)",
            prompt: "Living in the countryside is _____ than living in a big city.",
            options: ["peacefuler", "more peaceful", "most peaceful", "peaceful"],
            correctIndex: 1,
            explanation: "'peaceful' là tính từ dài (2 âm tiết không kết thúc bằng -y) ⇒ so sánh hơn dùng 'more + adj + than'."
        ),
        QuizQuestion(
            id: "E11",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 4",
            topic: "Comparative Adjectives (Bất quy tắc)",
            prompt: "My English score this term is _____ than last term.",
            options: ["gooder", "more good", "better", "best"],
            correctIndex: 2,
            explanation: "So sánh hơn của tính từ bất quy tắc 'good' là 'better'."
        ),
        QuizQuestion(
            id: "E12",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 4",
            topic: "Asking for Directions",
            prompt: "Excuse me, could you tell me the _____ to the railway station?",
            options: ["street", "way", "road", "map"],
            correctIndex: 1,
            explanation: "Cấu trúc hỏi đường chuẩn trong Unit 4: 'Could you tell me the way to ...?'"
        ),

        // Unit 5: Natural Wonders of Viet Nam
        QuizQuestion(
            id: "E13",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 5",
            topic: "Must / Mustn't",
            prompt: "You _____ litter in the national park to protect nature.",
            options: ["must", "mustn't", "can", "should"],
            correctIndex: 1,
            explanation: "'mustn't' (không được phép) diễn tả điều cấm đoán: không được xả rác trong vườn quốc gia."
        ),
        QuizQuestion(
            id: "E14",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 5",
            topic: "Countable & Uncountable Nouns",
            prompt: "How _____ water should we bring for the mountain trip?",
            options: ["many", "much", "a few", "any"],
            correctIndex: 1,
            explanation: "'water' là danh từ không đếm được ⇒ dùng 'How much'."
        ),
        QuizQuestion(
            id: "E15",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 5",
            topic: "Travel Items Vocabulary",
            prompt: "Don't forget to put on _____ when you go to the beach on a sunny day.",
            options: ["suncream", "scissors", "plaster", "backpack"],
            correctIndex: 0,
            explanation: "'suncream' (kem chống nắng) dùng khi đi biển vào ngày nắng."
        ),

        // Unit 6: Our Tet Holiday
        QuizQuestion(
            id: "E16",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 6",
            topic: "Should / Shouldn't",
            prompt: "At Tet, children _____ say bad words or break things.",
            options: ["should", "shouldn't", "must", "will"],
            correctIndex: 1,
            explanation: "'shouldn't' (không nên) dùng để đưa ra lời khuyên về phong tục ngày Tết."
        ),
        QuizQuestion(
            id: "E17",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 6",
            topic: "Some / Any",
            prompt: "Are there _____ peach blossoms in your house for Tet?",
            options: ["some", "any", "a", "an"],
            correctIndex: 1,
            explanation: "Trong câu nghi vấn thông thường với danh từ đếm được số nhiều, ta dùng 'any'."
        ),
        QuizQuestion(
            id: "E18",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 6",
            topic: "Tet Vocabulary",
            prompt: "Vietnamese families often _____ their houses before Tet.",
            options: ["decorate", "celebrate", "wish", "gather"],
            correctIndex: 0,
            explanation: "'decorate' nghĩa là trang trí ('decorate their houses' = trang trí nhà cửa)."
        ),

        // Unit 7: Television
        QuizQuestion(
            id: "E19",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 7",
            topic: "Conjunctions (and, but, so)",
            prompt: "I wanted to watch the cartoon, _____ I had to finish my Maths homework first.",
            options: ["so", "and", "but", "because"],
            correctIndex: 2,
            explanation: "Hai mệnh đề mang ý nghĩa tương phản ⇒ dùng liên từ 'but' (nhưng)."
        ),
        QuizQuestion(
            id: "E20",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 7",
            topic: "Wh-Questions",
            prompt: "_____ do you watch the animal programme? – Twice a week.",
            options: ["How long", "How often", "How many", "When"],
            correctIndex: 1,
            explanation: "Câu trả lời 'Twice a week' (hai lần một tuần) chỉ tần suất ⇒ hỏi bằng 'How often'."
        ),
        QuizQuestion(
            id: "E21",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 7",
            topic: "Conjunctions (so)",
            prompt: "It was raining heavily, _____ we stayed at home and played chess.",
            options: ["but", "or", "so", "although"],
            correctIndex: 2,
            explanation: "Mệnh đề sau là kết quả của mệnh đề trước ⇒ dùng 'so' (vì vậy)."
        ),

        // Unit 8: Sports and Games
        QuizQuestion(
            id: "E22",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 8",
            topic: "Past Simple (Thì quá khứ đơn)",
            prompt: "Yesterday, our school team _____ the football match 3–1.",
            options: ["win", "wins", "won", "winning"],
            correctIndex: 2,
            explanation: "Dấu hiệu 'Yesterday' dùng thì Quá khứ đơn. Quá khứ bất quy tắc của 'win' là 'won'."
        ),
        QuizQuestion(
            id: "E23",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 8",
            topic: "Past Simple Questions",
            prompt: "_____ you go swimming with your brother last Sunday?",
            options: ["Do", "Does", "Were", "Did"],
            correctIndex: 3,
            explanation: "Câu hỏi thì Quá khứ đơn với động từ thường 'go' dùng trợ động từ 'Did'."
        ),
        QuizQuestion(
            id: "E24",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 8",
            topic: "Imperatives (Câu mệnh lệnh)",
            prompt: "_____ too much time playing video games; it's bad for your eyes!",
            options: ["Don't spend", "Not spend", "Doesn't spend", "No spending"],
            correctIndex: 0,
            explanation: "Câu mệnh lệnh phủ định có cấu trúc: 'Don't + V (nguyên thể)'."
        ),
        QuizQuestion(
            id: "E25",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 8",
            topic: "Sports Collocations",
            prompt: "Which verb goes with 'karate' and 'aerobics'?",
            options: ["play", "do", "go", "make"],
            correctIndex: 1,
            explanation: "Ta dùng 'do' với các môn võ và thể dục không dùng bóng: do karate, do aerobics, do judo."
        ),

        // Unit 9: Cities of the World
        QuizQuestion(
            id: "E26",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 9",
            topic: "Possessive Pronouns (Đại từ sở hữu)",
            prompt: "This suitcase is mine, and that blue one is _____.",
            options: ["her", "hers", "she", "herself"],
            correctIndex: 1,
            explanation: "Sau 'is' không có danh từ theo sau ⇒ cần đại từ sở hữu 'hers' (= her suitcase)."
        ),
        QuizQuestion(
            id: "E27",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 9",
            topic: "Exclamations with 'What'",
            prompt: "_____ a sunny and beautiful city Da Nang is!",
            options: ["How", "What", "Which", "Where"],
            correctIndex: 1,
            explanation: "Câu cảm thán với danh từ đếm được số ít: 'What + a/an + adj + N (+ S + V)!'"
        ),
        QuizQuestion(
            id: "E28",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 9",
            topic: "Possessive Adjectives vs Pronouns",
            prompt: "Sydney is famous for _____ Opera House.",
            options: ["it's", "its", "it", "their"],
            correctIndex: 1,
            explanation: "'its' là tính từ sở hữu (của nó), còn 'it's' là viết tắt của 'it is'."
        ),

        // Unit 10: Our Houses in the Future
        QuizQuestion(
            id: "E29",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 10",
            topic: "Future Simple (Thì tương lai đơn)",
            prompt: "In the future, smart robots _____ us clean the house.",
            options: ["helps", "helped", "will help", "are helping"],
            correctIndex: 2,
            explanation: "'In the future' diễn tả dự đoán tương lai ⇒ dùng thì Tương lai đơn: 'will + V (nguyên thể)'."
        ),
        QuizQuestion(
            id: "E30",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 10",
            topic: "Might for Future Possibility",
            prompt: "We _____ live on the Moon in 2080, but nobody is sure.",
            options: ["might", "must", "did", "does"],
            correctIndex: 0,
            explanation: "'might + V' diễn tả khả năng có thể xảy ra trong tương lai nhưng chưa chắc chắn."
        ),
        QuizQuestion(
            id: "E31",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 10",
            topic: "Appliances Vocabulary",
            prompt: "A _____ helps us wash dirty plates and bowls automatically.",
            options: ["washing machine", "dishwasher", "fridge", "wireless TV"],
            correctIndex: 1,
            explanation: "'dishwasher' = máy rửa bát (washing machine = máy giặt)."
        ),

        // Unit 11: Our Greener World
        QuizQuestion(
            id: "E32",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 11",
            topic: "First Conditional (Câu điều kiện loại 1)",
            prompt: "If we _____ more trees, the air will be much cleaner.",
            options: ["plant", "will plant", "planted", "planting"],
            correctIndex: 0,
            explanation: "Câu điều kiện loại 1: If + S + V (hiện tại đơn), S + will + V. Với 'we' ⇒ 'plant'."
        ),
        QuizQuestion(
            id: "E33",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 11",
            topic: "First Conditional",
            prompt: "If he doesn't turn off the tap, he _____ a lot of water.",
            options: ["waste", "wasted", "will waste", "wasting"],
            correctIndex: 2,
            explanation: "Mệnh đề chính trong câu điều kiện loại 1 dùng 'will + V': 'will waste'."
        ),
        QuizQuestion(
            id: "E34",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 11",
            topic: "Articles (a, an, the)",
            prompt: "_____ Earth goes around _____ Sun.",
            options: ["A / the", "The / the", "An / a", "The / a"],
            correctIndex: 1,
            explanation: "Dùng mạo từ 'the' trước các vật thể duy nhất: the Earth, the Sun, the Moon."
        ),
        QuizQuestion(
            id: "E35",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 11",
            topic: "3Rs Vocabulary (Reduce, Reuse, Recycle)",
            prompt: "Using old plastic bottles to make flower pots is an example of _____.",
            options: ["reducing", "reusing", "polluting", "wasting"],
            correctIndex: 1,
            explanation: "'reusing' (tái sử dụng) là dùng lại đồ vật cũ cho mục đích mới mà không cần xử lý công nghiệp."
        ),

        // Unit 12: Robots
        QuizQuestion(
            id: "E36",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 12",
            topic: "Superlative Adjectives (So sánh nhất)",
            prompt: "This is _____ robot in the whole exhibition.",
            options: ["the smartest", "smarter", "most smart", "smartest"],
            correctIndex: 0,
            explanation: "So sánh nhất với tính từ ngắn 'smart': 'the + adj-est' ⇒ 'the smartest'."
        ),
        QuizQuestion(
            id: "E37",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 12",
            topic: "Superlative Adjectives (Tính từ dài)",
            prompt: "Alpha is _____ chess player in our school club.",
            options: [
                "the intelligentest",
                "the most intelligent",
                "more intelligent",
                "most intelligent"
            ],
            correctIndex: 1,
            explanation: "'intelligent' là tính từ dài ⇒ so sánh nhất là 'the most intelligent'."
        ),
        QuizQuestion(
            id: "E38",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Unit 12",
            topic: "Superlative Irregular Adjectives",
            prompt: "Fansipan is the _____ mountain in Viet Nam.",
            options: ["higher", "most high", "highest", "tall"],
            correctIndex: 2,
            explanation: "Sau 'the' là so sánh nhất của tính từ ngắn 'high' ⇒ 'highest' (ngọn núi cao nhất Việt Nam)."
        ),

        // Pronunciation & General Grade 6 Review
        QuizQuestion(
            id: "E39",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Pronunciation Review",
            topic: "Phát âm đuôi -s / -es",
            prompt: "Choose the word whose underlined '-s' is pronounced /ɪz/: (books, pens, watches, maps)",
            options: ["books", "pens", "watches", "maps"],
            correctIndex: 2,
            explanation: "Đuôi '-es' sau âm /tʃ/ trong 'watches' được phát âm là /ɪz/."
        ),
        QuizQuestion(
            id: "E40",
            subject: .english,
            source: "Tiếng Anh 6 - Global Success - Pronunciation Review",
            topic: "Phát âm nguyên âm /aʊ/ và /əʊ/",
            prompt: "Which word has a DIFFERENT vowel sound? (house, town, snow, mountain)",
            options: ["house", "town", "snow", "mountain"],
            correctIndex: 2,
            explanation: "'house', 'town', 'mountain' có âm /aʊ/, còn 'snow' phát âm là /əʊ/."
        )
    ]

    static var allQuestions: [QuizQuestion] {
        mathQuestions + englishQuestions
    }
}
