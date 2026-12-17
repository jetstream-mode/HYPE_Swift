import Foundation
import Testing
import UIKit
@testable import HYPE_Swift
@testable import HYPEExample

/// Compares sketches with the renders of the original HYPE_processing examples
/// on https://www.hypeframework.io, at the same frame.
///
/// The images are not part of this repository. To run this test, save them as
/// `1.png`, `2.png`, … in a folder and set `TEST_RUNNER_HYPE_REFERENCE_DIR` to
/// its path when calling `xcodebuild test`. Renders are written next to them.
@MainActor
struct OriginalComparisonTests {
    private nonisolated static let referenceDirectory = ProcessInfo.processInfo.environment["HYPE_REFERENCE_DIR"]

    // 003 is left out: it depends on how the mouse was moved.
    @Test(.enabled(if: referenceDirectory != nil), arguments: zip(
        [1, 2, 4, 5, 6, 7, 8],
        [380, 380, 340, 220, 140, 380, 340]
    ))
    func matchesOriginal(number: Int, frame: Int) throws {
        let folder = URL(filePath: try #require(Self.referenceDirectory))
        let sketch = Catalog.sections[0].examples[number - 1].makeSketch()
        let size = CGSize(width: 900, height: 900)
        let render = try #require(HRenderer.snapshot(of: sketch, size: size, frames: frame))
        try UIImage(cgImage: render).pngData()?.write(to: folder.appending(path: "\(number)-swift.png"))

        let reference = try #require(UIImage(contentsOfFile: folder.appending(path: "\(number).png").path)?.cgImage)
        let (a, b) = (try pixels(render), try pixels(reference))
        try #require(a.count == b.count)

        // The two renderers soften edges differently, so a pixel only counts as misplaced
        // when its color is outside the range of the original's pixels right around it.
        var misplaced = 0
        // The guide lines through the center are nothing but edge, so they are skipped.
        let guide = 449...450
        for y in 1..<899 where !guide.contains(y) {
            for x in 1..<899 where !guide.contains(x) && !hasMatch(a, b, x, y) { misplaced += 1 }
        }
        let share = Double(misplaced) / Double(896 * 896)
        print("HAttractor_00\(number): \(misplaced) misplaced pixels, \(share * 100)%")
        #expect(share < 0.001)
    }

    private func hasMatch(_ a: [UInt8], _ b: [UInt8], _ x: Int, _ y: Int) -> Bool {
        // The original blends edges in linear light, which makes them up to this much lighter.
        let tolerance = 70
        for channel in 0..<3 {
            var low = 255, high = 0
            for dy in -1...1 {
                for dx in -1...1 {
                    let value = Int(b[((y + dy) * 900 + x + dx) * 4 + channel])
                    low = min(low, value)
                    high = max(high, value)
                }
            }
            let value = Int(a[(y * 900 + x) * 4 + channel])
            if value < low - tolerance || value > high + tolerance { return false }
        }
        return true
    }

    private func pixels(_ image: CGImage) throws -> [UInt8] {
        var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let context = try #require(CGContext(
            data: &bytes, width: image.width, height: image.height, bitsPerComponent: 8,
            bytesPerRow: image.width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return bytes
    }
}
