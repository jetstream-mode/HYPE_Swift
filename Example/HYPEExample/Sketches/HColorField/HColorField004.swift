import HYPE_Swift

/// A field of spheres.
final class HColorField004: ExampleSketch {
    private let gridCols = 9
    private let gridRows = 7
    private let gridDepth = 9
    private lazy var numAssets = gridCols * gridRows * gridDepth
    private var spheres: [HSphere] = []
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
            let sphere = HSphere(radius: 56)
            sphere.stroke = nil
            sphere.fill = .black
            sphere.position = point
            colors.apply(to: sphere)
            spheres.append(sphere)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.push()
        g.translate([centerX, centerY, -1120])
        g.rotateY(degrees: Float(frameCount))
        g.translate(x: -centerX, y: -centerY)
        g.lights()
        g.sphereDetail = 10
        spheres.forEach { $0.draw(in: g) }
        drawAxes()
        g.pop()
    }
}
