import HYPE_Swift

/// A grid around the center.
final class HGridLayout002: ExampleSketch {
    private let gridCols = 10
    private let gridRows = 10
    private let gridSpacingX: Float = 30
    private let gridSpacingY: Float = 30
    private lazy var gridStartX: Float = -(gridSpacingX * Float(gridCols - 1)) / 2
    private lazy var gridStartY: Float = -(gridSpacingY * Float(gridRows - 1)) / 2
    private lazy var gridMax = gridCols * gridRows
    private var rects: [HRect] = []
    private lazy var layout = HGridLayout(
        columns: gridCols, start: [gridStartX, gridStartY, 0], spacing: [gridSpacingX, gridSpacingY, 0]
    )

    override func setup() {
        for i in 0..<gridMax {
            let point = layout.point(at: i)
            let rect = HRect(size: 27)
            rect.stroke = nil
            rect.fill = HColor(hex: 0xECECEC)
            rect.anchor = .center
            rect.position = [centerX - point.x, centerY - point.y, 0]
            rects.append(rect)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        rects.forEach { $0.draw(in: g) }
        drawGuides()
    }
}
