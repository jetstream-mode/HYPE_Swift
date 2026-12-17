import HYPE_Swift

/// Touch for the next group of colors.
final class HGroupColorPool001: ExampleSketch {
    private let numAssets = 100
    private var ellipses: [HEllipse] = []
    private var pools = HGroupColorPool([
        HColorPool(hex: 0xFF3300, 0xFF6600, 0xFF9900, 0xFFFFFF),
        HColorPool(hex: 0x33FF00, 0x66FF00, 0x99FF00, 0xFFFFFF),
        HColorPool(hex: 0x0033FF, 0x0066FF, 0x0099FF, 0xFFFFFF)
    ])

    override func setup() {
        for _ in 0..<numAssets {
            let ellipse = HEllipse(radius: 70)
            ellipse.stroke = nil
            ellipse.anchor = .center
            ellipses.append(ellipse)
        }
        resetAll(with: pools.current)
    }

    override func draw() {
        g.background(backgroundColor)
        ellipses.forEach { $0.draw(in: g) }
        drawGuides()
    }

    override func touchBegan() {
        resetAll(with: pools.next())
    }

    private func resetAll(with colors: HColorPool) {
        for ellipse in ellipses {
            ellipse.position = [.random(in: 0..<width), .random(in: 0..<height), 0]
            ellipse.fill = colors.randomColor().opacity(.random(in: 50..<255) / 255)
        }
    }
}
