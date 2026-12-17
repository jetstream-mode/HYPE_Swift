import HYPE_Swift

/// Boxes that grow and shrink: drag to turn.
final class HBox018: ExampleSketch {
    private let numAssets = 100
    private let dSize: Float = 90
    private var boxes: [HBox] = []
    private var oscSs: [HOscillator] = []
    private let layout = HGridLayout(columns: 10, start: [-180, -180, 0], spacing: [140, 140, 0])

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let oscS = HOscillator(from: 0.5, to: 1.5, frequency: 2, step: Float(i * 3))
            let box = HBox(size: dSize)
            box.stroke = nil
            box.rotation.x = 45
            box.rotation.y = 45
            box.position = [point.x, point.y, -500]
            oscSs.append(oscS)
            boxes.append(box)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.pointLight(HColor(hex: 0xFF3300), at: [0, centerY, -300])
        g.pointLight(HColor(hex: 0x0095A8), at: [width, centerY, -300])
        g.pointLight(HColor(hex: 0xFFCC00), at: [centerX, centerY, -400])
        g.push()
        g.translate([centerX, centerY, -500])
        g.rotateX(degrees: HMath.map(touchLocation.y, from: 0, height, to: -180, 180))
        g.rotateY(degrees: HMath.map(touchLocation.x, from: 0, width, to: -180, 180))
        g.translate([-centerX, -centerY, 500])
        for i in 0..<numAssets {
            oscSs[i].run()
            boxes[i].resize(to: dSize * oscSs[i].value)
            boxes[i].draw(in: g)
        }
        g.pop()
        drawGuides()
    }
}
