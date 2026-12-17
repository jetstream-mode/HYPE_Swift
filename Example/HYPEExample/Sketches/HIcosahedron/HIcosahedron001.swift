import HYPE_Swift

/// Icosahedrons on a sphere, inside each other.
final class HIcosahedron001: ExampleSketch {
    private let d1 = HIcosahedron(size: 200)

    override func setup() {
        d1.stroke = HStroke(.black)
        d1.fill = .white
        d1.position = [centerX, centerY, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        g.lights()
        d1.rotation.y = HMath.map(touchLocation.x, from: 0, width, to: -180, 180)
        d1.draw(in: g)
        drawGuides()
    }
}
