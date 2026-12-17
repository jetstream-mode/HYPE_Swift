import HYPE_Swift

/// No top and no bottom.
final class HCylinder005: ExampleSketch {
    private let d1 = HCylinder(size: 250)

    override func setup() {
        d1.stroke = HStroke(.black)
        d1.fill = .white
        d1.position = [centerX, centerY, 0]
        d1.strokesSides = true
        d1.hasTop = false
        d1.hasBottom = false
    }

    override func draw() {
        g.background(backgroundColor)
        g.lights()
        d1.rotation.y = HMath.map(touchLocation.x, from: 0, width, to: -180, 180)
        d1.rotation.x = HMath.map(touchLocation.y, from: 0, height, to: -180, 180)
        d1.draw(in: g)
        drawGuides()
    }
}
