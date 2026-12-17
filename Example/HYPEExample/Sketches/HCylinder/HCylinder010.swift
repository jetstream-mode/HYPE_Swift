import HYPE_Swift

/// Nested cylinders, each a little behind.
final class HCylinder010: ExampleSketch {
    private lazy var i1 = bitmap("HCylinder_tex5.png")
    private let numAssets = 25
    private var cylinders: [HCylinder] = []
    private var oscRXs: [HOscillator] = []
    private var oscRYs: [HOscillator] = []
    private var oscRZs: [HOscillator] = []

    override func setup() {
        for i in 0..<numAssets {
            let cylinder = HCylinder(size: Float(250 + (i * 5)))
            cylinder.stroke = HStroke(HColor(hex: 0xCCCCCC))
            cylinder.fill = HColor(hex: 0xFF3300)
            cylinder.position = [centerX, centerY, 0]
            cylinder.texture = i1
            let oscRX = HOscillator(from: -360, to: 360, speed: 0.1, step: Float(i) * 1.25)
            let oscRY = HOscillator(from: -360, to: 360, speed: 0.2, step: Float(i) * 1.25)
            let oscRZ = HOscillator(from: -360, to: 360, speed: 0.3, step: Float(i) * 1.25)
            cylinders.append(cylinder)
            oscRXs.append(oscRX)
            oscRYs.append(oscRY)
            oscRZs.append(oscRZ)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.lights()
        for i in 0..<numAssets {
            oscRXs[i].run()
            oscRYs[i].run()
            oscRZs[i].run()
            cylinders[i].rotation.x = oscRXs[i].value
            cylinders[i].rotation.y = oscRYs[i].value
            cylinders[i].rotation.z = oscRZs[i].value
            cylinders[i].draw(in: g)
        }
        drawGuides()
    }
}
