import CoreGraphics
import Metal

/// Runs a sketch without a view, drawing each frame into a Metal texture of your own: to put
/// a sketch on a RealityKit surface, say, or in a game's render loop.
///
///     await HOffscreen.prepare()  // once, early: builds HYPE's shaders off the main thread
///     let offscreen = HOffscreen(sketch: MySketch(), pixelSize: CGSize(width: 1024, height: 1024))
///     // once a frame:
///     let commands = HOffscreen.commandQueue.makeCommandBuffer()!
///     offscreen.step(using: commands) { texture }
///     commands.commit()
///
/// The stage is centered in the texture and scaled to fit, as in ``HYPEView``. Colors are
/// premultiplied by their alpha. Stepping never waits for the GPU: while earlier frames are
/// still being drawn, a step is skipped.
@MainActor
public final class HOffscreen {
    /// The device HYPE draws with. Make the target textures on it.
    public static var device: any MTLDevice { HRenderer.shared.device }
    /// The queue HYPE draws with. Command buffers from it run after the ones that canvases
    /// commit while the sketch draws, so their content is ready in time.
    public static var commandQueue: any MTLCommandQueue { HRenderer.shared.queue }
    /// The pixel format the target needs.
    public static let pixelFormat = HRenderer.colorFormat

    /// Builds HYPE's shaders and GPU state, which takes a moment the first time, off the main
    /// thread. Optional: without it the first ``init(sketch:pixelSize:)`` builds them, and holds
    /// the main thread meanwhile.
    public nonisolated static func prepare() async {
        await Task.detached(priority: .userInitiated) { _ = HRenderer.shared.device }.value
    }

    public let sketch: HSketch
    /// The size of the target, in pixels.
    public let pixelSize: CGSize

    private let renderer = HRenderer()
    private let color: (any MTLTexture)?
    private let depth: (any MTLTexture)?

    public init(sketch: HSketch, pixelSize: CGSize) {
        self.sketch = sketch
        self.pixelSize = pixelSize
        let (width, height) = (max(Int(pixelSize.width), 1), max(Int(pixelSize.height), 1))
        color = HRenderer.makeTexture(HRenderer.colorFormat, width: width, height: height, samples: HRenderer.sampleCount)
        depth = HRenderer.makeTexture(HRenderer.depthFormat, width: width, height: height, samples: HRenderer.sampleCount)
    }

    /// Runs one frame of the sketch and encodes its drawing into `commands`, resolved into the
    /// texture `target` returns. Commit `commands` yourself. The texture must be ``pixelFormat``,
    /// ``pixelSize`` and usable as a render target.
    ///
    /// Returns false, without running the sketch or asking for the texture, while the GPU is
    /// still busy with earlier frames, or when `target` returns `nil`.
    @discardableResult
    public func step(using commands: any MTLCommandBuffer, into target: () -> (any MTLTexture)?) -> Bool {
        guard renderer.reserveFrame() else { return false }
        guard let target = target() else {
            renderer.releaseFrame()
            return false
        }
        precondition(target.pixelFormat == Self.pixelFormat, "HOffscreen draws into \(Self.pixelFormat) textures")
        sketch.advance(viewSize: pixelSize)
        let graphics = sketch.g

        let background = graphics.backgroundColor.premultiplied()
        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = color
        pass.colorAttachments[0].resolveTexture = target
        pass.colorAttachments[0].loadAction = .clear
        pass.colorAttachments[0].clearColor = MTLClearColor(
            red: Double(background.x), green: Double(background.y),
            blue: Double(background.z), alpha: Double(background.w)
        )
        pass.colorAttachments[0].storeAction = .multisampleResolve
        pass.depthAttachment.texture = depth
        pass.depthAttachment.loadAction = .clear
        pass.depthAttachment.clearDepth = 1
        pass.depthAttachment.storeAction = .dontCare
        return renderer.encode(graphics, on: pass, size: pixelSize, fade: 0, into: commands, frameReserved: true)
    }
}
