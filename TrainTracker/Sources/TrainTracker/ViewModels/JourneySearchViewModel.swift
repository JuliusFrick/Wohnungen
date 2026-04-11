import Foundation
import SwiftUI

@Observable
final class JourneySearchViewModel {

    // MARK: - State

    enum ActiveField { case from, to }

    var fromQuery = ""
    var toQuery = ""
    var fromStop: Stop?
    var toStop: Stop?
    var activeField: ActiveField?
    var stopSuggestions: [Stop] = []
    var journeys: [Journey] = []
    var isSearchingStops = false
    var isSearchingJourneys = false
    var errorMessage: String?

    // MARK: - Dependencies

    private let stationService: StationServiceProtocol
    private let journeyService: JourneyServiceProtocol
    private var debounceTask: Task<Void, Never>?

    init(
        stationService: StationServiceProtocol = StationService(),
        journeyService: JourneyServiceProtocol = JourneyService()
    ) {
        self.stationService = stationService
        self.journeyService = journeyService
    }

    // MARK: - Intents

    func onFromQueryChanged(_ query: String) {
        fromStop = nil
        journeys = []
        errorMessage = nil
        activeField = .from
        searchStops(query: query)
    }

    func onToQueryChanged(_ query: String) {
        toStop = nil
        journeys = []
        errorMessage = nil
        activeField = .to
        searchStops(query: query)
    }

    func selectFromStop(_ stop: Stop) {
        fromStop = stop
        fromQuery = stop.name
        stopSuggestions = []
        activeField = nil
        if toStop != nil {
            Task { await performJourneySearch() }
        }
    }

    func selectToStop(_ stop: Stop) {
        toStop = stop
        toQuery = stop.name
        stopSuggestions = []
        activeField = nil
        if fromStop != nil {
            Task { await performJourneySearch() }
        }
    }

    func swapStops() {
        let tmpQuery = fromQuery
        let tmpStop  = fromStop
        fromQuery = toQuery
        fromStop  = toStop
        toQuery   = tmpQuery
        toStop    = tmpStop
        journeys  = []
        errorMessage = nil
        if fromStop != nil && toStop != nil {
            Task { await performJourneySearch() }
        }
    }

    func searchJourneys() async {
        await performJourneySearch()
    }

    func clear() {
        debounceTask?.cancel()
        fromQuery = ""
        toQuery   = ""
        fromStop  = nil
        toStop    = nil
        stopSuggestions = []
        journeys  = []
        errorMessage = nil
        activeField = nil
    }

    func dismissSuggestions() {
        stopSuggestions = []
        activeField = nil
    }

    // MARK: - Private

    @MainActor
    private func performJourneySearch() async {
        guard let from = fromStop, let to = toStop else { return }
        errorMessage = nil
        journeys = []
        isSearchingJourneys = true
        defer { isSearchingJourneys = false }
        do {
            journeys = try await journeyService.searchJourneys(
                from: from.id, to: to.id, results: 6
            )
            if journeys.isEmpty {
                errorMessage = "Keine Verbindungen von \(from.name) nach \(to.name) gefunden."
            }
        } catch {
            errorMessage = (error as? TrainServiceError)?.errorDescription
                           ?? error.localizedDescription
        }
    }

    private func searchStops(query: String) {
        debounceTask?.cancel()
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else {
            stopSuggestions = []
            return
        }
        debounceTask = Task { @MainActor in
            do {
                try await Task.sleep(nanoseconds: 350_000_000)
                guard !Task.isCancelled else { return }
                isSearchingStops = true
                defer { isSearchingStops = false }
                stopSuggestions = try await stationService.searchStops(
                    query: trimmed, results: 8
                )
            } catch { /* ignore cancellation */ }
        }
    }
}
