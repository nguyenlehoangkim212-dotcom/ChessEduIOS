import Foundation

/// Chess-Expert Multi-Tier AI Engine (600 Elo Beginner up to 2400 Elo Grandmaster)
/// Features: Opening Book, Iterative Deepening, Negamax Alpha-Beta Pruning,
/// Quiescence Search, Transposition Table, MVV-LVA, Killer Moves,
/// Tapered Piece-Square Tables, Bishop Pair, Passed Pawns, Rook on Open File & King Safety.
actor ChessAI {

    private enum TTFlag {
        case exact
        case lowerBound
        case upperBound
    }

    private struct TTEntry {
        let depth: Int
        let score: Int
        let flag: TTFlag
        let bestMoveUCI: String?
    }

    private var transpositionTable: [UInt64: TTEntry] = [:]
    private let maxTTEntries = 65_536
    private var killerMoves: [[Move?]] = Array(repeating: [nil, nil], count: 32)
    private var nodesSearched: Int = 0
    private var searchDeadline: Date = .distantFuture
    private var timeExpired: Bool = false

    // MARK: - Public API

    func findBestMove(board: ChessBoard, level: DifficultyLevel) -> Move? {
        let legalMoves = board.legalMoves()
        guard !legalMoves.isEmpty else { return nil }
        if legalMoves.count == 1 { return legalMoves[0] }

        // 1. Grandmaster / Master Opening Book check
        if level.useOpeningBook, let bookMove = lookupOpeningBook(board: board, legalMoves: legalMoves) {
            return bookMove
        }

        // 2. Beginner level occasional human-like mistake for enjoyable learning
        if level == .beginner && Double.random(in: 0...1) < 0.28 {
            return legalMoves.randomElement()
        }

        // 3. Prepare Search
        if transpositionTable.count > maxTTEntries {
            transpositionTable.removeAll(keepingCapacity: true)
        }
        killerMoves = Array(repeating: [nil, nil], count: 32)
        nodesSearched = 0
        timeExpired = false
        searchDeadline = Date().addingTimeInterval(Double(level.timeBudgetMs) / 1000.0)

        var workingBoard = board
        var bestMove: Move = legalMoves[0]
        var scoredMoves: [(Move, Int)] = []

        // Iterative Deepening from depth 1 up to target searchDepth
        for depth in 1...level.searchDepth {
            var currentBestMove = bestMove
            var currentBestScore = -1_000_000
            var alpha = -1_000_000
            let beta = 1_000_000
            var iterationScores: [(Move, Int)] = []

            let ordered = orderMoves(
                legalMoves,
                board: workingBoard,
                ply: 0,
                ttMoveUCI: transpositionTable[workingBoard.zobristHash]?.bestMoveUCI
            )

            for move in ordered {
                let undo = workingBoard.makeMoveForSearch(move)
                let score = -negamax(
                    board: &workingBoard,
                    depth: depth - 1,
                    alpha: -beta,
                    beta: -alpha,
                    ply: 1,
                    level: level
                )
                workingBoard.unmakeMoveForSearch(undo)

                if timeExpired && depth > 1 {
                    break
                }

                iterationScores.append((move, score))
                if score > currentBestScore {
                    currentBestScore = score
                    currentBestMove = move
                }
                if score > alpha {
                    alpha = score
                }
            }

            if timeExpired && depth > 1 {
                break
            }

            bestMove = currentBestMove
            scoredMoves = iterationScores

            // Stop early if forced mate found
            if currentBestScore > 90_000 {
                break
            }
        }

        // 4. Apply controlled centipawn noise on lower levels so difficulty scales smoothly
        let noise = level.randomnessCentipawns
        if noise > 0 && !scoredMoves.isEmpty {
            let noisy = scoredMoves.map { (move, score) -> (Move, Int) in
                let jitter = Int.random(in: -noise...noise)
                return (move, score + jitter)
            }
            if let picked = noisy.max(by: { $0.1 < $1.1 })?.0 {
                return picked
            }
        }

        return bestMove
    }

    /// Chess Coach Hint: recommends a strong move for the student
    func suggestHintMove(board: ChessBoard) -> Move? {
        findBestMove(board: board, level: .fideMaster)
    }

    // MARK: - Negamax with Alpha-Beta Pruning & Transposition Table

    private func negamax(
        board: inout ChessBoard,
        depth: Int,
        alpha initialAlpha: Int,
        beta initialBeta: Int,
        ply: Int,
        level: DifficultyLevel
    ) -> Int {
        nodesSearched += 1
        if (nodesSearched & 2047) == 0 && Date() >= searchDeadline {
            timeExpired = true
            return 0
        }

        var alpha = initialAlpha
        var beta = initialBeta
        let origAlpha = alpha

        // Transposition Table Lookup
        let hash = board.zobristHash
        var ttMoveUCI: String? = nil
        if level.rawValue >= DifficultyLevel.fideMaster.rawValue, let entry = transpositionTable[hash] {
            ttMoveUCI = entry.bestMoveUCI
            if entry.depth >= depth {
                switch entry.flag {
                case .exact: return entry.score
                case .lowerBound: alpha = max(alpha, entry.score)
                case .upperBound: beta = min(beta, entry.score)
                }
                if alpha >= beta {
                    return entry.score
                }
            }
        }

        let inCheck = board.isInCheck(board.activeColor)
        let effectiveDepth = (inCheck && ply < 10 && level.rawValue >= 5) ? depth + 1 : depth

        if effectiveDepth <= 0 {
            if level.useQuiescence {
                return quiescence(board: &board, alpha: alpha, beta: beta, ply: ply, level: level)
            } else {
                return evaluate(board: board, level: level)
            }
        }

        let moves = board.legalMoves()
        if moves.isEmpty {
            if inCheck {
                return -100_000 + ply // Prefer faster checkmates
            } else {
                return 0 // Stalemate
            }
        }

        if board.halfMoveClock >= 100 || board.isInsufficientMaterial() {
            return 0
        }

        let ordered = orderMoves(moves, board: board, ply: ply, ttMoveUCI: ttMoveUCI)
        var bestScore = -1_000_000
        var bestMove: Move? = nil

        for (index, move) in ordered.enumerated() {
            let undo = board.makeMoveForSearch(move)
            var score: Int

            // Late Move Reduction (LMR) for quiet late moves at high levels
            let canReduce = level.rawValue >= 7 &&
                effectiveDepth >= 3 &&
                index >= 4 &&
                !inCheck &&
                !move.isCapture &&
                move.promotion == nil

            if canReduce {
                score = -negamax(
                    board: &board,
                    depth: effectiveDepth - 2,
                    alpha: -alpha - 1,
                    beta: -alpha,
                    ply: ply + 1,
                    level: level
                )
                if score > alpha {
                    score = -negamax(
                        board: &board,
                        depth: effectiveDepth - 1,
                        alpha: -beta,
                        beta: -alpha,
                        ply: ply + 1,
                        level: level
                    )
                }
            } else {
                score = -negamax(
                    board: &board,
                    depth: effectiveDepth - 1,
                    alpha: -beta,
                    beta: -alpha,
                    ply: ply + 1,
                    level: level
                )
            }

            board.unmakeMoveForSearch(undo)

            if timeExpired { return 0 }

            if score > bestScore {
                bestScore = score
                bestMove = move
            }
            if score > alpha {
                alpha = score
            }
            if alpha >= beta {
                if !move.isCapture && ply < killerMoves.count {
                    killerMoves[ply][1] = killerMoves[ply][0]
                    killerMoves[ply][0] = move
                }
                break
            }
        }

        // Store in Transposition Table
        if level.rawValue >= DifficultyLevel.fideMaster.rawValue {
            let flag: TTFlag
            if bestScore <= origAlpha {
                flag = .upperBound
            } else if bestScore >= beta {
                flag = .lowerBound
            } else {
                flag = .exact
            }
            transpositionTable[hash] = TTEntry(
                depth: effectiveDepth,
                score: bestScore,
                flag: flag,
                bestMoveUCI: bestMove?.uciString
            )
        }

        return bestScore
    }

    // MARK: - Quiescence Search (Prevents Horizon Effect)

    private func quiescence(
        board: inout ChessBoard,
        alpha initialAlpha: Int,
        beta: Int,
        ply: Int,
        level: DifficultyLevel
    ) -> Int {
        nodesSearched += 1
        if (nodesSearched & 2047) == 0 && Date() >= searchDeadline {
            timeExpired = true
            return 0
        }

        var alpha = initialAlpha
        let standPat = evaluate(board: board, level: level)
        if standPat >= beta { return beta }
        if standPat > alpha { alpha = standPat }
        if ply >= 14 { return standPat }

        let captures = board.legalCaptureMoves()
        let ordered = orderMoves(captures, board: board, ply: ply, ttMoveUCI: nil)

        for move in ordered {
            // Delta pruning for obviously losing captures
            if let cap = move.capturedPiece,
               standPat + cap.type.materialValue + 200 < alpha && move.promotion == nil {
                continue
            }

            let undo = board.makeMoveForSearch(move)
            let score = -quiescence(board: &board, alpha: -beta, beta: -alpha, ply: ply + 1, level: level)
            board.unmakeMoveForSearch(undo)

            if timeExpired { return 0 }
            if score >= beta { return beta }
            if score > alpha { alpha = score }
        }
        return alpha
    }

    // MARK: - Move Ordering (TT -> Promotions -> MVV-LVA -> Killers -> Center)

    private func orderMoves(_ moves: [Move], board: ChessBoard, ply: Int, ttMoveUCI: String?) -> [Move] {
        return moves.sorted { a, b in
            moveOrderScore(a, ply: ply, ttMoveUCI: ttMoveUCI) > moveOrderScore(b, ply: ply, ttMoveUCI: ttMoveUCI)
        }
    }

    private func moveOrderScore(_ move: Move, ply: Int, ttMoveUCI: String?) -> Int {
        if let tt = ttMoveUCI, move.uciString == tt {
            return 100_000
        }
        var score = 0
        if let cap = move.capturedPiece {
            // MVV-LVA: Most Valuable Victim - Least Valuable Attacker
            score += 10_000 + cap.type.materialValue * 10 - move.movingPiece.type.materialValue
        }
        if let promo = move.promotion {
            score += 9_000 + promo.materialValue
        }
        if ply < killerMoves.count {
            if killerMoves[ply][0] == move { score += 8_000 }
            else if killerMoves[ply][1] == move { score += 7_500 }
        }
        if move.isCastleKingSide || move.isCastleQueenSide {
            score += 500
        }
        // Slight preference for central destination squares
        let centerDist = abs(3.5 - Double(move.to.row)) + abs(3.5 - Double(move.to.col))
        score += Int((7.0 - centerDist) * 10)
        return score
    }

    // MARK: - Grandmaster-Grade Static Evaluation

    private func evaluate(board: ChessBoard, level: DifficultyLevel) -> Int {
        var scoreWhite = 0
        var whiteBishops = 0
        var blackBishops = 0
        var nonPawnMaterial = 0
        var whitePawnFiles = Array(repeating: 0, count: 8)
        var blackPawnFiles = Array(repeating: 0, count: 8)

        // First pass: material + phase calculation + pawn file counts
        for idx in 0..<64 {
            guard let p = board.squares[idx] else { continue }
            if p.type != .pawn && p.type != .king {
                nonPawnMaterial += p.type.materialValue
            }
            if p.type == .pawn {
                if p.color == .white { whitePawnFiles[idx % 8] += 1 }
                else { blackPawnFiles[idx % 8] += 1 }
            }
            if p.type == .bishop {
                if p.color == .white { whiteBishops += 1 }
                else { blackBishops += 1 }
            }
        }

        let isEndgame = nonPawnMaterial <= 2600
        let usePST = level.usePositionalEval
        let useAdvanced = level.rawValue >= DifficultyLevel.fideMaster.rawValue

        for idx in 0..<64 {
            guard let p = board.squares[idx] else { continue }
            let row = idx / 8
            let col = idx % 8
            let pstIdx = (p.color == .white) ? idx : ((7 - row) * 8 + col)

            var val = p.type.materialValue
            if usePST {
                val += pieceSquareBonus(type: p.type, index: pstIdx, isEndgame: isEndgame)
            }

            if useAdvanced {
                // Rook on open or semi-open file
                if p.type == .rook {
                    let friendlyPawns = (p.color == .white) ? whitePawnFiles[col] : blackPawnFiles[col]
                    let enemyPawns = (p.color == .white) ? blackPawnFiles[col] : whitePawnFiles[col]
                    if friendlyPawns == 0 {
                        val += (enemyPawns == 0) ? 24 : 12
                    }
                    // Rook on 7th rank
                    if (p.color == .white && row == 1) || (p.color == .black && row == 6) {
                        val += 22
                    }
                }

                // Pawn structure: doubled pawns penalty & passed pawn bonus
                if p.type == .pawn {
                    let friendlyCount = (p.color == .white) ? whitePawnFiles[col] : blackPawnFiles[col]
                    if friendlyCount > 1 {
                        val -= 14
                    }
                    // Passed pawn check
                    if isPassedPawn(board: board, row: row, col: col, color: p.color) {
                        let advance = (p.color == .white) ? (6 - row) : (row - 1)
                        val += 15 + advance * advance * 5
                    }
                }

                // King pawn shield in middlegame
                if p.type == .king && !isEndgame {
                    val += kingShelterBonus(board: board, row: row, col: col, color: p.color)
                }
            }

            if p.color == .white {
                scoreWhite += val
            } else {
                scoreWhite -= val
            }
        }

        // Bishop Pair bonus
        if usePST {
            if whiteBishops >= 2 { scoreWhite += 35 }
            if blackBishops >= 2 { scoreWhite -= 35 }
        }

        // Tempo bonus
        scoreWhite += (board.activeColor == .white) ? 10 : -10

        return (board.activeColor == .white) ? scoreWhite : -scoreWhite
    }

    private func isPassedPawn(board: ChessBoard, row: Int, col: Int, color: PieceColor) -> Bool {
        let dir = (color == .white) ? -1 : 1
        var r = row + dir
        while r >= 0 && r < 8 {
            for c in max(0, col - 1)...min(7, col + 1) {
                if let p = board.squares[r * 8 + c], p.color != color && p.type == .pawn {
                    return false
                }
            }
            r += dir
        }
        return true
    }

    private func kingShelterBonus(board: ChessBoard, row: Int, col: Int, color: PieceColor) -> Int {
        let shieldRow = (color == .white) ? row - 1 : row + 1
        guard shieldRow >= 0 && shieldRow < 8 else { return 0 }
        var bonus = 0
        for c in max(0, col - 1)...min(7, col + 1) {
            if let p = board.squares[shieldRow * 8 + c], p.color == color && p.type == .pawn {
                bonus += 12
            }
        }
        return bonus
    }

    // MARK: - Classical Opening Book (Grandmaster Repertoire)

    private func lookupOpeningBook(board: ChessBoard, legalMoves: [Move]) -> Move? {
        guard let candidates = Self.openingBook[board.positionKey], !candidates.isEmpty else {
            return nil
        }
        let matching = candidates.compactMap { uci in
            legalMoves.first { $0.uciString == uci }
        }
        return matching.randomElement()
    }

    private static let openingBook: [String: [String]] = [
        // Starting position (White)
        "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -": ["e2e4", "d2d4", "c2c4", "g1f3"],
        // After 1. e4 (Black: Sicilian, Open Game, French, Caro-Kann)
        "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3": ["c7c5", "e7e5", "e7e6", "c7c6"],
        // After 1. d4 (Black: Queen's Gambit Declined, King's Indian, Nimzo)
        "rnbqkbnr/pppppppp/8/8/3P4/8/PPP1PPPP/RNBQKBNR b KQkq d3": ["d7d5", "g8f6"],
        // After 1. c4
        "rnbqkbnr/pppppppp/8/8/2P5/8/PP1PPPPP/RNBQKBNR b KQkq c3": ["e7e5", "g8f6", "c7c5"],
        // After 1. Nf3
        "rnbqkbnr/pppppppp/8/8/8/5N2/PPPPPPPP/RNBQKB1R b KQkq -": ["d7d5", "g8f6", "c7c5"],
        // After 1. e4 e5
        "rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq e6": ["g1f3", "f1c4", "b1c3"],
        // After 1. e4 e5 2. Nf3
        "rnbqkbnr/pppp1ppp/8/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R b KQkq -": ["b8c6", "g8f6"],
        // After 1. e4 e5 2. Nf3 Nc6 (Ruy Lopez, Italian, Scotch)
        "r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq -": ["f1b5", "f1c4", "d2d4"],
        // Ruy Lopez: 1. e4 e5 2. Nf3 Nc6 3. Bb5
        "r1bqkbnr/pppp1ppp/2n5/1B2p3/4P3/5N2/PPPP1PPP/RNBQK2R b KQkq -": ["a7a6", "g8f6"],
        // Italian Game: 1. e4 e5 2. Nf3 Nc6 3. Bc4
        "r1bqkbnr/pppp1ppp/2n5/4p3/2B1P3/5N2/PPPP1PPP/RNBQK2R b KQkq -": ["f8c5", "g8f6"],
        // Sicilian: 1. e4 c5
        "rnbqkbnr/pp1ppppp/8/2p5/4P3/8/PPPP1PPP/RNBQKBNR w KQkq c6": ["g1f3", "b1c3"],
        // Sicilian: 1. e4 c5 2. Nf3
        "rnbqkbnr/pp1ppppp/8/2p5/4P3/5N2/PPPP1PPP/RNBQKB1R b KQkq -": ["d7d6", "b8c6", "e7e6"],
        // Sicilian: 1. e4 c5 2. Nf3 d6
        "rnbqkbnr/pp2pppp/3p4/2p5/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq -": ["d2d4", "f1b5"],
        // Queen's Gambit: 1. d4 d5
        "rnbqkbnr/ppp1pppp/8/3p4/3P4/8/PPP1PPPP/RNBQKBNR w KQkq d6": ["c2c4", "g1f3", "c1f4"],
        // Queen's Gambit: 1. d4 d5 2. c4
        "rnbqkbnr/ppp1pppp/8/3p4/2PP4/8/PP2PPPP/RNBQKBNR b KQkq c3": ["e7e6", "c7c6"],
        // Indian Defense: 1. d4 Nf6
        "rnbqkb1r/pppppppp/5n2/8/3P4/8/PPP1PPPP/RNBQKBNR w KQkq -": ["c2c4", "g1f3", "c1f4"],
        // Indian Defense: 1. d4 Nf6 2. c4
        "rnbqkb1r/pppppppp/5n2/8/2PP4/8/PP2PPPP/RNBQKBNR b KQkq c3": ["e7e6", "g7g6"],
        // French Defense: 1. e4 e6
        "rnbqkbnr/pppp1ppp/4p3/8/4P3/8/PPPP1PPP/RNBQKBNR w KQkq -": ["d2d4", "d2d3"],
        // Caro-Kann: 1. e4 c6
        "rnbqkbnr/pp1ppppp/2p5/8/4P3/8/PPPP1PPP/RNBQKBNR w KQkq -": ["d2d4", "b1c3"]
    ]

    // MARK: - Piece-Square Tables (White perspective, index 0 = a8 .. 63 = h1)

    private func pieceSquareBonus(type: PieceType, index: Int, isEndgame: Bool) -> Int {
        switch type {
        case .pawn: return Self.pawnPST[index]
        case .knight: return Self.knightPST[index]
        case .bishop: return Self.bishopPST[index]
        case .rook: return Self.rookPST[index]
        case .queen: return Self.queenPST[index]
        case .king: return isEndgame ? Self.kingEndPST[index] : Self.kingMidPST[index]
        }
    }

    private static let pawnPST: [Int] = [
         0,  0,  0,  0,  0,  0,  0,  0,
        50, 50, 50, 50, 50, 50, 50, 50,
        10, 10, 20, 30, 30, 20, 10, 10,
         5,  5, 10, 27, 27, 10,  5,  5,
         0,  0,  0, 24, 24,  0,  0,  0,
         5, -5,-10,  0,  0,-10, -5,  5,
         5, 10, 10,-22,-22, 10, 10,  5,
         0,  0,  0,  0,  0,  0,  0,  0
    ]

    private static let knightPST: [Int] = [
       -50,-40,-30,-30,-30,-30,-40,-50,
       -40,-20,  0,  0,  0,  0,-20,-40,
       -30,  0, 10, 15, 15, 10,  0,-30,
       -30,  5, 15, 22, 22, 15,  5,-30,
       -30,  0, 15, 22, 22, 15,  0,-30,
       -30,  5, 10, 15, 15, 10,  5,-30,
       -40,-20,  0,  5,  5,  0,-20,-40,
       -50,-40,-30,-30,-30,-30,-40,-50
    ]

    private static let bishopPST: [Int] = [
       -20,-10,-10,-10,-10,-10,-10,-20,
       -10,  0,  0,  0,  0,  0,  0,-10,
       -10,  0,  6, 10, 10,  6,  0,-10,
       -10,  5,  6, 12, 12,  6,  5,-10,
       -10,  0, 10, 12, 12, 10,  0,-10,
       -10, 10, 10, 10, 10, 10, 10,-10,
       -10,  5,  0,  0,  0,  0,  5,-10,
       -20,-10,-10,-10,-10,-10,-10,-20
    ]

    private static let rookPST: [Int] = [
         0,  0,  0,  0,  0,  0,  0,  0,
         5, 10, 10, 10, 10, 10, 10,  5,
        -5,  0,  0,  0,  0,  0,  0, -5,
        -5,  0,  0,  0,  0,  0,  0, -5,
        -5,  0,  0,  0,  0,  0,  0, -5,
        -5,  0,  0,  0,  0,  0,  0, -5,
        -5,  0,  0,  0,  0,  0,  0, -5,
         0,  0,  0,  6,  6,  0,  0,  0
    ]

    private static let queenPST: [Int] = [
       -20,-10,-10, -5, -5,-10,-10,-20,
       -10,  0,  0,  0,  0,  0,  0,-10,
       -10,  0,  5,  5,  5,  5,  0,-10,
        -5,  0,  5,  5,  5,  5,  0, -5,
         0,  0,  5,  5,  5,  5,  0, -5,
       -10,  5,  5,  5,  5,  5,  0,-10,
       -10,  0,  5,  0,  0,  0,  0,-10,
       -20,-10,-10, -5, -5,-10,-10,-20
    ]

    private static let kingMidPST: [Int] = [
       -30,-40,-40,-50,-50,-40,-40,-30,
       -30,-40,-40,-50,-50,-40,-40,-30,
       -30,-40,-40,-50,-50,-40,-40,-30,
       -30,-40,-40,-50,-50,-40,-40,-30,
       -20,-30,-30,-40,-40,-30,-30,-20,
       -10,-20,-20,-20,-20,-20,-20,-10,
        20, 20,  0,  0,  0,  0, 20, 20,
        20, 32, 10,  0,  0, 10, 32, 20
    ]

    private static let kingEndPST: [Int] = [
       -50,-40,-30,-20,-20,-30,-40,-50,
       -30,-20,-10,  0,  0,-10,-20,-30,
       -30,-10, 20, 30, 30, 20,-10,-30,
       -30,-10, 30, 40, 40, 30,-10,-30,
       -30,-10, 30, 40, 40, 30,-10,-30,
       -30,-10, 20, 30, 30, 20,-10,-30,
       -30,-30,  0,  0,  0,  0,-30,-30,
       -50,-30,-30,-30,-30,-30,-30,-50
    ]
}
