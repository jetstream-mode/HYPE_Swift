import HYPE_Swift

/// Touch for the next color.
final class HColorPool005: ExampleSketch {
    private let numAssets = 200
    private var shapes: [HDrawable] = []
    private lazy var dRotation: [Float] = Array(repeating: 0, count: numAssets)
    private var rotators: [HRotate] = []
    private let colors = HColorPool(hex: 0xFFFFFF, 0x333333, 0x0095A8, 0xFF3300)
    private var colorIndex = 0

    override func setup() {
        for i in 0..<numAssets {
            let shape: HDrawable
            if Int.random(in: 0..<14) == 0 {
                shape = HRect(size: 100, cornerRadius: 14)
            } else {
                shape = HEllipse()
            }
            let scale = 35 + (Int.random(in: 0..<3) * 35)
            shape.stroke = nil
            shape.fill = colors[colorIndex]
            shape.resize(to: Float(scale))
            shape.setAnchor(x: Float(scale / 4), y: Float(scale / 4))
            shape.position = [Float.random(in: 0..<width), Float.random(in: 0..<height), 0]
            dRotation[i] = Float(Int.random(in: 0..<360))
            let rotator = HRotate(z: Float.random(in: -4..<4))
            shapes.append(shape)
            rotators.append(rotator)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<numAssets {
            rotators[i].run()
            shapes[i].fill = colors[colorIndex]
            shapes[i].rotation.z = dRotation[i] + rotators[i].rotation.z
            shapes[i].draw(in: g)
        }
        drawGuides()
    }

    override func touchBegan() {
        colorIndex += 1
    }
}
