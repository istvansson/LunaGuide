import Foundation

class CycleTwinMatcher {

    /// Finds the best matching simulated profile for the current user.
    /// Matching logic: same phase first, then closest cycle length, then dominant symptom.
    static func findMatch(
        cycleLength: Int,
        currentPhase: String,
        dominantSymptom: String
    ) -> CycleTwinProfile? {

        let profiles = CycleTwinDatabase.profiles

        // Step 1: Filter by same phase
        let samePhase = profiles.filter {
            $0.currentPhase == currentPhase
        }

        let candidates = samePhase.isEmpty ? profiles : samePhase

        // Step 2: Score by cycle length proximity + symptom match
        let scored = candidates.map { profile -> (CycleTwinProfile, Int) in

            var score = 0

            // Closer cycle length = higher score (max 5 points)
            let lengthDiff = abs(profile.cycleLength - cycleLength)
            score += max(0, 5 - lengthDiff)

            // Matching dominant symptom = bonus
            if profile.dominantSymptom == dominantSymptom {
                score += 3
            }

            return (profile, score)
        }

        // Return best match
        return scored.max { $0.1 < $1.1 }?.0
    }

    /// Returns how many simulated users share the same phase.
    /// Purely illustrative — uses a realistic-looking number based on phase.
    static func communityCount(for phase: String) -> Int {
        switch phase {
        case "Menstrual":   return 12_400
        case "Follicular":  return 18_700
        case "Ovulation":   return 8_300
        case "Luteal":      return 21_900
        default:            return 10_000
        }
    }
}
