import SwiftUI

struct VictoryLevelUpView: View {
    @EnvironmentObject var vm: GameViewModel

    private var didLevelUp: Bool {
        vm.promotedLevelAfterWin.rawValue > vm.previousLevelBeforeWin.rawValue
    }

    var body: some View {
        VStack(spacing: 22) {
            Spacer().frame(height: 8)

            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.yellow.opacity(0.35), .orange.opacity(0.15)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 96, height: 96)

                Image(systemName: "trophy.fill")
                    .font(.system(size: 46))
                    .foregroundStyle(.orange)
            }

            VStack(spacing: 6) {
                Text("CHIẾN THẮNG XUẤT SẮC!")
                    .font(.title2.bold())
                Text("Bạn đã đánh bại \(vm.previousLevelBeforeWin.title)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            // Automatic Level-Up Progression Banner
            VStack(spacing: 10) {
                if didLevelUp {
                    Text("TỰ ĐỘNG THĂNG CẤP ĐỘ KHÓ")
                        .font(.caption.bold())
                        .foregroundStyle(.orange)
                        .tracking(1)

                    HStack(spacing: 12) {
                        VStack {
                            Text(vm.previousLevelBeforeWin.shortName)
                                .font(.subheadline.weight(.semibold))
                            Text("~\(vm.previousLevelBeforeWin.estimatedElo) Elo")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        Image(systemName: "arrow.right.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.green)

                        VStack {
                            Text(vm.promotedLevelAfterWin.shortName)
                                .font(.subheadline.bold())
                                .foregroundStyle(.green)
                            Text("~\(vm.promotedLevelAfterWin.estimatedElo) Elo")
                                .font(.caption2.bold())
                                .foregroundStyle(.green)
                        }
                    }

                    Text(vm.promotedLevelAfterWin.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                } else {
                    Text("ĐỈNH CAO KỲ THỦ (CẤP 8)")
                        .font(.caption.bold())
                        .foregroundStyle(.purple)
                        .tracking(1)
                    Text("Bạn đã chinh phục cấp Đại kiện tướng \(vm.progress.grandmasterWins) lần!")
                        .font(.subheadline.weight(.medium))
                        .multilineTextAlignment(.center)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            // Match Quiz Summary
            HStack(spacing: 14) {
                statTile(title: "Số nước đi", value: "\(vm.moveHistory.count)")
                statTile(
                    title: "Câu hỏi đúng",
                    value: "\(vm.sessionQuestionsCorrect)/\(vm.sessionQuestionsAnswered)"
                )
                statTile(title: "Tổng thắng", value: "\(vm.progress.gamesWon)")
            }

            // Auto-countdown status
            HStack(spacing: 8) {
                ProgressView()
                Text("Tự động bắt đầu ván mới (\(vm.promotedLevelAfterWin.shortName)) sau \(vm.autoNextGameCountdown)s...")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 4)

            // Action Buttons
            VStack(spacing: 10) {
                Button {
                    vm.startNewGame(level: vm.promotedLevelAfterWin)
                } label: {
                    Label("Bắt đầu ván mới ngay", systemImage: "play.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)

                Button {
                    vm.cancelAutoNextGameCountdown()
                } label: {
                    Text("Xem lại bàn cờ")
                        .font(.subheadline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(20)
        .background(Color(.systemGroupedBackground))
        .presentationDetents([.large])
    }

    private func statTile(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title3.bold())
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
