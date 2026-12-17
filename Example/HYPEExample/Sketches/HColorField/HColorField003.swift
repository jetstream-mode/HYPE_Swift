import HYPE_Swift

/// A pulsing trail: drag.
final class HColorField003: ExampleSketch {
    private let d1 = HRect(size: 140, cornerRadius: 56)
    private lazy var follow = HFollow(position: [centerX, centerY, 0], ease: 0.05, spring: 0.95)
    private let oscS = HOscillator(from: 14, to: 140, frequency: 4)
    private lazy var colors = HColorField(width: width, height: height, spots: [
        HColorField.Spot(x: 0, y: height / 2, color: HColor(hex: 0xFF0066), radius: 0.5),
        HColorField.Spot(x: width, y: height / 2, color: HColor(hex: 0x3300FF), radius: 0.5)
    ], parts: .fill)
    private lazy var canvas = HCanvas(width: width, height: height)

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.clearsDepth = true
        d1.stroke = HStroke(HColor(gray: 0, alpha: 150 / 255), width: 2)
        d1.anchor = .center
        d1.position = [centerX, centerY, 0]
        d1.rotation.z = 45
        canvas.add(d1)
    }

    override func draw() {
        g.background(backgroundColor)
        if hasBeenTouched { follow.goal = touchLocation }
        follow.run()
        d1.position = follow.position
        oscS.run()
        d1.resize(to: oscS.value)
        d1.fill = .black
        colors.apply(to: d1)
        canvas.draw(in: g)
        drawGuides()
    }
}
