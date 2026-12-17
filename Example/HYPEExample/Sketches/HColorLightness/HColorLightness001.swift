import HYPE_Swift

/// Dots sized by an image.
final class HColorLightness001: ExampleSketch {
    private let numAssets = 1024
    private var ellipses: [HEllipse] = []
    private let layout = HGridLayout(columns: 32, start: [16, 16, 0], spacing: [28, 28, 0])
    private lazy var lightness = HColorLightness(img, from: 0.1, to: 2)
    private lazy var img = bitmap("HColorLightness_testplate.png").resized(width: Int(width), height: Int(height))

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            lightness.run(at: point)
            let ellipse = HEllipse(radius: 7)
            ellipse.stroke = nil
            ellipse.fill = .white
            ellipse.anchor = .center
            ellipse.position = point
            ellipse.scale(by: lightness.value)
            ellipses.append(ellipse)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        ellipses.forEach { $0.draw(in: g) }
        drawGuides()
    }
}
