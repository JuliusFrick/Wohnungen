import Foundation

struct Stopover: Codable, Identifiable, Hashable {
    let stop: Stop
    let arrival: Date?
    let plannedArrival: Date?
    let arrivalDelay: Int?
    let departure: Date?
    let plannedDeparture: Date?
    let departureDelay: Int?
    let arrivalPlatform: String?
    let plannedArrivalPlatform: String?
    let departurePlatform: String?
    let plannedDeparturePlatform: String?
    let cancelled: Bool?
    let skipped: Bool?

    var id: String {
        stop.id + (plannedArrival?.timeIntervalSince1970.description
                   ?? plannedDeparture?.timeIntervalSince1970.description ?? "")
    }

    var effectiveArrivalDelay: Int   { arrivalDelay ?? 0 }
    var effectiveDepartureDelay: Int { departureDelay ?? 0 }
    var maxDelay: Int { max(effectiveArrivalDelay, effectiveDepartureDelay) }

    var hasPlatformChange: Bool {
        let plannedP = plannedArrivalPlatform ?? plannedDeparturePlatform
        let actualP  = arrivalPlatform ?? departurePlatform
        guard let planned = plannedP, let actual = actualP else { return false }
        return planned != actual
    }

    var displayPlatform: String?        { departurePlatform ?? arrivalPlatform }
    var plannedDisplayPlatform: String? { plannedDeparturePlatform ?? plannedArrivalPlatform }
    var displayTime: Date?              { plannedDeparture ?? plannedArrival }
}
