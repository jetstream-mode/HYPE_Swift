import Metal
import simd

/// Turns what was recorded in an ``HGraphics`` into Metal draw calls.
final class HRenderer {
    static let colorFormat = MTLPixelFormat.bgra8Unorm
    static let depthFormat = MTLPixelFormat.depth32Float
    static let sampleCount = 4

    /// The parts every renderer can share. Every device that runs iOS 17 has Metal,
    /// so a failure here is a bug in the package. Nothing in it changes after it
    /// is made, and Metal allows using it from any thread.
    struct Shared: @unchecked Sendable {
        let device: any MTLDevice
        let queue: any MTLCommandQueue
        let nearestDepth: any MTLDepthStencilState
        let ignoredDepth: any MTLDepthStencilState
        let sampler: any MTLSamplerState
        let pipelines: [HGraphics.Batch.Kind: any MTLRenderPipelineState]
        /// For canvases that fade: alpha adds up there, like in Processing.
        let fadingPipelines: [HGraphics.Batch.Kind: any MTLRenderPipelineState]
        /// Lowers the alpha of a canvas and leaves its colors.
        let fadePipeline: any MTLRenderPipelineState
    }

    static let shared: Shared = {
        guard let device = MTLCreateSystemDefaultDevice(), let queue = device.makeCommandQueue() else {
            fatalError("HYPE needs a device with Metal")
        }
        let options = MTLCompileOptions()
        options.preserveInvariance = true
        do {
            let library = try device.makeLibrary(source: Shaders.source, options: options)

            func pipeline(
                _ vertex: String, _ fragment: String, adjust: (MTLRenderPipelineColorAttachmentDescriptor) -> Void = { _ in }
            ) throws -> any MTLRenderPipelineState {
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
                adjust(color)
                return try device.makeRenderPipelineState(descriptor: descriptor)
            }

            func shapePipelines(
                adjust: (MTLRenderPipelineColorAttachmentDescriptor) -> Void = { _ in }
            ) throws -> [HGraphics.Batch.Kind: any MTLRenderPipelineState] {
                [
                    .rect: try pipeline("rectVertex", "rectFragment", adjust: adjust),
                    .mesh: try pipeline("meshVertex", "meshFragment", adjust: adjust),
                    .line: try pipeline("lineVertex", "colorFragment", adjust: adjust),
                    .join: try pipeline("joinVertex", "colorFragment", adjust: adjust)
                ]
            }

            func depthState(_ function: MTLCompareFunction, writes: Bool) -> any MTLDepthStencilState {
                let depth = MTLDepthStencilDescriptor()
                depth.depthCompareFunction = function
                depth.isDepthWriteEnabled = writes
                return device.makeDepthStencilState(descriptor: depth)!
            }

            let sampler = MTLSamplerDescriptor()
            sampler.minFilter = .linear
            sampler.magFilter = .linear
            sampler.mipFilter = .linear

            return Shared(
                device: device,
                queue: queue,
                nearestDepth: depthState(.lessEqual, writes: true),
                ignoredDepth: depthState(.always, writes: false),
                sampler: device.makeSamplerState(descriptor: sampler)!,
                pipelines: try shapePipelines(),
                fadingPipelines: try shapePipelines { $0.destinationAlphaBlendFactor = .one },
                fadePipeline: try pipeline("fadeVertex", "colorFragment") { color in
                    color.alphaBlendOperation = .reverseSubtract
                    color.destinationAlphaBlendFactor = .one
                    color.writeMask = .alpha
                }
            )
        } catch {
            fatalError("HYPE could not build its shaders: \(error)")
        }
    }()

    private struct Uniforms: Equatable {
        var projection: simd_float4x4
        var viewport: SIMD4<Float>
    }

    private enum Slot: Hashable {
        case instances(HGraphics.Batch.Kind)
        case looseVertices
    }

    private static let framesInFlight = 3
    private let available = DispatchSemaphore(value: framesInFlight)
    /// The data of one frame each. They take turns, so that the CPU never
    /// writes to a buffer the GPU is still reading.
    private var frames: [[Slot: any MTLBuffer]] = Array(repeating: [:], count: framesInFlight)
    private var frameIndex = 0

