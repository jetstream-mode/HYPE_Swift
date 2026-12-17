import HYPE_Swift

/// A cube of 125 textured boxes.
final class HBox021: ExampleSketch {
    private let gridCols = 5
    private let gridRows = 5
    private let gridDepth = 5
    private lazy var numAssets = gridCols * gridRows * gridDepth
    private var boxes: [HBox] = []
    private var oscRXs: [HOscillator] = []
    private var oscRYs: [HOscillator] = []
    private var oscRZs: [HOscillator] = []
    private var oscCs: [HOscillator] = []
    private lazy var layout = HGridLayout(
        columns: gridCols, rows: gridRows, start: [-400, -400, -400], spacing: [400, 400, 400]
    )
    private lazy var i1 = bitmap("HBox_color.png")
    private lazy var i2 = bitmap("HBox_tex_00.png")
    private lazy var colors = HPixelColorist(i1)

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let oscRX = HOscillator(from: -360, to: 360, speed: 0.1, step: Float(i) * 0.25)
            let oscRY = HOscillator(from: -360, to: 360, speed: 0.2, step: Float(i) * 0.25)
            let oscRZ = HOscillator(from: -360, to: 360, speed: 0.3, step: Float(i) * 0.25)
            let oscC = HOscillator(from: 0, to: Float(i1.width), step: Float(i * 2))
            let box = HBox(size: 200)
            box.textures = HBox.Textures(i2)
            box.stroke = HStroke(HColor(hex: 0x000000, alpha: 225 / 255), width: 2)
            box.fill = HColor(hex: 0xFFFFFF, alpha: 225 / 255)
            box.position = point
            oscRXs.append(oscRX)
            oscRYs.append(oscRY)
            oscRZs.append(oscRZ)
            oscCs.append(oscC)
            boxes.append(box)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.lights()
        g.push()
        g.translate([centerX, centerY, -200])
        g.rotateY(degrees: Float(frameCount))
        for i in 0..<numAssets {
            oscRXs[i].run()
            oscRYs[i].run()
            oscRZs[i].run()
            oscCs[i].run()
            let x = min(max(oscCs[i].value, 0), Float(i1.width - 1))
            boxes[i].fill = colors.color(at: [x, 0, 0])
            boxes[i].rotation.x = oscRXs[i].value
            boxes[i].rotation.y = oscRYs[i].value
            boxes[i].rotation.z = oscRZs[i].value
            boxes[i].draw(in: g)
        }
        g.pop()
        drawGuides()
    }
}
