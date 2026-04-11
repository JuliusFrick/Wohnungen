import SwiftUI

struct SearchView: View {
    @Environment(DashboardViewModel.self) private var dashboardVM
    @Environment(AppState.self) private var appState
    @State private var viewModel = SearchViewModel()
    @State private var selectedTrip: Trip?

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        // Recent searches section
                        if !appState.recentSearches.isEmpty && viewModel.query.isEmpty {
                            recentSearchesSection
                        }

                        // Results
                        if viewModel.isSearching {
                            HStack {
                                Spacer()
                                ProgressView("Suche läuft…")
                                    .padding(.top, 40)
                                Spacer()
                            }
                        } else if let error = viewModel.errorMessage, viewModel.results.isEmpty {
                            ContentUnavailableView(
                                error,
                                systemImage: "train.side.front.car",
                                description: Text("Versuche es mit einer anderen Zugnummer.")
                            )
                            .padding(.top, 20)
                        } else {
                            resultsSection
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
            }
            .navigationTitle("NEUE FAHRT HINZUFÜGEN")
            .navigationBarTitleDisplayMode(.large)
            .searchable(
                text: $viewModel.query,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Zugnummer oder Ziel (z.B. ICE 123)"
            )
            .onChange(of: viewModel.query) { _, newVal in
                viewModel.onQueryChanged(newVal)
            }
            .navigationDestination(item: $selectedTrip) { trip in
                TripDetailView(viewModel: TripDetailViewModel(trip: trip))
            }
        }
    }

    // MARK: - Recent Searches

    private var recentSearchesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("KÜRZLICHE SUCHEN:")
                .font(.system(.caption, design: .rounded, weight: .semibold))
                .foregroundStyle(.secondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(appState.recentSearches, id: \.self) { query in
                        Button {
                            viewModel.onQueryChanged(query)
                        } label: {
                            Text(query)
                                .font(.system(.subheadline, design: .rounded, weight: .medium))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(.ultraThinMaterial, in: Capsule())
                                .foregroundStyle(.primary)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - Results

    private var resultsSection: some View {
        LazyVStack(spacing: 10) {
            ForEach(viewModel.results) { trip in
                SearchResultRowView(trip: trip)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedTrip = trip
                        appState.addRecentSearch(trip.lineName)
                    }
                    .swipeActions(edge: .leading, allowsFullSwipe: true) {
                        Button {
                            dashboardVM.addTrip(trip)
                            appState.addRecentSearch(trip.lineName)
                        } label: {
                            Label("Hinzufügen", systemImage: "plus.circle.fill")
                        }
                        .tint(.green)
                    }
            }
        }
        .animation(.spring(), value: viewModel.results.map(\.id))
    }
}
