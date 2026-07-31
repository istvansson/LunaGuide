import Foundation

class LifestyleNotificationService {

    static func scheduleDailyReminders() {

        // 💧 hydration
        NotificationManager.shared.scheduleNotification(
            title: "Hydration 💧",
            body: "Don't forget to drink water today.",
            timeInterval: 3600 * 6,
            id: "water"
        )

        // 💊 vitamins
        NotificationManager.shared.scheduleNotification(
            title: "Supplements 💊",
            body: "Take your daily vitamins.",
            timeInterval: 3600 * 8,
            id: "vitamins"
        )

        // 🍽 meal reminder
        NotificationManager.shared.scheduleNotification(
            title: "Nutrition 🍽",
            body: "Check your cycle-based meal plan.",
            timeInterval: 3600 * 10,
            id: "food"
        )
    }
}
