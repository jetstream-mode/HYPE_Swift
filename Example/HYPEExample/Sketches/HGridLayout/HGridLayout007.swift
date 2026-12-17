import HYPE_Swift

/// Six drawings in random colors.
final class HGridLayout007: ExampleSketch {
    private let numAssets = 121
    private let numShapes = 6
    private let dSize: Float = 70
    private var dShapes: [HShape] = []
    private var shapes: [HShape] = []
    private lazy var layout = HGridLayout(columns: 11, start: [100, 100, 0], spacing: [dSize, dSize, 0])
    private let colors = HColorPool(
        hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600, parts: .fill
    )

    override func setup() {
        for i in 0..<numShapes {
            let dShape = HShape(svg("HGridLayout_art\(i + 1).svg"))
            dShape.stroke = HStroke(.black, width: 2)
            dShape.anchor = .center
            dShape.resize(to: dSize)
            dShapes.append(dShape)
        }
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let shape = dShapes[Int.random(in: 0..<numShapes)].copy()
            shape.rotation.z = Float(Int.random(in: 0..<4) * 90)
            shape.position = point
            shape.colorChildren(with: colors)
            shapes.append(shape)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        shapes.forEach { $0.draw(in: g) }
        drawGuides()
    }
}
