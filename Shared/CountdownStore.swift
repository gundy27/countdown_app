import Foundation
import WidgetKit

/// Reads and writes the list of countdowns to a shared App Group container so the app and the
/// widget extension see the same data.
final class CountdownStore: ObservableObject {
    static let appGroupID = "group.us.sandboxx.CountdownWidgets"
    private static let storageKey = "countdowns.v1"

    static let shared = CountdownStore()

    @Published private(set) var items: [CountdownItem] = []

    private let defaults: UserDefaults

    init(defaults: UserDefaults? = nil) {
        self.defaults = defaults ?? UserDefaults(suiteName: CountdownStore.appGroupID) ?? .standard
        self.items = load()
    }

    // MARK: - Reading

    /// Loads countdowns directly from shared storage. Used by the widget where an instance
    /// is created per timeline request.
    func load() -> [CountdownItem] {
        guard let data = defaults.data(forKey: Self.storageKey) else { return [] }
        return (try? JSONDecoder().decode([CountdownItem].self, from: data)) ?? []
    }

    func item(with id: UUID) -> CountdownItem? {
        load().first { $0.id == id }
    }

    // MARK: - Mutating (app only)

    func add(_ item: CountdownItem) {
        var current = items
        current.append(item)
        persist(current)
    }

    func update(_ item: CountdownItem) {
        var current = items
        if let index = current.firstIndex(where: { $0.id == item.id }) {
            current[index] = item
            persist(current)
        }
    }

    func delete(at offsets: IndexSet) {
        var current = items
        current.remove(atOffsets: offsets)
        persist(current)
    }

    func delete(id: UUID) {
        let current = items.filter { $0.id != id }
        persist(current)
    }

    private func persist(_ newItems: [CountdownItem]) {
        items = newItems.sorted { $0.targetDate < $1.targetDate }
        if let data = try? JSONEncoder().encode(items) {
            defaults.set(data, forKey: Self.storageKey)
        }
        WidgetCenter.shared.reloadAllTimelines()
    }
}
