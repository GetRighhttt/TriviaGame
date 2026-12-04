import Combine
import Foundation

/// Owns a round from loading through scoring and accepts only one answer per question.
///
/// - Author: Stefan Bayne
/// - Since: 2026-10-29
@MainActor
final class TriviaManager: ObservableObject {
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var index = 0
    @Published private(set) var reachedEnd = false
    @Published private(set) var selectedAnswerID: UUID?
    @Published private(set) var question = ""
    @Published private(set) var answerChoices: [Answer] = []
    @Published private(set) var score = 0
    @Published private(set) var length = 0

    private let service: any TriviaLoading
    let settings: TriviaSettings
    private var questions: [TriviaData.Question] = []

    var answerSelected: Bool { selectedAnswerID != nil }
    var hasQuestions: Bool { !questions.isEmpty }
    var progress: Double { length == 0 ? 0 : Double(index + 1) / Double(length) }

    init(settings: TriviaSettings = TriviaSettings(), service: any TriviaLoading = TriviaService()) {
        self.settings = settings
        self.service = service
    }

    func fetchTrivia() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let loadedQuestions = try await service.fetchQuestions(settings: settings)
            try Task.checkCancellation()
            guard !loadedQuestions.isEmpty else { throw TriviaError.noQuestions }
            questions = loadedQuestions
            length = questions.count
            index = 0
            score = 0
            reachedEnd = false
            setQuestion()
        } catch {
            // Leaving the game cancels its view task; returning can load again.
            guard !Task.isCancelled, !(error is CancellationError),
                  (error as? URLError)?.code != .cancelled else { return }
            errorMessage = error.localizedDescription
        }
    }

    func navigateToNextQuestion() {
        guard answerSelected, !reachedEnd, !isLoading else { return }
        if index + 1 < length {
            index += 1
            setQuestion()
        } else {
            reachedEnd = true
        }
    }

    func chooseAnswer(answer: Answer) {
        guard !answerSelected, !reachedEnd, !isLoading,
              let choice = answerChoices.first(where: { $0.id == answer.id }) else { return }
        selectedAnswerID = choice.id
        if choice.isCorrect {
            score += 1
        }
    }

    private func setQuestion() {
        selectedAnswerID = nil
        let currentQuestion = questions[index]
        question = currentQuestion.question
        answerChoices = currentQuestion.answers
    }
}
