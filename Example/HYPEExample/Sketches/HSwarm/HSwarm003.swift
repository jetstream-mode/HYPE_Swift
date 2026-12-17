import HYPE_Swift

/// A swarm that twitches.
final class HSwarm003: ExampleSketch {
    private let numAssets = 40
    private var numActive = 0
    private var rects: [HRect] = []
    private let swarm = HSwarm(speed: 7, turnEase: 0.05, twitch: 20)
    private let timer = HTimer(seconds: 0.25)
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)

    override func setup() {
        swarm.goals.append([centerX, centerY, 0])
        for _ in 0..<numAssets {
            let rect = HRect(width: 25, height: 8, cornerRadius: 6)
            rect.stroke = nil
            rect.fill = colors.randomColor()
            rect.position = [700, 140, 0]
            rect.anchor = .center
            rects.append(rect)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        timer.run()
        if timer.hasFired && numActive < numAssets {
            swarm.addTarget(rects[numActive])
            numActive += 1
        }
        swarm.run()
        for i in 0..<numActive {
            rects[i].draw(in: g)
        }
        g.ellipse(
            center: [centerX, centerY, 0], width: 6, height: 6, fill: nil,
            stroke: HStroke(HColor(hex: 0x0095A8), width: 2)
        )
        g.ellipse(
            center: [700, 140, 0], width: 6, height: 6, fill: nil, stroke: HStroke(HColor(hex: 0xFF3300), width: 2)
        )
        drawGuides()
    }
}
