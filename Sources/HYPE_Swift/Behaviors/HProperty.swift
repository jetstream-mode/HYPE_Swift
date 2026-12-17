/// What a behavior changes about its target.
public enum HProperty: Sendable {
    case width, height
    /// Width, height and depth, as a share of the size the target had when it was set.
    case scale
    /// Width, height and depth.
    case size
    case alpha
    case x, y, z
    case position
    case rotationX, rotationY, rotationZ
    /// Adds to the rotation every frame, rather than setting it.
    case turnX, turnY, turnZ
    /// Adds to the position every frame, rather than setting it.
    case moveX, moveY, moveXY
}

/// The target of a behavior, and what to change about it.
struct HPropertyTarget {
    var property: HProperty
    var drawable: HDrawable? {
        didSet { remember() }
    }
    private var originalSize: HVector = .zero

    init(property: HProperty) {
        self.property = property
    }

    private mutating func remember() {
        guard let drawable else { return }
        originalSize = [drawable.width, drawable.height, (drawable as? HDrawable3D)?.depth ?? 0]
    }

    func write(_ values: HVector) {
        guard let drawable else { return }
        switch property {
        case .width: drawable.width = values.x
        case .height: drawable.height = values.x
        case .scale: setSize(values * originalSize)
        case .size: setSize(values)
        case .alpha: drawable.alpha = min(max(values.x, 0), 1)
        case .x: drawable.position.x = values.x
        case .y: drawable.position.y = values.x
        case .z: drawable.position.z = values.x
        case .position: drawable.position = values
        case .rotationX: drawable.rotation.x = values.x
        case .rotationY: drawable.rotation.y = values.x
        case .rotationZ: drawable.rotation.z = values.x
        case .turnX: drawable.rotation.x += values.x
        case .turnY: drawable.rotation.y += values.x
        case .turnZ: drawable.rotation.z += values.x
        case .moveX: drawable.position.x += values.x
        case .moveY: drawable.position.y += values.x
        case .moveXY: drawable.position += [values.x, values.x, 0]
        }
    }

    private func setSize(_ size: HVector) {
        if let solid = drawable as? HDrawable3D {
            solid.resize(width: size.x, height: size.y, depth: size.z)
        } else {
            drawable?.resize(width: size.x, height: size.y)
        }
    }
}

/// A behavior that produces values. Read ``values`` after `run()`, or set
/// a ``target`` and let it change the ``property`` by itself.
public protocol HValueBehavior: HBehavior {
    var values: HVector { get }
    var target: HDrawable? { get set }
    var property: HProperty { get set }
}

extension HValueBehavior {
    /// The first of the ``values``, for behaviors that need just one.
    public var value: Float { values.x }
}
