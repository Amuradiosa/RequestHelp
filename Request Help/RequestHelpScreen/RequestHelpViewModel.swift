import Foundation
import HelpDomain

/// Built from the config taken when the screen opens. It never watches the store,
/// so a new config only shows the next time the screen opens.
final class RequestHelpViewModel {
    let state: HelpScreenState
    let strings: StringResolver

    init(config: HelpConfig, preferredLanguages: [String] = Locale.preferredLanguages) {
        state = HelpActionSelector.select(config)
        strings = StringResolver(config: config, preferredLanguages: preferredLanguages)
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
}
