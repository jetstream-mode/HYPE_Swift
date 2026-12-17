import CoreGraphics
import Foundation

/// A vector image, read from an SVG file, for ``HShape`` to show.
///
/// It understands groups, paths and the basic shapes, with their fills, strokes,
/// opacity and transforms. Gradients, text, masks and style sheets are left out.
public final class HSVG {
    public let width: Float
    public let height: Float

    /// One line or filled area.
    struct Part {
        var outline: HOutline
        var fill: HColor?
        var stroke: HStroke?
    }

    /// What is directly inside the `<svg>` element, each with all that is in it.
    let children: [[Part]]

    /// Loads an image from a file in the bundle, by its name without `.svg`.
    public convenience init?(named name: String, in bundle: Bundle = .main) {
        guard let url = bundle.url(forResource: name, withExtension: "svg") else { return nil }
        self.init(contentsOf: url)
    }

    public convenience init?(contentsOf url: URL) {
        guard let data = try? Data(contentsOf: url) else { return nil }
        self.init(data: data)
    }

    public init?(data: Data) {
        let reader = Reader()
        let parser = XMLParser(data: data)
        parser.delegate = reader
        guard parser.parse(), let size = reader.size, size.width > 0, size.height > 0 else { return nil }
        width = Float(size.width)
        height = Float(size.height)
        children = reader.children
    }
}

private final class Reader: NSObject, XMLParserDelegate {
    private struct Style {
        var fill: HColor? = .black
        var stroke: HColor?
        var strokeWidth: Float = 1
        var opacity: Float = 1
        var fillOpacity: Float = 1
        var strokeOpacity: Float = 1
        var transform = CGAffineTransform.identity
    }

    var size: CGSize?
    var children: [[HSVG.Part]] = []
    private var styles = [Style()]
    private var depth = 0
    private var definitionsDepth: Int?
    private static let hidden: Set = ["defs", "clipPath", "mask", "symbol", "pattern", "linearGradient", "radialGradient"]

    func parser(
        _ parser: XMLParser, didStartElement name: String, namespaceURI: String?, qualifiedName: String?,
        attributes given: [String: String] = [:]
    ) {
        depth += 1
        var attributes = given
        for declaration in given["style"]?.split(separator: ";") ?? [] {
            let pair = declaration.split(separator: ":", maxSplits: 1).map { $0.trimmingCharacters(in: .whitespaces) }
            if pair.count == 2 { attributes[pair[0]] = pair[1] }
        }
        let style = updated(styles[styles.count - 1], with: attributes)
        styles.append(style)
        if definitionsDepth == nil, Self.hidden.contains(name) { definitionsDepth = depth }
        // Processing counts the definitions as an element, so indexes mean the same here.
        if name == "defs", depth == 2 { children.append([]) }
        guard definitionsDepth == nil else { return }

        func number(_ key: String) -> CGFloat { CGFloat(Self.number(attributes[key]) ?? 0) }
        if name == "svg" {
            guard size == nil else { return }
            let box = SVGNumbers(attributes["viewBox"] ?? "").all()
            if box.count == 4 {
                size = CGSize(width: box[2], height: box[3])
                styles[styles.count - 1].transform = CGAffineTransform(translationX: -box[0], y: -box[1])
            } else {
                size = CGSize(width: number("width"), height: number("height"))
            }
            return
        }
        if depth == 2 { children.append([]) }

        let path = CGMutablePath()
        switch name {
        case "path":
            path.addPath(SVGPath.parse(attributes["d"] ?? ""))
        case "rect":
            let frame = CGRect(x: number("x"), y: number("y"), width: number("width"), height: number("height"))
            let rx = attributes["rx"] == nil ? number("ry") : number("rx")
            let ry = attributes["ry"] == nil ? rx : number("ry")
            path.addRoundedRect(in: frame, cornerWidth: min(rx, frame.width / 2), cornerHeight: min(ry, frame.height / 2))
        case "circle", "ellipse":
            let (rx, ry) = name == "circle" ? (number("r"), number("r")) : (number("rx"), number("ry"))
            path.addEllipse(in: CGRect(x: number("cx") - rx, y: number("cy") - ry, width: rx * 2, height: ry * 2))
        case "line":
            path.move(to: CGPoint(x: number("x1"), y: number("y1")))
            path.addLine(to: CGPoint(x: number("x2"), y: number("y2")))
        case "polygon", "polyline":
            let numbers = SVGNumbers(attributes["points"] ?? "").all()
            path.addLines(between: stride(from: 0, to: numbers.count - 1, by: 2).map { CGPoint(x: numbers[$0], y: numbers[$0 + 1]) })
            if name == "polygon" { path.closeSubpath() }
        default:
            return
        }
        guard !path.isEmpty, !children.isEmpty else { return }
        var transform = style.transform
        let scale = Float(abs(transform.a * transform.d - transform.b * transform.c).squareRoot())
        children[children.count - 1].append(HSVG.Part(
            outline: HOutline(cgPath: path.copy(using: &transform) ?? path),
            fill: name == "line" ? nil : style.fill.map { $0.opacity($0.alpha * style.fillOpacity * style.opacity) },
            stroke: style.stroke.map {
                HStroke($0.opacity($0.alpha * style.strokeOpacity * style.opacity), width: style.strokeWidth * scale)
            }
        ))
    }

