import Foundation

enum ContributionCategory: String, CaseIterable, Identifiable {

    case rest             = "rest"
    case movement         = "movement"
    case nutrition        = "nutrition"
    case heatTherapy      = "heat_therapy"
    case mindfulness      = "mindfulness"
    case supplements      = "supplements"
    case social           = "social"
    case reducedCaffeine  = "reduced_caffeine"
    case hydration        = "hydration"
    case journaling       = "journaling"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .rest:            return "Rest & Sleep"
        case .movement:        return "Light Movement"
        case .nutrition:       return "Nutrition"
        case .heatTherapy:     return "Heat Therapy"
        case .mindfulness:     return "Mindfulness"
        case .supplements:     return "Supplements"
        case .social:          return "Social Connection"
        case .reducedCaffeine: return "Less Caffeine"
        case .hydration:       return "Hydration"
        case .journaling:      return "Journaling"
        }
    }

    var icon: String {
        switch self {
        case .rest:            return "moon.zzz.fill"
        case .movement:        return "figure.walk"
        case .nutrition:       return "leaf.fill"
        case .heatTherapy:     return "flame.fill"
        case .mindfulness:     return "brain.head.profile"
        case .supplements:     return "pills.fill"
        case .social:          return "person.2.fill"
        case .reducedCaffeine: return "cup.and.saucer.fill"
        case .hydration:       return "drop.fill"
        case .journaling:      return "book.fill"
        }
    }
}
