import HYPE_Swift

/// Tiles that make a maze.
final class HGridLayout006: ExampleSketch {
    private let numAssets = 121
    private let dSize: Float = 70
    private lazy var d1 = HShape(svg("HGridLayout_art6.svg"))
    private var shapes: [HShape] = []
    private lazy var layout = HGridLayout(columns: 11, start: [100, 100, 0], spacing: [dSize, dSize, 0])

    override func setup() {
        d1.overridesStyle = true
        d1.stroke = HStroke(HColor(hex: 0x999999))
        d1.fill = HColor(hex: 0x242424)
        d1.anchor = .center
        d1.resize(to: dSize)
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let shape = d1.copy()
            shape.rotation.z = Float(Int.random(in: 0..<4) * 90)
            shape.position = point
            shapes.append(shape)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        shapes.forEach { $0.draw(in: g) }
        drawGuides()
    }
}
