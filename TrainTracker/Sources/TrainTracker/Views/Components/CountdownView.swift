import SwiftUI

/// Large pulsating countdown — the hero element on TripCards and DetailView.
struct CountdownView: View {
    let text: String        // e.g. "12 Min" or "Abgefahren"
    let isBoarded: Bool
    var fontSize: CGFloat = 34

    @State private var isPulsing = false

    var body: some View {
        Text(isBoarded ? "Unterwegs" : text)
            .font(.system(size: fontSize, weight: .heavy, design: .rounded))
            .foregroundStyle(isBoarded ? .green : .primary)
            .scaleEffect(isPulsing ? 1.03 : 1.0)
            .animation(
                .spring(response: 0.4, dampingFraction: 0.6)
                 .repeatForever(autoreverses: true),
                value: isPulsing
            )
            .onAppear {
                if !isBoarded { isPulsing = true }
            }
            .onChange(of: isBoarded) { _, boarded in
                isPulsing = !boarded
            }
    }
}
