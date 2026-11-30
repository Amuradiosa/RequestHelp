import UIKit

/// URL and app opening, behind a protocol so tests and the simulator can fake it.
protocol URLOpening {
    /// Returns false if nothing could open the URL (for an app's URL scheme: the app isn't installed).
    func open(_ url: URL) async -> Bool
}

struct SystemURLOpener: URLOpening {
    func open(_ url: URL) async -> Bool {
        await UIApplication.shared.open(url)
    }
}
