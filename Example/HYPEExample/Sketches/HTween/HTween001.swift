import HYPE_Swift

/// Touch to move the square.
final class HTween001: ExampleSketch {
    private let d1 = HRect(size: 100, cornerRadius: 10)
    private var tween: HTween!
    private var goalX: Float = 0
    private var goalY: Float = 0
    private let ease: Float = 0.005
    private let spring: Float = 0.95

    override func setup() {
        goalX = centerX
        goalY = centerY
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF3300)
        d1.position = [goalX, goalY, 0]
        d1.anchor = .center
        tween = HTween(from: [goalX, goalY, 0], to: [goalX, goalY, 0], ease: ease, spring: spring)
    }

    override func draw() {
        g.background(backgroundColor)
        tween.run()
        d1.position = tween.values
        d1.draw(in: g)
        drawMarker(at: [goalX, goalY, 0])
        drawGuides()
    }

    override func touchBegan() {
        goalX = touchLocation.x
        goalY = touchLocation.y
        tween.restart(from: d1.position, to: [goalX, goalY, 0])
    }
}
