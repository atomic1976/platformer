
import SpriteKit
import GameController
import QuartzCore

final class GameScene: SKScene, SKPhysicsContactDelegate {
    private weak var store: GameStore?
    private let world = SKNode()
    private let cameraNode = SKCameraNode()
    private let player = PlayerNode()

    private var level: LevelFile?
    private var controllerObserver: NSObjectProtocol?
    private var invulnerabilityUntil: CFTimeInterval = 0
    private var lastBossShotTime: CFTimeInterval = 0
    private var levelComplete = false
    private var sceneIsConfigured = false

    init(size: CGSize, store: GameStore) {
        self.store = store
        super.init(size: size)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func bind(store: GameStore) {
        self.store = store
    }

    override func didMove(to view: SKView) {
        guard sceneIsConfigured == false else { return }
        sceneIsConfigured = true

        backgroundColor = SKColor(red: 0.47, green: 0.78, blue: 0.98, alpha: 1)
        physicsWorld.gravity = CGVector(dx: 0, dy: -19)
        physicsWorld.contactDelegate = self
        anchorPoint = CGPoint(x: 0.5, y: 0.5)

        addChild(world)
        camera = cameraNode
        addChild(cameraNode)

        setupControllerSupport()
        loadCurrentLevel()
    }

    private func setupControllerSupport() {
        func wire(_ controller: GCController) {
            guard let pad = controller.extendedGamepad, let store else { return }

            pad.leftThumbstick.xAxis.valueChangedHandler = { _, value in
                store.input.leftPressed = value < -0.25
                store.input.rightPressed = value > 0.25
            }

            pad.dpad.left.pressedChangedHandler = { _, _, pressed in
                store.input.leftPressed = pressed
            }
            pad.dpad.right.pressedChangedHandler = { _, _, pressed in
                store.input.rightPressed = pressed
            }
            pad.buttonA.pressedChangedHandler = { _, _, pressed in
                if pressed { store.input.jumpQueued = true }
            }
            pad.buttonX.pressedChangedHandler = { _, _, pressed in
                if pressed { store.input.fireQueued = true }
            }
        }

        GCController.controllers().forEach(wire)
        controllerObserver = NotificationCenter.default.addObserver(
            forName: .GCControllerDidConnect,
            object: nil,
            queue: .main
        ) { note in
            guard let controller = note.object as? GCController else { return }
            wire(controller)
        }
    }

    private func loadCurrentLevel() {
        guard let store else { return }
        do {
            let file = try LevelLoader.load(level: store.save.currentLevel)
            level = file
            build(level: file)
        } catch {
            showMessage(error.localizedDescription)
        }
    }

    private func build(level: LevelFile) {
        world.removeAllChildren()
        world.removeAllActions()
        levelComplete = false

        let backdrop = SKSpriteNode(
            color: .systemTeal.withAlphaComponent(0.24),
            size: CGSize(width: max(level.worldWidth, size.width), height: size.height)
        )
        backdrop.position = CGPoint(x: level.worldWidth / 2 - size.width / 2, y: 0)
        backdrop.zPosition = -20
        world.addChild(backdrop)

        let floor = SKSpriteNode(color: .clear, size: CGSize(width: level.worldWidth, height: 20))
        floor.position = CGPoint(x: level.worldWidth / 2, y: -size.height / 2 + 10)
        floor.name = WorldNodeName.ground
        floor.physicsBody = SKPhysicsBody(rectangleOf: floor.size)
        floor.physicsBody?.configure(
            category: PhysicsLayers.world,
            collision: PhysicsLayers.player | PhysicsLayers.enemy | PhysicsLayers.boss,
            contact: PhysicsLayers.sensor | PhysicsLayers.projectile,
            dynamic: false,
            gravity: false
        )
        world.addChild(floor)

        for platform in level.platforms {
            let node = SKSpriteNode(color: .brown, size: CGSize(width: platform.width, height: platform.height))
            node.position = CGPoint(x: platform.x, y: platform.y)
            node.name = WorldNodeName.ground
            node.physicsBody = SKPhysicsBody(rectangleOf: node.size)
            node.physicsBody?.configure(
                category: PhysicsLayers.world,
                collision: PhysicsLayers.player | PhysicsLayers.enemy | PhysicsLayers.boss,
                contact: PhysicsLayers.sensor | PhysicsLayers.projectile,
                dynamic: false,
                gravity: false
            )
            world.addChild(node)
        }

        player.removeFromParent()
        player.position = spawnPosition(for: level)
        player.resetForSpawn()
        player.configure(powerUp: store?.runtimePowerUp)
        world.addChild(player)

        for coin in level.coins {
            let node = SKShapeNode(circleOfRadius: 10)
            node.fillColor = .yellow
            node.strokeColor = .orange
            node.position = CGPoint(x: coin.x, y: coin.y)
            node.name = WorldNodeName.coin
            node.physicsBody = SKPhysicsBody(circleOfRadius: 10)
            node.physicsBody?.configure(
                category: PhysicsLayers.collectible,
                collision: PhysicsLayers.none,
                contact: PhysicsLayers.player,
                dynamic: false,
                gravity: false
            )
            world.addChild(node)
        }

        for power in level.powerUps {
            let kind = PowerUpKind(rawValue: power.kind) ?? .fireFlower
            let node = SKSpriteNode(color: color(for: kind), size: CGSize(width: 28, height: 28))
            node.position = CGPoint(x: power.x, y: power.y)
            node.name = WorldNodeName.powerUp(kind)
            node.physicsBody = SKPhysicsBody(rectangleOf: node.size)
            node.physicsBody?.configure(
                category: PhysicsLayers.collectible,
                collision: PhysicsLayers.none,
                contact: PhysicsLayers.player,
                dynamic: false,
                gravity: false
            )
            world.addChild(node)
        }

        for checkpoint in level.checkpoints {
            let node = SKSpriteNode(color: .white, size: CGSize(width: 18, height: 82))
            node.position = CGPoint(x: checkpoint.x, y: checkpoint.y)
            node.name = WorldNodeName.checkpoint(checkpoint.id)
            node.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 26, height: 84))
            node.physicsBody?.configure(
                category: PhysicsLayers.checkpoint,
                collision: PhysicsLayers.none,
                contact: PhysicsLayers.player,
                dynamic: false,
                gravity: false
            )
            world.addChild(node)
        }

