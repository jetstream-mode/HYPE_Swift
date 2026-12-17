import HYPE_Swift

/// Anchors, rotation and scale.
final class HImage002: ExampleSketch {
    override var backgroundColor: HColor { HColor(hex: 0x00616F) }
    private lazy var d1 = HImage(bitmap("HImage_img1.jpg"))
    private lazy var d2 = HImage(bitmap("HImage_img2.jpg"))
    private lazy var d3 = HImage(bitmap("HImage_img3.jpg"))

    override func setup() {
        d1.anchor = .center
        d1.position = [centerX, centerY, 0]
        d2.anchor = .bottomLeft
        d2.alpha = 225 / 255
        d2.rotation.z = 6
        d2.position = [centerX - 350, centerY - 150, 0]
        d3.scale(by: 0.7)
        d3.rotation.z = 6
        d3.position = [d2.position.x, d2.position.y + 25, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        for shape in [d1, d2, d3] { shape.draw(in: g) }
        g.ellipse(
            center: d1.position, width: 6, height: 6, fill: HColor(hex: 0x333333),
            stroke: HStroke(HColor(hex: 0xFF3300), width: 2)
        )
        g.ellipse(
            center: d2.position, width: 6, height: 6, fill: HColor(hex: 0x333333),
            stroke: HStroke(HColor(hex: 0xFF3300), width: 2)
        )
        g.ellipse(
            center: d3.position, width: 6, height: 6, fill: HColor(hex: 0x333333),
            stroke: HStroke(HColor(hex: 0xFF3300), width: 2)
        )
        drawGuides()
    }
}
