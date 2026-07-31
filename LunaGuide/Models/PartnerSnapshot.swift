import Foundation

struct PartnerSnapshot: Codable {

    let phase: String
    let phaseEmoji: String
    let partnerTip: String
    let energyLevel: String
    let phaseDescription: String
    let timestamp: Date

    static func defaultDescription(for phase: String) -> String {
        switch phase {
        case "Menstrual":  return "Rest and warmth help most right now."
        case "Follicular": return "Energy is building — a good time for plans together."
        case "Ovulation":  return "Feeling sociable and energetic today."
        case "Luteal":     return "May need more quiet time and understanding."
        default:           return "Listen and be present."
        }
    }

    static func emoji(for phase: String) -> String {
        switch phase {
        case "Menstrual":  return "🌑"
        case "Follicular": return "🌱"
        case "Ovulation":  return "🌕"
        case "Luteal":     return "🍂"
        default:           return "🌙"
        }
    }

    static func build(phase: String, energyScore: Int) -> PartnerSnapshot {

        let energyLabel: String
        switch energyScore {
        case 4...5: energyLabel = "High"
        case 3:     energyLabel = "Moderate"
        default:    energyLabel = "Low"
        }

        let tips: [String: [String]] = [
            "Menstrual": [
                "A hot water bottle or warm tea goes a long way today.",
                "She might need quiet time and comfort food — offer, don't push.",
                "Gentle presence is more valuable than fixes right now."
            ],
            "Follicular": [
                "Great time to make plans or try something new together.",
                "She's likely feeling more outgoing — suggest that thing you've been putting off.",
                "Energy is building — enthusiasm is contagious right now."
            ],
            "Ovulation": [
                "Social and confident today — enjoy it together.",
                "Communication flows more easily in this phase.",
                "A good day for important conversations."
            ],
            "Luteal": [
                "Less is more today — fewer plans, more presence.",
                "She might be harder on herself than usual. Gentle reassurance helps.",
                "Help with small practical things without being asked."
            ]
        ]

        let tip = tips[phase]?.randomElement()
            ?? "Be present and listen — that's usually enough."

        return PartnerSnapshot(
            phase: phase,
            phaseEmoji: emoji(for: phase),
            partnerTip: tip,
            energyLevel: energyLabel,
            phaseDescription: defaultDescription(for: phase),
            timestamp: Date()
        )
    }
}