        let goal = SKSpriteNode(color: .green, size: CGSize(width: 24, height: 120))
        goal.position = CGPoint(x: level.goal.x, y: level.goal.y)
        goal.name = WorldNodeName.goal
        goal.physicsBody = SKPhysicsBody(rectangleOf: goal.size)
        goal.physicsBody?.configure(
            category: PhysicsLayers.goal,
            collision: PhysicsLayers.none,
            contact: PhysicsLayers.player,
            dynamic: false,
            gravity: false
        )
        world.addChild(goal)

        for enemy in level.enemies {
            if enemy.type == "boss" {
                let boss = BossNode(position: CGPoint(x: enemy.x, y: enemy.y))
                world.addChild(boss)
            } else {
                let node = EnemyNode(type: enemy.type, position: CGPoint(x: enemy.x, y: enemy.y), range: enemy.range ?? 140)
                world.addChild(node)
            }
        }
    }

    private func spawnPosition(for level: LevelFile) -> CGPoint {
        if let checkpointID = store?.save.checkpointID,
           let checkpoint = level.checkpoints.first(where: { $0.id == checkpointID }) {
            return CGPoint(x: checkpoint.x, y: checkpoint.y + 54)
        }
        return CGPoint(x: level.playerSpawnX, y: level.playerSpawnY)
    }

    override func update(_ currentTime: TimeInterval) {
        guard let level, let store else { return }

        let inputX: CGFloat = (store.input.leftPressed ? -1 : 0) + (store.input.rightPressed ? 1 : 0)
        player.apply(horizontalInput: inputX)

        if store.input.jumpQueued {
            player.jump()
            store.input.jumpQueued = false
            HapticsService.shared.impact(.medium)
        }

        if store.input.fireQueued {
            shootIfPossible()
            store.input.fireQueued = false
        }

        player.updateAnimation()

        for enemy in world.children.compactMap({ $0 as? EnemyNode }) {
            enemy.tick()
        }

        for boss in world.children.compactMap({ $0 as? BossNode }) {
            boss.tick()
            if currentTime - lastBossShotTime > 1.8 {
                spawnBossProjectile(from: boss)
                lastBossShotTime = currentTime
            }
        }

        let clampedCameraX = max(size.width / 2, min(level.worldWidth - size.width / 2, player.position.x))
        cameraNode.position = CGPoint(x: clampedCameraX - size.width / 2, y: 0)

        if player.position.y < -size.height {
            respawnPlayer()
        }

        player.isInvulnerable = CACurrentMediaTime() < invulnerabilityUntil
    }

    private func shootIfPossible() {
        guard player.canShoot else { return }
        let dx: CGFloat = player.facingRight ? 420 : -420
        let projectile = ProjectileNode(
            owner: .player,
            position: CGPoint(x: player.position.x + (player.facingRight ? 28 : -28), y: player.position.y + 8),
            velocity: CGVector(dx: dx, dy: 0)
        )
        world.addChild(projectile)
        projectile.run(.sequence([.wait(forDuration: 1.5), .removeFromParent()]))
        HapticsService.shared.impact(.light)
    }

    private func spawnBossProjectile(from boss: BossNode) {
        let movingRight = boss.xScale >= 0
        let dx: CGFloat = movingRight ? -260 : 260
        let projectile = ProjectileNode(owner: .boss, position: boss.position, velocity: CGVector(dx: dx, dy: 0))
        world.addChild(projectile)
        projectile.run(.sequence([.wait(forDuration: 4.5), .removeFromParent()]))
    }

    private func respawnPlayer() {
        guard let level else { return }
        player.position = spawnPosition(for: level)
        player.resetForSpawn()
        invulnerabilityUntil = CACurrentMediaTime() + 1.4
        player.flashInvulnerability()
        HapticsService.shared.notify(.error)
    }

    func didBegin(_ contact: SKPhysicsContact) {
        let pair = ContactPair(contact)
        let names = pair.names

        if pair.matches(WorldNodeName.playerFoot, WorldNodeName.ground) {
            player.groundContacts += 1
        }

        if pair.matches(WorldNodeName.coin, WorldNodeName.player) {
            pair.node(named: WorldNodeName.coin)?.removeFromParent()
            store?.collectCoin()
            HapticsService.shared.impact(.light)
            return
        }

        if let powerNodeName = names.first(where: { $0.hasPrefix(WorldNodeName.powerUpPrefix) }) {
            let kind = PowerUpKind(rawValue: powerNodeName.replacingOccurrences(of: WorldNodeName.powerUpPrefix, with: "")) ?? .fireFlower
            pair.node(named: powerNodeName)?.removeFromParent()
            player.configure(powerUp: kind)
            store?.unlock(kind)
            HapticsService.shared.notify(.success)
            return
        }

        if let checkpointName = names.first(where: { $0.hasPrefix(WorldNodeName.checkpointPrefix) }) {
            let checkpointID = checkpointName.replacingOccurrences(of: WorldNodeName.checkpointPrefix, with: "")
            if let levelNumber = store?.save.currentLevel {
                store?.setCheckpoint(checkpointID, level: levelNumber)
            }
            HapticsService.shared.impact(.soft)
            return
        }

        if pair.matches(WorldNodeName.goal, WorldNodeName.player), levelComplete == false {
            levelComplete = true
            HapticsService.shared.notify(.success)
            if let store, store.save.currentLevel < 3 {
                store.finishCurrentLevel()
                run(.sequence([.wait(forDuration: 0.45), .run { [weak self] in self?.loadCurrentLevel() }]))
            } else {
                showMessage("You won!")
            }
            return
        }

        if (names.contains(where: { $0.hasPrefix(WorldNodeName.enemyPrefix) }) || names.contains(WorldNodeName.bossProjectile) || names.contains(WorldNodeName.boss)),
           names.contains(WorldNodeName.player) {
            guard player.isInvulnerable == false else { return }
            if player.activePowerUp == .shield {
                player.configure(powerUp: nil)
                store?.runtimePowerUp = nil
                HapticsService.shared.notify(.warning)
                invulnerabilityUntil = CACurrentMediaTime() + 0.8
            } else {
                respawnPlayer()
            }
            return
        }

        if pair.matchesOneOf([WorldNodeName.projectile], withPrefix: WorldNodeName.enemyPrefix) {
            pair.firstNode(where: { $0.name?.hasPrefix(WorldNodeName.enemyPrefix) == true })?.removeFromParent()
            pair.node(named: WorldNodeName.projectile)?.removeFromParent()
            store?.addPoints(50)
            HapticsService.shared.impact(.rigid)
            return
        }

        if pair.matches(WorldNodeName.projectile, WorldNodeName.boss) {
            pair.node(named: WorldNodeName.projectile)?.removeFromParent()
            if let boss = pair.firstNode(where: { $0 is BossNode }) as? BossNode {
                boss.health -= 1
                HapticsService.shared.impact(.heavy)
                if boss.health <= 0 {
                    boss.removeFromParent()
                    store?.addPoints(500)
                    HapticsService.shared.notify(.success)
                }
            }
            return
        }

        if pair.matches(WorldNodeName.bossProjectile, WorldNodeName.ground) {
            pair.node(named: WorldNodeName.bossProjectile)?.removeFromParent()
            return
        }

        if pair.matches(WorldNodeName.projectile, WorldNodeName.ground) {
            pair.node(named: WorldNodeName.projectile)?.removeFromParent()
        }
    }

    func didEnd(_ contact: SKPhysicsContact) {
        let pair = ContactPair(contact)
        if pair.matches(WorldNodeName.playerFoot, WorldNodeName.ground) {
            player.groundContacts = max(0, player.groundContacts - 1)
        }
    }

    private func color(for power: PowerUpKind) -> SKColor {
        switch power {
        case .fireFlower: return .systemOrange
        case .shield: return .systemMint
        case .speedBoost: return .systemYellow
        }
    }

    private func showMessage(_ text: String) {
        let label = SKLabelNode(text: text)
        label.fontName = "AvenirNext-Bold"
        label.fontSize = 28
        label.zPosition = 300
        label.position = .zero
        cameraNode.removeAllChildren()
        cameraNode.addChild(label)
    }

    deinit {
        if let controllerObserver {
            NotificationCenter.default.removeObserver(controllerObserver)
        }
    }
}

