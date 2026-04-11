import SwiftUI

struct TripCardView: View {
    let saved: SavedTrip
    let onDelete: () -> Void
    let onTap: () -> Void

    @State private var now = Date()
    private let clock = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var trip: Trip?    { saved.liveTrip }
    private var journey: Journey? { saved.liveJourney }

    var body: some View {
        DarkCard {
            if saved.isJourney, let journey {
                JourneyCardContent(journey: journey)
            } else if let trip {
                SingleTripCardContent(trip: trip, now: now)
            } else {
                PlaceholderCardContent(saved: saved)
            }
        }
        .onReceive(clock) { now = $0 }
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .contextMenu {
            Button(role: .destructive, action: onDelete) {
                Label("Entfernen", systemImage: "trash")
            }
        }
    }
}

// MARK: - Single Trip Card

private struct SingleTripCardContent: View {
    let trip: Trip
    let now: Date

    private var countdown: String {
        guard let dep = trip.plannedDeparture ?? trip.departure else { return "--" }
        return DelayCalculator.countdownShort(from: now, to: dep)
    }

    private var isBoarded: Bool {
        guard let dep = trip.departure ?? trip.plannedDeparture else { return false }
        return now >= dep
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header row: train name → destination
            HStack {
                LineBadge(line: trip.line)
                Image(systemName: "arrow.right")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(trip.destination?.name ?? trip.direction ?? "")
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .lineLimit(1)
                Spacer()
            }

            // Countdown row
            HStack(alignment: .lastTextBaseline, spacing: 4) {
                if isBoarded {
                    Text("Unterwegs")
                        .font(.system(size: 34, weight: .heavy, design: .rounded))
                        .foregroundStyle(.green)
                } else if trip.effectiveDepartureDelay > 60 {
                    // Show delay prominently in red
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Depart")
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(.secondary)
                        Text("+\(trip.effectiveDepartureDelay / 60) Min")
                            .font(.system(size: 34, weight: .heavy, design: .rounded))
                            .foregroundStyle(.red)
                    }
                } else {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Abfahrt in")
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(.secondary)
                        Text(countdown)
                            .font(.system(size: 34, weight: .heavy, design: .rounded))
                    }
                }
                Spacer()
                // Platform
                if let platform = trip.departurePlatform {
                    PlatformBadgeView(
                        platform: platform,
                        hasChanged: trip.hasDeparturePlatformChange
                    )
                }
            }

            // Status row
            HStack {
                StatusDot(
                    delaySeconds: trip.effectiveDepartureDelay,
                    isCancelled: trip.isCancelled
                )
                Spacer()
                if let dep = trip.plannedDeparture ?? trip.departure {
                    Text(DateFormatters.time(dep))
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }

            // Platform change warning
            if trip.hasDeparturePlatformChange,
               let planned = trip.plannedDeparturePlatform,
               let actual  = trip.departurePlatform {
                Text("Neues Gleis \(actual) (Wechsel von \(planned))")
                    .font(.system(.caption, design: .rounded, weight: .medium))
                    .foregroundStyle(.orange)
            }

            // Mini map for significantly delayed trains
            if trip.effectiveDepartureDelay >= 900 {
                MiniMapView(origin: trip.origin, destination: trip.destination)
            }
        }
    }
}

// MARK: - Multi-leg Journey Card

private struct JourneyCardContent: View {
    let journey: Journey

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            VStack(alignment: .leading, spacing: 2) {
                Text("VERBINDUNG:")
                    .font(.system(.caption2, design: .rounded))
                    .foregroundStyle(.secondary)
                Text("\(journey.origin?.name ?? "") → \(journey.destination?.name ?? "")")
                    .font(.system(.body, design: .rounded, weight: .bold))
                    .lineLimit(1)
                if journey.transitLegs.count > 1,
                   let viaName = journey.transitLegs.dropFirst().first?.origin.name {
                    Text("via \(viaName).")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }

            Divider()

            // Segments
            ForEach(Array(journey.transitLegs.enumerated()), id: \.offset) { idx, leg in
                LegRowView(leg: leg, index: idx + 1)

                if idx < journey.transitLegs.count - 1 {
                    TransferRowView(leg1: leg, leg2: journey.transitLegs[idx + 1])
                }
            }

            Divider()

            // Footer
            HStack {
                Image(systemName: "clock")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("Gesamtzeit: \(journey.formattedDuration), \(journey.transfers) Umstieg\(journey.transfers != 1 ? "e" : "")")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)
            }

            // Mini map
            if journey.origin?.location != nil && journey.destination?.location != nil {
                MiniMapView(origin: journey.origin, destination: journey.destination)
            }
        }
    }
}

private struct LegRowView: View {
    let leg: Leg
    let index: Int

    var body: some View {
        HStack(spacing: 10) {
            // Segment number circle
            ZStack {
                Circle()
                    .fill(leg.isDelayed ? Color.orange : Color.blue)
                    .frame(width: 22, height: 22)
                Text("\(index)")
                    .font(.system(.caption, design: .rounded, weight: .heavy))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    LineBadge(line: leg.line)
                    Text("\(leg.origin.name) → \(leg.destination.name)")
                        .font(.system(.caption, design: .rounded, weight: .semibold))
                        .lineLimit(1)
                }
                HStack(spacing: 6) {
                    if let dep = leg.plannedDeparture ?? leg.departure {
                        Text("dep. \(DateFormatters.time(dep))")
                            .font(.system(.caption2, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                    if leg.isDelayed {
                        Text("+\(leg.effectiveDepartureDelay / 60) Min")
                            .font(.system(.caption2, design: .rounded, weight: .bold))
                            .foregroundStyle(.orange)
                    } else {
                        Text("Erreicht")
                            .font(.system(.caption2, design: .rounded))
                            .foregroundStyle(.green)
                    }
                }
            }

            Spacer()

            if let platform = leg.departurePlatform {
                Text("Gleis \(platform)")
                    .font(.system(.caption2, design: .rounded, weight: .semibold))
                    .foregroundStyle(leg.hasDeparturePlatformChange ? .orange : .secondary)
            }
        }
    }
}

private struct TransferRowView: View {
    let leg1: Leg
    let leg2: Leg

    private var transferMinutes: Int? {
        guard let arr = leg1.arrival ?? leg1.plannedArrival,
              let dep = leg2.departure ?? leg2.plannedDeparture else { return nil }
        return max(0, Int(dep.timeIntervalSince(arr)) / 60)
    }

    var body: some View {
        HStack {
            Spacer()
            Image(systemName: "arrow.turn.down.right")
                .font(.caption)
                .foregroundStyle(.secondary)
            if let mins = transferMinutes {
                Text("Umstieg: \(mins) Min")
                    .font(.system(.caption, design: .rounded, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Placeholder

private struct PlaceholderCardContent: View {
    let saved: SavedTrip

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(saved.lineName)
                .font(.system(.title3, design: .rounded, weight: .heavy))
            Text(saved.routeLabel)
                .font(.system(.body, design: .rounded))
                .foregroundStyle(.secondary)
            Text("Wird geladen…")
                .font(.system(.caption, design: .rounded))
                .foregroundStyle(.tertiary)
        }
    }
}
