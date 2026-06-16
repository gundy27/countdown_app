import Foundation

/// Remaining time broken into day/hour/minute/second components, clamped at zero.
struct RemainingComponents {
    var days: Int
    var hours: Int
    var minutes: Int
    var seconds: Int
    var isFinished: Bool

    static func between(_ now: Date, and target: Date) -> RemainingComponents {
        if target <= now {
            return RemainingComponents(days: 0, hours: 0, minutes: 0, seconds: 0, isFinished: true)
        }
        let parts = Calendar.current.dateComponents([.day, .hour, .minute, .second], from: now, to: target)
        return RemainingComponents(
            days: max(0, parts.day ?? 0),
            hours: max(0, parts.hour ?? 0),
            minutes: max(0, parts.minute ?? 0),
            seconds: max(0, parts.second ?? 0),
            isFinished: false
        )
    }

    /// e.g. "12d 03:45:09" or "03:45:09" when under a day.
    var clockString: String {
        let hms = String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        return days > 0 ? "\(days)d \(hms)" : hms
    }

    /// e.g. "12 days 3 hrs" — compact, no seconds. Good for small surfaces.
    var compactString: String {
        if isFinished { return "Done" }
        if days > 0 { return "\(days)d \(hours)h" }
        if hours > 0 { return "\(hours)h \(minutes)m" }
        return "\(minutes)m \(seconds)s"
    }
}

extension Date {
    /// Localized "Mon, Jan 5, 2026" style label for the target date.
    var mediumDateLabel: String {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .none
        return f.string(from: self)
    }
}
