import SwiftUI

struct WagonFormationView: View {
    let formation: WagonFormation?
    let isLoading: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("WAGENREIHUNG")
                .font(.system(.caption, design: .rounded, weight: .semibold))
                .foregroundStyle(.secondary)

            if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
            } else if let formation {
                // Horizontal wagon scroller
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(formation.wagons) { wagon in
                            WagonCell(wagon: wagon)
                        }
                    }
                    .padding(.horizontal, 2)
                }

                // User seat info
                if let userWagon = formation.userWagon {
                    Divider()
                    HStack(spacing: 8) {
                        Image(systemName: "figure.seated.seatbelt")
                            .font(.caption)
                            .foregroundStyle(.green)
                        Text("DEIN PLATZ (base is tracked)")
                            .font(.system(.caption2, design: .rounded, weight: .semibold))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("Wagen \(userWagon.id), \(userWagon.wagonClass). Klasse")
                            .font(.system(.caption2, design: .rounded))
                            .foregroundStyle(.secondary)
                    }

                    // Amenity icons row
                    HStack(spacing: 12) {
                        ForEach(userWagon.amenities) { amenity in
                            HStack(spacing: 4) {
                                Image(systemName: amenity.sfSymbol)
                                    .font(.caption)
                                Text(amenity.label)
                                    .font(.system(.caption2, design: .rounded))
                            }
                            .foregroundStyle(.secondary)
                        }
                    }
                }
            } else {
                Text("Keine Wagenreihung verfügbar")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
    }
}

private struct WagonCell: View {
    let wagon: Wagon

    var body: some View {
        VStack(spacing: 6) {
            // Wagon rectangle
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(wagon.isUserSeat ? Color.green : Color(.tertiarySystemGroupedBackground))
                    .frame(width: 56, height: 70)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .strokeBorder(
                                wagon.isUserSeat ? Color.green : Color(.separator),
                                lineWidth: wagon.isUserSeat ? 2 : 0.5
                            )
                    )

                VStack(spacing: 3) {
                    // Class badge
                    Text("\(wagon.wagonClass).")
                        .font(.system(.caption2, design: .rounded))
                        .foregroundStyle(wagon.isUserSeat ? .white.opacity(0.8) : .secondary)

                    Text("\(wagon.id)")
                        .font(.system(size: 22, weight: .heavy, design: .rounded))
                        .foregroundStyle(wagon.isUserSeat ? .white : .primary)

                    // Amenity dots
                    HStack(spacing: 3) {
                        ForEach(wagon.amenities.prefix(2)) { amenity in
                            Circle()
                                .fill(wagon.isUserSeat ? .white.opacity(0.6) : Color(.systemGray3))
                                .frame(width: 5, height: 5)
                        }
                    }
                }
            }

            // "DEIN PLATZ" label below user's wagon
            if wagon.isUserSeat {
                Text("DEIN PLATZ")
                    .font(.system(.caption2, design: .rounded, weight: .heavy))
                    .foregroundStyle(.green)
            }
        }
    }
}
