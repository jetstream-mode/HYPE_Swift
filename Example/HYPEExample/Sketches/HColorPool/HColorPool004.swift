import HYPE_Swift

/// Random colors that stay the same.
final class HColorPool004: ExampleSketch {
    private let gridCols = 126
    private let gridRows = 126
    private let gridSpacing: Float = 7
    private lazy var gridStart: Float = (width - (gridSpacing * Float(gridCols))) / 2
    private lazy var numAssets = gridCols * gridRows
    private var rects: [HRect] = []
    private lazy var layout = HGridLayout(
        columns: gridCols, start: [gridStart, gridStart, 0], spacing: [gridSpacing, gridSpacing, 0]
    )
    private var colors = HColorPool()

    override func setup() {
        colors.add(.white, count: 9)
        colors.add(HColor(hex: 0xF7F7F7), count: 9)
        colors.add(HColor(hex: 0xECECEC), count: 9)
        colors.add(HColor(hex: 0x0095A8), count: 6)
        colors.add(HColor(hex: 0x00616F), count: 6)
        colors.add(HColor(hex: 0x333333), count: 6)
        colors.add(HColor(hex: 0xFF3300))
        colors.add(HColor(hex: 0xFF6600))
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let rect = HRect(size: gridSpacing)
            rect.stroke = nil
            rect.fill = colors.color(seed: i * 3)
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
