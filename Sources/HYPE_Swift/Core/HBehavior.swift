/// Something that changes over time, such as ``HAttractor``.
public protocol HBehavior: AnyObject {
    /// Moves the behavior on by one frame. Call it once a frame, before drawing.
    func run()
}
