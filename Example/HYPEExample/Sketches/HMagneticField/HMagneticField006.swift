import HYPE_Swift

/// Arrows swung around their points.
final class HMagneticField006: ExampleSketch {
    private let numAssets = 2500
    private var shapes: [HShape] = []
    private let layout = HGridLayout(columns: 50, start: [-84, -84, 0], spacing: [22, 22, 0])
    private let field = HMagneticField()
    private let numMagnets = 10

    override func setup() {
        for _ in 0..<numMagnets {
            if Int.random(in: 0..<2) == 0 {
                field.poles.append(
                    HMagneticField.Pole(x: Float.random(in: 0..<width), y: Float.random(in: 0..<height), polarity: 3)
                )
            } else {
                field.poles.append(
                    HMagneticField.Pole(x: Float.random(in: 0..<width), y: Float.random(in: 0..<height), polarity: -3)
                )
            }
        }
        let arrow = HShape(svg("HMagneticField_arrow.svg"))
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let shape = arrow.copy()
            shape.overridesStyle = true
            shape.resize(to: 28)
            shape.stroke = nil
            shape.setAnchor(x: -28, y: -28)
            shape.position = point
            shape.rotation.z = field.rotation(at: point)
            shapes.append(shape)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        shapes.forEach { $0.draw(in: g) }
        drawGuides()
    }
}
