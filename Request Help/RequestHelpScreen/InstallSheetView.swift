import SwiftUI

/// Shown when the partner app isn't installed. All text comes from the config.
struct InstallSheetView: View {
    let viewModel: RequestHelpViewModel

    var body: some View {
        // Scrolls, so long translations and the largest Dynamic Type sizes are never cut off.
        ScrollView {
            VStack(spacing: 16) {
                Image(systemName: "arrow.down.circle")
                    .font(.largeTitle)
                    .accessibilityHidden(true)
                if let title = viewModel.installTitle {
                    Text(title)
                        .font(.title2.bold())
                        .accessibilityAddTraits(.isHeader)
                }
                if let message = viewModel.installMessage {
                    Text(message)
                }
                if let button = viewModel.installButton {
                    Button {
                        Task { await viewModel.installTapped() }
                    } label: {
                        Text(button)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .multilineTextAlignment(.center)
            .padding()
        }
    }
}
