import HYPE_Swift

/// Around, leaving a trail.
final class HTween006: ExampleSketch {
    private lazy var d1 = HRect(size: dSize, cornerRadius: 14)
    private let dSize: Float = 140
    private lazy var colors = HPixelColorist(
        bitmap("HTween_color.jpg"), width: Int(width), height: Int(height), parts: .fill
    )
    private let marginOffset: Float = 210
    private lazy var v1 = HVector(marginOffset, marginOffset, 0)
    private lazy var v2 = HVector(width - marginOffset, marginOffset, 0)
    private lazy var v3 = HVector(width - marginOffset, height - marginOffset, 0)
    private lazy var v4 = HVector(marginOffset, height - marginOffset, 0)
    private lazy var t1 = HTween(through: [v1, v2, v3, v4], ease: 0.01, spring: 0.9)
    private let oscR = HOscillator(from: -180, to: 180, frequency: 2)
    private let oscS = HOscillator(from: 0.2, to: 1, speed: 0.5, frequency: 15)
    private lazy var canvas = HCanvas(width: width, height: height)

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.clearsDepth = true
        d1.stroke = HStroke(HColor(hex: 0x000000, alpha: 100 / 255))
        d1.fill = HColor(hex: 0xFF3300)
        d1.setAnchor(x: 70, y: -70)
        d1.position = [marginOffset, marginOffset, 0]
        d1.rotation.z = 45
        canvas.add(d1)
    }

    override func draw() {
        g.background(backgroundColor)
        t1.run()
        oscR.run()
        oscS.run()
        d1.position = t1.values
        d1.rotation.z = oscR.value
        d1.resize(to: dSize)
        d1.scale(by: oscS.value)
        colors.apply(to: d1)
        canvas.draw(in: g)
        drawGuides()
    }
}
