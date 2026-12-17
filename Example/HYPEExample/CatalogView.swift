import SwiftUI

struct CatalogView: View {
    var body: some View {
        NavigationStack {
            List(Catalog.sections) { section in
                Section(section.name) {
                    ForEach(section.examples) { example in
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
                }
                .textCase(nil)
            }
            .navigationTitle("HYPE_Swift")
        }
    }
}

#Preview {
    CatalogView()
}
