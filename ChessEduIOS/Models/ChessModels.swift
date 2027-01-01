import Foundation
import SwiftUI

// MARK: - Piece & Board Models

enum PieceColor: String, Codable, CaseIterable, Sendable {
    case white
    case black

    var opposite: PieceColor {
        self == .white ? .black : .white
    }

    var vietnameseName: String {
        self == .white ? "Quân Trắng" : "Quân Đen"
    }
}

enum PieceType: Int, Codable, CaseIterable, Sendable {
    case pawn = 1
    case knight = 2
    case bishop = 3
    case rook = 4
    case queen = 5
    case king = 6

    /// Standard centipawn material value
    var materialValue: Int {
        switch self {
        case .pawn: return 100
        case .knight: return 320
        case .bishop: return 330
        case .rook: return 500
        case .queen: return 900
        case .king: return 20000
        }
    }

    /// Standard display points for captured material balance
    var displayPoints: Int {
        switch self {
        case .pawn: return 1
        case .knight, .bishop: return 3
        case .rook: return 5
        case .queen: return 9
        case .king: return 0
        }
    }

    var sanLetter: String {
        switch self {
        case .pawn: return ""
        case .knight: return "N"
        case .bishop: return "B"
        case .rook: return "R"
        case .queen: return "Q"
        case .king: return "K"
        }
    }

    var fenChar: Character {
        switch self {
        case .pawn: return "p"
        case .knight: return "n"
        case .bishop: return "b"
        case .rook: return "r"
        case .queen: return "q"
        case .king: return "k"
        }
    }

    var vietnameseName: String {
        switch self {
        case .pawn: return "Tốt"
        case .knight: return "Mã"
        case .bishop: return "Tượng"
        case .rook: return "Xe"
        case .queen: return "Hậu"
        case .king: return "Vua"
        }
    }

    static let promotableTypes: [PieceType] = [.queen, .rook, .bishop, .knight]
}

struct Piece: Equatable, Hashable, Codable, Sendable {
    let color: PieceColor
    let type: PieceType

    var unicodeSymbol: String {
        switch (color, type) {
        case (.white, .king): return "♔"
        case (.white, .queen): return "♕"
        case (.white, .rook): return "♖"
        case (.white, .bishop): return "♗"
        case (.white, .knight): return "♘"
        case (.white, .pawn): return "♙"
        case (.black, .king): return "♚"
        case (.black, .queen): return "♛"
        case (.black, .rook): return "♜"
        case (.black, .bishop): return "♝"
        case (.black, .knight): return "♞"
        case (.black, .pawn): return "♟"
        }
    }

    /// Filled chess glyphs styled cleanly by foreground color on iOS
    var filledGlyph: String {
        switch type {
        case .king: return "♚"
        case .queen: return "♛"
        case .rook: return "♜"
        case .bishop: return "♝"
        case .knight: return "♞"
        case .pawn: return "♟"
        }
    }

    var fenCharacter: Character {
        let ch = type.fenChar
        return color == .white ? Character(ch.uppercased()) : ch
    }
}

struct Square: Equatable, Hashable, Codable, Sendable {
    /// 0 = rank 8 (top), 7 = rank 1 (bottom)
    let row: Int
    /// 0 = file a (left), 7 = file h (right)
    let col: Int

    var isValid: Bool {
        row >= 0 && row < 8 && col >= 0 && col < 8
    }

    var index: Int {
        row * 8 + col
    }

    var isLightSquare: Bool {
        (row + col) % 2 == 0
    }

    var algebraic: String {
        let files = ["a", "b", "c", "d", "e", "f", "g", "h"]
        let rank = 8 - row
        return "\(files[col])\(rank)"
    }

    init(row: Int, col: Int) {
        self.row = row
        self.col = col
    }

    init(index: Int) {
        self.row = index / 8
        self.col = index % 8
    }

    init?(algebraic: String) {
        let chars = Array(algebraic.lowercased())
        guard chars.count == 2,
              let fileAscii = chars[0].asciiValue,
              fileAscii >= 97 && fileAscii <= 104,
              let rank = Int(String(chars[1])),
              rank >= 1 && rank <= 8 else {
            return nil
        }
        self.col = Int(fileAscii - 97)
        self.row = 8 - rank
    }
}

struct Move: Equatable, Hashable, Codable, Sendable {
    let from: Square
    let to: Square
    let movingPiece: Piece
    let capturedPiece: Piece?
    let promotion: PieceType?
    let isEnPassant: Bool
    let isCastleKingSide: Bool
    let isCastleQueenSide: Bool

