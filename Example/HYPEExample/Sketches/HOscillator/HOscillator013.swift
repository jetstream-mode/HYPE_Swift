import HYPE_Swift

/// Bokeh in the colors of an image.
final class HOscillator013: ExampleSketch {
    override var backgroundColor: HColor { .black }
    private let numAssets = 1000
    private var rects: [HRect] = []
    private lazy var dActive: [Bool] = Array(repeating: false, count: numAssets)
    private var oscXs: [HOscillator] = []
    private var oscAs: [HOscillator] = []
    private var oscWs: [HOscillator] = []
    private var oscRs: [HOscillator] = []
    private var oscZs: [HOscillator] = []
    private lazy var colors = HPixelColorist(bitmap("HOscillator_gradient.jpg"), width: Int(width), height: Int(height))
    private let timer = HTimer(seconds: 0.05)

    override func setup() {
        for i in 0..<numAssets {
            let rect = HRect(
                width: Float(Int.random(in: 56..<112)), height: Float(Int.random(in: 84..<112)), cornerRadius: 14
            )
            rect.stroke = nil
            rect.position = [Float.random(in: 0..<width), Float.random(in: 0..<height), 0]
            rect.anchor = .center
            let oscX = HOscillator(
                from: Float(-Int.random(in: 7..<14)), to: Float(Int.random(in: 7..<14)),
                speed: Float.random(in: 0.005..<0.2), frequency: 10, step: Float(i)
            )
            oscX.relativeValue = HVector(repeating: rect.position.x)
            let oscA = HOscillator(from: 50, to: 255, speed: Float.random(in: 0.3..<0.9), frequency: 5, step: Float(i))
            let oscW = HOscillator(
                from: -rect.width, to: rect.width, speed: Float.random(in: 0.05..<0.2), frequency: 10, step: Float(i)
            )
            let oscR = HOscillator(
                from: -180, to: 180, speed: Float.random(in: 0.005..<0.05), frequency: 10, step: Float(i)
            )
            let oscZ = HOscillator(
                from: -560, to: 560, speed: Float.random(in: 0.005..<0.01), frequency: 15, step: Float(i * 5)
            )
            rects.append(rect)
            oscXs.append(oscX)
            oscAs.append(oscA)
            oscWs.append(oscW)
            oscRs.append(oscR)
            oscZs.append(oscZ)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        timer.run()
        if timer.hasFired {
            requestOne()
        }
        for i in 0..<numAssets {
            if !dActive[i] {
                continue
            }
            rects[i].position.y = rects[i].position.y - Float.random(in: 0.35..<1.4)
            if rects[i].position.y < -56 {
                dActive[i] = false
                continue
            }
            oscXs[i].run()
            oscAs[i].run()
            oscWs[i].run()
            oscRs[i].run()
            oscZs[i].run()
            rects[i].position.x = oscXs[i].value
            rects[i].position.z = oscZs[i].value
            rects[i].alpha = oscAs[i].value / 255
            rects[i].width = oscWs[i].value
            rects[i].rotation.z = oscRs[i].value
            rects[i].fill = colors.color(at: [rects[i].position.x, rects[i].position.y, 0])
            if rects[i].position.z > -14 && rects[i].position.z < 14 {
                rects[i].fill = HColor(hex: 0xFFFFCC)
            }
            rects[i].draw(in: g)
        }
    }

    private func requestOne() {
        for i in 0..<numAssets {
            if !dActive[i] {
                dActive[i] = true
                rects[i].alpha = 0
                rects[i].position.x = Float.random(in: 0..<width)
                rects[i].position.y = Float.random(in: 0..<height)
                return
            }
        }
    }
}
