import HYPE_Swift

/// Position, height and rotation at once.
final class HOscillator006: ExampleSketch {
    private let numAssets = 320
    private var rects: [HRect] = []
    private var oscYs: [HOscillator] = []
    private var oscRs: [HOscillator] = []
    private var oscHs: [HOscillator] = []
    private lazy var layout = HGridLayout(columns: numAssets, start: [0, height / 2, 0], spacing: [2.8, 0, 0])
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let rect = HRect(size: 6, cornerRadius: 4)
            rect.anchor = .center
            rect.stroke = nil
            rect.fill = colors.color(seed: i * 100)
            rect.position = point
            let oscY = HOscillator(from: -280, to: 280, speed: 2, frequency: 0.5, step: Float(i))
            oscY.relativeValue = HVector(repeating: point.y)
            let oscR = HOscillator(from: -180, to: 180, frequency: 0.5, step: Float(i))
            let oscH = HOscillator(from: 6, to: 280, speed: 2, step: Float(i))
            rects.append(rect)
            oscYs.append(oscY)
            oscRs.append(oscR)
            oscHs.append(oscH)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<numAssets {
            oscYs[i].run()
            oscRs[i].run()
            oscHs[i].run()
            rects[i].position.y = oscYs[i].value
            rects[i].rotation.z = oscRs[i].value
            rects[i].height = oscHs[i].value
            rects[i].draw(in: g)
        }
        drawGuides()
    }
}
