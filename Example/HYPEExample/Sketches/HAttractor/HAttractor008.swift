import HYPE_Swift

/// A force in every corner of a cube of 3,375 boxes pushes them away.
final class HAttractor008: ExampleSketch {
    private let attractor = HAttractor()
    private var boxes: [HBox] = []

    override func setup() {
        attractor.isDebugEnabled = true

        let first = HVector(170, 170, -280)
        let last = HVector(730, 730, 280)
        for z in [first.z, last.z] {
            for y in [first.y, last.y] {
                for x in [first.x, last.x] {
                    attractor.forces.append(HAttractionForce(x: x, y: y, z: z, radius: 250, mode: .repel))
                }
            }
        }

        let grid = HGridLayout(columns: 15, rows: 15, start: first, spacing: [40, 40, 40])
        for point in grid.prefix(15 * 15 * 15) {
            let box = makeBox(size: 7, at: point)
            boxes.append(box)
            attractor.addTarget(box, maxSpeed: 28, maxForce: 0.7)
        }
    }

    override func draw(in g: HGraphics) {
        g.background(backgroundColor)
        g.lights()
        attractor.run()

        rotateStage(g, degrees: Float(frameCount - 1) * 0.4)
        boxes.forEach { $0.draw(in: g) }
        drawAxes(in: g)
    }
}
