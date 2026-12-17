import HYPE_Swift

/// A swarm that changes color.
final class HBox009: ExampleSketch {
    private let canvasW: Float = 500
    private let canvasH: Float = 500
    private lazy var canvas = HCanvas(width: canvasW, height: canvasH)
    private let d1 = HBox(size: 500)
    private let oscRX = HOscillator(from: -360, to: 360, speed: 0.1)
    private let oscRY = HOscillator(from: -360, to: 360, speed: 0.2)
    private let oscRZ = HOscillator(from: -360, to: 360, speed: 0.3)
    private let numAssets = 20
    private var rects: [HRect] = []
    private var oscCs: [HOscillator] = []
    private lazy var swarm = HSwarm(goals: [[canvasW / 2, canvasH / 2, 0]], speed: 10, turnEase: 0.03, twitch: 20)
    private lazy var clrSRC = HImage(bitmap("HBox_color.png"))
    private lazy var clrHPC = HPixelColorist(clrSRC.bitmap)
    private let clrMax = 200
    private var palette: [HColor] = []
    private var clrMarkers: [HRect] = []

    override func setup() {
        clrSRC.resize(width: width, height: 18)
        clrSRC.position = .zero
        for i in 0..<clrMax {
            let tempPos = Float(clrSRC.bitmap.width) / Float(clrMax) * Float(i)
            palette.append(clrHPC.color(at: [tempPos, 0, 0]))
        }
        canvas.clearsEachFrame = false
        canvas.fade = 5 / 255
        for i in 0..<numAssets {
            let oscC = HOscillator(from: 0, to: Float(clrMax - 1), step: Float(i * 10))
            let clrMarker = HRect(width: 3, height: 14)
            clrMarker.stroke = nil
            clrMarker.fill = HColor(hex: 0xCCCCCC)
            clrMarker.position = [0, 20, 0]
            let rect = HRect(
                width: Float(Int.random(in: 10..<100) * 2), height: Float(Int.random(in: 2..<40) * 2), cornerRadius: 4
            )
            rect.stroke = nil
            rect.fill = .white
            rect.anchor = .center
            rect.position = [canvasW / 2, canvasH / 2, 0]
            canvas.add(rect)
            swarm.addTarget(rect)
            oscCs.append(oscC)
            clrMarkers.append(clrMarker)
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
        for i in 0..<numAssets {
            oscCs[i].run()
            let tempPos = (clrSRC.width / Float(clrMax)) * Float(Int(oscCs[i].value))
            clrMarkers[i].position = [tempPos, 20, 0]
            rects[i].fill = palette[Int(oscCs[i].value)]
        }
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
        clrSRC.draw(in: g)
        clrMarkers.forEach { $0.draw(in: g) }
        g.rect(x: 0, y: 40, width: 200, height: 200, fill: HColor(hex: 0x111111), stroke: nil)
        g.image(canvas.texture, x: 0, y: 40, width: 200, height: 200)
        drawGuides()
    }
}
