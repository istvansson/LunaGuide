import Foundation

class CycleCalculator {

    static func calculateCycleDay(lastPeriodStart: Date) -> Int {

        let calendar = Calendar.current
        let startOfPeriod = calendar.startOfDay(for: lastPeriodStart)
        let startOfToday = calendar.startOfDay(for: Date())

        let days = calendar.dateComponents(
            [.day],
            from: startOfPeriod,
            to: startOfToday
        ).day ?? 0

        return days + 1
    }

    /// Returns the current cycle phase scaled to the user's actual cycle and period lengths.
    /// Luteal phase is medically fixed at ~14 days before next period; follicular
    /// phase expands or contracts to fill the gap between menstruation and ovulation.
    static func calculatePhase(
        cycleDay: Int,
        cycleLength: Int = 28,
        periodLength: Int = 5
    ) -> String {

        // Ovulation is always approximately 14 days before the next period
        let ovulationDay = max(cycleLength - 14, periodLength + 2)

        if cycleDay <= periodLength {
            return "Menstrual"
        } else if cycleDay < ovulationDay {
            return "Follicular"
        } else if cycleDay == ovulationDay {
            return "Ovulation"
        } else if cycleDay <= cycleLength {
            return "Luteal"
        } else {
            return "Unknown"
        }
    }

    static func daysUntilNextPeriod(cycleDay: Int, cycleLength: Int = 28) -> Int {
        return max(cycleLength - cycleDay, 0)
    }
}
