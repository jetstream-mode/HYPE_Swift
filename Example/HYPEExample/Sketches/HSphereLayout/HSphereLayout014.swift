import HYPE_Swift

/// A ball shaped by noise.
final class HSphereLayout014: ExampleSketch {
    private let numAssets = 320
    private var boxes: [HBox] = []
    private lazy var center: HVector = [centerX, centerY, 0]
    private lazy var layout = HSphereLayout(
        center: center, radius: 140, arrangement: .grid(columns: 10, rows: 32), skipsPoles: true, offsetsRows: true
    )
    private let colors = HColorPool(hex: 0xFF6600, 0x0095A8, 0xEEEEEE, 0xFF3300, 0x00616F)
    private var directions: [HVector] = []
    private let size: Float = 7
    private let depth: Float = 14
    private let oscReducer = HOscillator(from: -0.5, to: 2.5, speed: 1.5, frequency: 2.2, waveform: .triangle)
    private var oscSs: [HOscillator] = []
    private let noise = HNoise()
    private var noiseOffset: Float = 0

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let box = HBox(width: size, height: size, depth: depth)
            box.stroke = nil
            box.fill = colors[(i / 10) % 5]
            layout.turnOutward(box, at: i)
            boxes.append(box)
            directions.append((center - point) / 140)

            let oscS = HOscillator(from: 1.25, to: 3.5, speed: 0.75, frequency: 1.6, step: Float(i * 3))
            oscS.reducers.append(oscReducer)
            oscSs.append(oscS)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.push()
        if isTouching { rotateStageWithTouch() }
        rotateStage(degrees: Float(frameCount - 1) * 0.2)
        g.lights()
        for i in 0..<numAssets {
            let row = Float((i / 10) % 32)
            let col = Float(i % 10)
            let distance = noise.value(noiseOffset + 0.03 * col, noiseOffset + 0.03 * row) * 420
            oscSs[i].run()
            let scale = oscSs[i].value
            boxes[i].resize(width: size * scale, height: size * scale, depth: depth * scale)
            boxes[i].position = center + directions[i] * distance
            boxes[i].draw(in: g)
        }
        drawAxes()
        g.pop()
        noiseOffset += 0.01
    }
}
