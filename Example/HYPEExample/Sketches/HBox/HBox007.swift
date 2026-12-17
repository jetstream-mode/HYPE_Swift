import HYPE_Swift

/// A fading canvas as texture.
final class HBox007: ExampleSketch {
    private let canvasW: Float = 500
    private let canvasH: Float = 500
    private lazy var canvas = HCanvas(width: canvasW, height: canvasH)
    private let d1 = HRect(size: 50)
    private let d2 = HBox(size: 500)
    private let oscRX = HOscillator(from: -360, to: 360, speed: 0.1)
    private let oscRY = HOscillator(from: -360, to: 360, speed: 0.2)
    private let oscRZ = HOscillator(from: -360, to: 360, speed: 0.3)

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.fade = 5 / 255
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF3300)
        d1.anchor = .center
        d1.rotation.z = 45
        canvas.add(d1)
        d2.textures = HBox.Textures(canvas.texture)
        d2.stroke = HStroke(HColor(hex: 0xFF3300, alpha: 100 / 255), width: 2)
        d2.fill = HColor(hex: 0xFFFFFF, alpha: 225 / 255)
        d2.position = [centerX, centerY, -500]
    }

    override func draw() {
        g.background(backgroundColor)
        g.depthMode = .sorted
        d1.resize(to: Float(20 + (Int.random(in: 0..<5) * 20)))
        d1.position = [Float.random(in: 0..<canvasW), Float.random(in: 0..<canvasH), 0]
        canvas.run()
        oscRX.run()
        oscRY.run()
        oscRZ.run()
        d2.rotation.x = oscRX.value
        d2.rotation.y = oscRY.value
        d2.rotation.z = oscRZ.value
        d2.draw(in: g)
        g.depthMode = .drawingOrder
        g.rect(x: 0, y: 0, width: 200, height: 200, fill: HColor(hex: 0x111111), stroke: nil)
        g.image(canvas.texture, x: 0, y: 0, width: 200, height: 200)
        drawGuides()
    }
}
