import SwiftUI

struct StationBoardView: View {
    @State private var viewModel = StationBoardViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()

                VStack(spacing: 0) {
                    if let selected = viewModel.selectedStop {
                        departureBoardContent(for: selected)
                    } else {
                        stationSearchContent
                    }
                }
            }
            .navigationTitle(viewModel.selectedStop == nil ? "BAHNHÖFE" : "")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                if viewModel.selectedStop != nil {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            viewModel.resetToSearch()
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left")
                                Text("Bahnhöfe")
                            }
                            .font(.system(.body, design: .rounded))
                        }
                        .tint(.red)
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { Task { await viewModel.refresh() } } label: {
                            if viewModel.isLoadingBoard {
                                ProgressView().tint(.red)
                            } else {
                                Image(systemName: "arrow.clockwise")
                            }
                        }
                        .tint(.red)
                    }
                }
            }
            .searchable(
                text: $viewModel.stationQuery,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Bahnhof suchen…"
            )
            .onChange(of: viewModel.stationQuery) { _, q in
                viewModel.onStationQueryChanged(q)
            }
            .onDisappear { viewModel.onDisappear() }
        }
    }

    // MARK: - Station Search

    private var stationSearchContent: some View {
        Group {
            if viewModel.isSearchingStop {
                ProgressView("Suche…").padding(.top, 40)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if !viewModel.stopResults.isEmpty {
                List(viewModel.stopResults) { stop in
                    Button {
                        Task { await viewModel.selectStop(stop) }
                    } label: {
                        HStack {
                            Image(systemName: "building.columns")
                                .foregroundStyle(.red)
                                .frame(width: 24)
                            Text(stop.name)
                                .font(.system(.body, design: .rounded, weight: .medium))
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .buttonStyle(.plain)
                }
                .listStyle(.insetGrouped)
            } else if viewModel.stationQuery.isEmpty {
                emptySearchPrompt
            } else {
                ContentUnavailableView(
                    "Kein Bahnhof gefunden",
                    systemImage: "building.columns",
                    description: Text("Versuche einen anderen Namen.")
                )
            }
        }
    }

    private var emptySearchPrompt: some View {
        VStack(spacing: 16) {
            Image(systemName: "building.columns")
                .font(.system(size: 56))
                .foregroundStyle(.red.opacity(0.6))
            Text("Bahnhof suchen")
                .font(.system(.title2, design: .rounded, weight: .bold))
            Text("Gib einen Bahnhofsnamen ein,\num Abfahrten und Ankünfte anzuzeigen.")
                .font(.system(.body, design: .rounded))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Departure/Arrival Board

    private func departureBoardContent(for stop: Stop) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Station header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("LIVE-TAFEL –")
                        .font(.system(.caption, design: .rounded, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Text(stop.name.uppercased())
                        .font(.system(.title2, design: .rounded, weight: .heavy))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)

            // Abfahrt / Ankunft toggle
            Picker("Tafel", selection: Binding(
                get: { viewModel.boardMode },
                set: { viewModel.switchMode(to: $0) }
            )) {
                ForEach(StationBoardViewModel.BoardMode.allCases, id: \.self) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)
            .padding(.bottom, 8)

            Divider()

            if viewModel.isLoadingBoard && viewModel.departures.isEmpty && viewModel.arrivals.isEmpty {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.top, 60)
            } else if let error = viewModel.errorMessage {
                ContentUnavailableView(error, systemImage: "wifi.slash")
            } else {
                boardList
            }
        }
    }

    @ViewBuilder
    private var boardList: some View {
        switch viewModel.boardMode {
        case .departures:
            if viewModel.departures.isEmpty {
                ContentUnavailableView(
                    "Keine Abfahrten",
                    systemImage: "tram",
                    description: Text("In den nächsten 2 Stunden keine Abfahrten.")
                )
            } else {
                List(viewModel.departures) { departure in
                    DepartureRowView(departure: departure)
                        .listRowBackground(Color(.secondarySystemGroupedBackground))
                }
                .listStyle(.insetGrouped)
                .refreshable { await viewModel.refresh() }
            }

        case .arrivals:
            if viewModel.arrivals.isEmpty {
                ContentUnavailableView(
                    "Keine Ankünfte",
                    systemImage: "tram",
                    description: Text("In den nächsten 2 Stunden keine Ankünfte.")
                )
            } else {
                List(viewModel.arrivals) { arrival in
                    ArrivalRowView(arrival: arrival)
                        .listRowBackground(Color(.secondarySystemGroupedBackground))
                }
                .listStyle(.insetGrouped)
                .refreshable { await viewModel.refresh() }
            }
        }
    }
}

// MARK: - Arrival Row View

struct ArrivalRowView: View {
    let arrival: Arrival

    var body: some View {
        HStack(spacing: 12) {
            LineBadge(line: arrival.line)
                .frame(width: 60, alignment: .leading)

            VStack(alignment: .leading, spacing: 3) {
                Text("von \(arrival.displayProvenance)")
                    .font(.system(.body, design: .rounded, weight: .bold))
                    .lineLimit(1)

                if arrival.isCancelled {
                    Text("Zug fällt aus")
                        .font(.system(.caption, design: .rounded, weight: .semibold))
                        .foregroundStyle(.red)
                } else if arrival.isDelayed {
                    Text("+\(arrival.effectiveDelay / 60) Min")
                        .font(.system(.caption, design: .rounded, weight: .bold))
                        .foregroundStyle(.orange)
                } else {
                    Text("Pünktlich")
                        .font(.system(.caption, design: .rounded, weight: .medium))
                        .foregroundStyle(.green)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 1) {
                Text("Plan")
                    .font(.system(.caption2, design: .rounded))
                    .foregroundStyle(.tertiary)
                Text(DateFormatters.time(arrival.plannedWhen))
                    .font(.system(.subheadline, design: .rounded, weight: .bold))
                    .strikethrough(arrival.isDelayed, color: .secondary)
                    .foregroundStyle(arrival.isDelayed ? .secondary : .primary)
            }

            if arrival.isDelayed || arrival.isCancelled {
                VStack(alignment: .trailing, spacing: 1) {
                    Text("Real")
                        .font(.system(.caption2, design: .rounded))
                        .foregroundStyle(.tertiary)
                    Text(DateFormatters.time(arrival.when))
                        .font(.system(.subheadline, design: .rounded, weight: .bold))
                        .foregroundStyle(arrival.isCancelled ? .red : .orange)
                }
            }

            if let platform = arrival.displayPlatform {
                PlatformBadgeView(
                    platform: platform,
                    hasChanged: arrival.hasPlatformChange
                )
            }
        }
        .padding(.vertical, 6)
        .opacity(arrival.isCancelled ? 0.5 : 1.0)
    }
}
