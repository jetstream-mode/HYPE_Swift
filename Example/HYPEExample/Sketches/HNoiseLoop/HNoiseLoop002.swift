import HYPE_Swift

/// The noise moves around the circle.
final class HNoiseLoop002: ExampleSketch {
    private let numAssets = 100
    private var ellipses: [HEllipse] = []
    private let radius: Float = 200
    private lazy var layout = HCircleLayout(
        center: [centerX, centerY, 0], radius: radius, angleStep: 360 / Float(numAssets)
    )
    private var noiseLoops: [HNoiseLoop] = []
    private let loopSteps = 600
    private var loopStep = 0
    private lazy var noiseMap = NoiseMap(of: noiseLoops[0])

    override func setup() {
        for i in 0..<numAssets {
            let ellipse = HEllipse(radius: 5)
            ellipse.stroke = nil
            ellipse.fill = assetColor
            ellipse.anchor = .center
            ellipses.append(ellipse)

            let noiseLoop = HNoiseLoop(
                from: 10, to: 100, loopLength: Float(loopSteps) / 60, step: i * loopSteps / numAssets
            )
            noiseLoop.detail = [0.05, 0.05]
            noiseLoops.append(noiseLoop)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        noiseMap.draw(in: g, steps: numAssets, degrees: Float(loopStep) * 360 / Float(loopSteps), showsHand: true)
        for i in 0..<numAssets {
            noiseLoops[i].run()
            layout.radius = radius + noiseLoops[i].value
            ellipses[i].position = layout.point(at: i)
            ellipses[i].draw(in: g)
        }
        loopStep = (loopStep + 1) % loopSteps
        drawGuides()
        drawRing(radius: radius)
    }

    override func touchBegan() {
        let noise = HNoise()
        noiseLoops.forEach { $0.noise = noise }
        noiseMap = NoiseMap(of: noiseLoops[0])
    }
}
