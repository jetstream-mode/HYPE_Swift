/// Points on a grid, row by row and, with ``rows`` set, layer by layer.
public struct HGridLayout: HIndexedLayout, Sendable {
    /// The number of columns. Anything below 1 counts as 1.
    public var columns: Int
    /// The number of rows in a layer. With `nil` the grid is flat and keeps
    /// adding rows; otherwise every `columns * rows` points start a new layer,
    /// `spacing.z` further along the z axis.
    public var rows: Int?
    /// The first point.
    public var start: HVector
    /// The distance between points.
    public var spacing: HVector
    public var currentIndex = 0

    public init(
        columns: Int = 16,
        rows: Int? = nil,
        start: HVector = .zero,
        spacing: HVector = HVector(repeating: 16)
    ) {
        self.columns = columns
        self.rows = rows
        self.start = start
        self.spacing = spacing
    }

    public func point(at index: Int) -> HVector {
        let columns = Swift.max(columns, 1)
        let column = index % columns
        var row = index / columns
        var layer = 0
        if let rows, rows > 0 {
            layer = row / rows
            row %= rows
        }
        return HVector(Float(column), Float(row), Float(layer)) * spacing + start
    }
}
