import Foundation

/// A simulated "cycle twin" — a anonymized profile that matches the current user's cycle.
struct CycleTwinProfile: Identifiable {

    let id = UUID()

    /// Display label shown to the user — never a real name.
    let anonymousLabel: String

    let cycleLength: Int

    let dominantSymptom: String

    let currentPhase: String

    let todayTip: String

    let commonExperiences: [String]
}
