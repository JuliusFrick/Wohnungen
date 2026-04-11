import SwiftUI

struct StopRowView: View {
    let stopover: Stopover
    let isFirst: Bool
    let isLast: Bool
    let isPast: Bool

    private var dotColor: Color {
        if stopover.cancelled ?? false { return .red }
        return DelayCalculator.delayColor(seconds: stopover.maxDelay)
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Timeline column
            VStack(spacing: 0) {
                // Top connector
                if !isFirst {
                    Rectangle()
                        .frame(width: 2, height: 18)
                        .foregroundStyle(isPast ? Color.green.opacity(0.7) : Color(.systemGray4))
                }
                // Dot
                ZStack {
                    Circle()
                        .strokeBorder(dotColor, lineWidth: 2)
                        .background(
                            Circle().fill(isPast ? dotColor.opacity(0.25) : Color(.systemGroupedBackground))
                        )
                        .frame(width: 14, height: 14)
                    if isFirst || isLast {
                        Circle().fill(dotColor).frame(width: 7, height: 7)
                    }
                }
                // Bottom connector
                if !isLast {
                    Rectangle()
                        .frame(width: 2, height: 18)
                        .foregroundStyle(Color(.systemGray4))
                }
            }
            .frame(width: 14)

            // Stop info
            VStack(alignment: .leading, spacing: 4) {
                // Station name + platform
                HStack(alignment: .center) {
                    Text(stopover.stop.name)
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .foregroundStyle(isPast ? .secondary : .primary)
                    Spacer()
                    if let platform = stopover.displayPlatform {
                        PlatformBadgeView(
                            platform: platform,
                            hasChanged: stopover.hasPlatformChange
                        )
                    }
                }

                // Platform change warning
                if stopover.hasPlatformChange, let orig = stopover.plannedDisplayPlatform {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.triangle.fill")
                        Text("Gleiswechsel von Gleis \(orig)")
                    }
                    .font(.system(.caption, design: .rounded, weight: .medium))
                    .foregroundStyle(.orange)
                }

                // Plan / Real time row
                HStack(spacing: 12) {
                    // Plan time
                    if let planned = stopover.plannedArrival ?? stopover.plannedDeparture {
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Plan")
                                .font(.system(.caption2, design: .rounded))
                                .foregroundStyle(.tertiary)
                            Text(DateFormatters.time(planned))
                                .font(.system(.subheadline, design: .rounded, weight: .medium))
                                .foregroundStyle(isPast ? .secondary : .primary)
                        }
                    }

                    // Real time (if delayed)
                    let delay = stopover.maxDelay
                    if delay > 0 {
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Real")
                                .font(.system(.caption2, design: .rounded))
                                .foregroundStyle(.tertiary)
                            HStack(spacing: 3) {
                                if let arr = stopover.arrival ?? stopover.departure {
                                    Text(DateFormatters.time(arr))
                                        .font(.system(.subheadline, design: .rounded, weight: .bold))
                                        .foregroundStyle(DelayCalculator.delayColor(seconds: delay))
                                }
                                Text("+\(delay / 60)")
                                    .font(.system(.caption2, design: .rounded, weight: .bold))
                                    .foregroundStyle(DelayCalculator.delayColor(seconds: delay))
                            }
                        }
                    } else {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.caption)
                            .foregroundStyle(.green)
                            .padding(.top, 12)
                    }

                    Spacer()
                }

                // Cancelled / skipped notice
                if stopover.cancelled ?? false {
                    Text("Halt entfällt")
                        .font(.system(.caption, design: .rounded, weight: .semibold))
                        .foregroundStyle(.red)
                }
            }
            .padding(.bottom, isLast ? 0 : 6)
        }
    }
}
