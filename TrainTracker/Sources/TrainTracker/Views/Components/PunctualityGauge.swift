import SwiftUI

/// Circular arc gauge for Pünktlichkeit (on-time rate).
/// Matches the speedometer-style arc in the Profil mockup.
struct PunctualityGauge: View {
    let percent: Double   // 0–100

    private let lineWidth: CGFloat = 10
    private let startAngle: Angle = .degrees(150)
    private let endAngle: Angle   = .degrees(390)

    private var fillAngle: Angle {
        let range = endAngle.degrees - startAngle.degrees
        return .degrees(startAngle.degrees + range * (percent / 100))
    }

    var body: some View {
        ZStack {
            // Background track
            Circle()
                .trim(from: 0, to: arcFraction(from: startAngle, to: endAngle))
                .stroke(Color(.systemGray5), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(startAngle)

            // Filled arc
            Circle()
                .trim(from: 0, to: arcFraction(from: startAngle, to: fillAngle))
                .stroke(
                    LinearGradient(
                        colors: [.green.opacity(0.7), .green],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(startAngle)
                .animation(.spring(response: 0.8, dampingFraction: 0.7), value: percent)

            // Center text
            VStack(spacing: 2) {
                Text("\(Int(percent)) %")
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundStyle(.primary)
                Text("Pünktlich")
                    .font(.system(.caption2, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func arcFraction(from start: Angle, to end: Angle) -> CGFloat {
        CGFloat((end.degrees - start.degrees) / 360)
    }
}
