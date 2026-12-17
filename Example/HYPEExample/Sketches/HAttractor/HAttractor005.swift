import HYPE_Swift

/// One force pushes while the other pulls.
final class HAttractor005: ExampleSketch {
    private let attractor = HAttractor(forces: [
        HAttractionForce(x: 450 - 200, y: 450, radius: 210, mode: .repel),
        HAttractionForce(x: 450 + 200, y: 450, radius: 210, mode: .attract)
    ])
    private var rects: [HRect] = []

    override func setup() {
        attractor.isDebugEnabled = true
        // Like the original, the grid is laid out from the bottom right.
        let grid = HGridLayout(columns: 33, start: [850, 850, 0], spacing: [-25, -25, 0])
        for point in grid.prefix(33 * 33) {
            let rect = makeRect(size: 24, at: point)
            rects.append(rect)
            attractor.addTarget(rect, maxSpeed: 14, maxForce: 0.14)
        }
    }

    override func draw(in g: HGraphics) {
        g.background(backgroundColor)
        attractor.run()
        rects.forEach { $0.draw(in: g) }
        drawGuides(in: g)
    }
}
