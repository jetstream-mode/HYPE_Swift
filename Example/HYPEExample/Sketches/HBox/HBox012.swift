import HYPE_Swift

/// A hundred boxes in three lights.
final class HBox012: ExampleSketch {
    private let numAssets = 100
    private let dSize: Float = 90
    private var boxes: [HBox] = []
    private let layout = HGridLayout(columns: 10, start: [-180, -180, 0], spacing: [140, 140, 0])

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let box = HBox(size: dSize)
            box.stroke = nil
            box.rotation.z = 33
            box.position = [point.x, point.y, -500]
            boxes.append(box)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.pointLight(HColor(hex: 0xFF3300), at: [0, centerY, -300])
        g.pointLight(HColor(hex: 0x0095A8), at: [width, centerY, -300])
        g.pointLight(HColor(hex: 0xFFCC00), at: [centerX, centerY, -400])
        boxes.forEach { $0.draw(in: g) }
        drawGuides()
    }
}
