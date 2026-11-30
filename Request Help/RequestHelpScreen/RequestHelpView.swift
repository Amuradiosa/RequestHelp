import SwiftUI

/// One layout for every state; only the button changes.
struct RequestHelpView: View {
    @Bindable var viewModel: RequestHelpViewModel

    var body: some View {
        // Scrolls, so long translations and the largest Dynamic Type sizes are never cut off.
        ScrollView {
            VStack(spacing: 16) {
                Image(systemName: viewModel.isUnavailable ? "exclamationmark.circle" : "questionmark.circle")
                    .font(.largeTitle)
                    .accessibilityHidden(true)
                if let title = viewModel.title {
                    Text(title)
                        .font(.title2.bold())
                        .accessibilityAddTraits(.isHeader)
                }
                if let message = viewModel.message {
                    Text(message)
                }
                if let buttonTitle = viewModel.buttonTitle {
                    Button {
                        Task { await viewModel.buttonTapped() }
                    } label: {
                        Text(buttonTitle)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .multilineTextAlignment(.center)
            .padding()
        }
        .sheet(isPresented: $viewModel.isShowingInstallSheet) {
            InstallSheetView(viewModel: viewModel)
        }
        .fullScreenCover(isPresented: $viewModel.isShowingHelpPage) {
            if let url = viewModel.helpPageURL {
                HelpPageView(url: url) { viewModel.isShowingHelpPage = false }
                    .ignoresSafeArea()
            }
        }
    }
}

#Preview {
    RequestHelpView(viewModel: RequestHelpViewModel(config: BundledConfig.load()!))
}
