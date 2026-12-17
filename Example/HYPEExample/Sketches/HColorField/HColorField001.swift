import HYPE_Swift

/// Two color spots on a grid.
final class HColorField001: ExampleSketch {
    private let numAssets = 10000
    private var rects: [HRect] = []
    private let layout = HGridLayout(columns: 100, start: [50, 50, 0], spacing: [8, 8, 0])
    private lazy var colors = HColorField(width: width, height: height, spots: [
        HColorField.Spot(x: 0, y: height / 2, color: HColor(hex: 0xFF0066), radius: 0.5),
        HColorField.Spot(x: width, y: height / 2, color: HColor(hex: 0x3300FF), radius: 0.5)
    ], parts: .fill)

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let rect = HRect(size: 7)
            rect.stroke = nil
            rect.fill = .black
            rect.position = point
            colors.apply(to: rect)
            rects.append(rect)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        rects.forEach { $0.draw(in: g) }
        drawGuides()
    }
}
