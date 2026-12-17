import HYPE_Swift

/// Spheres that grow and shrink.
final class HColorField005: ExampleSketch {
    private let gridCols = 9
    private let gridRows = 7
    private let gridDepth = 9
    private lazy var numAssets = gridCols * gridRows * gridDepth
    private var spheres: [HSphere] = []
    private let sphereSize: Float = 56
    private var oscSs: [HOscillator] = []
    private lazy var layout = HGridLayout(
        columns: gridCols, rows: gridRows, start: [width / 2 - 840, height / 2 - 630, -840], spacing: [210, 210, 210]
    )
    private lazy var colors = HColorField(width: width, height: height, spots: [
        HColorField.Spot(x: 30, y: height / 2, color: HColor(hex: 0xFF0066), radius: 0.6),
        HColorField.Spot(x: width + 30, y: height / 2, color: HColor(hex: 0x3300FF), radius: 0.6)
    ], parts: .fill)

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let sphere = HSphere(radius: sphereSize)
            sphere.stroke = nil
            sphere.fill = .black
            sphere.position = point
            colors.apply(to: sphere)
            let oscS = HOscillator(from: 0.25, to: 2.5, speed: 0.25, frequency: 10, step: Float(i * 3))
            spheres.append(sphere)
            oscSs.append(oscS)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.push()
        g.translate([centerX, centerY, -1120])
        g.rotateY(degrees: Float(frameCount / 2))
        g.translate(x: -centerX, y: -centerY)
        g.lights()
        g.sphereDetail = 10
        for i in 0..<numAssets {
            oscSs[i].run()
            spheres[i].radius = sphereSize
            spheres[i].scale(by: oscSs[i].value)
            spheres[i].draw(in: g)
        }
        drawAxes()
        g.pop()
    }
}
