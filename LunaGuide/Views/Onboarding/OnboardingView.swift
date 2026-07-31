import SwiftUI
import CoreData

struct OnboardingView: View {

    @EnvironmentObject var router: AppRouter
    @Environment(\.managedObjectContext) private var context

    @State private var step = 0
    @State private var birthYear: Int = Calendar.current.component(.year, from: Date()) - 30
    @State private var cycleLength: Int = 28
    @State private var periodLength: Int = 5
    @State private var goals: Set<UserGoal> = [.tracking]
    @State private var diet: DietType = .omnivore
    @State private var lastPeriodDate: Date = Date()
    @State private var isSaving = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var welcomeAppeared = false

    private let totalSteps = 6

    var body: some View {

        VStack(spacing: 0) {

            progressBar

            ScrollView {
                VStack(spacing: 28) {

                    switch step {
                    case 0: welcomeStep
                    case 1: goalStep
                    case 2: ageStep
                    case 3: cycleStep
                    case 4: lastPeriodStep
                    case 5: dietStep
                    default: EmptyView()
                    }
                }
                .padding(28)
            }

            Spacer()

            navButtons
        }
        .animation(.easeInOut(duration: 0.3), value: step)
    }

    // MARK: Progress bar

    private var progressBar: some View {

        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color.gray.opacity(0.15))

