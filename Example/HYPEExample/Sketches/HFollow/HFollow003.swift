import HYPE_Swift

/// It springs back.
final class HFollow003: ExampleSketch {
    private let d1 = HRect(size: 140, cornerRadius: 56)
    private lazy var follow = HFollow(position: [centerX, centerY, 0], ease: 0.1, spring: 0.95)

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0xECECEC)
        d1.position = [centerX, centerY, 0]
        d1.anchor = .center
        d1.rotation.z = 45
    }

    override func draw() {
        g.background(backgroundColor)
        if hasBeenTouched { follow.goal = touchLocation }
        follow.run()
        d1.position = follow.position
        d1.draw(in: g)
        drawGuides()
    }
}