private enum WorldNodeName {
    static let player = "player"
    static let playerFoot = "playerFoot"
    static let ground = "ground"
    static let coin = "coin"
    static let goal = "goal"
    static let projectile = "projectile"
    static let bossProjectile = "bossProjectile"
    static let boss = "boss"

    static let powerUpPrefix = "powerup:"
    static let checkpointPrefix = "checkpoint:"
    static let enemyPrefix = "enemy:"

    static func powerUp(_ kind: PowerUpKind) -> String { powerUpPrefix + kind.rawValue }
    static func checkpoint(_ id: String) -> String { checkpointPrefix + id }
}

private struct ContactPair {
    let first: SKNode?
    let second: SKNode?

    init(_ contact: SKPhysicsContact) {
        first = contact.bodyA.node
        second = contact.bodyB.node
    }

    var names: [String] { [first?.name ?? "", second?.name ?? ""] }

    func matches(_ a: String, _ b: String) -> Bool {
        names.contains(a) && names.contains(b)
    }

    func matchesOneOf(_ namesToMatch: [String], withPrefix prefix: String) -> Bool {
        let hasExact = names.contains(where: { namesToMatch.contains($0) })
        let hasPrefix = names.contains(where: { $0.hasPrefix(prefix) })
        return hasExact && hasPrefix
    }

    func node(named name: String) -> SKNode? {
        if first?.name == name { return first }
        if second?.name == name { return second }
        return nil
    }

    func firstNode(where predicate: (SKNode) -> Bool) -> SKNode? {
        if let first, predicate(first) { return first }
        if let second, predicate(second) { return second }
        return nil
    }
}
