import HYPE_Swift

/// Three speeds.
final class HRotate001: ExampleSketch {
    private let d1 = HRect(size: 140, cornerRadius: 14)
    private let d2 = HRect(size: 140, cornerRadius: 14)
    private let d3 = HRect(size: 140, cornerRadius: 14)
    private let r1 = HRotate(z: 2)
    private let r2 = HRotate(z: (2 * .pi / 90) * 180 / .pi)
    private let r3 = HRotate(z: -0.5)

    override func setup() {
        d1.anchor = .center
        d1.position = [175, centerY, 0]
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF9900)
        d2.anchor = .center
        d2.position = [centerX, centerY, 0]
        d2.stroke = nil
        d2.fill = HColor(hex: 0xFF6600)
        d3.anchor = .center
        d3.position = [width - 175, centerY, 0]
        d3.stroke = nil
        d3.fill = HColor(hex: 0xFF3300)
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
        drawGuides()
    }
}
