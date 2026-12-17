import HYPE_Swift

/// A photo in squares.
final class HPixelColorist001: ExampleSketch {
    private let cellSize: Float = 35
    private let gridCols = 24
    private lazy var numAssets = gridCols * gridCols
    private var rects: [HRect] = []
    private lazy var layout = HGridLayout(
        columns: gridCols, start: [36, 36, 0], spacing: [cellSize + 1, cellSize + 1, 0]
    )
    private lazy var colors = HPixelColorist(
        bitmap("sintra.jpg"), width: Int(width), height: Int(height), parts: .fill
    )

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let rect = HRect(size: cellSize, cornerRadius: 6)
            rect.stroke = nil
            rect.anchor = .center
            rect.position = point
            colors.apply(to: rect)
            rects.append(rect)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        rects.forEach { $0.draw(in: g) }
        drawGuides()
    }
}
