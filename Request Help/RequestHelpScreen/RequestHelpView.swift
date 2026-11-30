import SwiftUI

/// One layout for every state; only the button changes.
struct RequestHelpView: View {
    @Bindable var viewModel: RequestHelpViewModel

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: viewModel.isUnavailable ? "exclamationmark.circle" : "questionmark.circle")
                .font(.largeTitle)
            if let title = viewModel.title {
                Text(title)
                    .font(.title2.bold())
            }
            if let message = viewModel.message {
                Text(message)
            }
            if let buttonTitle = viewModel.buttonTitle {
                Button(buttonTitle) {
                    Task { await viewModel.buttonTapped() }
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .multilineTextAlignment(.center)
        .padding()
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
