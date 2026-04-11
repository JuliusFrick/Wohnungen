import Foundation

// MARK: - Shared Mock Data

enum MockData {
    static let now = Date()

    static let hamburgerHbf = Stop(id: "8002549", name: "Hamburg Hbf", location: nil)
    static let frankfurtHbf = Stop(
        id: "8098105",
        name: "Frankfurt (Main) Hbf",
        location: Stop.Location(latitude: 50.107145, longitude: 8.663789)
    )
    static let mannheimHbf  = Stop(id: "8000244", name: "Mannheim Hbf",  location: nil)
    static let stuttgartHbf = Stop(id: "8000096", name: "Stuttgart Hbf", location: nil)
    static let ulmHbf       = Stop(id: "8000170", name: "Ulm Hbf",       location: nil)
    static let augsburgHbf  = Stop(id: "8000013", name: "Augsburg Hbf",  location: nil)
    static let muenchenHbf  = Stop(
        id: "8000261",
        name: "München Hbf",
        location: Stop.Location(latitude: 48.140232, longitude: 11.558335)
    )
    static let koelnHbf     = Stop(id: "8000207", name: "Köln Hbf",      location: nil)
    static let hannoverHbf  = Stop(id: "8000152", name: "Hannover Hbf",  location: nil)
    static let berlinHbf    = Stop(id: "8011160", name: "Berlin Hbf",    location: nil)
    static let koblenzHbf   = Stop(id: "8000206", name: "Koblenz Hbf",   location: nil)
    static let hamburgHbf   = Stop(id: "8002549", name: "Hamburg Hbf",   location: nil)

    static let iceLineType  = Line(id: "ice-123", name: "ICE 123", product: "nationalExpress", mode: "train")
    static let reLine       = Line(id: "re-9",    name: "RE 9",    product: "regional",        mode: "train")
    static let ice515Line   = Line(id: "ice-515", name: "ICE 515", product: "nationalExpress", mode: "train")
    static let ic652Line    = Line(id: "ic-652",  name: "IC 652",  product: "national",        mode: "train")

    static var mockICE123: Trip {
        Trip(
            id: "1|123456|0|80|11042026",
            direction: "München Hbf",
            line: iceLineType,
            origin: frankfurtHbf,
            destination: muenchenHbf,
            departure: now.addingTimeInterval(720),
            plannedDeparture: now.addingTimeInterval(720),
            arrival: now.addingTimeInterval(12000),
            plannedArrival: now.addingTimeInterval(12000),
            departureDelay: nil,
            arrivalDelay: nil,
            departurePlatform: "8",
            plannedDeparturePlatform: "8",
            arrivalPlatform: "18",
            plannedArrivalPlatform: "18",
            cancelled: false,
            stopovers: [
                Stopover(
                    stop: mannheimHbf,
                    arrival: now.addingTimeInterval(2400),
                    plannedArrival: now.addingTimeInterval(2400),
                    arrivalDelay: nil,
                    departure: now.addingTimeInterval(2580),
                    plannedDeparture: now.addingTimeInterval(2460),
                    departureDelay: 120,
                    arrivalPlatform: "3", plannedArrivalPlatform: "5",
                    departurePlatform: "3", plannedDeparturePlatform: "5",
                    cancelled: false, skipped: false
                ),
                Stopover(
                    stop: stuttgartHbf,
                    arrival: now.addingTimeInterval(4800),
                    plannedArrival: now.addingTimeInterval(4680),
                    arrivalDelay: 120,
                    departure: now.addingTimeInterval(4980),
                    plannedDeparture: now.addingTimeInterval(4860),
                    departureDelay: 120,
                    arrivalPlatform: "4", plannedArrivalPlatform: "4",
                    departurePlatform: "4", plannedDeparturePlatform: "4",
                    cancelled: false, skipped: false
                ),
                Stopover(
                    stop: ulmHbf,
                    arrival: now.addingTimeInterval(7200),
                    plannedArrival: now.addingTimeInterval(7080),
                    arrivalDelay: 120,
                    departure: now.addingTimeInterval(7320),
                    plannedDeparture: now.addingTimeInterval(7200),
                    departureDelay: 120,
                    arrivalPlatform: "2", plannedArrivalPlatform: "2",
                    departurePlatform: "2", plannedDeparturePlatform: "2",
                    cancelled: false, skipped: false
                ),
                Stopover(
                    stop: augsburgHbf,
                    arrival: now.addingTimeInterval(9600),
                    plannedArrival: now.addingTimeInterval(9480),
                    arrivalDelay: 120,
                    departure: now.addingTimeInterval(9720),
                    plannedDeparture: now.addingTimeInterval(9600),
                    departureDelay: 120,
                    arrivalPlatform: "6", plannedArrivalPlatform: "6",
                    departurePlatform: "6", plannedDeparturePlatform: "6",
                    cancelled: false, skipped: false
                )
            ]
        )
    }

    static var mockRE9: Trip {
        Trip(
            id: "2|789012|0|80|11042026",
            direction: "Köln Hbf",
            line: reLine,
            origin: frankfurtHbf,
            destination: koelnHbf,
            departure: now.addingTimeInterval(1800),
            plannedDeparture: now.addingTimeInterval(300),
            arrival: now.addingTimeInterval(14400),
            plannedArrival: now.addingTimeInterval(12900),
            departureDelay: 1500,
            arrivalDelay: 1500,
            departurePlatform: "4a",
            plannedDeparturePlatform: "3",
            arrivalPlatform: nil,
            plannedArrivalPlatform: nil,
            cancelled: false,
            stopovers: []
        )
    }

