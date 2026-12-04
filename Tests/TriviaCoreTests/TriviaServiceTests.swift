import XCTest
@testable import TriviaCore

/// Checks request filters, text decoding, and errors from Open Trivia DB.
///
/// - Author: Stefan Bayne
/// - Since: 2026-10-29
final class TriviaServiceTests: XCTestCase {
    override func tearDown() {
        StubURLProtocol.handler = nil
        super.tearDown()
    }

    func testRequestAndBase64DecodingKeepPunctuationAndUnicode() async throws {
        let question = "Who's Tom's friend? π & **Jerry**"
        let body = try JSONSerialization.data(withJSONObject: [
            "response_code": 0,
            "results": [[
                "question": encode(question),
                "correct_answer": encode("Jerry & friends"),
                "incorrect_answers": [encode("Nobody")]
            ]]
        ])
        let service = makeService(status: 200, body: body) { request in
            let components = URLComponents(url: try XCTUnwrap(request.url), resolvingAgainstBaseURL: false)
            let items = components?.queryItems ?? []
            XCTAssertEqual(request.url?.host, "opentdb.com")
            XCTAssertTrue(items.contains(URLQueryItem(name: "encode", value: "base64")))
            XCTAssertTrue(items.contains(URLQueryItem(name: "amount", value: "30")))
            XCTAssertTrue(items.contains(URLQueryItem(name: "category", value: "32")))
            XCTAssertTrue(items.contains(URLQueryItem(name: "difficulty", value: "medium")))
            XCTAssertTrue(items.contains(URLQueryItem(name: "type", value: "multiple")))
        }
        let questions = try await service.fetchQuestions(settings: TriviaSettings(
            questionCount: 30,
            category: TriviaCategory(id: 32, name: "Cartoons"),
            questionType: .multipleChoice,
            difficulty: .medium
        ))
        XCTAssertEqual(questions.first?.question, question)
        XCTAssertEqual(questions.first?.correctAnswer, "Jerry & friends")
        XCTAssertEqual(questions.first?.incorrectAnswers, ["Nobody"])
        XCTAssertEqual(questions.first?.answers.filter(\.isCorrect).count, 1)
    }

    func testAllCategoriesMixedTypesAndAnyDifficultyOmitFilters() async throws {
        for count in [1, 50] {
            let service = makeService(status: 200, body: questionResponse()) { request in
                let components = URLComponents(url: try XCTUnwrap(request.url), resolvingAgainstBaseURL: false)
                let items = components?.queryItems ?? []
                XCTAssertEqual(items.count, 2)
                XCTAssertTrue(items.contains(URLQueryItem(name: "amount", value: String(count))))
                XCTAssertFalse(items.contains { ["category", "type", "difficulty"].contains($0.name) })
            }
            _ = try await service.fetchQuestions(settings: TriviaSettings(questionCount: count, difficulty: .any))
        }
    }

    func testTrueOrFalseRoundUsesSelectedCategoryCountAndDifficulty() async throws {
        for difficulty in [TriviaSettings.Difficulty.easy, .hard] {
            let service = makeService(status: 200, body: questionResponse()) { request in
                let components = URLComponents(url: try XCTUnwrap(request.url), resolvingAgainstBaseURL: false)
                let items = components?.queryItems ?? []
                XCTAssertTrue(items.contains(URLQueryItem(name: "amount", value: "12")))
                XCTAssertTrue(items.contains(URLQueryItem(name: "category", value: "9")))
                XCTAssertTrue(items.contains(URLQueryItem(name: "type", value: "boolean")))
                XCTAssertTrue(items.contains(URLQueryItem(name: "difficulty", value: difficulty.rawValue)))
            }
            let questions = try await service.fetchQuestions(settings: TriviaSettings(
                questionCount: 12,
                category: TriviaCategory(id: 9, name: "General Knowledge"),
                questionType: .trueOrFalse,
                difficulty: difficulty
            ))
            XCTAssertEqual(Set(try XCTUnwrap(questions.first).answers.map(\.text)), ["True", "False"])
        }
    }

