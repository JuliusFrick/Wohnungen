import SwiftUI

/// Shown when a saved trip has no cached liveTrip (edge case).
/// Automatically fetches the trip detail from the API.
struct AutoFetchTripDetailView: View {
    let tripId: String
    let lineName: String

    @State private var trip: Trip?
    @State private var isLoading = true
    @State private var errorMessage: String?

    private let service: TrainServiceProtocol = TrainService()

    var body: some View {
        Group {
            if isLoading {
                VStack(spacing: 16) {
                    ProgressView()
                    Text("Lade \(lineName)…")
                        .font(.system(.body, design: .rounded))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.systemGroupedBackground).ignoresSafeArea())
            } else if let trip {
                TripDetailView(viewModel: TripDetailViewModel(trip: trip))
            } else {
                ContentUnavailableView(
                    errorMessage ?? "Fahrt nicht gefunden",
                    systemImage: "wifi.slash",
                    description: Text("Bitte versuche es erneut.")
                )
                .background(Color(.systemGroupedBackground).ignoresSafeArea())
            }
        }
        .task {
            do {
                trip = try await service.fetchTripDetail(tripId: tripId)
            } catch {
                errorMessage = (error as? TrainServiceError)?.errorDescription
                               ?? error.localizedDescription
            }
            isLoading = false
        }
    }
}
