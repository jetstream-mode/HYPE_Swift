import HYPE_Swift

/// A swarm that paints: drag.
final class HSwarm004: ExampleSketch {
    private let numAssets = 40
    private var numActive = 0
    private var rects: [HRect] = []
    private let swarm = HSwarm(speed: 7, turnEase: 0.05, twitch: 20)
    private let timer = HTimer(seconds: 0.25)
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)
    private lazy var canvas = HCanvas(width: width, height: height)

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.clearsDepth = true
        for _ in 0..<numAssets {
            let rect = HRect(
                width: Float(Int.random(in: 14..<28)), height: Float(Int.random(in: 3..<8)), cornerRadius: 6
            )
            rect.stroke = HStroke(HColor(hex: 0x000000, alpha: 100 / 255), width: 2)
            rect.fill = colors.randomColor()
            rect.position = [centerX, centerY, 0]
            rect.anchor = .center
            rects.append(rect)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        timer.run()
        if timer.hasFired && numActive < numAssets {
            swarm.addTarget(rects[numActive])
            canvas.add(rects[numActive])
            numActive += 1
        }
        swarm.goals = [touchLocation]
        swarm.run()
        canvas.draw(in: g)
        drawGuides()
    }
}
