import HYPE_Swift

/// A circle set back in depth.
final class HCircleLayout002: ExampleSketch {
    private let numAssets = 100
    private var rects: [HRect] = []
    private lazy var layout = HCircleLayout(
        center: [width / 2, height / 2, -250], radius: 300, angleStep: 360 / Float(numAssets)
    )

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let rect = HRect(size: 10)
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
