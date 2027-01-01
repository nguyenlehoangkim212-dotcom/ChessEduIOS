import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var vm: GameViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showResetAlert = false

    var body: some View {
        NavigationStack {
            Form {
                // Section 1: Custom Chess Difficulty (Level 1 -> Level 8 Kỳ thủ)
                Section {
                    ForEach(DifficultyLevel.allCases) { level in
                        Button {
                            vm.setDifficulty(level)
                            dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: level.badgeSymbol)
                                    .foregroundStyle(level == vm.currentLevel ? Color.accentColor : Color.secondary)
                                    .frame(width: 26)

                                VStack(alignment: .leading, spacing: 3) {
                                    HStack {
                                        Text(level.title)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(.primary)
                                        Spacer()
                                        Text("~\(level.estimatedElo) Elo")
                                            .font(.caption.monospacedDigit())
                                            .foregroundStyle(.secondary)
                                    }
                                    Text(level.description)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }

                                if level == vm.currentLevel {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(Color.accentColor)
                                }
                            }
                            .padding(.vertical, 3)
                        }
                        .buttonStyle(.plain)
                    }
                } header: {
                    Text("Trình độ cờ vua (Từ Dễ đến Kỳ thủ)")
                } footer: {
                    Text("Bạn có thể tự chọn bất kỳ cấp độ nào để luyện tập. Mỗi khi bạn thắng, hệ thống tự động tạo ván mới và tăng lên cấp độ cao hơn.")
                }

                // Section 2: Grade 6 Quiz Settings
                Section("Trắc nghiệm lớp 6 (Nguồn chuẩn GDPT 2018)") {
                    Picker("Môn học câu hỏi", selection: $vm.subjectMode) {
                        ForEach(SubjectFilterMode.allCases) { mode in
                            Text(mode.title).tag(mode)
                        }
                    }

                    Picker("Khi trả lời sai", selection: $vm.wrongAnswerRule) {
                        ForEach(WrongAnswerRule.allCases) { rule in
                            Text(rule.title).tag(rule)
                        }
                    }

                    Text(vm.wrongAnswerRule.shortDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                // Section 3: Chessboard & Experience
                Section("Bàn cờ & Trải nghiệm iOS") {
                    Picker("Quân của bạn", selection: Binding(
                        get: { vm.playerColor },
                        set: { newSide in
                            vm.startNewGame(playerSide: newSide)
                        }
                    )) {
                        Text("Quân Trắng (Đi trước)").tag(PieceColor.white)
                        Text("Quân Đen (Đi sau)").tag(PieceColor.black)
                    }

                    Picker("Màu bàn cờ", selection: $vm.boardTheme) {
                        ForEach(BoardTheme.allCases) { theme in
                            Text(theme.title).tag(theme)
                        }
                    }

                    Toggle("Phản hồi rung (Haptics)", isOn: $vm.hapticsEnabled)
                }

                // Section 4: Danger Zone
                Section {
                    Button(role: .destructive) {
                        showResetAlert = true
                    } label: {
                        Label("Đặt lại toàn bộ tiến trình & thống kê", systemImage: "trash")
                    }
                }
            }
            .navigationTitle("Cài đặt")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Xong") { dismiss() }
                }
            }
            .alert("Đặt lại tiến trình?", isPresented: $showResetAlert) {
                Button("Hủy", role: .cancel) {}
                Button("Đặt lại", role: .destructive) {
                    vm.resetAllProgress()
                    dismiss()
                }
            } message: {
                Text("Mọi số liệu thắng/thua, cấp độ hiện tại và thống kê Toán/Anh lớp 6 sẽ quay về ban đầu.")
            }
        }
    }
}
