import Foundation
import CoreGraphics

struct RuntimeScore {
    var points = 0
    var coins = 0
}

enum PowerUpKind: String, Codable, CaseIterable, Hashable {
    case fireFlower
    case shield
    case speedBoost

    var label: String {
        switch self {
        case .fireFlower: return "Fire"
        case .shield: return "Shield"
        case .speedBoost: return "Speed"
        }
    }
}

struct PlayerSaveState: Codable {
    var bestScore: Int = 0
    var totalCoins: Int = 0
    var highestUnlockedLevel: Int = 1
    var currentLevel: Int = 1
    var checkpointID: String?
    var unlockedPowerUps: Set<PowerUpKind> = []
    var musicEnabled: Bool = true
    var hapticsEnabled: Bool = true
}

struct InputState {
    var leftPressed = false
    var rightPressed = false
    var jumpQueued = false
    var fireQueued = false
}

struct LevelFile: Codable {
    struct Platform: Codable { let x: CGFloat; let y: CGFloat; let width: CGFloat; let height: CGFloat }
    struct EnemySpawn: Codable { let type: String; let x: CGFloat; let y: CGFloat; let range: CGFloat? }
    struct CoinSpawn: Codable { let x: CGFloat; let y: CGFloat }
    struct PowerUpSpawn: Codable { let kind: String; let x: CGFloat; let y: CGFloat }
    struct Checkpoint: Codable { let id: String; let x: CGFloat; let y: CGFloat }
    struct Goal: Codable { let x: CGFloat; let y: CGFloat }

    let level: Int
    let worldWidth: CGFloat
    let playerSpawnX: CGFloat
    let playerSpawnY: CGFloat
    let platforms: [Platform]
    let enemies: [EnemySpawn]
    let coins: [CoinSpawn]
    let powerUps: [PowerUpSpawn]
    let checkpoints: [Checkpoint]
    let goal: Goal
}
