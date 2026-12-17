import HYPE_Swift

/// Children that follow their parent's size: drag.
final class Basics003: ExampleSketch {
    private let d1 = HRect(cornerRadius: 5)
    private let d2 = HRect(cornerRadius: 5)
    private let group = HGroup()

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF3300)
        d2.stroke = nil
        d2.fill = HColor(hex: 0xFF6600)
        d2.position.x = width / 3
        d2.transformsChildren = true
        group.position.x = width * 2 / 3
        for parent in [d1, d2, group] {
            for corner in [HAnchor.topLeft, .topRight, .center, .bottomRight, .bottomLeft] {
                let dot = parent.add(HEllipse(radius: 5))
                dot.stroke = nil
                dot.fill = HColor(hex: 0x0095A8)
                dot.anchor = corner
                dot.place(at: corner)
            }
        }
    }

    override func draw() {
        g.background(backgroundColor)
        if hasBeenTouched {
            for shape in [d1, d2, group] {
                shape.resize(width: max(10, touchLocation.x / 3), height: max(10, touchLocation.y))
            }
        }
        for shape in [d1, d2, group] { shape.draw(in: g) }
        drawLabel("transformsChildren = false", x: width / 6)
        drawLabel("transformsChildren = true", x: centerX)
        drawLabel("HGroup default", x: width * 5 / 6)
        drawGuides()
    }

    private func drawLabel(_ text: String, x: Float) {
        g.text(text, x: x, y: height - 56, size: 18, isCentered: true, fill: HColor(hex: 0xCCCCCC))
    }
}
