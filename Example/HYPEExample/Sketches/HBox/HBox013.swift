import HYPE_Swift

/// Boxes turning at random speeds.
final class HBox013: ExampleSketch {
    private let numAssets = 100
    private var boxes: [HBox] = []
    private var rotators: [HRotate] = []
    private let layout = HGridLayout(columns: 10, start: [-180, -180, 0], spacing: [140, 140, 0])

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let size = 35 + (Int.random(in: 0..<5) * 35)
            let rotator = HRotate(z: Float.random(in: -4..<4))
            let box = HBox(size: Float(size))
            box.stroke = nil
            box.position = [point.x, point.y, Float(Int.random(in: -600..<0))]
            rotators.append(rotator)
            boxes.append(box)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.pointLight(HColor(hex: 0xFF3300), at: [0, centerY, -300])
        g.pointLight(HColor(hex: 0x0095A8), at: [width, centerY, -300])
        g.pointLight(HColor(hex: 0xFFCC00), at: [centerX, centerY, -400])
        for i in 0..<numAssets {
            rotators[i].run()
            boxes[i].rotation.z = rotators[i].rotation.z
            boxes[i].draw(in: g)
        }
        drawGuides()
    }
}
