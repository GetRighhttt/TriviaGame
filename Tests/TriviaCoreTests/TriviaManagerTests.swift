import XCTest
@testable import TriviaCore

/// Covers scoring, advancing through a round, and replaying with the same settings.
///
/// - Author: Stefan Bayne
/// - Since: 2026-10-29
final class TriviaManagerTests: XCTestCase {
    @MainActor
    func testOnlyCurrentAnswerCanScoreOnce() async throws {
        let manager = TriviaManager(service: StubTriviaService([.success([question(), question()])]))
        XCTAssertEqual(manager.progress, 0)
        manager.navigateToNextQuestion()
        XCTAssertEqual(manager.index, 0)

        await manager.fetchTrivia()
        XCTAssertNil(manager.loadFailure)
        XCTAssertEqual(manager.progress, 0.5)
        manager.navigateToNextQuestion()
        XCTAssertEqual(manager.index, 0)

        manager.chooseAnswer(answer: Answer(text: "Unrelated", isCorrect: true))
        XCTAssertFalse(manager.answerSelected)
        let correct = try XCTUnwrap(manager.answerChoices.first(where: \.isCorrect))
        manager.chooseAnswer(answer: correct)
        manager.chooseAnswer(answer: correct)
        XCTAssertEqual(manager.score, 1)

        manager.navigateToNextQuestion()
        XCTAssertEqual(manager.index, 1)
        XCTAssertEqual(manager.progress, 1)
        XCTAssertFalse(manager.answerSelected)
        manager.chooseAnswer(answer: correct)
        XCTAssertFalse(manager.answerSelected)

        let incorrect = try XCTUnwrap(manager.answerChoices.first(where: { !$0.isCorrect }))
        manager.chooseAnswer(answer: incorrect)
        manager.navigateToNextQuestion()
        XCTAssertTrue(manager.reachedEnd)
        manager.chooseAnswer(answer: try XCTUnwrap(manager.answerChoices.first(where: \.isCorrect)))
        XCTAssertEqual(manager.score, 1)
    }

    @MainActor
    func testReplayResetsGameAndFailedReplayCanRetry() async throws {
        let service = StubTriviaService([
            .success([question()]),
            .failure(URLError(.notConnectedToInternet)),
            .success([question(), question()])
        ])
        let manager = TriviaManager(service: service)
        await manager.fetchTrivia()
        manager.chooseAnswer(answer: try XCTUnwrap(manager.answerChoices.first(where: \.isCorrect)))
        manager.navigateToNextQuestion()
        XCTAssertTrue(manager.reachedEnd)

        await manager.fetchTrivia()
        XCTAssertEqual(manager.loadFailure?.recovery, .retry)
        XCTAssertFalse(manager.isLoading)
        XCTAssertEqual(manager.score, 1)

        await manager.fetchTrivia()
        XCTAssertNil(manager.loadFailure)
        XCTAssertFalse(manager.reachedEnd)
        XCTAssertFalse(manager.answerSelected)
        XCTAssertEqual(manager.score, 0)
        XCTAssertEqual(manager.index, 0)
        XCTAssertEqual(manager.length, 2)
    }

    @MainActor
    func testEmptyResponseShowsErrorWithoutInvalidProgress() async {
        let manager = TriviaManager(service: StubTriviaService([.success([])]))
        await manager.fetchTrivia()
        XCTAssertEqual(manager.loadFailure?.recovery, .changeSettings)
        XCTAssertFalse(manager.isLoading)
        XCTAssertFalse(manager.hasQuestions)
        XCTAssertEqual(manager.progress, 0)
    }

    @MainActor
    func testInsufficientQuestionsPromptsForDifferentSettings() async {
        let error = TriviaError.api(1)
        let manager = TriviaManager(service: StubTriviaService([.failure(error)]))
        await manager.fetchTrivia()
        XCTAssertEqual(manager.loadFailure?.recovery, .changeSettings)
        XCTAssertEqual(manager.loadFailure?.message, error.localizedDescription)
    }

    @MainActor
    func testCancelledLoadCanBeRetried() async {
        let manager = TriviaManager(service: StubTriviaService([
            .failure(CancellationError()), .success([question()])
        ]))
        await manager.fetchTrivia()
        XCTAssertNil(manager.loadFailure)
        XCTAssertFalse(manager.isLoading)
        await manager.fetchTrivia()
        XCTAssertTrue(manager.hasQuestions)
    }

    @MainActor
    func testReplayUsesSameSettings() async {
        let settings = TriviaSettings(
            questionCount: 7,
            category: TriviaCategory(id: 21, name: "Sports"),
            questionType: .trueOrFalse,
            difficulty: .easy
        )
        let service = StubTriviaService([.success([question()]), .success([question()])])
        let manager = TriviaManager(settings: settings, service: service)
        await manager.fetchTrivia()
        await manager.fetchTrivia()
        XCTAssertEqual(service.requestedSettings, [settings, settings])
        XCTAssertEqual(manager.settings, settings)
    }

    private func question() -> TriviaData.Question {
        TriviaData.Question(question: "Who is the cat?", correctAnswer: "Tom", incorrectAnswers: ["Jerry"])
    }
}

private final class StubTriviaService: TriviaLoading {
    private var responses: [Result<[TriviaData.Question], Error>]
    private(set) var requestedSettings: [TriviaSettings] = []

    init(_ responses: [Result<[TriviaData.Question], Error>]) {
        self.responses = responses
    }

    func fetchQuestions(settings: TriviaSettings) async throws -> [TriviaData.Question] {
        requestedSettings.append(settings)
        return try responses.removeFirst().get()
    }
}
