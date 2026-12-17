import HYPE_Swift

/// Clearing, fading and keeping, side by side.
final class HCanvas003: ExampleSketch {
    private lazy var canvas1 = HCanvas(width: centerX, height: centerY)
    private lazy var canvas2 = canvas1.copy()
    private lazy var canvas3 = canvas1.copy()
    private lazy var canvas4 = canvas1.copy()
    private let d1 = HRect(size: 50, cornerRadius: 5)
    private lazy var d2 = d1.copy()
    private lazy var d3 = d1.copy()
    private lazy var d4 = d1.copy()

    override func setup() {
        d1.stroke = HStroke(HColor(hex: 0xFF3300), width: 3)
        d1.fill = HColor(hex: 0x0095A8)
        d1.position = .zero
        d1.anchor = .center
        d1.rotation.z += 45
        canvas1.clearsEachFrame = true
        canvas2.backgroundColor = HColor(hex: 0x00616F)
        canvas3.clearsEachFrame = false
        canvas3.clearsDepth = true
        canvas4.clearsEachFrame = false
        canvas4.fade = 3 / 255
        canvas4.clearsDepth = true
        canvas2.position = [centerX, 0, 0]
        canvas3.position = [0, centerY, 0]
        canvas4.position = [centerX, centerY, 0]
        canvas1.add(d1)
        canvas2.add(d2)
        canvas3.add(d3)
        canvas4.add(d4)
    }

    override func draw() {
        g.background(backgroundColor)
        d1.resize(to: Float(20 + (Int.random(in: 0..<5) * 20)))
        d1.position = [Float.random(in: 0..<centerX), Float.random(in: 0..<centerY), 0]
        d2.resize(to: Float(20 + (Int.random(in: 0..<5) * 20)))
        d2.position = [Float.random(in: 0..<centerX), Float.random(in: 0..<centerY), 0]
        d3.resize(to: Float(20 + (Int.random(in: 0..<5) * 20)))
        d3.position = [Float.random(in: 0..<centerX), Float.random(in: 0..<centerY), 0]
        d4.resize(to: Float(20 + (Int.random(in: 0..<5) * 20)))
        d4.position = [Float.random(in: 0..<centerX), Float.random(in: 0..<centerY), 0]
        for shape in [canvas1, canvas2, canvas3, canvas4] { shape.draw(in: g) }
    }
}
