import HYPE_Swift

/// Anchors at the back, middle and front.
final class HBox010: ExampleSketch {
    private let m: Float = 250
    private lazy var d1 = HBox(size: dSize)
    private lazy var d2 = HBox(size: dSize)
    private lazy var d3 = HBox(size: dSize)
    private let r1 = HRotate(x: 1)
    private let dSize: Float = 150

    override func setup() {
        d1.stroke = HStroke(.black)
        d1.fill = HColor(hex: 0xFF3300)
        d1.position = [centerX - m, centerY, 0]
        d1.anchor.w = 0
        d2.stroke = HStroke(.black)
        d2.fill = .white
        d2.position = [centerX, centerY, 0]
        d2.anchor.w = 0.5
        d3.stroke = HStroke(.black)
        d3.fill = HColor(hex: 0x0095A8)
        d3.position = [centerX + m, centerY, 0]
        d3.anchor.w = 1
    }

    override func draw() {
        g.background(backgroundColor)
        g.lights()
        r1.run()
        d1.rotation.x = r1.rotation.x
        d1.draw(in: g)
        d2.rotation.x = r1.rotation.x
        d2.draw(in: g)
        d3.rotation.x = r1.rotation.x
        d3.draw(in: g)
        drawGuides()
    }
}
