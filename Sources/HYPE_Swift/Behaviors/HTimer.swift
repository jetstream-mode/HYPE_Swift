/// Fires at regular intervals.
///
/// It counts the frames it runs, 60 to the second, so it stays in step with everything else that moves.
public final class HTimer: HBehavior {
    /// The number of frames between fires.
    public var interval: Int
    /// How often to fire, or `nil` to go on forever.
    public var cycles: Int?
    /// Called each time it fires, with the number of times it did before.
    public var onFire: ((Int) -> Void)?

    /// Whether it fired in the last `run()`.
    public private(set) var hasFired = false
    /// The number of times it fired.
    public private(set) var count = 0
    private var elapsed = -1

    public init(frames interval: Int, cycles: Int? = nil, onFire: ((Int) -> Void)? = nil) {
        self.interval = interval
        self.cycles = cycles
        self.onFire = onFire
    }

    public convenience init(seconds: Float, cycles: Int? = nil, onFire: ((Int) -> Void)? = nil) {
        self.init(frames: max(Int((seconds * 60 - 0.001).rounded(.up)), 1), cycles: cycles, onFire: onFire)
    }

    /// Whether it has fired for the last time.
    public var isDone: Bool { cycles.map { count >= $0 } ?? false }

    /// Starts over.
    public func restart() {
        hasFired = false
        count = 0
        elapsed = -1
    }

    public func run() {
        hasFired = false
        guard !isDone else { return }
        elapsed += 1
        guard elapsed >= max(interval, 1) else { return }
        elapsed = 0
        hasFired = true
        count += 1
        onFire?(count - 1)
    }
}
