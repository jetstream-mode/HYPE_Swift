import HYPE_Swift

/// Dots in all directions.
final class HVelocity002: ExampleSketch {
    private let numAssets = 72
    private var ellipses: [HEllipse] = []
    private var velocities: [HVelocity] = []
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)

    override func setup() {
        for i in 0..<numAssets {
            let ellipse = HEllipse(radius: 7)
            ellipse.stroke = nil
            ellipse.fill = colors.randomColor()
            ellipse.anchor = .center
            let speed = 1.5 + (Float(i % 4) * 0.75)
            let direction = Float(i) * (360 / Float(numAssets))
            let velocity = HVelocity(
                position: [centerX, centerY, 0], velocity: HVelocity.vector(speed, degrees: direction)
            )
            ellipses.append(ellipse)
            velocities.append(velocity)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<numAssets {
            velocities[i].run()
            if velocities[i].position.x < 0 || velocities[i].position.x > width || velocities[i].position.y < 0 || velocities[i].position.y > height {
                velocities[i].position = [centerX, centerY, 0]
            }
            ellipses[i].position = velocities[i].position
            ellipses[i].draw(in: g)
        }
        drawGuides()
    }
}