    init(
        from: Square,
        to: Square,
        movingPiece: Piece,
        capturedPiece: Piece? = nil,
        promotion: PieceType? = nil,
        isEnPassant: Bool = false,
        isCastleKingSide: Bool = false,
        isCastleQueenSide: Bool = false
    ) {
        self.from = from
        self.to = to
        self.movingPiece = movingPiece
        self.capturedPiece = capturedPiece
        self.promotion = promotion
        self.isEnPassant = isEnPassant
        self.isCastleKingSide = isCastleKingSide
        self.isCastleQueenSide = isCastleQueenSide
    }

    var uciString: String {
        var str = from.algebraic + to.algebraic
        if let promo = promotion {
            str.append(promo.fenChar)
        }
        return str
    }

    var isCapture: Bool {
        capturedPiece != nil || isEnPassant
    }
}

struct CastlingRights: Equatable, Hashable, Codable, Sendable {
    var whiteKingSide: Bool = true
    var whiteQueenSide: Bool = true
    var blackKingSide: Bool = true
    var blackQueenSide: Bool = true

    var fenString: String {
        var s = ""
        if whiteKingSide { s += "K" }
        if whiteQueenSide { s += "Q" }
        if blackKingSide { s += "k" }
        if blackQueenSide { s += "q" }
        return s.isEmpty ? "-" : s
    }
}

struct MoveRecord: Identifiable, Equatable, Sendable {
    let id = UUID()
    let moveNumber: Int
    let move: Move
    let san: String
    let quizSubject: QuizSubject?
    let answeredCorrectly: Bool?
}

enum GameOutcome: Equatable, Sendable {
    case ongoing
    case checkmate(winner: PieceColor)
    case stalemate
    case drawInsufficientMaterial
    case drawFiftyMove
    case drawThreefoldRepetition
    case resigned(winner: PieceColor)

    var isGameOver: Bool {
        self != .ongoing
    }

    func title(for playerColor: PieceColor) -> String {
        switch self {
        case .ongoing:
            return "Đang thi đấu"
        case .checkmate(let winner):
            return winner == playerColor ? "Chiếu hết! Bạn đã thắng!" : "Chiếu hết! Máy thắng"
        case .resigned(let winner):
            return winner == playerColor ? "Đối thủ đầu hàng! Bạn thắng!" : "Bạn đã đầu hàng"
        case .stalemate:
            return "Hòa cờ (Hết nước đi)"
        case .drawInsufficientMaterial:
            return "Hòa cờ (Không đủ lực lượng)"
        case .drawFiftyMove:
            return "Hòa cờ (Luật 50 nước)"
        case .drawThreefoldRepetition:
            return "Hòa cờ (Lặp thế cờ 3 lần)"
        }
    }

    func didPlayerWin(playerColor: PieceColor) -> Bool {
        switch self {
        case .checkmate(let winner), .resigned(let winner):
            return winner == playerColor
        default:
            return false
        }
    }
}

// MARK: - 8-Tier Difficulty Ladder (Từ Dễ đến Kỳ Thủ)

