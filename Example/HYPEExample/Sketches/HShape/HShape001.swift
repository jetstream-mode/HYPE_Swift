import HYPE_Swift

/// A drawing with and without its own colors.
final class HShape001: ExampleSketch {
    private lazy var m = width / 4
    private var d1Toggle = true
    private lazy var d1 = HShape(svg("HShape_bot1.svg"))
    private lazy var d2 = HShape(svg("HShape_bot1.svg"))
    private lazy var d3 = HShape(svg("HShape_bot1.svg"))
    private lazy var d4 = HShape(svg("HShape_bot1.svg"))
    private var colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)

    override func setup() {
        d1.overridesStyle = false
        d1.anchor = .center
        d1.position = [centerX - m, centerY - m, 0]
        d2.overridesStyle = true
        d2.stroke = HStroke(HColor(hex: 0x111111), width: 3)
        d2.fill = HColor(hex: 0x111111)
        d2.anchor = .center
        d2.position = [centerX + m, centerY - m, 0]
        colors.parts = .stroke
        d2.colorChildren(with: colors)
        d3.overridesStyle = true
        d3.stroke = HStroke(HColor(hex: 0x111111), width: 3)
        d3.fill = HColor(hex: 0x111111)
        d3.anchor = .center
        d3.position = [centerX - m, centerY + m, 0]
        colors.parts = .fill
        d3.colorChildren(with: colors)
        d4.overridesStyle = true
        d4.stroke = HStroke(HColor(hex: 0x111111), width: 3)
        d4.fill = HColor(hex: 0x111111)
        d4.anchor = .center
        d4.position = [centerX + m, centerY + m, 0]
        colors.parts = .all
        d4.colorChildren(with: colors)
    }

    override func draw() {
        g.background(backgroundColor)
        if frameCount % 60 == 0 {
            d1Toggle = !d1Toggle
        }
        if d1Toggle {
            d1.overridesStyle = false
        } else {
            d1.overridesStyle = true
            d1.stroke = HStroke(HColor(hex: 0xFF3300), width: 3)
            d1.fill = HColor(hex: 0x111111)
        }
        for shape in [d1, d2, d3, d4] { shape.draw(in: g) }
        drawGuides()
    }
}
