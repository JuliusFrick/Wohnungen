import SwiftUI

struct TripDetailView: View {
    @State var viewModel: TripDetailViewModel
    @State private var showLiveMap = false

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                heroCard        // massive Zugnummer + Abfahrts-Countdown
                arrivalCard
                statusRow
                platformCard
                timelineCard
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // Titel-Zeile: "ZUG-DETAILS ICE 123 / Frankfurt Hbf → München Hbf"
            ToolbarItem(placement: .principal) {
                VStack(spacing: 1) {
                    HStack(spacing: 4) {
                        Text("ZUG-DETAILS")
                            .font(.system(.caption2, design: .rounded, weight: .semibold))
                            .foregroundStyle(.secondary)
                        Text(viewModel.trip.lineName)
                            .font(.system(.headline, design: .rounded, weight: .heavy))
                    }
                    if let orig = viewModel.trip.origin?.name,
                       let dest = viewModel.trip.destination?.name {
                        Text("\(orig) → \(dest)")
                            .font(.system(.caption2, design: .rounded))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 12) {
                    Button { showLiveMap = true } label: {
                        Image(systemName: "map.fill")
                    }
                    .tint(.red)

                    Button { Task { await viewModel.refresh() } } label: {
                        if viewModel.isLoading {
                            ProgressView().tint(.red)
                        } else {
                            Image(systemName: "arrow.clockwise")
                        }
                    }
                    .tint(.red)
                }
            }
        }
        .refreshable { await viewModel.refresh() }
        .onAppear  { viewModel.onAppear() }
        .onDisappear { viewModel.onDisappear() }
        .sheet(isPresented: $showLiveMap) {
            LiveMapView(viewModel: LiveMapViewModel(trip: viewModel.trip))
        }
    }

    // MARK: - Hero Card

    private var heroCard: some View {
        DarkCard {
            VStack(spacing: 14) {
                // Zugnummer + Status
                HStack(alignment: .firstTextBaseline) {
                    LineBadge(line: viewModel.trip.line)
                    Text(viewModel.trip.lineName)
                        .font(.system(size: 26, weight: .heavy, design: .rounded))
                    Spacer()
                    StatusDot(
                        delaySeconds: viewModel.trip.effectiveDepartureDelay,
                        isCancelled: viewModel.trip.isCancelled
                    )
                }

                // Strecke
                if let orig = viewModel.trip.origin?.name,
                   let dest = viewModel.trip.destination?.name {
                    Text("\(orig) → \(dest)")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Divider()

                // Großer Countdown — das Herzstück
                VStack(spacing: 4) {
                    if !viewModel.isBoarded {
                        Text("Abfahrt in")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                    CountdownView(
                        text: viewModel.countdownShort,
                        isBoarded: viewModel.isBoarded,
                        fontSize: 56
                    )
                }

                // Gleis zentriert unter dem Countdown
                if let platform = viewModel.trip.departurePlatform {
                    PlatformBadgeView(
                        platform: platform,
                        hasChanged: viewModel.trip.hasDeparturePlatformChange
                    )
                    .frame(maxWidth: .infinity, alignment: .center)
                }
            }
            .padding(.vertical, 4)
        }
    }

    // MARK: - Arrival Card (top hero)

    private var arrivalCard: some View {
        DarkCard {
            VStack(spacing: 12) {
                // Ankunfts-Karte (grün = pünktlich, orange = Verspätung)
                DarkCard {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Ankunft \(viewModel.trip.destination?.name.prefix(3).uppercased() ?? "")")
                                .font(.system(.caption, design: .rounded, weight: .semibold))
                                .foregroundStyle(viewModel.trip.status == .onTime ? .green : .orange)
                            Text(DateFormatters.time(viewModel.trip.plannedArrival ?? viewModel.trip.arrival))
                                .font(.system(size: 40, weight: .heavy, design: .rounded))
                                .foregroundStyle(.primary)
                            HStack(spacing: 6) {
                                if viewModel.trip.effectiveArrivalDelay > 0 {
                                    Image(systemName: "clock.badge.exclamationmark.fill")
                                        .foregroundStyle(.orange)
                                    Text("+\(viewModel.trip.effectiveArrivalDelay / 60) Min")
                                        .foregroundStyle(.orange)
                                } else {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.green)
                                    Text("Pünktlich")
                                        .foregroundStyle(.green)
                                }
                            }
                            .font(.system(.caption, design: .rounded, weight: .semibold))
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("Planzeit")
                                .font(.system(.caption2, design: .rounded))
                                .foregroundStyle(.tertiary)
                            Text(DateFormatters.time(viewModel.trip.plannedArrival))
                                .font(.system(.body, design: .rounded, weight: .bold))
                            Text("Echtzeit")
                                .font(.system(.caption2, design: .rounded))
                                .foregroundStyle(.tertiary)
                            Text(DateFormatters.time(viewModel.trip.arrival))
                                .font(.system(.body, design: .rounded, weight: .bold))
                                .foregroundStyle(
                                    viewModel.trip.effectiveArrivalDelay > 0 ? .orange : .primary
                                )
                        }
                    }
                }
                .background(
                    viewModel.trip.status == .onTime
                        ? Color.green.opacity(0.08)
                        : Color.orange.opacity(0.08),
                    in: RoundedRectangle(cornerRadius: 12)
                )

            }
        }
    }

    // MARK: - Status Row

    private var statusRow: some View {
        HStack(spacing: 12) {
            statusCard(
                title: "Abfahrt",
                planned: viewModel.trip.plannedDeparture ?? viewModel.trip.departure,
                delay: viewModel.trip.effectiveDepartureDelay
            )
            statusCard(
                title: "Ankunft",
                planned: viewModel.trip.plannedArrival ?? viewModel.trip.arrival,
                delay: viewModel.trip.effectiveArrivalDelay
            )
        }
    }

    @ViewBuilder
    private func statusCard(title: String, planned: Date?, delay: Int) -> some View {
        DarkCard {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)
                Text(DateFormatters.time(planned))
                    .font(.system(.title2, design: .rounded, weight: .heavy))
                HStack(spacing: 4) {
                    Image(systemName: DelayCalculator.delaySymbol(seconds: delay))
                    Text(DelayCalculator.delayLabel(seconds: delay))
                }
                .font(.system(.caption, design: .rounded, weight: .semibold))
                .foregroundStyle(DelayCalculator.delayColor(seconds: delay))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Platform Card

    @ViewBuilder
    private var platformCard: some View {
        if let platform = viewModel.trip.departurePlatform {
            DarkCard {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Abfahrtsgleis")
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(.secondary)
                        PlatformBadgeView(
                            platform: platform,
                            hasChanged: viewModel.trip.hasDeparturePlatformChange
                        )
                    }
                    Spacer()
                    if viewModel.trip.hasDeparturePlatformChange,
                       let planned = viewModel.trip.plannedDeparturePlatform {
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("Ursprünglich")
                                .font(.system(.caption2, design: .rounded))
                                .foregroundStyle(.secondary)
                            Text("Gleis \(planned)")
                                .font(.system(.caption, design: .rounded))
                                .strikethrough()
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Timeline Card

    @ViewBuilder
    private var timelineCard: some View {
        if let stopovers = viewModel.trip.stopovers, !stopovers.isEmpty {
            DarkCard {
                VStack(alignment: .leading, spacing: 0) {
                    Text("HALTE")
                        .font(.system(.caption, design: .rounded, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 12)

                    ForEach(Array(stopovers.enumerated()), id: \.element.id) { idx, stop in
                        StopRowView(
                            stopover: stop,
                            isFirst: idx == 0,
                            isLast: idx == stopovers.count - 1,
                            isPast: (stop.departure ?? stop.arrival ?? .distantFuture) < viewModel.now
                        )
                    }
                }
            }
        }
    }
}
