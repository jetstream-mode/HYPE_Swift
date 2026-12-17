import HYPE_Swift

/// Squares that turn on a fading canvas.
final class HTween009: ExampleSketch {
    override var backgroundColor: HColor { .black }
    private let numAssets = 150
    private var rects: [HRect] = []
    private lazy var dSize: [Float] = Array(repeating: 0, count: numAssets)
    private lazy var dState: [Int] = Array(repeating: 0, count: numAssets)
    private var tSs: [HTween] = []
    private var tRs: [HTween] = []
    private var tAs: [HTween] = []
    private var timers: [HTimer] = []
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)
    private let trigger = HRandomTrigger(chance: 1 / 6)
    private lazy var canvas = HCanvas(width: width, height: height)

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.fade = 1 / 255
        canvas.clearsDepth = true
        for _ in 0..<numAssets {
            let rect = HRect(cornerRadius: 14)
            rect.stroke = HStroke(.black)
            rect.fill = HColor(hex: 0x000000, alpha: 25 / 255)
            rect.anchor = .center
            let tS = HTween()
            let tR = HTween()
            let tA = HTween()
            let timer = HTimer(seconds: 0.25)
            rects.append(rect)
            tSs.append(tS)
            tRs.append(tR)
            tAs.append(tA)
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
            if !tSs[i].isDone {
                tSs[i].run()
            }
            if !tRs[i].isDone {
                tRs[i].run()
            }
            if !tAs[i].isDone {
                tAs[i].run()
            }
            if dState[i] == 1 {
                if tAs[i].isDone {
                    timers[i].restart()
                    dState[i] = 2
                }
            } else if dState[i] == 2 {
                timers[i].run()
                if timers[i].hasFired {
                    tSs[i].ease = 0.01
                    tSs[i].spring = 0.99
                    tSs[i].restart(from: 1, to: 2)
                    tRs[i].ease = 0.01
                    tRs[i].spring = 0.7
                    tRs[i].restart(from: 90, to: -90)
                    tAs[i].ease = 0.01
                    tAs[i].spring = 0.95
                    tAs[i].restart(from: 255, to: 0)
                    dState[i] = 3
                }
            } else if dState[i] == 3 {
                if tAs[i].isDone {
                    canvas.remove(rects[i])
                    dState[i] = 0
                    continue
                }
            }
            rects[i].resize(to: dSize[i] * tSs[i].value)
            rects[i].anchor = .center
            rects[i].rotation.z = tRs[i].value
            rects[i].alpha = tAs[i].value / 255
        }
        canvas.draw(in: g)
    }

    private func appear() {
        for i in 0..<numAssets {
            if dState[i] == 0 {
                dSize[i] = Float(35 + (Int.random(in: 0..<5) * 35))
                rects[i].stroke = HStroke(colors.randomColor())
                rects[i].position = [Float.random(in: 0..<width), Float.random(in: 0..<height), 0]
                rects[i].resize(to: 0)
                rects[i].rotation.z = -90
                rects[i].alpha = 0
                canvas.add(rects[i])
                tSs[i].ease = 0.03
                tSs[i].spring = 0.95
                tSs[i].restart(from: 0, to: 1)
                tRs[i].ease = 0.01
                tRs[i].spring = 0.7
                tRs[i].restart(from: -90, to: 90)
                tAs[i].ease = 0.1
                tAs[i].spring = 0.95
                tAs[i].restart(from: 0, to: 255)
                dState[i] = 1
                return
            }
        }
    }
}
