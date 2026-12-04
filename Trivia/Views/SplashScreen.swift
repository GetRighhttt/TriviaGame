import SwiftUI

/// Displays the launch artwork before opening quiz setup.
///
/// - Author: Stefan Bayne
/// - Since: 2026-10-29
struct SplashScreen: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isActive = false

    var body: some View {
        if isActive {
            ContentView()
        } else {
            ZStack {
                TriviaTheme.background.ignoresSafeArea()
                VStack(spacing: 20) {
                    Image(systemName: "sparkle")
                        .font(.system(size: 48, weight: .medium))
                        .foregroundStyle(TriviaTheme.lime)
                        .frame(width: 112, height: 112)
                        .background(TriviaTheme.ink, in: RoundedRectangle(cornerRadius: 32))
                    Text("Trivia").triviaTitle()
                }
            }
            .task {
                do { try await Task.sleep(nanoseconds: 500_000_000) } catch { return }
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { isActive = true }
            }
        }
    }
}
