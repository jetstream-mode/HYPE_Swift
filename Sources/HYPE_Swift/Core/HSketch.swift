import CoreGraphics

/// The base class of every sketch: override ``setup()`` and ``draw()``,
/// then show it with ``HYPEView`` (SwiftUI) or ``HYPEUIView`` (UIKit).
///
/// A sketch holds its own state, so show each instance in one view at a time.
@MainActor
open class HSketch {
    /// A fixed stage, scaled to fit the view, or `nil` (the default) for a
    /// stage that always has the size of the view, in points.
    open var stageSize: CGSize? { nil }

    /// The stage width. Available from ``setup()`` on.
    public private(set) var width: Float = 0
    /// The stage height. Available from ``setup()`` on.
    public private(set) var height: Float = 0

    /// The number of the current frame. It is 1 during the first ``draw()``.
    public private(set) var frameCount = 0
    /// The measured frames per second, or 0 until it is known.
    public internal(set) var frameRate: Double = 0

    /// The latest touch, in stage coordinates. It keeps its value when the
    /// finger lifts, and is zero until the first touch.
    public internal(set) var touchLocation: HVector = .zero
    public internal(set) var isTouching = false
    /// Whether there has been any touch yet, and ``touchLocation`` means something.
    public internal(set) var hasBeenTouched = false

    /// The surface to draw on, from ``draw()``.
    public let g = HGraphics()

    private var isSetUp = false

    public init() {}

    /// Called once, when the stage size is known and before the first frame.
    open func setup() {}

    /// Called 60 times a second. Draw on ``g``; each frame starts out empty.
    open func draw() {}

    /// Called when a finger touches the stage, before the next ``draw()``.
    open func touchBegan() {}

    /// Called when that finger lifts, before the next ``draw()``.
    open func touchEnded() {}

    /// Runs one frame, recording its drawing into ``g``.
    func advance(viewSize: CGSize) {
        let stage = stageSize ?? viewSize
        width = Float(stage.width)
        height = Float(stage.height)
        if !isSetUp {
            isSetUp = true
            setup()
        }
        frameCount += 1
        g.beginFrame(width: width, height: height)
        draw()
        g.endFrame()
    }
}
