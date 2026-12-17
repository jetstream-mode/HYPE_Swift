import HYPE_Swift

/// Squares on a circle.
final class HCircleLayout001: ExampleSketch {
    private let numAssets = 50
    private var rects: [HRect] = []
    private lazy var layout = HCircleLayout(
        center: [width / 2, height / 2, 0], radius: 300, angleStep: 360 / Float(numAssets)
    )

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let rect = HRect(size: 20, cornerRadius: 4)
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
