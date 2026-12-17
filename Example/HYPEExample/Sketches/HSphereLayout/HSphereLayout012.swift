import HYPE_Swift

/// Boxes that pulse.
final class HSphereLayout012: ExampleSketch {
    private let numAssets = 200
    private var boxes: [HBox] = []
    private lazy var layout = HSphereLayout(
        center: [width / 2, height / 2, 0], radius: 210, skipsPoles: true, offsetsRows: true
    )
    private let colors = HColorPool(hex: 0xFF6600, 0x0095A8, 0xEEEEEE, 0xFF3300, 0x00616F)
    private let dSize: Float = 7
    private let dDepth: Float = 70
    private var r: Float = 0
    private let oscReducer = HOscillator(from: -0.5, to: 2.5, speed: 1.5, frequency: 2.2, waveform: .triangle)
    private var oscSs: [HOscillator] = []

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let box = HBox(size: dSize)
            box.depth = dDepth
            box.stroke = nil
            box.fill = colors[(i / 10) % 5]
            box.position = point
            layout.turnOutward(box, at: i)
            let oscS = HOscillator(from: 1.25, to: 3.5, speed: 0.75, frequency: 1.6, step: Float(i * 3))
            oscS.reducers.append(oscReducer)
            boxes.append(box)
            oscSs.append(oscS)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.push()
        g.translate(x: centerX, y: centerY)
        g.rotateY(degrees: r * 180 / .pi)
        g.translate(x: -centerX, y: -centerY)
        g.lights()
        for i in 0..<numAssets {
            oscSs[i].run()
            let scale: Float = oscSs[i].value
            boxes[i].resize(width: dSize * scale, height: dSize * scale, depth: dDepth * scale)
            boxes[i].draw(in: g)
        }
        drawAxes()
        g.pop()
        r += 0.1 * .pi / 180
    }
}
