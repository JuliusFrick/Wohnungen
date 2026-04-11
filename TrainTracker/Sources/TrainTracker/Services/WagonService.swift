import Foundation

// TODO: Integrate real Wagenreihung API when stable.
// The unofficial endpoint is: https://ist-wr.noncd.db.de/wagenreihung/1.0/{trainNumber}/{date}/{stationEva}
// Currently returns mock data for UI development.

final class WagonService {

    func fetchFormation(trainName: String, userWagonHint: Int? = nil) async -> WagonFormation {
        // Simulate network latency
        try? await Task.sleep(nanoseconds: 300_000_000)
        return Self.mockFormation(trainName: trainName, userWagon: userWagonHint ?? 24)
    }

    static func mockFormation(trainName: String, userWagon: Int) -> WagonFormation {
        let wagons: [Wagon] = (21...26).map { number in
            let amenities: [WagonAmenity] = {
                switch number {
                case 21: return [.accessible]
                case 22: return [.bike]
                case 23: return [.quiet]
                case 24: return [.quiet, .bistro]
                case 25: return [.bistro]
                case 26: return []
                default: return []
                }
            }()
            return Wagon(
                id: number,
                wagonClass: number <= 22 ? 1 : 2,
                amenities: amenities,
                isUserSeat: number == userWagon
            )
        }
        return WagonFormation(id: trainName, trainName: trainName, wagons: wagons)
    }
}
