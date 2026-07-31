import Foundation
import WatchConnectivity
import Combine

/// Watch-side counterpart to WatchConnectivityManager on iPhone.
/// Receives cycle context updates and sends quick logs to the iPhone.
class WatchStore: NSObject, ObservableObject {

    static let shared = WatchStore()

    @Published var context = WatchContext()

    private override init() {
        super.init()
        activate()
        loadCachedContext()
    }

    private func activate() {
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    // MARK: - Cache (so the watch app shows last known data offline)

    private let cacheKey = "luna_watch_context"

    private func loadCachedContext() {
        if let data = UserDefaults.standard.data(forKey: cacheKey),
           let cached = try? JSONDecoder().decode(WatchContext.self, from: data) {
            context = cached
        }
    }

    private func cacheContext() {
        if let data = try? JSONEncoder().encode(context) {
            UserDefaults.standard.set(data, forKey: cacheKey)
        }
    }

    // MARK: - Send quick log to iPhone

    func sendQuickLog(mood: Int, energy: Int) {

        let message: [String: Any] = [
            "type": "quick_log",
            "mood": mood,
            "energy": energy
        ]

        guard WCSession.default.activationState == .activated else { return }

        if WCSession.default.isReachable {
            WCSession.default.sendMessage(message, replyHandler: nil) { error in
                print("Watch send error:", error)
            }
        } else {
            // Queue for delivery when iPhone wakes up
            do {
                try WCSession.default.updateApplicationContext(message)
            } catch {
                print("Watch context queue error:", error)
            }
        }
    }
}

// MARK: - WCSessionDelegate

extension WatchStore: WCSessionDelegate {

    func session(_ session: WCSession,
                 activationDidCompleteWith activationState: WCSessionActivationState,
                 error: Error?) { }

    func session(_ session: WCSession,
                 didReceiveApplicationContext applicationContext: [String: Any]) {

        DispatchQueue.main.async {
            self.applyContext(applicationContext)
        }
    }

    private func applyContext(_ dict: [String: Any]) {

        var newContext = context

        if let phase = dict["phase"] as? String {
            newContext.phase = phase
        }
        if let day = dict["cycleDay"] as? Int {
            newContext.cycleDay = day
        }
        if let days = dict["daysUntilPeriod"] as? Int {
            newContext.daysUntilPeriod = days
        }
        if let tip = dict["dailyTip"] as? String {
            newContext.dailyTip = tip
        }

        context = newContext
        cacheContext()
    }
}
