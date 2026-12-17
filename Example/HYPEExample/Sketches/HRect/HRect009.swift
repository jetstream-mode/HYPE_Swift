import HYPE_Swift

/// A group that leaves a trail.
final class HRect009: ExampleSketch {
    private let m: Float = 100
    private lazy var canvas = HCanvas(width: width, height: height)
    private let d1 = HRect(size: 100, cornerRadius: 20)
    private lazy var d2 = d1.copy()
    private lazy var d3 = d1.copy()
    private lazy var d4 = d1.copy()
    private let grp = HGroup()
    private let r1 = HRotate(z: 1)

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.fade = 3 / 255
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
        grp.stroke = nil
        grp.add(d1)
        grp.add(d2)
        grp.add(d3)
        grp.add(d4)
        grp.position = [centerX, centerY, 0]
        canvas.add(grp)
    }

    override func draw() {
        g.background(backgroundColor)
        r1.run()
        grp.rotation.z = r1.rotation.z
        canvas.draw(in: g)
        drawMarker(at: [centerX, centerY, 0])
        drawGuides()
    }
}
