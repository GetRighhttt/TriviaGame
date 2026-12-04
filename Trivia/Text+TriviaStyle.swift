import SwiftUI

/// Defines the colors and type styles shared by setup and gameplay.
///
/// - Author: Stefan Bayne
/// - Since: 2026-10-29
enum TriviaTheme {
    static let accent = Color(red: 0.38, green: 0.29, blue: 0.76)
    static let highlight = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.72, green: 0.65, blue: 1, alpha: 1)
            : UIColor(red: 0.38, green: 0.29, blue: 0.76, alpha: 1)
    })
    static let ink = Color(red: 0.12, green: 0.14, blue: 0.18)
    static let lime = Color(red: 0.83, green: 0.94, blue: 0.54)
    static let background = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.07, green: 0.08, blue: 0.10, alpha: 1)
            : UIColor(red: 0.96, green: 0.96, blue: 0.94, alpha: 1)
    })
    static let surface = Color(uiColor: .secondarySystemGroupedBackground)
}

extension View {
    func triviaCard() -> some View {
        padding(20)
            .background(TriviaTheme.surface, in: RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(.primary.opacity(0.06), lineWidth: 1))
    }
}

extension Text {
    func triviaTitle() -> some View {
        font(.system(.largeTitle, design: .rounded).weight(.bold))
            .foregroundColor(.primary)
    }

    func triviaQuestion() -> some View {
        font(.title3.weight(.medium))
            .foregroundColor(.primary)
    }
}
