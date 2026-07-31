import SwiftUI
import Combine

struct SymptomLoggerView: View {

    @StateObject var viewModel = SymptomLoggerViewModel()
    @Environment(\.dismiss) private var dismiss
    @FocusState private var notesFocused: Bool

    var body: some View {

        ScrollView {

            VStack(spacing: 20) {

                // MARK: Mood
                cardSection(
                    title: Loc.t("Mood"),
                    icon: "face.smiling",
                    description: Loc.t("How are you feeling emotionally today?")
                ) {
                    HStack(spacing: 15) {
                        ForEach(1...5, id: \.self) { value in
                            Text(moodEmoji(value))
                                .font(.largeTitle)
                                .onTapGesture {
                                    Haptics.light()
                                    viewModel.mood = value
                                }
                                .scaleEffect(viewModel.mood == value ? 1.2 : 1.0)
                                .opacity(viewModel.mood == value ? 1 : 0.4)
                                .animation(.spring(response: 0.2), value: viewModel.mood)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }

                // MARK: Sliders
                cardSection(
                    title: Loc.t("Energy"),
                    icon: "bolt.fill",
                    description: Loc.t("How energetic do you feel today?")
                ) {
                    sliderRow(value: $viewModel.energy, color: LunaTheme.amber,
                              lowLabel: Loc.t("Exhausted"), highLabel: Loc.t("Full of energy"))
                }

                cardSection(
                    title: Loc.t("Cramps"),
                    icon: "waveform.path.ecg",
                    description: Loc.t("Rate your pain or discomfort level.")
                ) {
                    sliderRow(value: $viewModel.cramps, color: LunaTheme.blush,
                              lowLabel: Loc.t("No pain"), highLabel: Loc.t("Severe"))
                }

                cardSection(
                    title: Loc.t("Bloating"),
                    icon: "wind",
                    description: Loc.t("How bloated or uncomfortable do you feel?")
                ) {
                    sliderRow(value: $viewModel.bloating, color: LunaTheme.accent,
                              lowLabel: Loc.t("None"), highLabel: Loc.t("Very bloated"))
                }

                cardSection(
                    title: Loc.t("Skin"),
                    icon: "sparkles",
                    description: Loc.t("How is your skin condition today?")
                ) {
                    sliderRow(value: $viewModel.skin, color: LunaTheme.clay,
                              lowLabel: Loc.t("Troubled"), highLabel: Loc.t("Glowing"))
                }

                // MARK: Notes
                cardSection(
                    title: Loc.t("Notes"),
                    icon: "pencil",
                    description: Loc.t("Any additional observations for today?")
                ) {
                    TextEditor(text: $viewModel.notes)
                        .frame(height: 100)
                        .scrollContentBackground(.hidden)
                        .padding(8)
                        .background(LunaTheme.accent.opacity(0.04))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(
                                    LunaTheme.accent.opacity(notesFocused ? 0.9 : 0.4),
                                    lineWidth: notesFocused ? 1.8 : 1.2
                                )
                        )
                        .cornerRadius(12)
                        .focused($notesFocused)
                        .animation(.easeInOut(duration: 0.2), value: notesFocused)
                }

                // MARK: Save Button
                SuccessMorphButton(title: Loc.t("Save Today"), tint: LunaTheme.accent) {
                    viewModel.saveSymptom()
                    dismiss()
                }
            }
            .padding()
        }
        .background(LunaTheme.background.ignoresSafeArea())
        .navigationTitle(Loc.t("Daily Log"))
    }

    // MARK: Card section

    @ViewBuilder
    private func cardSection<Content: View>(
        title: String,
        icon: String,
        description: String? = nil,
        @ViewBuilder content: () -> Content
    ) -> some View {

        VStack(alignment: .leading, spacing: 8) {

            Label(title, systemImage: icon)
                .font(.subheadline)
                .bold()
                .foregroundColor(LunaTheme.accent)

            if let description {
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            content()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LunaTheme.card)
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
    }

    // MARK: Slider row

    @ViewBuilder
    private func sliderRow(
        value: Binding<Double>,
        color: Color,
        lowLabel: String,
        highLabel: String
    ) -> some View {

        VStack(spacing: 4) {
            HStack {
                Slider(value: value, in: 0...5, step: 1)
                    .tint(color)
                Text("\(Int(value.wrappedValue))/5")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .monospacedDigit()
                    .frame(width: 32)
            }
            HStack {
                Text(lowLabel)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Spacer()
                Text(highLabel)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
    }

    // MARK: Mood emoji

    func moodEmoji(_ mood: Int) -> String {
        switch mood {
        case 1:  return "😭"
        case 2:  return "😞"
        case 3:  return "😐"
        case 4:  return "🙂"
        case 5:  return "😊"
        default: return "😐"
        }
    }
}
