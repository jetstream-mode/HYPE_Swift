import HYPE_Swift

/// Poles that swarm in the dark.
final class HMagneticField007: ExampleSketch {
    override var backgroundColor: HColor { .black }
    private let numAssets = 2500
    private var shapes: [HShape] = []
    private let layout = HGridLayout(columns: 50, start: [-84, -84, 0], spacing: [22, 22, 0])
    private let field = HMagneticField()
    private let numMagnets = 10
    private var dMagnets: [HRect] = []
    private let swarm = HSwarm(speed: 10, turnEase: 0.03, twitch: 20)

    override func setup() {
        for _ in 0..<numMagnets {
            if Int.random(in: 0..<2) == 0 {
                field.poles.append(
                    HMagneticField.Pole(x: Float.random(in: 0..<width), y: Float.random(in: 0..<height), polarity: 3)
                )
            } else {
                field.poles.append(
                    HMagneticField.Pole(x: Float.random(in: 0..<width), y: Float.random(in: 0..<height), polarity: -3)
                )
            }
        }
        let arrow = HShape(svg("HMagneticField_arrow.svg"))
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let shape = arrow.copy()
            shape.overridesStyle = true
            shape.resize(to: 28)
            shape.stroke = nil
            shape.setAnchor(x: -28, y: -28)
            shape.position = point
            shapes.append(shape)
        }
        swarm.goals.append([centerX, centerY, 0])
        for _ in 0..<numMagnets {
            let dMagnet = HRect(size: 7)
            dMagnet.position = [Float.random(in: 0..<width), Float.random(in: 0..<height), 0]
            swarm.addTarget(dMagnet)
            dMagnets.append(dMagnet)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        swarm.run()
        for i in 0..<numMagnets {
            field.poles[i].position = dMagnets[i].position
        }
        for i in 0..<numAssets {
            shapes[i].rotation.z = field.rotation(at: shapes[i].position)
            shapes[i].draw(in: g)
        }
        drawGuides()
    }
}
