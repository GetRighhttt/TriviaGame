import Foundation

/// Gives each answer choice its own identity so the round can track the selected choice.
struct Answer: Identifiable {
    let id = UUID()
    let text: String
    let isCorrect: Bool
}
