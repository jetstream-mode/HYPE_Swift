/// The outline of a drawable, or the look of a line.
public struct HStroke: Hashable, Sendable {
    public var color: HColor
    /// The thickness in stage units. It does not shrink with distance.
    public var width: Float

    public init(_ color: HColor = .black, width: Float = 1) {
        self.color = color
        self.width = width
    }
}
