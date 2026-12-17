import HYPE_Swift

/// Dust.
final class HOscillator012: ExampleSketch {
    override var backgroundColor: HColor { .black }
    private let numAssets = 1000
    private let glowSize: Float = 11
    private var rects: [HRect] = []
    private var dGlows: [HRect] = []
    private lazy var dActive: [Bool] = Array(repeating: false, count: numAssets)
    private var oscXs: [HOscillator] = []
    private var oscAs: [HOscillator] = []
    private var oscWs: [HOscillator] = []
    private var oscRs: [HOscillator] = []
    private let colors = HColorPool(hex: 0x111111, 0x202020, 0x242424, 0x333333, 0x4D4D4D, 0xCCCCCC)
    private let timer = HTimer(seconds: 0.05)
    private var t1: HText!

    override func setup() {
        let type = font("HOscillator_DroidSerifBoldItalic.ttf")
        for i in 0..<numAssets {
            let rect = HRect(
                width: Float(Int.random(in: 6..<14)), height: Float(Int.random(in: 11..<17)), cornerRadius: 7
            )
            rect.stroke = nil
            rect.fill = colors.randomColor()
            rect.position = [Float.random(in: 0..<width), Float.random(in: 0..<height), 0]
            rect.anchor = .center
            let dGlow = HRect(cornerRadius: 12)
            dGlow.stroke = nil
            dGlow.fill = HColor(hex: 0xFFFFFF, alpha: 10 / 255)
            dGlow.anchor = .center
            let oscX = HOscillator(
                from: Float(-Int.random(in: 7..<14)), to: Float(Int.random(in: 7..<14)),
                speed: Float.random(in: 0.005..<0.2), frequency: 10, step: Float(i)
            )
            oscX.relativeValue = HVector(repeating: rect.position.x)
            let oscA = HOscillator(from: 0, to: 255, speed: Float.random(in: 0.3..<0.9), frequency: 5, step: Float(i))
            let oscW = HOscillator(
                from: -rect.width, to: rect.width, speed: Float.random(in: 0.05..<0.2), frequency: 10, step: Float(i)
            )
            let oscR = HOscillator(
                from: -180, to: 180, speed: Float.random(in: 0.005..<0.05), frequency: 10, step: Float(i)
            )
            rects.append(rect)
            dGlows.append(dGlow)
            oscXs.append(oscX)
            oscAs.append(oscA)
            oscWs.append(oscW)
            oscRs.append(oscR)
        }
        t1 = HText("dust", size: 280, font: type)
        t1.fill = HColor(hex: 0xECECEC)
        t1.anchor = .center
        t1.position = [centerX, centerY, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        g.depthMode = .drawingOrder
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
            rects[i].position.x = oscXs[i].value
            rects[i].alpha = oscAs[i].value / 255
            rects[i].width = oscWs[i].value
            rects[i].rotation.z = oscRs[i].value
            dGlows[i].resize(width: abs(rects[i].width) + glowSize, height: rects[i].height + glowSize)
            dGlows[i].anchor = .center
            dGlows[i].position = rects[i].position
            dGlows[i].alpha = rects[i].alpha
            dGlows[i].rotation.z = rects[i].rotation.z
            dGlows[i].draw(in: g)
            rects[i].draw(in: g)
        }
        t1.draw(in: g)
    }

    private func requestOne() {
        for i in 0..<numAssets {
            if !dActive[i] {
                dActive[i] = true
                rects[i].alpha = 0
                rects[i].position = [Float.random(in: 0..<width), Float.random(in: 0..<height), 0]
                return
            }
        }
    }
}
