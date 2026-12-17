import HYPE_Swift

/// More contrast.
final class HNoiseLoop009: ExampleSketch {
    private let numAssets = 90
    private var rects: [HRect] = []
    private var noiseLoops: [HNoiseLoop] = []
    private lazy var layout = HGridLayout(columns: numAssets, start: [5, height / 2, 0], spacing: [10, 0, 0])
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let rect = HRect(size: 8, cornerRadius: 3)
            rect.stroke = nil
            rect.fill = colors.randomColor()
            rect.anchor = .center
            rect.position = point
            let noiseLoop = HNoiseLoop(from: -250, to: 250, step: 2 * i)
            noiseLoop.relativeValue = HVector(repeating: centerY)
            noiseLoop.detail = SIMD2(repeating: 0.003)
            noiseLoop.radius = 300
            noiseLoop.contrast = 80.0 / 255
            rects.append(rect)
            noiseLoops.append(noiseLoop)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<numAssets {
            noiseLoops[i].run()
            rects[i].position.y = noiseLoops[i].value
            rects[i].draw(in: g)
        }
        drawGuides()
    }
}
