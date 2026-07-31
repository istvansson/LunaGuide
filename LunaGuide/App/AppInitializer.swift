import Foundation
import CoreData

class AppInitializer {

    /// Creates a default UserProfile only if none exists yet.
    /// After onboarding runs, the profile already exists with real data
    /// so this becomes a no-op.
    static func setupInitialUserIfNeeded(context: NSManagedObjectContext) {

        let request: NSFetchRequest<UserProfile> = UserProfile.fetchRequest()

        do {
            let count = try context.count(for: request)

            // Profile already exists — onboarding data is in place, do nothing.
            guard count == 0 else { return }

            // First launch before onboarding runs (shouldn't normally happen
            // but acts as a safety net).
            let user = UserProfile(context: context)
            user.id = UUID()
            user.birthDate = Date()
            user.cycleLength = 28
            user.periodLength = 5
            user.goal = "tracking"
            user.dietType = "omnivore"

            try context.save()

        } catch {
            print("AppInitializer error:", error)
        }
    }
}
