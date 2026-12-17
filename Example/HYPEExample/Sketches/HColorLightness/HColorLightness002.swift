import HYPE_Swift

/// Brightness against lightness.
final class HColorLightness002: ExampleSketch {
    private let numBright = 528
    private let numLight = 528
    private lazy var numAssets = numBright + numLight
    private var ellipses: [HEllipse] = []
    private var layoutBright = HGridLayout(columns: 32, start: [884, 884, 0], spacing: [-28, -28, 0])
    private var layoutLight = HGridLayout(columns: 32, start: [16, 16, 0], spacing: [28, 28, 0])
    private lazy var brightness = HColorLightness(img, from: 0, to: 1, measure: .brightness)
    private lazy var lightness = HColorLightness(img, from: 0, to: 1)
    private lazy var img = bitmap("HColorLightness_orange_ball.png").resized(width: Int(width), height: Int(height))

    override func setup() {
        for i in 0..<numAssets {
            let ellipse = HEllipse(radius: 14)
            ellipse.stroke = nil
            ellipse.anchor = .center
            if i < numBright {
                let point = layoutBright.next()!
                brightness.run(at: point)
                ellipse.fill = HColor(hex: 0xFF3300)
                ellipse.position = point
                ellipse.scale(by: brightness.value)
            } else {
                let point = layoutLight.next()!
                lightness.run(at: point)
                ellipse.fill = .white
                ellipse.position = point
                ellipse.scale(by: lightness.value)
            }
            ellipses.append(ellipse)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        ellipses.forEach { $0.draw(in: g) }
        drawGuides()
    }
}
