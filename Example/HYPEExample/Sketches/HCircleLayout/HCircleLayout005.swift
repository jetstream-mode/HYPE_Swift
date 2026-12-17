import HYPE_Swift

/// A noisy circle that closes: touch for another.
final class HCircleLayout005: ExampleSketch {
    private let numAssets = 200
    private var rects: [HRect] = []
    private let dRadius: Float = 280
    private lazy var layout = HCircleLayout(
        center: [width / 2, height / 2, 0], radius: dRadius, angleStep: 360 / Float(numAssets)
    )
    private lazy var noiseLoop = HNoiseLoop(from: -150, to: 150, loopLength: Float(numAssets) / 60)

    override func setup() {
        noiseLoop.detail = SIMD2(repeating: 0.05)
        for _ in 0..<numAssets {
            let rect = HRect(width: 2, height: 100, cornerRadius: 4)
            rect.stroke = nil
            rect.fill = HColor(hex: 0xECECEC)
            rect.anchor = .center
            rects.append(rect)
        }
        placeObjects()
    }

    override func draw() {
        g.background(backgroundColor)
        rects.forEach { $0.draw(in: g) }
        drawGuides()
    }

    private func placeObjects() {
        noiseLoop.step = 0
        for i in 0..<numAssets {
            noiseLoop.run()
            layout.radius = dRadius + noiseLoop.value
            let point = layout.point(at: i)
            rects[i].rotation.z = layout.angle(at: i) + 90
            rects[i].position = point
        }
    }

    override func touchBegan() {
        noiseLoop.noise = HNoise()
        placeObjects()
    }
}
