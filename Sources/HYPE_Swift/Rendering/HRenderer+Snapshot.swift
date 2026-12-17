import CoreGraphics
import Metal

extension HRenderer {
    /// Runs a sketch for a number of frames and returns the last one as an image. Used by tests.
    static func snapshot(of sketch: HSketch, size: CGSize, frames: Int) -> CGImage? {
        let graphics = HGraphics()
        for _ in 0..<frames { sketch.advance(in: graphics, viewSize: size) }

        let (width, height) = (Int(size.width), Int(size.height))
        func texture(_ format: MTLPixelFormat, samples: Int) -> (any MTLTexture)? {
            let descriptor = MTLTextureDescriptor.texture2DDescriptor(
                pixelFormat: format, width: width, height: height, mipmapped: false
            )
            descriptor.usage = .renderTarget
            descriptor.storageMode = samples > 1 ? .private : .shared
            descriptor.textureType = samples > 1 ? .type2DMultisample : .type2D
            descriptor.sampleCount = samples
            return shared.device.makeTexture(descriptor: descriptor)
        }
        guard let result = texture(colorFormat, samples: 1) else { return nil }

        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = texture(colorFormat, samples: sampleCount)
        pass.colorAttachments[0].resolveTexture = result
        pass.colorAttachments[0].storeAction = .multisampleResolve
        pass.depthAttachment.texture = texture(depthFormat, samples: sampleCount)

        guard let commands = HRenderer().render(graphics, to: pass, size: size) else { return nil }
        commands.waitUntilCompleted()

        guard let context = CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        ), let data = context.data else { return nil }
        result.getBytes(
            data, bytesPerRow: width * 4, from: MTLRegionMake2D(0, 0, width, height), mipmapLevel: 0
        )
        return context.makeImage()
    }
}