    /// Takes one of the frame slots if one is free, without waiting for the GPU. Pass
    /// `frameReserved: true` to the next `encode`, or give it back with ``releaseFrame()``.
    func reserveFrame() -> Bool {
        available.wait(timeout: .now()) == .success
    }

    /// Gives back a slot from ``reserveFrame()`` that went unused.
    func releaseFrame() {
        available.signal()
    }

    /// Draws a recorded frame, with the stage centered in the target and scaled to fit.
    /// It covers what was in the target before.
    func render(
        _ graphics: HGraphics,
        to pass: MTLRenderPassDescriptor,
        size: CGSize,
        present drawable: (any MTLDrawable)? = nil
    ) -> (any MTLCommandBuffer)? {
        let background = graphics.backgroundColor.premultiplied()
        pass.colorAttachments[0].loadAction = .clear
        pass.colorAttachments[0].clearColor = MTLClearColor(
            red: Double(background.x), green: Double(background.y),
            blue: Double(background.z), alpha: Double(background.w)
        )
        pass.depthAttachment.loadAction = .clear
        pass.depthAttachment.clearDepth = 1
        return render(graphics, on: pass, size: size, fade: 0, present: drawable)
    }

    /// Draws a recorded frame on top of what the pass starts with, after making that
    /// more see-through by `fade`.
    func render(
        _ graphics: HGraphics,
        on pass: MTLRenderPassDescriptor,
        size: CGSize,
        fade: Float,
        present drawable: (any MTLDrawable)? = nil
    ) -> (any MTLCommandBuffer)? {
        guard let commands = Self.shared.queue.makeCommandBuffer(),
              encode(graphics, on: pass, size: size, fade: fade, into: commands) else { return nil }
        if let drawable { commands.present(drawable) }
        commands.commit()
        return commands
    }

    /// Encodes a recorded frame into someone else's command buffer, on top of what the pass
    /// starts with, after making that more see-through by `fade`. Does not commit. False if
    /// there was nothing to draw on.
    func encode(
        _ graphics: HGraphics,
        on pass: MTLRenderPassDescriptor,
        size: CGSize,
        fade: Float,
        into commands: any MTLCommandBuffer,
        frameReserved: Bool = false
    ) -> Bool {
        let shared = Self.shared
        guard graphics.width > 0, graphics.height > 0, size.width > 0, size.height > 0,
              let encoder = commands.makeRenderCommandEncoder(descriptor: pass) else {
            if frameReserved { releaseFrame() }
            return false
        }

        if !frameReserved { available.wait() }
        commands.addCompletedHandler { [available] _ in available.signal() }
        frameIndex = (frameIndex + 1) % Self.framesInFlight

        let pipelines = fade > 0 ? shared.fadingPipelines : shared.pipelines
        if fade > 0 {
            var amount = SIMD4<Float>(0, 0, 0, fade)
            encoder.setRenderPipelineState(shared.fadePipeline)
            encoder.setDepthStencilState(shared.ignoredDepth)
            encoder.setVertexBytes(&amount, length: MemoryLayout<SIMD4<Float>>.stride, index: 0)
            encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        }

        upload(graphics.rects, as: .instances(.rect))
        upload(graphics.meshes, as: .instances(.mesh))
        upload(graphics.lines, as: .instances(.line))
        upload(graphics.joins, as: .instances(.join))
        upload(graphics.looseVertices, as: .looseVertices)

        encoder.setFragmentSamplerState(shared.sampler, index: 0)
        var state: HGraphics.State?
        var kind: HGraphics.Batch.Kind?
        for batch in graphics.batches {
            guard let buffer = frames[frameIndex][.instances(batch.kind)],
                  let pipeline = pipelines[batch.kind] else { continue }
            if batch.state != state {
                if batch.state.testsDepth != state?.testsDepth {
                    encoder.setDepthStencilState(batch.state.testsDepth ? shared.nearestDepth : shared.ignoredDepth)
                }
                if batch.state.isOrthographic != state?.isOrthographic {
                    var uniforms = Self.uniforms(for: graphics, size: size, isOrthographic: batch.state.isOrthographic)
                    encoder.setVertexBytes(&uniforms, length: MemoryLayout<Uniforms>.stride, index: 1)
                }
                if batch.state.lightIndex != state?.lightIndex {
                    var lights = graphics.lightSets[batch.state.lightIndex]
                    encoder.setVertexBytes(&lights, length: MemoryLayout<HGraphics.LightSet>.stride, index: 2)
                }
                state = batch.state
            }
            if batch.kind != kind {
                encoder.setRenderPipelineState(pipeline)
                kind = batch.kind
            }

            var (primitive, start, count) = (MTLPrimitiveType.triangleStrip, 0, 4)
            let stride: Int
            switch batch.kind {
            case .rect:
                stride = MemoryLayout<HGraphics.RectInstance>.stride
            case .line:
                stride = MemoryLayout<HGraphics.LineInstance>.stride
            case .join:
                stride = MemoryLayout<HGraphics.JoinInstance>.stride
                (primitive, count) = (.triangle, 3)
            case .mesh:
                stride = MemoryLayout<HGraphics.MeshInstance>.stride
                primitive = .triangle
                if let geometry = batch.geometry {
                    count = geometry.vertices.count
                    encoder.setVertexBuffer(geometry.buffer, offset: 0, index: 3)
                } else {
                    (start, count) = (batch.vertexStart, batch.vertexCount)
                    encoder.setVertexBuffer(frames[frameIndex][.looseVertices], offset: 0, index: 3)
                }
                encoder.setFragmentTexture(batch.texture?.metalTexture ?? blank.metalTexture, index: 0)
            }
            encoder.setVertexBuffer(buffer, offset: batch.first * stride, index: 0)
            encoder.drawPrimitives(type: primitive, vertexStart: start, vertexCount: count, instanceCount: batch.count)
        }

        encoder.endEncoding()
        return true
    }

