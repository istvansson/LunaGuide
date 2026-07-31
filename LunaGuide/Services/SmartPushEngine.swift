import Foundation
import UserNotifications

class SmartPushEngine {

    static func scheduleDailyCheckIn(cyclePhase: String, energy: Int) {

        let content = UNMutableNotificationContent()
        content.sound = .default

        // 🌙 dynamic message
        if energy <= 2 {
            content.title = "Low energy detected 🌙"
            content.body = "Take it slow today. Your cycle may explain this."
        } else {
            content.title = "How are you feeling today?"
            content.body = "Track your cycle & get smart insights."
        }

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: 60 * 60 * 20,
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: "daily_checkin",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }
}
