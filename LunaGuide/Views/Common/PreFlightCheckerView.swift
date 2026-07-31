import SwiftUI

/// Shown in DEBUG builds when LunaConfig has unfilled placeholders.
/// Never shown in Release builds.
struct PreFlightCheckerView: View {

    let issues: [String]

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 20) {

                // Header
                VStack(alignment: .leading, spacing: 8) {

                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                            .font(.title)
                        Text("Config szükséges")
                            .font(.title2)
                            .bold()
                    }

                    Text("Az alábbi beállítások még nincsenek kitöltve a **LunaConfig.swift** fájlban. Ez a képernyő csak Debug módban jelenik meg, Release build-ben soha.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.orange.opacity(0.08))
                .cornerRadius(14)

                // Issues
                VStack(alignment: .leading, spacing: 12) {

                    Text("Hiányzó beállítások:")
                        .font(.headline)

                    ForEach(issues, id: \.self) { issue in
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.red)
                                .font(.caption)
                                .padding(.top, 2)
                            Text(issue)
                                .font(.subheadline)
                        }
                    }
                }
                .padding()
                .background(Color.red.opacity(0.05))
                .cornerRadius(14)

                // Steps
                VStack(alignment: .leading, spacing: 10) {

                    Text("Hogyan javítsd:")
                        .font(.headline)

                    stepRow(
                        number: "1",
                        text: "Nyisd meg: **LunaGuide/App/LunaConfig.swift**"
                    )
                    stepRow(
                        number: "2",
                        text: "Töltsd ki a placeholder értékeket a valódi kulcsokkal"
                    )
                    stepRow(
                        number: "3",
                        text: "Build & Run újra — ez a képernyő eltűnik"
                    )
                }
                .padding()
                .background(Color.blue.opacity(0.05))
                .cornerRadius(14)

                // Skip button (lets you proceed anyway for UI testing)
                Button {
                    UserDefaults.standard.set(true, forKey: "luna_skip_preflight")
                    // Force re-render via AppRouter
                } label: {
                    Text("Tovább UI teszteléshez (config nélkül)")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding()
        }
        .navigationTitle("Pre-flight Check")
    }

    private func stepRow(number: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(number)
                .font(.caption.weight(.bold))
                .foregroundColor(.white)
                .frame(width: 20, height: 20)
                .background(Color.blue)
                .clipShape(Circle())
            Group {
                if let attributed = try? AttributedString(markdown: text) {
                    Text(attributed)
                } else {
                    Text(text)
                }
            }
            .font(.subheadline)
        }
    }
}
