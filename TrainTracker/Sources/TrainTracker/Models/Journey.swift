import Foundation

// MARK: - API Response

struct JourneysResponse: Codable {
    let journeys: [Journey]
}

// MARK: - Journey (multi-leg connection)

struct Journey: Codable, Identifiable, Hashable {
    let legs: [Leg]

    var id: String {
        legs.compactMap(\.tripId).joined(separator: "-")
    }

    // Computed summary properties
    var origin: Stop?      { legs.first?.origin }
    var destination: Stop? { legs.last?.destination }
    var plannedDeparture: Date? { legs.first?.plannedDeparture }
    var plannedArrival: Date?   { legs.last?.plannedArrival }

    var transfers: Int { legs.filter { !($0.walking ?? false) }.count - 1 }

    var totalDuration: TimeInterval? {
        guard let dep = plannedDeparture, let arr = plannedArrival else { return nil }
        return arr.timeIntervalSince(dep)
    }

    var formattedDuration: String {
        guard let d = totalDuration else { return "--" }
        let h = Int(d) / 3600
        let m = (Int(d) % 3600) / 60
        return "\(h):\(String(format: "%02d", m))h"
    }

    var isDelayed: Bool { legs.contains { $0.isDelayed } }

    /// Non-walking legs only
    var transitLegs: [Leg] { legs.filter { !($0.walking ?? false) } }
}

// MARK: - Leg (one segment)

struct Leg: Codable, Hashable {
    let tripId: String?
    let line: Line?
    let origin: Stop
    let destination: Stop
    let departure: Date?
    let plannedDeparture: Date?
    let arrival: Date?
    let plannedArrival: Date?
    let departureDelay: Int?
    let arrivalDelay: Int?
    let departurePlatform: String?
    let plannedDeparturePlatform: String?
    let arrivalPlatform: String?
    let plannedArrivalPlatform: String?
    let stopovers: [Stopover]?
    let walking: Bool?

    var effectiveDepartureDelay: Int { departureDelay ?? 0 }
    var effectiveArrivalDelay: Int   { arrivalDelay ?? 0 }
    var isDelayed: Bool { effectiveDepartureDelay > 0 || effectiveArrivalDelay > 0 }

    var hasDeparturePlatformChange: Bool {
        guard let p = plannedDeparturePlatform, let a = departurePlatform else { return false }
        return p != a
    }
}
