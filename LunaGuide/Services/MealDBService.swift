import Foundation
import CoreData

// TheMealDB — free, open-source recipe database. No API key required.
// Docs: https://www.themealdb.com/api.php
class MealDBService {

    private static let base = "https://www.themealdb.com/api/json/v1/1"

    // MARK: - Public entry point

    static func fetchRecipes(phase: String, diet: DietType, context: NSManagedObjectContext) {
        Task {
            for category in categories(forPhase: phase, diet: diet) {
                await fetchCategory(category, phase: phase, diet: diet, context: context)
            }
        }
    }

    // MARK: - Category selection

    private static func categories(forPhase phase: String, diet: DietType) -> [String] {
        switch diet {
        case .vegan:      return ["Vegan"]
        case .vegetarian: return ["Vegetarian", "Pasta"]
        case .omnivore:
            switch phase {
            case "Menstrual":   return ["Seafood", "Lamb"]
            case "Follicular":  return ["Chicken", "Beef"]
            case "Ovulation":   return ["Seafood", "Chicken"]
            case "Luteal":      return ["Pasta", "Breakfast"]
            default:            return ["Miscellaneous"]
            }
        }
    }

    // MARK: - Fetch category then fetch details

    private static func fetchCategory(
        _ category: String,
        phase: String,
        diet: DietType,
        context: NSManagedObjectContext
    ) async {
        guard let url = URL(string: "\(base)/filter.php?c=\(category)") else { return }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(MealDBFilterResponse.self, from: data)
            let ids = (response.meals ?? []).prefix(5).map(\.idMeal)
            for id in ids {
                await fetchDetail(id: id, phase: phase, diet: diet, context: context)
            }
        } catch {
            print("MealDB [\(category)] fetch error:", error)
        }
    }

    private static func fetchDetail(
        id: String,
        phase: String,
        diet: DietType,
        context: NSManagedObjectContext
    ) async {
        guard let url = URL(string: "\(base)/lookup.php?i=\(id)") else { return }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(MealDBDetailResponse.self, from: data)
            guard let meal = response.meals?.first else { return }
            await MainActor.run { saveMeal(meal, phase: phase, diet: diet, context: context) }
        } catch {
            print("MealDB detail error:", error)
        }
    }

    // MARK: - CoreData persistence (deduplicates by title)

    private static func saveMeal(
        _ meal: MealDBMeal,
        phase: String,
        diet: DietType,
        context: NSManagedObjectContext
    ) {
        let req: NSFetchRequest<Recipe> = Recipe.fetchRequest()
        req.predicate = NSPredicate(format: "title == %@", meal.strMeal)
        guard (try? context.count(for: req)) == 0 else { return }

        let recipe = Recipe(context: context)
        recipe.id           = UUID()
        recipe.title        = meal.strMeal
        recipe.name         = meal.strMeal
        recipe.phase        = phase
        recipe.dietType     = diet.rawValue
        recipe.ingredients  = meal.ingredientsList
        recipe.instructions = meal.strInstructions ?? ""
        recipe.source       = "mealdb"
        recipe.isFavorite   = false

        try? context.save()
    }
}
