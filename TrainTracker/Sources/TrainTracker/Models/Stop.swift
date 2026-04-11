import Foundation

struct Stop: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let location: Location?

    struct Location: Codable, Hashable {
        let latitude: Double
        let longitude: Double
    }
}
