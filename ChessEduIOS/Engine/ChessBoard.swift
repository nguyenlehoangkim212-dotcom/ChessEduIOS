import Foundation

/// Full FIDE-compliant Chess Board Engine with Zobrist hashing, SAN notation, and fast move generation.
struct ChessBoard: Sendable {
    var squares: [Piece?]
    var activeColor: PieceColor
    var castlingRights: CastlingRights
    var enPassantTarget: Square?
    var halfMoveClock: Int
    var fullMoveNumber: Int
    var positionHistory: [UInt64]
    var zobristHash: UInt64

    /// Undo snapshot for fast search tree make/unmake
    struct UndoState: Sendable {
        let move: Move
        let castlingRights: CastlingRights
        let enPassantTarget: Square?
        let halfMoveClock: Int
        let fullMoveNumber: Int
        let previousHash: UInt64
    }

    init() {
        self.squares = Array(repeating: nil, count: 64)
        self.activeColor = .white
        self.castlingRights = CastlingRights()
        self.enPassantTarget = nil
        self.halfMoveClock = 0
        self.fullMoveNumber = 1
        self.positionHistory = []
        self.zobristHash = 0
        setupInitialPosition()
    }

    mutating func setupInitialPosition() {
        squares = Array(repeating: nil, count: 64)
        let backRank: [PieceType] = [.rook, .knight, .bishop, .queen, .king, .bishop, .knight, .rook]

        for col in 0..<8 {
            squares[0 * 8 + col] = Piece(color: .black, type: backRank[col])
            squares[1 * 8 + col] = Piece(color: .black, type: .pawn)
            squares[6 * 8 + col] = Piece(color: .white, type: .pawn)
            squares[7 * 8 + col] = Piece(color: .white, type: backRank[col])
        }

        activeColor = .white
        castlingRights = CastlingRights()
        enPassantTarget = nil
        halfMoveClock = 0
        fullMoveNumber = 1
        zobristHash = computeZobristHash()
        positionHistory = [zobristHash]
    }

    @inline(__always)
    func piece(at square: Square) -> Piece? {
        guard square.isValid else { return nil }
        return squares[square.index]
    }

    @inline(__always)
    func piece(row: Int, col: Int) -> Piece? {
        guard row >= 0 && row < 8 && col >= 0 && col < 8 else { return nil }
        return squares[row * 8 + col]
    }

    func findKing(color: PieceColor) -> Square? {
        for idx in 0..<64 {
            if let p = squares[idx], p.color == color && p.type == .king {
                return Square(index: idx)
            }
        }
        return nil
    }

    // MARK: - Attack & Check Detection

    func isSquareAttacked(_ target: Square, by attackerColor: PieceColor) -> Bool {
        let r = target.row
        let c = target.col

        // 1. Pawn attacks
        let pawnDir = (attackerColor == .white) ? 1 : -1
        let pr = r + pawnDir
        if pr >= 0 && pr < 8 {
            if c - 1 >= 0, let p = squares[pr * 8 + (c - 1)], p.color == attackerColor && p.type == .pawn {
                return true
            }
            if c + 1 < 8, let p = squares[pr * 8 + (c + 1)], p.color == attackerColor && p.type == .pawn {
                return true
            }
        }

        // 2. Knight attacks
        let knightOffsets = [(-2,-1), (-2,1), (-1,-2), (-1,2), (1,-2), (1,2), (2,-1), (2,1)]
        for (dr, dc) in knightOffsets {
            let nr = r + dr, nc = c + dc
            if nr >= 0 && nr < 8 && nc >= 0 && nc < 8 {
                if let p = squares[nr * 8 + nc], p.color == attackerColor && p.type == .knight {
                    return true
                }
            }
        }

        // 3. King attacks
        for dr in -1...1 {
            for dc in -1...1 where !(dr == 0 && dc == 0) {
                let kr = r + dr, kc = c + dc
                if kr >= 0 && kr < 8 && kc >= 0 && kc < 8 {
                    if let p = squares[kr * 8 + kc], p.color == attackerColor && p.type == .king {
                        return true
                    }
                }
            }
        }

        // 4. Orthogonal sliders (Rook / Queen)
        let orthoDirs = [(-1, 0), (1, 0), (0, -1), (0, 1)]
        for (dr, dc) in orthoDirs {
            var nr = r + dr, nc = c + dc
            while nr >= 0 && nr < 8 && nc >= 0 && nc < 8 {
                if let p = squares[nr * 8 + nc] {
                    if p.color == attackerColor && (p.type == .rook || p.type == .queen) {
                        return true
                    }
                    break
                }
                nr += dr
                nc += dc
            }
        }

        // 5. Diagonal sliders (Bishop / Queen)
        let diagDirs = [(-1, -1), (-1, 1), (1, -1), (1, 1)]
        for (dr, dc) in diagDirs {
            var nr = r + dr, nc = c + dc
            while nr >= 0 && nr < 8 && nc >= 0 && nc < 8 {
                if let p = squares[nr * 8 + nc] {
                    if p.color == attackerColor && (p.type == .bishop || p.type == .queen) {
                        return true
                    }
                    break
                }
                nr += dr
                nc += dc
            }
        }

        return false
    }

