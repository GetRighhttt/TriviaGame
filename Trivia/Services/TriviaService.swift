import Foundation

/// Defines the question source so the round can be tested without a network call.
///
/// - Author: Stefan Bayne
/// - Since: 2026-10-29
protocol TriviaLoading {
    func fetchQuestions(settings: TriviaSettings) async throws -> [TriviaData.Question]
}

protocol TriviaCategoryLoading {
    func fetchCategories() async throws -> [TriviaCategory]
}

/// Builds Open Trivia DB requests and decodes question text before handing it to the round.
struct TriviaService: TriviaLoading, TriviaCategoryLoading {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchQuestions(settings: TriviaSettings = TriviaSettings()) async throws -> [TriviaData.Question] {
        guard settings.isValid else { throw TriviaError.invalidQuestionCount }
        var components = URLComponents()
        components.scheme = "https"
        components.host = "opentdb.com"
        components.path = "/api.php"
        components.queryItems = [
            URLQueryItem(name: "amount", value: String(settings.questionCount)),
            // Base64 gives us plain text without HTML entities or Markdown parsing.
            URLQueryItem(name: "encode", value: "base64")
        ]
        if let category = settings.category {
            components.queryItems?.append(URLQueryItem(name: "category", value: String(category.id)))
        }
        if settings.questionType != .any {
            components.queryItems?.append(URLQueryItem(name: "type", value: settings.questionType.rawValue))
        }
        if settings.difficulty != .any {
            components.queryItems?.append(URLQueryItem(name: "difficulty", value: settings.difficulty.rawValue))
        }
        guard let url = components.url else { throw TriviaError.invalidURL }

        let trivia: TriviaData = try await load(from: url)
        guard trivia.responseCode == 0 else { throw TriviaError.api(trivia.responseCode) }
        guard !trivia.results.isEmpty else { throw TriviaError.noQuestions }
        return trivia.results
    }

    func fetchCategories() async throws -> [TriviaCategory] {
        guard let url = URL(string: "https://opentdb.com/api_category.php") else {
            throw TriviaError.invalidURL
        }
        let response: CategoryResponse = try await load(from: url)
        guard !response.triviaCategories.isEmpty else { throw TriviaError.noCategories }
        return response.triviaCategories.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    private func load<Response: Decodable>(from url: URL) async throws -> Response {
        var request = URLRequest(url: url)
        request.timeoutInterval = 30
        let (data, response) = try await session.data(for: request)
        guard let response = response as? HTTPURLResponse,
              (200..<300).contains(response.statusCode) else {
            throw TriviaError.invalidResponse
        }
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(Response.self, from: data)
    }

    private struct CategoryResponse: Decodable {
        let triviaCategories: [TriviaCategory]
    }
}

enum TriviaError: LocalizedError {
    case invalidURL
    case invalidResponse
    case api(Int)
    case noQuestions
    case noCategories
    case invalidQuestionCount

    var errorDescription: String? {
        switch self {
        case .invalidQuestionCount:
            return "Choose a whole number from 1 to 50."
        case .noCategories:
            return "No categories are available right now. Try again or play with all categories."
        case .invalidURL:
            return "The trivia request could not be created."
        case .invalidResponse:
            return "The trivia service could not load questions. Please try again."
        case .api(5):
            return "Please wait five seconds before requesting another game."
        case .api(1), .noQuestions:
            return "There aren't enough questions for these settings. Try fewer questions, another category, or a different type or difficulty."
        case .api(2):
            return "These game settings aren't available. Please change your selections."
        case .api:
            return "The trivia service could not return questions. Please try again."
        }
    }
}