                Rectangle()
                    .fill(LinearGradient(
                        colors: [LunaTheme.mint, LunaTheme.mintDark],
                        startPoint: .leading, endPoint: .trailing
                    ))
                    .frame(
                        width: geo.size.width * CGFloat(step + 1) / CGFloat(totalSteps)
                    )
                    .animation(.easeInOut, value: step)
            }
        }
        .frame(height: 4)
    }

    // MARK: Steps

    private var showWelcome: Bool { reduceMotion ? true : welcomeAppeared }

    private var welcomeStep: some View {
        ZStack {
            if !reduceMotion {
                WelcomeHalo(animate: welcomeAppeared)
                    .frame(width: 220, height: 220)
                    .allowsHitTesting(false)
            }

            VStack(spacing: 20) {

                Text("🌙")
                    .font(.system(size: 72))
                    .opacity(showWelcome ? 1 : 0)
                    .scaleEffect(showWelcome ? 1 : 0.7)
                    .animation(.spring(response: 0.55, dampingFraction: 0.68).delay(0.05),
                               value: welcomeAppeared)

                Text(Loc.t("Welcome to Luna Guide"))
                    .font(.largeTitle)
                    .bold()
                    .multilineTextAlignment(.center)
                    .opacity(showWelcome ? 1 : 0)
                    .offset(y: showWelcome ? 0 : 18)
                    .animation(.easeOut(duration: 0.45).delay(0.18), value: welcomeAppeared)

                Text(Loc.t("Your cycle and health companion.\nLet's set things up — takes about a minute."))
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .opacity(showWelcome ? 1 : 0)
                    .offset(y: showWelcome ? 0 : 14)
                    .animation(.easeOut(duration: 0.40).delay(0.28), value: welcomeAppeared)

                privacyBadge
                    .opacity(showWelcome ? 1 : 0)
                    .offset(y: showWelcome ? 0 : 10)
                    .animation(.easeOut(duration: 0.38).delay(0.38), value: welcomeAppeared)
            }
        }
        .onAppear {
            welcomeAppeared = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                welcomeAppeared = true
            }
        }
    }

    private var goalStep: some View {
        VStack(alignment: .leading, spacing: 20) {

            stepHeader(
                title: Loc.t("What brings you here?"),
                subtitle: Loc.t("This helps Luna personalise your insights.")
            )

            VStack(spacing: 12) {
                ForEach(UserGoal.allCases) { g in
                    goalButton(g)
                }
            }
        }
    }

    private var ageStep: some View {
        VStack(alignment: .leading, spacing: 20) {

            stepHeader(
                title: Loc.t("What year were you born?"),
                subtitle: Loc.t("Luna uses this to adapt its recommendations to your life stage.")
            )

            HStack {
                Spacer()
                Picker("Birth year", selection: $birthYear) {
                    ForEach(
                        (Calendar.current.component(.year, from: Date()) - 70)
                        ...
                        (Calendar.current.component(.year, from: Date()) - 12),
                        id: \.self
                    ) { year in
                        Text(String(year)).tag(year)
                    }
                }
                .pickerStyle(.wheel)
                .frame(width: 120, height: 150)
                .clipped()
                Spacer()
            }

            Text("Born in **\(String(format: "%d", birthYear))** · Age \(currentAge)")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity)
        }
    }

    private var cycleStep: some View {
        VStack(alignment: .leading, spacing: 24) {

            stepHeader(
                title: Loc.t("Tell us about your cycle"),
                subtitle: Loc.t("These are averages — Luna will learn your real pattern over time.")
            )

            VStack(alignment: .leading, spacing: 8) {

                HStack {
                    Text(Loc.t("Average cycle length"))
                        .font(.subheadline)
                        .bold()
                    Spacer()
                    Text("\(cycleLength) \(Loc.t("days"))")
                        .font(.subheadline)
                        .foregroundColor(LunaTheme.accent)
                        .bold()
                }

                Slider(value: Binding(
                    get: { Double(cycleLength) },
                    set: { cycleLength = Int($0) }
                ), in: 21...45, step: 1)
                .tint(LunaTheme.accent)

                HStack {
                    Text("21 \(Loc.t("days"))")
                        .font(.caption2)
                        .foregroundColor(.gray)
                    Spacer()
                    Text("45 \(Loc.t("days"))")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }

            VStack(alignment: .leading, spacing: 8) {

                HStack {
                    Text(Loc.t("Typical period duration"))
                        .font(.subheadline)
                        .bold()
                    Spacer()
                    Text("\(periodLength) \(Loc.t("days"))")
                        .font(.subheadline)
                        .foregroundColor(LunaTheme.accent)
                        .bold()
                }

                Slider(value: Binding(
                    get: { Double(periodLength) },
                    set: { periodLength = Int($0) }
                ), in: 1...10, step: 1)
                .tint(LunaTheme.accent)

                HStack {
                    Text("1 \(Loc.t("days"))")
                        .font(.caption2)
                        .foregroundColor(.gray)
                    Spacer()
                    Text("10 \(Loc.t("days"))")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }

            Text(Loc.t("Not sure? The average cycle is 28 days with a 5-day period. You can adjust this later in Profile."))
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private var lastPeriodStep: some View {
        VStack(alignment: .leading, spacing: 20) {

            stepHeader(
                title: Loc.t("When did your last period start?"),
                subtitle: Loc.t("This lets Luna calculate where you are in your cycle right now.")
            )

            DatePicker(
                "Last period start date",
                selection: $lastPeriodDate,
                in: ...Date(),
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .tint(LunaTheme.accent)

            let daysSince = Calendar.current.dateComponents([.day], from: lastPeriodDate, to: Date()).day ?? 0
            let phase = CycleCalculator.calculatePhase(
                cycleDay: daysSince + 1,
                cycleLength: cycleLength
            )

            HStack {
                Image(systemName: "moon.circle.fill")
                    .foregroundColor(LunaTheme.accent)
                Text("\(Loc.t("You are currently in the")) **\(Loc.t(phase))** \(Loc.t("phase."))")
                    .font(.subheadline)
            }
            .padding(12)
            .background(LunaTheme.accent.opacity(0.08))
            .cornerRadius(10)
        }
    }

    private var dietStep: some View {
        VStack(alignment: .leading, spacing: 20) {

            stepHeader(
                title: Loc.t("Any dietary preferences?"),
                subtitle: Loc.t("Luna tailors nutrition and recipe suggestions to match.")
            )

            VStack(spacing: 12) {
                ForEach(DietType.allCases) { d in
                    dietButton(d)
                }
            }
        }
    }

    // MARK: Component helpers

    private func stepHeader(title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.title2)
                .bold()
            Text(subtitle)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }

    private func goalButton(_ g: UserGoal) -> some View {

        Button {
            Haptics.light()
            if goals.contains(g) {
                if goals.count > 1 { goals.remove(g) }
            } else {
                goals.insert(g)
            }
        } label: {
            HStack(spacing: 14) {
                Text(g.icon)
                    .font(.title2)
                VStack(alignment: .leading, spacing: 2) {
                    Text(g.displayName)
                        .font(.subheadline)
                        .bold()
                        .foregroundColor(.primary)
                    Text(g.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                if goals.contains(g) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(LunaTheme.accent)
                }
            }
            .padding(14)
            .background(goals.contains(g) ? LunaTheme.accent.opacity(0.1) : Color.gray.opacity(0.06))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(goals.contains(g) ? LunaTheme.accent : Color.clear, lineWidth: 1.5)
            )
            .cornerRadius(12)
        }
    }

    private func dietButton(_ d: DietType) -> some View {

        Button {
            Haptics.light()
            diet = d
        } label: {
            HStack {
                Image(systemName: d.icon)
                    .foregroundColor(LunaTheme.accent)
                    .frame(width: 28)
                Text(d.displayName)
                    .font(.subheadline)
                    .bold()
                    .foregroundColor(.primary)
                Spacer()
                if diet == d {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(LunaTheme.accent)
                }
            }
            .padding(14)
            .background(diet == d ? LunaTheme.accent.opacity(0.1) : Color.gray.opacity(0.06))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(diet == d ? LunaTheme.accent : Color.clear, lineWidth: 1.5)
            )
            .cornerRadius(12)
        }
    }

    private var privacyBadge: some View {
        HStack(spacing: 6) {
            Image(systemName: "lock.shield.fill")
                .foregroundColor(.green)
                .font(.caption)
            Text(Loc.t("Your data stays on your device. No account required."))
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(10)
        .background(LunaTheme.sage.opacity(0.15))
        .cornerRadius(10)
    }

    // MARK: Navigation buttons

    private var navButtons: some View {

        HStack(spacing: 16) {

            if step > 0 {
                Button {
                    Haptics.light()
                    step -= 1
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.body.weight(.semibold))
                        .foregroundColor(.primary)
                        .frame(width: 48, height: 48)
                        .background(Color.gray.opacity(0.1))
                        .clipShape(Circle())
                }
            }

            Button {
                Haptics.medium()
                if step < totalSteps - 1 {
                    step += 1
                } else {
                    finish()
                }
            } label: {
                Group {
                    if isSaving {
                        ProgressView().tint(.white)
                    } else {
                        Text(step < totalSteps - 1
                             ? Loc.t("Continue")
                             : Loc.t("Start using Luna 🌙"))
                    }
                }
                .lunaPrimaryButton()
            }
            .disabled(isSaving)
            .opacity(step == 0 ? (showWelcome ? 1 : 0) : 1)
            .animation(.easeOut(duration: 0.4).delay(0.42), value: welcomeAppeared)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 32)
    }

    // MARK: Helpers

    private var currentAge: Int {
        Calendar.current.component(.year, from: Date()) - birthYear
    }

    // MARK: Save and finish

    private func finish() {

        isSaving = true

        Task {
            await saveUserData()
            await MainActor.run {
                AnalyticsManager.shared.track(event: AnalyticsEvents.onboardingCompleted)
                router.hasSeenOnboarding = true
            }
        }
    }

    private func saveUserData() async {

        await context.perform {

            let profileRequest: NSFetchRequest<UserProfile> = UserProfile.fetchRequest()
            let profile = (try? context.fetch(profileRequest).first) ?? UserProfile(context: context)

            profile.id = profile.id ?? UUID()

            var components = DateComponents()
            components.year = birthYear
            components.month = 1
            components.day = 1
            profile.birthDate = Calendar.current.date(from: components) ?? Date()

            profile.cycleLength = Int16(cycleLength)
            profile.periodLength = Int16(periodLength)
            profile.goal = goals.map { $0.rawValue }.joined(separator: ",")
            profile.dietType = diet.rawValue

            let cycle = Cycle(context: context)
            cycle.id = UUID()
            cycle.startDate = lastPeriodDate
            cycle.length = Int16(cycleLength)

            CycleNotificationService.scheduleCycleNotifications(
                cycleStart: lastPeriodDate,
                cycleLength: cycleLength
            )

            do {
                try context.save()
            } catch {
                print("Onboarding save error:", error)
            }
        }
    }
}

// MARK: - Welcome halo

private struct WelcomeHalo: View {
    let animate: Bool
    @State private var pulse = false

    var body: some View {
        RadialGradient(
            colors: [
                Color(red: 0.55, green: 0.82, blue: 0.79).opacity(0.45),
                Color(red: 0.68, green: 0.60, blue: 0.92).opacity(0.30),
                Color.clear
            ],
            center: .center,
            startRadius: 20,
            endRadius: 110
        )
        .scaleEffect(pulse ? 1.12 : 1.0)
        .opacity(animate ? 1 : 0)
        .animation(
            animate
                ? .easeInOut(duration: 2.6).repeatForever(autoreverses: true)
                : .easeOut(duration: 0.3),
            value: pulse
        )
        .onChange(of: animate) { _, on in
            pulse = on
        }
    }
}

// MARK: - UserGoal enum

enum UserGoal: String, CaseIterable, Identifiable {

    case tracking      = "tracking"
    case pregnancy     = "pregnancy"
    case perimenopause = "perimenopause"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .tracking:      return Loc.t("General Tracking")
        case .pregnancy:     return Loc.t("Trying to Conceive")
        case .perimenopause: return Loc.t("Perimenopause / Menopause")
        }
    }

    var description: String {
        switch self {
        case .tracking:      return Loc.t("Understand my cycle and body patterns")
        case .pregnancy:     return Loc.t("Track fertile windows and ovulation")
        case .perimenopause: return Loc.t("Navigate hormonal changes and symptoms")
        }
    }

    var icon: String {
        switch self {
        case .tracking:      return "📊"
        case .pregnancy:     return "🌸"
        case .perimenopause: return "🌙"
        }
    }
}
