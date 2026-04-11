import Foundation
import MapKit

@Observable
final class LiveMapViewModel {

    // MARK: - State

    var trip: Trip
    var formation: WagonFormation?
    var currentCoordinate: CLLocationCoordinate2D
    var isLoadingFormation = false

    private var animationTask: Task<Void, Never>?
    private let wagonService = WagonService()

    init(trip: Trip) {
        self.trip = trip
        let originLoc = trip.origin?.location
        self.currentCoordinate = CLLocationCoordinate2D(
            latitude:  originLoc?.latitude  ?? 52.5200,
            longitude: originLoc?.longitude ?? 13.4050
        )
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

    /// Polyline coordinates: origin → stopovers → destination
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

    /// Progress fraction 0…1 along the route
    var progressFraction: Double {
        guard let dep = trip.plannedDeparture, let arr = trip.plannedArrival else { return 0 }
        return DelayCalculator.progressFraction(departure: dep, arrival: arr, now: Date())
    }

    // MARK: - Private

    private func loadFormation() async {
        isLoadingFormation = true
        formation = await wagonService.fetchFormation(trip: trip)
        isLoadingFormation = false
    }

    /// Interpolates train position along known stop coordinates over time.
    /// This is an estimate — no real-time position API is available without DB auth.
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
                try? await Task.sleep(nanoseconds: 10_000_000_000)
            }
        }
    }
}
