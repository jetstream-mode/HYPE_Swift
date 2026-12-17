import HYPE_Swift

/// It chases a goal that jumps around.
final class HFollow007: ExampleSketch {
    private let d1 = HRect(size: 140, cornerRadius: 56)
    private lazy var follow = HFollow(
        position: [centerX, centerY, 0], ease: 0.01, spring: 0.95, goal: HVector(140, 140, 0)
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
        follow.run()
        d1.position = follow.position
        if frameCount % 20 == 0 {
            follow.goal = HVector(
                Float.random(in: 0..<width), Float.random(in: 0..<height), Float(Int.random(in: -700..<280))
            )
        }
        canvas.draw(in: g)
        drawGuides()
    }
}
