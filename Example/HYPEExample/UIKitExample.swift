import HYPE_Swift
import SwiftUI
import UIKit

/// A sketch in UIKit: add a `HYPEUIView` like any other view.
final class SketchViewController: UIViewController {
    private let sketch: HSketch
    private let frameRateLabel = UILabel()

    init(sketch: HSketch) {
        self.sketch = sketch
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        let hypeView = HYPEUIView(sketch: sketch)
        hypeView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(hypeView)

        frameRateLabel.font = .monospacedDigitSystemFont(ofSize: 12, weight: .regular)
        frameRateLabel.textColor = .white
        frameRateLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(frameRateLabel)

        NSLayoutConstraint.activate([
            hypeView.topAnchor.constraint(equalTo: view.topAnchor),
            hypeView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            hypeView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hypeView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            frameRateLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            frameRateLabel.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16)
        ])
    }

    private var labelTask: Task<Void, Never>?

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        labelTask = Task { [weak self] in
            while !Task.isCancelled, let self {
                frameRateLabel.text = "FPS: \(Int(sketch.frameRate.rounded()))"
                try? await Task.sleep(for: .seconds(0.5))
            }
        }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        labelTask?.cancel()
    }
}

/// Only here because the rest of this app is SwiftUI. In a UIKit app you
/// would push or present `SketchViewController` directly.
struct UIKitExample: UIViewControllerRepresentable {
    let sketch: HSketch

    func makeUIViewController(context: Context) -> SketchViewController {
        SketchViewController(sketch: sketch)
    }

    func updateUIViewController(_ controller: SketchViewController, context: Context) {}
}
