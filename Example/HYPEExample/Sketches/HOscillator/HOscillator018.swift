import HYPE_Swift

/// A wave with its top cut off.
final class HOscillator018: ExampleSketch {
    private let numAssets = 90
    private var rects: [HRect] = []
    private var oscYs: [HOscillator] = []
    private let oscAmp = HOscillator(from: -140, to: 140, frequency: 2)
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
            let oscY = HOscillator(from: -140, to: 140, frequency: 2, step: Float(i * 3))
            oscY.relativeValue = HVector(repeating: centerY)
            oscY.amplifiers.append(oscAmp)
            oscY.clipping = -266...70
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
        drawGuides()
    }
}
