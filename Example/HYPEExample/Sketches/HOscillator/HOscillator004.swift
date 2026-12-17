import HYPE_Swift

/// A triangle wave.
final class HOscillator004: ExampleSketch {
    private let numAssets = 90
    private var rects: [HRect] = []
    private var oscHs: [HOscillator] = []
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
            let oscH = HOscillator(from: 8, to: 280, frequency: 3, step: Float(i * 3), waveform: .triangle)
            rects.append(rect)
            oscHs.append(oscH)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<numAssets {
            oscHs[i].run()
            rects[i].height = oscHs[i].value
            rects[i].draw(in: g)
        }
        drawGuides()
    }
}
