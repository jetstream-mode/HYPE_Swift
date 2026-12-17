import SwiftUI

/// The HYPE classes, each with its examples.
struct CatalogView: View {
    @State private var search = ""

    private var sections: [ExampleSection] {
        search.isEmpty ? Catalog.sections : Catalog.sections.filter { $0.name.localizedStandardContains(search) }
    }

    var body: some View {
        NavigationStack {
            List(sections) { section in
                NavigationLink {
                    SectionView(section: section)
                } label: {
                    LabeledContent(section.name, value: section.examples.count, format: .number)
                }
            }
            .navigationTitle("HYPE_Swift")
            .searchable(text: $search)
            .autocorrectionDisabled()
        }
    }
}

/// The examples for one class.
private struct SectionView: View {
    let section: ExampleSection

    var body: some View {
        List(section.examples) { example in
            NavigationLink {
                ExampleView(example: example)
            } label: {
                VStack(alignment: .leading) {
                    Text(example.name)
                    Text(example.summary)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle(section.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    CatalogView()
}
