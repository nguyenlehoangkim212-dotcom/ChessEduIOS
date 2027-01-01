import Foundation
import SwiftUI
import UIKit

@MainActor
final class GameViewModel: ObservableObject {

    // MARK: - Published Chess State
    @Published var board = ChessBoard()
    @Published var selectedSquare: Square? = nil
    @Published var legalMovesForSelection: [Move] = []
    @Published var lastMove: Move? = nil
    @Published var hintMove: Move? = nil
    @Published var moveHistory: [MoveRecord] = []
    @Published var outcome: GameOutcome = .ongoing
    @Published var isAIThinking: Bool = false
    @Published var isBoardFlipped: Bool = false

    // MARK: - Quiz Gate State (Every Move Requires Grade 6 Math/English Quiz)
    @Published var pendingMove: Move? = nil
    @Published var activeQuestion: QuizQuestion? = nil
    @Published var selectedAnswerIndex: Int? = nil
    @Published var isQuizSheetPresented: Bool = false
    @Published var pendingPromotionMoves: [Move] = []
    @Published var isPromotionSheetPresented: Bool = false

    // MARK: - Auto Level-Up Victory State
    @Published var isVictorySheetPresented: Bool = false
    @Published var previousLevelBeforeWin: DifficultyLevel = .beginner
    @Published var promotedLevelAfterWin: DifficultyLevel = .beginner
    @Published var autoNextGameCountdown: Int = 4
    @Published var sessionQuestionsAnswered: Int = 0
    @Published var sessionQuestionsCorrect: Int = 0

    // MARK: - User Settings & Persistent Progress
    @Published var progress: PlayerProgress {
        didSet { saveProgress() }
    }
    @Published var subjectMode: SubjectFilterMode {
        didSet { UserDefaults.standard.set(subjectMode.rawValue, forKey: Keys.subjectMode) }
    }
    @Published var wrongAnswerRule: WrongAnswerRule {
        didSet { UserDefaults.standard.set(wrongAnswerRule.rawValue, forKey: Keys.wrongAnswerRule) }
    }
    @Published var boardTheme: BoardTheme {
        didSet { UserDefaults.standard.set(boardTheme.rawValue, forKey: Keys.boardTheme) }
    }
    @Published var playerColor: PieceColor {
        didSet { UserDefaults.standard.set(playerColor.rawValue, forKey: Keys.playerColor) }
    }
    @Published var hapticsEnabled: Bool {
        didSet { UserDefaults.standard.set(hapticsEnabled, forKey: Keys.hapticsEnabled) }
    }

    // MARK: - Private Properties
    private let chessAI = ChessAI()
    private var boardSnapshots: [(ChessBoard, Move?, [MoveRecord])] = []
    private var aiTask: Task<Void, Never>? = nil
    private var countdownTask: Task<Void, Never>? = nil
    private var mathQueue: [QuizQuestion] = []
    private var englishQueue: [QuizQuestion] = []
    private var nextMixedSubject: QuizSubject = .math

    private enum Keys {
        static let progress = "chess_edu_progress_v1"
        static let subjectMode = "chess_edu_subject_mode_v1"
        static let wrongAnswerRule = "chess_edu_wrong_rule_v1"
        static let boardTheme = "chess_edu_board_theme_v1"
        static let playerColor = "chess_edu_player_color_v1"
        static let hapticsEnabled = "chess_edu_haptics_v1"
    }

    // MARK: - Init

    init() {
        if let data = UserDefaults.standard.data(forKey: Keys.progress),
           let decoded = try? JSONDecoder().decode(PlayerProgress.self, from: data) {
            self.progress = decoded
        } else {
            self.progress = PlayerProgress()
        }

        if let raw = UserDefaults.standard.string(forKey: Keys.subjectMode),
           let mode = SubjectFilterMode(rawValue: raw) {
            self.subjectMode = mode
        } else {
            self.subjectMode = .mixed
        }

        if let raw = UserDefaults.standard.string(forKey: Keys.wrongAnswerRule),
           let rule = WrongAnswerRule(rawValue: raw) {
            self.wrongAnswerRule = rule
        } else {
            self.wrongAnswerRule = .retryNewQuestion
        }

        if let raw = UserDefaults.standard.string(forKey: Keys.boardTheme),
           let theme = BoardTheme(rawValue: raw) {
            self.boardTheme = theme
        } else {
            self.boardTheme = .tournamentGreen
        }

        if let raw = UserDefaults.standard.string(forKey: Keys.playerColor),
           let color = PieceColor(rawValue: raw) {
            self.playerColor = color
        } else {
            self.playerColor = .white
        }

        if UserDefaults.standard.object(forKey: Keys.hapticsEnabled) != nil {
            self.hapticsEnabled = UserDefaults.standard.bool(forKey: Keys.hapticsEnabled)
        } else {
            self.hapticsEnabled = true
        }

        self.isBoardFlipped = (self.playerColor == .black)
        refillQuestionQueues()

        if self.playerColor == .black {
            triggerAIMove()
        }
    }

