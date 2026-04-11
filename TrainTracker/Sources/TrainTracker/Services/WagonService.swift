import Foundation

/// Fetches train wagon formation data.
/// Uses the unofficial DB Wagenreihung API when available.
/// Returns nil if no data is available — WagonFormationView handles this gracefully.
final class WagonService {

    private static let baseURL = "https://ist-wr.noncd.db.de/wagenreihung/1.0"

    /// Fetches wagon formation for a trip. Returns nil on any failure.
    func fetchFormation(trip: Trip) async -> WagonFormation? {
        guard let trainNumber = extractTrainNumber(from: trip.lineName),
              let departureDate = trip.plannedDeparture ?? trip.departure,
              let originId = trip.origin?.id
        else { return nil }

        let dateStr = formatDate(departureDate)
        let urlStr  = "\(Self.baseURL)/\(trainNumber)/\(dateStr)/\(originId)"
        guard let url = URL(string: urlStr) else { return nil }

        do {
            var request = URLRequest(url: url, timeoutInterval: 8)
            request.setValue("application/json", forHTTPHeaderField: "Accept")
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse,
                  (200..<300).contains(http.statusCode) else { return nil }
            return parseFormation(from: data, trainName: trip.lineName)
        } catch {
            return nil
        }
    }

    // MARK: - Private

    private func extractTrainNumber(from lineName: String) -> String? {
        // "ICE 529" → "529", "RE 4" → "4"
        let parts = lineName.trimmingCharacters(in: .whitespaces).components(separatedBy: " ")
        guard let last = parts.last, !last.isEmpty,
              last.allSatisfy({ $0.isNumber }) else { return nil }
        return last
    }

    private func formatDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyyMMdd"
        f.timeZone = TimeZone(identifier: "Europe/Berlin")
        return f.string(from: date)
    }

    /// Parses the DB Wagenreihung JSON response into our WagonFormation model.
    /// Returns nil if the response format is unexpected.
    private func parseFormation(from data: Data, trainName: String) -> WagonFormation? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let data = json["data"] as? [String: Any],
              let fahrt = (data["istformation"] as? [String: Any])
                          ?? (data["soll"] as? [String: Any]),
              let gruppen = fahrt["allFahrzeuggruppe"] as? [[String: Any]]
        else { return nil }

        var wagons: [Wagon] = []
        for gruppe in gruppen {
            guard let fahrzeuge = gruppe["allFahrzeug"] as? [[String: Any]] else { continue }
            for fahrzeug in fahrzeuge {
                guard let numStr = fahrzeug["wagenordnungsnummer"] as? String,
                      let num = Int(numStr)
                else { continue }
                let klasse = (fahrzeug["kategorie"] as? String).flatMap {
                    $0.contains("1") ? 1 : $0.contains("2") ? 2 : nil
                } ?? 2
                wagons.append(Wagon(
                    id: num,
                    wagonClass: klasse,
                    amenities: [],
                    isUserSeat: false
                ))
            }
        }
        guard !wagons.isEmpty else { return nil }
        wagons.sort { $0.id < $1.id }
        return WagonFormation(id: trainName, trainName: trainName, wagons: wagons)
    }
}
