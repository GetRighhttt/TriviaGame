import SwiftUI

/// Applies the shared style for primary quiz actions.
///
/// - Author: Stefan Bayne
/// - Since: 2026-10-29
struct PrimaryButton: View {
    let text: String
    var background: Color = TriviaTheme.accent

    var body: some View {
        HStack {
            Text(text)
            Spacer()
            Image(systemName: "arrow.right")
        }
        .font(.headline)
        .foregroundStyle(.white)
        .padding(20)
        .frame(maxWidth: .infinity, minHeight: 58)
        .background(background, in: RoundedRectangle(cornerRadius: 20))
        .contentShape(RoundedRectangle(cornerRadius: 20))
    }
}
