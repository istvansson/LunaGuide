import Foundation

enum DietType: String, CaseIterable, Identifiable {

    case omnivore
    case vegetarian
    case vegan

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .omnivore:    return Loc.t("Omnivore")
        case .vegetarian:  return Loc.t("Vegetarian")
        case .vegan:       return Loc.t("Vegan")
        }
    }

    var icon: String {
        switch self {
        case .omnivore:    return "fork.knife"
        case .vegetarian:  return "leaf"
        case .vegan:       return "carrot"
        }
    }
}
