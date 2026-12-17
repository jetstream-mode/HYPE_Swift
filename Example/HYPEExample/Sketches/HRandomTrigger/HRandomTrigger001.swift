import HYPE_Swift

/// A square that jumps once in a while.
final class HRandomTrigger001: ExampleSketch {
    private let d1 = HRect(size: Float(70 + (Int.random(in: 0..<3) * 70)), cornerRadius: 11)
    private let trigger = HRandomTrigger(chance: 1 / 15)

    override func setup() {
        d1.stroke = HStroke(HColor(hex: 0x999999), width: 2)
        d1.fill = HColor(hex: 0x202020)
        d1.position = [centerX, centerY, 0]
        d1.anchor = .center
    }

    override func draw() {
        g.background(backgroundColor)
        trigger.run()
        if trigger.hasFired {
            d1.position = [Float.random(in: 70..<(width - 70)), Float.random(in: 70..<(height - 70)), 0]
            d1.resize(to: Float(70 + (Int.random(in: 0..<3) * 70)))
            d1.anchor = .center
            d1.rotation.z = Float.random(in: 0..<360)
        }
        d1.draw(in: g)
        drawGuides()
    }
}
