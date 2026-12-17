import HYPE_Swift

/// From less to more color.
final class HColorTransform002: ExampleSketch {
    private let gridCols = 60
    private let gridRows = 11
    private lazy var numAssets = gridCols * gridRows
    private var rects: [HRect] = []
    private lazy var layout = HGridLayout(columns: gridCols, start: [30, 72, 0], spacing: [14, 70, 0])
    private lazy var img = bitmap("sintra.jpg").resized(width: Int(width), height: Int(height))
    private lazy var colors = HPixelColorist(img, parts: .fill)
    private var transforms: [HColorTransform] = []
    private let rowOffset: [Int] = [-125, -100, -75, -50, -25, 0, 25, 50, 75, 100, 125]

    override func setup() {
        for r in 0..<gridRows {
            var transform = HColorTransform()
            transform.parts = .fill
            transform.offsets.x = Float(rowOffset[r]) / 255
            transform.offsets.y = Float(rowOffset[r]) / 255
            transform.offsets.z = Float(rowOffset[r]) / 255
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
