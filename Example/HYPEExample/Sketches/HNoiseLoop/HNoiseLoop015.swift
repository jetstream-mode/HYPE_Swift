import HYPE_Swift

/// A landscape of lines.
final class HNoiseLoop015: ExampleSketch {
    private let gridCols = 81
    private let gridRows = 44
    private let gridSpacing: Float = 40
    private lazy var gridStartX: Float = -(gridSpacing * Float(gridCols - 1)) / 2
    private let gridStartY: Float = -1280
    private lazy var numAssets = gridCols * gridRows
    private lazy var layout = HGridLayout(
        columns: gridCols, start: [gridStartX, gridStartY, 0], spacing: [gridSpacing, gridSpacing, 0]
    )
    private var positions: [HVector] = []
    private lazy var dHeight: [Float] = Array(repeating: 0, count: numAssets)
    private var noiseLoops: [HNoiseLoop] = []
    private let terrainRows = 2000
    private let terrainHeight: Float = 600
    private let terrainScale: Float = 0.1
    private let tilt: Float = 62
    private let speed: Float = 0.05
    private var scroll: Float = 0

    override func setup() {
        for i in 0..<numAssets {
            positions.append(layout.point(at: i))
        }
        for c in 0..<gridCols {
            let noiseLoop = HNoiseLoop(from: 0, to: terrainHeight, loopLength: Float(terrainRows) / 60)
            noiseLoop.detail = SIMD2(repeating: terrainScale)
            noiseLoop.radius = Float(terrainRows) / (2 * .pi) + Float(c)
            noiseLoops.append(noiseLoop)
        }
        fillTerrain()
    }

    override func draw() {
        g.background(backgroundColor)
        scroll += speed
        if scroll >= 1 {
            scroll -= 1
            addRow()
        }
        g.push()
        g.translate(x: centerX, y: centerY + 300)
        g.rotateX(degrees: tilt)
        let slide: Float = scroll * gridSpacing
        for r in 0..<(gridRows - 1) {
            var points: [HVector] = []
            for c in 0..<gridCols {
                let i = (r * gridCols) + c
                let j = i + gridCols
                points.append([positions[i].x, positions[i].y + slide, dHeight[i]])
                points.append([positions[j].x, positions[j].y + slide, dHeight[j]])
            }
            g.triangleStrip(points, fill: HColor(hex: 0x242424))
        }
        for r in 0..<gridRows {
            var points: [HVector] = []
            for c in 0..<gridCols {
                let i = (r * gridCols) + c
                points.append([positions[i].x, positions[i].y + slide, dHeight[i]])
            }
            g.polyline(points, stroke: HStroke(HColor(hex: 0xFFFFFF, alpha: rowFade(row: r))))
        }
        g.pop()
    }

    private func rowFade(row: Int) -> Float {
        return min(max((Float(row) + scroll) / 6, 0), 1)
    }

    private func addRow() {
        for i in stride(from: numAssets - 1, through: gridCols, by: -1) {
            dHeight[i] = dHeight[i - gridCols]
        }
        for c in 0..<gridCols {
            noiseLoops[c].run()
            dHeight[c] = noiseLoops[c].value
        }
    }

    private func fillTerrain() {
        for _ in 0..<gridRows {
            addRow()
        }
    }

    override func touchBegan() {
        let noise = HNoise()
        noiseLoops.forEach { $0.noise = noise }
        fillTerrain()
    }
}
