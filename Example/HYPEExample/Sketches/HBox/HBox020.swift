import HYPE_Swift

/// Boxes in colors from an image.
final class HBox020: ExampleSketch {
    private let numAssets = 50
    private var boxes: [HBox] = []
    private var oscRXs: [HOscillator] = []
    private var oscRYs: [HOscillator] = []
    private var oscRZs: [HOscillator] = []
    private var oscCs: [HOscillator] = []
    private var textures: [HBitmap] = []
    private lazy var clrSRC = HImage(bitmap("HBox_color.png"))
    private lazy var clrHPC = HPixelColorist(clrSRC.bitmap)
    private let clrMax = 200
    private var palette: [HColor] = []
    private var clrMarkers: [HRect] = []

    override func setup() {
        for i in 0..<6 {
            textures.append(bitmap("HBox_tex_0\(i + 1).png"))
        }
        clrSRC.resize(width: width, height: 18)
        clrSRC.position = .zero
        for i in 0..<clrMax {
            let tempPos = Float(clrSRC.bitmap.width) / Float(clrMax) * Float(i)
            palette.append(clrHPC.color(at: [tempPos, 0, 0]))
        }
        for i in 0..<numAssets {
            let oscRX = HOscillator(from: -360, to: 360, speed: 0.1, step: Float(i))
            let oscRY = HOscillator(from: -360, to: 360, speed: 0.2, step: Float(i))
            let oscRZ = HOscillator(from: -360, to: 360, speed: 0.3, step: Float(i))
            let oscC = HOscillator(from: 0, to: Float(clrMax - 1), step: Float(i * 2))
            let clrMarker = HRect(width: 3, height: 14)
            clrMarker.stroke = nil
            clrMarker.fill = HColor(hex: 0xCCCCCC)
            clrMarker.position = [0, 20, 0]
            let box = HBox(size: 500)
            box.textures[.front] = textures[0]
            box.textures[.back] = textures[1]
            box.textures[.top] = textures[2]
            box.textures[.bottom] = textures[3]
            box.textures[.left] = textures[4]
            box.textures[.right] = textures[5]
            box.stroke = HStroke(HColor(hex: 0x000000, alpha: 225 / 255), width: 2)
            box.fill = HColor(hex: 0xFFFFFF, alpha: 225 / 255)
            box.position = [centerX, centerY, -500]
            oscRXs.append(oscRX)
            oscRYs.append(oscRY)
            oscRZs.append(oscRZ)
            oscCs.append(oscC)
            clrMarkers.append(clrMarker)
            boxes.append(box)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        clrSRC.draw(in: g)
        for i in 0..<numAssets {
            oscCs[i].run()
            let tempPos = (clrSRC.width / Float(clrMax)) * Float(Int(oscCs[i].value))
            clrMarkers[i].position = [tempPos, 20, 0]
            clrMarkers[i].draw(in: g)
        }
        g.lights()
        for i in 0..<numAssets {
            oscRXs[i].run()
            oscRYs[i].run()
            oscRZs[i].run()
            boxes[i].fill = palette[Int(oscCs[i].value)]
            boxes[i].rotation.x = oscRXs[i].value
            boxes[i].rotation.y = oscRYs[i].value
            boxes[i].rotation.z = oscRZs[i].value
            boxes[i].draw(in: g)
        }
        drawGuides()
    }
}
