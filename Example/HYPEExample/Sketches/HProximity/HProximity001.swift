import HYPE_Swift

/// Larger when nearer: drag.
final class HProximity001: ExampleSketch {
    private lazy var d1 = HRect(size: dSize)
    private let d2 = HRect(size: 14)
    private let dSize: Float = 70
    private lazy var follow = HFollow(position: [centerX, centerY, 0])
    private let proximity = HProximity(minimum: 0.25, maximum: 1.5, radius: 350, spring: 0.95, ease: 0.4)

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF3300)
        d1.position = [centerX, centerY, 0]
        d1.rotation.z += 45
        d1.anchor = .center
        d2.stroke = nil
        d2.fill = HColor(hex: 0x00FF00)
        d2.position = [centerX, centerY, 0]
        d2.rotation.z += 45
        d2.anchor = .center
    }

    override func draw() {
        g.background(backgroundColor)
        if hasBeenTouched { follow.goal = touchLocation }
        follow.run()
        d1.position = follow.position
        proximity.run(from: d1.position, to: d2.position)
        d1.resize(to: dSize)
        d1.scale(by: proximity.value)
        d1.anchor = .center
        d1.draw(in: g)
        d2.draw(in: g)
        g.ellipse(
            center: [centerX, centerY, 0], width: 700, height: 700, fill: nil, stroke: HStroke(HColor(hex: 0x4D4D4D))
        )
        drawGuides()
    }
}
