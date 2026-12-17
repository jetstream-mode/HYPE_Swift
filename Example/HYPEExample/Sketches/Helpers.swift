import CoreGraphics
import Foundation
import HYPE_Swift

/// The stage, colors, files and guide lines that the original HYPE examples share.
class ExampleSketch: HSketch {
    var backgroundColor: HColor { HColor(hex: 0x242424) }
    let assetColor = HColor(hex: 0xECECEC)

    override var stageSize: CGSize? { CGSize(width: 900, height: 900) }

    var centerX: Float { width / 2 }
    var centerY: Float { height / 2 }

    // MARK: Files that come with the app

    func bitmap(_ name: String) -> HBitmap {
        HBitmap(named: name, in: .main)!
    }

    func svg(_ name: String) -> HSVG {
        HSVG(contentsOf: url(name))!
    }

    func font(_ name: String) -> HFont {
        HFont(contentsOf: url(name))!
    }

    private func url(_ name: String) -> URL {
        Bundle.main.url(forResource: name, withExtension: nil)!
    }

    // MARK: Shapes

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

    // MARK: Guides

    /// Lines through the center of the stage.
    func drawGuides(color: HColor = HColor(hex: 0x666666)) {
        g.line(from: [0, centerY, 0], to: [width, centerY, 0], stroke: HStroke(color))
        g.line(from: [centerX, 0, 0], to: [centerX, height, 0], stroke: HStroke(color))
    }

    /// Lines through the center of the stage: x red, y green, z blue.
    func drawAxes() {
        g.line(from: [0, centerY, 0], to: [width, centerY, 0], stroke: HStroke(.red))
        g.line(from: [centerX, 0, 0], to: [centerX, height, 0], stroke: HStroke(.green))
        g.line(from: [centerX, centerY, -450], to: [centerX, centerY, 450], stroke: HStroke(.blue))
    }

    /// A circle around the center of the stage.
    func drawRing(radius: Float) {
        g.ellipse(
            center: [centerX, centerY, 0], width: radius * 2, height: radius * 2, fill: nil,
            stroke: HStroke(HColor(hex: 0x666666))
        )
    }

    /// A small ring that shows where a point is.
    func drawMarker(at point: HVector) {
        g.ellipse(
            center: point, width: 6, height: 6, fill: HColor(hex: 0x333333),
            stroke: HStroke(HColor(hex: 0x0095A8), width: 2)
        )
    }

    // MARK: Turning the stage

    /// Turns the stage around the vertical line through its center.
    func rotateStage(degrees: Float) {
        g.translate(x: centerX, y: centerY)
        g.rotateY(degrees: degrees)
        g.translate(x: -centerX, y: -centerY)
    }

    /// Turns the stage around its center, as far as the touch is from it.
    func rotateStageWithTouch() {
        g.translate(x: centerX, y: centerY)
        g.rotateX(degrees: HMath.map(touchLocation.y, from: 0, height, to: -180, 180))
        g.rotateY(degrees: HMath.map(touchLocation.x, from: 0, width, to: -180, 180))
        g.translate(x: -centerX, y: -centerY)
    }
}
