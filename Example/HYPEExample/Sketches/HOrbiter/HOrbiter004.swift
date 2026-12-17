import HYPE_Swift

/// Orbits that leave trails: touch for others.
final class HOrbiter004: ExampleSketch {
    private let numAssets = 42
    private var rects: [HRect] = []
    private var orbiters: [HOrbiter] = []
    private let colors = HColorPool(hex: 0xFFFFFF, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)
    private lazy var canvas = HCanvas(width: width, height: height)

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.fade = 5 / 255
        for _ in 0..<numAssets {
            let rect = HRect(width: 21, height: 21, cornerRadius: 7)
            rect.anchor = .center
            rect.stroke = nil
            rect.fill = colors.randomColor()
            canvas.add(rect)
            let r = Float(Int.random(in: 10..<31) * 14)
            let orbiter = HOrbiter(
                center: [centerX, centerY, 0], radius: r, speed: Float.random(in: 0.5..<1.5),
                angle: Float.random(in: 0..<360)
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
            rects[i].rotation.z = orbiters[i].angle - orbiters[i].speed
        }
        canvas.draw(in: g)
        drawGuides()
    }

    override func touchBegan() {
        randomize()
    }

    private func randomize() {
        for i in 0..<numAssets {
            rects[i].fill = colors.randomColor()
            let r = Float(Int.random(in: 10..<31) * 14)
            orbiters[i].radius = r
            orbiters[i].speed = Float.random(in: 0.5..<1.5)
        }
    }
}
