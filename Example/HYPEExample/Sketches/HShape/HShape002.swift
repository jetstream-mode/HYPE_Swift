import HYPE_Swift

/// Styles for the parts of a drawing.
final class HShape002: ExampleSketch {
    private let m: Float = 290
    private lazy var d1 = HShape(svg("HShape_bot1.svg"))
    private lazy var d2 = d1.copy()
    private lazy var d3 = d1.copy()
    private lazy var d4 = d1.copy()
    private lazy var d5 = d1.copy()
    private lazy var d6 = d1.copy()
    private lazy var d7 = HShape(svg("HShape_bot1.svg"))
    private lazy var d8 = HShape(svg("HShape_bot1.svg"))
    private lazy var d9 = HShape(svg("HShape_bot1.svg"))

    override func setup() {
        d1.scale(by: 0.9)
        d1.anchor = .center
        d1.position = [centerX - m, centerY - m, 0]
        d1.overridesStyle = true
        d1.stroke = HStroke(.black, width: 3)
        d1.fill = .white
        d2.position = [centerX, centerY - m, 0]
        d2.stroke = HStroke(.red, width: 3)
        d2.fill = HColor.magenta.opacity(50 / 255)
        d3.position = [centerX + m, centerY - m, 0]
        d3.stroke = HStroke(HColor.red.opacity(100 / 255), width: 3)
        d3.fill = HColor.gray.opacity(100 / 255)
        d4.position = [centerX - m, centerY, 0]
        d4.stroke = HStroke(.green, width: 3)
        d4.fill = HColor.red.opacity(100 / 255)
        d5.position = [centerX, centerY, 0]
        d5.stroke = HStroke(HColor.white.opacity(100 / 255), width: 3)
        d5.fill = HColor.green.opacity(50 / 255)
        d6.position = [centerX + m, centerY, 0]
        d6.stroke = nil
        d6.fill = HColor.magenta.opacity(100 / 255)
        d7.scale(by: 0.9)
        d7.anchor = .center
        d7.position = [centerX - m, centerY + m, 0]
        d7.stroke = HStroke(.green, width: 3)
        d7.fill = .red
        for i in stride(from: 0, to: d7.childCount, by: 3) {
            d7.setStyle(ofChild: i, fill: d7.fill, stroke: d7.stroke)
        }
        d8.scale(by: 0.9)
        d8.anchor = .center
        d8.position = [centerX, centerY + m, 0]
        d8.stroke = HStroke(HColor.magenta.opacity(150 / 255), width: 3)
        d8.fill = nil
        for i in stride(from: 0, to: d8.childCount, by: 2) {
            d8.setStyle(ofChild: i, fill: d8.fill, stroke: d8.stroke)
        }
        d9.scale(by: 0.9)
        d9.anchor = .center
        d9.position = [centerX + m, centerY + m, 0]
        d9.stroke = HStroke(.red, width: 3)
        d9.fill = .yellow
        for i in stride(from: 0, to: d9.childCount, by: 3) {
            d9.setStyle(ofChild: i, fill: d9.fill, stroke: d9.stroke)
        }
        d9.stroke = HStroke(.green, width: 3)
        d9.fill = HColor.red.opacity(155 / 255)
        for i in stride(from: 1, to: d9.childCount, by: 3) {
            d9.setStyle(ofChild: i, fill: d9.fill, stroke: d9.stroke)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for shape in [d1, d2, d3, d4, d5, d6, d7, d8, d9] { shape.draw(in: g) }
        drawGuides()
    }
}
