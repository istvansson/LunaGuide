import SwiftUI

/// Shown once before onboarding if the user hasn't given GDPR consent yet.
/// Required for EU App Store distribution.
struct GDPRConsentView: View {

    var onAccept: () -> Void

    @State private var scrolledToBottom = false
    @State private var showPrivacyPolicy = false

    var body: some View {

        VStack(spacing: 0) {

            // Header
            VStack(spacing: 10) {

                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 44))
                    .foregroundColor(LunaTheme.accent)

                Text("Before we start")
                    .font(.title2)
                    .bold()

                Text("Luna Guide stores your health data locally on your device. Please read how we handle your data.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding(.top, 40)
            .padding(.bottom, 20)

            // Scrollable data points
            ScrollView {

                VStack(alignment: .leading, spacing: 14) {

                    dataPoint(
                        icon: "iphone",
                        title: "Data stays on your device",
                        body: "Your cycle history, symptoms, and mood logs are stored in CoreData on your iPhone. They are never sent to our servers."
                    )

                    dataPoint(
                        icon: "server.rack",
                        title: "What we store on our server",
                        body: "Only: your anonymous cycle phase (for Partner Mode), your referral code, and anonymous community contributions. No names, no email, no health details."
                    )

                    dataPoint(
                        icon: "person.slash",
                        title: "No advertising, no tracking",
                        body: "Luna Guide contains no advertising SDKs, no Facebook pixel, no analytics beyond basic crash reporting."
                    )

                    dataPoint(
                        icon: "trash",
                        title: "Your right to erasure",
                        body: "You can delete all your data at any time in Profile → Settings → Delete all my data. This immediately wipes everything from your device and our servers."
                    )

                    dataPoint(
                        icon: "square.and.arrow.up",
                        title: "Your right to portability",
                        body: "You can export all stored data as a text file from Profile → Settings → Export my data."
                    )

                    // Privacy policy link
                    Button {
                        showPrivacyPolicy = true
                    } label: {
                        HStack {
                            Image(systemName: "doc.text")
                                .foregroundColor(LunaTheme.accent)
                            Text("Read full Privacy Policy")
                                .foregroundColor(LunaTheme.accent)
                                .font(.subheadline)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(LunaTheme.accent)
                                .font(.caption)
                        }
                        .padding()
                        .background(LunaTheme.accent.opacity(0.07))
                        .cornerRadius(12)
                    }

                    // Invisible scroll detector
                    Color.clear
                        .frame(height: 1)
                        .onAppear { scrolledToBottom = true }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }

            Divider()

            // Accept button
            VStack(spacing: 10) {

                Button {
                    GDPRConsentManager.shared.recordConsent()
                    Haptics.medium()
                    onAccept()
                } label: {
                    Text("I understand — continue")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .bold()
                }
                .buttonStyle(.borderedProminent)
                .tint(LunaTheme.accent)

                Text("By continuing you agree to the processing described above under GDPR Art. 6(1)(a).")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .sheet(isPresented: $showPrivacyPolicy) {
            PrivacyPolicyView()
        }
    }

    private func dataPoint(icon: String, title: String, body: String) -> some View {

        HStack(alignment: .top, spacing: 14) {

            Image(systemName: icon)
                .foregroundColor(LunaTheme.accent)
                .font(.title3)
                .frame(width: 28)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 4) {

                Text(title)
                    .font(.subheadline)
                    .bold()

                Text(body)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.06))
        .cornerRadius(12)
    }
}
