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
                    Button {
                        model.selectOlderRefreshFinishesLast()
                    } label: {
                        Label("Older refresh finishes last (v8 after 1 s, v6 after 3 s)",
                              systemImage: model.isOlderRefreshFinishesLastSelected ? "largecircle.fill.circle" : "circle")
                    }
                }
                Section("Log") {
                    ForEach(EventLog.shared.entries.indices, id: \.self) { index in
                        Text(EventLog.shared.entries[index])
                    }
                }
            }
            // Stays at the bottom of the screen while the list scrolls.
            .safeAreaInset(edge: .bottom) {
                Button {
                    Task {
                        if let config = await model.currentConfig() {
                            requestHelp = RequestHelpViewModel(config: config)
                        }
                    }
                } label: {
                    Text("Open Request help")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .padding()
                .background(.bar)
            }
            // Starts the refresh without waiting for it, so pulling twice quickly gives two overlapping refreshes.
            .refreshable { Task { await model.refresh() } }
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
