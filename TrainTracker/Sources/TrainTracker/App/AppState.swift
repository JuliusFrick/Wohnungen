import SwiftUI

@Observable
final class AppState {

    enum Tab: Hashable {
        case fahrten, suche, bahnhoefe, profil
    }

    var selectedTab: Tab = .fahrten

    // Recent searches (stored in UserDefaults)
    var recentSearches: [String] = [] {
        didSet { saveRecentSearches() }
    }

    // User profile name
    var userName: String {
        get { UserDefaults.standard.string(forKey: "user_name") ?? "Reisender" }
        set { UserDefaults.standard.set(newValue, forKey: "user_name") }
    }

    init() {
        loadRecentSearches()
    }

    func addRecentSearch(_ query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        recentSearches.removeAll { $0 == trimmed }
        recentSearches.insert(trimmed, at: 0)
        if recentSearches.count > 8 { recentSearches = Array(recentSearches.prefix(8)) }
    }

    func removeRecentSearch(_ query: String) {
        recentSearches.removeAll { $0 == query }
    }

    private func saveRecentSearches() {
        UserDefaults.standard.set(recentSearches, forKey: "recent_searches")
    }

    private func loadRecentSearches() {
        recentSearches = UserDefaults.standard.stringArray(forKey: "recent_searches") ?? []
    }
}
