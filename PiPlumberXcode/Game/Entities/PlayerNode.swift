
import SpriteKit

final class PlayerNode: SKSpriteNode {
    private var animator: AnimationController!
    private(set) var currentState: AnimationState = .idle
    private(set) var facingRight = true

    var activePowerUp: PowerUpKind?
    var isInvulnerable = false
    var canShoot = false
    var moveSpeed: CGFloat = 240
    var jumpImpulse: CGFloat = 680
    var groundContacts = 0

    init() {
        let size = CGSize(width: 44, height: 56)
        let textures = SpriteAnimator.shared.textures(for: .idle, size: size)
        super.init(texture: textures.first, color: .clear, size: size)

        name = "player"
        anchorPoint = CGPoint(x: 0.5, y: 0.5)

        physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 30, height: 50), center: CGPoint(x: 0, y: -2))
        physicsBody?.allowsRotation = false
        physicsBody?.restitution = 0
        physicsBody?.friction = 0.2
        physicsBody?.linearDamping = 0.4
        physicsBody?.configure(
            category: PhysicsLayers.player,
            collision: PhysicsLayers.world | PhysicsLayers.enemy | PhysicsLayers.boss,
            contact: PhysicsLayers.collectible | PhysicsLayers.checkpoint | PhysicsLayers.goal | PhysicsLayers.enemy | PhysicsLayers.boss | PhysicsLayers.sensor
        )

        let foot = SKNode()
        foot.name = "playerFoot"
        foot.position = CGPoint(x: 0, y: -size.height / 2 + 2)

        let footBody = SKPhysicsBody(rectangleOf: CGSize(width: 22, height: 6))
        footBody.configure(
            category: PhysicsLayers.sensor,
            collision: PhysicsLayers.none,
            contact: PhysicsLayers.world,
            dynamic: false,
            gravity: false
        )
        foot.physicsBody = footBody
        addChild(foot)

        animator = AnimationController(node: self, initialState: .idle)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var isGrounded: Bool { groundContacts > 0 }

    func resetForSpawn() {
        physicsBody?.velocity = .zero
        groundContacts = 0
        alpha = 1.0
    }

    func apply(horizontalInput: CGFloat) {
        physicsBody?.velocity.dx = horizontalInput * moveSpeed

        if horizontalInput < -0.1 {
            facingRight = false
            xScale = -1
        } else if horizontalInput > 0.1 {
            facingRight = true
            xScale = 1
        }
    }

    func jump() {
        guard isGrounded else { return }
        physicsBody?.velocity.dy = jumpImpulse
    }

    func configure(powerUp: PowerUpKind?) {
        activePowerUp = powerUp
        canShoot = powerUp == .fireFlower
        moveSpeed = powerUp == .speedBoost ? 320 : 240
    }

    func updateAnimation() {
        let dy = physicsBody?.velocity.dy ?? 0
        let dx = abs(physicsBody?.velocity.dx ?? 0)

        let next: AnimationState
        if !isGrounded && dy > 30 {
            next = .jump
        } else if !isGrounded && dy < -30 {
            next = .fall
        } else if dx > 30 {
            next = .run
        } else {
            next = .idle
        }

        currentState = next
        animator.play(next)
    }

    func flashInvulnerability() {
        removeAction(forKey: "blink")
        let fade = SKAction.sequence([
            .fadeAlpha(to: 0.35, duration: 0.08),
            .fadeAlpha(to: 1.0, duration: 0.08)
        ])
        run(.repeat(fade, count: 10), withKey: "blink")
    }
}
