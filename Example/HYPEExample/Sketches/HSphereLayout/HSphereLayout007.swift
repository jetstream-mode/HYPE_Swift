import HYPE_Swift

/// Evenly spaced.
final class HSphereLayout007: ExampleSketch {
    private let numAssets = 320
    private var boxes: [HBox] = []
    private lazy var layout = HSphereLayout(
        center: [width / 2, height / 2, 0], radius: 280, arrangement: .proportional(detail: 13)
    )

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let box = HBox(size: 14)
            box.depth = 56
            box.stroke = nil
            box.position = point
            layout.turnOutward(box, at: i)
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
