import HYPE_Swift

/// A spiral of four arms.
final class HPolarLayout004: ExampleSketch {
    private let numAssets = 300
    private var rects: [HRect] = []
    private let dSize: Float = 14
    private lazy var layout = HPolarLayout(
        center: [width / 2, height / 2, 0], length: 1.4, angleStep: 22.918, scaleStep: 0.0036
    )

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let rect = HRect(size: dSize, cornerRadius: 4)
            rect.stroke = nil
            rect.fill = HColor(hex: 0xECECEC)
            rect.anchor = .center
            rect.resize(to: dSize * layout.scale(at: i))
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
