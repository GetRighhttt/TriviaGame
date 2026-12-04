import Foundation

/// Gives each answer choice its own identity so the round can track the selected choice.
///
/// - Author: Stefan Bayne
/// - Since: 2026-10-29
struct Answer: Identifiable {
    let id = UUID()
    let text: String
    let isCorrect: Bool
}