    func testInvalidCountFailsBeforeSendingRequest() async {
        for count in [0, 51, -1] {
            let service = makeService(status: 200, body: questionResponse()) { _ in
                XCTFail("Invalid counts must not make a request")
            }
            do {
                _ = try await service.fetchQuestions(settings: TriviaSettings(questionCount: count))
                XCTFail("Expected count validation failure")
            } catch {
                guard case TriviaError.invalidQuestionCount = error else {
                    return XCTFail("Expected count validation failure")
                }
            }
        }
    }

    func testCategoriesLoadFromAPIAndSortByName() async throws {
        let body = Data(#"{"trivia_categories":[{"id":21,"name":"Sports"},{"id":9,"name":"General Knowledge"}]}"#.utf8)
        let service = makeService(status: 200, body: body) { request in
            XCTAssertEqual(request.url?.path, "/api_category.php")
        }
        let categories = try await service.fetchCategories()
        XCTAssertEqual(categories.map(\.id), [9, 21])
        XCTAssertEqual(categories.map(\.name), ["General Knowledge", "Sports"])
    }

    func testEmptyCategoryResponseIsReported() async {
        let service = makeService(status: 200, body: Data(#"{"trivia_categories":[]}"#.utf8))
        do {
            _ = try await service.fetchCategories()
            XCTFail("Expected category failure")
        } catch {
            guard case TriviaError.noCategories = error else { return XCTFail("Expected category failure") }
        }
    }

    func testUnavailableFilterCombinationShowsActionableError() async {
        await assertFailure(body: Data(#"{"response_code":1,"results":[]}"#.utf8)) { error in
            guard case TriviaError.api(1) = error else { return XCTFail("Expected unavailable questions") }
            XCTAssertTrue(error.localizedDescription.contains("fewer questions"))
        }
    }

    func testHTTPFailureIsReported() async {
        await assertFailure(status: 503, body: Data()) { error in
            guard case TriviaError.invalidResponse = error else { return XCTFail("Expected HTTP failure") }
        }
    }

    func testAPIRateLimitIsReportedEvenWithHTTP200() async {
        await assertFailure(body: Data(#"{"response_code":5,"results":[]}"#.utf8)) { error in
            guard case TriviaError.api(5) = error else { return XCTFail("Expected rate limit") }
        }
    }

    func testEmptyResultsAreReported() async {
        await assertFailure(body: Data(#"{"response_code":0,"results":[]}"#.utf8)) { error in
            guard case TriviaError.noQuestions = error else { return XCTFail("Expected empty results failure") }
        }
    }

    func testInvalidEncodedTextIsReported() async {
        let body = Data(#"{"response_code":0,"results":[{"question":"!","correct_answer":"VG9t","incorrect_answers":[]}]}"#.utf8)
        await assertFailure(body: body) { error in
            XCTAssertTrue(error is DecodingError)
        }
    }

    private func assertFailure(status: Int = 200, body: Data, check: (Error) -> Void) async {
        do {
            _ = try await makeService(status: status, body: body).fetchQuestions()
            XCTFail("Expected the request to fail")
        } catch {
            check(error)
        }
    }

    private func makeService(
        status: Int,
        body: Data,
        inspect: ((URLRequest) throws -> Void)? = nil
    ) -> TriviaService {
        StubURLProtocol.handler = { request in
            try inspect?(request)
            let response = try XCTUnwrap(HTTPURLResponse(
                url: try XCTUnwrap(request.url), statusCode: status, httpVersion: nil, headerFields: nil
            ))
            return (response, body)
        }
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return TriviaService(session: URLSession(configuration: configuration))
    }

    private func encode(_ text: String) -> String {
        Data(text.utf8).base64EncodedString()
    }

    private func questionResponse() -> Data {
        Data(#"{"response_code":0,"results":[{"question":"VG9tIGlzIGEgY2F0Lg==","correct_answer":"VHJ1ZQ==","incorrect_answers":["RmFsc2U="]}]}"#.utf8)
    }
}

private final class StubURLProtocol: URLProtocol {
    static var handler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        do {
            let handler = try XCTUnwrap(Self.handler)
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}
