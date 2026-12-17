/// Picks colors for drawables.
public protocol HColorist {
    /// What ``apply(to:)`` colors.
    var parts: HColorParts { get set }

    /// The color for something at a place that now has the color `base`, or `nil` to leave it as it is.
    func color(at point: HVector, base: HColor) -> HColor?
}

/// What a colorist colors.
public struct HColorParts: OptionSet, Sendable {
    public let rawValue: Int

    public init(rawValue: Int) {
        self.rawValue = rawValue
    }

    public static let fill = HColorParts(rawValue: 1)
    public static let stroke = HColorParts(rawValue: 2)
    public static let all: HColorParts = [.fill, .stroke]
}

extension HColorist {
    /// Colors the fill and stroke of a drawable, as set in ``parts``.
    public func apply(to drawable: HDrawable) {
        if parts.contains(.fill), let color = color(at: drawable.position, base: drawable.fill ?? .white) {
            drawable.fill = color
        }
        if parts.contains(.stroke), let color = color(at: drawable.position, base: drawable.stroke?.color ?? .black) {
            drawable.stroke = HStroke(color, width: drawable.stroke?.width ?? 1)
        }
    }
}
