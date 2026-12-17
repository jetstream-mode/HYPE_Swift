import HYPE_Swift

/// It leaves a trail in 3D.
final class HFollow008: ExampleSketch {
    private let d1 = HRect(size: 100, cornerRadius: 40)
    private lazy var follow = HFollow(position: [centerX, centerY, 0], ease: 0.01, spring: 0.95, goal: [140, 140, 0])
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)
    private lazy var canvas = HCanvas(width: width, height: height)

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.fade = 2 / 255
        canvas.clearsDepth = true
        d1.stroke = HStroke(HColor(gray: 0, alpha: 55 / 255), width: 5)
        d1.anchor = .center
        d1.rotation.z = 45
        canvas.add(d1)
    }

    override func draw() {
        g.background(backgroundColor)
        follow.run()
        d1.position = follow.position
        d1.fill = colors.randomColor()
        canvas.draw(in: g)
        if frameCount % 20 == 0 {
            follow.goal = [.random(in: 0..<width), .random(in: 0..<height), .random(in: -700..<280)]
        }
        drawGuides()
        drawGoal()
    }

    private func drawGoal() {
        guard let goal = follow.goal else { return }
        g.depthMode = .drawingOrder
        g.ellipse(
            center: goal, width: 10, height: 10, fill: HColor(hex: 0x80C41C),
            stroke: HStroke(HColor(hex: 0x237D26), width: 3)
        )
        g.depthMode = .nearest
    }
}
