import HYPE_Swift

/// Corners in the colors of a field.
final class HPath009: ExampleSketch {
    private lazy var colorField = HColorField(width: width, height: height, spots: [
        HColorField.Spot(x: centerX - 275, y: centerY - 275, color: HColor(hex: 0xFF0000), radius: 0.5),
        HColorField.Spot(x: centerX + 275, y: centerY - 275, color: HColor(hex: 0x00FF00), radius: 0.5),
        HColorField.Spot(x: centerX - 275, y: centerY + 275, color: HColor(hex: 0xFFFF00), radius: 0.5),
        HColorField.Spot(x: centerX + 275, y: centerY + 275, color: HColor(hex: 0x0000FF), radius: 0.5)
    ])
    private let gridC = 7
    private let gridR = 7
    private let gridSpacingX: Float = 115
    private let gridSpacingY: Float = 115
    private lazy var gridStartX: Float = -(gridSpacingX * Float(gridC - 1)) / 2
    private lazy var gridStartY: Float = -(gridSpacingY * Float(gridR - 1)) / 2
    private lazy var numAssets = gridC * gridR
    private var paths: [HPath] = []
    private let dSize: Float = 100
    private lazy var layout = HGridLayout(
        columns: gridC, rows: gridR, start: [gridStartX, gridStartY, 0], spacing: [gridSpacingX, gridSpacingY, 0]
    )

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let ranEdges = Int.random(in: 5...10)
            let ranDepth = Float.random(in: 0.25..<0.75)
            let path = HPath.star(points: ranEdges, depth: ranDepth)
            path.resize(to: dSize)
            path.stroke = nil
            path.fill = .black
            path.vertexColorist = colorField
            path.setAnchor(x: (dSize / 2), y: (dSize / 2))
            path.rotation.z = Float(Int.random(in: 0..<360))
            path.position = [centerX + point.x, centerY + point.y, 0]
            paths.append(path)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        paths.forEach { $0.draw(in: g) }
        drawGuides()
    }
}
