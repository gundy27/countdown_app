import SwiftUI

@main
struct CountdownWidgetsApp: App {
    @StateObject private var store = CountdownStore.shared

    var body: some Scene {
        WindowGroup {
            CountdownListView()
                .environmentObject(store)
        }
    }
}
