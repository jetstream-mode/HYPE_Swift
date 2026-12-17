import HYPE_Swift

/// Three easings.
final class HTween002: ExampleSketch {
    private let d1 = HRect(size: 100, cornerRadius: 10)
    private let d2 = HRect(size: 100, cornerRadius: 10)
    private let d3 = HRect(size: 100, cornerRadius: 10)
    private let startY: Float = 200
    private lazy var endY: Float = height - startY
    private lazy var t1 = HTween(from: d1.position, to: [d1.position.x, endY, 0], ease: 0.003, spring: 0.95)
    private lazy var t2 = HTween(from: d2.position, to: [d2.position.x, endY, 0], ease: 0.004, spring: 0.95)
    private lazy var t3 = HTween(from: d3.position, to: [d3.position.x, endY, 0], ease: 0.005, spring: 0.95)

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF9900)
        d1.position = [centerX / 2, startY, 0]
        d1.anchor = .center
        d2.stroke = nil
        d2.fill = HColor(hex: 0xFF6600)
        d2.position = [centerX, startY, 0]
        d2.anchor = .center
        d3.stroke = nil
        d3.fill = HColor(hex: 0xFF3300)
        d3.position = [centerX + (centerX / 2), startY, 0]
        d3.anchor = .center
    }

    override func draw() {
        g.background(backgroundColor)
        if !t1.isDone {
            t1.run()
        }
        if !t2.isDone {
            t2.run()
        }
        if !t3.isDone {
            t3.run()
        }
        d1.position.y = t1.values.y
        d1.draw(in: g)
        d2.position.y = t2.values.y
        d2.draw(in: g)
        d3.position.y = t3.values.y
        d3.draw(in: g)
        drawGuides()
    }
}
