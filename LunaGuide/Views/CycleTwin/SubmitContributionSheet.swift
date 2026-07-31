import SwiftUI

struct SubmitContributionSheet: View {

    var phase: String
    var cycleLength: Int

    @ObservedObject var viewModel: CommunityInsightsViewModel

    @Environment(\.dismiss) private var dismiss
    @FocusState private var noteFocused: Bool

    var body: some View {

        NavigationView {

            ScrollView {

                VStack(alignment: .leading, spacing: 24) {

                    // Header
                    VStack(alignment: .leading, spacing: 6) {

                        Text("What helped you in the \(phase) phase?")
                            .font(.title3)
                            .bold()

                        Text("Your response is completely anonymous. Select up to 3 categories.")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }

                    // Category picker
                    categoryGrid

                    // Optional note
                    noteField

                    // Error
                    if let error = viewModel.submissionError {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                    }

                    // Submit
                    Button {
                        Haptics.medium()
                        viewModel.submitContribution(
                            phase: phase,
                            cycleLength: cycleLength
                        )
                    } label: {
                        Group {
                            if viewModel.isSubmitting {
                                ProgressView()
                            } else {
                                Text("Share anonymously")
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(viewModel.selectedCategories.isEmpty || viewModel.isSubmitting)
                }
                .padding()
            }
            .navigationTitle("Share with the community")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    // MARK: Category grid

    private var categoryGrid: some View {

        LazyVGrid(
            columns: [GridItem(.flexible()), GridItem(.flexible())],
            spacing: 10
        ) {
            ForEach(ContributionCategory.allCases) { category in

                let isSelected = viewModel.selectedCategories.contains(category)
                let isDisabled = !isSelected && viewModel.selectedCategories.count >= 3

                Button {
                    Haptics.light()
                    viewModel.toggleCategory(category)
                } label: {

                    HStack(spacing: 8) {

                        Image(systemName: category.icon)
                            .font(.caption)

                        Text(category.displayName)
                            .font(.caption)
                            .multilineTextAlignment(.leading)

                        Spacer()
                    }
                    .padding(10)
                    .background(
                        isSelected
                        ? Color.purple.opacity(0.2)
                        : Color.gray.opacity(0.08)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(
                                isSelected ? Color.purple : Color.clear,
                                lineWidth: 1.5
                            )
                    )
                    .cornerRadius(10)
                    .opacity(isDisabled ? 0.4 : 1)
                }
                .disabled(isDisabled)
            }
        }
    }

    // MARK: Note field

    private var noteField: some View {

        VStack(alignment: .leading, spacing: 8) {

            HStack {
                Text("Add a note (optional)")
                    .font(.subheadline)
                    .bold()

                Spacer()

                Text("\(viewModel.noteText.count)/200")
                    .font(.caption2)
                    .foregroundColor(
                        viewModel.noteText.count > 180 ? .orange : .gray
                    )
            }

            Text("Share a specific tip, recipe, or experience that helped.")
                .font(.caption)
                .foregroundColor(.gray)

            TextEditor(text: $viewModel.noteText)
                .frame(height: 100)
                .scrollContentBackground(.hidden)
                .padding(8)
                .background(LunaTheme.accent.opacity(0.04))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            LunaTheme.accent.opacity(noteFocused ? 0.9 : 0.4),
                            lineWidth: noteFocused ? 1.8 : 1.2
                        )
                )
                .cornerRadius(12)
                .focused($noteFocused)
                .animation(.easeInOut(duration: 0.2), value: noteFocused)
                .onChange(of: viewModel.noteText) { _, new in
                    if new.count > 200 {
                        viewModel.noteText = String(new.prefix(200))
                    }
                }
        }
    }
}
