import HYPE_Swift

/// A flower that leaves a trail.
final class HOrbiter012: ExampleSketch {
    private let numAssets = 200
    private var ellipses: [HEllipse] = []
    private var orbiters: [HOrbiter] = []
    private var oscRadii: [HOscillator] = []
    private var oscSs: [HOscillator] = []
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)
    private let numPetals = 15
    private lazy var canvas = HCanvas(width: width, height: height)

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.fade = 2 / 255
        for i in 0..<numAssets {
            let angle = Float(i) * (360 / Float(numAssets))
            let ellipse = HEllipse()
            ellipse.stroke = nil
            ellipse.fill = colors.randomColor()
            ellipse.anchor = .center
            canvas.add(ellipse)
            let orbiter = HOrbiter(center: [centerX, centerY, 0], speed: 0.25, angle: angle)
            let oscRadius = HOscillator(from: 140, to: 380, step: angle * Float(numPetals))
            let oscS = HOscillator(from: 3, to: 20, frequency: 5, step: angle * Float(numPetals))
            ellipses.append(ellipse)
            orbiters.append(orbiter)
            oscRadii.append(oscRadius)
            oscSs.append(oscS)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<numAssets {
            oscRadii[i].run()
            oscSs[i].run()
            orbiters[i].radius = oscRadii[i].value
            orbiters[i].run()
            ellipses[i].resize(to: oscSs[i].value)
            ellipses[i].position = orbiters[i].position
        }
        canvas.draw(in: g)
        drawGuides()
    }
}
