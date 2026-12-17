import HYPE_Swift

/// A circle roughened by noise.
final class HCircleLayout004: ExampleSketch {
    private let numAssets = 200
    private var rects: [HRect] = []
    private lazy var layout = HCircleLayout(
        center: [width / 2, height / 2, 0], radius: 280, angleStep: 360 / Float(numAssets), noiseAmount: 150
    )

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let rect = HRect(width: 2, height: 100, cornerRadius: 4)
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
