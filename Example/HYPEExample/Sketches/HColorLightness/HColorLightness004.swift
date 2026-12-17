import HYPE_Swift

/// A swarm that paints a skull: drag.
final class HColorLightness004: ExampleSketch {
    private let numAssets = 42
    private var rects: [HRect] = []
    private let swarm = HSwarm(speed: 7, turnEase: 0.2, twitch: 50)
    private lazy var lightness = HColorLightness(img, from: 0.5, to: 1.5, measure: .brightness)
    private lazy var colors = HPixelColorist(img, parts: .fill)
    private lazy var img = bitmap("HColorLightness_skull.png").resized(width: Int(width), height: Int(height))
    private lazy var canvas = HCanvas(width: width, height: height)

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.clearsDepth = true
        for _ in 0..<numAssets {
            let rect = HRect(width: 42, height: 14, cornerRadius: 14)
            rect.stroke = HStroke(HColor(gray: 0, alpha: 127 / 255))
            rect.position = [centerX, centerY, 0]
            rect.anchor = .center
            swarm.addTarget(rect)
            canvas.add(rect)
            rects.append(rect)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        swarm.goals = [touchLocation]
        swarm.run()
        for i in 0..<numAssets {
            colors.apply(to: rects[i])
            lightness.run(at: rects[i].position)
            rects[i].resize(width: 42, height: 14)
            rects[i].scale(by: lightness.value)
            rects[i].anchor = .center
        }
        canvas.draw(in: g)
        drawGuides()
    }
}
