import SwiftUI

@main
struct TrainTrackerApp: App {
    @State private var appState      = AppState()
    @State private var dashboardVM   = DashboardViewModel()

    // Switch to MockTrainService() here for offline development:
    // @State private var dashboardVM = DashboardViewModel(trainService: MockTrainService())

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appState)
                .environment(dashboardVM)
                .preferredColorScheme(.dark)  // App is designed for dark mode
        }
    }
}

struct RootView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        @Bindable var state = appState

        TabView(selection: $state.selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Fahrten", systemImage: "train.side.front.car")
                }
                .tag(AppState.Tab.fahrten)

            SearchView()
                .tabItem {
                    Label("Suche", systemImage: "magnifyingglass")
                }
                .tag(AppState.Tab.suche)

            StationBoardView()
                .tabItem {
                    Label("Bahnhöfe", systemImage: "building.columns")
                }
                .tag(AppState.Tab.bahnhoefe)

            ProfileView()
                .tabItem {
                    Label("Profil", systemImage: "person.circle")
                }
                .tag(AppState.Tab.profil)
        }
        .tint(.red)
    }
}
