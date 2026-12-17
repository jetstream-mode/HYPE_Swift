import HYPE_Swift

/// A circle and its anchor.
final class HEllipse001: ExampleSketch {
    private let d1 = HEllipse(radius: 60)

    override func setup() {
        d1.anchor = .center
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF3300)
        d1.position = [centerX, centerY, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        d1.draw(in: g)
        drawMarker(at: d1.position)
        drawGuides()
    }
}
