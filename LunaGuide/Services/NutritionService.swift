import Foundation

class NutritionService {

    static func recommendedFoods(phase: String, diet: DietType) -> [String] {

        switch phase {
        case "Menstrual":
            return menstrualFoods(diet: diet)
        case "Luteal":
            return lutealFoods(diet: diet)
        default:
            return defaultFoods(diet: diet)
        }
    }

    // MARK: Menstrual

    static func menstrualFoods(diet: DietType) -> [String] {
        switch diet {
        case .omnivore:
            return [Loc.t("Spinach"), Loc.t("Red meat"), Loc.t("Eggs")]
        case .vegetarian:
            return [Loc.t("Spinach"), Loc.t("Lentils"), Loc.t("Eggs")]
        case .vegan:
            return [Loc.t("Spinach"), Loc.t("Lentils"), Loc.t("Tofu")]
        }
    }

    // MARK: Luteal

    static func lutealFoods(diet: DietType) -> [String] {
        switch diet {
        case .omnivore:
            return [Loc.t("Chicken"), Loc.t("Banana"), Loc.t("Oats")]
        case .vegetarian:
            return [Loc.t("Greek yogurt"), Loc.t("Banana"), Loc.t("Oats")]
        case .vegan:
            return [Loc.t("Plant yogurt"), Loc.t("Banana"), Loc.t("Oats")]
        }
    }

    static func defaultFoods(diet: DietType) -> [String] {
        return [Loc.t("Vegetables"), Loc.t("Whole grains")]
    }
}
