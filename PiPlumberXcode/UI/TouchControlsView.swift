import SwiftUI

struct TouchControlsView: View {
    @EnvironmentObject private var store: GameStore

    var body: some View {
        HStack(alignment: .bottom) {
            HStack(spacing: 16) {
                holdButton(system: "arrowtriangle.left.fill") {
                    store.input.leftPressed = true
                } onRelease: {
                    store.input.leftPressed = false
                }
                holdButton(system: "arrowtriangle.right.fill") {
                    store.input.rightPressed = true
                } onRelease: {
                    store.input.rightPressed = false
                }
            }

            Spacer()

            HStack(spacing: 16) {
                tapButton(title: "Jump") {
                    store.input.jumpQueued = true
                }
                tapButton(title: "Fire") {
                    store.input.fireQueued = true
                }
            }
        }
        .padding(.horizontal, 18)
    }

    private func tapButton(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.headline.weight(.bold))
                .frame(width: 88, height: 56)
                .background(.white.opacity(0.18))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.35), lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func holdButton(system: String, onPress: @escaping () -> Void, onRelease: @escaping () -> Void) -> some View {
        HoldButton(onPress: onPress, onRelease: onRelease) {
            Image(systemName: system)
                .font(.system(size: 26, weight: .heavy))
                .frame(width: 64, height: 64)
                .background(.white.opacity(0.18))
                .overlay(Circle().stroke(.white.opacity(0.35), lineWidth: 1))
                .clipShape(Circle())
        }
    }
}

private struct HoldButton<Content: View>: View {
    let onPress: () -> Void
    let onRelease: () -> Void
    @ViewBuilder var content: Content
    @GestureState private var isPressed = false

    var body: some View {
        content
            .scaleEffect(isPressed ? 0.94 : 1)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .updating($isPressed) { _, state, _ in
                        if !state {
                            onPress()
                        }
                        state = true
                    }
                    .onEnded { _ in
                        onRelease()
                    }
            )
    }
}
