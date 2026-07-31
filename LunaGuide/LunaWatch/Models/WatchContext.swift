import Foundation

/// The cycle context received from the iPhone, used everywhere on the Watch.
struct WatchContext: Codable {

    var phase: String = "Follicular"
    var cycleDay: Int = 1
    var daysUntilPeriod: Int = 28
    var dailyTip: String = "Tap to log how you feel."

    var phaseEmoji: String {
        switch phase {
        case "Menstrual":  return "🌑"
        case "Follicular": return "🌒"
        case "Ovulation":  return "🌕"
        case "Luteal":     return "🌘"
        default:           return "🌙"
        }
    }

    var phaseShort: String {
        switch phase {
        case "Menstrual":  return "Period"
        case "Follicular": return "Foll."
        case "Ovulation":  return "Ovul."
        case "Luteal":     return "Luteal"
        default:           return phase
        }
    }
}