    func isInCheck(_ color: PieceColor) -> Bool {
        guard let kingSq = findKing(color: color) else { return false }
        return isSquareAttacked(kingSq, by: color.opposite)
    }

    // MARK: - Legal Move Generation

    func legalMoves(for color: PieceColor? = nil) -> [Move] {
        let side = color ?? activeColor
        let pseudo = pseudoLegalMoves(for: side)
        var copy = self
        var legal: [Move] = []
        legal.reserveCapacity(pseudo.count)

        for move in pseudo {
            let undo = copy.makeMoveForSearch(move)
            if !copy.isInCheck(side) {
                legal.append(move)
            }
            copy.unmakeMoveForSearch(undo)
        }
        return legal
    }

    func legalMoves(from square: Square) -> [Move] {
        guard let piece = piece(at: square), piece.color == activeColor else { return [] }
        return legalMoves(for: activeColor).filter { $0.from == square }
    }

    func legalCaptureMoves(for color: PieceColor? = nil) -> [Move] {
        let side = color ?? activeColor
        return legalMoves(for: side).filter { $0.isCapture || $0.promotion != nil }
    }

    private func pseudoLegalMoves(for color: PieceColor) -> [Move] {
        var moves: [Move] = []
        moves.reserveCapacity(48)

        for idx in 0..<64 {
            guard let piece = squares[idx], piece.color == color else { continue }
            let from = Square(index: idx)
            switch piece.type {
            case .pawn:
                generatePawnMoves(from: from, piece: piece, into: &moves)
            case .knight:
                generateKnightMoves(from: from, piece: piece, into: &moves)
            case .bishop:
                generateSlidingMoves(from: from, piece: piece, dirs: [(-1,-1), (-1,1), (1,-1), (1,1)], into: &moves)
            case .rook:
                generateSlidingMoves(from: from, piece: piece, dirs: [(-1,0), (1,0), (0,-1), (0,1)], into: &moves)
            case .queen:
                generateSlidingMoves(
                    from: from, piece: piece,
                    dirs: [(-1,-1), (-1,1), (1,-1), (1,1), (-1,0), (1,0), (0,-1), (0,1)],
                    into: &moves
                )
            case .king:
                generateKingMoves(from: from, piece: piece, into: &moves)
            }
        }
        return moves
    }

