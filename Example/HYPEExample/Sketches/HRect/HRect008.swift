import HYPE_Swift

/// A group turning in 3D.
final class HRect008: ExampleSketch {
    private let m: Float = 100
    private let d1 = HRect(size: 100, cornerRadius: 20)
    private lazy var d2 = d1.copy()
    private lazy var d3 = d1.copy()
    private lazy var d4 = d1.copy()
    private let grp = HGroup()
    private let r1 = HRotate(x: 0.4, y: 0.6, z: 0.8)

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF3300)
        d1.anchor = .center
        d1.position = [-m, -m, 0]
        d2.fill = HColor(hex: 0xFF6600)
        d2.position = [m, -m, 0]
        d3.fill = HColor(hex: 0xFF9900)
        d3.position = [-m, m, 0]
        d4.fill = HColor(hex: 0xFFCC00)
        d4.position = [m, m, 0]
        grp.add(d1)
        grp.add(d2)
        grp.add(d3)
        grp.add(d4)
        grp.position = [centerX, centerY, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        r1.run()
        grp.rotation.x = r1.rotation.x
        grp.rotation.y = r1.rotation.y
        grp.rotation.z = r1.rotation.z
        grp.draw(in: g)
        drawMarker(at: grp.position)
        drawGuides()
    }
}
