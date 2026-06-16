import SwiftUI

struct CountdownListView: View {
    @EnvironmentObject private var store: CountdownStore
    @State private var editingItem: CountdownItem?
    @State private var showingAdd = false

    var body: some View {
        NavigationStack {
            Group {
                if store.items.isEmpty {
                    emptyState
                } else {
                    list
                }
            }
            .navigationTitle("Countdowns")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAdd = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddEditCountdownView()
            }
            .sheet(item: $editingItem) { item in
                AddEditCountdownView(existing: item)
            }
        }
    }

    private var list: some View {
        List {
            ForEach(store.items) { item in
                NavigationLink {
                    CountdownDetailView(item: item) {
                        editingItem = item
                    }
                } label: {
                    CountdownRow(item: item)
                }
                .swipeActions {
                    Button(role: .destructive) {
                        store.delete(id: item.id)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                    Button {
                        editingItem = item
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }
                    .tint(.blue)
                }
            }
            .onDelete { store.delete(at: $0) }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No Countdowns", systemImage: "timer")
        } description: {
            Text("Add a countdown to a date and track it here and on your home & lock screen widgets.")
        } actions: {
            Button("Add Countdown") { showingAdd = true }
                .buttonStyle(.borderedProminent)
        }
    }
}

/// One row in the list with a live-ticking remaining time.
struct CountdownRow: View {
    let item: CountdownItem

    var body: some View {
        HStack(spacing: 14) {
            Text(item.emoji)
                .font(.system(size: 34))
                .frame(width: 46, height: 46)
                .background(item.color.opacity(0.18), in: RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 3) {
                Text(item.title)
                    .font(.headline)
                Text(item.targetDate.mediumDateLabel)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            TimelineView(.periodic(from: .now, by: 1)) { context in
                let r = RemainingComponents.between(context.date, and: item.targetDate)
                if r.isFinished {
                    Text("Done")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(item.color)
                } else {
                    Text(r.compactString)
                        .font(.system(.subheadline, design: .rounded).weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(item.color)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
