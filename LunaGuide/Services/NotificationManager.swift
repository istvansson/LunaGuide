import Foundation
import UserNotifications

class NotificationManager {

    static let shared = NotificationManager()

    // MARK: Request Permission

    func requestPermission() {
        // iOS deduplicates prompts natively, but we still check current status
        // to avoid the async auth flow when permission is already determined.
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            guard settings.authorizationStatus == .notDetermined else { return }
            UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .badge, .sound]
            ) { granted, error in
                if let error { print("Permission error:", error) }
                print("Permission granted:", granted)
            }
        }
    }

    // MARK: Schedule Notification

    func scheduleNotification(
        title: String,
        body: String,
        timeInterval: TimeInterval,
        id: String
    ) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: max(timeInterval, 1),  // must be > 0
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: id,
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error { print("Notification schedule error:", error) }
        }
    }
}
