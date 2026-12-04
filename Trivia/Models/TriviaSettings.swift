import Foundation

/// Holds the selected filters and question count used to request a quiz round.
///
/// - Author: Stefan Bayne
/// - Since: 2026-10-29
struct TriviaSettings: Hashable {
    static let questionCountRange = 1...50

    var questionCount = 30
    var category: TriviaCategory?
    var questionType: QuestionType = .any
    var difficulty: Difficulty = .medium

    var isValid: Bool { Self.questionCountRange.contains(questionCount) }

    static func questionCount(from text: String) -> Int? {
        guard let count = Int(text.trimmingCharacters(in: .whitespacesAndNewlines)),
              questionCountRange.contains(count) else { return nil }
        return count
    }

    enum QuestionType: String, CaseIterable, Identifiable {
        case any = ""
        case multipleChoice = "multiple"
        case trueOrFalse = "boolean"

        var id: Self { self }
        var title: String {
            switch self {
            case .any: return "Mixed"
            case .multipleChoice: return "Multiple choice"
            case .trueOrFalse: return "True or false"
            }
        }
    }

    enum Difficulty: String, CaseIterable, Identifiable {
        case any = ""
        case easy, medium, hard

        var id: Self { self }
        var title: String {
            switch self {
            case .any: return "Any difficulty"
            case .easy: return "Easy"
            case .medium: return "Medium"
            case .hard: return "Hard"
            }
        }
    }
}

struct TriviaCategory: Decodable, Hashable, Identifiable {
    let id: Int
    let name: String
}
