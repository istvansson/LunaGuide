import SwiftUI

// MARK: - Hex color convenience

extension Color {
    init(hex: UInt, opacity: Double = 1.0) {
        self.init(
            .sRGB,
            red:   Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8)  & 0xFF) / 255,
            blue:  Double(hex         & 0xFF) / 255,
            opacity: opacity
        )
    }
}

// MARK: - Theme  (Quiet-luxury redesign — Ive-inspired)
//
// Reskin only: every member name from the previous LunaTheme is preserved so
// the rest of the app compiles unchanged. Values now map to a warm-neutral
// canvas + warm ink + four jewel-toned phase accents (garnet / jade / gold /
// mauve). The single brand accent is jade.

struct LunaTheme {

    // MARK: Canvas & surfaces — warm bone, not stark white
    static let background    = Color(hex: 0xEFEBE4)   // bone canvas
    static let backgroundAlt = Color(hex: 0xE4DED4)   // deeper bone
    static let card          = Color(hex: 0xF8F6F1)   // surface

    static let backgroundGradient = LinearGradient(
        colors: [Color(hex: 0xF1EDE6), Color(hex: 0xE4DED4)],
        startPoint: .top, endPoint: .bottom
    )

    // MARK: Ink (text)
    static let textPrimary   = Color(hex: 0x1B1714)   // warm near-black
    static let textSecondary = Color(hex: 0x5B544C)   // warm grey-brown
    static let hairline       = Color(hex: 0x1B1714, opacity: 0.08)

    // MARK: Jewel phase tones (the design's color system)
    static let garnet     = Color(hex: 0xB14A57)
    static let garnetDeep = Color(hex: 0x7E2F3A)
    static let jade       = Color(hex: 0x3E8E74)
    static let jadeDeep   = Color(hex: 0x235C4A)
    static let gold       = Color(hex: 0xC79233)
    static let goldDeep   = Color(hex: 0x8A6320)
    static let mauve      = Color(hex: 0x8A6286)
    static let mauveDeep  = Color(hex: 0x5E4060)

    // MARK: Brand accent = jade (calm, premium, gender-neutral-but-warm)
    static let accent        = jade
    static let accentLight   = Color(hex: 0x8FC7B4)
    static let accentDeep    = jadeDeep

    // MARK: Legacy names — remapped to the new palette (keep call sites compiling)
    static let mint          = jade
    static let mintLight     = Color(hex: 0x8FC7B4)
    static let mintDark      = jadeDeep
    static let rose          = garnet
    static let blush         = garnet            // menstrual / destructive
    static let coral         = Color(hex: 0xB5564E)
    static let clay          = Color(hex: 0x9B7268)
    static let peach         = Color(hex: 0xD6A23C)
    static let amber         = gold              // ovulation / energy
    static let sage          = jade
    static let lavender      = mauve
    static let lilac         = Color(hex: 0xA98AA6)
    static let sky           = Color(hex: 0x5E8C8A)
    static let warmBeige     = Color(hex: 0xE7E1D7)
    static let silver        = Color(hex: 0xE4DED4)
    static let deepBlue      = jadeDeep
    static let purpleAccent  = mauve
    static let darkBackground = background

    // MARK: Phase → color
    static func phaseColor(_ phase: String) -> Color {
        switch phase {
        case "Menstrual":  return garnet
        case "Follicular": return jade
        case "Ovulation":  return gold
        case "Luteal":     return mauve
        default:           return jade
        }
    }

    /// Deep companion of a phase color (for orb cores, gradients, shadows).
    static func phaseColorDeep(_ phase: String) -> Color {
        switch phase {
        case "Menstrual":  return garnetDeep
        case "Follicular": return jadeDeep
        case "Ovulation":  return goldDeep
        case "Luteal":     return mauveDeep
        default:           return jadeDeep
        }
    }

    static func phaseEmoji(_ phase: String) -> String {
        switch phase {
        case "Menstrual":  return "🌑"
        case "Follicular": return "🌱"
        case "Ovulation":  return "🌕"
        case "Luteal":     return "🍂"
        default:           return "🌙"
        }
    }

    static func phaseGradient(_ phase: String) -> [Color] {
        [phaseColor(phase), phaseColorDeep(phase)]
    }
}

// MARK: - Typography (system fonts — free, no bundling)
//
// SF Pro for UI; New York (serif) for the few display numerals/words.
// This is the most Ive-authentic + zero-licence choice.

enum LunaType {
    /// Large display numeral / hero word (New York light).
    static func display(_ size: CGFloat) -> Font { .system(size: size, weight: .light, design: .serif) }
    /// Editorial lead line (New York regular).
    static func serif(_ size: CGFloat) -> Font { .system(size: size, weight: .regular, design: .serif) }
    /// Small all-caps eyebrow label (use with .tracking and .textCase(.uppercase)).
    static let eyebrow = Font.system(size: 11, weight: .medium)
    static let title   = Font.system(size: 22, weight: .medium)
    static let body    = Font.system(size: 15, weight: .regular)
    static let caption = Font.system(size: 12, weight: .regular)
}

// MARK: - View modifiers (restyled to the new language, same names)

extension View {

    /// Soft surface card: bone surface, hairline border, diffuse shadow, continuous corners.
    func lunaCard() -> some View {
        self
            .background(LunaTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .strokeBorder(LunaTheme.hairline, lineWidth: 1)
            )
            .shadow(color: Color(hex: 0x1B1714, opacity: 0.06), radius: 18, x: 0, y: 10)
    }

    func lunaCardTinted(_ color: Color, radius: CGFloat = 20) -> some View {
        self
            .background(color.opacity(0.10))
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(color.opacity(0.18), lineWidth: 1)
            )
    }

    /// Kept for compatibility — now identical calm surface (no warm gradient).
    func lunaCardWarm() -> some View { lunaCard() }

    /// Primary CTA — warm-ink fill, surface text, continuous corners, soft shadow.
    func lunaPrimaryButton() -> some View {
        self
            .font(.system(size: 15, weight: .medium))
            .foregroundColor(LunaTheme.card)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(LunaTheme.textPrimary)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(color: Color(hex: 0x1B1714, opacity: 0.30), radius: 22, x: 0, y: 12)
    }

    /// Accent CTA variant (jade or phase color).
    func lunaAccentButton(_ color: Color = LunaTheme.accent) -> some View {
        self
            .font(.system(size: 15, weight: .medium))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(color)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(color: color.opacity(0.40), radius: 22, x: 0, y: 12)
    }

    func lunaNavigationBar() -> some View {
        self
            .tint(LunaTheme.accent)
            .toolbarBackground(LunaTheme.card, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
    }

    /// A full-bleed hairline divider, themed.
    func lunaHairline() -> some View {
        overlay(Rectangle().fill(LunaTheme.hairline).frame(height: 1), alignment: .bottom)
    }
}