    static var mockJourney: Journey {
        let leg1 = Leg(
            tripId: "3|111|0|80|11042026",
            line: ice515Line,
            origin: koelnHbf,
            destination: hannoverHbf,
            departure: now.addingTimeInterval(600),
            plannedDeparture: now.addingTimeInterval(600),
            arrival: now.addingTimeInterval(5400),
            plannedArrival: now.addingTimeInterval(5400),
            departureDelay: nil,
            arrivalDelay: nil,
            departurePlatform: "4",
            plannedDeparturePlatform: "4",
            arrivalPlatform: "7",
            plannedArrivalPlatform: "7",
            stopovers: nil,
            walking: false
        )
        let leg2 = Leg(
            tripId: "4|222|0|80|11042026",
            line: ic652Line,
            origin: hannoverHbf,
            destination: berlinHbf,
            departure: now.addingTimeInterval(6720),
            plannedDeparture: now.addingTimeInterval(6720),
            arrival: now.addingTimeInterval(14340),
            plannedArrival: now.addingTimeInterval(13440),
            departureDelay: nil,
            arrivalDelay: 900,
            departurePlatform: "8",
            plannedDeparturePlatform: "8",
            arrivalPlatform: nil,
            plannedArrivalPlatform: nil,
            stopovers: nil,
            walking: false
        )
        return Journey(legs: [leg1, leg2])
    }

    static var mockDepartures: [Departure] {
        [
            Departure(
                tripId: "dep-1", direction: "Berlin Hbf",
                line: Line(id: "ice-543", name: "ICE 543", product: "nationalExpress", mode: "train"),
                when: now.addingTimeInterval(900),
                plannedWhen: now.addingTimeInterval(900),
                delay: nil, platform: "9", plannedPlatform: "9", cancelled: false
            ),
            Departure(
                tripId: "dep-2", direction: "Koblenz Hbf",
                line: Line(id: "re-9", name: "RE 9", product: "regional", mode: "train"),
                when: now.addingTimeInterval(1260 + 840),
                plannedWhen: now.addingTimeInterval(1260),
                delay: 840, platform: "2a", plannedPlatform: "2a", cancelled: false
            ),
            Departure(
                tripId: "dep-3", direction: "Hamburg Hbf",
                line: Line(id: "ic-2023", name: "IC 2023", product: "national", mode: "train"),
                when: now.addingTimeInterval(1860),
                plannedWhen: now.addingTimeInterval(1860),
                delay: nil, platform: "11", plannedPlatform: "11", cancelled: false
            ),
            Departure(
                tripId: "dep-4", direction: "Stuttgart Hbf",
                line: Line(id: "ice-573", name: "ICE 573", product: "nationalExpress", mode: "train"),
                when: now.addingTimeInterval(2700),
                plannedWhen: now.addingTimeInterval(2700),
                delay: nil, platform: "5", plannedPlatform: "5", cancelled: false
            ),
            Departure(
                tripId: "dep-5", direction: "München Hbf",
                line: Line(id: "ice-1085", name: "ICE 1085", product: "nationalExpress", mode: "train"),
                when: now.addingTimeInterval(3300 + 360),
                plannedWhen: now.addingTimeInterval(3300),
                delay: 360, platform: "7", plannedPlatform: "4", cancelled: false
            )
        ]
    }
}

// MARK: - Mock TrainService

final class MockTrainService: TrainServiceProtocol {
    var shouldThrow = false
    var simulatedLatency: UInt64 = 600_000_000 // 0.6s

    func searchTrips(query: String, results: Int) async throws -> [Trip] {
        try await Task.sleep(nanoseconds: simulatedLatency)
        if shouldThrow { throw TrainServiceError.networkError(underlying: URLError(.notConnectedToInternet)) }
        return [MockData.mockICE123, MockData.mockRE9]
    }

    func fetchTripDetail(tripId: String) async throws -> Trip {
        try await Task.sleep(nanoseconds: simulatedLatency)
        if shouldThrow { throw TrainServiceError.networkError(underlying: URLError(.notConnectedToInternet)) }
        return tripId.contains("2|") ? MockData.mockRE9 : MockData.mockICE123
    }
}

// MARK: - Mock StationService

final class MockStationService: StationServiceProtocol {
    func searchStops(query: String, results: Int) async throws -> [Stop] {
        try? await Task.sleep(nanoseconds: 400_000_000)
        return [MockData.frankfurtHbf, MockData.muenchenHbf, MockData.berlinHbf,
                MockData.koelnHbf, MockData.hamburgHbf, MockData.hannoverHbf]
            .filter { $0.name.localizedCaseInsensitiveContains(query) || query.isEmpty }
    }

    func fetchDepartures(stopId: String, results: Int) async throws -> [Departure] {
        try? await Task.sleep(nanoseconds: 500_000_000)
        return MockData.mockDepartures
    }

    func fetchArrivals(stopId: String, results: Int) async throws -> [Arrival] {
        try? await Task.sleep(nanoseconds: 500_000_000)
        return []
    }
}
