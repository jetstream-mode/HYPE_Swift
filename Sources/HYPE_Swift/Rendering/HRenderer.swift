import Metal
import simd

/// Turns what a sketch recorded in an ``HGraphics`` into Metal draw calls.
@MainActor
final class HRenderer {
    nonisolated static let colorFormat = MTLPixelFormat.bgra8Unorm
    nonisolated static let depthFormat = MTLPixelFormat.depth32Float
    nonisolated static let sampleCount = 4

    /// The parts every renderer can share. Every device that runs iOS 17 has Metal,
    /// so a failure here is a bug in the package.
    struct Shared {
        let device: any MTLDevice
        let queue: any MTLCommandQueue
        let depthState: any MTLDepthStencilState
        let pipelines: [HGraphics.Batch.Kind: any MTLRenderPipelineState]
    }

    static let shared: Shared = {
        guard let device = MTLCreateSystemDefaultDevice(), let queue = device.makeCommandQueue() else {
            fatalError("HYPE needs a device with Metal")
        }
        do {
            let library = try device.makeLibrary(source: Shaders.source, options: nil)

            func pipeline(_ vertex: String, _ fragment: String) throws -> any MTLRenderPipelineState {
                let descriptor = MTLRenderPipelineDescriptor()
                descriptor.vertexFunction = library.makeFunction(name: vertex)
                descriptor.fragmentFunction = library.makeFunction(name: fragment)
                descriptor.rasterSampleCount = sampleCount
                descriptor.depthAttachmentPixelFormat = depthFormat
                let color = descriptor.colorAttachments[0]!
                color.pixelFormat = colorFormat
                color.isBlendingEnabled = true  // colors are premultiplied
                color.sourceRGBBlendFactor = .one
                color.sourceAlphaBlendFactor = .one
                color.destinationRGBBlendFactor = .oneMinusSourceAlpha
                color.destinationAlphaBlendFactor = .oneMinusSourceAlpha
                return try device.makeRenderPipelineState(descriptor: descriptor)
            }

            let depth = MTLDepthStencilDescriptor()
            depth.depthCompareFunction = .lessEqual
            depth.isDepthWriteEnabled = true

            return Shared(
                device: device,
                queue: queue,
                depthState: device.makeDepthStencilState(descriptor: depth)!,
                pipelines: [
                    .rect: try pipeline("rectVertex", "rectFragment"),
                    .box: try pipeline("boxVertex", "colorFragment"),
                    .line: try pipeline("lineVertex", "colorFragment")
                ]
            )
        } catch {
            fatalError("HYPE could not build its shaders: \(error)")
        }
    }()

    private struct Uniforms {
        var projection: simd_float4x4
        var viewport: SIMD4<Float>
    }

    /// Instance data of one frame. A few of these take turns, so that the CPU
    /// never writes to a buffer the GPU is still reading.
    private struct FrameBuffers {
        var buffers: [HGraphics.Batch.Kind: any MTLBuffer] = [:]
    }

    private static let framesInFlight = 3
    private let available = DispatchSemaphore(value: framesInFlight)
    private var frames = Array(repeating: FrameBuffers(), count: framesInFlight)
    private var frameIndex = 0

