import HYPE_Swift

/// Two bars that react to each other.
final class HProximity006: ExampleSketch {
    private let d1 = HRect(size: 7)
    private let d2 = HRect(width: 7, height: 14, cornerRadius: 6)
    private lazy var canvas = HCanvas(width: width, height: height)
    private let proximity = HProximity(minimum: 14, maximum: 280, radius: 350, spring: 0.99, ease: 0.7)
    private let oscX1 = HOscillator(from: 0, to: 900, speed: 4, frequency: 0.7, step: 180)
    private let oscX2 = HOscillator(from: 56, to: 840, speed: 5, frequency: 0.5, step: -180)

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.fade = 5 / 255
        d1.stroke = nil
        d1.fill = HColor(hex: 0x00FF00)
        d1.position = [centerX, centerY, 0]
        d1.rotation.z += 45
        d1.anchor = .center
        canvas.add(d1)
        d2.stroke = nil
        d2.fill = HColor(hex: 0xFF3300)
        d2.position.x = 56
        d2.position.y = centerY
        d2.anchor = .center
        canvas.add(d2)
    }

    override func draw() {
        g.background(backgroundColor)
        oscX1.run()
        d1.position.x = oscX1.value
        oscX2.run()
        d2.position.x = oscX2.value
        proximity.run(from: d2.position, to: d1.position)
        d2.height = proximity.value
        canvas.draw(in: g)
        g.ellipse(
            center: [centerX, centerY, 0], width: 700, height: 700, fill: nil, stroke: HStroke(HColor(hex: 0x4D4D4D))
        )
        drawGuides()
    }
}
