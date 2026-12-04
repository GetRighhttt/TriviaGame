import Foundation

/// Decodes the response wrapper and question data from Open Trivia DB.
///
/// - Author: Stefan Bayne
/// - Since: 2026-10-29
struct TriviaData: Decodable {
    let responseCode: Int
    let results: [Question]

    struct Question: Decodable {
        let question: String
        let correctAnswer: String
        let incorrectAnswers: [String]

        var answers: [Answer] {
            let correct = Answer(text: correctAnswer, isCorrect: true)
            let incorrect = incorrectAnswers.map { Answer(text: $0, isCorrect: false) }
            return ([correct] + incorrect).shuffled()
        }

        init(question: String, correctAnswer: String, incorrectAnswers: [String]) {
            self.question = question
            self.correctAnswer = correctAnswer
            self.incorrectAnswers = incorrectAnswers
        }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            question = try Self.decodeText(container.decode(String.self, forKey: .question))
            correctAnswer = try Self.decodeText(container.decode(String.self, forKey: .correctAnswer))
            incorrectAnswers = try container.decode([String].self, forKey: .incorrectAnswers)
                .map(Self.decodeText)
        }

        private enum CodingKeys: String, CodingKey {
            case question, correctAnswer, incorrectAnswers
        }

        private static func decodeText(_ encoded: String) throws -> String {
            guard let data = Data(base64Encoded: encoded),
                  let text = String(data: data, encoding: .utf8) else {
                throw DecodingError.dataCorrupted(.init(
                    codingPath: [],
                    debugDescription: "Expected Base64-encoded UTF-8 text."
                ))
            }
            return text
        }
    }
}
