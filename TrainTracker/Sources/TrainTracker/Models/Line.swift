import SwiftUI

struct Line: Codable, Hashable {
    let id: String?
    let name: String?
    let product: String?
    let mode: String?

    var displayName: String { name ?? id ?? "Unbekannt" }

    var productCategory: ProductCategory {
        switch product {
        case "nationalExpress":         return .ice
        case "national":                return .ic
        case "regional", "regionalExp": return .re
        case "suburban":                return .sbahn
        case "subway":                  return .ubahn
        case "bus":                     return .bus
        default:                        return .unknown
        }
    }

    enum ProductCategory {
        case ice, ic, re, sbahn, ubahn, bus, unknown

        var abbreviation: String {
            switch self {
            case .ice:     return "ICE"
            case .ic:      return "IC"
            case .re:      return "RE"
            case .sbahn:   return "S"
            case .ubahn:   return "U"
            case .bus:     return "Bus"
            case .unknown: return "Zug"
            }
        }

        var badgeColor: Color {
            switch self {
            case .ice, .ic: return Color(red: 0.925, green: 0.0, blue: 0.086) // DB Rot #EC0016
            case .re:       return .blue
            case .sbahn:    return Color(red: 0.0, green: 0.55, blue: 0.27)
            case .ubahn:    return .blue
            default:        return .gray
            }
        }
    }
}
