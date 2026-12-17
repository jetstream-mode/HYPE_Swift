import HYPE_Swift

/// Squares that come and go.
final class HTween008: ExampleSketch {
    private let numAssets = 250
    private var rects: [HRect] = []
    private lazy var dSize: [Float] = Array(repeating: 0, count: numAssets)
    private lazy var dState: [Int] = Array(repeating: 0, count: numAssets)
    private var tweens: [HTween] = []
    private var timers: [HTimer] = []
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)
    private let trigger = HRandomTrigger(chance: 5 / 15)

    override func setup() {
        for _ in 0..<numAssets {
            let rect = HRect(cornerRadius: 14)
            rect.stroke = nil
            rect.anchor = .center
            rect.rotation.z = 45
            let tween = HTween()
            let timer = HTimer(seconds: 3)
            rects.append(rect)
            tweens.append(tween)
            timers.append(timer)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        trigger.run()
        if trigger.hasFired {
            appear()
        }
        for i in 0..<numAssets {
            if dState[i] == 0 {
                continue
            }
            if dState[i] == 1 {
                tweens[i].run()
                if tweens[i].isDone {
                    timers[i].restart()
                    dState[i] = 2
                }
            } else if dState[i] == 2 {
                timers[i].run()
                if timers[i].hasFired {
                    tweens[i].ease = 0.1
                    tweens[i].spring = 0.7
                    tweens[i].restart(from: 1, to: 0)
                    dState[i] = 3
                }
            } else if dState[i] == 3 {
                tweens[i].run()
                if tweens[i].isDone {
                    dState[i] = 0
                    continue
                }
            }
            rects[i].resize(to: dSize[i] * tweens[i].value)
            rects[i].anchor = .center
            rects[i].draw(in: g)
        }
        drawGuides()
    }

    private func appear() {
        for i in 0..<numAssets {
            if dState[i] == 0 {
                dSize[i] = Float(35 * Int.random(in: 1..<6))
                rects[i].fill = colors.randomColor()
                rects[i].position = [Float.random(in: 0..<width), Float.random(in: 0..<height), 0]
                tweens[i].ease = 0.03
                tweens[i].spring = 0.95
                tweens[i].restart(from: 0, to: 1)
                dState[i] = 1
                return
            }
        }
    }
}
