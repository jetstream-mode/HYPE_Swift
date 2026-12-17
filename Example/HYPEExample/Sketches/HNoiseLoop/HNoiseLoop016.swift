import HYPE_Swift

/// A landscape under three lights.
final class HNoiseLoop016: ExampleSketch {
    private let gridCols = 150
    private let gridRows = 180
    private let gridSpacing: Float = 20
    private lazy var numAssets = gridCols * gridRows
    private lazy var layout = HGridLayout(
        columns: gridCols, start: [-gridSpacing * Float(gridCols - 1) / 2, -2100, 0],
        spacing: [gridSpacing, gridSpacing, 0]
    )
    private var positions: [HVector] = []
    private lazy var heights: [Float] = Array(repeating: 0, count: numAssets)
    private var noiseLoops: [HNoiseLoop] = []
    private let terrainRows = 2000
    private let terrainHeight: Float = 900
    private let terrainScale: Float = 0.03
    private let speed: Float = 0.1
    private var scroll: Float = 0

    private let numLights = 3
    private var lights: [HEllipse] = []
    private var markers: [HEllipse] = []
    private var swarms: [HSwarm] = []
    private var oscZs: [HOscillator] = []
    private let colors = HColorPool(hex: 0x0095A8, 0x40A629, 0xFF3300)

    override func setup() {
        positions = (0..<numAssets).map { layout.point(at: $0) }
        for c in 0..<gridCols {
            let noiseLoop = HNoiseLoop(from: 0, to: terrainHeight, loopLength: Float(terrainRows) / 60)
            noiseLoop.detail = [terrainScale, terrainScale]
            noiseLoop.offset = [100, 100]
            noiseLoop.radius = Float(terrainRows) / (2 * .pi) + Float(c)
            noiseLoops.append(noiseLoop)
        }
        fillTerrain()
        for i in 0..<numLights {
            let goal: HVector = [-450 + Float(i) * 450, i == 1 ? 0 : -300, 0]
            let light = HEllipse(radius: 5)
            light.position = goal + [.random(in: -100..<100), .random(in: -100..<100), 0]
            lights.append(light)

            let marker = HEllipse(radius: 5)
            marker.stroke = HStroke(.black, width: 2)
            marker.fill = colors[i]
            marker.anchor = .center
            markers.append(marker)

            let swarm = HSwarm(goals: [goal], speed: 5, turnEase: 0.012, twitch: 20)
            swarm.addTarget(light)
            swarms.append(swarm)
            oscZs.append(HOscillator(from: 250, to: 400, speed: 0.05, frequency: 5, step: Float(i * 10)))
        }
    }

    override func draw() {
        g.background(backgroundColor)
        scroll += speed
        if scroll >= 1 {
            scroll -= 1
            addRow()
        }
        g.push()
        g.translate([centerX, centerY + 300, -300])
        g.rotateX(degrees: 45)
        g.ambientLight(HColor(gray: 40 / 255))
        g.setLightFalloff(constant: 0.5, linear: 0, quadratic: 0.000001)
        for i in 0..<numLights {
            swarms[i].run()
            oscZs[i].run()
            lights[i].position.z = oscZs[i].value
            let place = g.stagePosition(of: lights[i].position)
            markers[i].position = [place.x, place.y, 0]
            g.pointLight(colors[i], at: lights[i].position)
        }
        let slide: HVector = [0, scroll * gridSpacing, 0]
        for r in 0..<(gridRows - 1) {
            var points: [HVector] = []
            for c in 0..<gridCols {
                let i = r * gridCols + c
                let j = i + gridCols
                points.append(positions[i] + slide + [0, 0, heights[i]])
                points.append(positions[j] + slide + [0, 0, heights[j]])
            }
            g.triangleStrip(points, fill: HColor(hex: 0xCCCCCC))
        }
        g.pop()
        g.noLights()
        g.depthMode = .drawingOrder
        markers.forEach { $0.draw(in: g) }
    }

    override func touchBegan() {
        let noise = HNoise()
        noiseLoops.forEach { $0.noise = noise }
        fillTerrain()
    }

    private func addRow() {
        heights = heights.dropLast(gridCols)
        heights.insert(contentsOf: noiseLoops.map { loop in
            loop.run()
            return loop.value
        }, at: 0)
    }

    private func fillTerrain() {
        for _ in 0..<gridRows { addRow() }
    }
}
