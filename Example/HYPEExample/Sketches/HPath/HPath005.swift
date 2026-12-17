import HYPE_Swift

/// Polygons.
final class HPath005: ExampleSketch {
    private let d1 = HPath.polygon(sides: 3)
    private let d2 = HPath.polygon(sides: 4)
    private let d3 = HPath.polygon(sides: 5)
    private let d4 = HPath.polygon(sides: 6)
    private let d5 = HPath.polygon(sides: 7)
    private let d6 = HPath.polygon(sides: 8)
    private let d7 = HPath.polygon(sides: 9)
    private let d8 = HPath.polygon(sides: 10)
    private let d9 = HPath.polygon(sides: 11)

    override func setup() {
        d1.resize(to: 200)
        d1.stroke = HStroke(HColor(hex: 0xFF9900), width: 4)
        d1.fill = HColor(hex: 0x111111)
        d1.setAnchor(x: 100, y: 100)
        d1.rotation.z = -90
        d1.position = [centerX - 275, centerY - 275, 0]
        d2.resize(to: 200)
        d2.stroke = HStroke(HColor(hex: 0xFF6600), width: 4)
        d2.fill = HColor(hex: 0x111111)
        d2.setAnchor(x: 100, y: 100)
        d2.rotation.z = -90
        d2.position = [centerX, centerY - 275, 0]
        d3.resize(to: 200)
        d3.stroke = HStroke(HColor(hex: 0xFF3300), width: 4)
        d3.fill = HColor(hex: 0x111111)
        d3.setAnchor(x: 100, y: 100)
        d3.rotation.z = -90
        d3.position = [centerX + 275, centerY - 275, 0]
        d4.resize(to: 200)
        d4.stroke = HStroke(HColor(hex: 0xFF9900), width: 4)
        d4.fill = HColor(hex: 0x111111)
        d4.setAnchor(x: 100, y: 100)
        d4.rotation.z = -90
        d4.position = [centerX - 275, centerY, 0]
        d5.resize(to: 200)
        d5.stroke = HStroke(HColor(hex: 0xFF6600), width: 4)
        d5.fill = HColor(hex: 0x111111)
        d5.setAnchor(x: 100, y: 100)
        d5.rotation.z = -90
        d5.position = [centerX, centerY, 0]
        d6.resize(to: 200)
        d6.stroke = HStroke(HColor(hex: 0xFF3300), width: 4)
        d6.fill = HColor(hex: 0x111111)
        d6.setAnchor(x: 100, y: 100)
        d6.rotation.z = -90
        d6.position = [centerX + 275, centerY, 0]
        d7.resize(to: 200)
        d7.stroke = HStroke(HColor(hex: 0xFF9900), width: 4)
        d7.fill = HColor(hex: 0x111111)
        d7.setAnchor(x: 100, y: 100)
        d7.rotation.z = -90
        d7.position = [centerX - 275, centerY + 275, 0]
        d8.resize(to: 200)
        d8.stroke = HStroke(HColor(hex: 0xFF6600), width: 4)
        d8.fill = HColor(hex: 0x111111)
        d8.setAnchor(x: 100, y: 100)
        d8.rotation.z = -90
        d8.position = [centerX, centerY + 275, 0]
        d9.resize(to: 200)
        d9.stroke = HStroke(HColor(hex: 0xFF3300), width: 4)
        d9.fill = HColor(hex: 0x111111)
        d9.setAnchor(x: 100, y: 100)
        d9.rotation.z = -90
        d9.position = [centerX + 275, centerY + 275, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        for shape in [d1, d2, d3, d4, d5, d6, d7, d8, d9] { shape.draw(in: g) }
        for shape in [d1, d2, d3, d4, d5, d6, d7, d8, d9] { drawMarker(at: shape.position) }
        drawGuides()
    }
}
