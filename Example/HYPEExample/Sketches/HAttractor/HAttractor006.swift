import HYPE_Swift

/// A force in front of a flat grid pushes its boxes back into the stage.
final class HAttractor006: ExampleSketch {
    private let attractor = HAttractor(forces: [
        HAttractionForce(x: 450, y: 450, z: 140, radius: 300, mode: .repel)
    ])
    private var boxes: [HBox] = []

    override func setup() {
        attractor.isDebugEnabled = true
        let grid = HGridLayout(columns: 24, rows: 24, start: [36, 36, 0], spacing: [36, 36, 36])
        for point in grid.prefix(576) {
            let box = makeBox(size: 14, at: point)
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
