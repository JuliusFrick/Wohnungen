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
                            viewModel.selectedStop = nil
                            viewModel.departures = []
                            viewModel.stationQuery = ""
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
                            if viewModel.isLoadingDepartures {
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
            Text("Gib einen Bahnhofsnamen ein,\num Abfahrten anzuzeigen.")
                .font(.system(.body, design: .rounded))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Departure Board

    private func departureBoardContent(for stop: Stop) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Station header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("ABFAHRTEN –")
                        .font(.system(.caption, design: .rounded, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Text(stop.name.uppercased())
                        .font(.system(.title2, design: .rounded, weight: .heavy))
                }
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            Divider()

            if viewModel.isLoadingDepartures && viewModel.departures.isEmpty {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.top, 60)
            } else if let error = viewModel.errorMessage {
                ContentUnavailableView(
                    error,
                    systemImage: "wifi.slash"
                )
            } else {
                List(viewModel.departures) { departure in
                    DepartureRowView(departure: departure)
                        .listRowBackground(Color(.secondarySystemGroupedBackground))
                }
                .listStyle(.insetGrouped)
                .refreshable { await viewModel.refresh() }
            }
        }
    }
}
