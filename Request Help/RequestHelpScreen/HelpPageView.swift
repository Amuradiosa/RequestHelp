import SwiftUI
import WebKit

/// The help page, opened inside the app. Done closes only this page, back to Request help.
struct HelpPageView: View {
    let url: URL
    let onDone: () -> Void

    var body: some View {
        NavigationStack {
            WebView(url: url)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done", action: onDone)
                    }
                }
        }
    }
}
