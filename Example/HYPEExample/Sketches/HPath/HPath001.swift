import HYPE_Swift

/// Points, lines and curves.
final class HPath001: ExampleSketch {
    private let d1 = HPath()
    private let d2 = HPath()
    private let d3 = HPath()
    private lazy var d4 = d1.copy()
    private lazy var d5 = d2.copy()
    private lazy var d6 = d3.copy()
    private let d7 = HPath(.closed)
    private let d8 = HPath(.closed)
    private lazy var d9 = d3.copy()

    override func setup() {
        d1.addPoint(x: 0, y: 0)
        d1.addPoint(x: 200, y: 0)
        d1.addPoint(x: 200, y: 200)
        d1.addPoint(x: 0, y: 200)
        d1.stroke = HStroke(HColor(hex: 0xFF9900), width: 4)
        d1.fill = HColor(hex: 0x111111)
        d1.setAnchor(x: 100, y: 100)
        d1.position = [centerX - 275, centerY - 275, 0]
        d2.addPoint(x: 0, y: 0)
        d2.addPoint(x: 200, y: 0)
        d2.addPoint(x: 0, y: 200)
        d2.addPoint(x: 200, y: 200)
        d2.stroke = HStroke(HColor(hex: 0xFF6600), width: 4)
        d2.fill = HColor(hex: 0x111111)
        d2.setAnchor(x: 100, y: 100)
        d2.position = [centerX, centerY - 275, 0]
        d3.addPoint(x: 0, y: 0)
        d3.addPoint(x: 100, y: 25)
        d3.addPoint(x: 200, y: 0)
        d3.addPoint(x: 175, y: 100)
        d3.addPoint(x: 200, y: 200)
        d3.addPoint(x: 100, y: 175)
        d3.addPoint(x: 0, y: 200)
        d3.addPoint(x: 25, y: 100)
        d3.stroke = HStroke(HColor(hex: 0xFF3300), width: 4)
        d3.fill = HColor(hex: 0x111111)
        d3.setAnchor(x: 100, y: 100)
        d3.position = [centerX + 275, centerY - 275, 0]
        d4.mode = .closed
        d4.position = [centerX - 275, centerY, 0]
        d5.mode = .closed
        d5.position = [centerX, centerY, 0]
        d6.mode = .closed
        d6.position = [centerX + 275, centerY, 0]
        d7.addCurve(control: [75, 100], to: [0, 0])
        d7.addPoint(x: 200, y: 0)
        d7.addPoint(x: 200, y: 200)
        d7.addPoint(x: 0, y: 200)
        d7.showsHandles = true
        d7.stroke = HStroke(HColor(hex: 0xFF9900), width: 4)
        d7.fill = HColor(hex: 0x111111)
        d7.setAnchor(x: 100, y: 100)
        d7.position = [centerX - 275, centerY + 275, 0]
        d8.addCurve(control1: [75, 150], control2: [75, 50], to: [0, 0])
        d8.addPoint(x: 200, y: 0)
        d8.addCurve(control1: [225, 50], control2: [125, 150], to: [200, 200])
        d8.addPoint(x: 0, y: 200)
        d8.showsHandles = true
        d8.stroke = HStroke(HColor(hex: 0xFF6600), width: 4)
        d8.fill = HColor(hex: 0x111111)
        d8.setAnchor(x: 100, y: 100)
        d8.position = [centerX, centerY + 275, 0]
        d9.mode = .points
        d9.stroke = HStroke(.white, width: 4)
        d9.position = [centerX + 275, centerY + 275, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        for shape in [d1, d2, d3, d4, d5, d6, d7, d8, d9] { shape.draw(in: g) }
        for shape in [d1, d2, d3, d4, d5, d6, d7, d8, d9] { drawMarker(at: shape.position) }
        drawGuides()
    }
}
