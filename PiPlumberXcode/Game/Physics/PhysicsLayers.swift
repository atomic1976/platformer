
import SpriteKit

enum PhysicsLayers {
    static let none: UInt32        = 0
    static let player: UInt32      = 1 << 0
    static let world: UInt32       = 1 << 1
    static let enemy: UInt32       = 1 << 2
    static let collectible: UInt32 = 1 << 3
    static let checkpoint: UInt32  = 1 << 4
    static let goal: UInt32        = 1 << 5
    static let projectile: UInt32  = 1 << 6
    static let sensor: UInt32      = 1 << 7
    static let boss: UInt32        = 1 << 8
}

extension SKPhysicsBody {
    func configure(category: UInt32, collision: UInt32, contact: UInt32, dynamic: Bool = true, gravity: Bool = true) {
        categoryBitMask = category
        collisionBitMask = collision
        contactTestBitMask = contact
        isDynamic = dynamic
        affectedByGravity = gravity
    }
}
