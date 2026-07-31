import SwiftUI

/// The signature element of the redesign: a volumetric, softly-lit "cycle orb".
/// Its colour is driven by the current phase; it breathes gently and an inner
/// light slowly drifts, giving a sense of materiality and life. The optional
/// day numeral + phase label sit inside.
///
/// Used as the hero on the Today screen and as a recurring motif. Honors
/// Reduce Motion (becomes a calm static orb, no breathing/drift).
///
/// Usage:
///   CycleOrb(phase: "Follicular", day: 9)
///       .frame(width: 230, height: 230)
struct CycleOrb: View {

    let phase: String
    var day: Int? = nil
    var showLabel: Bool = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var breathe = false
    @State private var drift = false

    private var accent: Color { LunaTheme.phaseColor(phase) }
    private var deep: Color { LunaTheme.phaseColorDeep(phase) }

    var body: some View {
        ZStack {

            // Soft volumetric halo behind the sphere
            Circle()
                .fill(
                    RadialGradient(
                        colors: [accent.opacity(0.30), .clear],
                        center: .center, startRadius: 2, endRadius: 170
                    )
                )
                .scaleEffect(1.32)
                .blur(radius: 16)
                .scaleEffect(breathe ? 1.04 : 0.97)

            // The sphere body
            Circle()
                .fill(
                    RadialGradient(
                        colors: [accent, deep, Color(hex: 0x14110F)],
                        center: UnitPoint(x: 0.5, y: 0.46),
                        startRadius: 0, endRadius: 150
                    )
                )
                // top-left specular highlight
                .overlay(
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [.white.opacity(0.9), .clear],
                                center: UnitPoint(x: 0.36, y: 0.30),
                                startRadius: 0, endRadius: 70
                            )
                        )
                        .blendMode(.screen)
                        .opacity(0.55)
                )
                // slow inner light drift
                .overlay(
                    Circle()
                        .fill(
                            AngularGradient(
                                colors: [.clear, .white.opacity(0.16), .clear, .clear],
                                center: .center
                            )
                        )
                        .blendMode(.screen)
                        .opacity(0.7)
                        .rotationEffect(.degrees(drift ? 360 : 0))
                )
                .overlay(
                    // inner depth shadow at the bottom for a lit-from-above feel
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [.clear, .black.opacity(0.45)],
                                center: UnitPoint(x: 0.5, y: 0.62),
                                startRadius: 60, endRadius: 150
                            )
                        )
                        .blendMode(.multiply)
                )
                .clipShape(Circle())
                .shadow(color: deep.opacity(0.55), radius: 40, x: 0, y: 26)
                .scaleEffect(breathe ? 1.03 : 0.97)

            // Label
            if showLabel {
                VStack(spacing: 8) {
                    if let day {
                        Text("\(day)")
                            .font(LunaType.display(80))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.22), radius: 18, y: 2)
                    }
                    Text(phaseDisplayName)
                        .font(.system(size: 12, weight: .medium))
                        .tracking(2.2)
                        .textCase(.uppercase)
                        .foregroundColor(.white.opacity(0.92))
                }
            }
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 6.5).repeatForever(autoreverses: true)) {
                breathe = true
            }
            withAnimation(.linear(duration: 14).repeatForever(autoreverses: false)) {
                drift = true
            }
        }
    }

    private var phaseDisplayName: String {
        Loc.t(phase)
    }
}

#Preview {
    ZStack {
        LunaTheme.background.ignoresSafeArea()
        VStack(spacing: 40) {
            CycleOrb(phase: "Follicular", day: 9).frame(width: 230, height: 230)
            HStack(spacing: 20) {
                CycleOrb(phase: "Menstrual", day: 3, showLabel: false).frame(width: 80, height: 80)
                CycleOrb(phase: "Ovulation", day: 14, showLabel: false).frame(width: 80, height: 80)
                CycleOrb(phase: "Luteal", day: 22, showLabel: false).frame(width: 80, height: 80)
            }
        }
    }
}
