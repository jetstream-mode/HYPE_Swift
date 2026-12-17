/// A number of color pools, to switch between.
public struct HGroupColorPool: Sendable {
    public var pools: [HColorPool]
    /// The pool in use.
    public var currentIndex = 0

    public init(_ pools: [HColorPool]) {
        self.pools = pools
    }

    /// The pool in use, or an empty one if there are none.
    public var current: HColorPool {
        pools.indices.contains(currentIndex) ? pools[currentIndex] : HColorPool()
    }

    /// Moves on to the next pool. After the last comes the first.
    @discardableResult
    public mutating func next() -> HColorPool {
        currentIndex = currentIndex + 1 < pools.count ? currentIndex + 1 : 0
        return current
    }

    @discardableResult
    public mutating func previous() -> HColorPool {
        currentIndex = currentIndex > 0 ? currentIndex - 1 : max(pools.count - 1, 0)
        return current
    }

    @discardableResult
    public mutating func random() -> HColorPool {
        currentIndex = pools.indices.randomElement() ?? 0
        return current
    }
}
