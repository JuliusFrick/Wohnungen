import SwiftUI

struct SearchResultRowView: View {
    let trip: Trip

    var body: some View {
        DarkCard(padding: 14) {
            HStack(spacing: 12) {
                LineBadge(line: trip.line)

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 4) {
                        Text(trip.direction ?? trip.destination?.name ?? "")
                            .font(.system(.body, design: .rounded, weight: .bold))
                            .lineLimit(1)
                        Spacer()
                        if trip.effectiveDepartureDelay > 0 {
                            Text("+\(trip.effectiveDepartureDelay / 60) Min")
                                .font(.system(.caption, design: .rounded, weight: .bold))
                                .foregroundStyle(.red)
                        }
                    }

                    HStack(spacing: 6) {
                        Text(trip.origin?.name ?? "")
                            .lineLimit(1)
                        if let dep = trip.plannedDeparture ?? trip.departure {
                            Text("·")
                            Text(DateFormatters.time(dep))
                                .fontWeight(.medium)
                        }
                        Spacer()
                        if let platform = trip.departurePlatform {
                            PlatformBadgeView(
                                platform: platform,
                                hasChanged: trip.hasDeparturePlatformChange
                            )
                        }
                    }
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)
                }
            }
        }
    }
}
