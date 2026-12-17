import HYPE_Swift

/// Which points are inside.
final class HRect010: ExampleSketch {
    private let r1 = HRotate(z: 1)
    private lazy var d1 = HRect(size: d1Size, cornerRadius: 20)
    private let d1Size: Float = 200
    private let numAssets = 1000
    private var positions: [HVector] = []

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0xECECEC)
        d1.setAnchor(x: d1Size / 2, y: 325)
        d1.position = [centerX, centerY, 0]
        for _ in 0..<numAssets {
            positions.append(HVector(Float.random(in: 0..<width), Float.random(in: 0..<height), 0))
        }
    }

    override func draw() {
        g.background(backgroundColor)
        r1.run()
        d1.rotation.z = r1.rotation.z
        d1.draw(in: g)
        for i in 0..<numAssets {
            g.push()
            g.translate(positions[i])
            if d1.contains(positions[i]) {
                g.ellipse(center: .zero, width: 20, height: 20, fill: HColor(hex: 0xFF9900), stroke: nil)
            } else {
                g.ellipse(center: .zero, width: 6, height: 6, fill: HColor(hex: 0xFF3300), stroke: nil)
            }
            g.pop()
        }
        drawMarker(at: d1.position)
        drawGuides()
    }
}
