import Foundation

// MARK: - ActivityKit Live Activity Model
//
// SETUP REQUIRED IN XCODE:
// 1. Add Widget Extension target: File > New > Target > Widget Extension
// 2. Add to app's Info.plist: NSSupportsLiveActivities = YES
// 3. Create a Widget view file that imports ActivityKit and uses TrainLiveActivity
// 4. Reference this file from the Widget Extension target
//
// The ActivityAttributes + ContentState types below are shared between
// the main app (to start/update activities) and the Widget Extension (to render them).

#if canImport(ActivityKit)
import ActivityKit

struct TrainLiveActivity: ActivityAttributes {

    // Static info set at activity start (doesn't change)
    let trainName: String         // "ICE 123"
    let destination: String       // "MUC" or "München Hbf"
    let origin: String            // "Hamburg Hbf"
    let plannedDeparture: Date

    // Dynamic content that updates with each refresh
    struct ContentState: Codable, Hashable {
        var delaySeconds: Int         // 0 = on time
        var nextStopName: String      // "Mannheim Hbf"
        var nextStopDeparture: Date   // scheduled departure from next stop
        var platform: String?         // current departure platform
        var hasPlatformChange: Bool   // triggers orange warning
        var progressFraction: Double  // 0.0 = at origin, 1.0 = arrived

        var delayMinutes: Int { delaySeconds / 60 }
        var isOnTime: Bool { delaySeconds == 0 }

        var delayLabel: String {
            if isOnTime { return "Pünktlich" }
            return "+\(delayMinutes) Min"
        }
    }
}
#endif

// MARK: - Fallback types when ActivityKit is unavailable (e.g. simulator, macOS)

// These empty structs allow the rest of the code to compile on all platforms.
#if !canImport(ActivityKit)
struct TrainLiveActivity {
    struct ContentState: Codable, Hashable {
        var delaySeconds: Int = 0
        var nextStopName: String = ""
        var nextStopDeparture: Date = Date()
        var platform: String? = nil
        var hasPlatformChange: Bool = false
        var progressFraction: Double = 0
        var delayMinutes: Int { delaySeconds / 60 }
        var isOnTime: Bool { delaySeconds == 0 }
        var delayLabel: String { isOnTime ? "Pünktlich" : "+\(delayMinutes) Min" }
    }
}
#endif
