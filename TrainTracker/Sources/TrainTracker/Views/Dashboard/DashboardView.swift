import SwiftUI

struct DashboardView: View {
    @Environment(DashboardViewModel.self) private var viewModel
    @Environment(AppState.self) private var appState
    @State private var selectedTrip: SavedTrip?

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()

                if viewModel.savedTrips.isEmpty {
                    emptyState
                } else {
                    tripList
                }
            }
            .navigationTitle("MEINE FAHRTEN")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if viewModel.isRefreshing {
                        ProgressView().tint(.red)
                    } else {
                        Button {
                            Task { await viewModel.refresh() }
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .fontWeight(.semibold)
                        }
                        .tint(.red)
                    }
                }
            }
            .refreshable {
                await viewModel.refresh()
            }
            .navigationDestination(item: $selectedTrip) { saved in
                tripDetailDestination(for: saved)
            }
        }
    }

    // MARK: - Trip List

    private var tripList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.savedTrips) { saved in
                    TripCardView(
                        saved: saved,
                        onDelete: {
                            withAnimation(.spring()) {
                                viewModel.removeTrip(id: saved.id)
                            }
                        },
                        onTap: { selectedTrip = saved }
                    )
                    .transition(.asymmetric(
                        insertion: .push(from: .bottom).combined(with: .opacity),
                        removal: .push(from: .top).combined(with: .opacity)
                    ))
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
    }

    // MARK: - Navigation Destination

    @ViewBuilder
    private func tripDetailDestination(for saved: SavedTrip) -> some View {
        if saved.isJourney, let journey = saved.liveJourney {
            JourneyDetailView(journey: journey, onSave: {}, alreadySaved: true)
        } else if let trip = saved.liveTrip {
            TripDetailView(viewModel: TripDetailViewModel(trip: trip))
        } else {
            // Auto-fetch trip data if not yet loaded
            AutoFetchTripDetailView(tripId: saved.id, lineName: saved.lineName)
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "train.side.front.car")
                .font(.system(size: 64))
                .foregroundStyle(.red.opacity(0.7))

            VStack(spacing: 6) {
                Text("Keine Fahrten")
                    .font(.system(.title2, design: .rounded, weight: .bold))
                Text("Suche nach einem Zug und füge ihn\nzu deinen Fahrten hinzu.")
                    .font(.system(.body, design: .rounded))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Button {
                appState.selectedTab = .suche
            } label: {
                Label("Zug suchen", systemImage: "magnifyingglass")
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .padding(.horizontal, 28)
                    .padding(.vertical, 13)
                    .background(.red, in: Capsule())
                    .foregroundStyle(.white)
            }
        }
        .padding()
    }
}
