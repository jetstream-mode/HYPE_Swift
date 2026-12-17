import HYPE_Swift

/// A drawing by two orbits.
final class HOrbiter008: ExampleSketch {
    private let d1 = HEllipse(radius: 1.5)
    private lazy var orb1 = HOrbiter(center: [centerX, centerY, 0], radius: 168, speed: 1)
    private lazy var orb2 = HOrbiter(radius: 238, speed: -1.6, angle: -90, parent: orb1)
    private lazy var canvas = HCanvas(width: width, height: height)

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.clearsDepth = true
        d1.anchor = .center
        d1.fill = HColor(hex: 0xECECEC)
        d1.stroke = nil
        canvas.add(d1)
    }

    override func draw() {
        g.background(backgroundColor)
        orb2.run()
        d1.position = orb2.position
        canvas.draw(in: g)
        drawGuides()
    }
}
