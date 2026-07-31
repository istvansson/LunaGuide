import SwiftUI
import CoreData

@main
struct LunaGuideApp: App {

    let persistenceController = PersistenceController.shared

    @StateObject private var subscription = SubscriptionManager.shared

    init() {
        let context = PersistenceController.shared.container.viewContext

        AppInitializer.setupInitialUserIfNeeded(context: context)
        RecipeSyncManager.sync(context: context)
        NotificationManager.shared.requestPermission()
        PushManager.shared.requestPermission()
        HealthKitManager.shared.requestAuthorization()
        LunaConfig.validate()
        CrashReporter.start()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(
                    \.managedObjectContext,
                    persistenceController.container.viewContext
                )
                .environmentObject(subscription)
        }
    }
}
