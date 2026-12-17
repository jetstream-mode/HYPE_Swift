import HYPE_Swift

/// A swarm in the colors of a field: drag.
final class HSwarm005: ExampleSketch {
    private let numAssets = 40
    private var numActive = 0
    private var rects: [HRect] = []
    private let swarm = HSwarm(speed: 7, turnEase: 0.05, twitch: 20)
    private let timer = HTimer(seconds: 0.25)
    private lazy var colors = HColorField(width: width, height: height, spots: [
        HColorField.Spot(x: 0, y: height / 2, color: HColor(hex: 0xFF0066), radius: 0.5),
        HColorField.Spot(x: width, y: height / 2, color: HColor(hex: 0x3300FF), radius: 0.5)
    ], parts: .fill)
    private lazy var canvas = HCanvas(width: width, height: height)

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.clearsDepth = true
        for _ in 0..<numAssets {
            let rect = HRect(
                width: Float(Int.random(in: 14..<28)), height: Float(Int.random(in: 3..<8)), cornerRadius: 6
            )
            rect.stroke = HStroke(HColor(hex: 0x000000, alpha: 100 / 255), width: 2)
            rect.fill = .black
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
        for i in 0..<numActive {
            rects[i].fill = .black
            colors.apply(to: rects[i])
        }
        canvas.draw(in: g)
        drawGuides()
    }
}
