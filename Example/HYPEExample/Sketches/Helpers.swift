import CoreGraphics
import HYPE_Swift

/// The stage and colors that the original HYPE examples share.
class ExampleSketch: HSketch {
    let backgroundColor = HColor(hex: 0x242424)
    let assetColor = HColor(hex: 0xECECEC)

    override var stageSize: CGSize? { CGSize(width: 900, height: 900) }

    func makeRect(size: Float, at position: HVector) -> HRect {
        let rect = HRect(size: size, cornerRadius: 6)
        rect.fill = assetColor
        rect.stroke = nil
        rect.anchor = .center
        rect.position = position
        return rect
    }

    func makeBox(size: Float, at position: HVector) -> HBox {
        let box = HBox(size: size)
        box.fill = assetColor
        box.stroke = nil
        box.position = position
        return box
    }

    /// Lines through the center of the stage.
    func drawGuides(in g: HGraphics, color: HColor = HColor(hex: 0x666666)) {
        g.line(from: [0, height / 2, 0], to: [width, height / 2, 0], stroke: HStroke(color))
        g.line(from: [width / 2, 0, 0], to: [width / 2, height, 0], stroke: HStroke(color))
    }

    /// Lines through the center of the stage: x red, y green, z blue.
    func drawAxes(in g: HGraphics) {
        let (x, y) = (width / 2, height / 2)
        g.line(from: [0, y, 0], to: [width, y, 0], stroke: HStroke(.red))
        g.line(from: [x, 0, 0], to: [x, height, 0], stroke: HStroke(.green))
        g.line(from: [x, y, -450], to: [x, y, 450], stroke: HStroke(.blue))
    }

    /// Turns the stage around the vertical line through its center.
    func rotateStage(_ g: HGraphics, degrees: Float) {
        g.translate(x: width / 2, y: height / 2)
        g.rotateY(degrees: degrees)
        g.translate(x: -width / 2, y: -height / 2)
    }
}
