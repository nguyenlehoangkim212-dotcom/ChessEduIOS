import SwiftUI

struct PromotionSheetView: View {
    @EnvironmentObject var vm: GameViewModel

    var body: some View {
        VStack(spacing: 18) {
            Text("Chọn quân phong cấp")
                .font(.headline)
                .padding(.top, 12)

            HStack(spacing: 14) {
                ForEach(vm.pendingPromotionMoves, id: \.uciString) { move in
                    if let promoType = move.promotion {
                        let previewPiece = Piece(color: move.movingPiece.color, type: promoType)
                        Button {
                            vm.selectPromotionMove(move)
                        } label: {
                            VStack(spacing: 6) {
                                Text(previewPiece.filledGlyph)
                                    .font(.system(size: 42))
                                Text(promoType.vietnameseName)
                                    .font(.caption.bold())
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal)

            Spacer()
        }
        .background(Color(.systemGroupedBackground))
        .presentationDetents([.height(200)])
    }
}
