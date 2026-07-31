import Foundation
import Combine
import WatchConnectivity

/// Bidirectional bridge between iPhone and Apple Watch.
/// - iPhone → Watch: pushes the latest cycle context (phase, day, prediction)
/// - Watch → iPhone: receives quick logs (mood, energy) recorded on the wrist
class WatchConnectivityManager: NSObject, ObservableObject {

    static let shared = WatchConnectivityManager()

    @Published var lastReceivedQuickLog: QuickLogPayload?

    private override init() {
        super.init()

        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
    }

    // MARK: - iPhone → Watch

    /// Send the latest cycle context to the Watch.
    /// Uses application context — small payload, persists across sessions.
    func pushCycleContext(_ context: WatchCycleContext) {

        guard WCSession.default.activationState == .activated else { return }

        do {
            try WCSession.default.updateApplicationContext(context.dictionary)
        } catch {
            print("Watch context push error:", error)
        }
    }

    // MARK: - Watch → iPhone (handled in delegate below)
}

// MARK: - WCSessionDelegate

extension WatchConnectivityManager: WCSessionDelegate {

    func session(_ session: WCSession,
                 activationDidCompleteWith activationState: WCSessionActivationState,
                 error: Error?) { }

    func sessionDidBecomeInactive(_ session: WCSession) { }

    func sessionDidDeactivate(_ session: WCSession) {
        WCSession.default.activate()
    }

    /// Called when the Watch sends a message to the iPhone.
    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {

        guard let type = message["type"] as? String else { return }

        DispatchQueue.main.async {
            switch type {
            case "quick_log":
                self.handleQuickLog(message)
            default:
                break
            }
        }
    }

    private func handleQuickLog(_ message: [String: Any]) {

        let mood = message["mood"] as? Int ?? 3
        let energy = message["energy"] as? Int ?? 3

        let payload = QuickLogPayload(
            mood: mood,
            energy: energy,
            timestamp: Date()
        )

        lastReceivedQuickLog = payload

        // Save to CoreData on the iPhone side
        QuickLogIngester.save(payload: payload)
    }
}

// MARK: - Payloads

struct WatchCycleContext {

    let phase: String
    let cycleDay: Int
    let daysUntilPeriod: Int
    let dailyTip: String

    var dictionary: [String: Any] {
        [
            "phase": phase,
            "cycleDay": cycleDay,
            "daysUntilPeriod": daysUntilPeriod,
            "dailyTip": dailyTip,
            "timestamp": Date().timeIntervalSince1970
        ]
    }
}

struct QuickLogPayload {
    let mood: Int
    let energy: Int
    let timestamp: Date
}
