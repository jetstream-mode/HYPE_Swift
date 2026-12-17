import HYPE_Swift

/// Drag to move the pole.
final class HMagneticField004: ExampleSketch {
    private let numAssets = 930
    private var shapes: [HShape] = []
    private let layout = HGridLayout(columns: 31, start: [15, 30, 0], spacing: [29, 29, 0])
    private lazy var field = HMagneticField(poles: [
        HMagneticField.Pole(x: centerX, y: centerY, polarity: -1)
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
            shapes.append(shape)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        field.poles[0].position = touchLocation
        for i in 0..<numAssets {
            shapes[i].rotation.z = field.rotation(at: shapes[i].position)
            shapes[i].draw(in: g)
        }
        drawGuides()
    }
}
