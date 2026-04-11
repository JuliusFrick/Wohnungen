import Foundation
import SwiftUI

@Observable
final class TripDetailViewModel {

    // MARK: - State

    var trip: Trip
    var isLoading = false
    var errorMessage: String?
    var now = Date()   // drives live countdown — updated every second

    // MARK: - Dependencies

    private let service: TrainServiceProtocol
    private var pollingTask: Task<Void, Never>?
    private var clockTask: Task<Void, Never>?

    init(trip: Trip, service: TrainServiceProtocol = TrainService()) {
        self.trip = trip
        self.service = service
    }

    // MARK: - Lifecycle

    func onAppear() {
        startClock()
        startPolling()
    }

    func onDisappear() {
        pollingTask?.cancel()
        pollingTask = nil
        clockTask?.cancel()
        clockTask = nil
    }

    // MARK: - Manual refresh

    func refresh() async {
        isLoading = true
        defer { isLoading = false }
        HapticManager.impact(.light)
        do {
            trip = try await service.fetchTripDetail(tripId: trip.id)
        } catch {
            errorMessage = (error as? TrainServiceError)?.errorDescription
                           ?? error.localizedDescription
        }
    }

    // MARK: - Computed for views

    var departureCountdown: String {
        guard let dep = trip.plannedDeparture ?? trip.departure else { return "--" }
        return DelayCalculator.countdown(from: now, to: dep)
    }

    var countdownShort: String {
        guard let dep = trip.plannedDeparture ?? trip.departure else { return "--" }
        return DelayCalculator.countdownShort(from: now, to: dep)
    }

    var isBoarded: Bool {
        guard let dep = trip.departure ?? trip.plannedDeparture else { return false }
        return now >= dep
    }

    var progressFraction: Double {
        guard let dep = trip.plannedDeparture, let arr = trip.plannedArrival else { return 0 }
        return DelayCalculator.progressFraction(departure: dep, arrival: arr, now: now)
    }

    var currentOrNextStop: Stopover? {
        trip.stopovers?.first(where: { ($0.departure ?? .distantPast) > now })
    }

    // MARK: - Private tasks

    private func startClock() {
        clockTask?.cancel()
        clockTask = Task { @MainActor in
            while !Task.isCancelled {
                now = Date()
                try? await Task.sleep(nanoseconds: 1_000_000_000)
            }
        }
    }

    private func startPolling() {
        pollingTask?.cancel()
        pollingTask = Task { @MainActor in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 30_000_000_000) // 30s
                guard !Task.isCancelled else { return }
                do {
                    trip = try await service.fetchTripDetail(tripId: trip.id)
                } catch {
                    // Silently ignore background refresh failures
                }
            }
        }
    }
}
