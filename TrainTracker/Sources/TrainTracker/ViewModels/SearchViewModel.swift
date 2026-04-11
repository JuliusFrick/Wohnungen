import Foundation
import SwiftUI

@Observable
final class SearchViewModel {

    // MARK: - State

    var query = ""
    var results: [Trip] = []
    var isSearching = false
    var errorMessage: String?

    // MARK: - Dependencies

    private let service: TrainServiceProtocol
    private var debounceTask: Task<Void, Never>?

    init(service: TrainServiceProtocol = TrainService()) {
        self.service = service
    }

    // MARK: - Intents

    /// Call on every keystroke — handles debounce internally
    func onQueryChanged(_ newQuery: String) {
        query = newQuery
        errorMessage = nil
        debounceTask?.cancel()

        let trimmed = newQuery.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else {
            results = []
            isSearching = false
            return
        }

        debounceTask = Task { @MainActor in
            do {
                try await Task.sleep(nanoseconds: 400_000_000) // 400ms debounce
                guard !Task.isCancelled else { return }
                await performSearch(query: trimmed)
            } catch {
                // Task cancelled — expected, ignore
            }
        }
    }

    func clearSearch() {
        debounceTask?.cancel()
        query = ""
        results = []
        errorMessage = nil
        isSearching = false
    }

    // MARK: - Private

    @MainActor
    private func performSearch(query: String) async {
        isSearching = true
        defer { isSearching = false }
        do {
            results = try await service.searchTrips(query: query, results: 10)
            if results.isEmpty {
                errorMessage = "Keine Züge für \"\(query)\" gefunden."
            }
        } catch {
            errorMessage = (error as? TrainServiceError)?.errorDescription
                           ?? error.localizedDescription
            results = []
        }
    }
}
