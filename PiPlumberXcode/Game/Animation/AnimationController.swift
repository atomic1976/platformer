
import SpriteKit

final class AnimationController {
    private unowned let node: SKSpriteNode
    private let textureProvider: (AnimationState, CGSize) -> [SKTexture]
    private(set) var state: AnimationState
    private let frameTime: TimeInterval
    private let actionKey = "anim"

    init(node: SKSpriteNode,
         initialState: AnimationState,
         frameTime: TimeInterval = 0.12,
         textureProvider: @escaping (AnimationState, CGSize) -> [SKTexture] = { state, size in
             SpriteAnimator.shared.textures(for: state, size: size)
         }) {
        self.node = node
        self.state = initialState
        self.frameTime = frameTime
        self.textureProvider = textureProvider
        play(initialState, force: true)
    }

    func play(_ newState: AnimationState, force: Bool = false) {
        guard force || newState != state else { return }
        state = newState
        node.removeAction(forKey: actionKey)
        let textures = textureProvider(newState, node.size)
        guard textures.isEmpty == false else { return }
        node.texture = textures.first
        let action = SKAction.repeatForever(.animate(with: textures, timePerFrame: frameTime, resize: false, restore: false))
        node.run(action, withKey: actionKey)
    }
}
