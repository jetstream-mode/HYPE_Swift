import HYPE_Swift

/// Random colors.
final class HGridLayout003: ExampleSketch {
    private let gridCols = 20
    private let gridRows = 20
    private let gridSpacingX: Float = 40
    private let gridSpacingY: Float = 40
    private lazy var gridStartX: Float = -(gridSpacingX * Float(gridCols - 1)) / 2
    private lazy var gridStartY: Float = -(gridSpacingY * Float(gridRows - 1)) / 2
    private lazy var gridMax = gridCols * gridRows
    private var rects: [HRect] = []
    private lazy var layout = HGridLayout(
        columns: gridCols, start: [gridStartX, gridStartY, 0], spacing: [gridSpacingX, gridSpacingY, 0]
    )
    private var colors = HColorPool()

    override func setup() {
        colors.add(.white, count: 9)
        colors.add(HColor(hex: 0xECECEC), count: 9)
        colors.add(HColor(hex: 0xCCCCCC), count: 9)
        colors.add(HColor(hex: 0x333333), count: 3)
        colors.add(HColor(hex: 0x0095A8), count: 2)
        colors.add(HColor(hex: 0x00616F), count: 2)
        colors.add(HColor(hex: 0xFF3300))
        colors.add(HColor(hex: 0xFF6600))
        for i in 0..<gridMax {
            let point = layout.point(at: i)
            let rect = HRect(size: 50, cornerRadius: 4)
            rect.stroke = nil
            rect.fill = colors.randomColor()
            rect.anchor = .center
            rect.rotation.z = 45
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
