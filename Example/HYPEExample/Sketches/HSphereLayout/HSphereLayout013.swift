import HYPE_Swift

/// A spiral in moving lights.
final class HSphereLayout013: ExampleSketch {
    private let numAssets = 200
    private var solids: [HIcosahedron] = []
    private lazy var layout = HSphereLayout(
        center: [width / 2, height / 2, 0], radius: 280, arrangement: .spiral(points: 200, turns: 3.0001)
    )
    private let dSize: Float = 28
    private var oscSs: [HOscillator] = []
    private lazy var orb1 = HOrbiter3D(
        center: [centerX, centerY, 0], radius: 350, speed: Float.random(in: 0..<2) + 0.5,
        orbitSpeed: Float.random(in: 0..<2) + 0.5, angle: Float(Int.random(in: 0..<360)),
        orbitAngle: Float(Int.random(in: 0..<360))
    )
    private lazy var orb2 = HOrbiter3D(
        center: [centerX, centerY, 0], radius: 420, speed: Float.random(in: 0..<2) + 1,
        orbitSpeed: Float.random(in: 0..<2) + 0.5, angle: Float(Int.random(in: 0..<360)),
        orbitAngle: Float(Int.random(in: 0..<360))
    )

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let solid = HIcosahedron(size: dSize)
            solid.stroke = nil
            solid.position = point
            layout.turnOutward(solid, at: i)
            let oscS = HOscillator(from: 0.5, to: 1.5, speed: 1.5, frequency: 1.6, step: Float(i * 3))
            solids.append(solid)
            oscSs.append(oscS)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.push()
        if isTouching { rotateStageWithTouch() }
        orb1.run()
        orb2.run()
        g.pointLight(HColor(hex: 0x232323), at: [centerX, height / 2.5, 420])
        g.pointLight(HColor(hex: 0xFF009C), at: orb1.position)
        g.pointLight(HColor(hex: 0x0064B4), at: orb2.position)
        for i in 0..<numAssets {
            oscSs[i].run()
            solids[i].resize(to: dSize * oscSs[i].value)
            solids[i].draw(in: g)
        }
        drawAxes()
        g.pop()
    }
}
