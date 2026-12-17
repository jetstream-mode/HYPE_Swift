import Foundation
import HYPE_Swift

/// A force circles in front of a flat grid and pulls its boxes along.
final class HAttractor007: ExampleSketch {
    private let attractor = HAttractor(forces: [
        HAttractionForce(x: 450, y: 450, z: 140, radius: 300)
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

        let angle = Float(frameCount - 1) / 1.4 * .pi / 180
        attractor.forces[0].position = [450 + cos(angle) * 280, 450 + sin(angle) * 280, 140]
        attractor.run()

        rotateStage(g, degrees: Float(frameCount - 1) * 0.4)
        boxes.forEach { $0.draw(in: g) }
        drawAxes(in: g)
    }
}
