import HYPE_Swift

/// Nine stacks of random stars.
final class HOscillator011: ExampleSketch {
    private let numGroups = 9
    private let numStars = 9
    private lazy var numAssets = numGroups * numStars
    private var paths: [HPath] = []
    private var oscRs: [HOscillator] = []
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)
    private var starScale: Float = 280
    private let starOffset: Float = 28

    override func setup() {
        for i in 0..<numGroups {
            let ranEdges = Int.random(in: 5...10)
            let ranDepth = Float.random(in: 0.2..<0.6)
            let row = i / 3
            let col = i % 3
            for j in 0..<numStars {
                let path = HPath.star(points: ranEdges, depth: ranDepth)
                path.resize(to: starScale)
                path.stroke = nil
                path.fill = colors.randomColor()
                path.anchor = .center
                path.position = [Float((col * 280) + 170), Float((row * 280) + 170), 0]
                let oscR = HOscillator(from: -20, to: 20, speed: 0.4, frequency: 8, step: Float(j))
                starScale -= starOffset
                paths.append(path)
                oscRs.append(oscR)
            }
            starScale = 280
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<numAssets {
            oscRs[i].run()
            paths[i].rotation.z = oscRs[i].value
            paths[i].draw(in: g)
        }
        drawGuides()
    }
}
