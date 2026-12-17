import SwiftUI

/// Shows a sketch in SwiftUI.
///
/// Keep the sketch in `@State`, so that it lives as long as your view does:
///
///     @State private var sketch = MySketch()
///     var body: some View { HYPEView(sketch) }
public struct HYPEView: UIViewRepresentable {
    private let sketch: HSketch

    public init(_ sketch: HSketch) {
        self.sketch = sketch
    }

    public func makeUIView(context: Context) -> HYPEUIView {
        HYPEUIView(sketch: sketch)
    }

    public func updateUIView(_ view: HYPEUIView, context: Context) {
        if view.sketch !== sketch { view.sketch = sketch }
    }
}
