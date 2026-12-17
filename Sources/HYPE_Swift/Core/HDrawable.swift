import CoreGraphics
import Foundation

/// Something with a place on the stage, for behaviors to move or to follow.
public protocol HLocatable: AnyObject {
    var position: HVector { get set }
}

/// The base class of everything that can be placed on the stage.
///
/// Drawables are classes because behaviors hold on to them and move them.
/// To make your own, subclass and override ``drawShape(in:opacity:)``.
open class HDrawable: HLocatable {
    /// Where the ``anchor`` sits on the stage, or in the parent.
    public var position: HVector = .zero

    public var width: Float {
        didSet { sizeDidChange(from: oldValue, height) }
    }
    public var height: Float {
        didSet { sizeDidChange(from: width, oldValue) }
    }
    public var anchor: HAnchor = .topLeft

    /// Rotation around each axis, in degrees. Applied in the order x, y, z.
    public var rotation: HVector = .zero {
        didSet { if rotatesChildren { children.forEach { $0.rotation = rotation } } }
    }
    /// One more rotation, around an axis of your choice. Applied after ``rotation``.
    public var axisRotation: HAxisRotation? {
        didSet { if rotatesChildren { children.forEach { $0.axisRotation = axisRotation } } }
    }

    /// The fill color, or `nil` for no fill. It tints images and textures.
    public var fill: HColor? = .white {
        didSet { if stylesChildren { children.forEach { $0.fill = fill } } }
    }
    /// The outline, or `nil` for none.
    public var stroke: HStroke? = HStroke() {
        didSet { if stylesChildren { children.forEach { $0.stroke = stroke } } }
    }
    /// Opacity of the whole drawable and its children, from 0 to 1.
    public var alpha: Float = 1
    public var isHidden = false

    public init(width: Float = 100, height: Float = 100) {
        self.width = width
        self.height = height
    }

    // MARK: Size

    /// Keeps the shape's proportions: when the width changes, the height follows, and the other way around.
    public var isProportional = false

    private var isResizing = false

    private func sizeDidChange(from oldWidth: Float, _ oldHeight: Float) {
        guard !isResizing else { return }
        isResizing = true
        defer { isResizing = false }
        if isProportional {
            if height != oldHeight {
                if oldHeight != 0 { width = oldWidth * height / oldHeight }
            } else if width != oldWidth, oldWidth != 0 {
                height = oldHeight * width / oldWidth
            }
        }
        if transformsChildren {
            let x = oldWidth == 0 ? 1 : width / oldWidth
            let y = oldHeight == 0 ? 1 : height / oldHeight
            for child in children {
                child.position.x *= x
                child.position.y *= y
                child.resize(width: child.width * x, height: child.height * y)
            }
        }
    }

    /// Changes width and height in one go.
    public func resize(width newWidth: Float, height newHeight: Float) {
        let (oldWidth, oldHeight) = (width, height)
        isResizing = true
        width = newWidth
        height = newHeight
        isResizing = false
        sizeDidChange(from: oldWidth, oldHeight)
    }

    /// Makes all sides this long.
    open func resize(to size: Float) {
        resize(width: size, height: size)
    }

    /// Multiplies the size.
    open func scale(by factor: Float) {
        resize(width: width * factor, height: height * factor)
    }

    // MARK: Anchor

    /// Puts the anchor at a distance, in stage units, from the top left corner.
    public func setAnchor(x: Float, y: Float) {
        anchor.u = x / (width == 0 ? 100 : width)
        anchor.v = y / (height == 0 ? 100 : height)
    }

    /// The distance of the anchor from the top left corner, in stage units.
    public var anchorOffset: SIMD2<Float> { [anchor.u * width, anchor.v * height] }

    // MARK: Children

    /// Drawables that move, rotate and fade along with this one. They are drawn on top of it, in order.
    public private(set) var children: [HDrawable] = []
    public private(set) weak var parent: HDrawable?

    /// Resizes and moves the children when this drawable changes size.
    public var transformsChildren = false
    /// Passes on the fill and stroke to the children when they change.
    public var stylesChildren = false
    /// Passes on the rotation to the children, so that each turns around its own
    /// anchor, and does not rotate itself.
    public var rotatesChildren = false

    /// Adds a child, taking it away from its current parent.
    @discardableResult
    public func add<Child: HDrawable>(_ child: Child) -> Child {
        var ancestor: HDrawable? = self
        while let current = ancestor {
            precondition(current !== child, "A drawable cannot be inside itself")
            ancestor = current.parent
        }
        child.removeFromParent()
        children.append(child)
        child.parent = self
        return child
    }

