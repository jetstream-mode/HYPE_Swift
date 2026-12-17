import HYPE_Swift

/// A circle of noise: touch for another.
final class HNoiseLoop001: ExampleSketch {
    private let numAssets = 100
    private var ellipses: [HEllipse] = []
    private let radius: Float = 200
    private lazy var layout = HCircleLayout(
        center: [centerX, centerY, 0], radius: radius, angleStep: 360 / Float(numAssets)
    )
    private lazy var noiseLoop = HNoiseLoop(from: 10, to: 100, loopLength: Float(numAssets) / 60)
    private lazy var noiseMap = NoiseMap(of: noiseLoop)

    override func setup() {
        noiseLoop.detail = [0.05, 0.05]
        for _ in 0..<numAssets {
            let ellipse = HEllipse(radius: 5)
            ellipse.stroke = nil
            ellipse.fill = assetColor
            ellipse.anchor = .center
            ellipses.append(ellipse)
        }
        placeObjects()
    }

    override func draw() {
        g.background(backgroundColor)
        noiseMap.draw(in: g, steps: numAssets)
        ellipses.forEach { $0.draw(in: g) }
        drawGuides()
        drawRing(radius: radius)
    }

    override func touchBegan() {
        noiseLoop.noise = HNoise()
        noiseMap = NoiseMap(of: noiseLoop)
        placeObjects()
    }

    private func placeObjects() {
        noiseLoop.step = 0
        for i in 0..<numAssets {
            noiseLoop.run()
            layout.radius = radius + noiseLoop.value
            ellipses[i].position = layout.point(at: i)
        }
    }
}
