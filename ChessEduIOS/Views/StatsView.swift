import SwiftUI

struct StatsView: View {
    @EnvironmentObject var vm: GameViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Thành tích Cờ Vua") {
                    HStack {
                        Label("Cấp độ hiện tại", systemImage: vm.currentLevel.badgeSymbol)
                        Spacer()
                        Text("\(vm.currentLevel.shortName) (~\(vm.currentLevel.estimatedElo))")
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.accentColor)
                    }

                    HStack {
                        Label("Cấp cao nhất đã đạt", systemImage: "crown.fill")
                        Spacer()
                        Text(vm.progress.highestUnlockedLevel.title)
                            .foregroundStyle(.secondary)
                    }

                    HStack(spacing: 12) {
                        metricBox(title: "Thắng", value: "\(vm.progress.gamesWon)", color: .green)
                        metricBox(title: "Hòa", value: "\(vm.progress.gamesDrawn)", color: .orange)
                        metricBox(title: "Thua", value: "\(vm.progress.gamesLost)", color: .red)
                    }
                    .listRowInsets(EdgeInsets(top: 10, leading: 12, bottom: 10, trailing: 12))
                }

                Section("Học tập Lớp 6 (Chuẩn GDPT 2018)") {
                    subjectProgressRow(
                        title: "Toán lớp 6 (KNTT)",
                        correct: vm.progress.mathCorrect,
                        total: vm.progress.mathAnswered,
                        percent: vm.progress.mathAccuracyPercent,
                        tint: .indigo
                    )

                    subjectProgressRow(
                        title: "Tiếng Anh lớp 6 (Global Success)",
                        correct: vm.progress.englishCorrect,
                        total: vm.progress.englishAnswered,
                        percent: vm.progress.englishAccuracyPercent,
                        tint: .teal
                    )

                    HStack {
                        Label("Chuỗi trả lời đúng dài nhất", systemImage: "flame.fill")
                        Spacer()
                        Text("\(vm.progress.bestStreak) câu")
                            .fontWeight(.semibold)
                            .foregroundStyle(.orange)
                    }
                }
            }
            .navigationTitle("Thống kê học & đấu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Đóng") { dismiss() }
                }
            }
        }
    }

    private func metricBox(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2.bold())
                .foregroundStyle(color)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func subjectProgressRow(
        title: String,
        correct: Int,
        total: Int,
        percent: Int,
        tint: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.subheadline.weight(.medium))
                Spacer()
                Text("\(correct)/\(total) đúng (\(percent)%)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: Double(percent), total: 100.0)
                .tint(tint)
        }
        .padding(.vertical, 4)
    }
}
