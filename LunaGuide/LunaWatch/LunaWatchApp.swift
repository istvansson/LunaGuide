import SwiftUI

@main
struct LunaWatchApp: App {

    @StateObject private var store = WatchStore.shared

    var body: some Scene {
        WindowGroup {
            WatchMainView()
                .environmentObject(store)
        }
    }
}
