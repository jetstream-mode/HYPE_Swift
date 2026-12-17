import HYPE_Swift

/// Squares that spread out.
final class HTween007: ExampleSketch {
    private let numAssets = 25
    private var numActive = 0
    private var nextIndex = 0
    private var rects: [HRect] = []
    private var tweens: [HTween] = []
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)
    private let trigger = HRandomTrigger(chance: 1 / 15)

    override func setup() {
        for _ in 0..<numAssets {
            let rect = HRect(cornerRadius: 14)
            rect.stroke = nil
            rect.anchor = .center
            rect.rotation.z = 45
            let tween = HTween(ease: 0.01, spring: 0.9)
            rects.append(rect)
            tweens.append(tween)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        trigger.run()
        if trigger.hasFired {
            rects[nextIndex].resize(to: Float(35 + (Int.random(in: 0..<5) * 35)))
            rects[nextIndex].anchor = .center
            rects[nextIndex].fill = colors.randomColor()
            rects[nextIndex].position = [centerX, centerY, 0]
            tweens[nextIndex].restart(
                from: [centerX, centerY, 0], to: [Float.random(in: 0..<width), Float.random(in: 0..<height), 0]
            )
            nextIndex = (nextIndex + 1) % numAssets
            if numActive < numAssets {
                numActive += 1
            }
        }
        for i in 0..<numActive {
            if !tweens[i].isDone {
                tweens[i].run()
            }
            rects[i].position = tweens[i].values
            rects[i].draw(in: g)
        }
        drawGuides()
    }
}
