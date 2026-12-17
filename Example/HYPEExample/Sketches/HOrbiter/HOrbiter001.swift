import HYPE_Swift

/// A square in orbit.
final class HOrbiter001: ExampleSketch {
    private let d1 = HRect(size: 70, cornerRadius: 6)
    private lazy var orb = HOrbiter(center: [centerX, centerY, 0], radius: 300, speed: 1)

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF3300)
        d1.anchor = .center
        d1.rotation.z = 45
    }

    override func draw() {
        g.background(backgroundColor)
        g.ellipse(
            center: [centerX, centerY, 0], width: 600, height: 600, fill: nil, stroke: HStroke(HColor(hex: 0x666666))
        )
        orb.run()
        d1.position = orb.position
        d1.draw(in: g)
        drawGuides()
    }
}
