import Foundation

struct RecipeDTO: Codable {

    let name: String
    let dietType: String
    let phase: String

    let ingredients: String
    let instructions: String
}
