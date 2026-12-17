import HYPE_Swift
import SwiftUI

/// Shows one example, with a choice of how it gets on screen.
struct ExampleView: View {
    private enum Framework: String, CaseIterable {
        case swiftUI = "SwiftUI"
        case uiKit = "UIKit"
    }

    let example: Example
    @State private var framework = Framework.swiftUI

    var body: some View {
        Group {
            switch framework {
            case .swiftUI: SwiftUIExample(sketch: example.makeSketch())
            case .uiKit: UIKitExample(sketch: example.makeSketch()).ignoresSafeArea()
            }
        }
        .safeAreaInset(edge: .bottom) {
            Picker("Shown with", selection: $framework) {
                ForEach(Framework.allCases, id: \.self) { Text($0.rawValue) }
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 320)
            .padding()
        }
        .navigationTitle(example.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .environment(\.colorScheme, .dark)
    }
}
