import Foundation

struct SharedGroceryItem: Identifiable, Codable {

    let id: String
    let name: String
    let isChecked: Bool
    let addedBy: String
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case isChecked  = "is_checked"
        case addedBy    = "added_by"
        case createdAt  = "created_at"
    }
}

struct GroceryListResponse: Decodable {
    let items: [SharedGroceryItem]
}

struct GroceryItemResponse: Decodable {
    let item: SharedGroceryItem
}

struct PhoneResponse: Decodable {
    let phone: String?
}
