import HYPE_Swift

/// Turning around three anchors.
final class HRect006: ExampleSketch {
    private lazy var m = width / 4
    private let d1 = HRect(size: 100, cornerRadius: 5)
    private let d2 = HRect(size: 100, cornerRadius: 5)
    private let d3 = HRect(size: 100, cornerRadius: 5)
    private let r1 = HRotate(z: 1)
    private let r2 = HRotate(z: 1)
    private let r3 = HRotate(z: 1)

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF3300)
        d1.position = [centerX - m, centerY, 0]
        d2.stroke = nil
        d2.fill = HColor(hex: 0xFF6600)
        d2.anchor = .center
        d2.position = [centerX, centerY, 0]
        d3.stroke = nil
        d3.fill = HColor(hex: 0xFF9900)
        d3.setAnchor(x: 50, y: 25)
        d3.position = [centerX + m, centerY, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        r1.run()
        d1.rotation.z = r1.rotation.z
        d1.draw(in: g)
        r2.run()
        d2.rotation.z = r2.rotation.z
        d2.draw(in: g)
        r3.run()
        d3.rotation.z = r3.rotation.z
        d3.draw(in: g)
        for shape in [d1, d2, d3] { drawMarker(at: shape.position) }
        drawGuides()
    }
}
