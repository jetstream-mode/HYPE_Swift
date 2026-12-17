import CoreGraphics
import Metal

extension HRenderer {
    static func makeTexture(
        _ format: MTLPixelFormat, width: Int, height: Int, samples: Int, usage: MTLTextureUsage = .renderTarget
    ) -> (any MTLTexture)? {
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: format, width: width, height: height, mipmapped: false
        )
        descriptor.usage = usage
        descriptor.storageMode = samples > 1 ? .private : .shared
        descriptor.textureType = samples > 1 ? .type2DMultisample : .type2D
        descriptor.sampleCount = samples
        return shared.device.makeTexture(descriptor: descriptor)
    }

    /// Draws a recorded frame as an image. Waits for the GPU.
    func image(of graphics: HGraphics, size: CGSize) -> CGImage? {
        let (width, height) = (Int(size.width), Int(size.height))
        guard width > 0, height > 0,
              let result = Self.makeTexture(Self.colorFormat, width: width, height: height, samples: 1) else { return nil }
        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = Self.makeTexture(Self.colorFormat, width: width, height: height, samples: Self.sampleCount)
        pass.colorAttachments[0].resolveTexture = result
        pass.colorAttachments[0].storeAction = .multisampleResolve
        pass.depthAttachment.texture = Self.makeTexture(Self.depthFormat, width: width, height: height, samples: Self.sampleCount)

        guard let commands = render(graphics, to: pass, size: size) else { return nil }
        commands.waitUntilCompleted()
        return Self.image(from: result)
    }

    static func image(from texture: any MTLTexture) -> CGImage? {
        let (width, height) = (texture.width, texture.height)
        guard let context = CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        ), let data = context.data else { return nil }
        texture.getBytes(
            data, bytesPerRow: width * 4, from: MTLRegionMake2D(0, 0, width, height), mipmapLevel: 0
        )
        return context.makeImage()
    }

    /// Runs a sketch for a number of frames and returns the last one as an image. Used by tests.
    @MainActor
    static func snapshot(of sketch: HSketch, size: CGSize, frames: Int) -> CGImage? {
        for _ in 0..<frames { sketch.advance(viewSize: size) }
        return HRenderer().image(of: sketch.g, size: size)
    }
}
