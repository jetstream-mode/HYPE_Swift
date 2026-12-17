import HYPE_Swift

/// Boxes on waves.
final class HBox016: ExampleSketch {
    private let numAssets = 100
    private var boxes: [HBox] = []
    private var oscZs: [HOscillator] = []
    private let layout = HGridLayout(columns: 10, start: [-180, -180, 0], spacing: [140, 140, 0])
    private let oscRX = HOscillator(from: -180, to: 180, speed: 0.1, frequency: 5)
    private let oscRY = HOscillator(from: -360, to: 360, speed: 0.1, frequency: 5)
    private let oscRZ = HOscillator(from: -90, to: 90, speed: 0.1, frequency: 5)

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let size = 35 + (Int.random(in: 0..<3) * 70)
            let z = Int.random(in: -400..<0)
            let oscZ = HOscillator(from: -300, to: 300, frequency: 3, step: Float(i * 2))
            oscZ.relativeValue = HVector(repeating: Float(z))
            let box = HBox(size: Float(size))
            box.stroke = nil
            box.position = [point.x, point.y, Float(z)]
            oscZs.append(oscZ)
            boxes.append(box)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.pointLight(HColor(hex: 0xFF3300), at: [0, centerY, -300])
        g.pointLight(HColor(hex: 0x0095A8), at: [width, centerY, -300])
        g.pointLight(HColor(hex: 0xFFCC00), at: [centerX, centerY, -400])
        oscRX.run()
        oscRY.run()
        oscRZ.run()
        for i in 0..<numAssets {
            oscZs[i].run()
            boxes[i].position.z = oscZs[i].value
            boxes[i].rotation.x = oscRX.value
            boxes[i].rotation.y = oscRY.value
            boxes[i].rotation.z = oscRZ.value
            boxes[i].draw(in: g)
        }
        drawGuides()
    }
}
