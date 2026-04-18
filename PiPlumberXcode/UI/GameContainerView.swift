import SwiftUI
import SpriteKit

struct GameContainerView: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            GameView(store: store)
                .ignoresSafeArea()

            VStack {
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(.white.opacity(0.95))
                    }
                    Spacer()
                    HUDOverlay()
                        .environmentObject(store)
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                Spacer()
                TouchControlsView()
                    .environmentObject(store)
            }
            .padding(.bottom, 10)
        }
        .statusBarHidden(true)
    }
}

struct GameView: UIViewRepresentable {
    @ObservedObject var store: GameStore

    func makeUIView(context: Context) -> SKView {
        let view = SKView()
        view.ignoresSiblingOrder = true
        view.showsFPS = false
        view.showsNodeCount = false
        view.preferredFramesPerSecond = 60

        let scene = GameScene(size: UIScreen.main.bounds.size, store: store)
        scene.scaleMode = .resizeFill
        view.presentScene(scene)
        return view
    }

    func updateUIView(_ uiView: SKView, context: Context) {
        guard let scene = uiView.scene as? GameScene else { return }
        scene.bind(store: store)
    }
}
