import Foundation

public enum HelpActionSelector {
    /// Picks the one action, in order: partner app, https help page, call support, otherwise no button.
    /// If features.requestHelp is false, the screen is unavailable.
    public static func select(_ config: HelpConfig) -> HelpScreenState {
        guard config.features.requestHelp else { return .unavailable }
        if let app = config.apps.first(where: { $0.isHelpApp && $0.bundleId != nil }) {
            return .available(.openPartnerApp(app))
        }
        if let helpUrl = config.validHelpUrl {
            return .available(.openHelpPage(helpUrl))
        }
        if let supportPhone = config.supportPhone {
            return .available(.callSupport(supportPhone))
        }
        return .available(.none)
    }
}
