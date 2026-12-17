import HYPE_Swift

/// Lights that swarm around.
final class HBox014: ExampleSketch {
    private let numAssets = 100
    private var boxes: [HBox] = []
    private let layout = HGridLayout(columns: 10, start: [-180, -180, 0], spacing: [140, 140, 0])
    private let numLights = 3
    private var dLights: [HEllipse] = []
    private let clrLight: [HColor] = [HColor(hex: 0xFF3300), HColor(hex: 0x0095A8), HColor(hex: 0xFFCC00)]
    private let lightZ: [Float] = [-300, -300, -400]
    private lazy var swarm = HSwarm(goals: [[centerX, centerY, 0]], speed: 4, turnEase: 0.02, twitch: 20)

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let size = 35 + (Int.random(in: 0..<5) * 35)
            let box = HBox(size: Float(size))
            box.stroke = nil
            box.rotation.z = Float.random(in: 0..<360)
            box.position = [point.x, point.y, Float(Int.random(in: -600..<0))]
            boxes.append(box)
        }
        for i in 0..<numLights {
            let dLight = HEllipse(radius: 10)
            dLight.stroke = HStroke(clrLight[i], width: 2)
            dLight.fill = HColor(hex: 0x111111)
            dLight.anchor = .center
            dLight.position = [Float.random(in: 0..<width), Float.random(in: 0..<height), 0]
            swarm.addTarget(dLight)
            dLights.append(dLight)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        swarm.run()
        for i in 0..<numLights {
            g.pointLight(clrLight[i], at: [dLights[i].position.x, dLights[i].position.y, lightZ[i]])
        }
        boxes.forEach { $0.draw(in: g) }
        dLights.forEach { $0.draw(in: g) }
        drawGuides()
    }
}
