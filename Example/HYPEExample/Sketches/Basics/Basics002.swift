import HYPE_Swift

/// The named colors.
final class Basics002: ExampleSketch {
    private let palette: [HColor] = [
        .clear, .white, .black, .lightGray, .gray, .darkGray, .red, .green, .blue, .cyan, .yellow, .magenta
    ]
    private lazy var numAssets = palette.count
    private var rects: [HRect] = []
    private let layout = HGridLayout(columns: 3, start: [15, 15, 0], spacing: [295, 220, 0])

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let rect = HRect(width: 280, height: 206)
            rect.stroke = HStroke(HColor.black.opacity(150 / 255), width: 3)
            rect.fill = palette[i]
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
