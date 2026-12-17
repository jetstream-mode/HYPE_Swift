import HYPE_Swift

/// A spiral.
final class HPolarLayout001: ExampleSketch {
    private let numAssets = 300
    private var rects: [HRect] = []
    private lazy var layout = HPolarLayout(center: [width / 2, height / 2, 0], length: 1.4, angleStep: 5.73)

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let rect = HRect(size: 14, cornerRadius: 4)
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
