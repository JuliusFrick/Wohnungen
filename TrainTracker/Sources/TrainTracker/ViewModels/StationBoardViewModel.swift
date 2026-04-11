import Foundation
import SwiftUI

@Observable
final class StationBoardViewModel {

    // MARK: - State

    var stationQuery = ""
    var stopResults: [Stop] = []
    var selectedStop: Stop?
    var departures: [Departure] = []
    var isSearchingStop = false
    var isLoadingDepartures = false
    var errorMessage: String?

    // MARK: - Dependencies

    private let service: StationServiceProtocol
    private var debounceTask: Task<Void, Never>?
    private var pollingTask: Task<Void, Never>?

    init(service: StationServiceProtocol = StationService()) {
        self.service = service
    }

    // MARK: - Intents

    func onStationQueryChanged(_ query: String) {
        stationQuery = query
        debounceTask?.cancel()

        let trimmed = query.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else {
            stopResults = []
            isSearchingStop = false
            return
        }

        debounceTask = Task { @MainActor in
            do {
                try await Task.sleep(nanoseconds: 400_000_000)
                guard !Task.isCancelled else { return }
                isSearchingStop = true
                defer { isSearchingStop = false }
                stopResults = try await service.searchStops(query: trimmed, results: 10)
            } catch { /* ignore cancellation */ }
        }
    }

    func selectStop(_ stop: Stop) async {
        selectedStop = stop
        stationQuery = stop.name
        stopResults = []
        await loadDepartures()
        startPolling()
    }

    func refresh() async {
        HapticManager.impact(.light)
        await loadDepartures()
    }

    // MARK: - Private

    private func loadDepartures() async {
        guard let stop = selectedStop else { return }
        isLoadingDepartures = true
        errorMessage = nil
        defer { isLoadingDepartures = false }
        do {
            departures = try await service.fetchDepartures(stopId: stop.id, results: 20)
        } catch {
            errorMessage = (error as? TrainServiceError)?.errorDescription
                           ?? error.localizedDescription
        }
    }

    private func startPolling() {
        pollingTask?.cancel()
        pollingTask = Task { @MainActor in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 30_000_000_000) // 30s
                guard !Task.isCancelled else { return }
                await loadDepartures()
            }
        }
    }

    func onDisappear() {
        pollingTask?.cancel()
        debounceTask?.cancel()
    }
}