    func parser(_ parser: XMLParser, didEndElement name: String, namespaceURI: String?, qualifiedName: String?) {
        if definitionsDepth == depth { definitionsDepth = nil }
        if depth == 2, name != "defs", children.last?.isEmpty == true { children.removeLast() }
        depth -= 1
        styles.removeLast()
    }

    private static func number(_ text: String?) -> Float? {
        text.flatMap { SVGNumbers($0).all().first }.map { Float($0) }
    }

    private func updated(_ style: Style, with attributes: [String: String]) -> Style {
        var style = style
        if let value = attributes["fill"], value != "inherit" { style.fill = Self.color(value) }
        if let value = attributes["stroke"], value != "inherit" { style.stroke = Self.color(value) }
        if let value = Self.number(attributes["stroke-width"]) { style.strokeWidth = value }
        if let value = Self.number(attributes["opacity"]) { style.opacity *= value }
        if let value = Self.number(attributes["fill-opacity"]) { style.fillOpacity = value }
        if let value = Self.number(attributes["stroke-opacity"]) { style.strokeOpacity = value }
        if let value = attributes["transform"] { style.transform = Self.transform(value).concatenating(style.transform) }
        return style
    }

    private static func color(_ text: String) -> HColor? {
        let names: [String: UInt32] = [
            "black": 0, "white": 0xFFFFFF, "red": 0xFF0000, "green": 0x008000, "blue": 0x0000FF, "yellow": 0xFFFF00,
            "orange": 0xFFA500, "gray": 0x808080, "grey": 0x808080, "silver": 0xC0C0C0, "cyan": 0x00FFFF, "magenta": 0xFF00FF
        ]
        if text.hasPrefix("#") {
            var digits = String(text.dropFirst())
            if digits.count == 3 { digits = digits.map { "\($0)\($0)" }.joined() }
            return UInt32(digits, radix: 16).map { HColor(hex: $0) }
        }
        if text.hasPrefix("rgb") {
            let parts = SVGNumbers(text).all().map { Float($0) / (text.contains("%") ? 100 : 255) }
            return parts.count >= 3 ? HColor(red: parts[0], green: parts[1], blue: parts[2]) : nil
        }
        return names[text.lowercased()].map { HColor(hex: $0) }
    }

