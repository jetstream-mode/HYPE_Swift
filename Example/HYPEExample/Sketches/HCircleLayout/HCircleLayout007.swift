import HYPE_Swift

/// A fan.
final class HCircleLayout007: ExampleSketch {
    private let numAssets = 50
    private var rects: [HRect] = []
    private lazy var layout = HCircleLayout(
        center: [width / 2, height / 2, 0], radius: 280, angleStep: 180 / Float(numAssets), startAngle: -90
    )

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let rect = HRect(width: 100, height: 1)
            rect.stroke = nil
            rect.fill = HColor(hex: 0xECECEC)
            rect.anchor = .center
            rect.rotation.z = layout.angle(at: i)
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
