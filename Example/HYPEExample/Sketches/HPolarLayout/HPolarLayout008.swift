import HYPE_Swift

/// Hexagons that fly through a spiral.
final class HPolarLayout008: ExampleSketch {
    private let numAssets = 600
    private var paths: [HPath] = []
    private let dSize: Float = 70
    private lazy var layout = HPolarLayout(center: [width / 2, height / 2, 0], length: 0.7, angleStep: 5.73)
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)
    private var oscSs: [HOscillator] = []
    private var oscRs: [HOscillator] = []
    private var oscZs: [HOscillator] = []

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let path = HPath.polygon(sides: 6)
            path.stroke = HStroke(colors.color(seed: i * 100))
            path.fill = HColor(hex: 0x181818)
            path.resize(to: dSize)
            path.setAnchor(x: dSize / 2, y: -dSize * 2)
            path.position = point
            let oscS = HOscillator(from: 0.25, to: 1.25, speed: 0.7, frequency: 5, step: Float(i))
            let oscR = HOscillator(from: -360, to: 360, speed: 0.05, frequency: 3, step: Float(i))
            let oscZ = HOscillator(from: -1260, to: 140, step: Float(i))
            paths.append(path)
            oscSs.append(oscS)
            oscRs.append(oscR)
            oscZs.append(oscZ)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<numAssets {
            oscSs[i].run()
            oscRs[i].run()
            oscZs[i].run()
            paths[i].resize(to: dSize * oscSs[i].value)
            paths[i].rotation.z = oscRs[i].value
            paths[i].position.z = oscZs[i].value
            paths[i].draw(in: g)
        }
        drawGuides()
    }
}
