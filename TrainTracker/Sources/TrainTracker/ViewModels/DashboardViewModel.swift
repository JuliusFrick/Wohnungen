import Foundation
import SwiftUI

@Observable
final class DashboardViewModel {

    // MARK: - State

    var savedTrips: [SavedTrip] = []
    var isRefreshing = false
    var errorMessage: String?

    // MARK: - Dependencies

    private let trainService: TrainServiceProtocol
    private let liveActivityManager = LiveActivityManager.shared
    private let persistenceKey = "saved_trips_v2"

    init(trainService: TrainServiceProtocol = TrainService()) {
        self.trainService = trainService
        loadFromDisk()
        // Refresh any previously saved trips on startup
        if !savedTrips.isEmpty {
            Task { await refresh() }
        }
    }

    // MARK: - Intents

    func addTrip(_ trip: Trip) {
        guard !savedTrips.contains(where: { $0.id == trip.id }) else { return }
        let saved = SavedTrip(from: trip)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            savedTrips.insert(saved, at: 0)
        }
        saveToDisk()
        HapticManager.impact(.medium)
        liveActivityManager.startActivity(for: trip)
    }

    func addJourney(_ journey: Journey) {
        guard !savedTrips.contains(where: { $0.id == journey.id }) else { return }
        let saved = SavedTrip(from: journey)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            savedTrips.insert(saved, at: 0)
        }
        saveToDisk()
        HapticManager.impact(.medium)
    }

    func removeTrip(id: String) {
        withAnimation(.spring()) {
            savedTrips.removeAll { $0.id == id }
        }
        saveToDisk()
        Task { await liveActivityManager.endActivity(tripId: id) }
    }

    func removeTrips(at offsets: IndexSet) {
        let ids = offsets.map { savedTrips[$0].id }
        withAnimation(.spring()) {
            savedTrips.remove(atOffsets: offsets)
        }
        saveToDisk()
        for id in ids {
            Task { await liveActivityManager.endActivity(tripId: id) }
        }
    }

    func refresh() async {
        guard !isRefreshing else { return }
        isRefreshing = true
        HapticManager.impact(.light)
        defer { isRefreshing = false }

        await withTaskGroup(of: (String, Trip?).self) { group in
            for saved in savedTrips where !saved.isJourney {
                group.addTask { [weak self] in
                    guard let self else { return (saved.id, nil) }
                    do {
                        let trip = try await self.trainService.fetchTripDetail(tripId: saved.id)
                        return (saved.id, trip)
                    } catch {
                        return (saved.id, nil)
                    }
                }
            }
            for await (id, trip) in group {
                if let trip, let idx = savedTrips.firstIndex(where: { $0.id == id }) {
                    savedTrips[idx].liveTrip = trip
                    // Sync Live Activity
                    if let nextStop = trip.stopovers?.first(where: {
                        ($0.departure ?? .distantPast) > Date()
                    }) {
                        let state = TrainLiveActivity.ContentState(
                            delaySeconds: trip.effectiveDepartureDelay,
                            nextStopName: nextStop.stop.name,
                            nextStopDeparture: nextStop.departure ?? Date(),
                            platform: trip.departurePlatform,
                            hasPlatformChange: trip.hasDeparturePlatformChange,
                            progressFraction: {
                                guard let dep = trip.plannedDeparture,
                                      let arr = trip.plannedArrival else { return 0 }
                                return DelayCalculator.progressFraction(
                                    departure: dep, arrival: arr, now: Date()
                                )
                            }()
                        )
                        await liveActivityManager.updateActivity(tripId: id, state: state)
                    }
                }
            }
        }
        saveToDisk()
    }

    // MARK: - Persistence

    private func saveToDisk() {
        guard let data = try? JSONEncoder().encode(savedTrips) else { return }
        UserDefaults.standard.set(data, forKey: persistenceKey)
    }

    private func loadFromDisk() {
        guard let data = UserDefaults.standard.data(forKey: persistenceKey),
              let trips = try? JSONDecoder.dbDecoder.decode([SavedTrip].self, from: data)
        else { return }
        savedTrips = trips
    }
}
