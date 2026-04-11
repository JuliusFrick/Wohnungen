import Foundation

// NOTE: The official DB Wagenreihung API (ist-wr.noncd.db.de) is unofficial and undocumented.
// This model uses mock data for the MVP. Replace WagonService with a real implementation
// once a stable API endpoint is available.

struct WagonFormation: Identifiable {
    let id: String    // train name e.g. "ICE 123"
    let trainName: String
    let wagons: [Wagon]

    var userWagon: Wagon? { wagons.first(where: \.isUserSeat) }
}

struct Wagon: Identifiable {
    let id: Int           // wagon number, e.g. 24
    let wagonClass: Int   // 1 or 2
    let amenities: [WagonAmenity]
    var isUserSeat: Bool
}

enum WagonAmenity: String, CaseIterable, Identifiable {
    case quiet      = "quiet"
    case bike       = "bike"
    case bistro     = "bistro"
    case accessible = "accessible"

    var id: String { rawValue }

    var sfSymbol: String {
        switch self {
        case .quiet:      return "speaker.slash.fill"
        case .bike:       return "bicycle"
        case .bistro:     return "fork.knife"
        case .accessible: return "figure.roll"
        }
    }

    var label: String {
        switch self {
        case .quiet:      return "Ruhebereich"
        case .bike:       return "Fahrrad"
        case .bistro:     return "Bordbistro"
        case .accessible: return "Barrierefrei"
        }
    }
}
