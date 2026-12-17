import HYPE_Swift

/// A tunnel of stars.
final class HOscillator009: ExampleSketch {
    override var backgroundColor: HColor { HColor(hex: 0x111111) }
    private let numAssets = 53
    private var paths: [HPath] = []
    private var oscRs: [HOscillator] = []
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0xFF3300, 0xFF3300, 0x242424, 0x333333, 0x666666)
    private var starScale: Float = 1120
    private let starOffset: Float = 21

    override func setup() {
        for i in 0..<numAssets {
            let path = HPath.star(points: 5, depth: 0.5, angle: -90)
            path.resize(to: starScale)
            path.stroke = nil
            path.fill = colors.color(seed: i * 250)
            path.anchor = .center
            path.position = [centerX, centerY, 0]
            let oscR = HOscillator(from: -20, to: 20, speed: 0.4, frequency: 8, step: Float(i))
            starScale -= starOffset
            paths.append(path)
            oscRs.append(oscR)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<numAssets {
            oscRs[i].run()
            paths[i].rotation.z = oscRs[i].value
            paths[i].draw(in: g)
        }
        drawGuides()
    }
}
