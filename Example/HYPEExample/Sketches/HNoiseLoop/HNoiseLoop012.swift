import HYPE_Swift

/// A valley: touch for another.
final class HNoiseLoop012: ExampleSketch {
    private let gridCols = 81
    private let gridRows = 44
    private let gridSpacing: Float = 40
    private lazy var gridStartX: Float = -(gridSpacing * Float(gridCols - 1)) / 2
    private let gridStartY: Float = -1280
    private lazy var numAssets = gridCols * gridRows
    private lazy var layout = HGridLayout(
        columns: gridCols, start: [gridStartX, gridStartY, 0], spacing: [gridSpacing, gridSpacing, 0]
    )
    private var ellipses: [HEllipse] = []
    private var positions: [HVector] = []
    private lazy var dHeight: [Float] = Array(repeating: 0, count: numAssets)
    private var noiseLoops: [HNoiseLoop] = []
    private let terrainRows = 300
    private let terrainHeight: Float = 420
    private let valleyFlat = 3
    private let valleyRamp = 8
    private let tilt: Float = 68
    private let speed: Float = 0.05
    private var scroll: Float = 0

    override func setup() {
        for i in 0..<numAssets {
            positions.append(layout.point(at: i))
            let ellipse = HEllipse(radius: 2)
            ellipse.stroke = nil
            ellipse.fill = HColor(hex: 0xCCE70B)
            ellipse.anchor = .center
            ellipse.rotation.x = -tilt
            ellipses.append(ellipse)
        }
        for c in 0..<gridCols {
            let noiseLoop = HNoiseLoop(from: 0, to: terrainHeight, loopLength: Float(terrainRows) / 60)
            noiseLoop.detail = SIMD2(repeating: 0.06)
            noiseLoop.contrast = 80.0 / 255
            noiseLoop.offset.x = 100 + (Float(c) * 0.125)
            noiseLoop.offset.y = 100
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
        g.translate(x: centerX, y: centerY + 150)
        g.rotateX(degrees: tilt)
        let slide: Float = scroll * gridSpacing
        for r in 0..<gridRows {
            for c in 0..<gridCols {
                let i = (r * gridCols) + c
                if c < gridCols - 1 {
                    g.line(
                        from: [positions[i].x, positions[i].y + slide, dHeight[i]],
                        to: [positions[i + 1].x, positions[i + 1].y + slide, dHeight[i + 1]],
                        stroke: HStroke(HColor(hex: 0x0095A8, alpha: rowFade(row: r)))
                    )
                }
                if r < gridRows - 1 {
                    g.line(
                        from: [positions[i].x, positions[i].y + slide, dHeight[i]],
                        to: [positions[i + gridCols].x, positions[i + gridCols].y + slide, dHeight[i + gridCols]],
                        stroke: HStroke(HColor(hex: 0x0095A8, alpha: rowFade(row: r)))
                    )
                }
            }
        }
        for i in 0..<numAssets {
            ellipses[i].alpha = rowFade(row: i / gridCols)
            ellipses[i].position = [positions[i].x, positions[i].y + slide, dHeight[i]]
            ellipses[i].draw(in: g)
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
            let dist = abs(Float(c) - Float(gridCols - 1) / 2)
            var side = min(max((dist - Float(valleyFlat)) / Float(valleyRamp), 0), 1)
            side = side * side * (3 - (2 * side))
            dHeight[c] = noiseLoops[c].value * side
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
