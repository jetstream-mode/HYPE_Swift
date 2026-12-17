import HYPE_Swift

/// A swarm after ten moving leaders.
final class HSwarm007: ExampleSketch {
    private let numAssets = 100
    private var numActive = 0
    private var rects: [HRect] = []
    private let swarm = HSwarm(speed: 5.6, turnEase: 0.1, twitch: 15)
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)
    private lazy var canvas = HCanvas(width: width, height: height)
    private let numLeaders = 10
    private var dLeaders: [HRect] = []
    private var tweens: [HTween] = []
    private let timer = HTimer(seconds: 2)

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.fade = 40 / 255
        swarm.idleGoal = [centerX, centerY, 0]
        for _ in 0..<numLeaders {
            let dLeader = HRect(size: 14, cornerRadius: 7)
            dLeader.stroke = HStroke(HColor(hex: 0xECECEC), width: 2)
            dLeader.fill = HColor(hex: 0x111111)
            dLeader.position = [Float(Int.random(in: 140..<756)), Float(Int.random(in: 140..<756)), 0]
            dLeader.anchor = .center
            dLeader.rotation.z = 45
            let tween = HTween(
                from: dLeader.position, to: [Float.random(in: 0..<width), Float.random(in: 0..<height), 0], ease: 0.01,
                spring: 0.9
            )
            dLeaders.append(dLeader)
            tweens.append(tween)
        }
        for _ in 0..<numAssets {
            let rect = HRect(width: 11, height: 3, cornerRadius: 6)
            rect.anchor = .center
            rect.stroke = nil
            rect.fill = colors.randomColor()
            rects.append(rect)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        timer.run()
        for i in 0..<numLeaders {
            if timer.hasFired {
                tweens[i].restart(
                    from: dLeaders[i].position,
                    to: [Float(Int.random(in: 140..<756)), Float(Int.random(in: 140..<756)), 0]
                )
            }
            if !tweens[i].isDone {
                tweens[i].run()
            }
            dLeaders[i].position = tweens[i].values
        }
        if numActive < numAssets {
            canvas.add(rects[numActive])
            swarm.addTarget(rects[numActive])
            numActive += 1
        }
        swarm.goals = dLeaders.map(\.position)
        swarm.run()
        canvas.draw(in: g)
        dLeaders.forEach { $0.draw(in: g) }
        drawGuides()
    }
}
