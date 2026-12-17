import HYPE_Swift

/// Four poles that swarm.
final class HMagneticField005: ExampleSketch {
    private let numAssets = 930
    private var shapes: [HShape] = []
    private let layout = HGridLayout(columns: 31, start: [15, 30, 0], spacing: [29, 29, 0])
    private lazy var field = HMagneticField(poles: [
        HMagneticField.Pole(x: centerX, y: centerY, polarity: 2),
        HMagneticField.Pole(x: centerX, y: centerY, polarity: 2),
        HMagneticField.Pole(x: centerX, y: centerY, polarity: -2),
        HMagneticField.Pole(x: centerX, y: centerY, polarity: -2)
    ])
    private let numMagnets = 4
    private var dMagnets: [HRect] = []
    private let swarm = HSwarm(speed: 10, turnEase: 0.04, twitch: 20)

    override func setup() {
        let arrow = HShape(svg("HMagneticField_arrow.svg"))
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let shape = arrow.copy()
            shape.overridesStyle = true
            shape.resize(to: 28)
            shape.anchor = .center
            shape.stroke = nil
            shape.fill = .white
            shape.position = point
            shapes.append(shape)
        }
        swarm.goals.append([centerX, centerY, 0])
        for _ in 0..<numMagnets {
            let dMagnet = HRect(size: 14, cornerRadius: 7)
            dMagnet.stroke = HStroke(.white, width: 2)
            dMagnet.fill = .black
            dMagnet.position = [Float.random(in: 0..<width), Float.random(in: 0..<height), 0]
            dMagnet.anchor = .center
            swarm.addTarget(dMagnet)
            dMagnets.append(dMagnet)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        swarm.run()
        for i in 0..<numMagnets {
            if i < 2 {
                dMagnets[i].fill = HColor(hex: 0xFF3300)
            } else {
                dMagnets[i].fill = HColor(hex: 0x237D26)
            }
            field.poles[i].position = dMagnets[i].position
        }
        for i in 0..<numAssets {
            shapes[i].rotation.z = field.rotation(at: shapes[i].position)
            shapes[i].draw(in: g)
        }
        dMagnets.forEach { $0.draw(in: g) }
        drawGuides()
    }
}
