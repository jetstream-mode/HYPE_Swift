import HYPE_Swift

/// See-through boxes inside each other.
final class HBox019: ExampleSketch {
    private let numAssets = 25
    private let dSize: Float = 500
    private var boxes: [HBox] = []
    private var oscRXs: [HOscillator] = []
    private var oscRYs: [HOscillator] = []
    private var oscRZs: [HOscillator] = []
    private var oscSs: [HOscillator] = []
    private var textures: [HBitmap] = []

    override func setup() {
        for i in 0..<6 {
            textures.append(bitmap("HBox_tex_0\(i + 1).png"))
        }
        for i in 0..<numAssets {
            let oscRX = HOscillator(from: -360, to: 360, speed: 0.1, step: Float(i))
            let oscRY = HOscillator(from: -360, to: 360, speed: 0.2, step: Float(i))
            let oscRZ = HOscillator(from: -360, to: 360, speed: 0.3, step: Float(i))
            let oscS = HOscillator(from: 0.5, to: 1, frequency: 2, step: Float(i))
            let box = HBox(size: dSize)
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
            oscSs.append(oscS)
            boxes.append(box)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.lights()
        for i in 0..<numAssets {
            oscRXs[i].run()
            oscRYs[i].run()
            oscRZs[i].run()
            oscSs[i].run()
            boxes[i].resize(to: dSize * oscSs[i].value)
            boxes[i].rotation.x = oscRXs[i].value
            boxes[i].rotation.y = oscRYs[i].value
            boxes[i].rotation.z = oscRZs[i].value
            boxes[i].draw(in: g)
        }
        drawGuides()
    }
}
