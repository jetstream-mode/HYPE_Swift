import HYPE_Swift

/// The bounds of a turning square: drag.
final class HRotate005: ExampleSketch {
    private let d1 = HRect(size: 140, cornerRadius: 14)
    private let d2 = HRect(size: 100, cornerRadius: 14)
    private let rotator = HRotate(z: 1)
    private lazy var follow = HFollow(position: [centerX, centerY, 0])

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0x0095A8)
        d1.anchor = .center
        d2.stroke = HStroke(HColor(hex: 0xFF3300), width: 2)
        d2.fill = nil
    }

    override func draw() {
        g.background(backgroundColor)
        if hasBeenTouched { follow.goal = touchLocation }
        follow.run()
        rotator.run()
        d1.rotation.z = rotator.rotation.z
        d1.position = follow.position
        d1.draw(in: g)

        let bounds = d1.bounds
        d2.resize(width: Float(bounds.width), height: Float(bounds.height))
        d2.position = [Float(bounds.minX), Float(bounds.minY), 0]
        d2.draw(in: g)
        drawGuides()
    }
}
