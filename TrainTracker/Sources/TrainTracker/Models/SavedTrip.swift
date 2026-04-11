import Foundation

/// Lightweight record persisted to UserDefaults.
/// Stores enough info to re-fetch the live trip and display last-known state offline.
struct SavedTrip: Codable, Identifiable, Hashable {
    let id: String
    let lineName: String
    let originName: String
    let destinationName: String
    let plannedDeparture: Date?
    let addedAt: Date

    // Last fetched live state (updated on refresh)
    var liveTrip: Trip?

    // Set when this is a multi-leg journey connection
    var liveJourney: Journey?
    var isJourney: Bool { liveJourney != nil }

    init(from trip: Trip) {
        self.id              = trip.id
        self.lineName        = trip.lineName
        self.originName      = trip.origin?.name ?? ""
        self.destinationName = trip.destination?.name ?? ""
        self.plannedDeparture = trip.plannedDeparture ?? trip.departure
        self.addedAt         = Date()
        self.liveTrip        = trip
        self.liveJourney     = nil
    }

    init(from journey: Journey) {
        let firstLeg = journey.transitLegs.first
        self.id              = journey.id
        self.lineName        = firstLeg?.line?.displayName ?? "Verbindung"
        self.originName      = journey.origin?.name ?? ""
        self.destinationName = journey.destination?.name ?? ""
        self.plannedDeparture = journey.plannedDeparture
        self.addedAt         = Date()
        self.liveTrip        = nil
        self.liveJourney     = journey
    }

    /// Route description e.g. "Hamburg Hbf → München Hbf"
    var routeLabel: String { "\(originName) → \(destinationName)" }
}