    private func generatePawnMoves(from: Square, piece: Piece, into moves: inout [Move]) {
        let dir = (piece.color == .white) ? -1 : 1
        let startRow = (piece.color == .white) ? 6 : 1
        let promoRow = (piece.color == .white) ? 0 : 7

        let oneStepRow = from.row + dir
        if oneStepRow >= 0 && oneStepRow < 8 {
            let oneStep = Square(row: oneStepRow, col: from.col)
            if squares[oneStep.index] == nil {
                if oneStepRow == promoRow {
                    for pt in PieceType.promotableTypes {
                        moves.append(Move(from: from, to: oneStep, movingPiece: piece, promotion: pt))
                    }
                } else {
                    moves.append(Move(from: from, to: oneStep, movingPiece: piece))
                    // Double push from starting rank
                    if from.row == startRow {
                        let twoStep = Square(row: from.row + 2 * dir, col: from.col)
                        if squares[twoStep.index] == nil {
                            moves.append(Move(from: from, to: twoStep, movingPiece: piece))
                        }
                    }
                }
            }

            // Captures & En Passant
            for dc in [-1, 1] {
                let nc = from.col + dc
                guard nc >= 0 && nc < 8 else { continue }
                let target = Square(row: oneStepRow, col: nc)
                if let occupant = squares[target.index], occupant.color != piece.color {
                    if oneStepRow == promoRow {
                        for pt in PieceType.promotableTypes {
                            moves.append(Move(from: from, to: target, movingPiece: piece, capturedPiece: occupant, promotion: pt))
                        }
                    } else {
                        moves.append(Move(from: from, to: target, movingPiece: piece, capturedPiece: occupant))
                    }
                } else if let ep = enPassantTarget, ep == target {
                    let capturedPawnSq = Square(row: from.row, col: nc)
                    let capturedPawn = squares[capturedPawnSq.index]
                    moves.append(Move(
                        from: from,
                        to: target,
                        movingPiece: piece,
                        capturedPiece: capturedPawn,
                        isEnPassant: true
                    ))
                }
            }
        }
    }

    private func generateKnightMoves(from: Square, piece: Piece, into moves: inout [Move]) {
        let offsets = [(-2,-1), (-2,1), (-1,-2), (-1,2), (1,-2), (1,2), (2,-1), (2,1)]
        for (dr, dc) in offsets {
            let nr = from.row + dr, nc = from.col + dc
            guard nr >= 0 && nr < 8 && nc >= 0 && nc < 8 else { continue }
            let target = Square(row: nr, col: nc)
            if let occupant = squares[target.index] {
                if occupant.color != piece.color {
                    moves.append(Move(from: from, to: target, movingPiece: piece, capturedPiece: occupant))
                }
            } else {
                moves.append(Move(from: from, to: target, movingPiece: piece))
            }
        }
    }

    private func generateSlidingMoves(from: Square, piece: Piece, dirs: [(Int, Int)], into moves: inout [Move]) {
        for (dr, dc) in dirs {
            var nr = from.row + dr, nc = from.col + dc
            while nr >= 0 && nr < 8 && nc >= 0 && nc < 8 {
                let target = Square(row: nr, col: nc)
                if let occupant = squares[target.index] {
                    if occupant.color != piece.color {
                        moves.append(Move(from: from, to: target, movingPiece: piece, capturedPiece: occupant))
                    }
                    break
                } else {
                    moves.append(Move(from: from, to: target, movingPiece: piece))
                }
                nr += dr
                nc += dc
            }
        }
    }

