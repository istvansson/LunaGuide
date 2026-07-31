import SwiftUI

/// Shown to the PRIMARY user — the one whose data is being shared.
struct PartnerModeSettingsView: View {

    var currentPhase: String
    var energyScore: Int

    @StateObject private var viewModel = PartnerModeViewModel()

    var body: some View {

        NavigationView {

            ZStack {

                LunaTheme.background.ignoresSafeArea()

                ScrollView {

                    VStack(spacing: 20) {

                        if viewModel.isLoading {
                            ProgressView("Connecting...")
                                .padding(.top, 40)

                        } else if viewModel.isEnabled {
                            enabledState
                        } else {
                            disabledState
                        }

                        if let error = viewModel.errorMessage {
                            Text(error)
                                .font(.caption)
                                .foregroundColor(LunaTheme.blush)
                                .padding(.horizontal)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Partner Mode 💙")
        }
    }

    // MARK: Disabled state

    private var disabledState: some View {

        VStack(spacing: 20) {

            ZStack {
                Circle()
                    .fill(LunaTheme.accent.opacity(0.1))
                    .frame(width: 80, height: 80)
                Image(systemName: "person.2.fill")
                    .font(.system(size: 36))
                    .foregroundColor(LunaTheme.accent)
            }

            Text("Share your cycle phase with someone you trust")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)

            Button {
                Haptics.medium()
                viewModel.enablePartnerMode(currentPhase: currentPhase, energyScore: energyScore)
            } label: {
                Text("Enable Partner Mode")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .fontWeight(.semibold)
            }
            .buttonStyle(.borderedProminent)
            .tint(LunaTheme.accent)

            privacyNote
        }
    }

    // MARK: Enabled state

    private var enabledState: some View {

        VStack(spacing: 20) {

            if let code = viewModel.inviteCode {
                inviteCodeCard(code: code)
            }

            if let snapshot = viewModel.snapshot {
                previewCard(snapshot: snapshot)
            }

            setupCard

            Button(role: .destructive) {
                viewModel.disconnect()
            } label: {
                Text("Disconnect partner")
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.bordered)
            .tint(LunaTheme.blush)

            privacyNote
        }
        .task { await viewModel.refreshSnapshot() }
    }

    private func inviteCodeCard(code: String) -> some View {

        VStack(spacing: 12) {

            Text("Your invite code")
                .font(.caption)
                .foregroundColor(.secondary)

            Text(code)
                .font(.system(size: 32, weight: .bold, design: .monospaced))
                .foregroundColor(LunaTheme.accent)

            Button {
                UIPasteboard.general.string = code
                Haptics.light()
            } label: {
                Label("Copy code", systemImage: "doc.on.doc")
                    .font(.caption)
                    .foregroundColor(LunaTheme.accent)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(LunaTheme.accent.opacity(0.08))
        .cornerRadius(16)
    }

    private func previewCard(snapshot: PartnerSnapshot) -> some View {

        VStack(alignment: .leading, spacing: 12) {

            Text("What your partner sees now")
                .font(.headline)

            HStack(spacing: 16) {

                Text(snapshot.phaseEmoji)
                    .font(.system(size: 40))

                VStack(alignment: .leading, spacing: 4) {
                    Text(snapshot.phase + " phase")
                        .font(.headline)
                    Text("Energy: \(snapshot.energyLevel)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Text(snapshot.partnerTip)
                .font(.caption)
                .italic()
                .foregroundColor(.secondary)
        }
        .padding()
        .background(LunaTheme.warmBeige.opacity(0.5))
        .cornerRadius(16)
    }

    private var setupCard: some View {

        VStack(alignment: .leading, spacing: 8) {

            Label("How your partner connects", systemImage: "info.circle")
                .font(.headline)
                .foregroundColor(LunaTheme.accent)

            Text("Share the invite code above. Your partner opens Luna, goes to Profile → Partner View, taps \"Join with code\" and enters it. Works with any Apple ID.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(LunaTheme.accentLight.opacity(0.15))
        .cornerRadius(16)
    }

    private var privacyNote: some View {

        HStack(alignment: .top, spacing: 8) {

            Image(systemName: "lock.shield.fill")
                .foregroundColor(LunaTheme.accent)
                .font(.caption)

            Text("Your partner only sees your phase and a tip. No symptoms, mood scores, or notes are ever shared. Disable at any time.")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal)
    }
}
