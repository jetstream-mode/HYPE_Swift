import HYPE_Swift

/// Flickering, turning and growing.
final class HPolarLayout007: ExampleSketch {
    private let numAssets = 1100
    private var rects: [HRect] = []
    private lazy var dScale: [Float] = Array(repeating: 0, count: numAssets)
    private let dSize: Float = 14
    private lazy var layout = HPolarLayout(
        center: [width / 2, height / 2, 0], length: 0.35, angleStep: 572.958, scaleStep: 0.0036
    )
    private var clrHue = 0
    private var oscSs: [HOscillator] = []
    private var oscRs: [HOscillator] = []

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            dScale[i] = layout.scale(at: i)
            let rect = HRect(size: dSize, cornerRadius: 4)
            rect.stroke = nil
            rect.fill = .white
            rect.anchor = .center
            rect.position = point
            let oscS = HOscillator(from: 0.1, to: 2, speed: 2, step: Float(i))
            let oscR = HOscillator(from: -180, to: 180, speed: 0.5, step: Float(i))
            rects.append(rect)
            oscSs.append(oscS)
            oscRs.append(oscR)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        clrHue += 1
        if clrHue > 360 {
            clrHue = 0
        }
        for i in 0..<numAssets {
            let color = HColor(
                hue: Float(clrHue) / 360, saturation: Float.random(in: 0.5..<1), brightness: Float.random(in: 0.75..<1)
            )
            oscSs[i].run()
            oscRs[i].run()
            rects[i].resize(to: dSize * dScale[i] * oscSs[i].value)
            rects[i].rotation.z = oscRs[i].value
            rects[i].fill = color
            rects[i].draw(in: g)
        }
        drawGuides()
    }
}
