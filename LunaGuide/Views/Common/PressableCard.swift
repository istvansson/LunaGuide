import SwiftUI

struct PressableCard<Content: View>: View {

    let content: Content

    @State private var pressed = false

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {

        content
            .scaleEffect(pressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.3), value: pressed)
            .onTapGesture {
                pressed.toggle()
                Haptics.light()

                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    pressed = false
                }
            }
    }
}
