import HYPE_Swift

/// Four poles and 930 arrows.
final class HMagneticField001: ExampleSketch {
    private let numAssets = 930
    private var shapes: [HShape] = []
    private let layout = HGridLayout(columns: 31, start: [15, 30, 0], spacing: [29, 29, 0])
    private let field = HMagneticField(poles: [
        HMagneticField.Pole(x: 210, y: 245, polarity: 1),
        HMagneticField.Pole(x: 686, y: 245, polarity: 1),
        HMagneticField.Pole(x: 210, y: 686, polarity: -1),
        HMagneticField.Pole(x: 686, y: 686, polarity: -1)
    ])

    override func setup() {
        let arrow = HShape(svg("HMagneticField_arrow.svg"))
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let shape = arrow.copy()
            shape.overridesStyle = true
            shape.resize(to: 28)
            shape.anchor = .center
            shape.stroke = nil
            shape.fill = .white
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
