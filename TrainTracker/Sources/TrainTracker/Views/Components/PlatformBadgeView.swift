import SwiftUI

struct PlatformBadgeView: View {
    let platform: String
    let hasChanged: Bool

    var body: some View {
        HStack(spacing: 4) {
            if hasChanged {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.caption.weight(.semibold))
            }
            Text("Gleis \(platform)")
                .font(.system(.caption, design: .rounded, weight: .semibold))
        }
        .foregroundStyle(hasChanged ? .orange : .secondary)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            (hasChanged ? Color.orange : Color.secondary).opacity(0.15),
            in: Capsule()
        )
    }
}
