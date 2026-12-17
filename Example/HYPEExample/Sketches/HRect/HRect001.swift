import HYPE_Swift

/// A square and its anchor.
final class HRect001: ExampleSketch {
    private let d1 = HRect(size: 100)

    override func setup() {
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
