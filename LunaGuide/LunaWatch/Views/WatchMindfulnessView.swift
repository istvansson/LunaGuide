import SwiftUI
import WatchKit

struct WatchMindfulnessView: View {

    @EnvironmentObject var store: WatchStore

    @State private var isBreathing = false
    @State private var breatheIn = true
    @State private var cycleCount = 0

    private let totalCycles = 5

    var body: some View {

        VStack(spacing: 10) {

            if !isBreathing {

                Text("Mindful Pause")
                    .font(.caption)
                    .foregroundColor(.secondary)

                if shouldSuggest {
                    Text("Recommended for your phase")
                        .font(.system(size: 9))
                        .foregroundColor(Color(red: 0.36, green: 0.48, blue: 0.31)) // sage green
                        .multilineTextAlignment(.center)
                }

                Image(systemName: "wind")
                    .font(.system(size: 28))
                    .foregroundColor(.cyan)

                Text("5 breaths · 1 min")
                    .font(.caption2)
                    .foregroundColor(.secondary)

                Button("Start") {
                    startBreathing()
                }
                .tint(.cyan)

            } else {

                breathingAnimation
            }
        }
    }

    private var breathingAnimation: some View {

        VStack(spacing: 8) {

            Text(breatheIn ? "Breathe in" : "Breathe out")
                .font(.caption)
                .foregroundColor(.cyan)

            ZStack {
                Circle()
                    .stroke(Color.cyan.opacity(0.3), lineWidth: 2)
                    .frame(width: 70, height: 70)

                Circle()
                    .fill(Color.cyan.opacity(0.5))
                    .frame(
                        width: breatheIn ? 60 : 20,
                        height: breatheIn ? 60 : 20
                    )
                    .animation(.easeInOut(duration: 4), value: breatheIn)
            }

            Text("\(cycleCount + 1) / \(totalCycles)")
                .font(.system(size: 9))
                .foregroundColor(.secondary)

            Button("Stop") {
                stopBreathing()
            }
            .tint(.gray)
            .controlSize(.mini)
        }
    }

    private var shouldSuggest: Bool {
        store.context.phase == "Luteal" || store.context.phase == "PMS"
    }

    private func startBreathing() {
        isBreathing = true
        cycleCount = 0
        breatheIn = true

        WKInterfaceDevice.current().play(.start)
        runCycle()
    }

    private func runCycle() {

        guard isBreathing else { return }

        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            guard isBreathing else { return }

            breatheIn.toggle()
            WKInterfaceDevice.current().play(.click)

            if !breatheIn {
                // After exhale, count one cycle
                if cycleCount + 1 >= totalCycles {
                    stopBreathing()
                    return
                }
                cycleCount += 1
            }

            runCycle()
        }
    }

    private func stopBreathing() {
        isBreathing = false
        WKInterfaceDevice.current().play(.success)
    }
}
