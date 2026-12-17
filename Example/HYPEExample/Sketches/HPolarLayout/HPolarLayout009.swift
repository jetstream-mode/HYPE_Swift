import HYPE_Swift

/// A spiral of turning hexagons.
final class HPolarLayout009: ExampleSketch {
    override var backgroundColor: HColor { .black }
    private let numAssets = 600
    private var boxes: [HBox] = []
    private let dSize: Float = 84
    private lazy var layout = HPolarLayout(center: [width / 2, height / 2, 0], length: 0.98, angleStep: 5.73)
    private let colors = HColorPool(
        hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0xCCCCCC, 0x999999, 0x666666, 0x4D4D4D, 0x333333, 0x242424, 0x202020,
        0x111111, 0x080808, 0x000000
    )
    private var ranSeedNum: Float = 1
    private var oscZs: [HOscillator] = []
    private var oscRXs: [HOscillator] = []
    private var oscRYs: [HOscillator] = []
    private var oscRZs: [HOscillator] = []

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let box = HBox(size: dSize)
            box.stroke = nil
            box.position = point
            let oscZ = HOscillator(from: -1260, to: 140, step: Float(i))
            let oscRX = HOscillator(from: -360, to: 360, speed: 0.3, step: Float(i * 2))
            let oscRY = HOscillator(from: -360, to: 360, speed: 0.3, step: Float(i * 2))
            let oscRZ = HOscillator(from: -360, to: 360, speed: 0.05, frequency: 3, step: Float(i))
            boxes.append(box)
            oscZs.append(oscZ)
            oscRXs.append(oscRX)
            oscRYs.append(oscRY)
            oscRZs.append(oscRZ)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.lights()
        for i in 0..<numAssets {
            oscZs[i].run()
            oscRXs[i].run()
            oscRYs[i].run()
            oscRZs[i].run()
            boxes[i].fill = colors.color(seed: i * Int(ranSeedNum))
            boxes[i].position.z = oscZs[i].value
            boxes[i].rotation.x = oscRXs[i].value
            boxes[i].rotation.y = oscRYs[i].value
            boxes[i].rotation.z = oscRZs[i].value
            boxes[i].draw(in: g)
        }
        ranSeedNum += 0.5
        if ranSeedNum > 300 {
            ranSeedNum = 1
        }
        drawGuides()
    }
}
