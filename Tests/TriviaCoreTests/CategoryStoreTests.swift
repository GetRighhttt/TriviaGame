import XCTest
@testable import TriviaCore

/// Covers category caching, retries, and cancellation.
///
/// - Author: Stefan Bayne
/// - Since: 2026-10-29
final class CategoryStoreTests: XCTestCase {
    @MainActor
    func testFailedCategoryLoadCanRetryAndSuccessIsCached() async {
        let category = TriviaCategory(id: 9, name: "General Knowledge")
        let service = StubCategoryService([
            .failure(URLError(.notConnectedToInternet)), .success([category])
        ])
        let store = CategoryStore(service: service)
        await store.loadCategories()
        XCTAssertNotNil(store.errorMessage)
        XCTAssertTrue(store.categories.isEmpty)
        XCTAssertFalse(store.isLoading)

        await store.loadCategories()
        XCTAssertNil(store.errorMessage)
        XCTAssertEqual(store.categories, [category])
        await store.loadCategories()
        XCTAssertEqual(service.requestCount, 2)
    }

    @MainActor
    func testCancelledLoadCanResumeWithoutError() async {
        let category = TriviaCategory(id: 21, name: "Sports")
        let store = CategoryStore(service: StubCategoryService([
            .failure(CancellationError()), .success([category])
        ]))
        await store.loadCategories()
        XCTAssertNil(store.errorMessage)
        XCTAssertFalse(store.isLoading)
        await store.loadCategories()
        XCTAssertEqual(store.categories, [category])
    }
}

private final class StubCategoryService: TriviaCategoryLoading {
    private var responses: [Result<[TriviaCategory], Error>]
    private(set) var requestCount = 0

    init(_ responses: [Result<[TriviaCategory], Error>]) {
        self.responses = responses
    }

    func fetchCategories() async throws -> [TriviaCategory] {
        requestCount += 1
        return try responses.removeFirst().get()
    }
}