    private func generateKingMoves(from: Square, piece: Piece, into moves: inout [Move]) {
        for dr in -1...1 {
            for dc in -1...1 where !(dr == 0 && dc == 0) {
                let nr = from.row + dr, nc = from.col + dc
                guard nr >= 0 && nr < 8 && nc >= 0 && nc < 8 else { continue }
                let target = Square(row: nr, col: nc)
                if let occupant = squares[target.index] {
                    if occupant.color != piece.color {
                        moves.append(Move(from: from, to: target, movingPiece: piece, capturedPiece: occupant))
                    }
                } else {
                    moves.append(Move(from: from, to: target, movingPiece: piece))
                }
            }
        }

        // Castling
        let homeRow = (piece.color == .white) ? 7 : 0
        guard from.row == homeRow && from.col == 4 else { return }
        guard !isSquareAttacked(from, by: piece.color.opposite) else { return }

        let canKingSide = (piece.color == .white) ? castlingRights.whiteKingSide : castlingRights.blackKingSide
        let canQueenSide = (piece.color == .white) ? castlingRights.whiteQueenSide : castlingRights.blackQueenSide

        if canKingSide {
            let fSq = Square(row: homeRow, col: 5)
            let gSq = Square(row: homeRow, col: 6)
            let rookSq = Square(row: homeRow, col: 7)
            if squares[fSq.index] == nil && squares[gSq.index] == nil,
               let rook = squares[rookSq.index], rook.color == piece.color && rook.type == .rook,
               !isSquareAttacked(fSq, by: piece.color.opposite),
               !isSquareAttacked(gSq, by: piece.color.opposite) {
                moves.append(Move(from: from, to: gSq, movingPiece: piece, isCastleKingSide: true))
            }
        }

        if canQueenSide {
            let dSq = Square(row: homeRow, col: 3)
            let cSq = Square(row: homeRow, col: 2)
            let bSq = Square(row: homeRow, col: 1)
            let rookSq = Square(row: homeRow, col: 0)
            if squares[dSq.index] == nil && squares[cSq.index] == nil && squares[bSq.index] == nil,
               let rook = squares[rookSq.index], rook.color == piece.color && rook.type == .rook,
               !isSquareAttacked(dSq, by: piece.color.opposite),
               !isSquareAttacked(cSq, by: piece.color.opposite) {
                moves.append(Move(from: from, to: cSq, movingPiece: piece, isCastleQueenSide: true))
            }
        }
    }

    // MARK: - Make / Unmake Move

    /// Applies move permanently and appends to position history for threefold repetition tracking.
    mutating func applyMove(_ move: Move) {
        _ = makeMoveForSearch(move)
        positionHistory.append(zobristHash)
    }

    /// Applies a pass turn (used only in strict competition mode when player answers wrong and loses turn)
    mutating func passTurn() {
        enPassantTarget = nil
        if activeColor == .black {
            fullMoveNumber += 1
        }
        activeColor = activeColor.opposite
        zobristHash = computeZobristHash()
    }

    /// Fast make move for AI search tree (does not allocate history array)
    @discardableResult
    mutating func makeMoveForSearch(_ move: Move) -> UndoState {
        let undo = UndoState(
            move: move,
            castlingRights: castlingRights,
            enPassantTarget: enPassantTarget,
            halfMoveClock: halfMoveClock,
            fullMoveNumber: fullMoveNumber,
            previousHash: zobristHash
        )

        squares[move.from.index] = nil

        if move.isEnPassant {
            let capturedPawnSq = Square(row: move.from.row, col: move.to.col)
            squares[capturedPawnSq.index] = nil
        }

        if let promo = move.promotion {
            squares[move.to.index] = Piece(color: move.movingPiece.color, type: promo)
        } else {
            squares[move.to.index] = move.movingPiece
        }

        // Handle Castling rook move
        if move.isCastleKingSide {
            let r = move.from.row
            let rook = squares[r * 8 + 7]
            squares[r * 8 + 7] = nil
            squares[r * 8 + 5] = rook
        } else if move.isCastleQueenSide {
            let r = move.from.row
            let rook = squares[r * 8 + 0]
            squares[r * 8 + 0] = nil
            squares[r * 8 + 3] = rook
        }

        // Update castling rights
        if move.movingPiece.type == .king {
            if move.movingPiece.color == .white {
                castlingRights.whiteKingSide = false
                castlingRights.whiteQueenSide = false
            } else {
                castlingRights.blackKingSide = false
                castlingRights.blackQueenSide = false
            }
        }
        if move.from == Square(row: 7, col: 0) || move.to == Square(row: 7, col: 0) {
            castlingRights.whiteQueenSide = false
        }
        if move.from == Square(row: 7, col: 7) || move.to == Square(row: 7, col: 7) {
            castlingRights.whiteKingSide = false
        }
        if move.from == Square(row: 0, col: 0) || move.to == Square(row: 0, col: 0) {
            castlingRights.blackQueenSide = false
        }
        if move.from == Square(row: 0, col: 7) || move.to == Square(row: 0, col: 7) {
            castlingRights.blackKingSide = false
        }

        // Update en passant square
        if move.movingPiece.type == .pawn && abs(move.to.row - move.from.row) == 2 {
            enPassantTarget = Square(row: (move.from.row + move.to.row) / 2, col: move.from.col)
        } else {
            enPassantTarget = nil
        }

        // Half-move clock & full-move number
        if move.movingPiece.type == .pawn || move.isCapture {
            halfMoveClock = 0
        } else {
            halfMoveClock += 1
        }
        if activeColor == .black {
            fullMoveNumber += 1
        }

        activeColor = activeColor.opposite
        zobristHash = computeZobristHash()
        return undo
    }

