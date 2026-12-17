import HYPE_Swift

/// A grid that fades in around your finger: drag.
final class HProximity002: ExampleSketch {
    private let gridCols = 24
    private let gridRows = 24
    private let gridSpacingX: Float = 36
    private let gridSpacingY: Float = 36
    private lazy var gridStartX: Float = -(gridSpacingX * Float(gridCols - 1)) / 2
    private lazy var gridStartY: Float = -(gridSpacingY * Float(gridRows - 1)) / 2
    private lazy var gridMax = gridCols * gridRows
    private var rects: [HRect] = []
    private var proximities: [HProximity] = []
    private lazy var layout = HGridLayout(
        columns: gridCols, start: [gridStartX, gridStartY, 0], spacing: [gridSpacingX, gridSpacingY, 0]
    )

    override func setup() {
        for i in 0..<gridMax {
            let point = layout.point(at: i)
            let rect = HRect(size: 35, cornerRadius: 6)
            rect.stroke = nil
            rect.fill = HColor(hex: 0xECECEC)
            rect.anchor = .center
            rect.position = [centerX - point.x, centerY - point.y, 0]
            let proximity = HProximity(radius: 140)
            rects.append(rect)
            proximities.append(proximity)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<gridMax {
            proximities[i].run(from: rects[i].position, to: touchLocation)
            rects[i].alpha = proximities[i].value
            rects[i].draw(in: g)
        }
        drawGuides()
    }
}
