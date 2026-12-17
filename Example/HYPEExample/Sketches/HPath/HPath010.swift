import HYPE_Swift

/// Corners in the colors of an image.
final class HPath010: ExampleSketch {
    private lazy var colors = HPixelColorist(bitmap("HPath_color.jpg"))
    private let gridC = 7
    private let gridR = 7
    private let gridSpacingX: Float = 115
    private let gridSpacingY: Float = 115
    private lazy var gridStartX: Float = -(gridSpacingX * Float(gridC - 1)) / 2
    private lazy var gridStartY: Float = -(gridSpacingY * Float(gridR - 1)) / 2
    private lazy var numAssets = gridC * gridR
    private var paths: [HPath] = []
    private var positions: [HVector] = []
    private let dSize: Float = 100
    private lazy var layout = HGridLayout(
        columns: gridC, rows: gridR, start: [gridStartX, gridStartY, 0], spacing: [gridSpacingX, gridSpacingY, 0]
    )

    override func setup() {
        for i in 0..<numAssets {
            positions.append(layout.point(at: i))
            let ranEdges = Int.random(in: 5...10)
            let ranDepth = Float.random(in: 0.25..<0.75)
            let path = HPath.star(points: ranEdges, depth: ranDepth)
            path.resize(to: dSize)
            path.stroke = nil
            path.fill = .black
            path.vertexColorist = colors
            path.setAnchor(x: (dSize / 2), y: (dSize / 2))
            path.rotation.z = Float(Int.random(in: 0..<360))
            path.position = [centerX, centerY, 0]
            paths.append(path)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<numAssets {
            g.push()
            g.translate(x: positions[i].x, y: positions[i].y)
            paths[i].draw(in: g)
            g.pop()
        }
        drawGuides()
    }
}
