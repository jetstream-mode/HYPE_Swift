import HYPE_Swift

/// A net pushed up and pulled down.
final class HMagneticField009: ExampleSketch {
    override var backgroundColor: HColor { .black }
    private let gridCols = 61
    private let gridRows = 61
    private let gridSpacing: Float = 22
    private lazy var gridStartX: Float = -(Float(gridCols - 1) * gridSpacing) / 2
    private lazy var gridStartY: Float = -(Float(gridRows - 1) * gridSpacing) / 2
    private lazy var numAssets = gridCols * gridRows
    private lazy var layout = HGridLayout(
        columns: gridCols, start: [gridStartX, gridStartY, 0], spacing: [gridSpacing, gridSpacing, 0]
    )
    private var positions: [HVector] = []
    private lazy var dHeight: [Float] = Array(repeating: 0, count: numAssets)
    private let fieldRepel = HMagneticField()
    private let repelPull: Float = 1200
    private let repelHeight: Float = 220
    private let fieldAttract = HMagneticField()
    private let attractPull: Float = 1200
    private let attractDepth: Float = 220
    private let numMagnets = 6
    private var dMagnets: [HEllipse] = []
    private let swarm = HSwarm(speed: 6, turnEase: 0.03, twitch: 20)
    private let tilt: Float = 58

    override func setup() {
        for i in 0..<numAssets {
            positions.append(layout.point(at: i))
        }
        swarm.goals.append([0, 0, 0])
        for i in 0..<numMagnets {
            let dMagnet = HEllipse(radius: 5)
            dMagnet.stroke = nil
            dMagnet.anchor = .center
            dMagnet.rotation.x = -tilt
            dMagnet.position = [Float(Int.random(in: -400..<400)), Float(Int.random(in: -400..<400)), 0]
            swarm.addTarget(dMagnet)
            if i < numMagnets / 2 {
                fieldRepel.poles.append(HMagneticField.Pole(x: dMagnet.position.x, y: dMagnet.position.y, polarity: 3))
                dMagnet.fill = HColor(hex: 0xFF3300)
            } else {
                fieldAttract.poles.append(
                    HMagneticField.Pole(x: dMagnet.position.x, y: dMagnet.position.y, polarity: -3)
                )
                dMagnet.fill = HColor(hex: 0x80C41C)
            }
            dMagnets.append(dMagnet)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        swarm.run()
        for i in 0..<numMagnets {
            if i < numMagnets / 2 {
                fieldRepel.poles[i].position = [dMagnets[i].position.x, dMagnets[i].position.y, 0]
            } else {
                fieldAttract.poles[i - numMagnets / 2].position = [dMagnets[i].position.x, dMagnets[i].position.y, 0]
            }
        }
        for i in 0..<numAssets {
            let up: Float = strength(
                field: fieldRepel, x: positions[i].x, y: positions[i].y, pull: repelPull, limit: repelHeight
            )
            let down: Float = strength(
                field: fieldAttract, x: positions[i].x, y: positions[i].y, pull: attractPull, limit: attractDepth
            )
            dHeight[i] = up - down
        }
        g.push()
        g.translate(x: centerX, y: centerY + 60)
        g.rotateX(degrees: tilt)
        for r in 0..<gridRows {
            for c in 0..<gridCols {
                let i = (r * gridCols) + c
                if c < gridCols - 1 {
                    g.line(
                        from: [positions[i].x, positions[i].y, dHeight[i]],
                        to: [positions[i + 1].x, positions[i + 1].y, dHeight[i + 1]],
                        stroke: HStroke(HColor(hex: 0xECECEC, alpha: 150 / 255))
                    )
                }
                if r < gridRows - 1 {
                    g.line(
                        from: [positions[i].x, positions[i].y, dHeight[i]],
                        to: [positions[i + gridCols].x, positions[i + gridCols].y, dHeight[i + gridCols]],
                        stroke: HStroke(HColor(hex: 0xECECEC, alpha: 150 / 255))
                    )
                }
            }
        }
        for i in 0..<numMagnets {
            dMagnets[i].position.z = heightAt(x: dMagnets[i].position.x, y: dMagnets[i].position.y)
            dMagnets[i].draw(in: g)
        }
        g.pop()
    }

    private func heightAt(x: Float, y: Float) -> Float {
        let col = min(max(Int(((x - gridStartX) / gridSpacing).rounded()), 0), gridCols - 1)
        let row = min(max(Int(((y - gridStartY) / gridSpacing).rounded()), 0), gridRows - 1)
        return dHeight[(row * gridCols) + col]
    }

    private func strength(field: HMagneticField, x: Float, y: Float, pull: Float, limit: Float) -> Float {
        let force = field.force(at: [x, y, 0])
        let push = (force * force).sum().squareRoot() * pull
        return limit * push / (push + limit)
    }
}
