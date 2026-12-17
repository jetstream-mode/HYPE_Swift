import HYPE_Swift

/// Squares that swell around your finger: drag.
final class HProximity004: ExampleSketch {
    private let gridCols = 24
    private let gridRows = 24
    private let gridSpacingX: Float = 36
    private lazy var gridSpacingY: Float = gridSpacingX
    private lazy var gridStartX: Float = -(gridSpacingX * Float(gridCols - 1)) / 2
    private lazy var gridStartY: Float = -(gridSpacingY * Float(gridRows - 1)) / 2
    private lazy var gridMax = gridCols * gridRows
    private var rects: [HRect] = []
    private var proximities: [HProximity] = []
    private lazy var layout = HGridLayout(
        columns: gridCols, start: [gridStartX, gridStartY, 0], spacing: [gridSpacingX, gridSpacingY, 0]
    )
    private lazy var colors = HColorField(width: width, height: height, spots: [
        HColorField.Spot(x: 0, y: height / 2, color: HColor(hex: 0xFF0066), radius: 0.5),
        HColorField.Spot(x: width, y: height / 2, color: HColor(hex: 0x3300FF), radius: 0.5)
    ], parts: .fill)

    override func setup() {
        for i in 0..<gridMax {
            let point = layout.point(at: i)
            let rect = HRect(size: 35)
            rect.stroke = nil
            rect.fill = .black
            rect.anchor = .center
            rect.position = [centerX - point.x, centerY - point.y, 0]
            colors.apply(to: rect)
            let proximity = HProximity(minimum: 7, maximum: 70, radius: 140, spring: 0.99, ease: 0.1)
            rects.append(rect)
            proximities.append(proximity)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<gridMax {
            proximities[i].run(from: rects[i].position, to: touchLocation)
            rects[i].resize(to: proximities[i].value)
            rects[i].anchor = .center
            rects[i].draw(in: g)
        }
        drawGuides()
    }
}
