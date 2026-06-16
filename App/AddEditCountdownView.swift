import SwiftUI

struct AddEditCountdownView: View {
    @EnvironmentObject private var store: CountdownStore
    @Environment(\.dismiss) private var dismiss

    private let existing: CountdownItem?

    @State private var title: String
    @State private var targetDate: Date
    @State private var emoji: String
    @State private var colorHex: String

    init(existing: CountdownItem? = nil) {
        self.existing = existing
        _title = State(initialValue: existing?.title ?? "")
        _targetDate = State(initialValue: existing?.targetDate ?? Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date())
        _emoji = State(initialValue: existing?.emoji ?? "🎯")
        _colorHex = State(initialValue: existing?.colorHex ?? CountdownPalette.colors[0])
    }

    private var isValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("e.g. Vacation", text: $title)
                }

                Section("Date") {
                    DatePicker("Target", selection: $targetDate, displayedComponents: [.date, .hourAndMinute])
                        .datePickerStyle(.compact)
                }

                Section("Icon") {
                    emojiPicker
                }

                Section("Color") {
                    colorPicker
                }
            }
            .navigationTitle(existing == nil ? "New Countdown" : "Edit Countdown")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save).disabled(!isValid)
                }
            }
        }
    }

    private var emojiPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(CountdownPalette.emojis, id: \.self) { e in
                    Text(e)
                        .font(.system(size: 28))
                        .frame(width: 44, height: 44)
                        .background(
                            Circle().fill(emoji == e ? Color(hex: colorHex).opacity(0.25) : Color.clear)
                        )
                        .overlay(
                            Circle().stroke(emoji == e ? Color(hex: colorHex) : .clear, lineWidth: 2)
                        )
                        .onTapGesture { emoji = e }
                }
            }
            .padding(.vertical, 4)
        }
    }

    private var colorPicker: some View {
        HStack(spacing: 12) {
            ForEach(CountdownPalette.colors, id: \.self) { hex in
                Circle()
                    .fill(Color(hex: hex))
                    .frame(width: 32, height: 32)
                    .overlay(
                        Circle().stroke(.primary, lineWidth: colorHex == hex ? 3 : 0)
                    )
                    .onTapGesture { colorHex = hex }
            }
        }
        .padding(.vertical, 4)
    }

    private func save() {
        let trimmed = title.trimmingCharacters(in: .whitespaces)
        if let existing {
            var updated = existing
            updated.title = trimmed
            updated.targetDate = targetDate
            updated.emoji = emoji
            updated.colorHex = colorHex
            store.update(updated)
        } else {
            store.add(CountdownItem(title: trimmed, targetDate: targetDate, emoji: emoji, colorHex: colorHex))
        }
        dismiss()
    }
}
