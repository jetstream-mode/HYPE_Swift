import HYPE_Swift

/// Trails with and without fill and stroke.
final class HCanvas004: ExampleSketch {
    private lazy var canvas1 = HCanvas(width: centerX, height: centerY)
    private lazy var canvas2 = canvas1.copy()
    private lazy var canvas3 = canvas1.copy()
    private lazy var canvas4 = canvas1.copy()
    private let r1 = HRotate(z: 1)
    private lazy var d1 = HRect(size: dW, cornerRadius: 20)
    private lazy var d2 = d1.copy()
    private lazy var d3 = d1.copy()
    private lazy var d4 = d1.copy()
    private let dW: Float = 100

    override func setup() {
        d1.stroke = HStroke(HColor(hex: 0xFF3300))
        d1.fill = HColor(hex: 0x0095A8)
        d1.position = [centerX / 2, centerY / 2, 0]
        d1.setAnchor(x: dW / 2, y: -50)
        canvas1.clearsEachFrame = false
        canvas1.fade = 0
        canvas1.clearsDepth = true
        canvas2.clearsEachFrame = false
        canvas2.fade = 1 / 255
        canvas2.clearsDepth = true
        canvas3.clearsEachFrame = false
        canvas3.fade = 1 / 255
        canvas3.clearsDepth = true
        canvas4.clearsEachFrame = false
        canvas4.fade = 1 / 255
        canvas4.clearsDepth = true
        canvas2.position = [centerX, 0, 0]
        canvas3.position = [0, centerY, 0]
        canvas4.position = [centerX, centerY, 0]
        canvas1.add(d1)
        canvas2.add(d2)
        d3.fill = nil
        canvas3.add(d3)
        d4.stroke = nil
        canvas4.add(d4)
    }

    override func draw() {
        g.background(backgroundColor)
        r1.run()
        d1.rotation.z = r1.rotation.z
        d2.rotation.z = r1.rotation.z
        d3.rotation.z = r1.rotation.z
        d4.rotation.z = r1.rotation.z
        for shape in [canvas1, canvas2, canvas3, canvas4] { shape.draw(in: g) }
        drawMarks()
    }

    private func drawMarks() {
        g.line(from: [width * 0.25, 0, 0], to: [width * 0.25, height, 0], stroke: HStroke(HColor(hex: 0x666666)))
        g.line(from: [width * 0.75, 0, 0], to: [width * 0.75, height, 0], stroke: HStroke(HColor(hex: 0x666666)))
        g.line(from: [0, height * 0.25, 0], to: [width, height * 0.25, 0], stroke: HStroke(HColor(hex: 0x666666)))
        g.line(from: [0, height * 0.75, 0], to: [width, height * 0.75, 0], stroke: HStroke(HColor(hex: 0x666666)))
        g.line(from: [width * 0.5, 0, 0], to: [width * 0.5, height, 0], stroke: HStroke(HColor(hex: 0x999999)))
        g.line(from: [0, height * 0.5, 0], to: [width, height * 0.5, 0], stroke: HStroke(HColor(hex: 0x999999)))
    }
}
