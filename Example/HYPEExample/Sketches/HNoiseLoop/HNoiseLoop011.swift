import HYPE_Swift

/// Two waves in opposite directions.
final class HNoiseLoop011: ExampleSketch {
    private let numAssets = 90
    private var d1s: [HRect] = []
    private var d2s: [HRect] = []
    private var noiseLoop1s: [HNoiseLoop] = []
    private var noiseLoop2s: [HNoiseLoop] = []
    private lazy var layout = HGridLayout(columns: numAssets, start: [5, height / 2, 0], spacing: [10, 0, 0])
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let d1 = HRect(size: 8, cornerRadius: 3)
            d1.stroke = nil
            d1.fill = colors.randomColor()
            d1.anchor = .center
            d1.position = point
            let noiseLoop1 = HNoiseLoop(from: -280, to: 280, step: 2 * i)
            noiseLoop1.relativeValue = HVector(repeating: centerY)
            noiseLoop1.radius = 150
            noiseLoop1.isClockwise = true
            let d2 = HRect(size: 8, cornerRadius: 3)
            d2.stroke = nil
            d2.fill = colors.randomColor()
            d2.anchor = .center
            d2.position = point
            let noiseLoop2 = HNoiseLoop(from: -280, to: 280, step: 2 * i)
            noiseLoop2.relativeValue = HVector(repeating: centerY)
            noiseLoop2.radius = 150
            noiseLoop2.isClockwise = false
            d1s.append(d1)
            noiseLoop1s.append(noiseLoop1)
            d2s.append(d2)
            noiseLoop2s.append(noiseLoop2)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<numAssets {
            noiseLoop1s[i].run()
            d1s[i].position.y = noiseLoop1s[i].value
            d1s[i].draw(in: g)
            noiseLoop2s[i].run()
            d2s[i].position.y = noiseLoop2s[i].value
            d2s[i].draw(in: g)
        }
        drawGuides()
    }
}
