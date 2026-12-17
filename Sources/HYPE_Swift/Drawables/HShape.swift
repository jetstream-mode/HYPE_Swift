/// A vector image. It stretches to any size and stays sharp.
public final class HShape: HDrawable {
    /// Whether to use ``HDrawable/fill`` and ``HDrawable/stroke`` in place of the colors of the image.
    public var overridesStyle = false

    public private(set) var svg: HSVG

    /// Colors for single children, by index, that go before everything else.
    private var childStyles: [Int: (fill: HColor?, stroke: HStroke?)] = [:]

    /// Creates a drawable with the size of the image.
    public init(_ svg: HSVG) {
        self.svg = svg
        super.init(width: svg.width, height: svg.height)
    }

    /// The number of elements directly inside the image.
    public var childCount: Int { svg.children.count }

    /// Gives one element of the image its own fill and stroke. The others keep theirs.
    public func setStyle(ofChild index: Int, fill: HColor?, stroke: HStroke?) {
        guard svg.children.indices.contains(index) else { return }
        childStyles[index] = (fill, stroke)
    }

    /// Asks a colorist for a color for every element of the image. What the colorist
    /// does not color gets the ``HDrawable/fill`` or ``HDrawable/stroke``.
    public func colorChildren(with colorist: some HColorist) {
        for index in svg.children.indices {
            let fill = colorist.parts.contains(.fill)
                ? colorist.color(at: position, base: self.fill ?? .white) ?? self.fill : self.fill
            let stroke = colorist.parts.contains(.stroke)
                ? HStroke(colorist.color(at: position, base: self.stroke?.color ?? .black) ?? .black, width: self.stroke?.width ?? 1)
                : self.stroke
            childStyles[index] = (fill, stroke)
        }
    }

    /// Takes back the colors of single elements.
    public func resetChildStyles() {
        childStyles.removeAll()
    }

    public func resetSize() {
        resize(width: svg.width, height: svg.height)
    }

    public override func copy() -> HShape {
        let copy = HShape(svg)
        copy.copyProperties(from: self)
        copy.overridesStyle = overridesStyle
        copy.childStyles = childStyles
        return copy
    }

    public override func drawShape(in g: HGraphics, opacity: Float) {
        guard width != 0, height != 0 else { return }
        g.push()
        g.translate(x: -anchorOffset.x, y: -anchorOffset.y)
        g.scale([width / svg.width, height / svg.height, 1])
        for (index, parts) in svg.children.enumerated() {
            let style = childStyles[index] ?? (overridesStyle ? (fill, stroke) : nil)
            for part in parts {
                let (fill, stroke) = style ?? (part.fill, part.stroke)
                g.path(part.outline, fill: fill, stroke: stroke, opacity: opacity)
            }
        }
        g.pop()
    }
}
