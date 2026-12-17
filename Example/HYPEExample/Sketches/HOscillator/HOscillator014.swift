import HYPE_Swift

/// Boxes in three lights.
final class HOscillator014: ExampleSketch {
    private let numAssets = 100
    private let boxSize: Float = 210
    private var boxes: [HBox] = []
    private var oscRXs: [HOscillator] = []
    private var oscRYs: [HOscillator] = []
    private var oscRZs: [HOscillator] = []
    private let layout = HGridLayout(columns: 10, start: [-175, -175, 0], spacing: [140, 140, 0])

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let box = HBox()
            box.depth = boxSize
            box.width = boxSize
            box.height = boxSize
            box.stroke = nil
            box.position = [point.x, point.y, -700]
            let oscRX = HOscillator(from: -180, to: 180, speed: 0.3, step: Float(i * 2))
            let oscRY = HOscillator(from: -180, to: 180, speed: 0.3, step: Float(i * 2))
            let oscRZ = HOscillator(from: -360, to: 360, speed: 0.5, step: Float(i * 2))
            boxes.append(box)
            oscRXs.append(oscRX)
            oscRYs.append(oscRY)
            oscRZs.append(oscRZ)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.pointLight(HColor(hex: 0xFF3300), at: [0, centerY, -420])
        g.pointLight(HColor(hex: 0x0095A8), at: [width, centerY, -420])
        g.pointLight(HColor(hex: 0xFFCC00), at: [centerX, centerY, -560])
        for i in 0..<numAssets {
            oscRXs[i].run()
            oscRYs[i].run()
            oscRZs[i].run()
            boxes[i].rotation.x = oscRXs[i].value
            boxes[i].rotation.y = oscRYs[i].value
            boxes[i].rotation.z = oscRZs[i].value
            boxes[i].draw(in: g)
        }
        drawGuides()
    }
}
