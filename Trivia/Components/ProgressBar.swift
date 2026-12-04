import SwiftUI

/// Shows how far the player has advanced through the current round.
///
/// - Author: Stefan Bayne
/// - Since: 2026-10-29
struct ProgressBar: View {
    let progress: Double

    var body: some View {
        ProgressView(value: progress)
            .tint(TriviaTheme.accent)
            .accessibilityLabel("Question progress")
    }
}
