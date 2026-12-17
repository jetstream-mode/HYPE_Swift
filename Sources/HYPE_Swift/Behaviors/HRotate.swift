/// Keeps turning something.
public final class HRotate: HBehavior {
    /// How many degrees to turn around each axis every frame.
    public var speed: HVector
    /// How far it has turned, in degrees.
    public var rotation: HVector
    /// Turns along, from the rotation it has.
    public var target: HDrawable?

    public init(speed: HVector, rotation: HVector = .zero, target: HDrawable? = nil) {
        self.speed = speed
        self.rotation = rotation
        self.target = target
    }

    public convenience init(x: Float = 0, y: Float = 0, z: Float = 0, target: HDrawable? = nil) {
        self.init(speed: [x, y, z], target: target)
    }

    public func run() {
        rotation += speed
        target?.rotation += speed
    }
}
