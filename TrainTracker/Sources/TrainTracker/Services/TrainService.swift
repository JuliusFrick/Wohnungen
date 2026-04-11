import Foundation

// MARK: - Error Type

enum TrainServiceError: LocalizedError {
    case invalidURL
    case networkError(underlying: Error)
    case decodingError(underlying: Error)
    case httpError(statusCode: Int)
    case noResults

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Ungültige URL"
        case .networkError(let e):
            return "Netzwerkfehler: \(e.localizedDescription)"
        case .decodingError(let e):
            return "Datenfehler: \(e.localizedDescription)"
        case .httpError(let code):
            return "Serverfehler (\(code))"
        case .noResults:
            return "Keine Ergebnisse gefunden"
        }
    }
}

// MARK: - TrainService

final class TrainService: TrainServiceProtocol {

    private let baseURL = URL(string: "https://v6.db.transport.rest")!
    private let session: URLSession
    private let decoder = JSONDecoder.dbDecoder

    init(session: URLSession = .shared) {
        self.session = session
    }

    func searchTrips(query: String, results: Int = 5) async throws -> [Trip] {
        var components = URLComponents(
            url: baseURL.appendingPathComponent("trips"),
            resolvingAgainstBaseURL: false
        )!
        components.queryItems = [
            URLQueryItem(name: "query",     value: query),
            URLQueryItem(name: "results",   value: String(results)),
            URLQueryItem(name: "stopovers", value: "true")
        ]
        guard let url = components.url else { throw TrainServiceError.invalidURL }

        let data = try await fetch(url: url)
        do {
            return try decoder.decode(TripsResponse.self, from: data).trips
        } catch {
            throw TrainServiceError.decodingError(underlying: error)
        }
    }

    func fetchTripDetail(tripId: String) async throws -> Trip {
        // DB trip IDs contain | and other special chars — encode as path segment
        guard let encoded = tripId.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed)
        else { throw TrainServiceError.invalidURL }

        // Use string concat to avoid double-encoding by URL(string:)
        let urlString = baseURL.absoluteString + "/trips/" + encoded
            + "?stopovers=true&remarks=true"
        guard let url = URL(string: urlString) else { throw TrainServiceError.invalidURL }

        let data = try await fetch(url: url)
        do {
            return try decoder.decode(TripDetailResponse.self, from: data).trip
        } catch {
            throw TrainServiceError.decodingError(underlying: error)
        }
    }

    // MARK: - Shared fetch

    private func fetch(url: URL) async throws -> Data {
        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(
            "TrainTracker/1.0 (iOS; github.com/juliusfrick/wohnungen)",
            forHTTPHeaderField: "User-Agent"
        )

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw TrainServiceError.networkError(underlying: error)
        }

        if let http = response as? HTTPURLResponse,
           !(200..<300).contains(http.statusCode) {
            throw TrainServiceError.httpError(statusCode: http.statusCode)
        }
        return data
    }
}
