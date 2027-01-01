import SwiftUI

struct ChessBoardView: View {
    @EnvironmentObject var vm: GameViewModel

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let squareSize = side / 8.0

            VStack(spacing: 0) {
                ForEach(0..<8, id: \.self) { visualRow in
                    HStack(spacing: 0) {
                        ForEach(0..<8, id: \.self) { visualCol in
                            let row = vm.isBoardFlipped ? (7 - visualRow) : visualRow
                            let col = vm.isBoardFlipped ? (7 - visualCol) : visualCol
                            let sq = Square(row: row, col: col)

                            SquareCellView(
                                square: sq,
                                visualRow: visualRow,
                                visualCol: visualCol,
                                size: squareSize
                            )
                            .onTapGesture {
                                vm.handleSquareTap(sq)
                            }
                        }
                    }
                }
            }
            .frame(width: side, height: side)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color.primary.opacity(0.18), lineWidth: 1.5)
            )
            .shadow(color: .black.opacity(0.18), radius: 10, y: 4)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

private struct SquareCellView: View {
    @EnvironmentObject var vm: GameViewModel
    let square: Square
    let visualRow: Int
    let visualCol: Int
    let size: CGFloat

    private var piece: Piece? {
        vm.board.piece(at: square)
    }

    private var isSelected: Bool {
        vm.selectedSquare == square
    }

    private var isLegalTarget: Bool {
        vm.legalMovesForSelection.contains { $0.to == square }
    }

    private var isCaptureTarget: Bool {
        vm.legalMovesForSelection.contains { $0.to == square && $0.isCapture }
    }

    private var isLastMoveSquare: Bool {
        vm.lastMove?.from == square || vm.lastMove?.to == square
    }

    private var isHintSquare: Bool {
        vm.hintMove?.from == square || vm.hintMove?.to == square
    }

    private var isCheckedKing: Bool {
        guard let p = piece, p.type == .king else { return false }
        return vm.board.isInCheck(p.color)
    }

    private var baseColor: Color {
        square.isLightSquare ? vm.boardTheme.lightColor : vm.boardTheme.darkColor
    }

    private var coordinateColor: Color {
        square.isLightSquare ? vm.boardTheme.darkColor : vm.boardTheme.lightColor
    }

    var body: some View {
        ZStack {
            // Base square
            baseColor

            // Last move highlight
            if isLastMoveSquare {
                Color.yellow.opacity(0.42)
            }

            // Hint highlight
            if isHintSquare {
                Color.orange.opacity(0.48)
            }

            // Selected square highlight
            if isSelected {
                Color.blue.opacity(0.45)
            }

            // Check glow
            if isCheckedKing {
                RadialGradient(
                    colors: [.red.opacity(0.9), .red.opacity(0.35), .clear],
                    center: .center,
                    startRadius: 2,
                    endRadius: size * 0.55
                )
            }

            // Rank & File coordinates
            if visualCol == 0 {
                Text("\(8 - square.row)")
                    .font(.system(size: max(9, size * 0.2), weight: .bold, design: .rounded))
                    .foregroundStyle(coordinateColor)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(2)
            }
            if visualRow == 7 {
                let files = ["a", "b", "c", "d", "e", "f", "g", "h"]
                Text(files[square.col])
                    .font(.system(size: max(9, size * 0.2), weight: .bold, design: .rounded))
                    .foregroundStyle(coordinateColor)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                    .padding(2)
            }

            // Piece rendering with crisp stroke contrast
            if let piece {
                Text(piece.filledGlyph)
                    .font(.system(size: size * 0.72))
                    .foregroundStyle(piece.color == .white ? Color.white : Color(red: 28/255, green: 28/255, blue: 32/255))
                    .shadow(
                        color: piece.color == .white ? Color.black.opacity(0.75) : Color.white.opacity(0.45),
                        radius: piece.color == .white ? 1.4 : 0.8,
                        x: 0,
                        y: 1
                    )
                    .scaleEffect(isSelected ? 1.12 : 1.0)
                    .animation(.spring(response: 0.22, dampingFraction: 0.7), value: isSelected)
            }

            // Legal move indicators
            if isLegalTarget {
                if isCaptureTarget {
                    Circle()
                        .stroke(Color.black.opacity(0.28), lineWidth: max(3, size * 0.09))
                        .padding(size * 0.08)
                } else {
                    Circle()
                        .fill(Color.black.opacity(0.24))
                        .frame(width: size * 0.30, height: size * 0.30)
                }
            }
        }
        .frame(width: size, height: size)
        .contentShape(Rectangle())
    }
}
