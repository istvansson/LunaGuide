import Foundation

// MARK: - Filter response (list of meals in a category)

struct MealDBFilterResponse: Codable {
    let meals: [MealDBFilterItem]?
}

struct MealDBFilterItem: Codable {
    let idMeal: String
    let strMeal: String
}

// MARK: - Detail response

struct MealDBDetailResponse: Decodable {
    let meals: [MealDBMeal]?
}

// Uses a dynamic CodingKey to extract strIngredient1-20 / strMeasure1-20
// without listing 40 explicit Codable properties.
struct MealDBMeal: Decodable {

    let idMeal: String
    let strMeal: String
    let strInstructions: String?
    let ingredientsList: String

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: MealDBDynamicKey.self)
        idMeal          = try c.decode(String.self, forKey: MealDBDynamicKey("idMeal"))
        strMeal         = try c.decode(String.self, forKey: MealDBDynamicKey("strMeal"))
        strInstructions = try? c.decode(String.self, forKey: MealDBDynamicKey("strInstructions"))

        var list: [String] = []
        for i in 1...20 {
            let ing = (try? c.decode(String.self, forKey: MealDBDynamicKey("strIngredient\(i)")))?
                .trimmingCharacters(in: .whitespaces) ?? ""
            guard !ing.isEmpty else { continue }
            let meas = (try? c.decode(String.self, forKey: MealDBDynamicKey("strMeasure\(i)")))?
                .trimmingCharacters(in: .whitespaces) ?? ""
            list.append(meas.isEmpty ? ing : "\(meas) \(ing)")
        }
        ingredientsList = list.joined(separator: "\n")
    }
}

struct MealDBDynamicKey: CodingKey {
    var stringValue: String
    init(_ s: String) { stringValue = s }
    init?(stringValue: String) { self.stringValue = stringValue }
    var intValue: Int? { nil }
    init?(intValue: Int) { nil }
}
