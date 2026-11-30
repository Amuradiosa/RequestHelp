import SwiftUI

/// Shown when the partner app isn't installed. All text comes from the config.
struct InstallSheetView: View {
    let viewModel: RequestHelpViewModel

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "arrow.down.circle")
                .font(.largeTitle)
            if let title = viewModel.installTitle {
                Text(title)
                    .font(.title2.bold())
            }
            if let message = viewModel.installMessage {
                Text(message)
            }
            if let button = viewModel.installButton {
                Button(button) {
                    Task { await viewModel.installTapped() }
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .multilineTextAlignment(.center)
        .padding()
    }
}