    public func remove(_ child: HDrawable) {
        guard child.parent === self else { return }
        children.removeAll { $0 === child }
        child.parent = nil
    }

    public func removeFromParent() {
        parent?.remove(self)
    }

    /// Moves to a spot of the parent, such as a corner.
    public func place(at spot: HAnchor) {
        guard let parent else { return }
        position.x = (spot.u - parent.anchor.u) * parent.width
        position.y = (spot.v - parent.anchor.v) * parent.height
    }

    // MARK: Hit testing

    /// Whether a point on the stage is inside the shape. Works on the flat stage:
    /// it takes ``rotation`` around z into account, and leaves out depth.
    public func contains(_ point: HVector) -> Bool {
        let local = localPoint(fromStage: point)
        return containsLocal(x: local.x + anchorOffset.x, y: local.y + anchorOffset.y)
    }

    /// Whether a point, measured from the top left corner, is inside the shape.
    open func containsLocal(x: Float, y: Float) -> Bool {
        x >= 0 && x <= width && y >= 0 && y <= height
    }

    private func localPoint(fromStage point: HVector) -> SIMD2<Float> {
        let outer = parent?.localPoint(fromStage: point) ?? [point.x, point.y]
        return HMath.rotate(outer - [position.x, position.y], degrees: rotatesChildren ? 0 : -rotation.z)
    }

    private func stagePoint(fromLocal point: SIMD2<Float>) -> SIMD2<Float> {
        let outer = HMath.rotate(point, degrees: rotatesChildren ? 0 : rotation.z) + [position.x, position.y]
        return parent?.stagePoint(fromLocal: outer) ?? outer
    }

    /// The upright rectangle on the stage that the shape fits in, for rotations around z.
    public var bounds: CGRect {
        let (x, y) = (-anchorOffset.x, -anchorOffset.y)
        let corners = [[x, y], [x + width, y], [x, y + height], [x + width, y + height]].map(stagePoint)
        let low = corners.dropFirst().reduce(corners[0]) { SIMD2(min($0.x, $1.x), min($0.y, $1.y)) }
        let high = corners.dropFirst().reduce(corners[0]) { SIMD2(max($0.x, $1.x), max($0.y, $1.y)) }
        return CGRect(x: Double(low.x), y: Double(low.y), width: Double(high.x - low.x), height: Double(high.y - low.y))
    }

    // MARK: Copying

    /// Makes another one just like it, without its children and parent.
    ///
    /// Subclasses override this to return their own type.
    open func copy() -> HDrawable {
        let copy = HDrawable()
        copy.copyProperties(from: self)
        return copy
    }

    /// Takes over the size, place and look of another drawable.
    public final func copyProperties(from other: HDrawable) {
        resize(width: other.width, height: other.height)
        position = other.position
        anchor = other.anchor
        rotation = other.rotation
        axisRotation = other.axisRotation
        fill = other.fill
        stroke = other.stroke
        alpha = other.alpha
        isHidden = other.isHidden
        isProportional = other.isProportional
        transformsChildren = other.transformsChildren
        stylesChildren = other.stylesChildren
        rotatesChildren = other.rotatesChildren
    }

    // MARK: Drawing

    /// Draws this object at its position. Call it once a frame from your sketch.
    public final func draw(in g: HGraphics) {
        draw(in: g, opacity: 1)
    }

    final func draw(in g: HGraphics, opacity: Float) {
        guard !isHidden, alpha > 0 else { return }
        let opacity = opacity * min(alpha, 1)
        g.push()
        g.translate(position)
        if !rotatesChildren {
            if rotation.x != 0 { g.rotateX(degrees: rotation.x) }
            if rotation.y != 0 { g.rotateY(degrees: rotation.y) }
            if rotation.z != 0 { g.rotateZ(degrees: rotation.z) }
            if let axisRotation { g.rotate(degrees: axisRotation.degrees, around: axisRotation.axis) }
        }
        drawShape(in: g, opacity: opacity)
        drawChildren(in: g, opacity: opacity)
        g.pop()
    }

    func drawChildren(in g: HGraphics, opacity: Float) {
        for child in children { child.draw(in: g, opacity: opacity) }
    }

    /// Draws the shape itself. The origin is already at ``position``, rotated;
    /// offset the shape by its ``anchor``.
    open func drawShape(in g: HGraphics, opacity: Float) {}
}

/// A rotation around any axis.
public struct HAxisRotation: Hashable, Sendable {
    public var degrees: Float
    public var axis: HVector

    public init(degrees: Float, axis: HVector) {
        self.degrees = degrees
        self.axis = axis
    }
}
