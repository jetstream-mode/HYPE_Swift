import HYPE_Swift

/// From darker to lighter.
final class HColorTransform001: ExampleSketch {
    private let gridCols = 60
    private let gridRows = 11
    private lazy var numAssets = gridCols * gridRows
    private var rects: [HRect] = []
    private lazy var layout = HGridLayout(columns: gridCols, start: [30, 72, 0], spacing: [14, 70, 0])
    private lazy var img = bitmap("sintra.jpg").resized(width: Int(width), height: Int(height))
    private lazy var colors = HPixelColorist(img, parts: .fill)
    private var transforms: [HColorTransform] = []
    private let rowPerc: [Float] = [0.1, 0.3, 0.5, 0.7, 0.9, 1, 1.1, 1.3, 1.5, 1.7, 1.9]

    override func setup() {
        for r in 0..<gridRows {
            var transform = HColorTransform()
            transform.parts = .fill
            transform.factors.x = rowPerc[r]
            transform.factors.y = rowPerc[r]
            transform.factors.z = rowPerc[r]
            transforms.append(transform)
        }
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let rect = HRect(width: 14, height: 56)
            rect.stroke = nil
            rect.position = point
            colors.apply(to: rect)
            let row = i / gridCols
            transforms[row].apply(to: rect)
            rects.append(rect)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.image(img, x: 0, y: 0)
        rects.forEach { $0.draw(in: g) }
        g.line(
            from: [0, 415, 0], to: [width, 415, 0], stroke: HStroke(HColor(hex: 0x000000, alpha: 200 / 255), width: 3)
        )
        g.line(
            from: [0, 485, 0], to: [width, 485, 0], stroke: HStroke(HColor(hex: 0x000000, alpha: 200 / 255), width: 3)
        )
    }
}
