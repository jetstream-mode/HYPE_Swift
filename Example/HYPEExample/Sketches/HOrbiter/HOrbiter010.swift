import HYPE_Swift

/// A drawing by three orbits.
final class HOrbiter010: ExampleSketch {
    private let d1 = HEllipse(radius: 1.5)
    private lazy var orb1 = HOrbiter(center: [centerX, centerY, 0], radius: 280, speed: 1)
    private lazy var orb2 = HOrbiter(radius: 70, speed: 4, parent: orb1)
    private lazy var orb3 = HOrbiter(radius: 28, speed: 16, parent: orb2)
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
        orb3.run()
        d1.position = orb3.position
        canvas.draw(in: g)
        drawGuides()
    }
}
