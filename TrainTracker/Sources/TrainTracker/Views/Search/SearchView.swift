import SwiftUI

struct SearchView: View {
    @Environment(DashboardViewModel.self) private var dashboardVM
    @Environment(AppState.self) private var appState
    @State private var trainViewModel = SearchViewModel()
    @State private var selectedTrip: Trip?
    @State private var searchMode: SearchMode = .train

    enum SearchMode: String, CaseIterable {
        case train = "Zug"
        case journey = "Verbindung"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()

                VStack(spacing: 0) {
                    // Mode picker
                    modePicker

                    if searchMode == .train {
                        trainSearchContent
                    } else {
                        JourneySearchView()
                    }
                }
            }
            .navigationTitle(searchMode == .train ? "NEUE FAHRT" : "VERBINDUNGEN")
            .navigationBarTitleDisplayMode(.large)
            .searchable(
                text: $trainViewModel.query,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Zugnummer (z.B. ICE 123)"
            )
            .onChange(of: trainViewModel.query) { _, newVal in
                if searchMode == .train {
                    trainViewModel.onQueryChanged(newVal)
                }
            }
            .onChange(of: searchMode) { _, _ in
                trainViewModel.clearSearch()
            }
            .navigationDestination(item: $selectedTrip) { trip in
                TripDetailView(viewModel: TripDetailViewModel(trip: trip))
            }
        }
    }

    // MARK: - Mode Picker

    private var modePicker: some View {
        Picker("Suchmodus", selection: $searchMode) {
            ForEach(SearchMode.allCases, id: \.self) { mode in
                Text(mode.rawValue).tag(mode)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    // MARK: - Train Search Content

    private var trainSearchContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Recent searches
                if !appState.recentSearches.isEmpty && trainViewModel.query.isEmpty {
                    recentSearchesSection
                }

                // Results / states
                if trainViewModel.isSearching {
                    HStack {
                        Spacer()
                        ProgressView("Suche läuft…")
                            .padding(.top, 40)
                        Spacer()
                    }
                } else if let error = trainViewModel.errorMessage, trainViewModel.results.isEmpty {
                    ContentUnavailableView(
                        error,
                        systemImage: "train.side.front.car",
                        description: Text("Versuche es mit einer anderen Zugnummer.")
                    )
                    .padding(.top, 20)
                } else {
                    trainResultsSection
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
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
                            trainViewModel.onQueryChanged(query)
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

    // MARK: - Train Results

    private var trainResultsSection: some View {
        LazyVStack(spacing: 10) {
            ForEach(trainViewModel.results) { trip in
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
        .animation(.spring(), value: trainViewModel.results.map(\.id))
    }
}
