import Foundation

struct DeparturesResponse: Codable {
    let departures: [Departure]
}

struct Departure: Codable, Identifiable {
    let tripId: String
    let direction: String?
    let line: Line?
    let when: Date?
    let plannedWhen: Date?
    let delay: Int?
    let platform: String?
    let plannedPlatform: String?
    let cancelled: Bool?

    var id: String { tripId + (plannedWhen?.timeIntervalSince1970.description ?? "") }

    var effectiveDelay: Int { delay ?? 0 }
    var isDelayed: Bool     { effectiveDelay > 0 }
    var isCancelled: Bool   { cancelled ?? false }

    var hasPlatformChange: Bool {
        guard let planned = plannedPlatform, let actual = platform else { return false }
        return planned != actual
    }

    var displayPlatform: String?        { platform ?? plannedPlatform }
    var displayDirection: String        { direction ?? "Unbekannt" }
}
