import HYPE_Swift

/// Three layers that fade at their own speed.
final class HCanvas002: ExampleSketch {
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)
    private lazy var canvas1 = HCanvas(width: width, height: height)
    private lazy var canvas2 = HCanvas(width: width, height: height)
    private lazy var canvas3 = HCanvas(width: width, height: height)
    private let d1 = HRect(cornerRadius: 7)
    private let d2 = HRect(cornerRadius: 7)
    private let d3 = HRect(cornerRadius: 7)

    override func setup() {
        canvas3.clearsEachFrame = false
        canvas3.fade = 6 / 255
        canvas2.clearsEachFrame = false
        canvas2.fade = 4 / 255
        canvas1.clearsEachFrame = false
        canvas1.fade = 2 / 255
        d1.stroke = nil
        d1.anchor = .center
        d1.rotation.z = 45
        canvas1.add(d1)
        d2.stroke = nil
        d2.anchor = .center
        d2.rotation.z = 45
        canvas2.add(d2)
        d3.stroke = nil
        d3.anchor = .center
        d3.rotation.z = 45
        canvas3.add(d3)
    }

    override func draw() {
        g.background(backgroundColor)
        let ranX = Float.random(in: 0..<width)
        let ranY = Float.random(in: 0..<height)
        let scale1 = 7 + (Int.random(in: 0..<5) * 7)
        let scale2 = (scale1 + 14) + (Int.random(in: 0..<10) * 7)
        let scale3 = (scale2 + 28) + (Int.random(in: 0..<5) * 14)
        d1.fill = colors.randomColor()
        d1.resize(width: Float(scale1), height: Float(scale1))
        d1.anchor = .center
        d1.position = [ranX, ranY, 0]
        d2.fill = colors.randomColor()
        d2.resize(width: Float(scale2), height: Float(scale2))
        d2.anchor = .center
        d2.position = [ranX, ranY, 0]
        d3.fill = colors.randomColor()
        d3.resize(width: Float(scale3), height: Float(scale3))
        d3.anchor = .center
        d3.position = [ranX, ranY, 0]
        for shape in [canvas3, canvas2, canvas1] { shape.draw(in: g) }
    }
}
