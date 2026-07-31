import Foundation

class InsightEngine {

    static func generate(
        mood: Int,
        energy: Int,
        cramps: Int,
        phase: String,
        memory: AdvancedUserMemory? = nil
    ) -> InsightExplanation {

        // 🌙 LOW ENERGY LOGIC
        if energy <= 2 {
            var reason = lowEnergyReason(phase: phase)

            if let memory, PredictionEngine.predictLowEnergy(memory: memory) {
                reason += " This pattern has appeared frequently in your recent cycles."
            }

            return InsightExplanation(
                title: "Low Energy Detected ⚡",
                message: "Your energy is lower than usual today.",
                reason: reason,
                severity: 2
            )
        }

        // 😔 LOW MOOD
        if mood <= 2 {
            var reason = moodReason(phase: phase)

            if let memory, PredictionEngine.predictMoodDip(memory: memory) {
                reason += " You've shown a similar mood pattern recently."
            }

            return InsightExplanation(
                title: "Mood Shift Detected 🌙",
                message: "You may be feeling more sensitive today.",
                reason: reason,
                severity: 2
            )
        }

        // 💢 CRAMPS
        if cramps >= 3 {
            return InsightExplanation(
                title: "Physical Discomfort 💢",
                message: "Your body shows signs of discomfort.",
                reason: crampsReason(phase: phase),
                severity: 3
            )
        }

        // 🌿 DEFAULT POSITIVE
        return InsightExplanation(
            title: "Balanced State 🌿",
            message: "Your body is in a stable condition.",
            reason: "Your cycle phase supports balance right now.",
            severity: 1
        )
    }

    // MARK: Reasons

    static func lowEnergyReason(phase: String) -> String {
        switch phase {
        case "Menstrual":
            return "During menstruation, energy naturally decreases due to hormonal changes."
        case "Luteal":
            return "In the luteal phase, progesterone may cause fatigue."
        default:
            return "Hormonal fluctuations may affect your energy."
        }
    }

    static func moodReason(phase: String) -> String {
        switch phase {
        case "PMS":
            return "PMS phase can increase emotional sensitivity."
        case "Menstrual":
            return "Hormonal drops can influence mood stability."
        default:
            return "Cycle-related hormone shifts may affect mood."
        }
    }

    static func crampsReason(phase: String) -> String {
        return "Uterine activity and prostaglandins may cause cramps during this phase."
    }
}
