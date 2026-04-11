import Foundation
import MapKit

@Observable
final class LiveMapViewModel {

    // MARK: - State

    var trip: Trip
    var formation: WagonFormation?
    var currentCoordinate: CLLocationCoordinate2D
    var speedKmh: Int = 0
    var temperatureCelsius: Int = 0   // mocked; replace with WeatherKit in v2
    var isLoadingFormation = false

    private var animationTask: Task<Void, Never>?
    private let wagonService = WagonService()

    init(trip: Trip) {
        self.trip = trip
        // Start at origin
        let originLoc = trip.origin?.location
        self.currentCoordinate = CLLocationCoordinate2D(
            latitude:  originLoc?.latitude  ?? 52.5200,
            longitude: originLoc?.longitude ?? 13.4050
        )
        self.speedKmh = 0
        self.temperatureCelsius = 16  // mock weather
    }

    // MARK: - Lifecycle

    func onAppear() {
        startPositionAnimation()
        Task { await loadFormation() }
    }

    func onDisappear() {
        animationTask?.cancel()
    }

    // MARK: - Region

    var mapRegion: MKCoordinateRegion {
        MKCoordinateRegion(
            center: currentCoordinate,
            span: MKCoordinateSpan(latitudeDelta: 2.5, longitudeDelta: 2.5)
        )
    }

    /// Polyline coordinates for route overlay (origin → stopovers → destination)
    var routeCoordinates: [CLLocationCoordinate2D] {
        var coords: [CLLocationCoordinate2D] = []
        if let loc = trip.origin?.location {
            coords.append(CLLocationCoordinate2D(latitude: loc.latitude, longitude: loc.longitude))
        }
        trip.stopovers?.forEach { s in
            if let loc = s.stop.location {
                coords.append(CLLocationCoordinate2D(latitude: loc.latitude, longitude: loc.longitude))
            }
        }
        if let loc = trip.destination?.location {
            coords.append(CLLocationCoordinate2D(latitude: loc.latitude, longitude: loc.longitude))
        }
        return coords
    }

    // MARK: - Private

    private func loadFormation() async {
        isLoadingFormation = true
        formation = await wagonService.fetchFormation(trainName: trip.lineName)
        isLoadingFormation = false
    }

    /// Interpolates train position along the route over time (mock — no real position API)
    private func startPositionAnimation() {
        animationTask?.cancel()
        animationTask = Task { @MainActor in
            guard let dep = trip.plannedDeparture,
                  let arr = trip.plannedArrival else { return }

            while !Task.isCancelled {
                let fraction = DelayCalculator.progressFraction(
                    departure: dep, arrival: arr, now: Date()
                )
                let coords = routeCoordinates
                if coords.count >= 2 {
                    let idx = min(Int(fraction * Double(coords.count - 1)), coords.count - 2)
                    let localFraction = fraction * Double(coords.count - 1) - Double(idx)
                    let c1 = coords[idx], c2 = coords[idx + 1]
                    currentCoordinate = CLLocationCoordinate2D(
                        latitude:  c1.latitude  + (c2.latitude  - c1.latitude)  * localFraction,
                        longitude: c1.longitude + (c2.longitude - c1.longitude) * localFraction
                    )
                }

                // Mock speed: 0 at stops, 245 km/h between
                speedKmh = fraction > 0 && fraction < 1 ? 245 : 0

                try? await Task.sleep(nanoseconds: 10_000_000_000) // update every 10s
            }
        }
    }
}