    mutating func unmakeMoveForSearch(_ undo: UndoState) {
        let move = undo.move
        activeColor = activeColor.opposite
        castlingRights = undo.castlingRights
        enPassantTarget = undo.enPassantTarget
        halfMoveClock = undo.halfMoveClock
        fullMoveNumber = undo.fullMoveNumber
        zobristHash = undo.previousHash

        squares[move.from.index] = move.movingPiece

        if move.isEnPassant {
            squares[move.to.index] = nil
            let capturedSq = Square(row: move.from.row, col: move.to.col)
            squares[capturedSq.index] = move.capturedPiece
        } else {
            squares[move.to.index] = move.capturedPiece
        }

        if move.isCastleKingSide {
            let r = move.from.row
            let rook = squares[r * 8 + 5]
            squares[r * 8 + 5] = nil
            squares[r * 8 + 7] = rook
        } else if move.isCastleQueenSide {
            let r = move.from.row
            let rook = squares[r * 8 + 3]
            squares[r * 8 + 3] = nil
            squares[r * 8 + 0] = rook
        }
    }

    // MARK: - Outcome & Rules

    func evaluateOutcome() -> GameOutcome {
        let moves = legalMoves(for: activeColor)
        if moves.isEmpty {
            if isInCheck(activeColor) {
                return .checkmate(winner: activeColor.opposite)
            } else {
                return .stalemate
            }
        }
        if isInsufficientMaterial() {
            return .drawInsufficientMaterial
        }
        if halfMoveClock >= 100 {
            return .drawFiftyMove
        }
        if positionHistory.filter({ $0 == zobristHash }).count >= 3 {
            return .drawThreefoldRepetition
        }
        return .ongoing
    }

    func isInsufficientMaterial() -> Bool {
        var whiteMinors: [(PieceType, Square)] = []
        var blackMinors: [(PieceType, Square)] = []

        for idx in 0..<64 {
            guard let p = squares[idx] else { continue }
            switch p.type {
            case .pawn, .rook, .queen:
                return false
            case .knight, .bishop:
                if p.color == .white {
                    whiteMinors.append((p.type, Square(index: idx)))
                } else {
                    blackMinors.append((p.type, Square(index: idx)))
                }
            case .king:
                continue
            }
        }

        // K vs K
        if whiteMinors.isEmpty && blackMinors.isEmpty { return true }
        // K+B vs K or K+N vs K
        if whiteMinors.count <= 1 && blackMinors.isEmpty { return true }
        if blackMinors.count <= 1 && whiteMinors.isEmpty { return true }
        // K+B vs K+B on same color square
        if whiteMinors.count == 1 && blackMinors.count == 1 &&
            whiteMinors[0].0 == .bishop && blackMinors[0].0 == .bishop &&
            whiteMinors[0].1.isLightSquare == blackMinors[0].1.isLightSquare {
            return true
        }
        return false
    }

    // MARK: - SAN & FEN Formatting

