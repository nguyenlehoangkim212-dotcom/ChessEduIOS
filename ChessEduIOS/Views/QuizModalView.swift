import SwiftUI

struct QuizModalView: View {
    @EnvironmentObject var vm: GameViewModel

    private let optionLetters = ["A", "B", "C", "D"]

    var body: some View {
        NavigationStack {
            ScrollView {
                if let question = vm.activeQuestion, let move = vm.pendingMove {
                    VStack(alignment: .leading, spacing: 18) {
                        // Pending Move Banner
                        HStack(spacing: 12) {
                            Text(move.movingPiece.filledGlyph)
                                .font(.system(size: 30))
                                .frame(width: 44, height: 44)
                                .background(Color.accentColor.opacity(0.14))
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Giải câu hỏi để thực hiện nước đi")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Text("\(move.movingPiece.type.vietnameseName): \(move.from.algebraic.uppercased()) → \(move.to.algebraic.uppercased())")
                                    .font(.headline)
                            }

                            Spacer()

                            if vm.progress.currentStreak > 0 {
                                Label("\(vm.progress.currentStreak)", systemImage: "flame.fill")
                                    .font(.subheadline.bold())
                                    .foregroundStyle(.orange)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(Color.orange.opacity(0.14))
                                    .clipShape(Capsule())
                            }
                        }
                        .padding(12)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                        // Subject & Standard Textbook Source Badges
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 8) {
                                Label(question.subject.badgeLabel, systemImage: question.subject.iconName)
                                    .font(.caption.bold())
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(question.subject == .math ? Color.indigo : Color.teal)
                                    .clipShape(Capsule())

                                Text(question.topic)
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }

                            Label(question.source, systemImage: "book.closed.fill")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        // Question Prompt Card
                        Text(question.prompt)
                            .font(.title3.weight(.semibold))
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                        // 4 Multiple-Choice Options
                        VStack(spacing: 10) {
                            ForEach(Array(question.options.enumerated()), id: \.offset) { idx, optionText in
                                Button {
                                    vm.submitQuizAnswer(optionIndex: idx)
                                } label: {
                                    HStack(spacing: 12) {
                                        Text(optionLetters[idx])
                                            .font(.subheadline.bold())
                                            .frame(width: 30, height: 30)
                                            .background(letterBadgeColor(for: idx, question: question))
                                            .foregroundStyle(letterForeground(for: idx, question: question))
                                            .clipShape(Circle())

                                        Text(optionText)
                                            .font(.body)
                                            .multilineTextAlignment(.leading)
                                            .foregroundStyle(.primary)

                                        Spacer()

                                        if let selected = vm.selectedAnswerIndex {
                                            if idx == question.correctIndex {
                                                Image(systemName: "checkmark.circle.fill")
                                                    .foregroundStyle(.green)
                                                    .font(.title3)
                                            } else if idx == selected {
                                                Image(systemName: "xmark.circle.fill")
                                                    .foregroundStyle(.red)
                                                    .font(.title3)
                                            }
                                        }
                                    }
                                    .padding(14)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(optionBackground(for: idx, question: question))
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .stroke(optionBorder(for: idx, question: question), lineWidth: 1.5)
                                    )
                                }
                                .buttonStyle(.plain)
                                .disabled(vm.selectedAnswerIndex != nil)
                            }
                        }

                        // Result Explanation & Action CTA
                        if let selected = vm.selectedAnswerIndex {
                            let isCorrect = (selected == question.correctIndex)

                            VStack(alignment: .leading, spacing: 10) {
                                HStack(spacing: 8) {
                                    Image(systemName: isCorrect ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                                        .foregroundStyle(isCorrect ? .green : .red)
                                    Text(isCorrect ? "Chính xác! Tuyệt vời!" : "Chưa đúng rồi! Hãy xem giải thích:")
                                        .font(.headline)
                                        .foregroundStyle(isCorrect ? .green : .red)
                                }

                                Text(question.explanation)
                                    .font(.subheadline)
                                    .foregroundStyle(.primary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background((isCorrect ? Color.green : Color.red).opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                            if isCorrect {
                                Button {
                                    vm.confirmMoveAfterCorrectAnswer()
                                } label: {
                                    Label("Thực hiện nước đi (\(move.from.algebraic) → \(move.to.algebraic))", systemImage: "arrow.right.circle.fill")
                                        .font(.headline)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 14)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(.green)
                            } else {
                                Button {
                                    vm.handleWrongAnswerAction()
                                } label: {
                                    Label(
                                        vm.wrongAnswerRule == .retryNewQuestion
                                            ? "Giải câu hỏi khác để đi nước cờ này"
                                            : "Hủy nước đi & chuyển lượt cho Máy",
                                        systemImage: vm.wrongAnswerRule == .retryNewQuestion ? "arrow.clockwise" : "forward.end.fill"
                                    )
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(vm.wrongAnswerRule == .retryNewQuestion ? .orange : .red)
                            }
                        }
                    }
                    .padding(16)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Thử Thách Lớp 6")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if vm.selectedAnswerIndex == nil {
                        Button("Chọn nước khác") {
                            vm.cancelPendingMove()
                        }
                    }
                }
            }
        }
        .interactiveDismissDisabled(vm.selectedAnswerIndex != nil)
    }

    private func optionBackground(for idx: Int, question: QuizQuestion) -> Color {
        guard let selected = vm.selectedAnswerIndex else {
            return Color(.secondarySystemGroupedBackground)
        }
        if idx == question.correctIndex {
            return Color.green.opacity(0.16)
        }
        if idx == selected {
            return Color.red.opacity(0.14)
        }
        return Color(.secondarySystemGroupedBackground).opacity(0.6)
    }

    private func optionBorder(for idx: Int, question: QuizQuestion) -> Color {
        guard let selected = vm.selectedAnswerIndex else {
            return Color.primary.opacity(0.08)
        }
        if idx == question.correctIndex { return .green }
        if idx == selected { return .red }
        return Color.clear
    }

    private func letterBadgeColor(for idx: Int, question: QuizQuestion) -> Color {
        guard let selected = vm.selectedAnswerIndex else {
            return Color.accentColor.opacity(0.15)
        }
        if idx == question.correctIndex { return .green }
        if idx == selected { return .red }
        return Color.secondary.opacity(0.15)
    }

    private func letterForeground(for idx: Int, question: QuizQuestion) -> Color {
        guard let selected = vm.selectedAnswerIndex else {
            return .accentColor
        }
        if idx == question.correctIndex || idx == selected {
            return .white
        }
        return .secondary
    }
}
