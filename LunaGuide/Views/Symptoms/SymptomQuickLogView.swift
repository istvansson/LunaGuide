import SwiftUI

struct SymptomQuickLogView: View {

    @State private var mood = 3
    @State private var energy = 3

    var body: some View {

        VStack(alignment: .leading) {

            Text("Quick Log")
                .font(.headline)

            Stepper("Mood: \(mood)", value: $mood, in: 1...5)

            Stepper("Energy: \(energy)", value: $energy, in: 1...5)

            Button("Save") {
                saveSymptom()
            }
            .buttonStyle(.borderedProminent)
        }
    }

    func saveSymptom() {
        print("Saved mood \(mood)")
    }
}
