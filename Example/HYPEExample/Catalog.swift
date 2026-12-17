import HYPE_Swift

/// Every example in the app, grouped by the HYPE class it shows.
/// To add one, write a sketch and list it here.
@MainActor
enum Catalog {
    static let sections = [
        ExampleSection(name: "HAttractor", examples: [
            Example("HAttractor_001", "One force pulls a grid in") { HAttractor001() },
            Example("HAttractor_002", "One force pushes a grid away") { HAttractor002() },
            Example("HAttractor_003", "Drag to move the force") { HAttractor003() },
            Example("HAttractor_004", "Four forces") { HAttractor004() },
            Example("HAttractor_005", "Push and pull side by side") { HAttractor005() },
            Example("HAttractor_006", "A force in front of a 3D grid") { HAttractor006() },
            Example("HAttractor_007", "A circling force in 3D") { HAttractor007() },
            Example("HAttractor_008", "Eight forces on a cube of boxes") { HAttractor008() }
        ])
    ]
}

struct ExampleSection: Identifiable {
    let name: String
    let examples: [Example]
    var id: String { name }
}

struct Example: Identifiable {
    let name: String
    let summary: String
    let makeSketch: @MainActor () -> HSketch
    var id: String { name }

    init(_ name: String, _ summary: String, makeSketch: @escaping @MainActor () -> HSketch) {
        self.name = name
        self.summary = summary
        self.makeSketch = makeSketch
    }
}