    /// Something to bind for shapes without a texture.
    private let blank = HBitmap(width: 1, height: 1) { _, _ in .white }

    private func upload<Element>(_ elements: [Element], as slot: Slot) {
        guard !elements.isEmpty else { return }
        let length = elements.count * MemoryLayout<Element>.stride
        if (frames[frameIndex][slot]?.length ?? 0) < length {
            // Some headroom, so that a slowly growing sketch does not reallocate every frame.
            frames[frameIndex][slot] = Self.shared.device.makeBuffer(length: length * 3 / 2)
        }
        elements.withUnsafeBytes { bytes in
            frames[frameIndex][slot]?.contents().copyMemory(from: bytes.baseAddress!, byteCount: length)
        }
    }

    /// Processing's default perspective, widened or heightened to fill the rest of the target.
    private static func uniforms(for graphics: HGraphics, size: CGSize, isOrthographic: Bool) -> Uniforms {
        let fit = StageFit(stage: CGSize(width: Double(graphics.width), height: Double(graphics.height)), view: size)
        let target = SIMD2(Float(size.width), Float(size.height))
        let scale = Float(fit.scale)
        let distance = graphics.cameraDistance
        let far = distance * 10

        // y points down
        let x = 2 * scale / target.x
        let y = -2 * scale / target.y
        if isOrthographic {
            return Uniforms(
                projection: simd_float4x4(columns: ([x, 0, 0, 0], [0, y, 0, 0], [0, 0, -1 / far, 0], [0, 0, 0, 1])),
                viewport: SIMD4(target.x, target.y, scale, 0)
            )
        }
        let near = distance / 10
        let projection = simd_float4x4(columns: (
            SIMD4(distance * x, 0, 0, 0),
            SIMD4(0, distance * y, 0, 0),
            SIMD4(0, 0, far / (near - far), -1),
            SIMD4(0, 0, near * far / (near - far), 0)
        ))
        return Uniforms(projection: projection, viewport: SIMD4(target.x, target.y, scale, distance))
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
