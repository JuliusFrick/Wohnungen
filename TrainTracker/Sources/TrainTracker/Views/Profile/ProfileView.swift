import SwiftUI
import MapKit

struct ProfileView: View {
    @Environment(DashboardViewModel.self) private var dashboardVM
    @State private var viewModel: ProfileViewModel?

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()
                ScrollView {
                    if let vm = viewModel {
                        VStack(spacing: 14) {
                            statsGrid(vm: vm)
                            punctualityCard(vm: vm)
                            topDestinationsCard(vm: vm)
                            routeMapCard(vm: vm)
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                        .padding(.bottom, 24)
                    }
                }
            }
            .navigationTitle("PROFIL")
            .navigationBarTitleDisplayMode(.large)
        }
        .onAppear {
            viewModel = ProfileViewModel(savedTrips: dashboardVM.savedTrips)
        }
        .onChange(of: dashboardVM.savedTrips.count) { _, _ in
            viewModel = ProfileViewModel(savedTrips: dashboardVM.savedTrips)
        }
    }

    // MARK: - Stats Grid

    private func statsGrid(vm: ProfileViewModel) -> some View {
        HStack(spacing: 12) {
            statCell(title: "FAHRTEN", value: "\(vm.totalTrips)")
            statCell(title: "KILOMETER", value: vm.totalKilometersFormatted)
        }
    }

    private func statCell(title: String, value: String) -> some View {
        DarkCard {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(.caption, design: .rounded, weight: .semibold))
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.system(size: 38, weight: .heavy, design: .rounded))
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - Punctuality Card

    private func punctualityCard(vm: ProfileViewModel) -> some View {
        DarkCard {
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("PÜNKTLICHKEIT")
                        .font(.system(.caption, design: .rounded, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Text(vm.onTimePercentFormatted)
                        .font(.system(size: 38, weight: .heavy, design: .rounded))
                        .foregroundStyle(.primary)
                    Text("Pünktlich")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(.secondary)
                    HStack(spacing: 3) {
                        Image(systemName: "arrow.up")
                            .font(.caption2)
                        Text("+2% vs last month")
                            .font(.system(.caption2, design: .rounded))
                    }
                    .foregroundStyle(.green)
                }

                Spacer()

                PunctualityGauge(percent: vm.onTimePercent)
                    .frame(width: 110, height: 110)
            }
        }
    }

    // MARK: - Top Destinations

    private func topDestinationsCard(vm: ProfileViewModel) -> some View {
        DarkCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("MEISTBESUCHTE ZIELE")
                    .font(.system(.caption, design: .rounded, weight: .semibold))
                    .foregroundStyle(.secondary)

                if vm.topDestinations.isEmpty {
                    Text("Noch keine Fahrten gespeichert.")
                        .font(.system(.body, design: .rounded))
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 4)
                } else {
                    ForEach(Array(vm.topDestinations.enumerated()), id: \.offset) { idx, dest in
                        HStack {
                            Image(systemName: destinationIcon(for: idx))
                                .foregroundStyle(destinationColor(for: idx))
                                .frame(width: 20)
                            Text(dest.name)
                                .font(.system(.body, design: .rounded, weight: .medium))
                            Spacer()
                            Text("\(dest.count)x")
                                .font(.system(.body, design: .rounded, weight: .bold))
                                .foregroundStyle(.secondary)
                        }

                        if idx < vm.topDestinations.count - 1 {
                            Divider()
                        }
                    }
                }
            }
        }
    }

    // MARK: - Route Map

    private func routeMapCard(vm: ProfileViewModel) -> some View {
        DarkCard(padding: 12) {
            VStack(alignment: .leading, spacing: 8) {
                Text("REISEKARTE")
                    .font(.system(.caption, design: .rounded, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 4)

                Map(initialPosition: .region(MKCoordinateRegion(
                    center: CLLocationCoordinate2D(latitude: 51.1657, longitude: 10.4515),
                    span: MKCoordinateSpan(latitudeDelta: 8, longitudeDelta: 8)
                ))) {
                    ForEach(Array(vm.destinationCoordinates.enumerated()), id: \.offset) { _, coord in
                        Annotation("", coordinate: coord) {
                            Circle()
                                .fill(.red)
                                .frame(width: 8, height: 8)
                                .overlay(Circle().strokeBorder(.white, lineWidth: 1.5))
                        }
                    }
                }
                .mapStyle(.standard(elevation: .flat))
                .disabled(true)
                .allowsHitTesting(false)
                .frame(height: 180)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    // MARK: - Helpers

    private func destinationIcon(for rank: Int) -> String {
        switch rank {
        case 0: return "building.2.fill"
        case 1: return "building.2"
        default: return "tram"
        }
    }

    private func destinationColor(for rank: Int) -> Color {
        switch rank {
        case 0: return .yellow
        case 1: return Color(.systemGray2)
        default: return .orange.opacity(0.7)
        }
    }
}
