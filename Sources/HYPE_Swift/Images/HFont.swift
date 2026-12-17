import CoreGraphics
import CoreText
import Foundation
import simd

/// A font for ``HText`` and ``HGraphics/text(_:x:y:size:font:isCentered:fill:opacity:)``.
///
/// It has no size of its own; that belongs to the text.
public final class HFont {
    /// The standard font for text without a font.
    public static var system: HFont { HFont(name: "Helvetica") }

    public let name: String
    /// The space below the baseline, as a share of the font size.
    public let descent: Float
    private let font: CTFont
    private let storage: Storage

    /// Letters are kept, so that text with the same font shares them.
    private final class Storage: @unchecked Sendable {
        private let lock = NSLock()
        private var glyphs: [String: HOutline] = [:]

        func outline(_ key: String, make: () -> HOutline) -> HOutline {
            lock.withLock {
                if let outline = glyphs[key] { return outline }
                let outline = make()
                glyphs[key] = outline
                return outline
            }
        }
    }

    private static let systemStorage = Storage()
    /// Letters are laid out this large, and scaled from there.
    private static let unit: CGFloat = 1000

    private init(_ font: CTFont, storage: Storage) {
        self.font = font
        self.storage = storage
        name = CTFontCopyPostScriptName(font) as String
        descent = Float(CTFontGetDescent(font) / Self.unit)
    }

    /// Creates a font from the name of one that is installed or registered. Falls back to another if there is none.
    public convenience init(name: String) {
        self.init(CTFontCreateWithName(name as CFString, Self.unit, nil), storage: name == "Helvetica" ? Self.systemStorage : Storage())
    }

    /// Loads a `.ttf` or `.otf` file.
    public convenience init?(contentsOf url: URL) {
        guard let descriptors = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor],
              let first = descriptors.first else { return nil }
        self.init(CTFontCreateWithFontDescriptor(first, Self.unit, nil), storage: Storage())
    }

    struct Glyph {
        let outline: HOutline
        let x: Float
    }

    struct Line {
        let glyphs: [Glyph]
        let width: Float
    }

    /// The letters of a line of text, for a font size of 1. Its baseline starts at (0, 0).
    func line(_ string: String) -> Line {
        let attributed = NSAttributedString(string: string, attributes: [
            NSAttributedString.Key(kCTFontAttributeName as String): font
        ])
        let line = CTLineCreateWithAttributedString(attributed)
        var glyphs: [Glyph] = []
        for run in CTLineGetGlyphRuns(line) as? [CTRun] ?? [] {
            let count = CTRunGetGlyphCount(run)
            var ids = [CGGlyph](repeating: 0, count: count)
            var positions = [CGPoint](repeating: .zero, count: count)
            CTRunGetGlyphs(run, CFRange(), &ids)
            CTRunGetPositions(run, CFRange(), &positions)
            // Letters the font does not have come from another one.
            let attributes = CTRunGetAttributes(run) as NSDictionary
            let runFont = attributes[kCTFontAttributeName as String].map { $0 as! CTFont } ?? font
            let runName = CTFontCopyPostScriptName(runFont) as String
            for (id, position) in zip(ids, positions) {
                let outline = storage.outline("\(runName)/\(id)") {
                    var flip = CGAffineTransform(scaleX: 1 / Self.unit, y: -1 / Self.unit)
                    let path = CTFontCreatePathForGlyph(runFont, id, &flip)
                    return path.map { HOutline(cgPath: $0, curveDetail: 8) } ?? HOutline(contours: [])
                }
                glyphs.append(Glyph(outline: outline, x: Float(position.x / Self.unit)))
            }
        }
        let width = CTLineGetTypographicBounds(line, nil, nil, nil)
        return Line(glyphs: glyphs, width: Float(width / Self.unit))
    }
}