    private static func transform(_ text: String) -> CGAffineTransform {
        var result = CGAffineTransform.identity
        for call in text.split(separator: ")") {
            let parts = call.split(separator: "(", maxSplits: 1)
            guard parts.count == 2 else { continue }
            let n = SVGNumbers(String(parts[1])).all()
            func value(_ index: Int, or other: CGFloat = 0) -> CGFloat { index < n.count ? n[index] : other }
            let next: CGAffineTransform
            switch parts[0].trimmingCharacters(in: CharacterSet(charactersIn: ", \n\t")) {
            case "translate": next = CGAffineTransform(translationX: value(0), y: value(1))
            case "scale": next = CGAffineTransform(scaleX: value(0, or: 1), y: value(1, or: value(0, or: 1)))
            case "rotate":
                next = CGAffineTransform(translationX: value(1), y: value(2))
                    .rotated(by: value(0) * .pi / 180).translatedBy(x: -value(1), y: -value(2))
            case "matrix" where n.count == 6: next = CGAffineTransform(n[0], n[1], n[2], n[3], n[4], n[5])
            case "skewX": next = CGAffineTransform(1, 0, tan(value(0) * .pi / 180), 1, 0, 0)
            case "skewY": next = CGAffineTransform(1, tan(value(0) * .pi / 180), 0, 1, 0, 0)
            default: continue
            }
            result = next.concatenating(result)
        }
        return result
    }
}

/// Reads the numbers of an attribute, which may follow each other without spaces, as in `1.5.5-3`.
private struct SVGNumbers {
    private let characters: [UInt8]
    private var index = 0

    init(_ text: String) {
        characters = Array(text.utf8)
    }

    private func isDigit(_ i: Int) -> Bool { i < characters.count && (48...57).contains(characters[i]) }

    /// The next letter, if that comes before the next number.
    mutating func command() -> Character? {
        while index < characters.count {
            let c = characters[index]
            if isDigit(index) || c == 43 || c == 45 || c == 46 { return nil }
            index += 1
            if (65...90).contains(c) || (97...122).contains(c) { return Character(UnicodeScalar(c)) }
        }
        return nil
    }

    mutating func number() -> CGFloat? {
        while index < characters.count, !isDigit(index), ![43, 45, 46].contains(characters[index]) {
            let c = characters[index]
            if (65...90).contains(c) || (97...122).contains(c) { return nil }
            index += 1
        }
        let start = index
        if index < characters.count, characters[index] == 43 || characters[index] == 45 { index += 1 }
        while isDigit(index) { index += 1 }
        if index < characters.count, characters[index] == 46 {
            index += 1
            while isDigit(index) { index += 1 }
        }
        if index < characters.count, characters[index] == 101 || characters[index] == 69 {
            let signed = index + 1 < characters.count && (characters[index + 1] == 43 || characters[index + 1] == 45)
            if isDigit(index + (signed ? 2 : 1)) {
                index += signed ? 2 : 1
                while isDigit(index) { index += 1 }
            }
        }
        guard index > start else { return nil }
        return Double(String(decoding: characters[start..<index], as: UTF8.self)).map { CGFloat($0) }
    }

    /// A 0 or 1 of an arc, which may touch the next number.
    mutating func flag() -> Bool? {
        while index < characters.count, characters[index] == 32 || characters[index] == 44 || characters[index] < 32 { index += 1 }
        guard index < characters.count, characters[index] == 48 || characters[index] == 49 else { return nil }
        defer { index += 1 }
        return characters[index] == 49
    }

    func all() -> [CGFloat] {
        var copy = self
        var result: [CGFloat] = []
        while copy.index < copy.characters.count {
            if let number = copy.number() { result.append(number) } else { copy.index += 1 }
        }
        return result
    }
}

