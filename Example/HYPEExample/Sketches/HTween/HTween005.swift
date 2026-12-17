import HYPE_Swift

/// To the first point, then around.
final class HTween005: ExampleSketch {
    private let d1 = HRect(size: 100, cornerRadius: 10)
    private lazy var t1 = HTween(from: [centerX, centerY, 0], to: v1, ease: 0.005, spring: 0.95)
    private let posOffset: Float = 225
    private lazy var v1 = HVector(posOffset, posOffset, 0)
    private lazy var v2 = HVector(width - posOffset, posOffset, 0)
    private lazy var v3 = HVector(width - posOffset, height - posOffset, 0)
    private lazy var v4 = HVector(posOffset, height - posOffset, 0)
    private lazy var t2 = HTween(through: [v1, v2, v3, v4], ease: 0.07, spring: 0.7)

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF3300)
        d1.position = v1
        d1.anchor = .center
    }

    override func draw() {
        g.background(backgroundColor)
        if !t1.isDone {
            t1.run()
            d1.position = t1.values
        } else {
            t2.run()
            d1.position = t2.values
        }
        d1.draw(in: g)
        drawMarks()
    }

    private func drawMarks() {
        drawMarker(at: [centerX, centerY, 0])
        drawMarker(at: v1)
        drawMarker(at: v2)
        drawMarker(at: v3)
        drawMarker(at: v4)
        drawGuides()
    }
}
