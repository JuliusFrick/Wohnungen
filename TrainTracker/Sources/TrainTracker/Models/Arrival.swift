import Foundation

struct ArrivalsResponse: Codable {
    let arrivals: [Arrival]
}

struct Arrival: Codable, Identifiable {
    let tripId: String
    let provenance: String?     // origin station name
    let line: Line?
    let when: Date?
    let plannedWhen: Date?
    let delay: Int?
    let platform: String?
    let plannedPlatform: String?
    let cancelled: Bool?

    var id: String { tripId + (plannedWhen?.timeIntervalSince1970.description ?? "") }

    var effectiveDelay: Int  { delay ?? 0 }
    var isDelayed: Bool      { effectiveDelay > 0 }
    var isCancelled: Bool    { cancelled ?? false }

    var hasPlatformChange: Bool {
        guard let planned = plannedPlatform, let actual = platform else { return false }
        return planned != actual
    }

    var displayPlatform: String? { platform ?? plannedPlatform }
    var displayProvenance: String { provenance ?? "Unbekannt" }
}
