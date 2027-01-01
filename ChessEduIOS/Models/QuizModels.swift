import Foundation

enum QuizSubject: String, CaseIterable, Identifiable, Codable, Sendable {
    case math = "Toán 6"
    case english = "Tiếng Anh 6"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .math: return "function"
        case .english: return "textformat.abc"
        }
    }

    var badgeLabel: String {
        switch self {
        case .math: return "Toán lớp 6"
        case .english: return "Tiếng Anh lớp 6"
        }
    }
}

enum SubjectFilterMode: String, CaseIterable, Identifiable, Codable {
    case mixed = "mixed"
    case mathOnly = "math"
    case englishOnly = "english"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .mixed: return "Cả hai môn (Toán & Anh xen kẽ)"
        case .mathOnly: return "Chỉ môn Toán lớp 6"
        case .englishOnly: return "Chỉ môn Tiếng Anh lớp 6"
        }
    }
}

enum WrongAnswerRule: String, CaseIterable, Identifiable, Codable {
    case retryNewQuestion = "retry"
    case loseTurn = "loseTurn"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .retryNewQuestion: return "Học tập (Sai: giải câu khác để đi)"
        case .loseTurn: return "Thi đấu (Sai: hủy nước đi & mất lượt)"
        }
    }

    var shortDescription: String {
        switch self {
        case .retryNewQuestion:
            return "Xem giải thích chi tiết rồi giải 1 câu hỏi mới để thực hiện nước đi."
        case .loseTurn:
            return "Nếu trả lời sai, nước cờ bị hủy và máy được đi tiếp (thử thách cao!)."
        }
    }
}

struct QuizQuestion: Identifiable, Equatable, Codable, Sendable {
    let id: String
    let subject: QuizSubject
    /// Exact Vietnamese GDPT 2018 curriculum reference
    let source: String
    let topic: String
    let prompt: String
    let options: [String]
    /// 0-based index into options
    let correctIndex: Int
    let explanation: String
}

struct PlayerProgress: Codable, Equatable {
    var currentLevelRaw: Int = DifficultyLevel.beginner.rawValue
    var highestUnlockedLevelRaw: Int = DifficultyLevel.beginner.rawValue
    var gamesWon: Int = 0
    var gamesLost: Int = 0
    var gamesDrawn: Int = 0
    var grandmasterWins: Int = 0
    var mathAnswered: Int = 0
    var mathCorrect: Int = 0
    var englishAnswered: Int = 0
    var englishCorrect: Int = 0
    var currentStreak: Int = 0
    var bestStreak: Int = 0

    var currentLevel: DifficultyLevel {
        get { DifficultyLevel(rawValue: currentLevelRaw) ?? .beginner }
        set { currentLevelRaw = newValue.rawValue }
    }

    var highestUnlockedLevel: DifficultyLevel {
        get { DifficultyLevel(rawValue: highestUnlockedLevelRaw) ?? .beginner }
        set { highestUnlockedLevelRaw = newValue.rawValue }
    }

    var totalQuestions: Int { mathAnswered + englishAnswered }
    var totalCorrect: Int { mathCorrect + englishCorrect }

    var mathAccuracyPercent: Int {
        guard mathAnswered > 0 else { return 0 }
        return Int((Double(mathCorrect) / Double(mathAnswered) * 100.0).rounded())
    }

    var englishAccuracyPercent: Int {
        guard englishAnswered > 0 else { return 0 }
        return Int((Double(englishCorrect) / Double(englishAnswered) * 100.0).rounded())
    }

    var overallAccuracyPercent: Int {
        guard totalQuestions > 0 else { return 0 }
        return Int((Double(totalCorrect) / Double(totalQuestions) * 100.0).rounded())
    }
}