    /// Draws a recorded frame, with the stage centered in the target and scaled to fit.
    func render(
        _ graphics: HGraphics,
        to pass: MTLRenderPassDescriptor,
        size: CGSize,
        present drawable: (any MTLDrawable)? = nil
    ) -> (any MTLCommandBuffer)? {
        let shared = Self.shared
        guard graphics.width > 0, graphics.height > 0, size.width > 0, size.height > 0 else { return nil }

        let background = graphics.backgroundColor.premultiplied()
        pass.colorAttachments[0].loadAction = .clear
        pass.colorAttachments[0].clearColor = MTLClearColor(
            red: Double(background.x), green: Double(background.y),
            blue: Double(background.z), alpha: Double(background.w)
        )
        pass.depthAttachment.loadAction = .clear
        pass.depthAttachment.clearDepth = 1

        guard let commands = shared.queue.makeCommandBuffer(),
              let encoder = commands.makeRenderCommandEncoder(descriptor: pass) else { return nil }

        available.wait()
        commands.addCompletedHandler { [available] _ in available.signal() }
        frameIndex = (frameIndex + 1) % Self.framesInFlight

        var uniforms = Self.uniforms(for: graphics, size: size)
        encoder.setDepthStencilState(shared.depthState)
        encoder.setVertexBytes(&uniforms, length: MemoryLayout<Uniforms>.stride, index: 1)

        upload(graphics.rects, as: .rect)
        upload(graphics.boxes, as: .box)
        upload(graphics.lines, as: .line)

        for batch in graphics.batches {
            guard let buffer = frames[frameIndex].buffers[batch.kind],
                  let pipeline = shared.pipelines[batch.kind] else { continue }
            let (stride, primitive, vertices): (Int, MTLPrimitiveType, Int) = switch batch.kind {
            case .rect: (MemoryLayout<HGraphics.RectInstance>.stride, .triangleStrip, 4)
            case .box: (MemoryLayout<HGraphics.BoxInstance>.stride, .triangle, 36)
            case .line: (MemoryLayout<HGraphics.LineInstance>.stride, .triangleStrip, 4)
            }
            encoder.setRenderPipelineState(pipeline)
            encoder.setVertexBuffer(buffer, offset: batch.first * stride, index: 0)
            encoder.drawPrimitives(
                type: primitive, vertexStart: 0, vertexCount: vertices, instanceCount: batch.count
            )
        }

        encoder.endEncoding()
        if let drawable { commands.present(drawable) }
        commands.commit()
        return commands
    }

    private func upload<Instance>(_ instances: [Instance], as kind: HGraphics.Batch.Kind) {
        guard !instances.isEmpty else { return }
        let length = instances.count * MemoryLayout<Instance>.stride
        if (frames[frameIndex].buffers[kind]?.length ?? 0) < length {
            // Some headroom, so that a slowly growing sketch does not reallocate every frame.
            frames[frameIndex].buffers[kind] = Self.shared.device.makeBuffer(length: length * 3 / 2)
        }
        instances.withUnsafeBytes { bytes in
            frames[frameIndex].buffers[kind]?.contents().copyMemory(from: bytes.baseAddress!, byteCount: length)
        }
    }

    /// Processing's default perspective, widened or heightened to fill the rest of the target.
    private static func uniforms(for graphics: HGraphics, size: CGSize) -> Uniforms {
        let fit = StageFit(stage: CGSize(width: Double(graphics.width), height: Double(graphics.height)), view: size)
        let target = SIMD2(Float(size.width), Float(size.height))
        let scale = Float(fit.scale)
        let distance = graphics.cameraDistance
        let near = distance / 10
        let far = distance * 10

        let projection = simd_float4x4(columns: (
            SIMD4(2 * distance * scale / target.x, 0, 0, 0),
            SIMD4(0, -2 * distance * scale / target.y, 0, 0),  // y points down
            SIMD4(0, 0, far / (near - far), -1),
            SIMD4(0, 0, near * far / (near - far), 0)
        ))
        return Uniforms(projection: projection, viewport: SIMD4(target.x, target.y, scale, 0))
    }
}

/// How a stage is placed in a view: centered, and as large as fits.
struct StageFit {
    let scale: CGFloat
    private let origin: CGPoint

    init(stage: CGSize, view: CGSize) {
        scale = min(view.width / stage.width, view.height / stage.height)
        origin = CGPoint(
            x: (view.width - stage.width * scale) / 2,
            y: (view.height - stage.height * scale) / 2
        )
    }

    func stagePoint(fromView point: CGPoint) -> HVector {
        HVector(Float((point.x - origin.x) / scale), Float((point.y - origin.y) / scale), 0)
    }
}
