import Foundation
import Testing
import UIKit
@testable import HYPE_Swift
@testable import HYPEExample

/// Compares sketches with the renders of the original HYPE_processing examples
/// that are shown on https://www.hypeframework.io, at the same frame.
///
/// The images are not part of this repository. To run this test, clone
/// https://github.com/hype/hype_processing and set `TEST_RUNNER_HYPE_REFERENCE_DIR`
/// to the path of its `docs/images` when calling `xcodebuild test`. To look at the
/// renders, set `TEST_RUNNER_HYPE_RENDER_DIR` to a folder to write them to.
@MainActor
struct OriginalComparisonTests {
    private nonisolated static let referenceDirectory = directory("HYPE_REFERENCE_DIR")
    private nonisolated static let renderDirectory = directory("HYPE_RENDER_DIR")

    private nonisolated static func directory(_ variable: String) -> URL? {
        ProcessInfo.processInfo.environment[variable].map { URL(filePath: $0) }
    }

    /// The examples that look the same every time. The others use random numbers or the mouse.
    private static let repeatable: Set<String> = [
        "basics_000_methodChaining", "basics_001_drawingShapes", "basics_002_colorPresets", "basics_004_stylesChildren",
        "HAttractor_001", "HAttractor_002", "HAttractor_004", "HAttractor_005",
        "HAttractor_006", "HAttractor_007", "HAttractor_008",
        "HBox_010", "HBox_011", "HBox_012", "HBox_019",
        "HBox_020", "HBox_021",
        "HCanvas_004",
        "HCircleLayout_001", "HCircleLayout_002", "HCircleLayout_003", "HCircleLayout_006",
        "HCircleLayout_007",
        "HColorField_001", "HColorField_004", "HColorField_005",
        "HColorLightness_001", "HColorLightness_002", "HColorLightness_003",
        "HColorPool_004",
        "HColorTransform_001", "HColorTransform_002",
        "HCylinder_008", "HCylinder_009", "HCylinder_010", "HCylinder_011",
        "HEllipse_001", "HEllipse_002", "HEllipse_003", "HEllipse_004",
        "HEllipse_005", "HEllipse_006",
        "HGridLayout_001", "HGridLayout_002",
        "HImage_001", "HImage_002", "HImage_003", "HImage_004",
        "HOrbiter_001", "HOrbiter_002", "HOrbiter_006", "HOrbiter_008",
        "HOrbiter_009", "HOrbiter_010",
        "HOrbiter3D_001", "HOrbiter3D_002", "HOrbiter3D_003", "HOrbiter3D_004",
        "HOrbiter3D_006", "HOrbiter3D_007", "HOrbiter3D_008", "HOrbiter3D_011",
        "HOscillator_006", "HOscillator_007", "HOscillator_008", "HOscillator_009",
        "HOscillator_014",
        "HPath_001", "HPath_002", "HPath_003", "HPath_005",
        "HPath_006", "HPath_007",
        "HPixelColorist_001",
        "HPolarLayout_001", "HPolarLayout_002", "HPolarLayout_003", "HPolarLayout_004",
        "HPolarLayout_005", "HPolarLayout_008", "HPolarLayout_009",
        "HProximity_005", "HProximity_006",
        "HRect_001", "HRect_002", "HRect_003", "HRect_004",
        "HRect_005", "HRect_006", "HRect_007", "HRect_008",
        "HRect_009",
        "HRotate_001", "HRotate_002", "HRotate_003", "HRotate_004",
        "HShape_002",
        "HSphereLayout_012",
        "HSprite_001", "HSprite_002", "HSprite_003", "HSprite_004",
        "HText_001",
        "HTween_002", "HTween_003", "HTween_004", "HTween_005",
        "HTween_006", "HTween_010",
        "HVelocity_001"
    ]

    @Test(.enabled(if: referenceDirectory != nil), arguments: await MainActor.run { Catalog.sections.map(\.name) })
    func matchesOriginal(section name: String) throws {
        let references = try #require(Self.referenceDirectory)
        let section = try #require(Catalog.sections.first { $0.name == name })
        for example in section.examples {
            let folder = references.appending(path: "\(name)/\(example.name)")
            let file = try #require(try FileManager.default.contentsOfDirectory(atPath: folder.path).first { $0.hasSuffix(".png") })
            let frame = try #require(file.firstMatch(of: /_frame(\d+)\.png$/).flatMap { Int($0.1) })

            let size = CGSize(width: 900, height: 900)
            let render = try #require(HRenderer.snapshot(of: example.makeSketch(), size: size, frames: frame))
            if let directory = Self.renderDirectory {
                try UIImage(cgImage: render).pngData()?.write(to: directory.appending(path: "\(example.name).png"))
            }
            let reference = try #require(UIImage(contentsOfFile: folder.appending(path: file).path)?.cgImage)
            let share = try misplacedShare(render, reference)
            print("COMPARED \(example.name) frame \(frame): \(share * 100)% misplaced")
            if Self.repeatable.contains(example.name) { #expect(share < 0.004, "\(example.name)") }
        }
    }

    /// How many of the pixels are misplaced, from 0 to 1. The two renderers soften edges
    /// differently, so a pixel only counts as misplaced when its color is outside the range
    /// of the original's pixels right around it.
    private func misplacedShare(_ render: CGImage, _ reference: CGImage) throws -> Double {
        let (a, b) = (try pixels(render), try pixels(reference))
        try #require(a.count == b.count)
        var misplaced = 0
        // The guide lines through the center are nothing but edge, so they are skipped.
        let guide = 449...450
        for y in 1..<899 where !guide.contains(y) {
            for x in 1..<899 where !guide.contains(x) && !hasMatch(a, b, x, y) { misplaced += 1 }
        }
        return Double(misplaced) / Double(896 * 896)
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
