import SpriteKit
import UIKit

enum AnimationState: String {
    case idle, run, jump, fall, fire
    case walker, flyer, boss, bossAttack
}

final class SpriteAnimator {
    static let shared = SpriteAnimator()
    private var cache: [String: [SKTexture]] = [:]

    func textures(for state: AnimationState, size: CGSize, frameCount: Int = 3) -> [SKTexture] {
        let key = "\(state.rawValue)-\(Int(size.width))x\(Int(size.height))-\(frameCount)"
        if let cached = cache[key] { return cached }
        let frames = (0..<frameCount).map { frame in
            let renderer = UIGraphicsImageRenderer(size: size)
            let image = renderer.image { ctx in
                UIColor.clear.setFill(); ctx.fill(CGRect(origin: .zero, size: size))
                let rect = CGRect(x: 3, y: 3, width: size.width - 6, height: size.height - 6)
                color(for: state).setFill()
                UIBezierPath(roundedRect: rect, cornerRadius: 10).fill()
                UIColor.white.setFill()
                let eyeX = size.width * 0.62 + CGFloat((frame % 2 == 0 ? 1 : -1) * 3)
                UIBezierPath(ovalIn: CGRect(x: eyeX, y: size.height * 0.28, width: 8, height: 8)).fill()
                UIColor.black.setFill()
                UIBezierPath(ovalIn: CGRect(x: eyeX + 2, y: size.height * 0.31, width: 4, height: 4)).fill()
                if state == .run || state == .walker {
                    UIColor.black.withAlphaComponent(0.2).setFill()
                    UIBezierPath(roundedRect: CGRect(x: 8 + CGFloat(frame * 3), y: size.height - 12, width: 10, height: 6), cornerRadius: 3).fill()
                    UIBezierPath(roundedRect: CGRect(x: size.width - 22 - CGFloat(frame * 3), y: size.height - 12, width: 10, height: 6), cornerRadius: 3).fill()
                }
            }
            return SKTexture(image: image)
        }
        cache[key] = frames
        return frames
    }

    private func color(for state: AnimationState) -> UIColor {
        switch state {
        case .idle: return .systemRed
        case .run: return .systemOrange
        case .jump: return .systemYellow
        case .fall: return .systemPink
        case .fire: return .systemMint
        case .walker: return .systemPurple
        case .flyer: return .systemIndigo
        case .boss: return .black
        case .bossAttack: return .darkGray
        }
    }
}
