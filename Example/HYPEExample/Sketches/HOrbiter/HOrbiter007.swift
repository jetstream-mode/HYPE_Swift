import HYPE_Swift

/// Three arms that draw: touch for others.
final class HOrbiter007: ExampleSketch {
    private let armRadius: [Float] = [220, 120, 60]
    private var orbiters: [HOrbiter] = []
    private let d1 = HEllipse(radius: 3)
    private lazy var canvas = HCanvas(width: width, height: height)

    override func setup() {
        for (i, speed) in [0.3, -0.93, 2.19].enumerated() {
            orbiters.append(HOrbiter(
                center: [centerX, centerY, 0], radius: armRadius[i], speed: Float(speed), parent: orbiters.last
            ))
        }
        d1.stroke = nil
        d1.fill = assetColor
        d1.anchor = .center
        canvas.clearsEachFrame = false
        canvas.add(d1)
    }

    override func draw() {
        g.background(backgroundColor)
        orbiters[2].run()  // runs its parents too
        d1.position = orbiters[2].position
        canvas.draw(in: g)

        let stroke = HStroke(HColor(hex: 0x666666))
        var start: HVector = [centerX, centerY, 0]
        for orbiter in orbiters {
            g.line(from: start, to: orbiter.position, stroke: stroke)
            g.ellipse(center: start, width: orbiter.radius * 2, height: orbiter.radius * 2, fill: nil, stroke: stroke)
            start = orbiter.position
        }
        drawGuides()
    }

    override func touchBegan() {
        for (i, orbiter) in orbiters.enumerated() {
            orbiter.speed = .random(in: -2.5..<2.5) / Float(orbiters.count - i)
        }
        canvas.clear()
    }
}
