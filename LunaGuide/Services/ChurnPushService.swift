import Foundation
import UserNotifications

class ChurnPushService {

    static func sendIfNeeded(daysInactive: Int) {

        guard daysInactive > 3 else { return }

        let content = UNMutableNotificationContent()

        content.title = "We miss you 🌙"
        content.body = "Your cycle insights are waiting for you."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: 5,
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: "churn_recovery",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }
}
