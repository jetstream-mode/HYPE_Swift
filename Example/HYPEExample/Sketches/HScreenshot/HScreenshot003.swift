import HYPE_Swift

/// Save what is on a canvas.
final class HScreenshot003: ExampleSketch {
    private let d1 = HRect(size: 100, cornerRadius: 5)
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)
    private lazy var canvas = HCanvas(width: width, height: height)
    private let screenshot = HScreenshot()
    private var savesFrame = false
    private var message = "Touch to save a frame"

    override func setup() {
        d1.stroke = HStroke(HColor(hex: 0x000000, alpha: 55 / 255))
        d1.anchor = .center
        d1.rotation.z = 45
        canvas.clearsEachFrame = false
        canvas.fade = 5 / 255
        canvas.clearsDepth = true
        canvas.add(d1)
        screenshot.onSave = { [weak self] in self?.message = "Saved \($0.lastPathComponent) in Documents/output" }
    }

    override func draw() {
        g.background(backgroundColor)
        d1.fill = colors.randomColor()
        d1.resize(to: Float(70 + Int.random(in: 0..<5) * 35))
        d1.position = [.random(in: 0..<width), .random(in: 0..<height), 0]
        canvas.draw(in: g)
        drawGuides()
        g.text(message, x: 40, y: height - 40, size: 22, fill: HColor(hex: 0x999999))
        if savesFrame {
            screenshot.save(in: self)
            savesFrame = false
        }
    }

    override func touchBegan() {
        savesFrame = true
    }
}
