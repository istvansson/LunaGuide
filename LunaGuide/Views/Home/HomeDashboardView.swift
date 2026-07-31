import SwiftUI
import CoreData

struct HomeDashboardView: View {

    @StateObject var predictionVM = PredictionViewModel()
    @StateObject var insightVM    = InsightViewModel()
    @StateObject var cycleVM      = CycleViewModel()
    @State private var showPeriodLog = false

    @Environment(\.managedObjectContext) private var context

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Symptom.date, ascending: true)]
    )
    private var symptoms: FetchedResults<Symptom>

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    LunaHeaderView()

                    if cycleVM.hasCycleData {
                        heroCard
                        featureGrid
                    } else {
                        noCycleDataBanner
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
            }
            .background(LunaTheme.background.ignoresSafeArea())
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showPeriodLog, onDismiss: {
            cycleVM.loadLatestCycle()
        }) {
            AddCycleView()
                .environment(\.managedObjectContext, context)
        }
        .onAppear {
            cycleVM.loadLatestCycle()
            predictionVM.loadPrediction()
            if let latest = symptoms.last {
                insightVM.calculateInsight(symptom: latest)
                AnalyticsManager.shared.track(event: AnalyticsEvents.insightViewed)
            }
            if cycleVM.hasCycleData {
                let latestEnergy = Int(symptoms.last?.energy ?? 3)
                Task {
                    await PartnerModeService.shared.publishSnapshot(
                        phase: cycleVM.currentPhase,
                        energyScore: latestEnergy
                    )
                }
            }
        }
    }

    // MARK: - Hero (quiet-luxury redesign)

    private var heroCard: some View {
        VStack(spacing: 22) {

            // Signature CycleOrb — day + phase live inside the sphere
            CycleOrb(phase: cycleVM.currentPhase, day: cycleVM.currentDay)
                .frame(width: 230, height: 230)
                .frame(maxWidth: .infinity)
                .padding(.top, 6)

            // Editorial tip line — restrained, New York serif
            Text(cycleVM.dailyTip)
                .font(LunaType.serif(16))
                .foregroundColor(LunaTheme.textSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .padding(.horizontal, 28)

            // Days-until eyebrow + serif numeral
            VStack(spacing: 4) {
                Text(Loc.t("days left"))
                    .font(LunaType.eyebrow)
                    .tracking(2.0)
                    .textCase(.uppercase)
                    .foregroundColor(LunaTheme.textSecondary)
                Text("\(cycleVM.daysUntilNextPeriod)")
                    .font(LunaType.serif(28))
                    .foregroundColor(LunaTheme.textPrimary)
            }

            weekStrip

            Button { showPeriodLog = true } label: {
                Text(Loc.t("Log period start"))
            }
            .buttonStyle(.plain)
            .lunaPrimaryButton()
        }
    }

    // MARK: - Week strip (hairline-bordered surface tile)

    private var weekStrip: some View {
        let calendar = Calendar.current
        let today = Date()
        let days: [Date] = (-3...3).compactMap {
            calendar.date(byAdding: .day, value: $0, to: today)
        }
        return HStack(spacing: 0) {
            ForEach(days, id: \.self) { day in
                let isToday = calendar.isDateInToday(day)
                let num = calendar.component(.day, from: day)
                let abbr = weekDayAbbr(day)
                VStack(spacing: 8) {
                    Text(abbr)
                        .font(.system(size: 10, weight: .medium))
                        .tracking(1.6)
                        .textCase(.uppercase)
                        .foregroundColor(LunaTheme.textSecondary.opacity(isToday ? 1 : 0.55))
                    ZStack {
                        if isToday {
                            Circle()
                                .fill(LunaTheme.textPrimary)
                                .frame(width: 32, height: 32)
                        }
                        Text("\(num)")
                            .font(LunaType.serif(15))
                            .foregroundColor(isToday ? LunaTheme.card : LunaTheme.textPrimary)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 14)
        .lunaCard()
    }

    private func weekDayAbbr(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "E"
        f.locale = Locale(identifier: LanguageManager.shared.current.rawValue)
        return String(f.string(from: date).prefix(1))
    }

    // MARK: - Feature grid

    private var featureGrid: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(Loc.t("Quick access"))
                .font(.headline)
                .foregroundColor(LunaTheme.textPrimary)
                .padding(.horizontal, 4)

            LazyVGrid(
                columns: [GridItem(.flexible(), spacing: 14),
                          GridItem(.flexible(), spacing: 14)],
                spacing: 14
            ) {
                NavigationLink(destination: SymptomLoggerView()) {
                    FeatureTileView(
                        title: Loc.t("Log Today"),
                        icon: "pencil.and.list.clipboard",
                        start: LunaTheme.garnet,
                        end:   LunaTheme.garnetDeep
                    )
                }.buttonStyle(PressableButtonStyle())

                NavigationLink(destination: CalendarView()) {
                    FeatureTileView(
                        title: Loc.t("Calendar"),
                        icon: "calendar",
                        start: LunaTheme.jade,
                        end:   LunaTheme.jadeDeep
                    )
                }.buttonStyle(PressableButtonStyle())

                NavigationLink(destination: PartnerView()) {
                    FeatureTileView(
                        title: Loc.t("Partner"),
                        icon: "heart.fill",
                        start: LunaTheme.mauve,
                        end:   LunaTheme.mauveDeep
                    )
                }.buttonStyle(.plain)

                NavigationLink(destination: CycleTwinView(currentPhase: cycleVM.currentPhase)) {
                    FeatureTileView(
                        title: Loc.t("Community"),
                        icon: "person.2.fill",
                        start: LunaTheme.gold,
                        end:   LunaTheme.goldDeep
                    )
                }.buttonStyle(.plain)
            }
        }
    }

    // MARK: - No cycle data

    private var noCycleDataBanner: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(LunaTheme.mint.opacity(0.12))
                    .frame(width: 90, height: 90)
                Image(systemName: "moon.circle")
                    .font(.system(size: 40))
                    .foregroundColor(LunaTheme.mint)
            }

            VStack(spacing: 8) {
                Text(Loc.t("Set up your cycle"))
                    .font(.title2.bold())
                    .foregroundColor(LunaTheme.textPrimary)
                Text(Loc.t("Luna needs your last period date to start tracking and generating insights."))
                    .font(.subheadline)
                    .foregroundColor(LunaTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }

            NavigationLink(destination: AddCycleView()) {
                Text(Loc.t("Add my first cycle"))
            }
            .buttonStyle(.plain)
            .lunaPrimaryButton()
        }
        .padding(28)
        .lunaCard()
    }
}

// MARK: - Feature tile

struct FeatureTileView: View {

    let title: String
    let icon: String
    let start: Color
    let end: Color

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [start, end],
                            center: UnitPoint(x: 0.4, y: 0.35),
                            startRadius: 0, endRadius: 38
                        )
                    )
                    .frame(width: 56, height: 56)
                    .shadow(color: end.opacity(0.35), radius: 10, x: 0, y: 6)

                Image(systemName: icon)
                    .font(.system(size: 22, weight: .light))
                    .foregroundColor(.white)
            }

            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(LunaTheme.textPrimary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 22)
        .padding(.horizontal, 8)
        .lunaCard()
    }
}
