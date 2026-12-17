import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Saves frames of a sketch as PNG files.
///
///     let screenshot = HScreenshot(frames: 60...120, every: 10)
///     // at the end of draw():
///     screenshot.run(in: self)
public final class HScreenshot {
    /// The frames to save.
    public var frames: ClosedRange<Int>
    /// Saves one of so many frames.
    public var interval: Int
    /// Where the files go. It is created when needed.
    public var folder: URL
    /// What the file names start with. A number follows.
    public var name: String
    /// Called with every file that was saved.
    public var onSave: ((URL) -> Void)?

    /// Whether the last `run(in:)` saved the frame.
    public private(set) var isRecording = false
    private var count = 0
    private var runs = 0

    public init(
        frames: ClosedRange<Int> = 1...1, every interval: Int = 1,
        folder: URL = URL.documentsDirectory.appending(path: "output"), name: String = "frame_"
    ) {
        self.frames = frames
        self.interval = interval
        self.folder = folder
        self.name = name
    }

    /// Saves the current frame if it is one of those to save. Call it once a frame, from `draw()`.
    @MainActor
    public func run(in sketch: HSketch) {
        runs += 1
        isRecording = frames.contains(sketch.frameCount) && runs % max(interval, 1) == 0
        if isRecording { save(in: sketch) }
    }

    /// Saves the current frame, whichever it is. Call it from `draw()`.
    @MainActor
    public func save(in sketch: HSketch) {
        count += 1
        let url = folder.appending(path: name + String(format: "%05d", count) + ".png")
        let onSave = onSave
        sketch.g.capture { image in
            if Self.write(image, to: url) { onSave?(url) }
        }
    }

    private static func write(_ image: CGImage, to url: URL) -> Bool {
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        guard let file = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
            return false
        }
        CGImageDestinationAddImage(file, image, nil)
        return CGImageDestinationFinalize(file)
    }
}