private enum SVGPath {
    static func parse(_ text: String) -> CGPath {
        let path = CGMutablePath()
        var reader = SVGNumbers(text)
        var command: Character = "M"
        var (current, start) = (CGPoint.zero, CGPoint.zero)
        var lastControl: (point: CGPoint, isCubic: Bool)?

        while true {
            let isNew: Bool
            if let next = reader.command() { (command, isNew) = (next, true) } else { isNew = false }
            let relative = command.isLowercase
            func point() -> CGPoint? {
                guard let x = reader.number(), let y = reader.number() else { return nil }
                return relative ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
            }
            func reflected(cubic: Bool) -> CGPoint {
                guard let lastControl, lastControl.isCubic == cubic else { return current }
                return CGPoint(x: 2 * current.x - lastControl.point.x, y: 2 * current.y - lastControl.point.y)
            }
            var control: (CGPoint, Bool)?
            switch command.lowercased() {
            case "z":
                guard isNew else { return path }
                if !path.isEmpty { path.closeSubpath() }
                current = start
            case "m":
                guard let p = point() else { return path }
                path.move(to: p)
                (current, start) = (p, p)
                command = relative ? "l" : "L"  // more points are lines
            case "l":
                guard let p = point() else { return path }
                path.addLine(to: p)
                current = p
            case "h":
                guard let x = reader.number() else { return path }
                current.x = relative ? current.x + x : x
                path.addLine(to: current)
            case "v":
                guard let y = reader.number() else { return path }
                current.y = relative ? current.y + y : y
                path.addLine(to: current)
            case "c", "s":
                guard let a = command.lowercased() == "c" ? point() : reflected(cubic: true),
                      let b = point(), let p = point() else { return path }
                path.addCurve(to: p, control1: a, control2: b)
                (current, control) = (p, (b, true))
            case "q", "t":
                guard let a = command.lowercased() == "q" ? point() : reflected(cubic: false), let p = point() else { return path }
                path.addQuadCurve(to: p, control: a)
                (current, control) = (p, (a, false))
            case "a":
                guard let rx = reader.number(), let ry = reader.number(), let angle = reader.number(),
                      let isLarge = reader.flag(), let isClockwise = reader.flag(), let p = point() else { return path }
                addArc(to: path, from: current, p, rx: rx, ry: ry, angle: angle, isLarge: isLarge, isClockwise: isClockwise)
                current = p
            default:
                return path
            }
            lastControl = control.map { (point: $0.0, isCubic: $0.1) }
        }
    }

    /// Follows the steps in the SVG specification for finding the center of an arc.
    private static func addArc(
        to path: CGMutablePath, from a: CGPoint, _ b: CGPoint, rx: CGFloat, ry: CGFloat, angle: CGFloat,
        isLarge: Bool, isClockwise: Bool
    ) {
        var (rx, ry) = (abs(rx), abs(ry))
        guard a != b else { return }
        guard rx > 0, ry > 0 else { return path.addLine(to: b) }
        let phi = angle * .pi / 180
        let (dx, dy) = ((a.x - b.x) / 2, (a.y - b.y) / 2)
        let x = cos(phi) * dx + sin(phi) * dy
        let y = -sin(phi) * dx + cos(phi) * dy
        let excess = x * x / (rx * rx) + y * y / (ry * ry)
        if excess > 1 {
            rx *= excess.squareRoot()
            ry *= excess.squareRoot()
        }
        let (top, bottom) = (rx * rx * ry * ry - rx * rx * y * y - ry * ry * x * x, rx * rx * y * y + ry * ry * x * x)
        let factor = (isLarge == isClockwise ? -1 : 1) * max(top / bottom, 0).squareRoot()
        let (cx, cy) = (factor * rx * y / ry, -factor * ry * x / rx)
        let transform = CGAffineTransform(translationX: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
            .rotated(by: phi).translatedBy(x: cx, y: cy).scaledBy(x: rx, y: ry)
        let start = atan2((y - cy) / ry, (x - cx) / rx)
        var sweep = atan2((-y - cy) / ry, (-x - cx) / rx) - start
        if isClockwise, sweep < 0 { sweep += 2 * .pi }
        if !isClockwise, sweep > 0 { sweep -= 2 * .pi }
        path.addRelativeArc(center: .zero, radius: 1, startAngle: start, delta: sweep, transform: transform)
    }
}
