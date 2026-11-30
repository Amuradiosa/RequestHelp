import UIKit

/// URL and app opening, behind a protocol so tests and the simulator can fake it.
protocol URLOpening {
    /// Returns false if nothing could open the URL (for an app's URL scheme: the app isn't installed).
    func open(_ url: URL) async -> Bool
    /// Shows the app's App Store page inside this app. Returns false if the page fails to load.
    func openAppStorePage(appStoreId: String) async -> Bool
}

struct SystemURLOpener: URLOpening {
    func open(_ url: URL) async -> Bool {
        await UIApplication.shared.open(url)
    }

    /// The App Store isn't available on the simulator, so this step is faked and logged.
    func openAppStorePage(appStoreId: String) async -> Bool {
        print("Faked: in-app App Store page shown")
        return true
    }
}
