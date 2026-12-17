import HYPE_Swift

/// Icosahedrons on the move.
final class HSphereLayout011: ExampleSketch {
    private let numAssets = 100
    private var solids: [HIcosahedron] = []
    private lazy var layout = HSphereLayout(
        center: [width / 2, height / 2, 0], radius: 210, skipsPoles: true, offsetsRows: true
    )
    private let colors = HColorPool(hex: 0xFF6600, 0x0095A8, 0xEEEEEE, 0xFF3300, 0x00616F)
    private let dSize: Float = 14
    private var oscXs: [HOscillator] = []
    private var oscYs: [HOscillator] = []
    private var oscZs: [HOscillator] = []
    private var oscSs: [HOscillator] = []

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let solid = HIcosahedron(size: dSize)
            solid.stroke = nil
            solid.fill = colors[(i / 10) % 5]
            solid.position = point
            layout.turnOutward(solid, at: i)
            let oscX = HOscillator(from: -140, to: 140, speed: 2, frequency: 1.5, step: Float(i * 3), waveform: .ease)
            oscX.relativeValue = HVector(repeating: point.x)
            let oscY = HOscillator(from: -140, to: 140, frequency: 1.5, step: Float(i * 3), waveform: .ease)
            oscY.relativeValue = HVector(repeating: point.y)
            let oscZ = HOscillator(from: -280, to: 140, speed: 0.15, frequency: 10, step: Float(i * 3), waveform: .ease)
            oscZ.relativeValue = HVector(repeating: point.z)
            let oscS = HOscillator(from: 1, to: 2.5, speed: 0.15, frequency: 10, step: Float(i * 3), waveform: .ease)
            solids.append(solid)
            oscXs.append(oscX)
            oscYs.append(oscY)
            oscZs.append(oscZ)
            oscSs.append(oscS)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.push()
        if isTouching { rotateStageWithTouch() }
        g.lights()
        for i in 0..<numAssets {
            oscXs[i].run()
            oscYs[i].run()
            oscZs[i].run()
            oscSs[i].run()
            solids[i].resize(to: dSize * oscSs[i].value)
            solids[i].position = [oscXs[i].value, oscYs[i].value, oscZs[i].value]
            solids[i].draw(in: g)
        }
        drawAxes()
        g.pop()
    }
}
