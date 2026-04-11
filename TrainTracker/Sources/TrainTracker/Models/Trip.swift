import Foundation

// MARK: - API Response Envelopes

struct TripsResponse: Codable {
    let trips: [Trip]
}

struct TripDetailResponse: Codable {
    let trip: Trip
}

// MARK: - Trip

struct Trip: Codable, Identifiable, Hashable {
    let id: String
    let direction: String?
    let line: Line?
    let origin: Stop?
    let destination: Stop?
    let departure: Date?
    let plannedDeparture: Date?
    let arrival: Date?
    let plannedArrival: Date?
    let departureDelay: Int?
    let arrivalDelay: Int?
    let departurePlatform: String?
    let plannedDeparturePlatform: String?
    let arrivalPlatform: String?
    let plannedArrivalPlatform: String?
    let cancelled: Bool?
    let stopovers: [Stopover]?

    // MARK: - Computed

    var lineName: String { line?.displayName ?? id }

    var effectiveDepartureDelay: Int { departureDelay ?? 0 }
    var effectiveArrivalDelay: Int   { arrivalDelay ?? 0 }
    var maxDelay: Int { max(effectiveDepartureDelay, effectiveArrivalDelay) }

    var isDelayed: Bool    { maxDelay > 0 }
    var isCancelled: Bool  { cancelled ?? false }

    var hasDeparturePlatformChange: Bool {
        guard let planned = plannedDeparturePlatform,
              let actual  = departurePlatform else { return false }
        return planned != actual
    }

    var status: TripStatus {
        if isCancelled { return .cancelled }
        if maxDelay == 0 { return .onTime }
        if maxDelay <= 300 { return .minorDelay }
        return .majorDelay
    }

    enum TripStatus {
        case onTime, minorDelay, majorDelay, cancelled
    }
}

// MARK: - Shared ISO8601 Decoder

extension JSONDecoder {
    static let dbDecoder: JSONDecoder = {
        let decoder = JSONDecoder()
        let formatter = ISO8601DateFormatter()
        decoder.dateDecodingStrategy = .custom { dec in
            let container = try dec.singleValueContainer()
            let str = try container.decode(String.self)
            let options: [ISO8601DateFormatter.Options] = [
                [.withInternetDateTime, .withFractionalSeconds],
                [.withInternetDateTime]
            ]
            for opt in options {
                formatter.formatOptions = opt
                if let date = formatter.date(from: str) { return date }
            }
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Cannot parse date: \(str)"
            )
        }
        return decoder
    }()
}
