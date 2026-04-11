import SwiftUI

/// Green/orange/red dot with label — "● Pünktlich", "+25 Min" etc.
struct StatusDot: View {
    let delaySeconds: Int
    let isCancelled: Bool

    init(delaySeconds: Int, isCancelled: Bool = false) {
        self.delaySeconds = delaySeconds
        self.isCancelled = isCancelled
    }

    var color: Color {
        if isCancelled { return .red }
        return DelayCalculator.delayColor(seconds: delaySeconds)
    }

    var label: String {
        if isCancelled { return "Ausgefallen" }
        return DelayCalculator.delayLabel(seconds: delaySeconds)
    }

    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(label)
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .foregroundStyle(color)
        }
    }
}

/// Train product badge: "ICE" / "RE" etc. on colored pill
struct LineBadge: View {
    let line: Line?
    var fontSize: Font = .subheadline

    var body: some View {
        Text(line?.displayName ?? "?")
            .font(.system(fontSize == .subheadline ? .subheadline : .caption,
                          design: .rounded, weight: .heavy))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                (line?.productCategory.badgeColor ?? .gray),
                in: RoundedRectangle(cornerRadius: 8, style: .continuous)
            )
    }
}
