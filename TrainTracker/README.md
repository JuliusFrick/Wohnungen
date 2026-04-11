# TrainTracker — "Flighty für Deutsche Bahn"

A native iOS 17+ app for tracking Deutsche Bahn journeys (ICE, IC, RE) with live delay information, Dynamic Island integration, and a Flighty-inspired dark UI.

## Prerequisites

- Xcode 15.2+
- iOS 17.0+ deployment target
- Mac with Apple Silicon or Intel

## Opening in Xcode

```bash
# From this repository root:
xed TrainTracker/
# or
open TrainTracker/Package.swift
```

Xcode will resolve the Swift Package (no external dependencies — instant).

## Running the App

1. Select your target device (iPhone 14 Pro or newer recommended for Dynamic Island)
2. Press ⌘R to run
3. The app launches in **dark mode** by default

### Switching to Mock Data (offline development)

In `Sources/TrainTracker/App/TrainTrackerApp.swift`, uncomment:

```swift
@State private var dashboardVM = DashboardViewModel(trainService: MockTrainService())
```

This loads two mock cards immediately (ICE 123 on-time + RE 9 +25 min delay with map) without network access.

## Architecture

```
MVVM + async/await + @Observable (iOS 17)

TrainTrackerApp
└── RootView (TabView: 4 tabs)
    ├── DashboardView        ← @env DashboardViewModel (shared state)
    │   └── TripCardView     ← single trip or multi-leg journey card
    │       └── TripDetailView  ← live 30s polling + 1s countdown
    │           └── LiveMapView ← full-screen map + WagonFormationView sheet
    ├── SearchView           ← local SearchViewModel, 400ms debounce
    ├── StationBoardView     ← local StationBoardViewModel, 30s auto-refresh
    └── ProfileView          ← ProfileViewModel computed from saved trips
```

## Data Sources

| Feature | Source |
|---------|--------|
| Trip search | `GET https://v6.db.transport.rest/trips?query=...` |
| Trip live data | `GET https://v6.db.transport.rest/trips/{id}?stopovers=true` |
| Journey connections | `GET https://v6.db.transport.rest/journeys?from=...&to=...` |
| Station search | `GET https://v6.db.transport.rest/stops?query=...` |
| Station departures | `GET https://v6.db.transport.rest/stops/{id}/departures` |
| Live position | Mocked (interpolated along route). Real: RIS API — requires DB API key |
| Wagenreihung | Mocked. Real: `ist-wr.noncd.db.de` (unofficial, undocumented) |
| Weather | Mocked (16°C). Replace with `WeatherKit` in v2 (requires entitlement) |
| Profile stats | Computed locally from UserDefaults-stored trips |

## Setting Up Live Activities & Dynamic Island

Live Activities require a Widget Extension target, which cannot be created from a Swift Package alone. Follow these steps in Xcode:

### Step 1 — Add Info.plist key

Add to your app's `Info.plist`:
```xml
<key>NSSupportsLiveActivities</key>
<true/>
```

### Step 2 — Add Widget Extension Target

1. `File` → `New` → `Target`
2. Choose **Widget Extension**
3. Name it `TrainTrackerWidgetExtension`
4. Uncheck "Include Configuration App Intent"
5. Click **Finish**

### Step 3 — Share TrainLiveActivity type

In the Widget Extension target, add `Sources/TrainTracker/Models/TrainLiveActivity.swift` to the target's membership (check the box in File Inspector).

### Step 4 — Create Widget View

In the Widget Extension, create a view using `TrainLiveActivity.ContentState` for:
- **Compact leading**: train icon `tram.fill`
- **Compact trailing**: `"ICE 123 | G 8 | 12m"`
- **Expanded**: full card with delay, next stop, progress

### Step 5 — Enable capability

In signing & capabilities for the main app target, add **Push Notifications** (required for Live Activity updates via APNs — optional for local-only updates).

## Project Structure

```
Sources/TrainTracker/
├── App/                    TrainTrackerApp.swift, AppState.swift
├── Models/                 Trip, Stop, Stopover, Line, Journey, Departure,
│                           WagonFormation, SavedTrip, TrainLiveActivity
├── Services/               TrainService, JourneyService, StationService,
│                           WagonService, MockServices, LiveActivityManager
├── ViewModels/             DashboardViewModel, SearchViewModel, TripDetailViewModel,
│                           LiveMapViewModel, StationBoardViewModel, ProfileViewModel
├── Views/
│   ├── Dashboard/          DashboardView, TripCardView
│   ├── Search/             SearchView, SearchResultRowView
│   ├── Detail/             TripDetailView, StopRowView
│   ├── LiveMap/            LiveMapView, WagonFormationView
│   ├── Station/            StationBoardView, DepartureRowView
│   ├── Profile/            ProfileView
│   └── Components/         DarkCard, CountdownView, PlatformBadgeView,
│                           StatusDot, MiniMapView, PunctualityGauge
└── Utilities/              HapticManager, DelayCalculator, DateFormatters
```

## Design System

| Element | Value |
|---------|-------|
| Color scheme | Dark (`.preferredColorScheme(.dark)`) |
| Accent color | `.red` — DB Rot `#EC0016` |
| On-time | `.green` |
| Delay <5 min | `.orange` |
| Delay ≥5 min | `.red` |
| Platform change | `.orange` |
| Card corner radius | 16pt |
| Font | SF Pro Rounded (`.system(..., design: .rounded)`) |
| Key numbers | `.heavy` weight, 34–48pt |
