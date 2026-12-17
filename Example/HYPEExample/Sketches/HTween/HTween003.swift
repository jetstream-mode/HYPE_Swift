import HYPE_Swift

/// Place, size, alpha and rotation.
final class HTween003: ExampleSketch {
    private let d1 = HRect(size: 100, cornerRadius: 10)
    private let d2 = HRect(size: 0, cornerRadius: 10)
    private let d3 = HRect(size: 0, cornerRadius: 10)
    private let startY: Float = 200
    private lazy var endY: Float = height - startY
    private lazy var t1a = HTween(from: d1.position, to: [d1.position.x, endY, 0], ease: 0.005, spring: 0.95)
    private lazy var t2a = HTween(from: d2.position, to: [d2.position.x, endY, 0], ease: 0.005, spring: 0.95)
    private let t2b = HTween(from: 0, to: 100, ease: 0.005, spring: 0.95)
    private lazy var t3a = HTween(from: d3.position, to: [d3.position.x, endY, 0], ease: 0.005, spring: 0.95)
    private let t3b = HTween(from: 0, to: 100, ease: 0.005, spring: 0.95)
    private let t3c = HTween(from: 0, to: 255, ease: 0.005, spring: 0.95)
    private let t3d = HTween(from: -45, to: 400, ease: 0.005, spring: 0.95)
    private lazy var canvas = HCanvas(width: width, height: height)

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.clearsDepth = true
        d1.stroke = HStroke(HColor(hex: 0x000000, alpha: 100 / 255))
        d1.fill = HColor(hex: 0xFF9900)
        d1.position = [centerX / 2, startY, 0]
        d1.anchor = .center
        d1.rotation.z = 45
        d2.stroke = HStroke(HColor(hex: 0x000000, alpha: 100 / 255))
        d2.fill = HColor(hex: 0xFF6600)
        d2.position = [centerX, startY, 0]
        d2.anchor = .center
        d2.rotation.z = 45
        d3.stroke = HStroke(HColor(hex: 0x000000, alpha: 100 / 255))
        d3.fill = HColor(hex: 0xFF3300)
        d3.position = [centerX + (centerX / 2), startY, 0]
        d3.anchor = .center
        d3.rotation.z = 45
        canvas.add(d1)
        canvas.add(d2)
        canvas.add(d3)
    }

    override func draw() {
        g.background(backgroundColor)
        if !t1a.isDone {
            t1a.run()
        }
        d1.position.y = t1a.values.y
        if !t2a.isDone {
            t2a.run()
        }
        if !t2b.isDone {
            t2b.run()
        }
        d2.position.y = t2a.values.y
        d2.resize(to: t2b.value)
        if !t3a.isDone {
            t3a.run()
        }
        if !t3b.isDone {
            t3b.run()
        }
        if !t3c.isDone {
            t3c.run()
        }
        if !t3d.isDone {
            t3d.run()
        }
        d3.position.y = t3a.values.y
        d3.resize(to: t3b.value)
        d3.alpha = t3c.value / 255
        d3.rotation.z = t3d.value
        canvas.draw(in: g)
        drawGuides()
    }
}
