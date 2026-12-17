import HYPE_Swift

/// Stars in a honeycomb.
final class HHexLayout008: ExampleSketch {
    private let numAssets = 169
    private var paths: [HPath] = []
    private lazy var layout = HHexLayout(center: [width / 2, height / 2, 0], spacing: 22)
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let path = HPath.star(points: 5, depth: 0.5, angle: -90)
            path.stroke = nil
            path.fill = colors.randomColor()
            path.anchor = .center
            path.resize(to: 38)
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
