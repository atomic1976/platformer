import Foundation
import SwiftUI

final class SaveStore {
    static let shared = SaveStore()
    private let key = "PiPlumber.SaveState"

    func load() -> PlayerSaveState {
        guard let data = UserDefaults.standard.data(forKey: key),
              let save = try? JSONDecoder().decode(PlayerSaveState.self, from: data) else {
            return PlayerSaveState()
        }
        return save
    }

    func save(_ state: PlayerSaveState) {
        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}

@MainActor
final class GameStore: ObservableObject {
    @Published var save: PlayerSaveState = SaveStore.shared.load()
    @Published var input = InputState()
    @Published var runtimeScore = RuntimeScore()
    @Published var runtimePowerUp: PowerUpKind?

    func startNewGame() {
        save.currentLevel = 1
        save.checkpointID = nil
        runtimeScore = RuntimeScore()
        runtimePowerUp = nil
        persist()
    }

    func resumeGame() {
        save = SaveStore.shared.load()
        runtimeScore = RuntimeScore()
        runtimePowerUp = nil
    }

    func collectCoin() {
        save.totalCoins += 1
        runtimeScore.coins += 1
        runtimeScore.points += 10
        updateBestScoreIfNeeded()
    }

    func addPoints(_ points: Int) {
        runtimeScore.points += points
        updateBestScoreIfNeeded()
    }

    func unlock(_ powerUp: PowerUpKind) {
        save.unlockedPowerUps.insert(powerUp)
        runtimePowerUp = powerUp
        persist()
    }

    func setCheckpoint(_ id: String?, level: Int) {
        save.checkpointID = id
        save.currentLevel = level
        save.highestUnlockedLevel = max(save.highestUnlockedLevel, level)
        persist()
    }

    func finishCurrentLevel() {
        let next = min(save.currentLevel + 1, 3)
        save.currentLevel = next
        save.highestUnlockedLevel = max(save.highestUnlockedLevel, next)
        save.checkpointID = nil
        persist()
    }

    func persist() {
        SaveStore.shared.save(save)
    }

    private func updateBestScoreIfNeeded() {
        if runtimeScore.points > save.bestScore {
            save.bestScore = runtimeScore.points
            SaveStore.shared.save(save)
            GameCenterService.shared.submit(score: runtimeScore.points)
        } else {
            SaveStore.shared.save(save)
        }
    }
}
