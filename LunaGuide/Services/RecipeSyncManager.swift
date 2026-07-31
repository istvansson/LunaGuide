import Foundation
import CoreData

class RecipeSyncManager {

    static func sync(context: NSManagedObjectContext) {

        // Seed built-in recipes first so the list is never empty
        RecipeSeeder.seedIfNeeded(context: context)

        // Fetch user's diet preference
        let req: NSFetchRequest<UserProfile> = UserProfile.fetchRequest()
        let dietString: String? = (try? context.fetch(req).first)?.dietType
        let diet: DietType = dietString.flatMap { DietType(rawValue: $0) } ?? .omnivore

        // Remove any MealDB-sourced recipes that don't match the current diet
        // before re-syncing, so stale meat recipes aren't cached for vegetarian/vegan users.
        purgeStaleMealDBRecipes(for: diet, context: context)

        // Sync all cycle phases from TheMealDB (free, no API key required)
        let phases = ["Menstrual", "Follicular", "Ovulation", "Luteal"]
        for phase in phases {
            MealDBService.fetchRecipes(phase: phase, diet: diet, context: context)
        }
    }

    // Deletes MealDB-sourced recipes whose dietType doesn't satisfy the current diet.
    private static func purgeStaleMealDBRecipes(for diet: DietType, context: NSManagedObjectContext) {
        let req: NSFetchRequest<Recipe> = Recipe.fetchRequest()
        req.predicate = NSPredicate(format: "source == %@", "mealdb")
        guard let mealDBRecipes = try? context.fetch(req) else { return }

        for recipe in mealDBRecipes {
            let dt = recipe.dietType ?? "omnivore"
            let allowed: Bool
            switch diet {
            case .omnivore:   allowed = true
            case .vegetarian: allowed = (dt == "vegetarian" || dt == "vegan")
            case .vegan:      allowed = (dt == "vegan")
            }
            if !allowed {
                context.delete(recipe)
            }
        }
        try? context.save()
    }
}
