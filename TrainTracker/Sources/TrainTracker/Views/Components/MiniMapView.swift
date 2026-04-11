import SwiftUI
import MapKit

/// Compact non-interactive map used in TripCards for delayed trains.
struct MiniMapView: View {
    let origin: Stop?
    let destination: Stop?
    var height: CGFloat = 100

    private var region: MKCoordinateRegion {
        guard let o = origin?.location, let d = destination?.location else {
            return MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 51.1657, longitude: 10.4515),
                span: MKCoordinateSpan(latitudeDelta: 6, longitudeDelta: 6)
            )
        }
        let centerLat  = (o.latitude  + d.latitude)  / 2
        let centerLon  = (o.longitude + d.longitude) / 2
        let spanLat    = abs(o.latitude  - d.latitude)  * 1.6
        let spanLon    = abs(o.longitude - d.longitude) * 1.6
        return MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: centerLat, longitude: centerLon),
            span: MKCoordinateSpan(
                latitudeDelta: max(spanLat, 0.5),
                longitudeDelta: max(spanLon, 0.5)
            )
        )
    }

    var body: some View {
        Map(initialPosition: .region(region)) {
            if let o = origin?.location {
                Annotation(origin?.name ?? "", coordinate: CLLocationCoordinate2D(
                    latitude: o.latitude, longitude: o.longitude)) {
                    Circle().fill(.green).frame(width: 8, height: 8)
                }
            }
            if let d = destination?.location {
                Annotation(destination?.name ?? "", coordinate: CLLocationCoordinate2D(
                    latitude: d.latitude, longitude: d.longitude)) {
                    Circle().fill(.red).frame(width: 8, height: 8)
                }
            }
        }
        .mapStyle(.standard(elevation: .flat))
        .disabled(true)
        .allowsHitTesting(false)
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Color.white.opacity(0.08), lineWidth: 0.5)
        )
    }
}
