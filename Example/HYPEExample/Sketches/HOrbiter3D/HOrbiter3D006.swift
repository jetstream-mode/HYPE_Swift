import HYPE_Swift

/// A moon around a planet.
final class HOrbiter3D006: ExampleSketch {
    private let d1 = HRect(size: 70, cornerRadius: 6)
    private lazy var orb1 = HOrbiter3D(center: [centerX, centerY, 0], radius: 280, speed: -1)
    private lazy var orb2 = HOrbiter3D(center: [centerX, centerY, 0], radius: 105, speed: 5, parent: orb1)

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF3300)
        d1.anchor = .center
        d1.rotation.z = 45
    }

    override func draw() {
        g.background(backgroundColor)
        orb2.run()
        d1.position = orb2.position
        d1.draw(in: g)
        g.push()
        g.translate([centerX, centerY, 0])
        g.sphereDetail = 20
        g.sphere(radius: 280, fill: nil, stroke: HStroke(HColor(hex: 0x333333)))
        g.pop()
        g.push()
        g.translate(orb1.position)
        g.sphereDetail = 20
        g.sphere(radius: 105, fill: nil, stroke: HStroke(HColor(hex: 0x4D4D4D)))
        g.pop()
        drawGuides()
    }
}
