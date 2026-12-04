import XCTest
@testable import TriviaCore

/// Checks question count validation against the API limits.
///
/// - Author: Stefan Bayne
/// - Since: 2026-10-29
final class TriviaSettingsTests: XCTestCase {
    func testCountAcceptsWholeNumbersWithinAPILimit() {
        XCTAssertEqual(TriviaSettings.questionCount(from: "1"), 1)
        XCTAssertEqual(TriviaSettings.questionCount(from: "50"), 50)
        XCTAssertEqual(TriviaSettings.questionCount(from: " 30\n"), 30)
    }

    func testCountRejectsEmptyInvalidAndOutOfRangeInput() {
        for text in ["", " ", "0", "51", "-2", "1.5", "abc", "99999999999999999999999"] {
            XCTAssertNil(TriviaSettings.questionCount(from: text), text)
        }
    }
}
