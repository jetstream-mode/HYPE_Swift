import HYPE_Swift

/// Two colors for each shape.
final class HColorPool003: ExampleSketch {
    private let numAssets = 100
    private var shapes: [HDrawable] = []
    private lazy var dRotation: [Float] = Array(repeating: 0, count: numAssets)
    private var rotators: [HRotate] = []
    private var colors = HColorPool()

    override func setup() {
        colors.add(.white, count: 9)
        colors.add(HColor(hex: 0xECECEC), count: 9)
        colors.add(HColor(hex: 0xCCCCCC), count: 9)
        colors.add(HColor(hex: 0x333333), count: 3)
        colors.add(HColor(hex: 0x0095A8), count: 2)
        colors.add(HColor(hex: 0x00616F), count: 2)
        colors.add(HColor(hex: 0xFF3300))
        colors.add(HColor(hex: 0xFF6600))
        for i in 0..<numAssets {
            let shape: HDrawable
            if Int.random(in: 0..<14) == 0 {
                shape = HRect(size: 100, cornerRadius: 14)
            } else {
                shape = HEllipse()
            }
            let scale = 35 + (Int.random(in: 0..<3) * 35)
            shape.stroke = HStroke(colors.randomColor().opacity(150 / 255), width: 4)
            shape.fill = colors.randomColor().opacity(50 / 255)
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
            shapes[i].rotation.z = dRotation[i] + rotators[i].rotation.z
            shapes[i].draw(in: g)
        }
        drawGuides()
    }
}
