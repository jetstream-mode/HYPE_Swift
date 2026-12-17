/// The spot on a drawable that sits at its `position`, and that it rotates around.
///
/// Each value is a fraction of the drawable's size: 0 is left, top or back,
/// 1 is right, bottom or front. Flat drawables ignore `w`.
public struct HAnchor: Hashable, Sendable {
    public var u: Float
    public var v: Float
    public var w: Float

    public init(u: Float, v: Float, w: Float = 0.5) {
        self.u = u
        self.v = v
        self.w = w
    }

    public static let topLeft = HAnchor(u: 0, v: 0)
    public static let top = HAnchor(u: 0.5, v: 0)
    public static let topRight = HAnchor(u: 1, v: 0)
    public static let left = HAnchor(u: 0, v: 0.5)
    public static let center = HAnchor(u: 0.5, v: 0.5)
    public static let right = HAnchor(u: 1, v: 0.5)
    public static let bottomLeft = HAnchor(u: 0, v: 1)
    public static let bottom = HAnchor(u: 0.5, v: 1)
    public static let bottomRight = HAnchor(u: 1, v: 1)
}
