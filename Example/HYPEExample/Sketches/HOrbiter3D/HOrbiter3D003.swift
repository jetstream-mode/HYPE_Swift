import HYPE_Swift

/// A chain of squares.
final class HOrbiter3D003: ExampleSketch {
    private let numAssets = 42
    private var numActive = 0
    private var rects: [HRect] = []
    private var orbiters: [HOrbiter3D] = []
    private let timer = HTimer(seconds: 0.075)

    override func setup() {
        for _ in 0..<numAssets {
            let rect = HRect(size: 70, cornerRadius: 14)
            rect.stroke = HStroke(HColor(hex: 0x000000, alpha: 50 / 255))
            rect.fill = HColor(hex: 0xFF3300)
            rect.anchor = .center
            rect.rotation.z = 45
            rect.position = [centerX, centerY, 0]
            let orbiter = HOrbiter3D(center: [centerX, centerY, 0], radius: 350, speed: 1.5, orbitSpeed: 0.2)
            rects.append(rect)
            orbiters.append(orbiter)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        timer.run()
        if timer.hasFired && numActive < numAssets {
            numActive += 1
        }
        for i in 0..<numActive {
            orbiters[i].run()
            rects[i].position = orbiters[i].position
            rects[i].draw(in: g)
        }
        g.push()
        g.translate([centerX, centerY, 0])
        g.sphereDetail = 20
        g.sphere(radius: 280, fill: nil, stroke: HStroke(HColor(hex: 0x666666)))
        g.pop()
        drawGuides()
    }
}
