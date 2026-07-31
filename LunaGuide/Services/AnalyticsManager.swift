import Foundation

class AnalyticsManager {

    static let shared = AnalyticsManager()

    func track(event: String, properties: [String: Any]? = nil) {

        var payload: [String: Any] = [
            "event": event,
            "timestamp": Date().timeIntervalSince1970
        ]

        if let properties {
            payload["properties"] = properties
        }

        #if DEBUG
        print("📊 Analytics:", payload)
        #endif

        // TODO: integrate Firebase / Amplitude / Mixpanel here
    }
}