    // MARK: - Computed Helpers

    var currentLevel: DifficultyLevel {
        progress.currentLevel
    }

    var isPlayerTurn: Bool {
        board.activeColor == playerColor && !outcome.isGameOver && !isAIThinking
    }

    var canUndo: Bool {
        !boardSnapshots.isEmpty && !isAIThinking && !outcome.isGameOver
    }

    /// Captured pieces grouped by color & material difference
    var capturedByPlayer: [Piece] {
        moveHistory.compactMap { record in
            guard let cap = record.move.capturedPiece, cap.color != playerColor else { return nil }
            return cap
        }.sorted { $0.type.displayPoints > $1.type.displayPoints }
    }

    var capturedByAI: [Piece] {
        moveHistory.compactMap { record in
            guard let cap = record.move.capturedPiece, cap.color == playerColor else { return nil }
            return cap
        }.sorted { $0.type.displayPoints > $1.type.displayPoints }
    }

    var playerMaterialAdvantage: Int {
        var score = 0
        for sq in board.squares {
            guard let p = sq else { continue }
            score += (p.color == playerColor) ? p.type.displayPoints : -p.type.displayPoints
        }
        return score
    }

    // MARK: - Game Lifecycle

    func startNewGame(level: DifficultyLevel? = nil, playerSide: PieceColor? = nil) {
        aiTask?.cancel()
        countdownTask?.cancel()

        if let newLevel = level {
            progress.currentLevel = newLevel
        }
        if let side = playerSide {
            playerColor = side
            isBoardFlipped = (side == .black)
        }

        board = ChessBoard()
        selectedSquare = nil
        legalMovesForSelection = []
        lastMove = nil
        hintMove = nil
        moveHistory = []
        boardSnapshots = []
        outcome = .ongoing
        isAIThinking = false
        pendingMove = nil
        activeQuestion = nil
        selectedAnswerIndex = nil
        isQuizSheetPresented = false
        isPromotionSheetPresented = false
        isVictorySheetPresented = false
        sessionQuestionsAnswered = 0
        sessionQuestionsCorrect = 0

        if playerColor == .black {
            triggerAIMove()
        }
    }

    func setDifficulty(_ level: DifficultyLevel) {
        progress.currentLevel = level
        if level.rawValue > progress.highestUnlockedLevelRaw {
            progress.highestUnlockedLevel = level
        }
        startNewGame(level: level)
    }

    func resignCurrentGame() {
        guard !outcome.isGameOver else { return }
        aiTask?.cancel()
        isAIThinking = false
        outcome = .resigned(winner: playerColor.opposite)
        progress.gamesLost += 1
        triggerNotificationHaptic(.error)
    }

    func undoLastTurn() {
        guard canUndo, let snapshot = boardSnapshots.popLast() else { return }
        board = snapshot.0
        lastMove = snapshot.1
        moveHistory = snapshot.2
        selectedSquare = nil
        legalMovesForSelection = []
        hintMove = nil
        outcome = .ongoing
        triggerImpactHaptic(.light)
    }

    func requestCoachHint() {
        guard isPlayerTurn else { return }
        let currentBoard = board
        Task {
            if let suggested = await chessAI.suggestHintMove(board: currentBoard) {
                self.hintMove = suggested
                self.triggerImpactHaptic(.medium)
            }
        }
    }

    // MARK: - Board Tap Interaction

