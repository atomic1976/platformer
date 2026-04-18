
import SpriteKit

final class ProjectileNode: SKShapeNode {
    enum Owner {
        case player
        case boss
    }

    init(owner: Owner, position: CGPoint, velocity: CGVector) {
        super.init()

        let radius: CGFloat = owner == .player ? 8 : 12
        path = CGPath(ellipseIn: CGRect(x: -radius, y: -radius, width: radius * 2, height: radius * 2), transform: nil)
        fillColor = owner == .player ? .orange : .red
        strokeColor = owner == .player ? .yellow : .orange
        self.position = position
        name = owner == .player ? "projectile" : "bossProjectile"

        physicsBody = SKPhysicsBody(circleOfRadius: radius)
        physicsBody?.configure(
            category: PhysicsLayers.projectile,
            collision: PhysicsLayers.none,
            contact: owner == .player
                ? (PhysicsLayers.enemy | PhysicsLayers.world | PhysicsLayers.boss)
                : (PhysicsLayers.player | PhysicsLayers.world),
            dynamic: true,
            gravity: false
        )
        physicsBody?.velocity = velocity
        physicsBody?.usesPreciseCollisionDetection = true
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}
