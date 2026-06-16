import WidgetKit
import SwiftUI
import AppIntents

struct CountdownEntry: TimelineEntry {
    let date: Date
    let item: CountdownItem?
}

struct CountdownProvider: AppIntentTimelineProvider {
    typealias Entry = CountdownEntry
    typealias Intent = SelectCountdownIntent

    func placeholder(in context: Context) -> CountdownEntry {
        CountdownEntry(date: Date(), item: .sample)
    }

    func snapshot(for configuration: SelectCountdownIntent, in context: Context) async -> CountdownEntry {
        CountdownEntry(date: Date(), item: resolve(configuration))
    }

    func timeline(for configuration: SelectCountdownIntent, in context: Context) async -> Timeline<CountdownEntry> {
        let now = Date()
        guard let item = resolve(configuration) else {
            return Timeline(entries: [CountdownEntry(date: now, item: nil)], policy: .after(now.addingTimeInterval(3600)))
        }

        var entries: [CountdownEntry] = [CountdownEntry(date: now, item: item)]

        // Daily refreshes so the "days remaining" number stays accurate, capped to ~2 weeks.
        let cal = Calendar.current
        var cursor = cal.startOfDay(for: now)
        let horizon = min(item.targetDate, cal.date(byAdding: .day, value: 14, to: now) ?? item.targetDate)
        while let next = cal.date(byAdding: .day, value: 1, to: cursor), next < horizon {
            entries.append(CountdownEntry(date: next, item: item))
            cursor = next
        }

        // Flip to the "Done" state exactly at the target date.
        if item.targetDate > now {
            entries.append(CountdownEntry(date: item.targetDate, item: item))
        }

        return Timeline(entries: entries, policy: .atEnd)
    }

    /// Picks the configured countdown, falling back to the soonest stored one.
    private func resolve(_ configuration: SelectCountdownIntent) -> CountdownItem? {
        let items = CountdownStore.shared.load()
        if let id = configuration.countdown?.id, let match = items.first(where: { $0.id == id }) {
            return match
        }
        return items.min(by: { $0.targetDate < $1.targetDate })
    }
}

struct CountdownWidget: Widget {
    let kind = "CountdownWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: SelectCountdownIntent.self, provider: CountdownProvider()) { entry in
            CountdownWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Countdown")
        .description("Count down to a date you care about.")
        .supportedFamilies([
            .systemSmall, .systemMedium, .systemLarge,
            .accessoryCircular, .accessoryRectangular, .accessoryInline
        ])
    }
}
