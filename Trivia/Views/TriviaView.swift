import SwiftUI

/// Switches between loading, gameplay, and results for the requested round.
///
/// - Author: Stefan Bayne
/// - Since: 2026-10-29
struct TriviaView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var triviaManager: TriviaManager
    @State private var gameID = UUID()

    init(settings: TriviaSettings = TriviaSettings()) {
        _triviaManager = StateObject(wrappedValue: TriviaManager(settings: settings))
    }

    var body: some View {
        Group {
            if triviaManager.isLoading {
                loadingView
            } else if let failure = triviaManager.loadFailure {
                loadFailureView(failure)
            } else if triviaManager.reachedEnd {
                ScrollView {
                    VStack(spacing: 28) {
                        Image(systemName: "flag.checkered")
                            .font(.system(size: 44)).foregroundStyle(TriviaTheme.highlight)
                            .padding(.top, 32)
                        Text("Round complete").triviaTitle()
                        VStack(spacing: 12) {
                            Text("YOUR SCORE").font(.caption.weight(.bold)).tracking(2)
                            Text("\(triviaManager.score)")
                                .font(.system(size: 88, weight: .bold, design: .rounded))
                                .foregroundStyle(TriviaTheme.lime)
                            Text("out of \(triviaManager.length) questions").foregroundStyle(.white.opacity(0.7))
                        }
                        .padding(32).frame(maxWidth: .infinity)
                        .foregroundStyle(.white)
                        .background(TriviaTheme.ink, in: RoundedRectangle(cornerRadius: 28))
                        Text("Another round, another chance to surprise yourself.")
                            .font(.body).foregroundStyle(.secondary)
                        Button { gameID = UUID() } label: { PrimaryButton(text: "Play again") }
                        Button("Build a different round") { dismiss() }.font(.headline)
                    }
                    .padding(24).frame(maxWidth: 600).frame(maxWidth: .infinity)
                }
            } else if triviaManager.hasQuestions {
                QuestionView().environmentObject(triviaManager)
            } else {
                loadingView
            }
        }
        .navigationTitle(triviaManager.settings.category?.name ?? "Mixed topics")
        .navigationBarTitleDisplayMode(.inline)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(TriviaTheme.background.ignoresSafeArea())
        .task(id: gameID) { await triviaManager.fetchTrivia() }
    }

    private func loadFailureView(_ failure: TriviaLoadFailure) -> some View {
        let needsDifferentSettings = failure.recovery == .changeSettings
        let title: LocalizedStringKey = needsDifferentSettings ? "Adjust your round" : "Let's try that again"
        return ScrollView {
            VStack(spacing: 24) {
                Image(systemName: needsDifferentSettings ? "slider.horizontal.3" : "wifi.exclamationmark")
                    .font(.largeTitle)
                    .foregroundStyle(TriviaTheme.highlight)
                    .accessibilityHidden(true)
                Text(title).triviaTitle()
                Text(failure.message).foregroundStyle(.secondary)
                if needsDifferentSettings {
                    Button { dismiss() } label: { PrimaryButton(text: "Change settings") }
                } else {
                    Button { gameID = UUID() } label: { PrimaryButton(text: "Try again") }
                    Button("Change settings") { dismiss() }.font(.headline)
                }
            }
            .padding(24).frame(maxWidth: 600).frame(maxWidth: .infinity)
        }
    }

    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView().controlSize(.large).tint(TriviaTheme.highlight)
            Text("Getting your round ready").font(.headline)
            Text("A little curiosity goes a long way.").font(.subheadline).foregroundStyle(.secondary)
        }
        .padding(24)
    }
}
