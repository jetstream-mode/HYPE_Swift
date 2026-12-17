import MetalKit
import UIKit

/// Shows a sketch in UIKit.
///
///     let hypeView = HYPEUIView(sketch: MySketch())
///     view.addSubview(hypeView)
public final class HYPEUIView: UIView {
    /// The sketch on show. Changing it starts the new sketch, or continues one shown before.
    public var sketch: HSketch {
        didSet { restartFrameRate() }
    }

    /// Freezes the sketch. It also rests by itself while the view is not in a window.
    public var isPaused = false {
        didSet { updatePaused() }
    }

    private let metalView: MTKView
    private let renderer = HRenderer()
    private lazy var captureRenderer = HRenderer()
    private var trackedTouch: UITouch?
    private var frameRateStart: CFTimeInterval = 0
    private var framesSinceStart = 0

    public init(sketch: HSketch) {
        self.sketch = sketch
        metalView = MTKView(frame: .zero, device: HRenderer.shared.device)
        super.init(frame: .zero)

        metalView.colorPixelFormat = HRenderer.colorFormat
        metalView.depthStencilPixelFormat = HRenderer.depthFormat
        metalView.sampleCount = HRenderer.sampleCount
        metalView.preferredFramesPerSecond = 60  // HYPE moves things per frame, not per second
        metalView.isUserInteractionEnabled = false
        metalView.isOpaque = false
        metalView.backgroundColor = .clear
        metalView.frame = bounds
        metalView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        metalView.delegate = self
        addSubview(metalView)
        updatePaused()
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) {
        fatalError("Create HYPEUIView in code, with init(sketch:)")
    }

    public override func didMoveToWindow() {
        super.didMoveToWindow()
        updatePaused()
    }

    private func updatePaused() {
        metalView.isPaused = isPaused || window == nil
        restartFrameRate()
    }

    private func restartFrameRate() {
        frameRateStart = 0
        framesSinceStart = 0
    }

    /// Averages over half a second, which is steady enough to read.
    private func measureFrameRate() {
        let now = CACurrentMediaTime()
        if frameRateStart == 0 { frameRateStart = now; return }
        framesSinceStart += 1
        let elapsed = now - frameRateStart
        if elapsed >= 0.5 {
            sketch.frameRate = Double(framesSinceStart) / elapsed
            frameRateStart = now
            framesSinceStart = 0
        }
    }

    // MARK: Touches

    public override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard trackedTouch == nil, let touch = touches.first else { return }
        trackedTouch = touch
        sketch.isTouching = true
        updateTouch()
        if sketch.frameCount > 0 { sketch.touchBegan() }
    }

    public override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        updateTouch()
    }

    public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        endTouch(touches)
    }

    public override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        endTouch(touches)
    }

    private func updateTouch() {
        guard let trackedTouch, bounds.width > 0, bounds.height > 0 else { return }
        let fit = StageFit(stage: sketch.stageSize ?? bounds.size, view: bounds.size)
        sketch.hasBeenTouched = true
        sketch.touchLocation = fit.stagePoint(fromView: trackedTouch.location(in: self))
    }

    private func endTouch(_ touches: Set<UITouch>) {
        guard let touch = trackedTouch, touches.contains(touch) else { return }
        updateTouch()
        trackedTouch = nil
        sketch.isTouching = false
        if sketch.frameCount > 0 { sketch.touchEnded() }
    }
}

extension HYPEUIView: MTKViewDelegate {
    public func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    public func draw(in view: MTKView) {
        guard bounds.width > 0, bounds.height > 0 else { return }
        measureFrameRate()
        sketch.advance(viewSize: bounds.size)
        if !sketch.g.captureHandlers.isEmpty,
           let image = captureRenderer.image(of: sketch.g, size: CGSize(width: Int(sketch.width), height: Int(sketch.height))) {
            sketch.g.captureHandlers.forEach { $0(image) }
        }
        guard let pass = view.currentRenderPassDescriptor, let drawable = view.currentDrawable else { return }
        _ = renderer.render(sketch.g, to: pass, size: view.drawableSize, present: drawable)
    }
}
