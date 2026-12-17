import HYPE_Swift

/// Touch to move the goal.
final class HFollow006: ExampleSketch {
    private let d1 = HRect(size: 140, cornerRadius: 56)
    private let d2 = HRect(size: 35)
    private lazy var follow = HFollow(position: [centerX, centerY, 0], ease: 0.01, spring: 0.95, goal: d2.position)

    override func setup() {
        d2.stroke = nil
        d2.fill = HColor(hex: 0xFF3300)
        d2.anchor = .center
        d2.position = [140, 140, 0]
        d2.rotation.z = 45
        d1.stroke = HStroke(HColor(gray: 0, alpha: 150 / 255), width: 2)
        d1.position = [centerX, centerY, 0]
        d1.anchor = .center
        d1.rotation.z = 45
    }

    override func draw() {
        g.background(backgroundColor)
        follow.run()
        d1.position = follow.position
        d1.draw(in: g)
        d2.draw(in: g)
        drawGuides()
    }

    override func touchBegan() {
        d2.position = touchLocation
    }
}
