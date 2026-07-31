import CoreData

struct PersistenceController {

    static let shared = PersistenceController()

    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let context = controller.container.viewContext

        // Test User
        let user = UserProfile(context: context)
        user.id = UUID()
        user.birthDate = Date()
        user.cycleLength = 28
        user.periodLength = 5
        user.goal = "tracking"
        user.dietType = "omnivore"

        do {
            try context.save()
        } catch {
            fatalError("Preview error")
        }

        return controller
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "LunaGuideModel")

        if inMemory {
            container.persistentStoreDescriptions.first?.url =
                URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                #if DEBUG
                fatalError("CoreData failed to load: \(error)")
                #else
                // In release, log the error. The app will run degraded (empty data)
                // rather than crash — a forced update or reinstall will recover it.
                print("Critical: CoreData store failed to load: \(error). Data unavailable.")
                #endif
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}
