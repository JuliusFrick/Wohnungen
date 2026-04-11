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
                if viewModel.routeCoordinates.count >= 2 {
                    MapPolyline(coordinates: viewModel.routeCoordinates)
                        .stroke(.red.opacity(0.8), lineWidth: 3)
                }

                // Estimated train position (interpolated from schedule)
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

                // Stop markers colored by delay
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

            // Top overlay
            VStack(spacing: 8) {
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

                    // balance
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .opacity(0)
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)

                // Progress bar
                VStack(spacing: 4) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color(.systemFill))
                                .frame(height: 4)
                            Capsule()
                                .fill(Color.red)
                                .frame(width: geo.size.width * viewModel.progressFraction, height: 4)
                        }
                    }
                    .frame(height: 4)
                    .padding(.horizontal, 16)

                    HStack {
                        Text(viewModel.trip.origin?.name ?? "")
                            .font(.system(.caption2, design: .rounded))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                        Spacer()
                        Text(viewModel.trip.destination?.name ?? "")
                            .font(.system(.caption2, design: .rounded))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.top, 4)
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
