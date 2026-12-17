import HYPE_Swift

/// A chain of boxes.
final class HOrbiter3D004: ExampleSketch {
    private let numAssets = 42
    private var numActive = 0
    private let boxSize: Float = 70
    private var boxes: [HBox] = []
    private var orbiters: [HOrbiter3D] = []
    private var oscRZs: [HOscillator] = []
    private let timer = HTimer(seconds: 0.07)

    override func setup() {
        for i in 0..<numAssets {
            let box = HBox()
            box.depth = boxSize
            box.width = boxSize
            box.height = boxSize
            box.stroke = HStroke(HColor(hex: 0x000000, alpha: 50 / 255), width: 2)
            box.fill = HColor(hex: 0xFF3300)
            box.position = [centerX, centerY, 0]
            let orbiter = HOrbiter3D(center: [centerX, centerY, 0], radius: 350, speed: 1.5, orbitSpeed: 0.2)
            let oscRZ = HOscillator(from: -360, to: 360, speed: 0.4, step: Float(i))
            boxes.append(box)
            orbiters.append(orbiter)
            oscRZs.append(oscRZ)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.pointLight(HColor(hex: 0xFFFFFF), at: [centerX, centerY, 392])
        timer.run()
        if timer.hasFired && numActive < numAssets {
            numActive += 1
        }
        for i in 0..<numActive {
            orbiters[i].run()
            oscRZs[i].run()
            boxes[i].position = orbiters[i].position
            boxes[i].rotation.z = oscRZs[i].value
            boxes[i].draw(in: g)
        }
        g.push()
        g.translate([centerX, centerY, 0])
        g.sphereDetail = 20
        g.sphere(radius: 280, fill: nil, stroke: HStroke(HColor(hex: 0x4D4D4D)))
        g.pop()
        drawGuides()
    }
}
