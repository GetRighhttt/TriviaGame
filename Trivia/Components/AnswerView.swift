import SwiftUI

/// Shows an answer's selection and correctness after the player responds.
///
/// - Author: Stefan Bayne
/// - Since: 2026-10-29
struct AnswerView: View {
    @Environment(\.colorScheme) private var colorScheme
    let answer: TriviaManager.AnswerRow
    let select: () -> Void

    private var resultColor: Color? {
        switch answer.state {
        case .available, .locked:
            nil
        case .correct:
            colorScheme == .dark
                ? Color(red: 0.47, green: 0.86, blue: 0.61)
                : Color(red: 0.08, green: 0.38, blue: 0.22)
        case .incorrect:
            colorScheme == .dark
                ? Color(red: 1, green: 0.53, blue: 0.57)
                : Color(red: 0.66, green: 0.13, blue: 0.20)
        }
    }

    private var accessibilityResult: Text {
        switch answer.state {
        case .available, .locked: Text("")
        case .correct: Text("Correct answer")
        case .incorrect: Text("Your answer, incorrect")
        }
    }

    var body: some View {
        if answer.state == .available {
            Button(action: select) {
                row.contentShape(RoundedRectangle(cornerRadius: 20))
            }
            .buttonStyle(.plain)
        } else {
            row
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(answer.text)
                .accessibilityValue(accessibilityResult)
        }
    }

    private var row: some View {
        let markerColor = resultColor ?? TriviaTheme.highlight
        return HStack(spacing: 16) {
            Text(answer.marker)
                .font(.subheadline.weight(.bold))
                .fixedSize()
                .padding(6)
                .frame(minWidth: 36, minHeight: 36)
                .foregroundStyle(markerColor)
                .background(markerColor.opacity(0.10), in: RoundedRectangle(cornerRadius: 11))
                .accessibilityHidden(true)
            Text(answer.text)
                .font(.body.weight(.medium))
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
            if let resultColor {
                Image(systemName: answer.state == .correct ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundStyle(resultColor)
                    .accessibilityHidden(true)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
        .background(TriviaTheme.surface, in: RoundedRectangle(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .stroke(resultColor ?? .primary.opacity(0.06), lineWidth: resultColor == nil ? 1 : 2)
        }
    }
}
