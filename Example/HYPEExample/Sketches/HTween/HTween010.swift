import HYPE_Swift

/// Squares that bounce up and down.
final class HTween010: ExampleSketch {
    private let numAssets = 4
    private var numActive = 0
    private var rects: [HRect] = []
    private var tweens: [HTween] = []
    private let colors = HColorPool(hex: 0xFFFFFF, 0x666666, 0x0095A8, 0xFF3300)
    private let timer = HTimer(seconds: 0.2)
    private lazy var canvas = HCanvas(width: width, height: height)
    private let yPosTop = 140
    private lazy var yPosBot: Float = height - 140
    private lazy var goingDown: [Bool] = Array(repeating: false, count: numAssets)
    private let animDelayInit = 50
    private lazy var animDelay: [Int] = Array(repeating: 0, count: numAssets)

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.fade = 5 / 255
        for i in 0..<numAssets {
            let rect = HRect(size: 140, cornerRadius: 14)
            rect.stroke = nil
            rect.fill = colors[i]
            rect.position = [Float(133 + (i * 210)), Float(yPosTop), 0]
            rect.rotation.z = 45
            rect.anchor = .center
            let tween = HTween(
                from: [rect.position.x, Float(yPosTop), 0], to: [rect.position.x, yPosBot, 0], ease: 0.01, spring: 0.9
            )
            goingDown[i] = true
            animDelay[i] = animDelayInit
            rects.append(rect)
            tweens.append(tween)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        timer.run()
        if timer.hasFired && numActive < numAssets {
            canvas.add(rects[numActive])
            numActive += 1
        }
        for i in 0..<numActive {
            if !tweens[i].isDone {
                tweens[i].run()
                rects[i].position = tweens[i].values
            } else {
                animDelay[i] -= 1
                if animDelay[i] <= 0 {
                    goingDown[i] = !goingDown[i]
                    if goingDown[i] {
                        tweens[i].restart(
                            from: [rects[i].position.x, Float(yPosTop), 0], to: [rects[i].position.x, yPosBot, 0]
                        )
                    } else {
                        tweens[i].restart(
                            from: [rects[i].position.x, yPosBot, 0], to: [rects[i].position.x, Float(yPosTop), 0]
                        )
                    }
                    animDelay[i] = animDelayInit
                }
            }
        }
        canvas.draw(in: g)
        drawGuides()
    }
}
