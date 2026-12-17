import HYPE_Swift

/// Lights that also move in depth.
final class HBox015: ExampleSketch {
    private let numAssets = 100
    private var boxes: [HBox] = []
    private let layout = HGridLayout(columns: 10, start: [-180, -180, 0], spacing: [140, 140, 0])
    private let numLights = 3
    private var dLights: [HEllipse] = []
    private let clrLight: [HColor] = [HColor(hex: 0xFF3300), HColor(hex: 0x0095A8), HColor(hex: 0xFFCC00)]
    private var oscZs: [HOscillator] = []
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
            let oscZ = HOscillator(from: -300, to: 300, speed: 0.1, frequency: 15, step: Float(i * 5))
            let dLight = HEllipse(radius: 10)
            dLight.stroke = HStroke(clrLight[i], width: 2)
            dLight.fill = HColor(hex: 0x111111)
            dLight.anchor = .center
            dLight.position = [Float.random(in: 0..<width), Float.random(in: 0..<height), 0]
            swarm.addTarget(dLight)
            oscZs.append(oscZ)
            dLights.append(dLight)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        swarm.run()
        for i in 0..<numLights {
            oscZs[i].run()
            dLights[i].position.z = oscZs[i].value
            g.pointLight(clrLight[i], at: dLights[i].position)
        }
        boxes.forEach { $0.draw(in: g) }
        dLights.forEach { $0.draw(in: g) }
        drawGuides()
    }
}
