import HYPE_Swift

/// Two hundred random orbits.
final class HOrbiter3D005: ExampleSketch {
    private let numAssets = 42
    private var rects: [HRect] = []
    private var orbiters: [HOrbiter3D] = []
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)

    override func setup() {
        for _ in 0..<numAssets {
            let rect = HRect(size: 70, cornerRadius: 14)
            rect.stroke = nil
            rect.fill = colors.randomColor()
            rect.anchor = .center
            rect.rotation.z = 45
            let orbiter = HOrbiter3D(
                center: [centerX, centerY, 0], radius: 350, speed: Float.random(in: -1.5..<1.5),
                orbitSpeed: Float.random(in: -0.5..<0.5), angle: Float(Int.random(in: 0..<360)),
                orbitAngle: Float(Int.random(in: 0..<360))
            )
            rects.append(rect)
            orbiters.append(orbiter)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<numAssets {
            orbiters[i].run()
            rects[i].position = orbiters[i].position
            rects[i].draw(in: g)
        }
        g.push()
        g.translate([centerX, centerY, 0])
        g.sphereDetail = 20
        g.sphere(radius: 280, fill: nil, stroke: HStroke(HColor(hex: 0x4D4D4D)))
        g.pop()
        drawGuides()
    }
}
