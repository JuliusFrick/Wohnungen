import SwiftUI
import MapKit

struct LiveMapView: View {
    @State var viewModel: LiveMapViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showWagonSheet = true

    var body: some View {
        ZStack(alignment: .top) {
            // Full-screen map
            Map(initialPosition: .region(viewModel.mapRegion)) {
                // Route polyline via MapPolyline
                if viewModel.routeCoordinates.count >= 2 {
                    MapPolyline(coordinates: viewModel.routeCoordinates)
                        .stroke(.red.opacity(0.8), lineWidth: 3)
                }

                // Current train position
                Annotation(viewModel.trip.lineName, coordinate: viewModel.currentCoordinate) {
                    ZStack {
                        Circle()
                            .fill(.red)
                            .frame(width: 36, height: 36)
                        Image(systemName: "tram.fill")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    .shadow(radius: 4)
                }

                // Stop markers
                ForEach(viewModel.trip.stopovers ?? [], id: \.id) { stop in
                    if let loc = stop.stop.location {
                        Annotation(stop.stop.name, coordinate: CLLocationCoordinate2D(
                            latitude: loc.latitude, longitude: loc.longitude
                        )) {
                            Circle()
                                .fill(DelayCalculator.delayColor(seconds: stop.maxDelay))
                                .frame(width: 10, height: 10)
                                .overlay(Circle().strokeBorder(.white, lineWidth: 1.5))
                        }
                    }
                }
            }
            .mapStyle(.standard(elevation: .flat))
            .ignoresSafeArea()

            // Top overlay: title + speed/weather chips
            VStack(spacing: 0) {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                            .background(Circle().fill(.ultraThinMaterial))
                    }

                    Spacer()

                    Text("LIVE-KARTE \(viewModel.trip.lineName)")
                        .font(.system(.headline, design: .rounded, weight: .bold))

                    Spacer()

                    // Invisible balance
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .opacity(0)
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)

                HStack(spacing: 10) {
                    // Weather chip
                    HStack(spacing: 4) {
                        Image(systemName: "cloud.fill")
                            .font(.caption)
                        Text("\(viewModel.temperatureCelsius)°C")
                            .font(.system(.callout, design: .rounded, weight: .semibold))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(.ultraThinMaterial, in: Capsule())

                    // Speed chip
                    HStack(spacing: 4) {
                        Image(systemName: "speedometer")
                            .font(.caption)
                        Text("\(viewModel.speedKmh) km/h")
                            .font(.system(.callout, design: .rounded, weight: .semibold))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(.ultraThinMaterial, in: Capsule())
                }
                .padding(.top, 8)
            }
        }
        .sheet(isPresented: $showWagonSheet) {
            WagonFormationView(
                formation: viewModel.formation,
                isLoading: viewModel.isLoadingFormation
            )
            .presentationDetents([.height(250), .medium])
            .presentationDragIndicator(.visible)
            .presentationBackgroundInteraction(.enabled)
        }
        .onAppear  { viewModel.onAppear() }
        .onDisappear { viewModel.onDisappear() }
    }
}
