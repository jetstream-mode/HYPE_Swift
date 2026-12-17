import HYPE_Swift

/// Eight rings.
final class HOrbiter003: ExampleSketch {
    private let numRings = 8
    private let numAssets = 216
    private var rects: [HRect] = []
    private var orbiters: [HOrbiter] = []
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)

    override func setup() {
        var i = 0
        for r in 0..<numRings {
            let ringCount = 6 * (r + 1)
            var ringSpeed = 1.6 / Float(r + 1)
            let ringColor = colors.randomColor()
            if r % 2 == 1 {
                ringSpeed = -ringSpeed
            }
            for j in 0..<ringCount {
                let rect = HRect(width: 26, height: 8, cornerRadius: 4)
                rect.stroke = nil
                rect.fill = ringColor
                rect.anchor = .center
                let orbiter = HOrbiter(
                    center: [centerX, centerY, 0], radius: Float(50 * (r + 1)), speed: ringSpeed,
                    angle: Float(j) * (360 / Float(ringCount))
                )
                i += 1
                rects.append(rect)
                orbiters.append(orbiter)
            }
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<numAssets {
            orbiters[i].run()
            rects[i].position = orbiters[i].position
            rects[i].rotation.z = orbiters[i].angle + 90
            rects[i].draw(in: g)
        }
        drawGuides()
    }
}
