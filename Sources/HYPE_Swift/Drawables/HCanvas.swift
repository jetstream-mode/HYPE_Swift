import CoreGraphics
import Metal

/// A drawing surface of its own, which can remember what was drawn on it before.
///
/// Add drawables to it, and turn off ``clearsEachFrame`` to let them leave trails.
/// ``fade`` makes the trails disappear again. Its ``texture`` can also go on the sides of an ``HBox``.
public final class HCanvas: HDrawable {
    /// Whether every frame starts out empty.
    public var clearsEachFrame = true
    /// How much what was drawn before loses in opacity every frame, from 0 to 1, when it is not
    /// cleared. Colors have 256 levels, so multiples of 1/255 work best.
    public var fade: Float = 0
    /// Whether things cover each other only within a frame, and not what was drawn nearer before.
    public var clearsDepth = false
    /// The color it starts with, and that it is cleared to.
    public var backgroundColor = HColor.clear
    /// Called every frame, before the children are drawn. Set up lights here, or draw directly.
    public var onDraw: ((HGraphics) -> Void)?

    /// What is on the canvas, for drawing it elsewhere.
    public var texture: HTexture { content }

    private let content: CanvasTexture
    private let graphics = HGraphics()
    private let renderer = HRenderer()
    private var needsClearing = true

    private final class CanvasTexture: HTexture {
        let color: (any MTLTexture)?
        let depth: (any MTLTexture)?
        let result: (any MTLTexture)?
        /// Fading lowers the alpha and leaves the colors, so after that they need multiplying.
        var hasFaded = false

        override var needsPremultiplying: Bool { hasFaded }
        override var metalTexture: (any MTLTexture)? { result }

        override init(width: Int, height: Int) {
            color = HRenderer.makeTexture(HRenderer.colorFormat, width: width, height: height, samples: HRenderer.sampleCount)
            depth = HRenderer.makeTexture(HRenderer.depthFormat, width: width, height: height, samples: HRenderer.sampleCount)
            result = HRenderer.makeTexture(
                HRenderer.colorFormat, width: width, height: height, samples: 1, usage: [.renderTarget, .shaderRead]
            )
            super.init(width: width, height: height)
        }
    }

    /// Creates a canvas. Its resolution is one pixel for each stage unit, and does not change with its size.
    public override init(width: Float, height: Float) {
        content = CanvasTexture(width: max(Int(width.rounded()), 1), height: max(Int(height.rounded()), 1))
        super.init(width: width, height: height)
        fill = .white
        stroke = nil
    }

    /// Wipes everything off.
    public func clear() {
        needsClearing = true
    }

    /// Draws the next frame on the canvas, without showing it. ``HDrawable/draw(in:)`` does
    /// this by itself, so call it only when you use the ``texture``.
    public func run() {
        let size = CGSize(width: content.width, height: content.height)
        graphics.beginFrame(width: Float(content.width), height: Float(content.height))
        onDraw?(graphics)
        for child in children { child.draw(in: graphics) }
        graphics.endFrame()

        let clears = clearsEachFrame || needsClearing
        let background = backgroundColor.premultiplied()
        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = content.color
        pass.colorAttachments[0].resolveTexture = content.result
        pass.colorAttachments[0].loadAction = clears ? .clear : .load
        pass.colorAttachments[0].clearColor = MTLClearColor(
            red: Double(background.x), green: Double(background.y), blue: Double(background.z), alpha: Double(background.w)
        )
        pass.colorAttachments[0].storeAction = .storeAndMultisampleResolve
        pass.depthAttachment.texture = content.depth
        pass.depthAttachment.loadAction = clears || clearsDepth ? .clear : .load
        pass.depthAttachment.clearDepth = 1
        pass.depthAttachment.storeAction = .store
        if !clears, fade > 0 { content.hasFaded = true }
        if clears { content.hasFaded = fade > 0 && !clearsEachFrame }
        _ = renderer.render(graphics, on: pass, size: size, fade: clears ? 0 : fade)
        needsClearing = false
    }

    /// Another canvas with the same settings. What was drawn is not copied.
    public override func copy() -> HCanvas {
        let copy = HCanvas(width: width, height: height)
        copy.copyProperties(from: self)
        copy.clearsEachFrame = clearsEachFrame
        copy.fade = fade
        copy.clearsDepth = clearsDepth
        copy.backgroundColor = backgroundColor
        copy.onDraw = onDraw
        return copy
    }

    public override func drawShape(in g: HGraphics, opacity: Float) {
        run()
        guard let fill else { return }
        g.image(
            content, x: -anchorOffset.x, y: -anchorOffset.y, width: width, height: height,
            tint: fill, opacity: opacity
        )
    }

    /// They are on the canvas already.
    override func drawChildren(in g: HGraphics, opacity: Float) {}
}
