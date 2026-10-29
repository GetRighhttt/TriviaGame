import SwiftUI

struct AnswerView: View {
    @EnvironmentObject private var triviaManager: TriviaManager
    let answer: Answer

    private var isSelected: Bool { triviaManager.selectedAnswerID == answer.id }
    private var resultColor: Color { answer.isCorrect ? .green : .red }
    private var marker: String {
        guard let index = triviaManager.answerChoices.firstIndex(where: { $0.id == answer.id }) else { return "•" }
        return String(UnicodeScalar(65 + index) ?? "•")
    }

    var body: some View {
        Button { triviaManager.chooseAnswer(answer: answer) } label: {
            HStack(spacing: 16) {
                Text(marker)
                    .font(.subheadline.weight(.bold))
                    .frame(width: 36, height: 36)
                    .foregroundStyle(isSelected ? resultColor : TriviaTheme.highlight)
                    .background((isSelected ? resultColor : TriviaTheme.highlight).opacity(0.10), in: RoundedRectangle(cornerRadius: 11))
                    .accessibilityHidden(true)
                Text(answer.text)
                    .font(.body.weight(.medium))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                if isSelected {
                    Image(systemName: answer.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundStyle(resultColor)
                        .accessibilityHidden(true)
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
            .background(TriviaTheme.surface, in: RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(isSelected ? resultColor : .primary.opacity(0.06), lineWidth: isSelected ? 2 : 1))
        }
        .buttonStyle(.plain)
        .disabled(triviaManager.answerSelected)
        .accessibilityValue(isSelected ? (answer.isCorrect ? "Correct answer" : "Incorrect answer") : "")
    }
}
