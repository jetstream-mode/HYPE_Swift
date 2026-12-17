import HYPE_Swift

/// Four ways to draw a rounded square.
final class Basics000: ExampleSketch {
    private lazy var m = width / 5
    private let d1 = HRect(size: 100, cornerRadius: 10)
    private let d2 = HRect(size: 100, cornerRadius: 10)
    private let d3 = HRect(cornerRadius: 10)

    override func setup() {
        d1.stroke = HStroke(HColor(hex: 0x000000, alpha: 150 / 255), width: 6)
        d1.fill = HColor(hex: 0xFF6600)
        d1.anchor = .center
        d1.rotation.z = 45
        d1.position = [m * 1, centerY, 0]
        d2.stroke = HStroke(HColor(hex: 0x000000, alpha: 150 / 255), width: 6)
        d2.fill = HColor(hex: 0xFF9900)
        d2.anchor = .center
        d2.rotation.z = 45
        d2.position = [m * 2, centerY, 0]
        d3.stroke = HStroke(HColor(hex: 0x000000, alpha: 150 / 255), width: 6)
        d3.fill = HColor(hex: 0xFFCC00)
        d3.anchor = .center
        d3.rotation.z = 45
        d3.position = [m * 3, centerY, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        for shape in [d1, d2, d3] { shape.draw(in: g) }
        g.push()
        g.translate(x: m * 4, y: centerY)
        g.rotateZ(degrees: 45)
        g.rect(
            x: 0, y: 0, width: 100, height: 100, cornerRadii: HRect.CornerRadii(10), fill: HColor(hex: 0xFF3300),
            stroke: HStroke(HColor(hex: 0x000000, alpha: 150 / 255), width: 6)
        )
        g.pop()
        drawGuides()
    }
}
