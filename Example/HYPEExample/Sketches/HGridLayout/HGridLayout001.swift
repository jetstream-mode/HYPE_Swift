import HYPE_Swift

/// A grid of squares.
final class HGridLayout001: ExampleSketch {
    private let gridCols = 10
    private let gridRows = 10
    private let gridSpacingX: Float = 80
    private let gridSpacingY: Float = 80
    private let gridStartX: Float = 90
    private let gridStartY: Float = 90
    private lazy var gridMax = gridCols * gridRows
    private var rects: [HRect] = []
    private lazy var layout = HGridLayout(
        columns: gridCols, start: [gridStartX, gridStartY, 0], spacing: [gridSpacingX, gridSpacingY, 0]
    )

    override func setup() {
        for i in 0..<gridMax {
            let point = layout.point(at: i)
            let rect = HRect(size: 40)
            rect.stroke = nil
            rect.fill = HColor(hex: 0xECECEC)
            rect.anchor = .center
            rect.position = point
            rects.append(rect)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        rects.forEach { $0.draw(in: g) }
        drawGuides()
    }
}
