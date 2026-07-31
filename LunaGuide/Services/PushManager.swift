import Foundation
import UserNotifications

class PushManager {

    static let shared = PushManager()

    func requestPermission() {

        UNUserNotificationCenter.current().requestAuthorization(
            options: [.alert, .badge, .sound]
        ) { granted, error in

            print("Push permission:", granted)
        }
    }
}
