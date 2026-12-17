import HYPE_Swift

/// A moon that changes color.
final class HOrbiter3D008: ExampleSketch {
    private let d1 = HRect(size: 70, cornerRadius: 6)
    private lazy var orb1 = HOrbiter3D(center: [centerX, centerY, 0], radius: 280, speed: -1.5, orbitSpeed: -0.2)
    private lazy var orb2 = HOrbiter3D(
        center: [centerX, centerY, 0], radius: 105, speed: 5, orbitSpeed: 2, parent: orb1
    )
    private lazy var canvas = HCanvas(width: width, height: height)
    private lazy var clrSRC = HImage(bitmap("HOrbiter3D_color.png"))
    private lazy var clrHPC = HPixelColorist(clrSRC.bitmap)
    private var clrMin = 0
    private let clrMax = 200
    private var palette: [HColor] = []
    private let clrMarker = HRect(width: 3, height: 14)

    override func setup() {
        clrSRC.resize(width: width, height: 18)
        clrSRC.position = .zero
        clrMarker.stroke = nil
        clrMarker.fill = HColor(hex: 0xCCCCCC)
        clrMarker.position = [0, 20, 0]
        for i in 0..<clrMax {
            let tempPos = Float(clrSRC.bitmap.width) / Float(clrMax) * Float(i)
            palette.append(clrHPC.color(at: [tempPos, 0, 0]))
        }
        canvas.clearsEachFrame = false
        canvas.fade = 1 / 255
        canvas.clearsDepth = true
        d1.stroke = nil
        d1.fill = HColor(hex: 0x242424)
        d1.anchor = .center
        d1.rotation.z = 45
        canvas.add(d1)
    }

    override func draw() {
        g.background(backgroundColor)
        clrSRC.draw(in: g)
        clrMarker.draw(in: g)
        orb2.run()
        d1.position = orb2.position
        canvas.draw(in: g)
        d1.fill = palette[clrMin]
        clrMin += 1
        if clrMin == clrMax {
            clrMin = 0
        }
        let tempPos = (clrSRC.width / Float(clrMax)) * Float(clrMin)
        clrMarker.position = [tempPos, 20, 0]
        drawGuides()
    }
}
