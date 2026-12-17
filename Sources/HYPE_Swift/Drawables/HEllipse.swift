import Foundation

/// A circle, an ellipse, or a piece of one.
public final class HEllipse: HDrawable {
    /// How the ends of an arc are connected.
    public enum ArcStyle: Sendable {
        /// Through the center, like a slice of pie.
        case pie
        /// With a straight line.
        case chord
        /// Filled like `.chord`, with an outline that only follows the curve.
        case open
    }

    /// A part of an ellipse, in degrees. 0 is on the right, and angles grow clockwise.
    public struct Arc: Hashable, Sendable {
        public var start: Float
        public var end: Float

        public init(start: Float = 0, end: Float = 0) {
            self.start = start
            self.end = end
        }
    }

    /// The part to draw, or `nil` for all of it. With the same start and end, it is also all of it.
    public var arc: Arc?
    public var arcStyle = ArcStyle.pie

    /// Creates a circle.
    public convenience init(radius: Float) {
        self.init(width: radius * 2, height: radius * 2)
    }

    /// Creates an ellipse, or a circle of 100 wide.
    public override init(width: Float = 100, height: Float = 100) {
        super.init(width: width, height: height)
    }

    public override func copy() -> HEllipse {
        let copy = HEllipse()
        copy.copyProperties(from: self)
        copy.arc = arc
        copy.arcStyle = arcStyle
        return copy
    }

    /// Start and end in radians: the start within a full turn, and the end after it.
    private var angles: (start: Float, end: Float)? {
        guard let arc else { return nil }
        func normalized(_ degrees: Float) -> Float {
            let rest = degrees.truncatingRemainder(dividingBy: 360)
            return (rest < 0 ? rest + 360 : rest) * .pi / 180
        }
        let start = normalized(arc.start)
        var end = normalized(arc.end)
        if start == end { return nil }
        if start > end { end += 2 * .pi }
        return (start, end)
    }

    public override func containsLocal(x: Float, y: Float) -> Bool {
        let (rx, ry) = (width / 2, height / 2)
        guard rx != 0, ry != 0 else { return false }
        let (dx, dy) = ((x - rx) / rx, (y - ry) / ry)
        guard dx * dx + dy * dy <= 1 else { return false }
        guard let (start, end) = angles else { return true }
        if arcStyle == .pie {
            var angle = atan2(dy, dx)
            while angle < start { angle += 2 * .pi }
            return angle <= end
        }
        let (a, b) = (SIMD2(cos(start), sin(start)), SIMD2(cos(end), sin(end)))
        return (b.x - a.x) * (dy - a.y) - (b.y - a.y) * (dx - a.x) <= 0
    }

    public override func drawShape(in g: HGraphics, opacity: Float) {
        let center = HVector((0.5 - anchor.u) * width, (0.5 - anchor.v) * height, 0)
        guard let (start, end) = angles else {
            g.ellipse(center: center, width: width, height: height, fill: fill, stroke: stroke, opacity: opacity)
            return
        }
        let steps = max(Int((end - start) / (2 * .pi) * max(40, max(abs(width), abs(height)) / 2)), 4)
        let half = SIMD2(width, height) / 2
        let curve = (0...steps).map { step in
            let angle = start + (end - start) * Float(step) / Float(steps)
            return SIMD2(center.x, center.y) + SIMD2(cos(angle), sin(angle)) * half
        }
        let shape = HOutline(points: arcStyle == .pie ? [[center.x, center.y]] + curve : curve)
        g.path(shape, fill: fill, stroke: arcStyle == .open ? nil : stroke, opacity: opacity)
        if arcStyle == .open, let stroke {
            g.path(HOutline(points: curve, isClosed: false), fill: nil, stroke: stroke, opacity: opacity)
        }
    }
}
