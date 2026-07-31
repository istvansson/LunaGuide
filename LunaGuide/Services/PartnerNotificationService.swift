import Foundation
import UserNotifications

/// Schedules local notifications for the partner
/// when the primary user's phase changes.
class PartnerNotificationService {

    static func schedulePhaseChangeNotification(snapshot: PartnerSnapshot) {

        let content = UNMutableNotificationContent()
        content.title = "Luna \(snapshot.phaseEmoji)"
        content.body = snapshot.partnerTip
        content.sound = .default

        // Small delay so it feels like a natural update, not an instant alert
        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: 60,
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: "partner_phase_update",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    static func scheduleDailyPartnerCheckIn(phase: String) {

        let content = UNMutableNotificationContent()

        content.sound = .default

        switch phase {
        case "Luteal":
            content.title = "Luna 🌘 Partner tip"
            content.body = "She might appreciate extra patience today. Small gestures matter."
        case "Menstrual":
            content.title = "Luna 🌑 Partner tip"
            content.body = "Comfort over plans today. Warmth and presence help most."
        case "Follicular":
            content.title = "Luna 🌒 Partner tip"
            content.body = "Energy is building — a great time to make plans together."
        case "Ovulation":
            content.title = "Luna 🌕 Partner tip"
            content.body = "She's feeling her best. Enjoy the connection today."
        default:
            content.title = "Luna 🌙 Partner tip"
            content.body = "Check in with her today."
        }

        // Deliver at 8:00 AM
        var components = DateComponents()
        components.hour = 8
        components.minute = 0

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: components,
            repeats: true
        )

        let request = UNNotificationRequest(
            identifier: "partner_daily_checkin",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }
}
