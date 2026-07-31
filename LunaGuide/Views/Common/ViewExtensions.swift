import SwiftUI

extension View {

    func softAppear() -> some View {

        self
            .transition(.opacity.combined(with: .move(edge: .bottom)))
            .animation(.easeInOut(duration: 0.4), value: UUID())
    }

    func lunaGlass() -> some View {

        self
            .background(.ultraThinMaterial)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.2), radius: 10)
    }
}
