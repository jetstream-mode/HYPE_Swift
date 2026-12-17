import HYPE_Swift

/// Bars turned by an image.
final class HColorLightness003: ExampleSketch {
    private let numAssets = 1024
    private var rects: [HRect] = []
    private let layout = HGridLayout(columns: 32, start: [16, 16, 0], spacing: [28, 28, 0])
    private lazy var lightness = HColorLightness(img, from: 0, to: 90)
    private lazy var colors = HPixelColorist(img, parts: .fill)
    private lazy var img = bitmap("HColorLightness_testplate.png").resized(width: Int(width), height: Int(height))

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            lightness.run(at: point)
            let rect = HRect(width: 28, height: 7, cornerRadius: 3)
            rect.stroke = nil
            rect.anchor = .center
            rect.position = point
            rect.rotation.z = lightness.value
            colors.apply(to: rect)
            rects.append(rect)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        rects.forEach { $0.draw(in: g) }
        drawGuides()
    }
}
