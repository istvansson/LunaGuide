import SwiftUI
import UIKit

// MARK: - Pressable button style (the workhorse)

/// A subtle, fast press animation for ANY Button. Scales down slightly and
/// fires a light haptic on press. Honors Reduce Motion (scales to 1 = no motion)
/// and never delays the action — purely decorative feedback.
///
/// Usage:  Button("Save") { ... }.buttonStyle(PressableButtonStyle())
struct PressableButtonStyle: ButtonStyle {
    var scale: CGFloat = 0.97
    var pressedOpacity: CGFloat = 0.92
    var haptic: UIImpactFeedbackGenerator.FeedbackStyle? = .light

    func makeBody(configuration: Configuration) -> some View {
        PressableBody(configuration: configuration,
                      scale: scale,
                      pressedOpacity: pressedOpacity,
                      haptic: haptic)
    }
}

private struct PressableBody: View {
    let configuration: ButtonStyleConfiguration
    let scale: CGFloat
    let pressedOpacity: CGFloat
    let haptic: UIImpactFeedbackGenerator.FeedbackStyle?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        configuration.label
            .scaleEffect(reduceMotion ? 1 : (configuration.isPressed ? scale : 1))
            .opacity(configuration.isPressed ? pressedOpacity : 1)
            .animation(.spring(response: 0.28, dampingFraction: 0.62),
                       value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { _, isPressed in
                if isPressed, let haptic { Haptics.impact(haptic) }
            }
    }
}

// MARK: - Primary CTA style (filled, on-brand)

/// Full-width filled call-to-action matching the LunaGuide design system.
/// Press = scale + softened shadow + medium haptic. Pass your theme color.
///
/// Usage:
///   Button("Start using Luna 🌙") { ... }
///       .buttonStyle(LunaPrimaryButtonStyle(tint: LunaTheme.accent))
struct LunaPrimaryButtonStyle: ButtonStyle {
    var tint: Color = Color(red: 0.36, green: 0.48, blue: 0.31)
    var foreground: Color = .white

    func makeBody(configuration: Configuration) -> some View {
        PrimaryBody(configuration: configuration, tint: tint, foreground: foreground)
    }
}

private struct PrimaryBody: View {
    let configuration: ButtonStyleConfiguration
    let tint: Color
    let foreground: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        configuration.label
            .font(.headline)
            .foregroundColor(foreground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(tint)
            )
            .scaleEffect(reduceMotion ? 1 : (configuration.isPressed ? 0.97 : 1))
            .shadow(color: tint.opacity(configuration.isPressed ? 0.12 : 0.28),
                    radius: configuration.isPressed ? 4 : 10,
                    x: 0, y: configuration.isPressed ? 2 : 6)
            .animation(.spring(response: 0.3, dampingFraction: 0.65),
                       value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { _, pressed in
                if pressed { Haptics.medium() }
            }
    }
}

// MARK: - Pressable modifier (for cards / non-Button tappables)

/// Adds the same subtle press feel to any tappable view that ISN'T a Button
/// (e.g. a dashboard card, a list row). Calls `action` on tap.
///
/// Usage:  PhaseCard().pressable { open() }
struct PressableModifier: ViewModifier {
    let action: () -> Void
    var scale: CGFloat = 0.98

    @State private var isPressed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .scaleEffect(reduceMotion ? 1 : (isPressed ? scale : 1))
            .animation(.spring(response: 0.3, dampingFraction: 0.65), value: isPressed)
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        if !isPressed { isPressed = true; Haptics.light() }
                    }
                    .onEnded { value in
                        isPressed = false
                        let inside = abs(value.translation.width) < 12 &&
                                     abs(value.translation.height) < 12
                        if inside { action() }
                    }
            )
    }
}

extension View {
    func pressable(scale: CGFloat = 0.98, action: @escaping () -> Void) -> some View {
        modifier(PressableModifier(action: action, scale: scale))
    }
}

// MARK: - Save button with success morph

/// A primary button that briefly morphs into a checkmark + success haptic after
/// the action runs — great for "Save Today". The confirmation is short (1s) and
/// the button stays disabled only during that window.
struct SuccessMorphButton: View {
    let title: String
    var tint: Color = Color(red: 0.36, green: 0.48, blue: 0.31)
    let action: () async -> Void

    @State private var state: ButtonState = .idle
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    enum ButtonState { case idle, working, done }

    var body: some View {
        Button {
            Task { await run() }
        } label: {
            ZStack {
                if state == .done {
                    Image(systemName: "checkmark")
                        .font(.headline.weight(.bold))
                        .transition(.scale.combined(with: .opacity))
                } else if state == .working {
                    ProgressView().tint(.white)
                } else {
                    Text(title)
                        .font(.headline)
                        .transition(.opacity)
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(state == .done ? Color.green : tint)
            )
        }
        .buttonStyle(PressableButtonStyle(haptic: .medium))
        .disabled(state != .idle)
        .animation(reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.7),
                   value: state)
    }

    private func run() async {
        state = .working
        await action()
        Haptics.success()
        withAnimation { state = .done }
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        withAnimation { state = .idle }
    }
}
