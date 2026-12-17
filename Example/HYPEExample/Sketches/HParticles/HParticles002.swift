import HYPE_Swift

/// An explosion of boxes.
final class HParticles002: ExampleSketch {
    private let numAssets = 400
    private var boxes: [HBox] = []
    private lazy var particles = HParticles(
        position: [centerX, centerY, 0], life: 10...150, speed: 4.2, decay: 1, fades: false
    )
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)
    private let oscRX = HOscillator(from: -180, to: 180, speed: 0.6)
    private let oscRY = HOscillator(from: -180, to: 180, speed: 0.4)
    private let oscRZ = HOscillator(from: -180, to: 180, speed: 0.2)
    private let oscZ = HOscillator(from: -504, to: 504, speed: 0.5, frequency: 3)

    override func setup() {
        particles.position = .zero
        for _ in 0..<numAssets {
            let box = HBox(size: 7)
            box.stroke = nil
            box.fill = colors.randomColor()
            box.rotation.z = 45
            particles.addTarget(box)
            boxes.append(box)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        oscRX.run()
        oscRY.run()
        oscRZ.run()
        oscZ.run()
        particles.run()
        g.lights()
        g.push()
        g.translate([centerX, centerY, oscZ.value])
        g.rotateX(degrees: oscRX.value)
        g.rotateY(degrees: oscRY.value)
        g.rotateZ(degrees: oscRZ.value)
        boxes.forEach { $0.draw(in: g) }
        g.pop()
        drawGuides()
    }
}
