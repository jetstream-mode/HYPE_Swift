import HYPE_Swift

/// The shapes and their styles.
final class Basics001: ExampleSketch {
    private lazy var m = width / 5
    private let d1 = HRect()
    private let d2 = HRect(cornerRadius: 10)
    private let d3 = HRect(cornerRadius: 10)
    private let d4 = HRect(cornerRadius: 10)
    private let d5 = HRect(width: 50, height: 100, cornerRadius: 10)
    private let d6 = HRect(width: 150, height: 100, cornerRadius: 10)
    private let d7 = HRect(width: 100, height: 100, cornerRadius: 10)
    private let d8 = HRect(cornerRadius: 10)
    private let d9 = HRect(size: 100, cornerRadius: 10)
    private let d10 = HRect(size: 100, cornerRadius: 10)
    private let d11 = HRect(size: 100, cornerRadius: 10)
    private let d12 = HRect(size: 100, cornerRadius: 10)
    private let d13 = HRect(size: 100, cornerRadius: 10)
    private let d16 = HRect(size: 100, cornerRadius: 10)
    private let d14 = HEllipse(radius: 50)
    private let d15 = HEllipse(radius: 50)

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0xECECEC)
        d1.position = [m * 1 - 50, m * 1 - 50, 0]
        d2.stroke = nil
        d2.fill = HColor(hex: 0xECECEC)
        d2.position = [m * 2 - 50, m * 1 - 50, 0]
        d3.stroke = nil
        d3.fill = HColor(hex: 0xECECEC)
        d3.anchor = .center
        d3.rotation.z = 45
        d3.position = [m * 3, m * 1, 0]
        d4.stroke = nil
        d4.fill = HColor(gray: 236 / 255)
        d4.position = [m * 4 - 50, m * 1 - 50, 0]
        d5.stroke = nil
        d5.fill = HColor(hex: 0xECECEC)
        d5.anchor = .center
        d5.position = [m * 1, m * 2, 0]
        d6.stroke = HStroke(HColor(hex: 0x666666), width: 3)
        d6.fill = HColor(hex: 0xECECEC)
        d6.anchor = .center
        d6.position = [m * 2, m * 2, 0]
        d7.stroke = nil
        d7.fill = HColor(hex: 0xECECEC)
        d7.anchor = .center
        d7.position = [m * 3, m * 2, 0]
        d7.isHidden = true
        d8.stroke = nil
        d8.fill = HColor(hex: 0xFF3300)
        d8.anchor = .center
        d8.position = [m * 4, m * 2, 0]
        d9.stroke = HStroke(.black, width: 6)
        d9.fill = HColor(hex: 0xECECEC)
        d9.anchor = .center
        d9.position = [m * 1, m * 3, 0]
        d9.alpha = 100 / 255
        d10.stroke = HStroke(HColor(hex: 0x000000, alpha: 150 / 255), width: 6)
        d10.fill = HColor(hex: 0xECECEC, alpha: 50 / 255)
        d10.anchor = .center
        d10.position = [m * 2, m * 3, 0]
        d11.stroke = HStroke(HColor(hex: 0x000000, alpha: 100 / 255), width: 6)
        d11.fill = HColor(hex: 0xECECEC)
        d11.anchor = .center
        d11.position = [m * 3, m * 3, 0]
        d12.stroke = nil
        d12.fill = HColor(hex: 0xFF6600)
        d12.anchor = .center
        d12.position = [m * 4, m * 3, 0]
        d13.stroke = HStroke(HColor(hex: 0xECECEC), width: 6)
        d13.fill = nil
        d13.anchor = .center
        d13.position = [m * 1, m * 4, 0]
        d14.stroke = nil
        d14.fill = HColor(hex: 0xECECEC)
        d14.anchor = .center
        d14.position = [m * 2, m * 4, 0]
        d15.stroke = HStroke(HColor(hex: 0xECECEC))
        d15.fill = nil
        d15.anchor = .center
        d15.position = [m * 3, m * 4, 0]
        d16.stroke = nil
        d16.fill = HColor(hex: 0xFF9900)
        d16.anchor = .center
        d16.position = [m * 4, m * 4, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        for shape in [d1, d2, d3, d4, d5, d6, d7, d8, d9, d10, d11, d12, d13, d14, d15, d16] { shape.draw(in: g) }
    }
}
