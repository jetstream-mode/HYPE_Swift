import HYPE_Swift

/// A net that bends around the poles.
final class HMagneticField008: ExampleSketch {
    override var backgroundColor: HColor { .black }
    private let gridCols = 30
    private let gridRows = 30
    private let gridSpacing: Float = 30
    private lazy var layout = HGridLayout(
        columns: gridCols,
        start: [(width - Float(gridCols - 1) * gridSpacing) / 2, (height - Float(gridRows - 1) * gridSpacing) / 2, 0],
        spacing: [gridSpacing, gridSpacing, 0]
    )
    private let fieldRepel = HMagneticField()
    private let fieldAttract = HMagneticField()
    private let numMagnets = 6
    private var magnets: [HEllipse] = []
    private let swarm = HSwarm(speed: 6, turnEase: 0.03, twitch: 20)

    override func setup() {
        swarm.goals.append([centerX, centerY, 0])
        for i in 0..<numMagnets {
            let magnet = HEllipse(radius: 4)
            magnet.stroke = nil
            magnet.anchor = .center
            magnet.position = [.random(in: 0..<width), .random(in: 0..<height), 0]
            swarm.addTarget(magnet)
            if i < numMagnets / 2 {
                fieldRepel.poles.append(HMagneticField.Pole(x: magnet.position.x, y: magnet.position.y, polarity: 3))
                magnet.fill = HColor(hex: 0xFF3300)
            } else {
                fieldAttract.poles.append(HMagneticField.Pole(x: magnet.position.x, y: magnet.position.y, polarity: -3))
                magnet.fill = HColor(hex: 0x80C41C)
            }
            magnets.append(magnet)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        swarm.run()
        for i in 0..<numMagnets {
            if i < numMagnets / 2 {
                fieldRepel.poles[i].position = magnets[i].position
            } else {
                fieldAttract.poles[i - numMagnets / 2].position = magnets[i].position
            }
        }
        let bent = (0..<(gridCols * gridRows)).map { i in
            let point = layout.point(at: i)
            return point + bend(fieldRepel, at: point, limit: 200) + bend(fieldAttract, at: point, limit: 40)
        }
        let stroke = HStroke(HColor(hex: 0xECECEC, alpha: 150 / 255))
        for row in 0..<gridRows {
            for col in 0..<gridCols {
                let i = row * gridCols + col
                if col < gridCols - 1 { g.line(from: bent[i], to: bent[i + 1], stroke: stroke) }
                if row < gridRows - 1 { g.line(from: bent[i], to: bent[i + gridCols], stroke: stroke) }
            }
        }
        magnets.forEach { $0.draw(in: g) }
    }

    /// How far a field moves a point: more when it is stronger, but never beyond the limit.
    private func bend(_ field: HMagneticField, at point: HVector, limit: Float) -> HVector {
        let pull: Float = 400
        let force = field.force(at: point)
        let strength = (force * force).sum().squareRoot()
        guard strength > 0 else { return .zero }
        let push = strength * pull
        return force / strength * (limit * push / (push + limit))
    }
}
