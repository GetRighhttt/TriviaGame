import Combine
import Foundation

/// Loads and caches categories so returning to setup uses the existing results.
///
/// - Author: Stefan Bayne
/// - Since: 2026-10-29
@MainActor
final class CategoryStore: ObservableObject {
    @Published private(set) var categories: [TriviaCategory] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let service: any TriviaCategoryLoading

    init(service: any TriviaCategoryLoading = TriviaService()) {
        self.service = service
    }

    func loadCategories() async {
        guard !isLoading, categories.isEmpty else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let loadedCategories = try await service.fetchCategories()
            try Task.checkCancellation()
            categories = loadedCategories
        } catch {
            guard !Task.isCancelled, !(error is CancellationError),
                  (error as? URLError)?.code != .cancelled else { return }
            errorMessage = "Categories couldn't load. You can retry or start a game with all categories."
        }
    }
}
