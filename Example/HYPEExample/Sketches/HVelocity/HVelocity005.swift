import HYPE_Swift

/// Touch to throw a dot there.
final class HVelocity005: ExampleSketch {
    private let numAssets = 60
    private var nextIndex = 0
    private var ellipses: [HEllipse] = []
    private var velocities: [HVelocity] = []
    private lazy var dFrames: [Int] = Array(repeating: 0, count: numAssets)
    private lazy var dUsed: [Bool] = Array(repeating: false, count: numAssets)
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)
    private let gravity: Float = 0.3
    private let flightFrames = 60

    override func setup() {
        for _ in 0..<numAssets {
            let ellipse = HEllipse(radius: 7)
            ellipse.stroke = nil
            ellipse.fill = colors.randomColor()
            ellipse.anchor = .center
            let velocity = HVelocity()
            ellipses.append(ellipse)
            velocities.append(velocity)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<numAssets {
            if !dUsed[i] {
                continue
            }
            if dFrames[i] > 0 {
                velocities[i].run()
                dFrames[i] -= 1
                if dFrames[i] == 0 {
                    velocities[i].velocity = HVelocity.vector(0, degrees: 0)
                    velocities[i].acceleration = HVelocity.vector(0, degrees: 0)
                }
            }
            ellipses[i].position = velocities[i].position
            ellipses[i].draw(in: g)
        }
        g.text(
            "Touch anywhere to throw a dot to that spot", x: centerX, y: height - 20, size: 24, isCentered: true,
            fill: .white
        )
        drawGuides()
        drawMarker(at: [centerX, height - 60, 0])
    }

    override func touchBegan() {
        velocities[nextIndex].position = [centerX, height - 60, 0]
        velocities[nextIndex].acceleration = HVelocity.vector(gravity, degrees: 90)
        velocities[nextIndex].launch(to: touchLocation, frames: flightFrames)
        dFrames[nextIndex] = flightFrames
        dUsed[nextIndex] = true
        nextIndex = (nextIndex + 1) % numAssets
    }
}
