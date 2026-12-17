import HYPE_Swift

/// An image.
final class HImage001: ExampleSketch {
    private lazy var d1 = HImage(bitmap("HImage_img1.jpg"))

    override func setup() {
        d1.anchor = .center
        d1.position = [centerX, centerY, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        d1.draw(in: g)
        g.ellipse(
            center: d1.position, width: 6, height: 6, fill: HColor(hex: 0x333333),
            stroke: HStroke(HColor(hex: 0xFF3300), width: 2)
        )
        drawGuides()
    }
}
