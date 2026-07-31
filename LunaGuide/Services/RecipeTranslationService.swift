import Foundation

/// Translates recipes on demand when online, caching results locally so a
/// translated recipe stays available offline afterwards.
@MainActor
final class RecipeTranslationService {

    static let shared = RecipeTranslationService()

    private let defaults = UserDefaults.standard
    private func cacheKey(id: String, lang: String) -> String { "luna_recipe_tr_\(id)_\(lang)" }

    func translated(
        id: String,
        title: String,
        ingredients: String,
        instructions: String
    ) async -> TranslatedRecipe {

        let lang = LanguageManager.shared.current
        let original = TranslatedRecipe(title: title, ingredients: ingredients, instructions: instructions)

        guard lang != .en else { return original }

        if let cached = loadCached(id: id, lang: lang.rawValue) {
            return cached
        }

        guard LunaConfig.backendConfigured else { return original }

        do {
            let resp: RecipeTranslationResponse = try await BackendService.shared.request(
                path: "/recipes/translate",
                method: "POST",
                body: [
                    "title": title,
                    "ingredients": ingredients,
                    "instructions": instructions,
                    "targetLang": lang.rawValue
                ]
            )
            let result = TranslatedRecipe(
                title: resp.title,
                ingredients: resp.ingredients ?? ingredients,
                instructions: resp.instructions ?? instructions
            )
            saveCached(result, id: id, lang: lang.rawValue)
            return result
        } catch {
            return original
        }
    }

    func cachedOnly(id: String) -> TranslatedRecipe? {
        let lang = LanguageManager.shared.current
        guard lang != .en else { return nil }
        return loadCached(id: id, lang: lang.rawValue)
    }

    private func loadCached(id: String, lang: String) -> TranslatedRecipe? {
        guard let data = defaults.data(forKey: cacheKey(id: id, lang: lang)) else { return nil }
        return try? JSONDecoder().decode(TranslatedRecipe.self, from: data)
    }

    private func saveCached(_ recipe: TranslatedRecipe, id: String, lang: String) {
        if let data = try? JSONEncoder().encode(recipe) {
            defaults.set(data, forKey: cacheKey(id: id, lang: lang))
        }
    }
}

struct TranslatedRecipe: Codable {
    let title: String
    let ingredients: String
    let instructions: String
}

struct RecipeTranslationResponse: Decodable {
    let title: String
    let ingredients: String?
    let instructions: String?
    let cached: Bool?
}
