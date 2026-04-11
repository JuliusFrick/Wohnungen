import Foundation

// MARK: - LiveActivityManager
//
// Manages ActivityKit Live Activities for active train journeys.
// On devices without ActivityKit support (simulator, older iOS), all methods are no-ops.

final class LiveActivityManager {

    static let shared = LiveActivityManager()
    private init() {}

#if canImport(ActivityKit)
    import ActivityKit

    // Active activities keyed by trip ID
    private var activities: [String: Activity<TrainLiveActivity>] = [:]

    func startActivity(for trip: Trip) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }

        let attributes = TrainLiveActivity(
            trainName: trip.lineName,
            destination: trip.destination?.name ?? "",
            origin: trip.origin?.name ?? "",
            plannedDeparture: trip.plannedDeparture ?? trip.departure ?? Date()
        )

        let nextStop = trip.stopovers?.first(where: {
            ($0.departure ?? Date.distantPast) > Date()
        })

        let initialState = TrainLiveActivity.ContentState(
            delaySeconds: trip.effectiveDepartureDelay,
            nextStopName: nextStop?.stop.name ?? trip.destination?.name ?? "",
            nextStopDeparture: nextStop?.departure ?? trip.arrival ?? Date(),
            platform: trip.departurePlatform,
            hasPlatformChange: trip.hasDeparturePlatformChange,
            progressFraction: 0.0
        )

        do {
            let activity = try Activity.request(
                attributes: attributes,
                contentState: initialState,
                pushType: nil
            )
            activities[trip.id] = activity
        } catch {
            print("LiveActivity start error: \(error)")
        }
    }

    func updateActivity(tripId: String, state: TrainLiveActivity.ContentState) async {
        guard let activity = activities[tripId] else { return }
        await activity.update(using: state)
    }

    func endActivity(tripId: String) async {
        guard let activity = activities[tripId] else { return }
        let finalState = await activity.contentState
        await activity.end(using: finalState, dismissalPolicy: .after(Date().addingTimeInterval(30)))
        activities.removeValue(forKey: tripId)
    }
#else
    // Stubs for platforms without ActivityKit
    func startActivity(for trip: Trip) {}
    func updateActivity(tripId: String, state: TrainLiveActivity.ContentState) async {}
    func endActivity(tripId: String) async {}
#endif
}
