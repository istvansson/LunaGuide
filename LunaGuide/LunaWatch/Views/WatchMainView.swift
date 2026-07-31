import SwiftUI

struct WatchMainView: View {

    @EnvironmentObject var store: WatchStore

    var body: some View {

        TabView {

            // Tab 1: Glance — at-a-glance overview
            WatchGlanceView()

            // Tab 2: Quick Log — mood + energy
            WatchQuickLogView()

            // Tab 3: Mindfulness
            WatchMindfulnessView()

            // Tab 4: Workout suggestion
            WatchWorkoutView()
        }
        .tabViewStyle(.page)
    }
}
