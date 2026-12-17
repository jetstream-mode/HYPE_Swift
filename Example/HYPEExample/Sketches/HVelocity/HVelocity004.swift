import HYPE_Swift

/// Balls that bounce: touch to throw.
final class HVelocity004: ExampleSketch {
    private let numAssets = 14
    private var ellipses: [HEllipse] = []
    private var velocities: [HVelocity] = []
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)
    private let gravity: Float = 0.4
    private let bounce: Float = 0.85

    override func setup() {
        for _ in 0..<numAssets {
            let ellipse = HEllipse(radius: Float(14 + Int.random(in: 0..<4) * 10))
            ellipse.stroke = nil
            ellipse.fill = colors.randomColor()
            ellipse.anchor = .center
            ellipses.append(ellipse)
            velocities.append(HVelocity(acceleration: HVelocity.vector(gravity, degrees: 90)))
        }
        throwAll()
    }

    override func draw() {
        g.background(backgroundColor)
        for (ellipse, velocity) in zip(ellipses, velocities) {
            velocity.run()
            let radius = ellipse.width / 2
            if velocity.position.y > height - radius {
                velocity.position.y = height - radius
                velocity.velocity.y *= -bounce
            }
            if velocity.position.x < radius || velocity.position.x > width - radius {
                velocity.position.x = min(max(velocity.position.x, radius), width - radius)
                velocity.velocity.x *= -1
            }
            ellipse.position = velocity.position
            ellipse.draw(in: g)
        }
        drawGuides()
    }

    override func touchBegan() {
        throwAll()
    }

    private func throwAll() {
        for velocity in velocities {
            velocity.position = [.random(in: 100..<(width - 100)), .random(in: 100..<(height / 2)), 0]
            velocity.velocity = [.random(in: -6..<6), 0, 0]
        }
    }
}
