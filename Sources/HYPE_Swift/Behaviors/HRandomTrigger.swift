/// Fires every now and then, by chance.
public final class HRandomTrigger: HBehavior {
    /// The chance to fire in any frame: 0 is never, and 1 is always.
    public var chance: Float
    /// Called each time it fires.
    public var onFire: (() -> Void)?

    /// Whether it fired in the last `run()`.
    public private(set) var hasFired = false

    public init(chance: Float, onFire: (() -> Void)? = nil) {
        self.chance = chance
        self.onFire = onFire
    }

    public func run() {
        hasFired = .random(in: 0..<1) < chance
        if hasFired { onFire?() }
    }
}
