import AppIntents
import WidgetKit

/// App Intents entity wrapping a stored countdown, used to populate the widget's
/// configuration picker so each placed widget can target a specific countdown.
struct CountdownEntity: AppEntity {
    let id: UUID
    let title: String

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Countdown"
    static var defaultQuery = CountdownQuery()

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(title)")
    }
}

struct CountdownQuery: EntityQuery {
    func entities(for identifiers: [UUID]) async throws -> [CountdownEntity] {
        let items = CountdownStore.shared.load()
        return items
            .filter { identifiers.contains($0.id) }
            .map { CountdownEntity(id: $0.id, title: "\($0.emoji) \($0.title)") }
    }

    func suggestedEntities() async throws -> [CountdownEntity] {
        CountdownStore.shared.load().map { CountdownEntity(id: $0.id, title: "\($0.emoji) \($0.title)") }
    }

    func defaultResult() async -> CountdownEntity? {
        try? await suggestedEntities().first
    }
}

/// The configuration the user edits via long-press → Edit Widget.
struct SelectCountdownIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Select Countdown"
    static var description = IntentDescription("Choose which countdown this widget displays.")

    @Parameter(title: "Countdown")
    var countdown: CountdownEntity?
}
