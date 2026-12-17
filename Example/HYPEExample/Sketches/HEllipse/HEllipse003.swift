import HYPE_Swift

/// Turning around each anchor.
final class HEllipse003: ExampleSketch {
    private lazy var m = width / 4
    private let r1 = HRotate(z: 1)
    private let r2 = HRotate(z: 1)
    private let r3 = HRotate(z: 1)
    private let r4 = HRotate(z: 1)
    private let r6 = HRotate(z: 1)
    private let r7 = HRotate(z: 1)
    private let r8 = HRotate(z: 1)
    private let r9 = HRotate(z: 1)
    private let d1 = HEllipse(radius: 60)
    private let d2 = HEllipse(radius: 60)
    private let d3 = HEllipse(radius: 60)
    private let d4 = HEllipse(radius: 60)
    private let d5 = HEllipse(radius: 60)
    private let d6 = HEllipse(radius: 60)
    private let d7 = HEllipse(radius: 60)
    private let d8 = HEllipse(radius: 60)
    private let d9 = HEllipse(radius: 60)

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF3300)
        d1.anchor = .topLeft
        d1.position = [centerX - m, centerY - m, 0]
        d2.stroke = nil
        d2.fill = HColor(hex: 0x009900)
        d2.anchor = .top
        d2.position = [centerX, centerY - m, 0]
        d3.stroke = nil
        d3.fill = HColor(hex: 0xFF6600)
        d3.anchor = .topRight
        d3.position = [centerX + m, centerY - m, 0]
        d4.stroke = nil
        d4.fill = HColor(hex: 0x006600)
        d4.anchor = .left
        d4.position = [centerX - m, centerY, 0]
        d5.stroke = nil
        d5.fill = HColor(hex: 0xECECEC)
        d5.anchor = .center
        d5.position = [centerX, centerY, 0]
        d6.stroke = nil
        d6.fill = HColor(hex: 0x00CC00)
        d6.anchor = .right
        d6.position = [centerX + m, centerY, 0]
        d7.stroke = nil
        d7.fill = HColor(hex: 0xFFCC00)
        d7.anchor = .bottomLeft
        d7.position = [centerX - m, centerY + m, 0]
        d8.stroke = nil
        d8.fill = HColor(hex: 0x00FF00)
        d8.anchor = .bottom
        d8.position = [centerX, centerY + m, 0]
        d9.stroke = nil
        d9.fill = HColor(hex: 0xFF9900)
        d9.anchor = .bottomRight
        d9.position = [centerX + m, centerY + m, 0]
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
        r4.run()
        d4.rotation.z = r4.rotation.z
        d4.draw(in: g)
        d5.draw(in: g)
        r6.run()
        d6.rotation.z = r6.rotation.z
        d6.draw(in: g)
        r7.run()
        d7.rotation.z = r7.rotation.z
        d7.draw(in: g)
        r8.run()
        d8.rotation.z = r8.rotation.z
        d8.draw(in: g)
        r9.run()
        d9.rotation.z = r9.rotation.z
        d9.draw(in: g)
        for shape in [d1, d2, d3, d4, d5, d6, d7, d8, d9] { drawMarker(at: shape.position) }
        drawGuides()
    }
}
