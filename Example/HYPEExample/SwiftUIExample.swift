import HYPE_Swift
import SwiftUI

/// A sketch in SwiftUI: keep it in `@State` and hand it to `HYPEView`.
struct SwiftUIExample: View {
    @State private var sketch: HSketch

    init(sketch: HSketch) {
        _sketch = State(initialValue: sketch)
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            HYPEView(sketch)
                .ignoresSafeArea()

            TimelineView(.periodic(from: .now, by: 0.5)) { _ in
                Text("FPS: \(Int(sketch.frameRate.rounded()))")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.white)
            }
            .padding()
            .allowsHitTesting(false)
        }
    }
}
