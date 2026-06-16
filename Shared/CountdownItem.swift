import Foundation
import SwiftUI

/// A single named countdown to a target date. Shared between the app and the widget extension.
struct CountdownItem: Codable, Identifiable, Hashable {
    var id: UUID
    var title: String
    var targetDate: Date
    var emoji: String
    /// Stored as a hex string so it round-trips cleanly through Codable / App Group storage.
    var colorHex: String

    init(
        id: UUID = UUID(),
        title: String,
        targetDate: Date,
        emoji: String = "🎯",
        colorHex: String = "FF375F"
    ) {
        self.id = id
        self.title = title
        self.targetDate = targetDate
        self.emoji = emoji
        self.colorHex = colorHex
    }

    /// True once the target date has passed.
    var isFinished: Bool {
        targetDate <= Date()
    }

    var color: Color {
        Color(hex: colorHex)
    }

    /// Whole days remaining (clamped at 0). Useful for compact widget layouts.
    var daysRemaining: Int {
        let start = Calendar.current.startOfDay(for: Date())
        let end = Calendar.current.startOfDay(for: targetDate)
        let days = Calendar.current.dateComponents([.day], from: start, to: end).day ?? 0
        return max(0, days)
    }
}

extension CountdownItem {
    /// Sample data used for widget previews / placeholders.
    static let sample = CountdownItem(
        title: "New Year",
        targetDate: Calendar.current.date(byAdding: .day, value: 42, to: Date()) ?? Date(),
        emoji: "🎉",
        colorHex: "0A84FF"
    )

    static let samples: [CountdownItem] = [
        CountdownItem(title: "New Year", targetDate: Calendar.current.date(byAdding: .day, value: 42, to: Date()) ?? Date(), emoji: "🎉", colorHex: "0A84FF"),
        CountdownItem(title: "Vacation", targetDate: Calendar.current.date(byAdding: .day, value: 12, to: Date()) ?? Date(), emoji: "🏝️", colorHex: "FF9F0A"),
        CountdownItem(title: "Birthday", targetDate: Calendar.current.date(byAdding: .hour, value: 5, to: Date()) ?? Date(), emoji: "🎂", colorHex: "BF5AF2")
    ]
}

extension Color {
    /// Create a Color from a 6-digit RRGGBB hex string. Falls back to gray on bad input.
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
        var value: UInt64 = 0
        guard cleaned.count == 6, Scanner(string: cleaned).scanHexInt64(&value) else {
            self = .gray
            return
        }
        let r = Double((value >> 16) & 0xFF) / 255.0
        let g = Double((value >> 8) & 0xFF) / 255.0
        let b = Double(value & 0xFF) / 255.0
        self = Color(.sRGB, red: r, green: g, blue: b, opacity: 1.0)
    }
}

/// A small palette the user can pick from when creating a countdown.
enum CountdownPalette {
    static let colors: [String] = [
        "FF375F", // red/pink
        "FF9F0A", // orange
        "FFD60A", // yellow
        "30D158", // green
        "0A84FF", // blue
        "5E5CE6", // indigo
        "BF5AF2"  // purple
    ]

    static let emojis: [String] = ["🎯", "🎉", "🎂", "🏝️", "✈️", "💍", "🎓", "🏁", "❤️", "🚀", "📦", "⏰"]
}
