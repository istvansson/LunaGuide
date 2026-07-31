import Foundation

class GroceryService {

    static func generateList(recipes: [Recipe]) -> [String] {

        var ingredients: Set<String> = []

        for recipe in recipes {

            let items = recipe.ingredients?
                .components(separatedBy: ",") ?? []

            for item in items {
                ingredients.insert(
                    item.trimmingCharacters(in: .whitespaces)
                )
            }
        }

        return Array(ingredients).sorted()
    }
}
