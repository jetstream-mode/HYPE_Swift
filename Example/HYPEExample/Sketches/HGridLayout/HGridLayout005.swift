import HYPE_Swift

/// A wave of sizes.
final class HGridLayout005: ExampleSketch {
    private let gridCols = 20
    private let gridRows = 20
    private let gridSpacingX: Float = 40
    private let gridSpacingY: Float = 40
    private lazy var gridStartX: Float = -(gridSpacingX * Float(gridCols - 1)) / 2
    private lazy var gridStartY: Float = -(gridSpacingY * Float(gridRows - 1)) / 2
    private lazy var gridMax = gridCols * gridRows
    private var rects: [HRect] = []
    private lazy var layout = HGridLayout(
        columns: gridCols, start: [gridStartX, gridStartY, 0], spacing: [gridSpacingX, gridSpacingY, 0]
    )
    private var colors = HColorPool()
    private var oscSs: [HOscillator] = []

    override func setup() {
        colors.add(.white, count: 9)
        colors.add(HColor(hex: 0xECECEC), count: 9)
        colors.add(HColor(hex: 0xCCCCCC), count: 9)
        colors.add(HColor(hex: 0x333333), count: 3)
        colors.add(HColor(hex: 0x0095A8), count: 2)
        colors.add(HColor(hex: 0x00616F), count: 2)
        colors.add(HColor(hex: 0xFF3300))
        colors.add(HColor(hex: 0xFF6600))
        for i in 0..<gridMax {
            let point = layout.point(at: i)
            let rect = HRect(size: 10, cornerRadius: 4)
            rect.stroke = nil
            rect.fill = colors.randomColor()
            rect.anchor = .center
            rect.rotation.z = 45
            rect.position = [centerX - point.x, centerY - point.y, 0]
            let oscS = HOscillator(from: 10, to: 60, speed: 0.5, frequency: 5, step: Float(i) * 0.2)
            rects.append(rect)
            oscSs.append(oscS)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<gridMax {
            oscSs[i].run()
            rects[i].resize(to: oscSs[i].value)
            rects[i].draw(in: g)
        }
        drawGuides()
    }
}
