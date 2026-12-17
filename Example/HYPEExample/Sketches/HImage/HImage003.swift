import HYPE_Swift

/// Tints.
final class HImage003: ExampleSketch {
    private lazy var i1 = bitmap("HImage_img1.jpg")
    private lazy var d1 = HImage(i1)
    private lazy var d2 = HImage(i1)
    private lazy var d3 = HImage(i1)

    override func setup() {
        d1.anchor = .center
        d1.fill = HColor(hex: 0xFF3300)
        d1.position = [centerX, centerY, 0]
        d2.anchor = .center
        d2.fill = HColor(hex: 0xFF9900)
        d2.scale(by: 0.5)
        d2.position = [centerX + (d1.width / 2), centerY, 0]
        d3.anchor = .center
        d3.fill = HColor(hex: 0x00CC00)
        d3.scale(by: 0.5)
        d3.position = [centerX - (d1.width / 2), centerY, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        for shape in [d1, d2, d3] { shape.draw(in: g) }
        for shape in [d1, d2, d3] { drawMarker(at: shape.position) }
        drawGuides()
    }
}