enum DifficultyLevel: Int, CaseIterable, Identifiable, Codable, Sendable {
    case beginner = 1
    case novice = 2
    case club = 3
    case tournament = 4
    case candidateMaster = 5
    case fideMaster = 6
    case internationalMaster = 7
    case grandmaster = 8

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .beginner: return "Cấp 1: Nhập môn"
        case .novice: return "Cấp 2: Sơ cấp"
        case .club: return "Cấp 3: Câu lạc bộ"
        case .tournament: return "Cấp 4: Đấu thủ"
        case .candidateMaster: return "Cấp 5: Kiện tướng dự bị"
        case .fideMaster: return "Cấp 6: Kiện tướng FIDE"
        case .internationalMaster: return "Cấp 7: Kiện tướng Quốc tế"
        case .grandmaster: return "Cấp 8: Kỳ thủ (Đại kiện tướng)"
        }
    }

    var shortName: String {
        switch self {
        case .beginner: return "Nhập môn"
        case .novice: return "Sơ cấp"
        case .club: return "Câu lạc bộ"
        case .tournament: return "Đấu thủ"
        case .candidateMaster: return "Kiện tướng DB"
        case .fideMaster: return "Kiện tướng FM"
        case .internationalMaster: return "Kiện tướng IM"
        case .grandmaster: return "Kỳ thủ GM"
        }
    }

    var estimatedElo: Int {
        switch self {
        case .beginner: return 600
        case .novice: return 900
        case .club: return 1200
        case .tournament: return 1450
        case .candidateMaster: return 1700
        case .fideMaster: return 1950
        case .internationalMaster: return 2150
        case .grandmaster: return 2400
        }
    }

    var badgeSymbol: String {
        switch self {
        case .beginner: return "tortoise.fill"
        case .novice: return "leaf.fill"
        case .club: return "shield.fill"
        case .tournament: return "flame.fill"
        case .candidateMaster: return "star.fill"
        case .fideMaster: return "rosette"
        case .internationalMaster: return "crown.fill"
        case .grandmaster: return "trophy.fill"
        }
    }

    var description: String {
        switch self {
        case .beginner:
            return "Thích hợp làm quen luật cờ. Máy đi đơn giản và đôi khi mắc lỗi."
        case .novice:
            return "Biết ăn quân miễn phí cơ bản, phù hợp học sinh mới tập chơi."
        case .club:
            return "Kiểm soát trung tâm và phối hợp quân ở mức câu lạc bộ trường học."
        case .tournament:
            return "Tính trước 3 nước, biết đòn chiến thuật bắt đôi, ghim quân."
        case .candidateMaster:
            return "Sử dụng sách khai cuộc chuẩn và tính biến ăn quân sâu hơn."
        case .fideMaster:
            return "Đánh giá thế trận toàn diện, phòng thủ chắc và phản công sắc bén."
        case .internationalMaster:
            return "Đào sâu chiến thuật đa tầng, tàn cuộc chính xác cao."
        case .grandmaster:
            return "Sức mạnh Kỳ thủ tối đa: khai cuộc Đại kiện tướng, tính toán sâu và tàn cuộc chuẩn xác."
        }
    }

    /// Engine search parameters
    var searchDepth: Int {
        switch self {
        case .beginner: return 1
        case .novice: return 2
        case .club: return 2
        case .tournament: return 3
        case .candidateMaster: return 3
        case .fideMaster: return 4
        case .internationalMaster: return 5
        case .grandmaster: return 6
        }
    }

    /// Maximum thinking budget in milliseconds
    var timeBudgetMs: Int {
        switch self {
        case .beginner: return 120
        case .novice: return 180
        case .club: return 250
        case .tournament: return 400
        case .candidateMaster: return 550
        case .fideMaster: return 850
        case .internationalMaster: return 1300
        case .grandmaster: return 2200
        }
    }

    /// Centipawn noise for realistic human-like mistakes at lower levels
    var randomnessCentipawns: Int {
        switch self {
        case .beginner: return 240
        case .novice: return 115
        case .club: return 45
        case .tournament: return 18
        case .candidateMaster: return 8
        case .fideMaster: return 0
        case .internationalMaster: return 0
        case .grandmaster: return 0
        }
    }

    var useOpeningBook: Bool {
        rawValue >= DifficultyLevel.candidateMaster.rawValue
    }

    var useQuiescence: Bool {
        rawValue >= DifficultyLevel.club.rawValue
    }

    var usePositionalEval: Bool {
        rawValue >= DifficultyLevel.club.rawValue
    }

    var nextLevel: DifficultyLevel? {
        DifficultyLevel(rawValue: rawValue + 1)
    }
}

// MARK: - Visual Board Theme

enum BoardTheme: String, CaseIterable, Identifiable, Codable {
    case tournamentGreen = "green"
    case classicWood = "wood"
    case oceanBlue = "blue"
    case graphite = "graphite"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .tournamentGreen: return "Giải đấu (Xanh lục)"
        case .classicWood: return "Gỗ cổ điển"
        case .oceanBlue: return "Xanh đại dương"
        case .graphite: return "Tối giản iOS"
        }
    }

    var lightColor: Color {
        switch self {
        case .tournamentGreen: return Color(red: 238/255, green: 238/255, blue: 210/255)
        case .classicWood: return Color(red: 240/255, green: 217/255, blue: 181/255)
        case .oceanBlue: return Color(red: 222/255, green: 227/255, blue: 230/255)
        case .graphite: return Color(red: 232/255, green: 234/255, blue: 237/255)
        }
    }

    var darkColor: Color {
        switch self {
        case .tournamentGreen: return Color(red: 118/255, green: 150/255, blue: 86/255)
        case .classicWood: return Color(red: 181/255, green: 136/255, blue: 99/255)
        case .oceanBlue: return Color(red: 140/255, green: 162/255, blue: 173/255)
        case .graphite: return Color(red: 112/255, green: 122/255, blue: 138/255)
        }
    }
}
