import HYPE_Swift

/// Nine stacks of stars.
final class HOscillator010: ExampleSketch {
    private let numGroups = 9
    private let numStars = 5
    private lazy var numAssets = numGroups * numStars
    private var paths: [HPath] = []
    private var oscRs: [HOscillator] = []
    private let palette: [HColor] = [
        HColor(hex: 0x333333), HColor(hex: 0x666666), HColor(hex: 0x999999), HColor(hex: 0xCCCCCC),
        HColor(hex: 0xF7F7F7)
    ]
    private var starScale: Float = 280
    private let starOffset: Float = 56

    override func setup() {
        for i in 0..<numGroups {
            let row = i / 3
            let col = i % 3
            for j in 0..<numStars {
                let ranEdges = Int.random(in: 5..<10)
                let ranDepth = Float.random(in: 0.25..<0.75)
                let path = HPath.star(points: ranEdges, depth: ranDepth)
                path.resize(to: starScale)
                path.stroke = nil
                path.fill = palette[j]
                path.anchor = .center
                path.position = [Float((col * 280) + 170), Float((row * 280) + 170), 0]
                let oscR = HOscillator(from: -20, to: 20, speed: 0.2, frequency: 8, step: Float(j))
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
