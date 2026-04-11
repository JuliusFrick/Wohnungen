import Foundation

protocol TrainServiceProtocol {
    /// Search trips by train number or name, e.g. "ICE 123"
    func searchTrips(query: String, results: Int) async throws -> [Trip]

    /// Fetch full trip detail including stopovers
    func fetchTripDetail(tripId: String) async throws -> Trip
}

protocol JourneyServiceProtocol {
    /// Search connections between two stops
    func searchJourneys(from fromId: String, to toId: String, results: Int) async throws -> [Journey]
}

protocol StationServiceProtocol {
    /// Search stops by name
    func searchStops(query: String, results: Int) async throws -> [Stop]

    /// Fetch departures from a stop
    func fetchDepartures(stopId: String, results: Int) async throws -> [Departure]

    /// Fetch arrivals at a stop
    func fetchArrivals(stopId: String, results: Int) async throws -> [Arrival]
}
