import HYPE_Swift

/// Spirals that breathe.
final class HSphereLayout010: ExampleSketch {
    private let numAssets = 500
    private var boxes: [HBox] = []
    private lazy var layout = HSphereLayout(
        center: [width / 2, height / 2, 0], radius: 140, arrangement: .spiral(points: 100, turns: 3.0001),
        growth: .outward(by: 49)
    )
    private let colors = HColorPool(hex: 0xFF6600, 0x0095A8, 0x333333, 0xFF3300, 0x00616F)
    private var oscSs: [HOscillator] = []

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let box = HBox(size: 7)
            box.depth = 49
            box.stroke = nil
            box.fill = colors[i / 100]
            box.position = point
            layout.turnOutward(box, at: i)
            boxes.append(box)
        }
        for i in 0..<5 {
            let oscS = HOscillator(from: 49, to: 0.14, speed: 0.7, frequency: 5, step: Float(-i * 5), waveform: .ease)
            oscSs.append(oscS)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<oscSs.count {
            oscSs[i].run()
        }
        g.push()
        if isTouching { rotateStageWithTouch() }
        g.lights()
        for i in 0..<numAssets {
            let scale: Float = oscSs[i / 100].value
            boxes[i].width = scale
            boxes[i].height = scale
            boxes[i].draw(in: g)
        }
        drawAxes()
        g.pop()
    }
}
