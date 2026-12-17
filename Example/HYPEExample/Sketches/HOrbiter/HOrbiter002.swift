import HYPE_Swift

/// Two rings.
final class HOrbiter002: ExampleSketch {
    private let numOuter = 24
    private let numInner = 12
    private lazy var numAssets = numOuter + numInner
    private var ellipses: [HEllipse] = []
    private var orbiters: [HOrbiter] = []

    override func setup() {
        for i in 0..<numAssets {
            let ellipse = HEllipse(radius: 14)
            ellipse.stroke = nil
            ellipse.anchor = .center
            let orbiter: HOrbiter
            if i < numOuter {
                ellipse.fill = HColor(hex: 0xFF3300)
                orbiter = HOrbiter(
                    center: [centerX, centerY, 0], radius: 320, speed: 0.5, angle: Float(i) * (360 / Float(numOuter))
                )
            } else {
                ellipse.fill = HColor(hex: 0x0095A8)
                orbiter = HOrbiter(
                    center: [centerX, centerY, 0], radius: 160, speed: -1, angle: Float(i) * (360 / Float(numInner))
                )
            }
            ellipses.append(ellipse)
            orbiters.append(orbiter)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<numAssets {
            orbiters[i].run()
            ellipses[i].position = orbiters[i].position
            ellipses[i].draw(in: g)
        }
        drawGuides()
    }
}
