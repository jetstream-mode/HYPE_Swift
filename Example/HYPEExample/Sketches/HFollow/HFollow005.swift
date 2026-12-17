import HYPE_Swift

/// A trail in the colors of a photo: drag.
final class HFollow005: ExampleSketch {
    private let d1 = HRect(size: 140, cornerRadius: 56)
    private lazy var follow = HFollow(position: [centerX, centerY, 0], ease: 0.05, spring: 0.95)
    private lazy var colors = HPixelColorist(
        bitmap("sintra.jpg"), width: Int(width), height: Int(height), parts: .fill
    )
    private lazy var canvas = HCanvas(width: width, height: height)

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.clearsDepth = true
        d1.stroke = HStroke(HColor(gray: 0, alpha: 150 / 255), width: 2)
        d1.position = [centerX, centerY, 0]
        d1.anchor = .center
        d1.rotation.z = 45
        canvas.add(d1)
    }

    override func draw() {
        g.background(backgroundColor)
        if hasBeenTouched { follow.goal = touchLocation }
        follow.run()
        d1.position = follow.position
        colors.apply(to: d1)
        canvas.draw(in: g)
        drawGuides()
    }
}
