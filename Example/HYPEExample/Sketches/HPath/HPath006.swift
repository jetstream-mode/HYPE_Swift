import HYPE_Swift

/// Triangles.
final class HPath006: ExampleSketch {
    private let s: Float = 200
    private lazy var m: Float = s / 2
    private let d1 = HPath.triangle(.isosceles, pointing: .up)
    private let d2 = HPath.triangle(.isosceles, pointing: .right)
    private let d3 = HPath.triangle(.isosceles, pointing: .down)
    private let d4 = HPath.triangle(.right, pointing: .topLeft)
    private let d5 = HPath.triangle(.right, pointing: .topRight)
    private let d6 = HPath.triangle(.right, pointing: .bottomLeft)
    private let d7 = HPath.triangle(.equilateral, pointing: .up)
    private let d8 = HPath.triangle(.equilateral, pointing: .right)
    private let d9 = HPath.triangle(.equilateral, pointing: .down)

    override func setup() {
        d1.resize(to: s)
        d1.stroke = HStroke(HColor(hex: 0xFF9900), width: 4)
        d1.fill = HColor(hex: 0x111111)
        d1.setAnchor(x: m, y: m)
        d1.position = [centerX - 275, centerY - 275, 0]
        d2.resize(to: s)
        d2.stroke = HStroke(HColor(hex: 0xFF6600), width: 4)
        d2.fill = HColor(hex: 0x111111)
        d2.setAnchor(x: m, y: m)
        d2.position = [centerX, centerY - 275, 0]
        d3.resize(to: s)
        d3.stroke = HStroke(HColor(hex: 0xFF3300), width: 4)
        d3.fill = HColor(hex: 0x111111)
        d3.setAnchor(x: m, y: m)
        d3.position = [centerX + 275, centerY - 275, 0]
        d4.resize(to: s)
        d4.stroke = HStroke(HColor(hex: 0xFF9900), width: 4)
        d4.fill = HColor(hex: 0x111111)
        d4.setAnchor(x: m, y: m)
        d4.position = [centerX - 275, centerY, 0]
        d5.resize(to: s)
        d5.stroke = HStroke(HColor(hex: 0xFF6600), width: 4)
        d5.fill = HColor(hex: 0x111111)
        d5.setAnchor(x: m, y: m)
        d5.position = [centerX, centerY, 0]
        d6.resize(to: s)
        d6.stroke = HStroke(HColor(hex: 0xFF3300), width: 4)
        d6.fill = HColor(hex: 0x111111)
        d6.setAnchor(x: m, y: m)
        d6.position = [centerX + 275, centerY, 0]
        d7.resize(to: s)
        d7.stroke = HStroke(HColor(hex: 0xFF9900), width: 4)
        d7.fill = HColor(hex: 0x111111)
        d7.setAnchor(x: m, y: m)
        d7.position = [centerX - 275, centerY + 275, 0]
        d8.resize(to: s)
        d8.stroke = HStroke(HColor(hex: 0xFF6600), width: 4)
        d8.fill = HColor(hex: 0x111111)
        d8.setAnchor(x: m, y: m)
        d8.position = [centerX, centerY + 275, 0]
        d9.resize(to: s)
        d9.stroke = HStroke(HColor(hex: 0xFF3300), width: 4)
        d9.fill = HColor(hex: 0x111111)
        d9.setAnchor(x: m, y: m)
        d9.position = [centerX + 275, centerY + 275, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        for shape in [d1, d2, d3, d4, d5, d6, d7, d8, d9] { shape.draw(in: g) }
        for shape in [d1, d2, d3, d4, d5, d6, d7, d8, d9] { drawMarker(at: shape.position) }
        drawGuides()
    }
}
