import CoreGraphics
import Metal
import UIKit

/// A picture that shapes can wear: an ``HBitmap``, or what is drawn on an ``HCanvas``.
public class HTexture {
    /// The size, in pixels.
    public let width: Int
    public let height: Int

    init(width: Int, height: Int) {
        self.width = width
        self.height = height
    }

    /// Whether the colors still have to be multiplied by their alpha.
    var needsPremultiplying: Bool { false }
    var metalTexture: (any MTLTexture)? { nil }
}

/// An image in memory, to show and to read colors from.
public final class HBitmap: HTexture {
    /// Red, green, blue and alpha, with colors multiplied by alpha, row by row from the top.
    private let pixels: [UInt8]
    private lazy var uploaded = makeMetalTexture()

    override var metalTexture: (any MTLTexture)? { uploaded }

    public convenience init(_ image: CGImage) {
        self.init(image, width: image.width, height: image.height)
    }

    /// Loads an image from the bundle: one in an asset catalog, or a file name with its extension.
    public convenience init?(named name: String, in bundle: Bundle = .main) {
        guard let image = UIImage(named: name, in: bundle, compatibleWith: nil)?.cgImage else { return nil }
        self.init(image)
    }

    /// Creates an image by asking for the color of every pixel.
    public init(width: Int, height: Int, color: (_ x: Int, _ y: Int) -> HColor) {
        var pixels: [UInt8] = []
        pixels.reserveCapacity(width * height * 4)
        for y in 0..<height {
            for x in 0..<width {
                let c = color(x, y).premultiplied()
                for i in 0..<4 { pixels.append(UInt8((min(max(c[i], 0), 1) * 255).rounded())) }
            }
        }
        self.pixels = pixels
        super.init(width: width, height: height)
    }

    private init(_ image: CGImage, width: Int, height: Int) {
        let (width, height) = (max(width, 1), max(height, 1))
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        pixels.withUnsafeMutableBytes { bytes in
            let context = CGContext(
                data: bytes.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            )
            context?.interpolationQuality = .high
            context?.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        self.pixels = pixels
        super.init(width: width, height: height)
    }

    /// The same image, stretched to another size.
    public func resized(width: Int, height: Int) -> HBitmap {
        guard width != self.width || height != self.height, let image = cgImage else { return self }
        return HBitmap(image, width: width, height: height)
    }

    /// The color at a pixel. Outside the image it is clear.
    public subscript(x: Int, y: Int) -> HColor {
        guard x >= 0, y >= 0, x < width, y < height else { return .clear }
        let i = (y * width + x) * 4
        let alpha = Float(pixels[i + 3])
        guard alpha > 0 else { return .clear }
        return HColor(
            red: Float(pixels[i]) / alpha, green: Float(pixels[i + 1]) / alpha, blue: Float(pixels[i + 2]) / alpha,
            alpha: alpha / 255
        )
    }

    public var cgImage: CGImage? {
        CGDataProvider(data: Data(pixels) as CFData).flatMap {
            CGImage(
                width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4,
                space: CGColorSpace(name: CGColorSpace.sRGB)!,
                bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                provider: $0, decode: nil, shouldInterpolate: true, intent: .defaultIntent
            )
        }
    }

    private func makeMetalTexture() -> (any MTLTexture)? {
        let shared = HRenderer.shared
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .rgba8Unorm, width: width, height: height, mipmapped: true
        )
        guard let texture = shared.device.makeTexture(descriptor: descriptor) else { return nil }
        pixels.withUnsafeBytes {
            texture.replace(
                region: MTLRegionMake2D(0, 0, width, height), mipmapLevel: 0,
                withBytes: $0.baseAddress!, bytesPerRow: width * 4
            )
        }
        // Smaller versions, so that it looks smooth from far away.
        if texture.mipmapLevelCount > 1, let commands = shared.queue.makeCommandBuffer(),
           let encoder = commands.makeBlitCommandEncoder() {
            encoder.generateMipmaps(for: texture)
            encoder.endEncoding()
            commands.commit()
        }
        return texture
    }
}
