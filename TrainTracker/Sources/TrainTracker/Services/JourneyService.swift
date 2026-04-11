import Foundation

final class JourneyService: JourneyServiceProtocol {

    private let baseURL = URL(string: "https://v6.db.transport.rest")!
    private let session: URLSession
    private let decoder = JSONDecoder.dbDecoder

    init(session: URLSession = .shared) {
        self.session = session
    }

    func searchJourneys(from fromId: String, to toId: String, results: Int = 3) async throws -> [Journey] {
        var components = URLComponents(
            url: baseURL.appendingPathComponent("journeys"),
            resolvingAgainstBaseURL: false
        )!
        components.queryItems = [
            URLQueryItem(name: "from",      value: fromId),
            URLQueryItem(name: "to",        value: toId),
            URLQueryItem(name: "results",   value: String(results)),
            URLQueryItem(name: "stopovers", value: "true")
        ]
        guard let url = components.url else { throw TrainServiceError.invalidURL }

        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await session.data(for: request)
        if let http = response as? HTTPURLResponse,
           !(200..<300).contains(http.statusCode) {
            throw TrainServiceError.httpError(statusCode: http.statusCode)
        }

        do {
            return try decoder.decode(JourneysResponse.self, from: data).journeys
        } catch {
            throw TrainServiceError.decodingError(underlying: error)
        }
    }
}
