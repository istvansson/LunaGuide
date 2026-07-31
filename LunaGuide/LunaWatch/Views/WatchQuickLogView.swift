import SwiftUI
import WatchKit

struct WatchQuickLogView: View {

    @EnvironmentObject var store: WatchStore

    @State private var mood: Int = 3
    @State private var energy: Int = 3
    @State private var savedFlash = false

    var body: some View {

        ScrollView {

            VStack(spacing: 10) {

                Text("Quick log")
                    .font(.caption)
                    .foregroundColor(.secondary)

                // Mood
                VStack(spacing: 4) {
                    Text("Mood")
                        .font(.caption2)
                        .foregroundColor(.secondary)

                    HStack(spacing: 6) {
                        ForEach(1...5, id: \.self) { value in
                            Text(emoji(for: value))
                                .font(.system(size: 22))
                                .opacity(mood == value ? 1.0 : 0.35)
                                .onTapGesture {
                                    WKInterfaceDevice.current().play(.click)
                                    mood = value
                                }
                        }
                    }
                }

                // Energy
                VStack(spacing: 4) {
                    Text("Energy")
                        .font(.caption2)
                        .foregroundColor(.secondary)

                    HStack(spacing: 4) {
                        ForEach(1...5, id: \.self) { value in
                            Image(systemName: value <= energy ? "bolt.fill" : "bolt")
                                .font(.system(size: 13))
                                .foregroundColor(value <= energy ? .yellow : .gray)
                                .onTapGesture {
                                    WKInterfaceDevice.current().play(.click)
                                    energy = value
                                }
                        }
                    }
                }

                // Save
                Button {
                    save()
                } label: {
                    if savedFlash {
                        Label("Saved", systemImage: "checkmark.circle.fill")
                            .foregroundColor(.green)
                    } else {
                        Text("Save")
                            .frame(maxWidth: .infinity)
                    }
                }
                .tint(Color(red: 0.36, green: 0.48, blue: 0.31)) // sage green
                .disabled(savedFlash)
            }
            .padding(.vertical, 4)
        }
    }

    private func emoji(for value: Int) -> String {
        switch value {
        case 1:  return "😭"
        case 2:  return "😞"
        case 3:  return "😐"
        case 4:  return "🙂"
        case 5:  return "😊"
        default: return "😐"
        }
    }

    private func save() {
        WKInterfaceDevice.current().play(.success)
        store.sendQuickLog(mood: mood, energy: energy)
        savedFlash = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            savedFlash = false
        }
    }
}
