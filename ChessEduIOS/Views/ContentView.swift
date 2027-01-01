import SwiftUI

struct ContentView: View {
    @EnvironmentObject var vm: GameViewModel
    @State private var isSettingsPresented = false
    @State private var isStatsPresented = false
    @State private var showNewGameConfirm = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                // Top AI Opponent Card
                opponentStatusCard

                // Main Chessboard
                ChessBoardView()
                    .padding(.horizontal, 12)

                // Player Status & Captured Pieces
                playerStatusCard

                // Outcome Banner (for draw or AI win when Victory sheet is not shown)
                if vm.outcome.isGameOver && !vm.isVictorySheetPresented {
                    outcomeBanner
                }

                // SAN Move History Strip
                moveHistoryStrip

                // Bottom Action Control Bar
                actionToolbar
            }
            .padding(.vertical, 8)
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("Cờ Vua Lớp 6")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        isStatsPresented = true
                    } label: {
                        Image(systemName: "chart.bar.xaxis")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isSettingsPresented = true
                    } label: {
                        Image(systemName: "slider.horizontal.3")
                    }
                }
            }
            // Move-gated Grade 6 Quiz Sheet
            .sheet(isPresented: $vm.isQuizSheetPresented) {
                QuizModalView()
            }
            // Pawn Promotion Sheet
            .sheet(isPresented: $vm.isPromotionSheetPresented) {
                PromotionSheetView()
            }
            // Automatic Level-Up Victory Sheet
            .sheet(isPresented: $vm.isVictorySheetPresented) {
                VictoryLevelUpView()
            }
            // Settings & Stats Sheets
            .sheet(isPresented: $isSettingsPresented) {
                SettingsView()
            }
            .sheet(isPresented: $isStatsPresented) {
                StatsView()
            }
            .confirmationDialog("Bắt đầu ván cờ mới?", isPresented: $showNewGameConfirm) {
                Button("Ván mới (Giữ cấp \(vm.currentLevel.shortName))") {
                    vm.startNewGame()
                }
                Button("Đổi trình độ trong Cài đặt") {
                    isSettingsPresented = true
                }
                Button("Hủy", role: .cancel) {}
            }
        }
    }

    // MARK: - Subviews

    private var opponentStatusCard: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.indigo.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: vm.currentLevel.badgeSymbol)
                    .font(.title3)
                    .foregroundStyle(.indigo)
            }

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(vm.currentLevel.title)
                        .font(.subheadline.bold())
                        .lineLimit(1)
                    Text("~\(vm.currentLevel.estimatedElo)")
                        .font(.caption2.bold().monospacedDigit())
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.indigo.opacity(0.14))
                        .foregroundStyle(.indigo)
                        .clipShape(Capsule())
                }

                HStack(spacing: 4) {
                    if vm.isAIThinking {
                        ProgressView()
                            .scaleEffect(0.7)
                        Text("Máy đang tính nước đi...")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else if vm.board.isInCheck(vm.playerColor.opposite) && !vm.outcome.isGameOver {
                        Text("Đang bị chiếu!")
                            .font(.caption.bold())
                            .foregroundStyle(.red)
                    } else {
                        capturedRow(pieces: vm.capturedByAI, advantage: -vm.playerMaterialAdvantage)
                    }
                }
            }

            Spacer()

            Button {
                isSettingsPresented = true
            } label: {
                Text("Đổi cấp")
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color(.tertiarySystemFill))
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .padding(.horizontal, 12)
    }

    private var playerStatusCard: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.green.opacity(0.15))
                    .frame(width: 44, height: 44)
                Text(vm.playerColor == .white ? "♔" : "♚")
                    .font(.title2)
            }

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text("Bạn (\(vm.playerColor.vietnameseName))")
                        .font(.subheadline.bold())

                    if vm.isPlayerTurn {
                        Text("Lượt của bạn")
                            .font(.caption2.bold())
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.green.opacity(0.16))
                            .foregroundStyle(.green)
                            .clipShape(Capsule())
                    }
                }

                if vm.board.isInCheck(vm.playerColor) && !vm.outcome.isGameOver {
                    Text("Cảnh báo: Vua của bạn đang bị chiếu!")
                        .font(.caption.bold())
                        .foregroundStyle(.red)
                } else {
                    capturedRow(pieces: vm.capturedByPlayer, advantage: vm.playerMaterialAdvantage)
                }
            }

            Spacer()

            // Live Quiz Streak & Accuracy Badge
            VStack(alignment: .trailing, spacing: 2) {
                Label("\(vm.progress.currentStreak)", systemImage: "flame.fill")
                    .font(.caption.bold())
                    .foregroundStyle(.orange)
                Text("Đúng \(vm.progress.overallAccuracyPercent)%")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .padding(.horizontal, 12)
    }

    private func capturedRow(pieces: [Piece], advantage: Int) -> some View {
        HStack(spacing: 2) {
            if pieces.isEmpty && advantage <= 0 {
                Text("Mỗi nước đi = 1 câu Toán/Anh lớp 6")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(Array(pieces.prefix(12).enumerated()), id: \.offset) { _, p in
                    Text(p.filledGlyph)
                        .font(.caption)
                }
                if advantage > 0 {
                    Text("+\(advantage)")
                        .font(.caption2.bold().monospacedDigit())
                        .foregroundStyle(.green)
                        .padding(.leading, 4)
                }
            }
        }
    }

    private var outcomeBanner: some View {
        HStack {
            Text(vm.outcome.title(for: vm.playerColor))
                .font(.subheadline.bold())
            Spacer()
            Button("Chơi lại") {
                vm.startNewGame()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color.orange.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .padding(.horizontal, 12)
    }

    private var moveHistoryStrip: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    if vm.moveHistory.isEmpty {
                        Text("Chạm vào quân cờ để bắt đầu ván đấu...")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 4)
                    } else {
                        ForEach(Array(vm.moveHistory.enumerated()), id: \.element.id) { idx, rec in
                            HStack(spacing: 3) {
                                if idx % 2 == 0 {
                                    Text("\(rec.moveNumber).")
                                        .font(.caption2.monospacedDigit())
                                        .foregroundStyle(.secondary)
                                }
                                Text(rec.san)
                                    .font(.caption.bold().monospaced())
                                if let subj = rec.quizSubject {
                                    Image(systemName: subj == .math ? "function" : "textformat.abc")
                                        .font(.system(size: 9))
                                        .foregroundStyle(subj == .math ? .indigo : .teal)
                                }
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(Capsule())
                            .id(rec.id)
                        }
                    }
                }
                .padding(.horizontal, 14)
            }
            .frame(height: 30)
            .onChange(of: vm.moveHistory.count) { _, _ in
                if let lastID = vm.moveHistory.last?.id {
                    withAnimation {
                        proxy.scrollTo(lastID, anchor: .trailing)
                    }
                }
            }
        }
    }

    private var actionToolbar: some View {
        HStack(spacing: 10) {
            toolbarButton(title: "Ván mới", icon: "plus.circle.fill") {
                showNewGameConfirm = true
            }
            toolbarButton(title: "Đi lại", icon: "arrow.uturn.backward", disabled: !vm.canUndo) {
                vm.undoLastTurn()
            }
            toolbarButton(title: "Gợi ý", icon: "lightbulb.fill", disabled: !vm.isPlayerTurn) {
                vm.requestCoachHint()
            }
            toolbarButton(title: "Xoay bàn", icon: "arrow.up.arrow.down") {
                withAnimation(.easeInOut(duration: 0.25)) {
                    vm.isBoardFlipped.toggle()
                }
            }
            toolbarButton(title: "Đầu hàng", icon: "flag.fill", disabled: vm.outcome.isGameOver || vm.isAIThinking) {
                vm.resignCurrentGame()
            }
        }
        .padding(.horizontal, 12)
    }

    private func toolbarButton(
        title: String,
        icon: String,
        disabled: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                Text(title)
                    .font(.caption2.weight(.medium))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .opacity(disabled ? 0.4 : 1.0)
        .disabled(disabled)
    }
}
