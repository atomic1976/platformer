
import SpriteKit

final class BossNode: SKSpriteNode {
    var health: Int
    private let homeX: CGFloat
    private var direction: CGFloat = -1
    private var animator: AnimationController!

    init(position: CGPoint) {
        self.health = 8
        self.homeX = position.x

        let size = CGSize(width: 110, height: 86)
        super.init(texture: SpriteAnimator.shared.textures(for: .boss, size: size).first, color: .clear, size: size)

        self.position = position
        name = "boss"
        physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 86, height: 70))
        physicsBody?.allowsRotation = false
        physicsBody?.restitution = 0
        physicsBody?.configure(
            category: PhysicsLayers.boss,
            collision: PhysicsLayers.world,
            contact: PhysicsLayers.player | PhysicsLayers.projectile
        )

        animator = AnimationController(node: self, initialState: .boss, frameTime: 0.16)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func tick() {
        physicsBody?.velocity.dx = direction * 80

        if position.x < homeX - 180 {
            direction = 1
            xScale = 1
        }
        if position.x > homeX + 180 {
            direction = -1
            xScale = -1
        }

        animator.play(health <= 3 ? .bossAttack : .boss)
    }
}
