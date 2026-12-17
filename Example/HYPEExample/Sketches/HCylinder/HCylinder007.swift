import HYPE_Swift

/// Twelve sides.
final class HCylinder007: ExampleSketch {
    private let d1 = HCylinder(size: 250)

    override func setup() {
        d1.stroke = HStroke(HColor(hex: 0xCCCCCC))
        d1.fill = HColor(hex: 0xFF3300)
        d1.position = [centerX, centerY, 0]
        d1.sides = 12
        d1.strokesSides = true
        d1.hasTop = false
        d1.hasBottom = false
        d1.texture = bitmap("HCylinder_tex1.png")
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
