import SwiftUI

struct DepartureRowView: View {
    let departure: Departure

    var body: some View {
        HStack(spacing: 12) {
            // Train type badge (fixed width)
            LineBadge(line: departure.line)
                .frame(width: 60, alignment: .leading)

            // Route + status
            VStack(alignment: .leading, spacing: 3) {
                Text(departure.displayDirection)
                    .font(.system(.body, design: .rounded, weight: .bold))
                    .lineLimit(1)

                if departure.isCancelled {
                    Text("Zug fällt aus")
                        .font(.system(.caption, design: .rounded, weight: .semibold))
                        .foregroundStyle(.red)
                } else if departure.isDelayed {
                    Text("+\(departure.effectiveDelay / 60) Min")
                        .font(.system(.caption, design: .rounded, weight: .bold))
                        .foregroundStyle(.orange)
                } else {
                    Text("Pünktlich")
                        .font(.system(.caption, design: .rounded, weight: .medium))
                        .foregroundStyle(.green)
                }
            }

            Spacer()

            // Plan time
            VStack(alignment: .trailing, spacing: 1) {
                Text("Plan")
                    .font(.system(.caption2, design: .rounded))
                    .foregroundStyle(.tertiary)
                Text(DateFormatters.time(departure.plannedWhen))
                    .font(.system(.subheadline, design: .rounded, weight: .bold))
                    .strikethrough(departure.isDelayed, color: .secondary)
                    .foregroundStyle(departure.isDelayed ? .secondary : .primary)
            }

            // Real time (if different from plan)
            if departure.isDelayed || departure.isCancelled {
                VStack(alignment: .trailing, spacing: 1) {
                    Text("Real")
                        .font(.system(.caption2, design: .rounded))
                        .foregroundStyle(.tertiary)
                    Text(DateFormatters.time(departure.when))
                        .font(.system(.subheadline, design: .rounded, weight: .bold))
                        .foregroundStyle(departure.isCancelled ? .red : .orange)
                }
            }

            // Platform
            if let platform = departure.displayPlatform {
                PlatformBadgeView(
                    platform: platform,
                    hasChanged: departure.hasPlatformChange
                )
            }
        }
        .padding(.vertical, 6)
        .opacity(departure.isCancelled ? 0.5 : 1.0)
    }
}
