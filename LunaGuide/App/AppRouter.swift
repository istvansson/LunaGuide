import SwiftUI
import Combine

class AppRouter: ObservableObject {

    @AppStorage("hasSeenOnboarding")
    var hasSeenOnboarding = false

    func consentDidChange() {
        objectWillChange.send()
    }
}
