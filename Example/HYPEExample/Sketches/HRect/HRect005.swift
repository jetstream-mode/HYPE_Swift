import HYPE_Swift

/// A copy.
final class HRect005: ExampleSketch {
    private lazy var m = width / 4
    private let d1 = HRect(size: 100, cornerRadius: 10)
    private lazy var d2 = d1.copy()

    override func setup() {
        d1.stroke = HStroke(HColor(hex: 0xFF3300), width: 3)
        d1.fill = HColor(hex: 0xECECEC)
        d1.anchor = .center
        d1.position = [centerX - m, centerY, 0]
        d2.position = [centerX + m, centerY, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        d1.draw(in: g)
        d2.draw(in: g)
        drawMarker(at: d1.position)
        drawMarker(at: d2.position)
        drawGuides()
    }
}
