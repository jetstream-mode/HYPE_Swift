import HYPE_Swift

/// Ribbons of circles.
final class HOscillator007: ExampleSketch {
    private let numAssets = 400
    private let dSize: Float = 70
    private var rects: [HRect] = []
    private var oscXs: [HOscillator] = []
    private var oscYs: [HOscillator] = []
    private var oscRs: [HOscillator] = []
    private var oscSs: [HOscillator] = []
    private lazy var layout = HGridLayout(columns: numAssets, start: [0, height / 2, 0], spacing: [1.4, 0, 0])
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let rect = HRect(size: dSize, cornerRadius: 28)
            rect.anchor = .center
            rect.stroke = nil
            rect.fill = colors.color(seed: i * 100)
            rect.position = point
            let oscX = HOscillator(from: -420, to: 420, frequency: 0.5, step: Float(i))
            oscX.relativeValue = HVector(repeating: point.x)
            let oscY = HOscillator(from: -420, to: 420, speed: 2, frequency: 0.7, step: Float(i))
            oscY.relativeValue = HVector(repeating: point.y)
            let oscR = HOscillator(from: 0, to: 360, speed: 0.001, step: Float(i))
            let oscS = HOscillator(from: 0, to: 2, frequency: 4, step: Float(i))
            rects.append(rect)
            oscXs.append(oscX)
            oscYs.append(oscY)
            oscRs.append(oscR)
            oscSs.append(oscS)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<numAssets {
            oscXs[i].run()
            oscYs[i].run()
            oscRs[i].run()
            oscSs[i].run()
            rects[i].position = [oscXs[i].value, oscYs[i].value, 0]
            rects[i].rotation.z = oscRs[i].value
            rects[i].resize(to: dSize)
            rects[i].scale(by: oscSs[i].value)
            rects[i].draw(in: g)
        }
        drawGuides()
    }
}
