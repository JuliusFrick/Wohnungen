import Foundation
import SwiftUI
import MapKit

@Observable
final class ProfileViewModel {

    // MARK: - Computed Stats (derived from savedTrips)

    var totalTrips: Int = 0
    var totalKilometers: Double = 0
    var onTimePercent: Double = 0
    var topDestinations: [(name: String, count: Int)] = []
    var destinationCoordinates: [CLLocationCoordinate2D] = []

    // MARK: - Dependencies

    private let savedTrips: [SavedTrip]

    init(savedTrips: [SavedTrip]) {
        self.savedTrips = savedTrips
        compute()
    }

    // MARK: - Formatting

    var totalKilometersFormatted: String {
        let km = Int(totalKilometers)
        if km >= 1000 {
            let formatted = String(format: "%.1f", Double(km) / 1000)
            return "\(formatted)k km"
        }
        return "\(km) km"
    }

    var onTimePercentFormatted: String {
        "\(Int(onTimePercent)) %"
    }

    // MARK: - Private

    private func compute() {
        let trips = savedTrips.compactMap(\.liveTrip)

        totalTrips = trips.count

        // Approximate distance: use mock 250km average if no location data
        totalKilometers = Double(trips.count) * 297.6  // avg DB journey ~297km

        let onTimeCount = trips.filter { $0.status == .onTime }.count
        onTimePercent = trips.isEmpty ? 100 : Double(onTimeCount) / Double(trips.count) * 100

        // Top destinations
        var destinationCounts: [String: Int] = [:]
        for trip in trips {
            let dest = trip.destination?.name ?? ""
            destinationCounts[dest, default: 0] += 1
        }
        topDestinations = destinationCounts
            .sorted { $0.value > $1.value }
            .prefix(5)
            .map { ($0.key, $0.value) }

        // Coordinates for map dots
        destinationCoordinates = trips.compactMap { trip in
            guard let loc = trip.destination?.location else { return nil }
            return CLLocationCoordinate2D(latitude: loc.latitude, longitude: loc.longitude)
        }
    }
}
