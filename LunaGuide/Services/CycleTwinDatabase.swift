import Foundation

/// Simulated anonymous profiles used for Cycle Twin matching.
/// These are realistic composites — not real people.
/// When a backend is added later, this gets replaced by a remote fetch.
class CycleTwinDatabase {

    static let profiles: [CycleTwinProfile] = [

        // ─── Short cycles (21–24 days) ───────────────────────────────

        CycleTwinProfile(
            anonymousLabel: "Luna #2847",
            cycleLength: 22,
            dominantSymptom: "cramps",
            currentPhase: "Menstrual",
            todayTip: "Short cycles often mean a shorter luteal phase. Iron-rich foods help a lot today.",
            commonExperiences: [
                "Stronger cramps than average in the first 2 days",
                "Energy rebounds quickly after day 3",
                "Often feels cold during menstruation"
            ]
        ),

        CycleTwinProfile(
            anonymousLabel: "Luna #1193",
            cycleLength: 23,
            dominantSymptom: "bloating",
            currentPhase: "Luteal",
            todayTip: "Bloating in the luteal phase is very common with shorter cycles. Reduce salt and try magnesium.",
            commonExperiences: [
                "Bloating peaks 3–4 days before period",
                "Sleep quality drops in the last week",
                "Chocolate cravings are real"
            ]
        ),

        // ─── Average cycles (25–30 days) ─────────────────────────────

        CycleTwinProfile(
            anonymousLabel: "Luna #5521",
            cycleLength: 28,
            dominantSymptom: "energy",
            currentPhase: "Follicular",
            todayTip: "Follicular phase energy is your superpower. Many people like you feel most creative and social now.",
            commonExperiences: [
                "Best workouts happen in the follicular phase",
                "Social confidence peaks around ovulation",
                "Mood is noticeably more stable than luteal"
            ]
        ),

        CycleTwinProfile(
            anonymousLabel: "Luna #3304",
            cycleLength: 28,
            dominantSymptom: "mood",
            currentPhase: "Luteal",
            todayTip: "Progesterone in the luteal phase can increase emotional sensitivity. This is biology, not weakness.",
            commonExperiences: [
                "Irritability spikes 5–7 days before period",
                "Wants more alone time in this phase",
                "Sleep feels less restorative"
            ]
        ),

        CycleTwinProfile(
            anonymousLabel: "Luna #7782",
            cycleLength: 30,
            dominantSymptom: "cramps",
            currentPhase: "Menstrual",
            todayTip: "Heat therapy and gentle movement reduce cramp intensity more than rest alone.",
            commonExperiences: [
                "Day 2 is always the hardest",
                "Cravings for warm food",
                "Needs more sleep than usual"
            ]
        ),

        // ─── Longer cycles (31–35 days) ──────────────────────────────

        CycleTwinProfile(
            anonymousLabel: "Luna #9014",
            cycleLength: 33,
            dominantSymptom: "energy",
            currentPhase: "Ovulation",
            todayTip: "Longer cycles often mean a longer fertile window. Energy peaks later than average — use it.",
            commonExperiences: [
                "Ovulation symptoms are more noticeable than average",
                "The follicular phase feels long but productive",
                "Luteal phase fatigue hits harder after day 20"
            ]
        ),

        CycleTwinProfile(
            anonymousLabel: "Luna #4456",
            cycleLength: 35,
            dominantSymptom: "bloating",
            currentPhase: "Luteal",
            todayTip: "With a 35-day cycle, the luteal phase can feel very long. Magnesium and B6 help many people.",
            commonExperiences: [
                "Period often feels overdue by day 30",
                "Bloating starts early in the luteal phase",
                "Mood stabilizes quickly once period starts"
            ]
        ),

        // ─── Perimenopause / irregular ────────────────────────────────

        CycleTwinProfile(
            anonymousLabel: "Luna #6631",
            cycleLength: 28,
            dominantSymptom: "mood",
            currentPhase: "Luteal",
            todayTip: "Hormonal shifts in perimenopause can intensify PMS symptoms. Tracking helps identify your new normal.",
            commonExperiences: [
                "Cycles becoming less predictable",
                "Sleep disruptions more frequent",
                "Mood swings feel more intense than before"
            ]
        ),

        CycleTwinProfile(
            anonymousLabel: "Luna #8820",
            cycleLength: 26,
            dominantSymptom: "energy",
            currentPhase: "Follicular",
            todayTip: "Even in perimenopause, the follicular phase often brings an energy window. Use it intentionally.",
            commonExperiences: [
                "Good days feel really good",
                "Energy windows are shorter than before",
                "Hydration makes a bigger difference now"
            ]
        )
    ]
}
