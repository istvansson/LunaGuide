import Foundation
import CoreData

class CycleNotificationService {

    static func scheduleCycleNotifications(cycleStart: Date, cycleLength: Int) {

        let calendar = Calendar.current

        // 🌸 Ovulation (approx day 14)

        if let ovulationDate = calendar.date(
            byAdding: .day,
            value: 14,
            to: cycleStart
        ) {
            let interval = ovulationDate.timeIntervalSinceNow

            if interval > 0 {
                NotificationManager.shared.scheduleNotification(
                    title: "Ovulation Phase 🌸",
                    body: "Your energy is at its peak today.",
                    timeInterval: interval,
                    id: "ovulation"
                )
            }
        }

        // 🩸 Period reminder

        if let periodDate = calendar.date(
            byAdding: .day,
            value: cycleLength,
            to: cycleStart
        ) {
            let interval = periodDate.timeIntervalSinceNow

            if interval > 0 {
                NotificationManager.shared.scheduleNotification(
                    title: "Period Soon 🩸",
                    body: "Prepare for your upcoming cycle.",
                    timeInterval: interval,
                    id: "period"
                )
            }
        }

        // 🌙 PMS warning (2-3 days before)

        if let pmsDate = calendar.date(
            byAdding: .day,
            value: cycleLength - 3,
            to: cycleStart
        ) {
            let interval = pmsDate.timeIntervalSinceNow

            if interval > 0 {
                NotificationManager.shared.scheduleNotification(
                    title: "PMS Phase 🌙",
                    body: "Take it slow and rest more today.",
                    timeInterval: interval,
                    id: "pms"
                )
            }
        }
    }
}
