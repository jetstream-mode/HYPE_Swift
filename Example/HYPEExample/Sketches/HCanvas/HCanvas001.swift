import HYPE_Swift

/// A canvas that fades.
final class HCanvas001: ExampleSketch {
    private lazy var canvas = HCanvas(width: width, height: height)
    private let d1 = HRect(size: 50, cornerRadius: 5)

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF3300)
        d1.position = .zero
        d1.anchor = .center
        d1.rotation.z += 45
        canvas.clearsEachFrame = false
        canvas.fade = 5 / 255
        canvas.add(d1)
    }

    override func draw() {
        g.background(backgroundColor)
        d1.resize(to: Float(20 + (Int.random(in: 0..<5) * 20)))
        d1.position = [Float.random(in: 0..<width), Float.random(in: 0..<height), 0]
        canvas.run()
        g.image(canvas.texture, x: 0, y: 0)
    }
}
