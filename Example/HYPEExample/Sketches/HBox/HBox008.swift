import HYPE_Swift

/// A swarm painted on a box.
final class HBox008: ExampleSketch {
    private let canvasW: Float = 500
    private let canvasH: Float = 500
    private lazy var canvas = HCanvas(width: canvasW, height: canvasH)
    private let d1 = HBox(size: 500)
    private let oscRX = HOscillator(from: -360, to: 360, speed: 0.1)
    private let oscRY = HOscillator(from: -360, to: 360, speed: 0.2)
    private let oscRZ = HOscillator(from: -360, to: 360, speed: 0.3)
    private let numAssets = 20
    private var rects: [HRect] = []
    private lazy var swarm = HSwarm(goals: [[canvasW / 2, canvasH / 2, 0]], speed: 10, turnEase: 0.03, twitch: 20)
    private let colors = HColorPool(hex: 0xCCE70B, 0x80C41C, 0x40A629, 0x237D26, 0xFF3300, 0xFF6600)

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.fade = 5 / 255
        for _ in 0..<numAssets {
            let rect = HRect(
                width: Float(Int.random(in: 10..<100)), height: Float(Int.random(in: 2..<40)), cornerRadius: 4
            )
            rect.stroke = nil
            rect.fill = colors.randomColor()
            rect.anchor = .center
            rect.position = [canvasW / 2, canvasH / 2, 0]
            canvas.add(rect)
            swarm.addTarget(rect)
            rects.append(rect)
        }
        d1.textures = HBox.Textures(canvas.texture)
        d1.stroke = HStroke(HColor(hex: 0xFF3300, alpha: 100 / 255), width: 2)
        d1.fill = HColor(hex: 0xFFFFFF, alpha: 225 / 255)
        d1.position = [centerX, centerY, -500]
    }

    override func draw() {
        g.background(backgroundColor)
        g.depthMode = .sorted
        swarm.run()
        canvas.run()
        oscRX.run()
        oscRY.run()
        oscRZ.run()
        d1.rotation.x = oscRX.value
        d1.rotation.y = oscRY.value
        d1.rotation.z = oscRZ.value
        d1.draw(in: g)
        g.depthMode = .drawingOrder
        g.rect(x: 0, y: 0, width: 200, height: 200, fill: HColor(hex: 0x111111), stroke: nil)
        g.image(canvas.texture, x: 0, y: 0, width: 200, height: 200)
        drawGuides()
    }
}
