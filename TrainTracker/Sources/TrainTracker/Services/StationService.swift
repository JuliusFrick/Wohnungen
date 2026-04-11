import Foundation

final class StationService: StationServiceProtocol {

    private let baseURL = URL(string: "https://v6.db.transport.rest")!
    private let session: URLSession
    private let decoder = JSONDecoder.dbDecoder

    init(session: URLSession = .shared) {
        self.session = session
    }

    // MARK: - Stop Search

    func searchStops(query: String, results: Int = 10) async throws -> [Stop] {
        var components = URLComponents(
            url: baseURL.appendingPathComponent("stops"),
            resolvingAgainstBaseURL: false
        )!
        components.queryItems = [
            URLQueryItem(name: "query",   value: query),
            URLQueryItem(name: "results", value: String(results)),
            URLQueryItem(name: "fuzzy",   value: "true")
        ]
        guard let url = components.url else { throw TrainServiceError.invalidURL }

        let data = try await fetchData(from: url)
        do {
            return try JSONDecoder.dbDecoder.decode([Stop].self, from: data)
        } catch {
            throw TrainServiceError.decodingError(underlying: error)
        }
    }

    // MARK: - Departures

    func fetchDepartures(stopId: String, results: Int = 20) async throws -> [Departure] {
        var components = URLComponents(
            url: baseURL
                .appendingPathComponent("stops")
                .appendingPathComponent(stopId)
                .appendingPathComponent("departures"),
            resolvingAgainstBaseURL: false
        )!
        components.queryItems = [
            URLQueryItem(name: "results", value: String(results)),
            URLQueryItem(name: "duration", value: "120")   // next 2 hours
        ]
        guard let url = components.url else { throw TrainServiceError.invalidURL }

        let data = try await fetchData(from: url)
        do {
            return try decoder.decode(DeparturesResponse.self, from: data).departures
        } catch {
            throw TrainServiceError.decodingError(underlying: error)
        }
    }

    // MARK: - Arrivals

    func fetchArrivals(stopId: String, results: Int = 20) async throws -> [Arrival] {
        var components = URLComponents(
            url: baseURL
                .appendingPathComponent("stops")
                .appendingPathComponent(stopId)
                .appendingPathComponent("arrivals"),
            resolvingAgainstBaseURL: false
        )!
        components.queryItems = [
            URLQueryItem(name: "results",  value: String(results)),
            URLQueryItem(name: "duration", value: "120")
        ]
        guard let url = components.url else { throw TrainServiceError.invalidURL }

        let data = try await fetchData(from: url)
        do {
            return try decoder.decode(ArrivalsResponse.self, from: data).arrivals
        } catch {
            throw TrainServiceError.decodingError(underlying: error)
        }
    }

    // MARK: - Private

    private func fetchData(from url: URL) async throws -> Data {
        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        let (data, response) = try await session.data(for: request)
        if let http = response as? HTTPURLResponse,
           !(200..<300).contains(http.statusCode) {
            throw TrainServiceError.httpError(statusCode: http.statusCode)
        }
        return data
    }
}
