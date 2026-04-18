import Foundation
import GameKit

final class GameCenterService {
    static let shared = GameCenterService()
    private init() {}

    func authenticate() {
        GKLocalPlayer.local.authenticateHandler = { _, _ in }
    }

    func submit(score: Int) {
        guard GKLocalPlayer.local.isAuthenticated else { return }
        GKLeaderboard.submitScore(score, context: 0, player: GKLocalPlayer.local, leaderboardIDs: ["com.example.piplumber.highscore"]) { _ in }
    }
}
