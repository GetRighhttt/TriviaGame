import SwiftUI

struct ProgressBar: View {
    let progress: Double

    var body: some View {
        ProgressView(value: progress)
            .tint(TriviaTheme.accent)
            .accessibilityLabel("Question progress")
    }
}
