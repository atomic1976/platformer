import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: GameStore
    @State private var presentGame = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [.blue.opacity(0.85), .cyan.opacity(0.55), .mint.opacity(0.35)], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()

                VStack(spacing: 18) {
                    Spacer()
                    Text("Pi Plumber")
                        .font(.system(size: 42, weight: .heavy, design: .rounded))
                    Text("Production iPhone Build Scaffold")
                        .font(.headline)
                        .foregroundStyle(.white.opacity(0.85))

                    VStack(spacing: 12) {
                        Button {
                            store.startNewGame()
                            presentGame = true
                        } label: {
                            menuLabel("Start New Game", systemImage: "play.fill")
                        }

                        Button {
                            store.resumeGame()
                            presentGame = true
                        } label: {
                            menuLabel("Continue", systemImage: "arrow.clockwise")
                        }
                    }

                    VStack(spacing: 8) {
                        Text("Best Score: \(store.save.bestScore)")
                        Text("Coins: \(store.save.totalCoins)")
                        Text("Highest Unlocked Level: \(store.save.highestUnlockedLevel)")
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.top, 10)

                    Spacer()
                    Text("Touch controls, controllers, haptics, save data, Game Center hooks")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.82))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                        .padding(.bottom, 22)
                }
                .padding()
            }
            .fullScreenCover(isPresented: $presentGame) {
                GameContainerView()
                    .environmentObject(store)
            }
            .task {
                GameCenterService.shared.authenticate()
            }
        }
    }

    private func menuLabel(_ title: String, systemImage: String) -> some View {
        Label(title, systemImage: systemImage)
            .frame(maxWidth: 280)
            .font(.headline)
            .padding()
            .background(.white.opacity(0.94))
            .foregroundStyle(.black)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
