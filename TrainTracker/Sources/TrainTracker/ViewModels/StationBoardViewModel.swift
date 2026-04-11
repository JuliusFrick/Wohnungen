import Foundation
import SwiftUI

@Observable
final class StationBoardViewModel {

    // MARK: - Board Mode

    enum BoardMode: String, CaseIterable {
        case departures = "Abfahrt"
        case arrivals   = "Ankunft"
    }

    // MARK: - State

    var stationQuery = ""
    var stopResults: [Stop] = []
    var selectedStop: Stop?
    var boardMode: BoardMode = .departures
    var departures: [Departure] = []
    var arrivals: [Arrival] = []
    var isSearchingStop = false
    var isLoadingBoard = false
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
        await loadBoard()
        startPolling()
    }

    func refresh() async {
        HapticManager.impact(.light)
        await loadBoard()
    }

    func switchMode(to mode: BoardMode) {
        boardMode = mode
        Task { await loadBoard() }
    }

    func resetToSearch() {
        pollingTask?.cancel()
        selectedStop = nil
        departures = []
        arrivals = []
        stationQuery = ""
        errorMessage = nil
    }

    // MARK: - Private

    private func loadBoard() async {
        guard let stop = selectedStop else { return }
        isLoadingBoard = true
        errorMessage = nil
        defer { isLoadingBoard = false }
        do {
            switch boardMode {
            case .departures:
                departures = try await service.fetchDepartures(stopId: stop.id, results: 20)
            case .arrivals:
                arrivals = try await service.fetchArrivals(stopId: stop.id, results: 20)
            }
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
                await loadBoard()
            }
        }
    }

    func onDisappear() {
        pollingTask?.cancel()
        debounceTask?.cancel()
    }
}
