import Foundation
import HYPE_Swift

/// A swarm between two points.
final class HSwarm002: ExampleSketch {
    private lazy var swarmStart = centerY - (centerY / 2)
    private lazy var swarmEnd = centerY + (centerY / 2)
    private let numAssets = 40
    private var numActive = 0
    private var rects: [HRect] = []
    private let swarm = HSwarm(speed: 5.6, turnEase: 0.025)
    private let timer = HTimer(seconds: 0.25)
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)

    override func setup() {
        swarm.goals.append([centerX, swarmEnd, 0])
        for _ in 0..<numAssets {
            let r = Float.random(in: 0..<(2 * .pi))
            let rect = HRect(width: 25, height: 8, cornerRadius: 6)
            rect.stroke = nil
            rect.fill = colors.randomColor()
            rect.position = [centerX, swarmStart, 0]
            rect.rotation.z = r * 180 / .pi
            rect.position += [cos(r) * 14, sin(r) * 14, 0]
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
            center: [centerX, swarmEnd, 0], width: 6, height: 6, fill: nil,
            stroke: HStroke(HColor(hex: 0x0095A8), width: 2)
        )
        g.ellipse(
            center: [centerX, swarmStart, 0], width: 6, height: 6, fill: nil,
            stroke: HStroke(HColor(hex: 0xFF3300), width: 2)
        )
        drawGuides()
    }
}
