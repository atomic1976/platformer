import SwiftUI

struct HUDOverlay: View {
    @EnvironmentObject private var store: GameStore

    var body: some View {
        HStack(spacing: 12) {
            pill("Level \(store.save.currentLevel)")
            pill("Coins \(store.runtimeScore.coins)")
            pill("Score \(store.runtimeScore.points)")
            if let power = store.runtimePowerUp {
                pill(power.label)
            }
        }
    }

    private func pill(_ text: String) -> some View {
        Text(text)
            .font(.caption.weight(.bold))
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(.black.opacity(0.42))
            .clipShape(Capsule())
    }
}
