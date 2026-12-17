import HYPE_Swift

/// The orbit turns too.
final class HOrbiter3D002: ExampleSketch {
    private let d1 = HRect(size: 70, cornerRadius: 6)
    private lazy var orb = HOrbiter3D(center: [centerX, centerY, 0], radius: 350, speed: 1.5, orbitSpeed: 0.2)

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF3300)
        d1.anchor = .center
        d1.rotation.z = 45
    }

    override func draw() {
        g.background(backgroundColor)
        orb.run()
        d1.position = orb.position
        d1.draw(in: g)
        g.push()
        g.translate([centerX, centerY, 0])
        g.sphereDetail = 20
        g.sphere(radius: 280, fill: nil, stroke: HStroke(HColor(hex: 0x666666)))
        g.pop()
        drawGuides()
    }
}