    func handleSquareTap(_ square: Square) {
        guard isPlayerTurn else { return }

        // If tapping a valid target square for currently selected piece
        let matchingMoves = legalMovesForSelection.filter { $0.to == square }
        if !matchingMoves.isEmpty {
            hintMove = nil
            if matchingMoves.count > 1 && matchingMoves.first?.promotion != nil {
                // Pawn promotion: ask which piece first, then trigger quiz
                pendingPromotionMoves = matchingMoves
                isPromotionSheetPresented = true
            } else if let chosenMove = matchingMoves.first {
                presentQuizForMove(chosenMove)
            }
            return
        }

        // Otherwise select own piece
        if let piece = board.piece(at: square), piece.color == playerColor {
            if selectedSquare == square {
                selectedSquare = nil
                legalMovesForSelection = []
            } else {
                selectedSquare = square
                legalMovesForSelection = board.legalMoves(from: square)
                triggerImpactHaptic(.light)
            }
        } else {
            selectedSquare = nil
            legalMovesForSelection = []
        }
    }

    func selectPromotionMove(_ move: Move) {
        isPromotionSheetPresented = false
        pendingPromotionMoves = []
        presentQuizForMove(move)
    }

    // MARK: - Move-Gated Grade 6 Quiz Flow

    private func presentQuizForMove(_ move: Move) {
        pendingMove = move
        selectedAnswerIndex = nil
        activeQuestion = drawNextQuestion()
        isQuizSheetPresented = true
    }

    func submitQuizAnswer(optionIndex: Int) {
        guard selectedAnswerIndex == nil, let question = activeQuestion else { return }
        selectedAnswerIndex = optionIndex

        let isCorrect = (optionIndex == question.correctIndex)
        sessionQuestionsAnswered += 1

        switch question.subject {
        case .math:
            progress.mathAnswered += 1
            if isCorrect { progress.mathCorrect += 1 }
        case .english:
            progress.englishAnswered += 1
            if isCorrect { progress.englishCorrect += 1 }
        }

        if isCorrect {
            sessionQuestionsCorrect += 1
            progress.currentStreak += 1
            if progress.currentStreak > progress.bestStreak {
                progress.bestStreak = progress.currentStreak
            }
            triggerNotificationHaptic(.success)
        } else {
            progress.currentStreak = 0
            triggerNotificationHaptic(.error)
        }
    }

    func confirmMoveAfterCorrectAnswer() {
        guard let move = pendingMove, let question = activeQuestion else { return }
        isQuizSheetPresented = false
        pendingMove = nil
        selectedAnswerIndex = nil
        activeQuestion = nil

        commitPlayerMove(move, subject: question.subject, answeredCorrectly: true)
    }

    func handleWrongAnswerAction() {
        switch wrongAnswerRule {
        case .retryNewQuestion:
            // Draw a fresh question so the student learns and earns their move
            selectedAnswerIndex = nil
            activeQuestion = drawNextQuestion()
        case .loseTurn:
            // Strict mode: cancel player's move and let AI move
            isQuizSheetPresented = false
            pendingMove = nil
            selectedAnswerIndex = nil
            activeQuestion = nil
            selectedSquare = nil
            legalMovesForSelection = []

            // Only pass turn if king is not currently in check
            if !board.isInCheck(playerColor) {
                board.passTurn()
                triggerAIMove()
            }
        }
    }

    func cancelPendingMove() {
        guard selectedAnswerIndex == nil else { return }
        isQuizSheetPresented = false
        pendingMove = nil
        activeQuestion = nil
    }

    // MARK: - Move Execution & Auto Level-Up on Win

    private func commitPlayerMove(_ move: Move, subject: QuizSubject, answeredCorrectly: Bool) {
        // Save snapshot for Undo before player's move
        boardSnapshots.append((board, lastMove, moveHistory))

        let san = board.formatSAN(for: move)
        let moveNum = board.fullMoveNumber
        board.applyMove(move)
        lastMove = move
        selectedSquare = nil
        legalMovesForSelection = []
        moveHistory.append(MoveRecord(
            moveNumber: moveNum,
            move: move,
            san: san,
            quizSubject: subject,
            answeredCorrectly: answeredCorrectly
        ))
        triggerImpactHaptic(.medium)

        checkOutcomeAndContinue()
    }

    private func checkOutcomeAndContinue() {
        let result = board.evaluateOutcome()
        outcome = result

        if result.isGameOver {
            handleGameFinished(result)
        } else if board.activeColor != playerColor {
            triggerAIMove()
        }
    }

