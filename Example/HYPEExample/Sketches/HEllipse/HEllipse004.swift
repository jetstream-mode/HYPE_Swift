import HYPE_Swift

/// Arcs and styles.
final class HEllipse004: ExampleSketch {
    private lazy var m = width / 4
    private let d1 = HEllipse(radius: 60)
    private let d2 = HEllipse(radius: 60)
    private let d3 = HEllipse(radius: 60)
    private let d4 = HEllipse(width: 50, height: 100)
    private let d5 = HEllipse(radius: 60)
    private let d6 = HEllipse(radius: 60)
    private let d7 = HEllipse(radius: 60)
    private let d8 = HEllipse(radius: 60)
    private let d9 = HEllipse(radius: 60)

    override func setup() {
        d1.arc = HEllipse.Arc(start: 45)
        d1.stroke = nil
        d1.fill = HColor(hex: 0xECECEC)
        d1.anchor = .center
        d1.position = [centerX - m, centerY - m, 0]
        d2.arc = HEllipse.Arc(start: 45, end: 90)
        d2.stroke = nil
        d2.fill = HColor(hex: 0xECECEC)
        d2.anchor = .center
        d2.position = [centerX, centerY - m, 0]
        d3.arc = HEllipse.Arc(start: 0, end: 180)
        d3.stroke = nil
        d3.fill = HColor(hex: 0xECECEC)
        d3.anchor = .center
        d3.rotation.z = 180
        d3.position = [centerX + m, centerY - m, 0]
        d4.stroke = nil
        d4.fill = HColor(hex: 0xECECEC)
        d4.anchor = .center
        d4.position = [centerX - m, centerY, 0]
        d5.stroke = HStroke(HColor(hex: 0x666666), width: 3)
        d5.fill = HColor(hex: 0xECECEC)
        d5.anchor = .center
        d5.resize(width: 150, height: 100)
        d5.position = [centerX, centerY, 0]
        d6.stroke = nil
        d6.fill = HColor(hex: 0xECECEC)
        d6.anchor = .center
        d6.isHidden = true
        d6.position = [centerX + m, centerY, 0]
        d7.stroke = HStroke(.black, width: 6)
        d7.fill = HColor(hex: 0xECECEC)
        d7.alpha = 100 / 255
        d7.anchor = .center
        d7.position = [centerX - m, centerY + m, 0]
        d8.stroke = HStroke(HColor(hex: 0x000000, alpha: 150 / 255), width: 6)
        d8.fill = HColor(hex: 0xECECEC, alpha: 50 / 255)
        d8.anchor = .center
        d8.position = [centerX, centerY + m, 0]
        d9.stroke = HStroke(HColor(hex: 0x000000, alpha: 100 / 255), width: 6)
        d9.fill = HColor(hex: 0xECECEC)
        d9.anchor = .center
        d9.position = [centerX + m, centerY + m, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        for shape in [d1, d2, d3, d4, d5, d6, d7, d8, d9] { shape.draw(in: g) }
        for shape in [d1, d2, d3, d4, d5, d6, d7, d8, d9] { drawMarker(at: shape.position) }
        drawGuides()
    }
}
