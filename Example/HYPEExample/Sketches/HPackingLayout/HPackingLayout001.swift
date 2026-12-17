import HYPE_Swift

/// Circles that fill the stage: touch for others.
final class HPackingLayout001: ExampleSketch {
    private let numAssets = 300
    private var ellipses: [HEllipse] = []

    override func setup() {
        packCircles()
    }

    override func draw() {
        g.background(backgroundColor)
        ellipses.forEach { $0.draw(in: g) }
        drawGuides()
    }

    override func touchBegan() {
        packCircles()
    }

    private func packCircles() {
        let layout = HPackingLayout(
            width: width, height: height, count: numAssets, attempts: 1500, minimumSize: 3, maximumSize: 350
        )
        ellipses = layout.circles.map { circle in
            let ellipse = HEllipse(radius: circle.diameter / 2)
            ellipse.stroke = nil
            ellipse.fill = .white
            ellipse.anchor = .center
            ellipse.position = circle.center
            return ellipse
        }
    }
}
