import SwiftUI

/// Shown to the PARTNER — includes a "join with code" flow + the snapshot view.
struct PartnerView: View {

    @StateObject private var viewModel = PartnerModeViewModel()
    @State private var joinCode = ""

    var body: some View {

        NavigationView {

            ZStack {

                LunaTheme.background.ignoresSafeArea()

                ScrollView {

                    VStack(spacing: 24) {

                        if viewModel.isLoading {

                            ProgressView("Connecting...")
                                .padding(.top, 60)

                        } else if viewModel.isEnabled, let snapshot = viewModel.snapshot {

                            snapshotContent(snapshot: snapshot)

                        } else if viewModel.isEnabled {

                            ProgressView("Loading partner data...")
                                .padding(.top, 60)
                                .task { await viewModel.refreshSnapshot() }

                        } else {

                            joinFlow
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
            .navigationTitle("Partner View 💙")
        }
    }

    // MARK: Join flow

    private var joinFlow: some View {

        VStack(spacing: 20) {

            ZStack {
                Circle()
                    .fill(LunaTheme.accent.opacity(0.1))
                    .frame(width: 80, height: 80)
                Image(systemName: "person.2.fill")
                    .font(.system(size: 36))
                    .foregroundColor(LunaTheme.accent)
            }

            Text("Enter the invite code from your partner's Luna app")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)

            TextField("e.g. A3F8C2", text: $joinCode)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(LunaTheme.card)
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
                .textInputAutocapitalization(.characters)
                .disableAutocorrection(true)
                .font(.system(.body, design: .monospaced))

            Button {
                Haptics.medium()
                viewModel.joinWithCode(joinCode.trimmingCharacters(in: .whitespaces))
            } label: {
                Text("Connect")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .fontWeight(.semibold)
            }
            .buttonStyle(.borderedProminent)
            .tint(LunaTheme.accent)
            .disabled(joinCode.count < 6)
        }
    }

    // MARK: Snapshot content

    private func snapshotContent(snapshot: PartnerSnapshot) -> some View {

        VStack(spacing: 20) {

            phaseCard(snapshot: snapshot)
            tipCard(snapshot: snapshot)
            doAndDontCard(phase: snapshot.phase)

            HStack(spacing: 10) {

                NavigationLink(destination: SharedGroceryView()) {
                    Label("Shared List", systemImage: "cart.fill")
                        .frame(maxWidth: .infinity)
                        .padding(10)
                        .background(LunaTheme.accent.opacity(0.12))
                        .cornerRadius(12)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(LunaTheme.accent)
                }

                Button { viewModel.callPartner() } label: {
                    Label("Call", systemImage: "phone.fill")
                        .frame(maxWidth: .infinity)
                        .padding(10)
                        .background(LunaTheme.accentLight.opacity(0.25))
                        .cornerRadius(12)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(LunaTheme.accent)
                }
                .disabled(viewModel.partnerPhone.isEmpty)
            }

            timestampRow(snapshot: snapshot)

            Button(role: .destructive) {
                viewModel.disconnect()
            } label: {
                Text("Disconnect")
                    .font(.caption)
                    .foregroundColor(LunaTheme.blush)
            }
        }
    }

    private func phaseCard(snapshot: PartnerSnapshot) -> some View {

        VStack(spacing: 12) {

            Text(snapshot.phaseEmoji)
                .font(.system(size: 64))

            Text(snapshot.phase + " Phase")
                .font(.title2).bold()

            Text(snapshot.phaseDescription)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            Text("Energy: **\(snapshot.energyLevel)**")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                colors: [
                    LunaTheme.phaseColor(snapshot.phase),
                    LunaTheme.phaseColor(snapshot.phase).opacity(0.4)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
        .shadow(color: LunaTheme.phaseColor(snapshot.phase).opacity(0.3), radius: 10, x: 0, y: 4)
    }

    private func tipCard(snapshot: PartnerSnapshot) -> some View {

        VStack(alignment: .leading, spacing: 10) {

            Label("What you can do today", systemImage: "heart.fill")
                .font(.headline)
                .foregroundColor(LunaTheme.blush)

            Text(snapshot.partnerTip)
                .font(.subheadline)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LunaTheme.blush.opacity(0.1))
        .cornerRadius(16)
    }

    private func doAndDontCard(phase: String) -> some View {

        let items = doAndDont(for: phase)

        return VStack(alignment: .leading, spacing: 14) {

            Text("Quick guide")
                .font(.headline)

            VStack(alignment: .leading, spacing: 8) {

                ForEach(items.dos, id: \.self) { item in
                    Label(item, systemImage: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundColor(LunaTheme.accent)
                }

                ForEach(items.donts, id: \.self) { item in
                    Label(item, systemImage: "xmark.circle.fill")
                        .font(.caption)
                        .foregroundColor(LunaTheme.blush)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LunaTheme.warmBeige.opacity(0.4))
        .cornerRadius(16)
    }

    private func timestampRow(snapshot: PartnerSnapshot) -> some View {

        HStack {
            VStack(alignment: .leading) {
                Text("Last updated")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(snapshot.timestamp, style: .relative)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Label("Private & secure", systemImage: "lock.fill")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal)
    }

    // MARK: Helpers

    private typealias DosDonts = (dos: [String], donts: [String])

    private func doAndDont(for phase: String) -> DosDonts {
        switch phase {
        case "Menstrual":
            return (
                dos: ["Offer warm drinks or food", "Give space if she needs it", "Be patient and calm"],
                donts: ["Plan high-energy activities", "Take mood personally", "Dismiss how she feels"]
            )
        case "Follicular":
            return (
                dos: ["Suggest new activities", "Make plans together", "Enjoy the upbeat energy"],
                donts: ["Avoid quality time", "Be withdrawn", "Cancel plans without reason"]
            )
        case "Ovulation":
            return (
                dos: ["Connect and communicate", "Enjoy her confidence", "Have important talks now"],
                donts: ["Avoid her", "Be dismissive", "Postpone conversations"]
            )
        case "Luteal":
            return (
                dos: ["Be extra patient", "Help with small tasks", "Offer reassurance"],
                donts: ["Criticize or judge", "Overload with plans", "Take irritability personally"]
            )
        default:
            return (dos: ["Be present"], donts: ["Overthink it"])
        }
    }
}
