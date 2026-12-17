import HYPE_Swift

/// Turned around each anchor.
final class HRect003: ExampleSketch {
    private lazy var m = width / 4
    private let d1 = HRect(size: 100, cornerRadius: 5)
    private let d2 = HRect(size: 100, cornerRadius: 5)
    private let d3 = HRect(size: 100, cornerRadius: 5)
    private let d4 = HRect(size: 100, cornerRadius: 5)
    private let d5 = HRect(size: 100, cornerRadius: 5)
    private let d6 = HRect(size: 100, cornerRadius: 5)
    private let d7 = HRect(size: 100, cornerRadius: 5)
    private let d8 = HRect(size: 100, cornerRadius: 5)
    private let d9 = HRect(size: 100, cornerRadius: 5)

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF3300)
        d1.anchor = .topLeft
        d1.rotation.z = 45
        d1.position = [centerX - m, centerY - m, 0]
        d2.stroke = nil
        d2.fill = HColor(hex: 0x009900)
        d2.anchor = .top
        d2.rotation.z = 45
        d2.position = [centerX, centerY - m, 0]
        d3.stroke = nil
        d3.fill = HColor(hex: 0xFF6600)
        d3.anchor = .topRight
        d3.rotation.z = 45
        d3.position = [centerX + m, centerY - m, 0]
        d4.stroke = nil
        d4.fill = HColor(hex: 0x006600)
        d4.anchor = .left
        d4.rotation.z = 45
        d4.position = [centerX - m, centerY, 0]
        d5.stroke = nil
        d5.fill = HColor(hex: 0xECECEC)
        d5.anchor = .center
        d5.rotation.z = 45
        d5.position = [centerX, centerY, 0]
        d6.stroke = nil
        d6.fill = HColor(hex: 0x00CC00)
        d6.anchor = .right
        d6.rotation.z = 45
        d6.position = [centerX + m, centerY, 0]
        d7.stroke = nil
        d7.fill = HColor(hex: 0xFFCC00)
        d7.anchor = .bottomLeft
        d7.rotation.z = 45
        d7.position = [centerX - m, centerY + m, 0]
        d8.stroke = nil
        d8.fill = HColor(hex: 0x00FF00)
        d8.anchor = .bottom
        d8.rotation.z = 45
        d8.position = [centerX, centerY + m, 0]
        d9.stroke = nil
        d9.fill = HColor(hex: 0xFF9900)
        d9.anchor = .bottomRight
        d9.rotation.z = 45
        d9.position = [centerX + m, centerY + m, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        for shape in [d1, d2, d3, d4, d5, d6, d7, d8, d9] { shape.draw(in: g) }
        for shape in [d1, d2, d3, d4, d5, d6, d7, d8, d9] { drawMarker(at: shape.position) }
        drawGuides()
    }
}
