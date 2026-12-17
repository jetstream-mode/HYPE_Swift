import HYPE_Swift

/// A fountain.
final class HVelocity003: ExampleSketch {
    private let numAssets = 150
    private var numActive = 0
    private var ellipses: [HEllipse] = []
    private var velocities: [HVelocity] = []
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)
    private lazy var timer = HTimer(seconds: 0.03, cycles: numAssets)
    private let gravity: Float = 0.25

    override func setup() {
        for i in 0..<numAssets {
            let ellipse = HEllipse(radius: 6)
            ellipse.stroke = nil
            ellipse.fill = colors.randomColor()
            ellipse.anchor = .center
            let velocity = HVelocity(acceleration: HVelocity.vector(gravity, degrees: 90))
            ellipses.append(ellipse)
            velocities.append(velocity)
            launch(i: i)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        timer.run()
        if timer.hasFired {
            numActive += 1
        }
        for i in 0..<numActive {
            velocities[i].run()
            if velocities[i].position.y > height + 20 {
                launch(i: i)
            }
            ellipses[i].position = velocities[i].position
            ellipses[i].draw(in: g)
        }
        drawGuides()
    }

    private func launch(i: Int) {
        velocities[i].position = [centerX, height - 60, 0]
        velocities[i].velocity = HVelocity.vector(Float.random(in: 11..<16), degrees: Float.random(in: -102..<(-78)))
    }
}
