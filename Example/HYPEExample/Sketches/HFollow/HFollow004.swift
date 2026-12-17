import HYPE_Swift

/// A colorful trail: drag.
final class HFollow004: ExampleSketch {
    private let d1 = HRect(size: 140, cornerRadius: 56)
    private lazy var follow = HFollow(position: [centerX, centerY, 0], ease: 0.05, spring: 0.95)
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)
    private lazy var canvas = HCanvas(width: width, height: height)

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.clearsDepth = true
        d1.stroke = HStroke(.black, width: 2)
        d1.fill = HColor(hex: 0x111111)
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
        d1.stroke = HStroke(colors.randomColor(), width: 2)
        canvas.draw(in: g)
        drawGuides()
    }
}
