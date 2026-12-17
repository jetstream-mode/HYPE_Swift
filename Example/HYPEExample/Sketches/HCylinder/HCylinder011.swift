import HYPE_Swift

/// Colors moving through nested cylinders.
final class HCylinder011: ExampleSketch {
    private lazy var i1 = bitmap("HCylinder_tex5.png")
    private let numAssets = 25
    private var cylinders: [HCylinder] = []
    private var oscRXs: [HOscillator] = []
    private var oscRYs: [HOscillator] = []
    private var oscRZs: [HOscillator] = []
    private lazy var c1 = HImage(bitmap("HCylinder_color.png"))
    private let clrMarker = HRect(width: 2, height: 40)
    private var oscXs: [HOscillator] = []

    override func setup() {
        c1.position = .zero
        clrMarker.stroke = nil
        clrMarker.fill = HColor(hex: 0xCCCCCC)
        clrMarker.anchor = .center
        clrMarker.position = [0, 10, 0]
        for i in 0..<numAssets {
            let cylinder = HCylinder(size: Float(250 + (i * 5)))
            cylinder.stroke = nil
            cylinder.fill = HColor(hex: 0xFF3300)
            cylinder.position = [centerX, centerY, 0]
            cylinder.texture = i1
            let oscRX = HOscillator(from: -360, to: 360, speed: 0.1, step: Float(i) * 1.25)
            let oscRY = HOscillator(from: -360, to: 360, speed: 0.2, step: Float(i) * 1.25)
            let oscRZ = HOscillator(from: -360, to: 360, speed: 0.3, step: Float(i) * 1.25)
            let oscX = HOscillator(from: 0, to: c1.width - 1, speed: 0.5, step: Float(i * 10), waveform: .saw)
            cylinders.append(cylinder)
            oscRXs.append(oscRX)
            oscRYs.append(oscRY)
            oscRZs.append(oscRZ)
            oscXs.append(oscX)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.noLights()
        c1.draw(in: g)
        for i in 0..<numAssets {
            oscXs[i].run()
            clrMarker.position.x = oscXs[i].value
            clrMarker.draw(in: g)
            let color = c1.bitmap[Int(oscXs[i].value), 1]
            oscRXs[i].run()
            oscRYs[i].run()
            oscRZs[i].run()
            cylinders[i].rotation.x = oscRXs[i].value
            cylinders[i].rotation.y = oscRYs[i].value
            cylinders[i].rotation.z = oscRZs[i].value
            cylinders[i].fill = color
            cylinders[i].draw(in: g)
        }
        drawGuides()
    }
}
