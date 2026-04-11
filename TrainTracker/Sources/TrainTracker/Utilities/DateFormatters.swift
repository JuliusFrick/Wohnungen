import Foundation

enum DateFormatters {

    /// "14:15"
    static let time: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        f.locale = Locale(identifier: "de_DE")
        return f
    }()

    /// "Mo, 11.04. 14:15"
    static let dayAndTime: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEE, dd.MM. HH:mm"
        f.locale = Locale(identifier: "de_DE")
        return f
    }()

    /// "11.04.2026"
    static let date: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "dd.MM.yyyy"
        f.locale = Locale(identifier: "de_DE")
        return f
    }()

    static func time(_ date: Date?) -> String {
        guard let date else { return "--:--" }
        return time.string(from: date)
    }
}
