import HYPE_Swift

/// Overlapping, on their points.
final class HHexLayout006: ExampleSketch {
    private let numAssets = 169
    private var paths: [HPath] = []
    private lazy var layout = HHexLayout(center: [width / 2, height / 2, 0], spacing: 28)
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0xCCCCCC, 0x999999, 0x666666, 0x4D4D4D, 0x333333)

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let path = HPath.polygon(sides: 6, angle: -90)
            path.stroke = HStroke(colors.randomColor())
            path.fill = nil
            path.anchor = .center
            path.resize(to: 70)
            path.position = point
            paths.append(path)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        paths.forEach { $0.draw(in: g) }
        drawGuides()
    }
}
