import Foundation
import HelpDomain
import Observation

/// Built from the config taken when the screen opens. It never watches the store,
/// so a new config only shows the next time the screen opens.
@Observable
final class RequestHelpViewModel {
    let state: HelpScreenState
    let strings: StringResolver
    private let opener: URLOpening
    private let eventLog: EventLog

    var isShowingInstallSheet = false
    var isShowingHelpPage = false

    init(config: HelpConfig, preferredLanguages: [String] = Locale.preferredLanguages,
         opener: URLOpening = SystemURLOpener(), eventLog: EventLog = .shared) {
        state = HelpActionSelector.select(config)
        strings = StringResolver(config: config, preferredLanguages: preferredLanguages)
        self.opener = opener
        self.eventLog = eventLog
    }

    var isUnavailable: Bool {
        if case .unavailable = state { true } else { false }
    }

    var title: String? {
        strings.string(isUnavailable ? "unavailableTitle" : "title")
    }

    var message: String? {
        strings.string(isUnavailable ? "unavailableMessage" : "message")
    }

    /// The one button's label, or nil when there's no button.
    var buttonTitle: String? {
        guard case .available(let action) = state else { return nil }
        switch action {
        case .openPartnerApp: return strings.string("openApp")
        case .openHelpPage: return strings.string("openPage")
        case .callSupport: return strings.string("callSupport")
        case .none: return nil
        }
    }

    /// True while an action is opening, or while its sheet or page is showing.
    private var isOpening = false

    func buttonTapped() async {
        guard case .available(let action) = state else { return }
        // Repeated-tap guard: tapping several times quickly opens the app, page or sheet once.
        guard !isOpening, !isShowingInstallSheet, !isShowingHelpPage else {
            eventLog.add(.tapIgnored)
            return
        }
        isOpening = true
        defer { isOpening = false }
        switch action {
        case .openPartnerApp(let app):
            // If the partner app is installed, it opens; if it can't be opened, show the install sheet.
            // Nothing else (help page, call support) is ever opened instead.
            guard let urlScheme = app.urlScheme, let url = URL(string: urlScheme), await opener.open(url) else {
                isShowingInstallSheet = true
                return
            }
        case .openHelpPage:
            isShowingHelpPage = true
        case .callSupport(let supportPhone):
            // Opens the dialer.
            guard let url = URL(string: "tel:\(supportPhone)") else { return }
            _ = await opener.open(url)
        case .none:
            break
        }
    }

    var helpPageURL: URL? {
        if case .available(.openHelpPage(let url)) = state { url } else { nil }
    }

    // MARK: Install sheet

    var installTitle: String? { strings.string("installTitle") }
    var installMessage: String? { strings.string("installMessage") }
    var installButton: String? { strings.string("installButton") }

    /// Opens the app's App Store page when appStoreId is valid, otherwise the App Store home.
    /// If the in-app App Store page fails to load, the App Store app opens instead.
    func installTapped() async {
        guard case .available(.openPartnerApp(let app)) = state else { return }
        guard let appStoreId = app.validAppStoreId else {
            _ = await opener.open(URL(string: "itms-apps://apps.apple.com")!)
            return
        }
        if await opener.openAppStorePage(appStoreId: appStoreId) { return }
        let digits = appStoreId.hasPrefix("id") ? String(appStoreId.dropFirst(2)) : appStoreId
        _ = await opener.open(URL(string: "itms-apps://apps.apple.com/app/id\(digits)")!)
    }
}
