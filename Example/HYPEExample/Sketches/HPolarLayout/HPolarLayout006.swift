import HYPE_Swift

/// A dense spiral in flickering colors.
final class HPolarLayout006: ExampleSketch {
    private let numAssets = 1100
    private var rects: [HRect] = []
    private let dSize: Float = 14
    private lazy var layout = HPolarLayout(
        center: [width / 2, height / 2, 0], length: 0.35, angleStep: 572.958, scaleStep: 0.0036
    )
    private var clrHue = 0

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let rect = HRect(size: dSize, cornerRadius: 4)
            rect.stroke = nil
            rect.fill = .white
            rect.anchor = .center
            rect.resize(to: dSize * layout.scale(at: i))
            rect.position = point
            rects.append(rect)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        clrHue += 1
        if clrHue > 360 {
            clrHue = 0
        }
        for i in 0..<numAssets {
            let color = HColor(
                hue: Float(clrHue) / 360, saturation: Float.random(in: 0.5..<1), brightness: Float.random(in: 0.75..<1)
            )
            rects[i].fill = color
            rects[i].draw(in: g)
        }
        drawGuides()
    }
}
