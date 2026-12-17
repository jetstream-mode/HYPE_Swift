import HYPE_Swift

/// Hold to change the speed of a wave.
final class HOscillator017: ExampleSketch {
    private let numAssets = 90
    private var rects: [HRect] = []
    private var oscYs: [HOscillator] = []
    private let oscRed = HOscillator(from: -140, to: 140, frequency: 2, waveform: .triangle)
    private lazy var layout = HGridLayout(columns: numAssets, start: [5, height / 2, 0], spacing: [10, 0, 0])
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let rect = HRect(size: 8, cornerRadius: 3)
            rect.anchor = .center
            rect.stroke = nil
            rect.fill = colors.randomColor()
            rect.position = point
            let oscY = HOscillator(from: -140, to: 140, frequency: 1.6, step: Float(i * 3))
            oscY.relativeValue = HVector(repeating: centerY)
            oscY.reducers.append(oscRed)
            rects.append(rect)
            oscYs.append(oscY)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<numAssets {
            oscYs[i].run()
            rects[i].position.y = oscYs[i].value
            rects[i].draw(in: g)
        }
        g.text(
            "Touch and hold to change wave reducer speed", x: 77, y: height - 34, size: 34, fill: HColor(hex: 0xECECEC)
        )
        drawGuides()
    }

    override func touchBegan() {
        oscRed.speed = 2
    }

    override func touchEnded() {
        oscRed.speed = 1
    }
}
