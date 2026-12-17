import HYPE_Swift

/// A sphere around a sphere.
final class HSphereLayout009: ExampleSketch {
    private let numAssets = 200
    private var boxes: [HBox] = []
    private lazy var layout = HSphereLayout(
        center: [width / 2, height / 2, 0], radius: 140, skipsPoles: true, offsetsRows: true
    )

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let box = HBox(size: 14)
            box.depth = 70
            box.stroke = nil
            box.position = point
            layout.turnOutward(box, at: i)
            if i > 99 {
                box.fill = HColor(hex: 0xFF3300)
            }
            boxes.append(box)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.push()
        if isTouching { rotateStageWithTouch() }
        g.lights()
        boxes.forEach { $0.draw(in: g) }
        drawAxes()
        g.pop()
    }
}
