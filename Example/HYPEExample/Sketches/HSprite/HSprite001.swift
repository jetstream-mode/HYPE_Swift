import HYPE_Swift

/// An image on a rectangle.
final class HSprite001: ExampleSketch {
    private lazy var d1 = HSprite(size: 300, texture: bitmap("HSprite_tex1.jpg"))

    override func setup() {
        d1.anchor = .center
        d1.position = [centerX, centerY, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        d1.draw(in: g)
        drawMarker(at: d1.position)
        drawGuides()
    }
}
