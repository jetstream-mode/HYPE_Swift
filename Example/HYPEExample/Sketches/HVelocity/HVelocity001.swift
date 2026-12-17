import HYPE_Swift

/// A square at a steady speed.
final class HVelocity001: ExampleSketch {
    private let d1 = HRect(size: 100, cornerRadius: 6)
    private let velocity = HVelocity()

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF3300)
        d1.anchor = .center
        d1.rotation.z = 45
        velocity.position = [0, centerY, 0]
        velocity.velocity = HVelocity.vector(4, degrees: 0)
    }

    override func draw() {
        g.background(backgroundColor)
        velocity.run()
        if velocity.position.x > width {
            velocity.position = [0, centerY, 0]
        }
        d1.position = velocity.position
        d1.draw(in: g)
        drawGuides()
    }
}
