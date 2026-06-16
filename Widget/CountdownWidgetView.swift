import WidgetKit
import SwiftUI

struct CountdownWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: CountdownEntry

    var body: some View {
        if let item = entry.item {
            content(for: item)
                .widgetAccentable()
        } else {
            emptyView
        }
    }

    @ViewBuilder
    private func content(for item: CountdownItem) -> some View {
        switch family {
        case .accessoryInline:
            inlineView(item)
        case .accessoryCircular:
            circularView(item)
        case .accessoryRectangular:
            rectangularView(item)
        case .systemMedium:
            mediumView(item)
        case .systemLarge:
            largeView(item)
        default:
            smallView(item)
        }
    }

    // Remaining components computed from this entry's date.
    private func remaining(_ item: CountdownItem) -> RemainingComponents {
        RemainingComponents.between(entry.date, and: item.targetDate)
    }

    /// Live HH:MM:SS that ticks without timeline reloads — used within the final 24 hours.
    private func liveTimer(_ item: CountdownItem) -> some View {
        Text(timerInterval: entry.date...item.targetDate, countsDown: true)
            .monospacedDigit()
            .multilineTextAlignment(.center)
    }

    // MARK: - Home screen

    private func smallView(_ item: CountdownItem) -> some View {
        let r = remaining(item)
        return VStack(spacing: 4) {
            Text(item.emoji).font(.system(size: 30))
            if r.isFinished {
                Text("Done").font(.title2.bold()).foregroundStyle(item.color)
            } else if r.days >= 1 {
                Text("\(r.days)").font(.system(size: 44, weight: .bold, design: .rounded)).foregroundStyle(item.color)
                Text(r.days == 1 ? "day left" : "days left").font(.caption2).foregroundStyle(.secondary)
            } else {
                liveTimer(item).font(.system(size: 22, weight: .bold, design: .rounded)).foregroundStyle(item.color)
            }
            Text(item.title).font(.caption.weight(.medium)).lineLimit(1)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func mediumView(_ item: CountdownItem) -> some View {
        let r = remaining(item)
        return HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text("\(item.emoji)  \(item.title)").font(.headline).lineLimit(2)
                Text(item.targetDate.mediumDateLabel).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(spacing: 2) {
                if r.isFinished {
                    Text("Done").font(.title.bold()).foregroundStyle(item.color)
                } else if r.days >= 1 {
                    Text("\(r.days)").font(.system(size: 52, weight: .bold, design: .rounded)).foregroundStyle(item.color)
                    Text(r.days == 1 ? "day left" : "days left").font(.caption2).foregroundStyle(.secondary)
                } else {
                    liveTimer(item).font(.system(size: 30, weight: .bold, design: .rounded)).foregroundStyle(item.color)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func largeView(_ item: CountdownItem) -> some View {
        let r = remaining(item)
        return VStack(spacing: 14) {
            Text(item.emoji).font(.system(size: 56))
            Text(item.title).font(.title.bold()).multilineTextAlignment(.center).lineLimit(2)
            if r.isFinished {
                Text("Done").font(.system(size: 60, weight: .bold, design: .rounded)).foregroundStyle(item.color)
            } else if r.days >= 1 {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("\(r.days)").font(.system(size: 72, weight: .bold, design: .rounded)).foregroundStyle(item.color)
                    Text(r.days == 1 ? "day" : "days").font(.title3).foregroundStyle(.secondary)
                }
            } else {
                liveTimer(item).font(.system(size: 46, weight: .bold, design: .rounded)).foregroundStyle(item.color)
            }
            Text(item.targetDate.formatted(date: .complete, time: .shortened))
                .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Lock screen

    private func inlineView(_ item: CountdownItem) -> some View {
        let r = remaining(item)
        return Group {
            if r.isFinished {
                Text("\(item.title): Done")
            } else if r.days >= 1 {
                Text("\(item.title): \(r.days)d")
            } else {
                Text("\(item.title): \(r.compactString)")
            }
        }
    }

    private func circularView(_ item: CountdownItem) -> some View {
        let r = remaining(item)
        return VStack(spacing: 0) {
            if r.isFinished {
                Image(systemName: "checkmark").font(.title3.bold())
            } else if r.days >= 1 {
                Text("\(r.days)").font(.system(size: 24, weight: .bold, design: .rounded))
                Text("days").font(.system(size: 9))
            } else {
                Text("\(r.hours)").font(.system(size: 24, weight: .bold, design: .rounded))
                Text("hrs").font(.system(size: 9))
            }
        }
    }

    private func rectangularView(_ item: CountdownItem) -> some View {
        let r = remaining(item)
        return VStack(alignment: .leading, spacing: 2) {
            Text("\(item.emoji) \(item.title)").font(.headline).lineLimit(1)
            if r.isFinished {
                Text("Done").font(.title3.bold())
            } else if r.days >= 1 {
                Text("\(r.days) \(r.days == 1 ? "day" : "days") left").font(.title3.bold())
            } else {
                liveTimer(item).font(.title3.bold())
            }
        }
    }

    private var emptyView: some View {
        VStack(spacing: 6) {
            Image(systemName: "timer").font(.title)
            Text("Add a countdown").font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
