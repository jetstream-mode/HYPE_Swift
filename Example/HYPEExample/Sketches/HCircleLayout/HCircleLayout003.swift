import HYPE_Swift

/// Bars that point outward.
final class HCircleLayout003: ExampleSketch {
    private let numAssets = 50
    private var rects: [HRect] = []
    private lazy var layout = HCircleLayout(
        center: [width / 2, height / 2, 0], radius: 300, angleStep: 360 / Float(numAssets)
    )

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let rect = HRect(width: 20, height: 80, cornerRadius: 4)
            rect.stroke = nil
            rect.fill = HColor(hex: 0xECECEC)
            rect.anchor = .center
            rect.rotation.z = layout.angle(at: i) + 90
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
