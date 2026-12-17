import HYPE_Swift

/// Turned stars.
final class HPath003: ExampleSketch {
    private let d1 = HPath.star(points: 5, depth: 0.5, angle: 0)
    private let d2 = HPath.star(points: 5, depth: 0.5, angle: -90)
    private let d3 = HPath.star(points: 5, depth: 0.5, angle: 90)
    private let t1 = HText("Heavy Metal", size: 18)

    override func setup() {
        d1.resize(to: 200)
        d1.stroke = HStroke(HColor(hex: 0xFF9900), width: 4)
        d1.fill = HColor(hex: 0x111111)
        d1.setAnchor(x: 100, y: 100)
        d1.position = [centerX - 275, centerY, 0]
        d2.resize(to: 200)
        d2.stroke = HStroke(HColor(hex: 0xFF6600), width: 4)
        d2.fill = HColor(hex: 0x111111)
        d2.setAnchor(x: 100, y: 100)
        d2.position = [centerX, centerY, 0]
        d3.resize(to: 200)
        d3.stroke = HStroke(HColor(hex: 0xFF3300), width: 4)
        d3.fill = HColor(hex: 0x111111)
        d3.setAnchor(x: 100, y: 100)
        d3.position = [centerX + 275, centerY, 0]
        t1.stroke = nil
        t1.fill = HColor(hex: 0xFF3300)
        t1.position = [d3.position.x, centerY + 125, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        for shape in [d1, d2, d3, t1] { shape.draw(in: g) }
        for shape in [d1, d2, d3] { drawMarker(at: shape.position) }
        drawGuides()
    }
}
