/// Hands out points, one after the other, to place drawables on.
///
/// A layout is an endless sequence unless it says otherwise, so ask for as
/// many points as you need: `for point in layout.prefix(100) { … }`.
public protocol HLayout: Sequence, IteratorProtocol where Element == HVector {
    /// The index of the point that `next()` returns next.
    var currentIndex: Int { get set }
}

/// A layout that can also tell where any of its points is.
public protocol HIndexedLayout: HLayout {
    /// The point with the given index, counting from 0.
    func point(at index: Int) -> HVector
}

extension HIndexedLayout {
    public mutating func next() -> HVector? {
        defer { currentIndex += 1 }
        return point(at: currentIndex)
    }
}
