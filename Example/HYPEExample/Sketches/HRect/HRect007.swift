import HYPE_Swift

/// Turning in 3D.
final class HRect007: ExampleSketch {
    private let d1 = HRect(size: 300, cornerRadius: 20)
    private let r1 = HRotate(x: 0.4, y: 0.6, z: 0.8)

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF3300)
        d1.anchor = .center
        d1.position = [centerX, centerY, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        r1.run()
        d1.rotation.x = r1.rotation.x
        d1.rotation.y = r1.rotation.y
        d1.rotation.z = r1.rotation.z
        d1.draw(in: g)
        drawMarker(at: d1.position)
        drawGuides()
    }
}
