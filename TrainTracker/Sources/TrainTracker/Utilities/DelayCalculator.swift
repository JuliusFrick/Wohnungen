import SwiftUI

enum DelayCalculator {

    // MARK: - Labels

    /// "+5 Min", "Pünktlich", "+1 Min"
    static func delayLabel(seconds: Int) -> String {
        if seconds == 0 { return "Pünktlich" }
        let minutes = seconds / 60
        return minutes > 0 ? "+\(minutes) Min" : "\(minutes) Min"
    }

    // MARK: - Colors

    static func delayColor(seconds: Int) -> Color {
        switch seconds {
        case ..<60:   return .green
        case 60..<300: return .orange
        default:       return .red
        }
    }

    // MARK: - SF Symbols

    static func delaySymbol(seconds: Int) -> String {
        switch seconds {
        case ..<60:    return "checkmark.circle.fill"
        case 60..<300: return "clock.badge.exclamationmark.fill"
        default:       return "exclamationmark.triangle.fill"
        }
    }

    // MARK: - Countdown

    /// "in 12 Min", "in 4 Min 32 s", "Abgefahren"
    static func countdown(from now: Date, to target: Date) -> String {
        let diff = target.timeIntervalSince(now)
        if diff < 0 { return "Abgefahren" }
        let total   = Int(diff)
        let hours   = total / 3600
        let minutes = (total % 3600) / 60
        let seconds = total % 60
        if hours > 0   { return "in \(hours) h \(minutes) min" }
        if minutes > 0 { return "in \(minutes) Min" }
        return "in \(seconds) s"
    }

    /// Short version for card chip: "12 Min", "Abgefahren"
    static func countdownShort(from now: Date, to target: Date) -> String {
        let diff = target.timeIntervalSince(now)
        if diff < 0 { return "Abgefahren" }
        let total   = Int(diff)
        let hours   = total / 3600
        let minutes = (total % 3600) / 60
        if hours > 0   { return "\(hours) h \(minutes) min" }
        if minutes > 0 { return "\(minutes) Min" }
        return "< 1 Min"
    }

    // MARK: - Progress

    /// 0.0–1.0 progress fraction along the route
    static func progressFraction(departure: Date, arrival: Date, now: Date) -> Double {
        let total   = arrival.timeIntervalSince(departure)
        let elapsed = now.timeIntervalSince(departure)
        guard total > 0 else { return 0 }
        return max(0, min(1, elapsed / total))
    }
}
