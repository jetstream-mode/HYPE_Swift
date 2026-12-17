import HYPE_Swift

/// A hundred boxes.
final class HBox011: ExampleSketch {
    private let numAssets = 100
    private let dSize: Float = 90
    private var boxes: [HBox] = []
    private let layout = HGridLayout(columns: 10, start: [-180, -180, 0], spacing: [140, 140, 0])

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let box = HBox(size: dSize)
            box.rotation.z = 33
            box.position = [point.x, point.y, -500]
            boxes.append(box)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.lights()
        boxes.forEach { $0.draw(in: g) }
        drawGuides()
    }
}
