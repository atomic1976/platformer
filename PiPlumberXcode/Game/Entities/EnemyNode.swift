
import SpriteKit

class EnemyNode: SKSpriteNode {
    let enemyType: String
    let homeX: CGFloat
    let patrolRange: CGFloat
    var direction: CGFloat = -1

    private var animator: AnimationController!

    init(type: String, position: CGPoint, range: CGFloat) {
        self.enemyType = type
        self.homeX = position.x
        self.patrolRange = range

        let size = CGSize(width: 40, height: 40)
        let state: AnimationState = type == "flyer" ? .flyer : .walker
        super.init(texture: SpriteAnimator.shared.textures(for: state, size: size).first, color: .clear, size: size)

        self.position = position
        name = "enemy:\(type)"
        physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 30, height: 32))
        physicsBody?.allowsRotation = false
        physicsBody?.restitution = 0
        physicsBody?.configure(
            category: PhysicsLayers.enemy,
            collision: PhysicsLayers.world,
            contact: PhysicsLayers.player | PhysicsLayers.projectile
        )

        animator = AnimationController(node: self, initialState: state, frameTime: 0.14)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func tick() {
        let velocityY = enemyType == "flyer" ? sin(position.x / 40) * 30 : (physicsBody?.velocity.dy ?? 0)
        physicsBody?.velocity = CGVector(dx: direction * 90, dy: velocityY)

        if position.x < homeX - patrolRange {
            direction = 1
            xScale = 1
        }
        if position.x > homeX + patrolRange {
            direction = -1
            xScale = -1
        }
    }
}
