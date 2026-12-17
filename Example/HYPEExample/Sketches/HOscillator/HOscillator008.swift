import HYPE_Swift

/// Stars painted on a fading canvas.
final class HOscillator008: ExampleSketch {
    override var backgroundColor: HColor { HColor(hex: 0x111111) }
    private let numAssets = 400
    private let dSize: Float = 105
    private var paths: [HPath] = []
    private var oscXs: [HOscillator] = []
    private var oscYs: [HOscillator] = []
    private var oscRs: [HOscillator] = []
    private var oscSs: [HOscillator] = []
    private lazy var layout = HGridLayout(columns: numAssets, start: [0, height / 2, 0], spacing: [2.8, 0, 0])
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)
    private lazy var canvas = HCanvas(width: width, height: height)

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.fade = 10 / 255
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let path = HPath.star(points: 5, depth: 0.4, angle: -90)
            path.resize(to: dSize)
            path.setAnchor(x: 0, y: dSize)
            path.stroke = nil
            path.fill = colors.color(seed: i * 100).opacity(3 / 255)
            path.position = point
            canvas.add(path)
            let oscX = HOscillator(from: -840, to: 420, speed: 0.3, frequency: 0.5, step: Float(i))
            oscX.relativeValue = HVector(repeating: point.x)
            let oscY = HOscillator(from: -420, to: 420, speed: 0.2, frequency: 0.7, step: Float(i))
            oscY.relativeValue = HVector(repeating: point.y)
            let oscR = HOscillator(from: 0, to: 360, speed: 0.7, frequency: 2, step: Float(i))
            let oscS = HOscillator(from: 0.5, to: 4, speed: 0.3, frequency: 5, step: Float(i))
            paths.append(path)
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
            paths[i].position = [oscXs[i].value, oscYs[i].value, 0]
            paths[i].rotation.z = oscRs[i].value
            paths[i].resize(to: dSize)
            paths[i].scale(by: oscSs[i].value)
        }
        canvas.draw(in: g)
        drawGuides()
    }
}
