import SwiftUI

struct JourneySearchView: View {
    @Environment(DashboardViewModel.self) private var dashboardVM
    @State private var viewModel = JourneySearchViewModel()
    @State private var selectedJourney: Journey?

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                routeInputCard
                suggestionsCard
                contentArea
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .navigationDestination(item: $selectedJourney) { journey in
            JourneyDetailView(journey: journey, onSave: {
                dashboardVM.addJourney(journey)
            })
        }
        .animation(.spring(response: 0.3), value: viewModel.stopSuggestions.map(\.id))
        .animation(.spring(response: 0.3), value: viewModel.journeys.map(\.id))
    }

    // MARK: - Route Input Card

    private var routeInputCard: some View {
        DarkCard {
            HStack(alignment: .center, spacing: 12) {
                // Vertical line connecting the two fields
                VStack(spacing: 0) {
                    Circle()
                        .fill(.green)
                        .frame(width: 8, height: 8)
                    Rectangle()
                        .fill(Color(.separator))
                        .frame(width: 1.5, height: 28)
                    Circle()
                        .fill(.red)
                        .frame(width: 8, height: 8)
                }

                // From / To fields
                VStack(spacing: 0) {
                    TextField("Von (z.B. Hamburg Hbf)", text: $viewModel.fromQuery)
                        .font(.system(.body, design: .rounded))
                        .autocorrectionDisabled()
                        .onChange(of: viewModel.fromQuery) { _, q in
                            viewModel.onFromQueryChanged(q)
                        }
                        .onTapGesture { viewModel.activeField = .from }

                    Divider().padding(.vertical, 8)

                    TextField("Nach (z.B. München Hbf)", text: $viewModel.toQuery)
                        .font(.system(.body, design: .rounded))
                        .autocorrectionDisabled()
                        .onChange(of: viewModel.toQuery) { _, q in
                            viewModel.onToQueryChanged(q)
                        }
                        .onTapGesture { viewModel.activeField = .to }
                }

                // Swap button
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        viewModel.swapStops()
                    }
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                        .font(.system(.body, weight: .semibold))
                        .foregroundStyle(.red)
                        .padding(8)
                        .background(Color(.tertiarySystemGroupedBackground), in: Circle())
                }
                .disabled(viewModel.fromQuery.isEmpty && viewModel.toQuery.isEmpty)
            }

            // Search button (shown when both stops are selected)
            if viewModel.fromStop != nil && viewModel.toStop != nil {
                Button {
                    Task { await viewModel.searchJourneys() }
                } label: {
                    Label("Verbindungen suchen", systemImage: "magnifyingglass")
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(.red, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .foregroundStyle(.white)
                }
                .padding(.top, 8)
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Stop Suggestions

    @ViewBuilder
    private var suggestionsCard: some View {
        if !viewModel.stopSuggestions.isEmpty {
            DarkCard(padding: 0) {
                VStack(spacing: 0) {
                    ForEach(Array(viewModel.stopSuggestions.enumerated()), id: \.element.id) { idx, stop in
                        Button {
                            withAnimation(.spring(response: 0.3)) {
                                if viewModel.activeField == .from {
                                    viewModel.selectFromStop(stop)
                                } else {
                                    viewModel.selectToStop(stop)
                                }
                            }
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "building.columns")
                                    .foregroundStyle(.red)
                                    .frame(width: 20)
                                Text(stop.name)
                                    .font(.system(.body, design: .rounded))
                                    .foregroundStyle(.primary)
                                Spacer()
                                Image(systemName: "arrow.right")
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                        }
                        .buttonStyle(.plain)

                        if idx < viewModel.stopSuggestions.count - 1 {
                            Divider().padding(.leading, 48)
                        }
                    }
                }
            }
        } else if viewModel.isSearchingStops {
            HStack {
                Spacer()
                ProgressView()
                    .padding(.vertical, 8)
                Spacer()
            }
        }
    }

    // MARK: - Content Area (results / states)

    @ViewBuilder
    private var contentArea: some View {
        if viewModel.isSearchingJourneys {
            VStack(spacing: 12) {
                ProgressView()
                Text("Suche Verbindungen…")
                    .font(.system(.callout, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 40)

        } else if let error = viewModel.errorMessage, viewModel.journeys.isEmpty {
            ContentUnavailableView(
                error,
                systemImage: "tram",
                description: Text("Versuche andere Bahnhöfe oder eine andere Zeit.")
            )
            .padding(.top, 20)

        } else if viewModel.journeys.isEmpty && viewModel.fromStop == nil {
            emptyPrompt

        } else {
            LazyVStack(spacing: 10) {
                ForEach(viewModel.journeys) { journey in
                    JourneyResultRowView(journey: journey)
                        .contentShape(Rectangle())
                        .onTapGesture { selectedJourney = journey }
                        .swipeActions(edge: .leading, allowsFullSwipe: true) {
                            Button {
                                dashboardVM.addJourney(journey)
                            } label: {
                                Label("Speichern", systemImage: "plus.circle.fill")
                            }
                            .tint(.green)
                        }
                }
            }
            .animation(.spring(), value: viewModel.journeys.map(\.id))
        }
    }

    // MARK: - Empty Prompt

    private var emptyPrompt: some View {
        VStack(spacing: 16) {
            Image(systemName: "arrow.triangle.swap")
                .font(.system(size: 52))
                .foregroundStyle(.red.opacity(0.6))
            VStack(spacing: 6) {
                Text("Verbindung suchen")
                    .font(.system(.title3, design: .rounded, weight: .bold))
                Text("Gib Start- und Zielbahnhof ein,\num Verbindungen zu finden.")
                    .font(.system(.callout, design: .rounded))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.top, 40)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Journey Result Row

struct JourneyResultRowView: View {
    let journey: Journey

    var body: some View {
        DarkCard(padding: 14) {
            VStack(alignment: .leading, spacing: 10) {
                // Header: time + duration
                HStack(alignment: .firstTextBaseline) {
                    if let dep = journey.plannedDeparture, let arr = journey.plannedArrival {
                        Text("\(DateFormatters.time(dep)) → \(DateFormatters.time(arr))")
                            .font(.system(.title3, design: .rounded, weight: .heavy))
                    }
                    Spacer()
                    Text(journey.formattedDuration)
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                        .foregroundStyle(.secondary)
                }

                // Legs as pills
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(Array(journey.transitLegs.enumerated()), id: \.offset) { idx, leg in
                            if let line = leg.line {
                                LineBadge(line: line)
                            }
                            if idx < journey.transitLegs.count - 1 {
                                Image(systemName: "arrow.right")
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                    }
                }

                // Footer: transfers + delay indicator
                HStack(spacing: 12) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.turn.down.right")
                            .font(.caption)
                        Text("\(journey.transfers) Umstieg\(journey.transfers != 1 ? "e" : "")")
                            .font(.system(.caption, design: .rounded))
                    }
                    .foregroundStyle(.secondary)

                    if journey.isDelayed {
                        HStack(spacing: 4) {
                            Image(systemName: "clock.badge.exclamationmark.fill")
                                .font(.caption)
                            Text("Verspätung")
                                .font(.system(.caption, design: .rounded, weight: .semibold))
                        }
                        .foregroundStyle(.orange)
                    } else {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.caption)
                            Text("Pünktlich")
                                .font(.system(.caption, design: .rounded))
                        }
                        .foregroundStyle(.green)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
        }
    }
}

// MARK: - Journey Detail View

struct JourneyDetailView: View {
    let journey: Journey
    let onSave: () -> Void
    var alreadySaved: Bool = false
    @State private var saved = false

    private var isSaved: Bool { saved || alreadySaved }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                // Summary card
                DarkCard {
                    VStack(spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("VERBINDUNG")
                                    .font(.system(.caption, design: .rounded, weight: .semibold))
                                    .foregroundStyle(.secondary)
                                Text("\(journey.origin?.name ?? "") → \(journey.destination?.name ?? "")")
                                    .font(.system(.body, design: .rounded, weight: .bold))
                            }
                            Spacer()
                        }

                        Divider()

                        HStack(spacing: 0) {
                            if let dep = journey.plannedDeparture {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Abfahrt")
                                        .font(.system(.caption, design: .rounded))
                                        .foregroundStyle(.secondary)
                                    Text(DateFormatters.time(dep))
                                        .font(.system(.title, design: .rounded, weight: .heavy))
                                }
                            }
                            Spacer()
                            VStack(spacing: 2) {
                                Text(journey.formattedDuration)
                                    .font(.system(.caption, design: .rounded, weight: .semibold))
                                    .foregroundStyle(.secondary)
                                Image(systemName: "arrow.right")
                                    .foregroundStyle(.secondary)
                                Text("\(journey.transfers) Umstieg\(journey.transfers != 1 ? "e" : "")")
                                    .font(.system(.caption, design: .rounded))
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if let arr = journey.plannedArrival {
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("Ankunft")
                                        .font(.system(.caption, design: .rounded))
                                        .foregroundStyle(.secondary)
                                    Text(DateFormatters.time(arr))
                                        .font(.system(.title, design: .rounded, weight: .heavy))
                                }
                            }
                        }
                    }
                }

                // Each leg
                ForEach(Array(journey.legs.enumerated()), id: \.offset) { idx, leg in
                    if leg.walking ?? false {
                        walkingLegCard(leg: leg)
                    } else {
                        transitLegCard(leg: leg, index: transitIndex(for: idx))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .navigationTitle("Verbindung")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    onSave()
                    saved = true
                    HapticManager.impact(.medium)
                } label: {
                    Label(
                        isSaved ? "Gespeichert" : "Speichern",
                        systemImage: isSaved ? "checkmark.circle.fill" : "plus.circle"
                    )
                    .font(.system(.body, design: .rounded, weight: .semibold))
                }
                .tint(isSaved ? .green : .red)
                .disabled(isSaved)
            }
        }
    }

    // MARK: - Leg Cards

    private func transitLegCard(leg: Leg, index: Int) -> some View {
        DarkCard {
            VStack(alignment: .leading, spacing: 10) {
                // Line badge + direction
                HStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(leg.isDelayed ? Color.orange : Color.blue)
                            .frame(width: 28, height: 28)
                        Text("\(index)")
                            .font(.system(.subheadline, design: .rounded, weight: .heavy))
                            .foregroundStyle(.white)
                    }
                    if let line = leg.line {
                        LineBadge(line: line)
                    }
                    Text("Richtung \(leg.destination.name)")
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .lineLimit(1)
                    Spacer()
                }

                Divider()

                // Departure stop
                legStopRow(
                    name: leg.origin.name,
                    time: leg.plannedDeparture ?? leg.departure,
                    delay: leg.effectiveDepartureDelay,
                    platform: leg.departurePlatform ?? leg.plannedDeparturePlatform,
                    platformChanged: leg.hasDeparturePlatformChange,
                    isDeparture: true
                )

                // Stopovers (collapsed)
                if let stops = leg.stopovers, stops.count > 2 {
                    HStack(spacing: 6) {
                        Rectangle()
                            .fill(Color(.separator))
                            .frame(width: 2, height: 20)
                            .padding(.leading, 5)
                        Text("\(stops.count - 2) Zwischenstops")
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.leading, 6)
                }

                // Arrival stop
                legStopRow(
                    name: leg.destination.name,
                    time: leg.plannedArrival ?? leg.arrival,
                    delay: leg.effectiveArrivalDelay,
                    platform: leg.arrivalPlatform ?? leg.plannedArrivalPlatform,
                    platformChanged: false,
                    isDeparture: false
                )
            }
        }
    }

    private func walkingLegCard(leg: Leg) -> some View {
        DarkCard(padding: 12) {
            HStack(spacing: 10) {
                Image(systemName: "figure.walk")
                    .foregroundStyle(.secondary)
                    .frame(width: 20)
                Text("Fußweg: \(leg.origin.name) → \(leg.destination.name)")
                    .font(.system(.callout, design: .rounded))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                Spacer()
                if let dep = leg.plannedDeparture, let arr = leg.plannedArrival {
                    Text("\(Int(arr.timeIntervalSince(dep) / 60)) Min")
                        .font(.system(.caption, design: .rounded, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    @ViewBuilder
    private func legStopRow(
        name: String,
        time: Date?,
        delay: Int,
        platform: String?,
        platformChanged: Bool,
        isDeparture: Bool
    ) -> some View {
        HStack(spacing: 10) {
            Circle()
                .fill(isDeparture ? Color.green : Color.red)
                .frame(width: 8, height: 8)
                .padding(.leading, 2)

            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.system(.body, design: .rounded, weight: .medium))
                    .lineLimit(1)
                if let platform {
                    Text("Gleis \(platform)")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(platformChanged ? .orange : .secondary)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                if let t = time {
                    Text(DateFormatters.time(t))
                        .font(.system(.body, design: .rounded, weight: .bold))
                }
                if delay > 0 {
                    Text("+\(delay / 60) Min")
                        .font(.system(.caption, design: .rounded, weight: .bold))
                        .foregroundStyle(.orange)
                }
            }
        }
    }

    private func transitIndex(for legIndex: Int) -> Int {
        journey.legs.prefix(legIndex + 1).filter { !($0.walking ?? false) }.count
    }
}
