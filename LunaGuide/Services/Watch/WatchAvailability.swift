import Foundation
import Combine
import WatchConnectivity

/// Detects whether an Apple Watch is paired and the Luna Watch app is installed.
/// Used by the iOS app to gate Watch-only features in the UI.
class WatchAvailability: NSObject, ObservableObject {

    static let shared = WatchAvailability()

    @Published var isPaired: Bool = false
    @Published var isAppInstalled: Bool = false
    @Published var isReachable: Bool = false

    private override init() {
        super.init()
        activate()
    }

    private func activate() {
        guard WCSession.isSupported() else {
            return
        }

        let session = WCSession.default
        session.delegate = self
        session.activate()
    }

    /// True if the user has a Watch and the Luna Watch app installed.
    var watchReady: Bool {
        isPaired && isAppInstalled
    }
}

// MARK: - WCSessionDelegate

extension WatchAvailability: WCSessionDelegate {

    func session(_ session: WCSession,
                 activationDidCompleteWith activationState: WCSessionActivationState,
                 error: Error?) {

        DispatchQueue.main.async {
            self.isPaired = session.isPaired
            self.isAppInstalled = session.isWatchAppInstalled
            self.isReachable = session.isReachable
        }
    }

    func sessionDidBecomeInactive(_ session: WCSession) { }

    func sessionDidDeactivate(_ session: WCSession) {
        WCSession.default.activate()
    }

    func sessionWatchStateDidChange(_ session: WCSession) {
        DispatchQueue.main.async {
            self.isPaired = session.isPaired
            self.isAppInstalled = session.isWatchAppInstalled
        }
    }

    func sessionReachabilityDidChange(_ session: WCSession) {
        DispatchQueue.main.async {
            self.isReachable = session.isReachable
        }
    }
}