    private func triggerAIMove() {
        aiTask?.cancel()
        isAIThinking = true
        let boardCopy = board
        let level = currentLevel

        aiTask = Task {
            // Brief natural pacing delay on fast easy levels
            let start = Date()
            let bestMove = await chessAI.findBestMove(board: boardCopy, level: level)
            let elapsed = Date().timeIntervalSince(start)
            if elapsed < 0.35 {
                try? await Task.sleep(nanoseconds: UInt64((0.35 - elapsed) * 1_000_000_000))
            }

            guard !Task.isCancelled else { return }
            self.isAIThinking = false

            if let aiMove = bestMove {
                let san = self.board.formatSAN(for: aiMove)
                let moveNum = self.board.fullMoveNumber
                self.board.applyMove(aiMove)
                self.lastMove = aiMove
                self.moveHistory.append(MoveRecord(
                    moveNumber: moveNum,
                    move: aiMove,
                    san: san,
                    quizSubject: nil,
                    answeredCorrectly: nil
                ))
                self.triggerImpactHaptic(.light)

                let postOutcome = self.board.evaluateOutcome()
                self.outcome = postOutcome
                if postOutcome.isGameOver {
                    self.handleGameFinished(postOutcome)
                }
            }
        }
    }

    private func handleGameFinished(_ result: GameOutcome) {
        if result.didPlayerWin(playerColor: playerColor) {
            progress.gamesWon += 1
            previousLevelBeforeWin = currentLevel

            if let next = currentLevel.nextLevel {
                // AUTOMATICALLY INCREASE DIFFICULTY LEVEL ON WIN
                promotedLevelAfterWin = next
                progress.currentLevel = next
                if next.rawValue > progress.highestUnlockedLevelRaw {
                    progress.highestUnlockedLevel = next
                }
            } else {
                // Already at Grandmaster (Level 8)
                promotedLevelAfterWin = .grandmaster
                progress.grandmasterWins += 1
            }

            triggerNotificationHaptic(.success)
            isVictorySheetPresented = true
            startAutoNextGameCountdown()
        } else if case .checkmate = result {
            progress.gamesLost += 1
            triggerNotificationHaptic(.error)
        } else {
            progress.gamesDrawn += 1
            triggerNotificationHaptic(.warning)
        }
    }

    private func startAutoNextGameCountdown() {
        countdownTask?.cancel()
        autoNextGameCountdown = 4
        countdownTask = Task {
            for remaining in stride(from: 4, through: 1, by: -1) {
                self.autoNextGameCountdown = remaining
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                if Task.isCancelled { return }
            }
            if !Task.isCancelled && self.isVictorySheetPresented {
                self.startNewGame(level: self.promotedLevelAfterWin)
            }
        }
    }

    func cancelAutoNextGameCountdown() {
        countdownTask?.cancel()
        isVictorySheetPresented = false
    }

    func resetAllProgress() {
        progress = PlayerProgress()
        startNewGame(level: .beginner)
    }

    // MARK: - Question Queue Management

    private func refillQuestionQueues() {
        if mathQueue.isEmpty {
            mathQueue = Grade6QuestionBank.mathQuestions.shuffled()
        }
        if englishQueue.isEmpty {
            englishQueue = Grade6QuestionBank.englishQuestions.shuffled()
        }
    }

    private func drawNextQuestion() -> QuizQuestion {
        refillQuestionQueues()
        let chosenSubject: QuizSubject
        switch subjectMode {
        case .mathOnly:
            chosenSubject = .math
        case .englishOnly:
            chosenSubject = .english
        case .mixed:
            chosenSubject = nextMixedSubject
            nextMixedSubject = (nextMixedSubject == .math) ? .english : .math
        }

        if chosenSubject == .math {
            if mathQueue.isEmpty { mathQueue = Grade6QuestionBank.mathQuestions.shuffled() }
            return mathQueue.removeLast()
        } else {
            if englishQueue.isEmpty { englishQueue = Grade6QuestionBank.englishQuestions.shuffled() }
            return englishQueue.removeLast()
        }
    }

    // MARK: - Persistence & Haptics

    private func saveProgress() {
        if let data = try? JSONEncoder().encode(progress) {
            UserDefaults.standard.set(data, forKey: Keys.progress)
        }
    }

    private func triggerImpactHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        guard hapticsEnabled else { return }
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }

    private func triggerNotificationHaptic(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        guard hapticsEnabled else { return }
        let generator = UINotificationFeedbackGenerator(type: type)
        generator.notificationOccurred(type)
    }
}
