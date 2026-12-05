import SwiftUI

/// Shows the current question, its answers, and the controls for advancing after a response.
///
/// - Author: Stefan Bayne
/// - Since: 2026-10-29
struct QuestionView: View {
    @EnvironmentObject private var triviaManager: TriviaManager

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                HStack {
                    Text("QUESTION \(triviaManager.index + 1) / \(triviaManager.length)")
                        .font(.caption.weight(.bold)).tracking(1)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Label("\(triviaManager.score)", systemImage: "star.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(TriviaTheme.highlight)
                }
                ProgressBar(progress: triviaManager.progress)
                Text(triviaManager.question)
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 12)
                    .accessibilityAddTraits(.isHeader)
                VStack(spacing: 12) {
                    ForEach(triviaManager.answerRows) { answer in
                        AnswerView(answer: answer) { triviaManager.chooseAnswer(id: answer.id) }
                    }
                }
                if let feedback = triviaManager.answerFeedback {
                    Label(feedback.message, systemImage: feedback.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)
                } else {
                    Text("Choose one answer to continue.").font(.caption).foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: 600)
            .padding(24)
            .frame(maxWidth: .infinity)
        }
        // Start each question with a fresh scroll position while keeping the footer in place.
        .id(triviaManager.index)
        .onChange(of: triviaManager.answerFeedback) { feedback in
            if let feedback {
                UIAccessibility.post(notification: .announcement, argument: feedback.message)
            }
        }
        .safeAreaInset(edge: .bottom) {
            Button { triviaManager.navigateToNextQuestion() } label: {
                PrimaryButton(
                    text: triviaManager.index + 1 == triviaManager.length ? "See results" : "Next question",
                    background: triviaManager.answerSelected ? TriviaTheme.accent : .gray
                )
            }
            .disabled(!triviaManager.answerSelected)
            .frame(maxWidth: 600)
            .padding(.horizontal, 24).padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(TriviaTheme.background)
        }
    }
}