    func formatSAN(for move: Move) -> String {
        var san = ""
        if move.isCastleKingSide {
            san = "O-O"
        } else if move.isCastleQueenSide {
            san = "O-O-O"
        } else {
            let piece = move.movingPiece
            if piece.type == .pawn {
                if move.isCapture {
                    san += String(move.from.algebraic.prefix(1)) + "x"
                }
                san += move.to.algebraic
                if let promo = move.promotion {
                    san += "=" + promo.sanLetter
                }
            } else {
                san += piece.type.sanLetter
                // Disambiguation
                let others = legalMoves(for: piece.color).filter {
                    $0.from != move.from && $0.to == move.to && $0.movingPiece.type == piece.type
                }
                if !others.isEmpty {
                    let sameFile = others.contains { $0.from.col == move.from.col }
                    let sameRank = others.contains { $0.from.row == move.from.row }
                    if !sameFile {
                        san += String(move.from.algebraic.prefix(1))
                    } else if !sameRank {
                        san += String(move.from.algebraic.suffix(1))
                    } else {
                        san += move.from.algebraic
                    }
                }
                if move.isCapture { san += "x" }
                san += move.to.algebraic
            }
        }

        var next = self
        next.makeMoveForSearch(move)
        let opponentMoves = next.legalMoves(for: next.activeColor)
        if next.isInCheck(next.activeColor) {
            san += opponentMoves.isEmpty ? "#" : "+"
        }
        return san
    }

    func toFEN(includeMoveCounters: Bool = true) -> String {
        var parts: [String] = []
        var boardRows: [String] = []
        for r in 0..<8 {
            var rowStr = ""
            var emptyCount = 0
            for c in 0..<8 {
                if let p = squares[r * 8 + c] {
                    if emptyCount > 0 {
                        rowStr += "\(emptyCount)"
                        emptyCount = 0
                    }
                    rowStr.append(p.fenCharacter)
                } else {
                    emptyCount += 1
                }
            }
            if emptyCount > 0 { rowStr += "\(emptyCount)" }
            boardRows.append(rowStr)
        }
        parts.append(boardRows.joined(separator: "/"))
        parts.append(activeColor == .white ? "w" : "b")
        parts.append(castlingRights.fenString)
        parts.append(enPassantTarget?.algebraic ?? "-")
        if includeMoveCounters {
            parts.append("\(halfMoveClock)")
            parts.append("\(fullMoveNumber)")
        }
        return parts.joined(separator: " ")
    }

    /// Position key used for Opening Book matching
    var positionKey: String {
        toFEN(includeMoveCounters: false)
    }

    // MARK: - Zobrist Hashing

    func computeZobristHash() -> UInt64 {
        var h: UInt64 = 0
        for idx in 0..<64 {
            if let p = squares[idx] {
                let pIdx = (p.color == .white ? 0 : 6) + (p.type.rawValue - 1)
                h ^= ZobristTables.pieceKeys[pIdx][idx]
            }
        }
        if activeColor == .black {
            h ^= ZobristTables.sideKey
        }
        if castlingRights.whiteKingSide { h ^= ZobristTables.castleKeys[0] }
        if castlingRights.whiteQueenSide { h ^= ZobristTables.castleKeys[1] }
        if castlingRights.blackKingSide { h ^= ZobristTables.castleKeys[2] }
        if castlingRights.blackQueenSide { h ^= ZobristTables.castleKeys[3] }
        if let ep = enPassantTarget {
            h ^= ZobristTables.enPassantFileKeys[ep.col]
        }
        return h
    }
}

/// Deterministic PRNG Zobrist tables for fast hashing
enum ZobristTables {
    static let pieceKeys: [[UInt64]] = {
        var seed: UInt64 = 0x9E3779B97F4A7C15
        func next() -> UInt64 {
            seed &+= 0x9E3779B97F4A7C15
            var z = seed
            z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
            z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
            return z ^ (z >> 31)
        }
        return (0..<12).map { _ in (0..<64).map { _ in next() } }
    }()

    static let sideKey: UInt64 = 0xA5A5A5A55A5A5A5A
    static let castleKeys: [UInt64] = [
        0x1122334455667788,
        0x8877665544332211,
        0xFEDCBA9876543210,
        0x0123456789ABCDEF
    ]
    static let enPassantFileKeys: [UInt64] = [
        0x13579BDF2468ACE0, 0x2468ACE013579BDF,
        0x369CF258BE147AD0, 0x48C048C048C048C1,
        0x5A5A5A5AA5A5A5A5, 0x6C6C6C6C93939393,
        0x7E7E7E7E81818181, 0x909090906F6F6F6F
    ]
}
