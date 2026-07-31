import Foundation
import Combine
import CoreData

class FilteredRecipeViewModel: ObservableObject {

    @Published var filteredRecipes: [Recipe] = []

    func filterRecipes(
        phase: String,
        diet: DietType,
        context: NSManagedObjectContext
    ) {
        let request: NSFetchRequest<Recipe> = Recipe.fetchRequest()

        request.predicate = NSPredicate(
            format: "phase == %@ AND dietType == %@",
            phase,
            diet.rawValue
        )

        do {
            filteredRecipes = try context.fetch(request)
        } catch {
            print("Filter error:", error)
        }
    }
}
