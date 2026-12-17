/// A 3D box, with an optional image on each side.
public final class HBox: HDrawable3D {
    public enum Side: CaseIterable, Sendable {
        case front, back, top, bottom, left, right
    }

    /// The images on the sides of a box. Sides without one have a plain color.
    public struct Textures {
        private var textures: [Side: HTexture] = [:]

        public init() {}

        /// Puts the same image on all sides.
        public init(_ texture: HTexture) {
            for side in Side.allCases { textures[side] = texture }
        }

        public init(_ textures: [Side: HTexture]) {
            self.textures = textures
        }

        public subscript(side: Side) -> HTexture? {
            get { textures[side] }
            set { textures[side] = newValue }
        }

        public var isEmpty: Bool { textures.isEmpty }
    }

    public var textures = Textures()

    public override init(width: Float = 100, height: Float = 100, depth: Float = 100) {
        super.init(width: width, height: height, depth: depth)
    }

    /// Creates a cube.
    public convenience init(size: Float) {
        self.init(width: size, height: size, depth: size)
    }

    public override func copy() -> HBox {
        let copy = HBox()
        copy.copy3DProperties(from: self)
        copy.textures = textures
        return copy
    }

    public override func drawShape(in g: HGraphics, opacity: Float) {
        g.box(
            center: centerOffset, width: width, height: height, depth: depth, textures: textures,
            fill: fill, stroke: stroke, opacity: opacity
        )
    }
}
