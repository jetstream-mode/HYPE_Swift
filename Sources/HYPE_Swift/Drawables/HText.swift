/// A line of text.
public final class HText: HDrawable {
    public var text: String { didSet { updateMetrics() } }
    public var font: HFont { didSet { updateMetrics() } }

    /// The size of the letters. It is the same as the ``HDrawable/height``.
    public var fontSize: Float {
        get { height }
        set { resize(to: newValue) }
    }

    private var line: HFont.Line

    /// Creates black text. Its width follows from the text.
    public init(_ text: String, size: Float = 16, font: HFont = .system) {
        self.text = text
        self.font = font
        line = font.line(text)
        super.init(width: line.width * size, height: size)
        fill = .black
        stroke = nil
    }

    /// Changes the size of the letters.
    public override func resize(to size: Float) {
        resize(width: line.width * size, height: size)
    }

    private func updateMetrics() {
        line = font.line(text)
        resize(to: height)
    }

    public override func copy() -> HText {
        let copy = HText(text, font: font)
        copy.copyProperties(from: self)
        return copy
    }

    private var baseline: Float { height * (1 - font.descent) }

    public override func containsLocal(x: Float, y: Float) -> Bool {
        guard height != 0 else { return false }
        let point = SIMD2(x * (line.width * height / (width == 0 ? 1 : width)), y - baseline) / height
        return line.glyphs.contains { $0.outline.contains([point.x - $0.x, point.y]) }
    }

    public override func drawShape(in g: HGraphics, opacity: Float) {
        guard line.width > 0 else { return }
        g.push()
        g.translate(x: -anchorOffset.x, y: -anchorOffset.y + baseline)
        let factors = HVector(width / line.width, height, 1)
        for glyph in line.glyphs {
            let offset = HVector(glyph.x * factors.x, 0, 0)
            if let fill {
                g.push()
                g.translate(offset)
                g.scale(factors)
                g.draw(glyph.outline.fillGeometry, color: fill, opacity: opacity)
                g.pop()
            }
            if let stroke {
                g.strokeOutline(glyph.outline, stroke: stroke, opacity: opacity, scaledBy: factors, offset: offset)
            }
        }
        g.pop()
    }
}
