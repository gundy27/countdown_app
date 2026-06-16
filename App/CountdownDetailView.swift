import SwiftUI

struct CountdownDetailView: View {
    let item: CountdownItem
    var onEdit: () -> Void

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            Text(item.emoji)
                .font(.system(size: 72))

            Text(item.title)
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)

            TimelineView(.periodic(from: .now, by: 1)) { context in
                let r = RemainingComponents.between(context.date, and: item.targetDate)
                if r.isFinished {
                    VStack(spacing: 8) {
                        Text("Done")
                            .font(.system(size: 56, weight: .bold, design: .rounded))
                            .foregroundStyle(item.color)
                        Text("Reached \(item.targetDate.mediumDateLabel)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    componentsView(r)
                }
            }

            Text(item.targetDate.formatted(date: .complete, time: .shortened))
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Spacer()
        }
        .padding()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit", action: onEdit)
            }
        }
    }

    private func componentsView(_ r: RemainingComponents) -> some View {
        HStack(spacing: 14) {
            unit(r.days, "DAYS")
            unit(r.hours, "HRS")
            unit(r.minutes, "MIN")
            unit(r.seconds, "SEC")
        }
    }

    private func unit(_ value: Int, _ label: String) -> some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(.system(size: 40, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(item.color)
            Text(label)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .frame(minWidth: 64)
        .padding(.vertical, 12)
        .background(item.color.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
    }
}
