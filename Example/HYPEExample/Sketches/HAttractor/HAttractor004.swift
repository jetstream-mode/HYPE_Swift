import HYPE_Swift

/// Four forces, each pulling in its own part of the grid.
final class HAttractor004: ExampleSketch {
    private let attractor = HAttractor(forces: [
        HAttractionForce(x: 450 - 216, y: 450 - 216, radius: 170),
        HAttractionForce(x: 450 + 216, y: 450 - 216, radius: 170),
        HAttractionForce(x: 450 + 216, y: 450 + 216, radius: 170),
        HAttractionForce(x: 450 - 216, y: 450 + 216, radius: 170)
    ])
    private var rects: [HRect] = []

    override func setup() {
        attractor.isDebugEnabled = true
        let grid = HGridLayout(columns: 24, start: [36, 36, 0], spacing: [36, 36, 0])
        for point in grid.prefix(576) {
            let rect = makeRect(size: 35, at: point)
            rects.append(rect)
            attractor.addTarget(rect, maxSpeed: 14, maxForce: 0.14)
        }
    }

    override func draw(in g: HGraphics) {
        g.background(backgroundColor)
        attractor.run()
        rects.forEach { $0.draw(in: g) }
        drawGuides(in: g, color: HColor(hex: 0xFF3300))
    }
}
