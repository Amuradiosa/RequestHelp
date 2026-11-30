import SwiftUI

/// Pick a config, pull to refresh, then open Request help.
struct DemoView: View {
    let model: DemoModel
    @State private var requestHelp: RequestHelpViewModel?

    var body: some View {
        NavigationStack {
            List {
                Section("Config") {
                    ForEach(DemoConfig.allCases, id: \.self) { config in
                        Button {
                            model.select(config)
                        } label: {
                            Label(config.title, systemImage: model.selected == config ? "largecircle.fill.circle" : "circle")
                        }
                    }
                }
                Section("Log") {
                    ForEach(model.log.indices, id: \.self) { index in
                        Text(model.log[index])
                    }
                }
                Section {
                    Button("Open Request help") {
                        Task {
                            if let config = await model.currentConfig() {
                                requestHelp = RequestHelpViewModel(config: config)
                            }
                        }
                    }
                }
            }
            .refreshable { await model.refresh() }
            .navigationTitle("Help Demo")
            .toolbar {
                if let version = model.appliedVersion {
                    Text("Applied v\(version)")
                }
            }
            .sheet(item: $requestHelp) { viewModel in
                RequestHelpView(viewModel: viewModel)
            }
        }
    }
}

extension RequestHelpViewModel: Identifiable {}
