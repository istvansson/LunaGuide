import Foundation

class PushContextEngine {

    static func generateMessage(
        daysSinceActive: Int,
        cyclePhase: String
    ) -> (String, String) {

        // 🔥 churn recovery
        if daysSinceActive > 3 {
            return (
                "We miss you 🌙",
                "Your cycle insights are waiting for you."
            )
        }

        // 🌙 PMS phase
        if cyclePhase == "PMS" {
            return (
                "Take care today 🌙",
                "Your body may need extra rest right now."
            )
        }

        // 🌿 default
        return (
            "Your daily insight is ready 🧠",
            "Check your cycle update."
        )
    }
}
